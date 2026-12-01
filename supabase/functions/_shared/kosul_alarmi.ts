// Koşul alarmı turu — "THY'de RSI 30'un altına inerse", "MACD sinyali
// keserse", "kendi Pine göstergemin koşulu oluşursa" (0189, yasin
// 2026-11-30: "Her varlık için göstergeler (kendi pine kodu dahil) ile
// kendine bildirim attırabilmeli").
//
// `check-price-alerts` seviye turundan sonra, kendi try bloğunda çağırır;
// fiyat alarmı ve seviye turu bu turdan etkilenmez. Yapı `seviye_alarmi.ts`
// ile aynı: aynı taraf kuralı (`seviyeKarari`), aynı kapsam, aynı seri +
// canlı fiyat. Fark yalnız ÖLÇÜM: seviye bir fiyat/çizgi değil, motorun
// (`kosul_motoru.js`, uygulamadaki Dart motorunun derlenmişi) döndürdüğü
// (değer, seviye) çiftidir — uygulamadaki önizleme ile aynı hesap.
//
// ── Tekrar ──────────────────────────────────────────────────────────────────
//   · tekrar=false → tek atış: çalınca enabled=false + triggered_at (0170).
//   · tekrar=true  → enabled KALIR; triggered_at/tetik_* her çalışta güncel,
//     son_taraf yeni tarafa geçer. Çift push yine koşullu UPDATE ile
//     önlenir (son_taraf okunduğu gibiyse yazar).
//   · GÜNLÜK TAVAN (koordinatör 2026-11-30): tekrarlı satır aynı TR gününde
//     en fazla 1 kez çalar. Son çubuk CANLI fiyat olduğundan koşul gün içinde
//     defalarca gidip gelebilir (RSI eşiğin etrafında); fiyat alarmında da
//     günlük tavan var (`fiyat_alarmi_tekrar.ts`). Bugün çalmışsa taraf
//     değişse bile ÇALMAZ, yalnız son_taraf güncellenir: ertesi gün yeni
//     bir geçiş yine çalar, aynı günün gidip gelmesi susar.
//
// ── Premium (0189) ──────────────────────────────────────────────────────────
// Pine alarmı ve rsi/macd dışı yerleşik Premium ister. Kapı açıkken Premium'u
// biten kullanıcının bu satırları DEĞERLENDİRİLMEZ (silinmez, dokunulmaz);
// ücretsiz kümedeki (yerleşik rsi/macd) satır sürer. Kapı `saatli_
// gonderilmez_kullanicilar` (0188; kapı açık + acil kapalı + Premium değil).
// Okunamazsa kapı bu tur uygulanmaz: aboneye bir tur kaçırtmak, bitmiş birine
// bir tur fazla göndermekten pahalı (saatli-bildirim ile aynı karar).
//
// ── CPU ─────────────────────────────────────────────────────────────────────
// Pine yorumlayıcısı pahalıdır: tur başına en çok [TUR_OLCUM_TAVANI] ölçüm.
// Aynı sembolün kapanışları bir kez hazırlanır.
//
// ── Uydurma sayı yok ────────────────────────────────────────────────────────
// Canlı fiyatı/serisi olmayan, motorun `yok` (veri yetmedi) ya da `hata`
// (derlenmedi) döndürdüğü satıra DOKUNULMAZ. Hata metni kullanıcıya gitmez;
// günlüğe yalnız satır kimliği yazılır (Pine kodu/metni sızmasın).

import type { SupabaseClient } from 'jsr:@supabase/supabase-js@2';

import { createAccessToken, sendFcmNotification, ServiceAccount } from './fcm.ts';
import { fetchLivePrices } from './live_prices.ts';
import { fiyatMetni, kotasyonSimgesi } from './fiyat_metni.ts';
import { kartGorseli, KartAyari, KartVerisi } from './bildirim_karti.ts';
import {
  collapseTokens,
  ekHesap,
  ekHesapSatirlari,
  TokenRow,
  tokenSatirlariniOku,
} from './push_tokens.ts';
import { sessizKullanicilar } from './quiet_hours.ts';
import { appNotificationRow, recordAppNotification } from './app_notifications.ts';
import {
  canliIleKapanislar,
  gostergeAlarmKapsamindaMi,
  gunlukSeriler,
} from './gosterge_alarmi.ts';
import { istanbulGunu } from './kripto.ts';
import {
  SEVIYE_KANAL,
  seviyeKarari,
  SeviyeKarari,
  seviyeKarti,
  Taraf,
  yonGecerli,
} from './seviye_alarmi.ts';
import { kosulOlc } from './kosul_motoru.js';

/// Tur başına en çok bu kadar `kosulOlc` çağrısı (Pine yorumlayıcısı CPU).
export const TUR_OLCUM_TAVANI = 300;

/// Ücretsiz kümedeki yerleşik göstergeler (0189 politikası ile aynı).
const UCRETSIZ_GOSTERGE = new Set(['rsi', 'macd']);
const YERLESIK = new Set([
  'rsi', 'macd', 'stochastic', 'williams_r', 'cci', 'ema_kesisim',
]);
const ALARM_KOSULU = 'alertcondition:';

export type KosulSatiri = {
  id: string;
  user_id: string;
  symbol: string;
  label: string;
  kaynak: string;
  gosterge: string | null;
  parametreler: Record<string, number> | null;
  gosterge_id: string | null;
  cizgi: string;
  karsi: string;
  karsi_cizgi: string | null;
  esik: number | string | null;
  yon: string;
  tekrar: boolean;
  son_taraf: string | null;
  triggered_at: string | null;
};

/// Satır Premium gerektirir mi (0189 izin kuralının tersi).
export function premiumGerektirir(a: Pick<KosulSatiri, 'kaynak' | 'gosterge'>): boolean {
  return a.kaynak === 'pine' || !UCRETSIZ_GOSTERGE.has(a.gosterge ?? '');
}

/// Bu turda ne yapılacak. `seviyeKarari` + tekrarlı satırın günlük tavanı:
/// bugün (TR günü) çalmış tekrarlı satırda 'cal' → 'yaz' (taraf güncellenir,
/// bildirim yok). Tek atış satırın `triggered_at`'ı çalınca kapanır, buraya
/// zaten girmez.
export function kosulKarari(
  a: Pick<KosulSatiri, 'son_taraf' | 'yon' | 'tekrar' | 'triggered_at'>,
  deger: number,
  seviye: number,
  simdi: Date,
): SeviyeKarari {
  const k = seviyeKarari(a.son_taraf, deger, seviye, a.yon);
  if (k.tur !== 'cal' || !a.tekrar || !a.triggered_at) return k;
  const t = new Date(a.triggered_at);
  if (Number.isNaN(t.getTime())) return k;
  return istanbulGunu(t) === istanbulGunu(simdi) ? { tur: 'yaz', taraf: k.taraf } : k;
}

// ── Metinler ────────────────────────────────────────────────────────────────

const GOSTERGE_ADI: Record<string, string> = {
  rsi: 'RSI',
  macd: 'MACD',
  stochastic: 'Stochastic',
  williams_r: 'Williams %R',
  cci: 'CCI',
  ema_kesisim: 'EMA kesişimi',
};

/// Türkçe sayı, tek ondalık: 28,4. (Fiyat değil; fiyat `fiyatMetni`.)
export function olcuMetni(v: number): string {
  return v.toFixed(1).replace('.', ',');
}

/// Eşik kullanıcının yazdığı sayıdır: tam sayıysa ondalıksız (30), değilse 1 ondalık.
export function esikMetni(v: number): string {
  return Number.isInteger(v) ? String(v) : olcuMetni(v);
}

/// Bildirim başlığı = kullanıcının etiketi (istemci "THYAO · RSI 30'un
/// altına inerse" yazar); gövde OLAN şeyi söyler. Al/sat, fırsat, güven yok.
///
/// [fiyat] (2026-12-01): fiyat alarmının "Şu an ₺312,40" cümlesi koşul
/// alarmında yoktu; kişi kilit ekranından karar vermek için uygulamayı
/// açıyordu. Bilinmiyorsa (sıfır/NaN) yazılmaz, uydurma sayı yok.
export function kosulMesaji(
  a: Pick<KosulSatiri, 'label' | 'kaynak' | 'gosterge' | 'cizgi' | 'karsi' | 'karsi_cizgi' | 'esik' | 'tekrar'>,
  taraf: Taraf,
  deger: number,
  fiyat?: { deger: number; simge: string | null },
): { title: string; body: string } {
  const yon = taraf === 'ust' ? 'yukarı' : 'aşağı';
  let govde: string;
  if (a.cizgi.startsWith(ALARM_KOSULU)) {
    govde = `Kendi göstergenin "${a.cizgi.slice(ALARM_KOSULU.length)}" koşulu oluştu.`;
  } else {
    const ad = a.kaynak === 'yerlesik' ? GOSTERGE_ADI[a.gosterge ?? ''] ?? a.cizgi : a.cizgi;
    if (a.karsi === 'esik') {
      govde = `${ad} ${olcuMetni(deger)} oldu, senin eşiğin ${esikMetni(Number(a.esik))}.`;
    } else if (a.karsi === 'cizgi') {
      govde = a.gosterge === 'macd'
        ? `MACD sinyal çizgisini ${yon} kesti.`
        : a.gosterge === 'ema_kesisim'
        ? `Kısa EMA uzun EMA'yı ${yon} kesti.`
        : `${ad} "${a.karsi_cizgi}" çizgisini ${yon} kesti.`;
    } else {
      govde = `Fiyat "${a.cizgi}" çizgisini ${yon} kesti.`;
    }
  }
  if (fiyat && Number.isFinite(fiyat.deger) && fiyat.deger > 0) {
    govde += ` Fiyat şu an ${fiyatMetni(fiyat.deger, fiyat.simge)}.`;
  }
  if (!a.tekrar) govde += ' Tek seferlik alarmdı, kapatıldı.';
  return { title: a.label, body: govde };
}

// ── Yazım ───────────────────────────────────────────────────────────────────

// deno-lint-ignore no-explicit-any
type Yazici = { from: (t: string) => any };

/// Koşullu UPDATE: satır hâlâ etkin ve `son_taraf` okunduğu gibiyse yazar.
/// (Tekrarlıda triggered_at doludur; tek atışta enabled=false kapatır — ikisi
/// için de `enabled` + `son_taraf` yeter.) YALNIZ bu çağrı yazdıysa 'yazildi'.
export async function kosulYaz(
  admin: Yazici,
  id: string,
  oncekiTaraf: string | null,
  alanlar: Record<string, unknown>,
): Promise<'yazildi' | 'zaten' | 'hata'> {
  let q = admin.from('kosul_alarmlari').update(alanlar).eq('id', id).eq('enabled', true);
  q = oncekiTaraf === null ? q.is('son_taraf', null) : q.eq('son_taraf', oncekiTaraf);
  const { data, error } = await q.select('id');
  if (error) {
    console.error('[kosul-alarmi] yazilamadi:', error.code);
    return 'hata';
  }
  return Array.isArray(data) && data.length > 0 ? 'yazildi' : 'zaten';
}

type Cal = {
  satir: KosulSatiri;
  taraf: Taraf;
  deger: number;
  seviye: number;
  fiyat: number;
  mesaj: { title: string; body: string };
  kart: KartVerisi | null;
};

/// Bir turun tamamı. Hata fırlatabilir; çağıran yakalar.
export async function kosulAlarmTuruKos(
  admin: SupabaseClient,
  args: {
    dryRun: boolean;
    turaGirer: (sembol: string) => boolean;
    fcm: { projectId: string; serviceAccountJson: string } | null;
    kart?: KartAyari | null;
    simdi?: Date;
    /// Test kapıları.
    fiyatlar?: (s: Set<string>) => Promise<Map<string, number>>;
    seriler?: (s: string[]) => Promise<Map<string, Array<[number, number]>>>;
  },
): Promise<Record<string, unknown>> {
  const simdi = args.simdi ?? new Date();
  const simdiMs = simdi.getTime();

  // ── 1) Etkin satırlar ─────────────────────────────────────────────────────
  const { data, error } = await admin.from('kosul_alarmlari')
    .select('id, user_id, symbol, label, kaynak, gosterge, parametreler, gosterge_id, ' +
      'cizgi, karsi, karsi_cizgi, esik, yon, tekrar, son_taraf, triggered_at')
    .eq('enabled', true);
  if (error) throw new Error(`Kosul alarmlari alinamadi: ${error.code}`);

  let satirlar = ((data ?? []) as unknown as KosulSatiri[]).filter((a) =>
    yonGecerli(a.yon) && gostergeAlarmKapsamindaMi(a.symbol) && args.turaGirer(a.symbol) &&
    (a.kaynak === 'pine' ? a.gosterge_id !== null : YERLESIK.has(a.gosterge ?? ''))
  );
  if (satirlar.length === 0) return { checked: 0, sent: 0 };

  // ── 2) Premium kapısı ─────────────────────────────────────────────────────
  const gerekenler = [...new Set(satirlar.filter(premiumGerektirir).map((a) => a.user_id))];
  const gonderilmez = new Set<string>();
  if (gerekenler.length > 0) {
    const { data: g, error: e } = await admin.rpc('saatli_gonderilmez_kullanicilar', {
      p_user_ids: gerekenler,
    });
    if (e) console.error('[kosul-alarmi] premium kapisi okunamadi, bu tur uygulanmadi');
    else for (const u of (g ?? []) as unknown[]) gonderilmez.add(String(u));
  }
  satirlar = satirlar.filter((a) => !(premiumGerektirir(a) && gonderilmez.has(a.user_id)));
  if (satirlar.length === 0) return { checked: 0, sent: 0, premium_atlanan: gonderilmez.size };
  const kirpildi = satirlar.length > TUR_OLCUM_TAVANI;
  satirlar = satirlar.slice(0, TUR_OLCUM_TAVANI);

  // ── 3) Pine kodları, canlı fiyat, günlük seriler ──────────────────────────
  const kodlar = new Map<string, string>();
  const gostergeKimlikleri = [...new Set(
    satirlar.filter((a) => a.kaynak === 'pine').map((a) => a.gosterge_id as string),
  )];
  if (gostergeKimlikleri.length > 0) {
    const { data: k, error: e } = await admin.from('kullanici_gostergeleri')
      .select('id, kod').in('id', gostergeKimlikleri);
    if (e) console.error('[kosul-alarmi] pine kodlari okunamadi:', e.code);
    for (const r of (k ?? []) as Array<{ id: string; kod: string }>) kodlar.set(r.id, r.kod);
  }

  const semboller = new Set(satirlar.map((a) => a.symbol));
  const fiyatlar = await (args.fiyatlar ?? ((s) => fetchLivePrices(s, admin)))(semboller);
  const seriSembolleri = [...semboller].filter((s) => fiyatlar.has(s));
  const seriler = await (args.seriler ??
    ((s) => gunlukSeriler(admin, s, simdiMs)))(seriSembolleri);

  const kapanisOnbellek = new Map<string, number[] | null>();
  const kapanislar = (sembol: string): number[] | null => {
    if (!kapanisOnbellek.has(sembol)) {
      kapanisOnbellek.set(
        sembol,
        canliIleKapanislar(seriler.get(sembol) ?? [], fiyatlar.get(sembol), simdiMs),
      );
    }
    return kapanisOnbellek.get(sembol)!;
  };

  // ── 4) Kararlar ───────────────────────────────────────────────────────────
  const calacak: Cal[] = [];
  const yazilacak: Array<{ satir: KosulSatiri; taraf: Taraf; deger: number; seviye: number }> = [];
  let degerlendirilen = 0;

  for (const a of satirlar) {
    const k = kapanislar(a.symbol);
    const fiyat = fiyatlar.get(a.symbol);
    if (k === null || fiyat === undefined) continue;
    const kod = a.kaynak === 'pine' ? kodlar.get(a.gosterge_id as string) : undefined;
    if (a.kaynak === 'pine' && kod === undefined) continue;

    let r: { deger?: number; seviye?: number; yok?: boolean; hata?: string };
    try {
      r = JSON.parse(kosulOlc(JSON.stringify({
        tanim: {
          gosterge: a.gosterge,
          parametreler: a.parametreler ?? {},
          kod: kod ?? null,
          cizgi: a.cizgi,
          karsi: a.karsi,
          karsi_cizgi: a.karsi_cizgi,
          esik: a.esik === null ? null : Number(a.esik),
        },
        kapanislar: k,
      })));
    } catch {
      console.error('[kosul-alarmi] motor hatasi, satir:', a.id);
      continue;
    }
    if (r.hata) { console.error('[kosul-alarmi] degerlendirilemedi, satir:', a.id); continue; }
    if (r.yok || r.deger === undefined || r.seviye === undefined) continue;
    degerlendirilen += 1;

    const karar = kosulKarari(a, r.deger, r.seviye, simdi);
    if (karar.tur === 'yaz') {
      yazilacak.push({ satir: a, taraf: karar.taraf, deger: r.deger, seviye: r.seviye });
    }
    if (karar.tur === 'cal') {
      const simge = kotasyonSimgesi(a.symbol);
      calacak.push({
        satir: a,
        taraf: karar.taraf,
        deger: r.deger,
        seviye: r.seviye,
        fiyat,
        mesaj: kosulMesaji(a, karar.taraf, r.deger, { deger: fiyat, simge }),
        kart: seviyeKarti(a.label, karar.taraf, fiyat, a.cizgi.startsWith(ALARM_KOSULU)
          ? 'Koşul oluştu'
          : `${a.cizgi} ${olcuMetni(r.deger)}`, simge),
      });
    }
  }

  let tarafYazildi = 0;
  if (!args.dryRun) {
    for (const y of yazilacak) {
      const rr = await kosulYaz(admin, y.satir.id, y.satir.son_taraf ?? null, {
        son_taraf: y.taraf,
        son_deger: y.deger,
        son_seviye: y.seviye,
        son_degerlendirme: simdi.toISOString(),
      });
      if (rr === 'yazildi') tarafYazildi += 1;
    }
  }

  const ozet = { checked: degerlendirilen, priced: fiyatlar.size, capped: kirpildi };
  if (calacak.length === 0) return { ...ozet, sides_written: tarafYazildi, sent: 0 };

  // ── 5) Token'lar ──────────────────────────────────────────────────────────
  const userIds = [...new Set(calacak.map((x) => x.satir.user_id))];
  const { data: tokenRows } = await tokenSatirlariniOku((s) =>
    admin.from('user_push_tokens').select(s).in('user_id', userIds)
  );
  const tokens = collapseTokens([
    ...(tokenRows ?? []),
    ...await ekHesapSatirlari(admin, userIds),
  ]);
  const tokensByUser = new Map<string, TokenRow[]>();
  for (const t of tokens) {
    const l = tokensByUser.get(t.user_id) ?? [];
    l.push(t);
    tokensByUser.set(t.user_id, l);
  }

  const sessiz = await sessizKullanicilar(admin, userIds, simdi);
  const accessToken = args.dryRun || args.fcm === null
    ? ''
    : await createAccessToken(JSON.parse(args.fcm.serviceAccountJson) as ServiceAccount);

  let sent = 0;
  let skippedQuietHours = 0;
  const failures: string[] = [];

  for (const x of calacak) {
    // Sessiz saatte hiçbir şey yazılmaz: pencere bitince koşul hâlâ yeni
    // taraftaysa bir sonraki tur çalar (seviye_alarmi ile aynı).
    if (sessiz.has(x.satir.user_id)) { skippedQuietHours += 1; continue; }
    if (args.dryRun || args.fcm === null) { sent += 1; continue; }

    // Damga ÖNCE, push SONRA. Tekrarlıda enabled kalır.
    const damga = await kosulYaz(admin, x.satir.id, x.satir.son_taraf ?? null, {
      ...(x.satir.tekrar ? {} : { enabled: false }),
      triggered_at: simdi.toISOString(),
      son_taraf: x.taraf,
      son_deger: x.deger,
      son_seviye: x.seviye,
      son_degerlendirme: simdi.toISOString(),
      tetik_deger: x.deger,
      tetik_seviye: x.seviye,
      tetik_fiyat: x.fiyat,
    });
    if (damga === 'hata') { failures.push('damga: yazilamadi'); continue; }
    if (damga === 'zaten') continue;

    // Dokununca grafiği açmak için symbol; `alarm_turu` ayırıcı ek anahtar.
    const veri = { symbol: x.satir.symbol, kosul_alarm_id: x.satir.id, alarm_turu: 'kosul_alarmi' };
    const kayit = await recordAppNotification(admin, appNotificationRow({
      userId: x.satir.user_id,
      type: 'kosul_alarm',
      title: x.mesaj.title,
      body: x.mesaj.body,
      data: veri,
    }));
    if (kayit) failures.push(kayit);

    for (const t of tokensByUser.get(x.satir.user_id) ?? []) {
      const r = await sendFcmNotification({
        accessToken,
        projectId: args.fcm.projectId,
        token: t.token,
        hesap: ekHesap(t),
        title: x.mesaj.title,
        body: x.mesaj.body,
        channelId: SEVIYE_KANAL,
        priority: 'high',
        // `type: 'price_alert'` BİLEREK (0169/0170 ile aynı): eski ve yeni
        // build dokununca sembolün varlık ekranını açar; bilinmeyen tür
        // istemcide güvenle yok sayılırdı ama dokunuş boşa giderdi.
        data: { type: 'price_alert', ...veri },
        gorselUrl: await kartGorseli(args.kart, t, x.kart),
      });
      if (r.ok) {
        sent += 1;
      } else {
        console.error('[kosul-alarmi] FCM gonderimi basarisiz:', r.hataKodu);
        failures.push(`fcm: ${r.hataKodu}`);
        if (r.shouldDeleteToken) {
          await admin.from('user_push_tokens').delete().eq('token', t.token);
        }
      }
    }
  }

  return {
    ...ozet,
    sides_written: tarafYazildi,
    triggered: calacak.length,
    sent,
    skipped_quiet_hours: skippedQuietHours,
    failures: failures.slice(0, 5),
  };
}
