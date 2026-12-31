// Calendar Nudge — ulusal dikkat anlarına bağlı bildirim.
//
// ── Neden bu, uydurma bir hatırlatmadan farklı ──────────────────────────────
// "sandık'ı açmayı unutma" tipi bildirimin taşıdığı bilgi yoktur ve
// kullanıcı üç tekrarda kapatır. Buradaki tetikleyici ise ülkenin ZATEN
// baktığı bir an: TÜİK her ayın 3'ünde saat 10:00'da enflasyonu açıklıyor ve
// o sabah Türkiye'de milyonlarca kişi zaten "ne kadar oldu?" diye bakıyor.
// Bildirim o merakı karşılıyor, üretmiyor.
//
// ── Kişiselleştirme neden burada değil ──────────────────────────────────────
// Bildirim ULUSAL rakamı taşır ("Enflasyon %X"), kullanıcının kendi reel
// getirisini değil. Kişiye özel hesap sunucuda yok (portföy getirisini
// çıkarmak için canlı kur ve tüm geçmiş gerekir) ve uydurulmuş bir sayı
// göndermektense kullanıcıyı uygulamadaki gerçek hesaba çağırmak doğru.
// Reel getiri rozeti onu açtığında zaten karşılıyor.
//
// ── Anlar ───────────────────────────────────────────────────────────────────
// · TÜFE günü (0048): gövdesiz ya da `occasion: inflation_day`.
// · Yıl sonu özeti (0087): `occasion: year_end_recap`, 26 Aralık 20:00 TR.
// · Yıl kapanışı (0191): `occasion: year_end_report`, 31 Aralık 20:00 TR;
//   Premium'a yıllık rapor, ücretsize özet metni.
// · Maaş günü birikim hatırlatması (0119): `occasion: saving_reminder`,
//   her gün 10:30 TR; kullanıcı başına, yalnız günü seçene ve o ay alımı
//   olmayana.
// · Premium hediyesi bitiyor (0142): `occasion: premium_gift_ending`, her
//   gün 12:15 TR; 90 günlük `erken_kullanici` hediyesinin 80. gününde tek
//   push, yalnız abone OLMAYANA.
// · Mevduat vadesi doldu (0174): `occasion: deposit_matured`, her gün 09:30
//   TR; kullanıcı başına, açık mevduatının son döneminin vadesi bugün (ya
//   da dün, kaçan tur) dolduysa tek push.
// Yeni an gövdeden seçilir; TÜFE yolu olduğu gibi kalır.

import { createClient, SupabaseClient } from 'jsr:@supabase/supabase-js@2';

import {
  createAccessToken,
  sendFcmNotification,
  ServiceAccount,
} from '../_shared/fcm.ts';
import {
  appNotificationRow,
  recordAppNotification,
} from '../_shared/app_notifications.ts';
import { cronSecretZorunlu, cronYetkisiVarMi } from '../_shared/cron_auth.ts';
import { collapseTokens, ekHesap, ekHesapSatirlari, TokenRow } from '../_shared/push_tokens.ts';

// Testler bu modülden okuyor; kaynağı `_shared/push_tokens.ts`.
export { collapseTokens };
import { sessizKullanicilar } from '../_shared/quiet_hours.ts';
import {
  AnlikGoruntu,
  OZET_LOT_SUTUNLARI,
  ozetCikarMi,
  OzetLotu,
  yilBasiUtc,
} from '../_shared/yil_ozeti_kosulu.ts';

const corsHeaders = {
  // Tarayıcı çağrısı yok — cron/pg_net sunucudan sunucuya (2026-09 L4);
  // Allow-Origin '*' bilinçli olarak yok.
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type, x-cron-secret',
};

/// Brifingle AYNI kanal: ikisi de "bilgilendirici, acil değil" sınıfında ve
/// kullanıcı ayrı ayrı kapatmak istemez. Kanal enflasyonu, kapatma kararını
/// zorlaştırmaktan başka işe yaramaz.
const CHANNEL_ID = 'brief_channel';

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

/// Yüzdeyi Türkçe biçimde yazar: 2.487 → "2,49"
export function formatPct(v: number): string {
  return v.toFixed(2).replace('.', ',');
}

/// Son iki endeks değerinden AYLIK enflasyon.
export function monthlyInflation(
  onceki: number,
  son: number,
): number | null {
  if (!Number.isFinite(onceki) || !Number.isFinite(son) || onceki <= 0) {
    return null;
  }
  return (son / onceki - 1) * 100;
}

/// Yıllık enflasyon: 12 ay önceki endekse göre.
export function annualInflation(
  onOnceki: number,
  son: number,
): number | null {
  if (!Number.isFinite(onOnceki) || !Number.isFinite(son) || onOnceki <= 0) {
    return null;
  }
  return (son / onOnceki - 1) * 100;
}

/// Bir seriden, [sonPeriod]'dan tam [ayGeri] ay önceki satırın endeksini
/// bulur. Yoksa `null`.
///
/// **Neden dizi indeksi KULLANILMAZ (2026-09-16).** Eskiden `seri[12]` "12
/// ay öncesi", `seri[1]` de "bir önceki ay" varsayılıyordu. `limit(13)`
/// SATIR sayısıdır, tarih değil: seride bir ay eksikse (ki bu projede bir
/// kez yaşandı — TÜİK Ocak 2026'da baz yılını değiştirdi ve eski seri orada
/// bitti) `seri[12]` 13 ay öncesi olur ve push bildirimi YANLIŞ bir yıllık
/// TÜFE gönderir. Uygulama tarafındaki hesaplar tarih anahtarıyla çalışıyor
/// (`InflationService.changePct`); burası tek istisnaydı.
///
/// Bildirim geri alınamaz: yanlış rakam telefonlara gider ve kullanıcı onu
/// TÜİK'in açıkladığıyla karşılaştırır. Eksik ay varsa hesap yapılmaması,
/// yanlış hesaptan iyidir.
export function endeksAyGeri(
  seri: Array<{ period: string; tufe_index: number }>,
  sonPeriod: string,
  ayGeri: number,
): number | null {
  const [yil, ay] = sonPeriod.split('-').map(Number);
  if (!Number.isFinite(yil) || !Number.isFinite(ay)) return null;
  // Date.UTC ay taşmasını kendisi çevirir (ay 0 → önceki yılın Aralık'ı).
  const hedef = new Date(Date.UTC(yil, ay - 1 - ayGeri, 1));
  const anahtar = `${hedef.getUTCFullYear()}-` +
    `${(hedef.getUTCMonth() + 1).toString().padStart(2, '0')}`;
  const satir = seri.find((r) => r.period.slice(0, 7) === anahtar);
  if (!satir) return null;
  const v = Number(satir.tufe_index);
  return Number.isFinite(v) && v > 0 ? v : null;
}

const AY_ADLARI = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

/// [donem] (2026-11-07, "zaman aralığı belirtilmeli"): açıklanan ayın
/// endeks dönemi ('YYYY-MM…'); başlık hangi ayın enflasyonu olduğunu
/// yazar ("Ekim 2026 enflasyonu açıklandı"). Verilmezse başlık birebir eski.
export function buildInflationMessage(
  aylik: number | null,
  yillik: number | null,
  donem: string | null = null,
): { title: string; body: string } {
  const parcalar: string[] = [];
  if (aylik !== null) parcalar.push(`aylık %${formatPct(aylik)}`);
  if (yillik !== null) parcalar.push(`yıllık %${formatPct(yillik)}`);
  const m = donem === null ? null : /^(\d{4})-(\d{2})/.exec(donem);
  const ay = m === null ? null : AY_ADLARI[Number(m[2]) - 1];
  const bas = ay === undefined || ay === null
    ? 'Enflasyon açıklandı'
    : `${ay} ${m![1]} enflasyonu açıklandı`;
  return {
    title: `${bas}: ${parcalar.join(' · ')}`,
    body: 'Portföyünün enflasyonun önünde mi olduğunu görmek için sandık\'ı aç.',
  };
}

// ── Yıl sonu özeti anı (0087) ───────────────────────────────────────────────
//
// İkinci ulusal an: 26 Aralık akşamı "yılım nasıl geçti?" sorusu. Özet
// uygulamada hazır (`RecapService`, Profil'deki afiş); bildirim yalnızca
// haber verir. TÜFE günüyle aynı ilke: KİŞİYE ÖZEL RAKAM TAŞIMAZ — sunucuda
// kişinin yıllık getirisi yok, uydurulmuş bir yüzde göndermektense
// kullanıcıyı uygulamadaki gerçek hesaba çağırmak doğru.

/// Gövdedeki an adı — `trigger_calendar_nudge_yil_sonu()` bunu yollar.
/// Gövdesiz çağrı (0048/0076 tetikleyicisi) eskisi gibi TÜFE günüdür.
export const YIL_SONU = 'year_end_recap';

/// TR takvim günü (sabit UTC+3, yaz saati yok).
function trTarihi(now: Date): { yil: number; ay: number; gun: number } {
  const t = new Date(now.getTime() + 3 * 60 * 60 * 1000);
  return { yil: t.getUTCFullYear(), ay: t.getUTCMonth() + 1, gun: t.getUTCDate() };
}

/// İstemcideki `RecapService.isYearlyWindow` ile BİREBİR: 26 Aralık – 10
/// Ocak (TR). Pencere dışında bildirim gitmez: dokunan kullanıcı afişi
/// bulamaz (afiş kendini takvimle kapatır) — boş bir dokunuş olurdu.
export function yilSonuPenceresindeMi(now: Date): boolean {
  const { ay, gun } = trTarihi(now);
  return (ay === 12 && gun >= 26) || (ay === 1 && gun <= 10);
}

/// Özetin ait olduğu yıl — `RecapService.yearFor` ile aynı: Ocak'ta
/// önceki yıl.
export function yilSonuYili(now: Date): number {
  const { yil, ay } = trTarihi(now);
  return ay === 1 ? yil - 1 : yil;
}

/// Defter anahtarı: `calendar_nudge_log.period` (date). Yılın Aralık'ı —
/// 26 Aralık'ta da 3 Ocak'ta elle tetiklense de aynı yılı anlatır.
export function yilSonuDonemi(yil: number): string {
  return `${yil}-12-01`;
}

export function yilSonuMesaji(yil: number): { title: string; body: string } {
  return {
    title: `${yil} sandık Özetin hazır`,
    body: 'Yılın nasıl geçti, enflasyonun önünde misin? Tek sayfada gör, '
      + 'istersen paylaş.',
  };
}

/// Yıl kapanışı anı (görünürlük turu, yasin 2026-12-08 "1,2,5 yap"): 31 Aralık
/// 20:00 TR, 26 Aralık anından AYRI defter satırı (`year_end_report`).
///
/// Neden ikinci an: 26 Aralık'ta özet açılıyor, ama yılın asıl kapandığı gün
/// 31 Aralık; kâr/temettü/stopaj belgesi (yıllık rapor) o gün anlam kazanır.
/// Neden FCM'de `year_end_recap` occasion'ı: mağazadaki her build bu değeri
/// zaten Profil'e yönlendiriyor (özet afişi orada). Yeni değer yazsaydık eski
/// build'ler bildirime dokununca yalnız uygulamayı açardı. Defter ayrı
/// anahtarla tutulur ki 26 Aralık gönderimi bu anı susturmasın.
export const YIL_KAPANIS = 'year_end_report';

/// Premium'a ve ücretsize ayrı metin. Ücretsiz metin deneme VAADİ içermez:
/// sunucu kişinin deneme hakkını bilmez (hak mağazada); "7 gün ücretsiz"
/// yazmak hakkı bitmiş kişiye yanlış söz olurdu.
export function yilKapanisMesaji(
  yil: number,
  premium: boolean,
): { title: string; body: string } {
  return premium
    ? {
      title: `${yil} yıllık raporun hazır`,
      body: 'Yılın kârı, temettüleri ve stopajı tek belgede. Özetin de '
        + 'Profil\'de.',
    }
    : {
      title: `${yil} özetin hazır`,
      body: 'Yılın nasıl geçti, enflasyonun önünde misin? Özetine bak. Kâr, '
        + 'temettü ve stopajı tek belgede veren yıllık rapor Premium\'da.',
    };
}

/// Premium hakkı süren kullanıcılar (`premium_mi_kullanici` ile aynı koşul:
/// bitiş yok ya da gelecekte). Okunamazsa hata: herkese ücretsiz metni
/// göndermek Premium kullanıcıya "Premium'da" demek olurdu.
async function premiumKullanicilar(admin: SupabaseClient, now: Date): Promise<Set<string>> {
  const SAYFA = 1000;
  const out = new Set<string>();
  for (let bas = 0;; bas += SAYFA) {
    const { data, error } = await admin
      .from('premium_haklari')
      .select('user_id')
      .or(`bitis.is.null,bitis.gt.${now.toISOString()}`)
      .order('user_id')
      .range(bas, bas + SAYFA - 1);
    if (error) throw new Error(`Premium haklari alinamadi: ${error.message}`);
    const satirlar = (data ?? []) as Array<{ user_id: string }>;
    for (const r of satirlar) out.add(r.user_id);
    if (satirlar.length < SAYFA) break;
  }
  return out;
}

/// Push'un gideceği token'lar: özeti Profil'de ÇIKACAK kullanıcılarınki.
///
/// Özet "anlamlı" değilse (`RecapData.isMeaningful`) afiş hiç çizilmez; ona
/// "özetin hazır" demek boş bir dokunuş üretir. 26 Aralık 2026'ya kadar ölçüt
/// "portföyünde satır var" idi ve verisi az olan kullanıcıyı geçiriyordu.
export function yilSonuHedefleri<T extends { user_id: string }>(
  tokenlar: T[],
  kayitliKullanicilar: Set<string>,
): T[] {
  return tokenlar.filter((t) => kayitliKullanicilar.has(t.user_id));
}

/// Özeti çıkacak kullanıcılar ([ozetCikarMi]) — sayfalı (PostgREST `max_rows`
/// 1000; sayfasız okuma kullanıcıları sessizce düşürür, leaderboard-snapshot
/// notu). Okunamazsa hata: eksik veriyle karar vermek ya boş dokunuş üretir
/// ya da özeti olan kullanıcıyı atlar.
async function ozetiCikanlar(
  admin: SupabaseClient,
  yil: number,
  adaylar: string[],
): Promise<Set<string>> {
  const SAYFA = 1000;
  const GRUP = 100;
  const tekil = [...new Set(adaylar)];
  const out = new Set<string>();
  for (let g = 0; g < tekil.length; g += GRUP) {
    const grup = tekil.slice(g, g + GRUP);
    const lotlar = new Map<string, OzetLotu[]>();
    const goruntuler = new Map<string, AnlikGoruntu[]>();
    for (let bas = 0;; bas += SAYFA) {
      const { data, error } = await admin
        .from('assets')
        .select(OZET_LOT_SUTUNLARI)
        .in('user_id', grup)
        .is('deleted_at', null)
        .order('id')
        .range(bas, bas + SAYFA - 1);
      if (error) throw new Error(`Varliklar alinamadi: ${error.message}`);
      const satirlar = (data ?? []) as unknown as OzetLotu[];
      for (const r of satirlar) {
        const l = lotlar.get(r.user_id);
        if (l) l.push(r);
        else lotlar.set(r.user_id, [r]);
      }
      if (satirlar.length < SAYFA) break;
    }
    for (let bas = 0;; bas += SAYFA) {
      const { data, error } = await admin
        .from('snapshots')
        .select('id, user_id, ts, data')
        .in('user_id', grup)
        .gte('ts', yilBasiUtc(yil))
        .order('id')
        .range(bas, bas + SAYFA - 1);
      if (error) throw new Error(`Anlik goruntuler alinamadi: ${error.message}`);
      const satirlar = (data ?? []) as Array<AnlikGoruntu & { user_id: string }>;
      for (const r of satirlar) {
        const l = goruntuler.get(r.user_id);
        if (l) l.push(r);
        else goruntuler.set(r.user_id, [r]);
      }
      if (satirlar.length < SAYFA) break;
    }
    for (const u of grup) {
      // Portföyü boş olana gitmez (eski kural): geçmiş günleri özeti
      // doldursa da anlatacak bir portföyü kalmamıştır.
      const l = lotlar.get(u);
      if (l && ozetCikarMi(goruntuler.get(u) ?? [], l)) out.add(u);
    }
  }
  return out;
}

/// Yıl sonu anının gönderimi. TÜFE yolundan AYRI yazıldı: o yol yıllardır
/// sahada, ona dokunmadan yeni an eklensin (plan §2 "bozmama").
async function yilSonuAni(p: {
  admin: SupabaseClient;
  fcmProjectId: string;
  fcmServiceAccountJson: string;
  dryRun: boolean;
  now: Date;
  /// Defter anahtarı ve yanıttaki an adı: YIL_SONU (26 Ara) ya da
  /// YIL_KAPANIS (31 Ara). Push verisindeki occasion HER İKİSİNDE YIL_SONU
  /// (istemci yönlendirmesi, bkz. YIL_KAPANIS notu).
  defterAni?: string;
}): Promise<Response> {
  const defterAni = p.defterAni ?? YIL_SONU;
  const kapanis = defterAni === YIL_KAPANIS;
  const { admin, now } = p;
  if (!yilSonuPenceresindeMi(now)) {
    return jsonResponse({ ok: true, reason: 'Yil sonu penceresi disinda.', sent: 0 });
  }
  const yil = yilSonuYili(now);
  const donem = yilSonuDonemi(yil);

  // Defter: aynı yıl ikinci kez gitmez (elle ikinci tetik, cron tekrarı).
  const { data: defterRows, error: defterHatasi } = await admin
    .from('calendar_nudge_log')
    .select('period')
    .eq('occasion', defterAni)
    .eq('period', donem)
    .limit(1);
  // Okunamıyorsa DUR: okumadan göndermek çift bildirim riskidir.
  if (defterHatasi) throw new Error(`Defter okunamadi: ${defterHatasi.message}`);
  if ((defterRows ?? []).length > 0) {
    return jsonResponse({ ok: true, reason: `${yil} ${defterAni} zaten gonderildi.`, sent: 0 });
  }

  const { data: tokenRows } = await admin
    .from('user_push_tokens')
    .select('token, user_id, device_id, platform, updated_at');
  // 0137: cihazın pasif hesaplarının satırları da (başlıkta hesap adı).
  const tokenlar = collapseTokens(
    [...((tokenRows ?? []) as TokenRow[]), ...await ekHesapSatirlari(admin)],
  );
  const hedefler = yilSonuHedefleri(
    tokenlar,
    await ozetiCikanlar(admin, yil, tokenlar.map((t) => t.user_id)),
  );
  if (hedefler.length === 0) {
    return jsonResponse({ ok: true, reason: 'Hedef yok.', sent: 0 });
  }

  const premiumlar = kapanis ? await premiumKullanicilar(admin, now) : new Set<string>();
  const mesajFor = (userId: string) =>
    kapanis ? yilKapanisMesaji(yil, premiumlar.has(userId)) : yilSonuMesaji(yil);
  if (p.dryRun) {
    return jsonResponse({
      ok: true,
      dry_run: true,
      occasion: defterAni,
      would_send: hedefler.length,
      kisi: new Set(hedefler.map((t) => t.user_id)).size,
      premium: hedefler.filter((t) => premiumlar.has(t.user_id)).length,
      title: mesajFor(hedefler[0].user_id).title,
    });
  }

  const accessToken = await createAccessToken(
    JSON.parse(p.fcmServiceAccountJson) as ServiceAccount,
  );
  let sent = 0;
  let skippedQuietHours = 0;
  const failures: string[] = [];
  const cankaydi = new Set<string>();
  const sessiz = await sessizKullanicilar(admin, hedefler.map((t) => t.user_id));
  for (const t of hedefler) {
    if (sessiz.has(t.user_id)) { skippedQuietHours += 1; continue; }
    const mesaj = mesajFor(t.user_id);
    const kayitHatasi = await recordAppNotification(
      admin,
      appNotificationRow({
        userId: t.user_id,
        type: 'calendar_nudge',
        title: mesaj.title,
        body: mesaj.body,
        data: { occasion: YIL_SONU },
      }),
      cankaydi,
    );
    if (kayitHatasi) failures.push(kayitHatasi);

    const r = await sendFcmNotification({
      accessToken,
      projectId: p.fcmProjectId,
      token: t.token,
      hesap: ekHesap(t),
      title: mesaj.title,
      body: mesaj.body,
      channelId: CHANNEL_ID,
      // Brifing/özet acil değil: iOS'ta sessiz, Bildirim Özeti'ne düşer
      // (müşteri raporu 2026-10-26 21:15 #1, `_shared/fcm.ts` › onem).
      onem: 'passive',
      data: { type: 'calendar_nudge', occasion: YIL_SONU },
    });
    if (r.ok) {
      sent += 1;
    } else {
      console.error('[calendar-nudge] yil sonu FCM basarisiz:', r.rawText.slice(0, 500));
      failures.push(`fcm: ${r.hataKodu}`);
      if (r.shouldDeleteToken) {
        await admin.from('user_push_tokens').delete().eq('token', t.token);
      }
    }
  }

  // Defter yalnızca gerçekten gönderim olduysa (TÜFE yoluyla aynı denge).
  if (sent > 0) {
    try {
      await admin
        .from('calendar_nudge_log')
        .upsert({ occasion: defterAni, period: donem }, { onConflict: 'occasion,period' });
    } catch (_) { /* en kötü: elle ikinci tetikte ikinci bildirim */ }
  }

  return jsonResponse({
    ok: true,
    occasion: defterAni,
    sent,
    skipped_quiet_hours: skippedQuietHours,
    failures: failures.slice(0, 5),
  });
}

// ── Maaş günü birikim hatırlatması (0119) ──────────────────────────────────
//
// Kullanıcı başına an: `profiles.birikim_hatirlatma_gunu` (1–31, null =
// kapalı). O gün TR 10:30'da, o TR ayında HİÇ alım satırı yoksa tek push.
// Alım varsa gitmez: hatırlatmanın işi unutulan eklemeyi yakalamak, zaten
// ekleme yapmış kullanıcıyı rahatsız etmek değil (RETENTION_STRATEJISI §7
// bildirim bütçesi). Kişiye özel RAKAM taşımaz (yukarıdaki iki anla aynı
// ilke) ve seriyi kaybetme korkusu kurmaz: "serin bozulacak" yok.

/// Gövdedeki an adı — `trigger_calendar_nudge_birikim()` bunu yollar.
export const BIRIKIM = 'saving_reminder';

/// Ayın son günü (TR takvimi; ay 1–12).
export function ayinSonGunu(yil: number, ay: number): number {
  return new Date(Date.UTC(yil, ay, 0)).getUTCDate();
}

/// Bugün hatırlatılacak gün seçimleri: seçilen gün bugünse, ya da bugün
/// ayın SON günüyse ve seçilen gün bu ayda yoksa (Şubat'ta 30 → 28/29).
export function bugununSecimleri(gun: number, sonGun: number): number[] {
  if (gun < sonGun) return [gun];
  const out: number[] = [];
  for (let g = gun; g <= 31; g++) out.push(g);
  return out;
}

/// Defter anahtarı: hatırlatmanın ait olduğu TR ayı.
export function birikimDonemi(yil: number, ay: number): string {
  return `${yil}-${ay.toString().padStart(2, '0')}-01`;
}

/// TR ayının başlangıcı, UTC ISO (TR sabit UTC+3): `added_date` karşılaştırması.
export function trAyBasiUtc(yil: number, ay: number): string {
  return new Date(Date.UTC(yil, ay - 1, 1) - 3 * 60 * 60 * 1000).toISOString();
}

export function birikimMesaji(): { title: string; body: string } {
  return {
    title: 'Maaş günü hatırlatman',
    body: 'Bu ay portföyüne bir ekleme yaptıysan sandık\'a işlemeyi unutma. '
      + 'Birikim serin ay ay sayılıyor.',
  };
}

/// Hedef kullanıcılar: bugün seçmiş olanlardan defterde bu ay kaydı ve bu
/// TR ayında alımı OLMAYANLAR. Saf — sorgular çağıranda.
export function birikimHedefleri(
  secenler: string[],
  zatenGonderilen: Set<string>,
  buAyAlimiOlan: Set<string>,
): string[] {
  return secenler.filter((u) => !zatenGonderilen.has(u) && !buAyAlimiOlan.has(u));
}

/// `in` filtresi için parçalar (URL boyu; PostgREST `max_rows` 1000).
function parcala<T>(dizi: T[], boy = 200): T[][] {
  const out: T[][] = [];
  for (let i = 0; i < dizi.length; i += boy) out.push(dizi.slice(i, i + boy));
  return out;
}

async function birikimAni(p: {
  admin: SupabaseClient;
  fcmProjectId: string;
  fcmServiceAccountJson: string;
  dryRun: boolean;
  now: Date;
}): Promise<Response> {
  const { admin, now } = p;
  const { yil, ay, gun } = trTarihi(now);
  const secimler = bugununSecimleri(gun, ayinSonGunu(yil, ay));
  const donem = birikimDonemi(yil, ay);

  // 1) Bugünü seçenler — sayfalı (max_rows 1000).
  const secenler: string[] = [];
  const SAYFA = 1000;
  for (let bas = 0;; bas += SAYFA) {
    const { data, error } = await admin
      .from('profiles')
      .select('id')
      .in('birikim_hatirlatma_gunu', secimler)
      .order('id')
      .range(bas, bas + SAYFA - 1);
    if (error) throw new Error(`Profiller alinamadi: ${error.message}`);
    const satirlar = (data ?? []) as Array<{ id: string }>;
    for (const r of satirlar) secenler.push(String(r.id));
    if (satirlar.length < SAYFA) break;
  }
  if (secenler.length === 0) {
    return jsonResponse({ ok: true, occasion: BIRIKIM, reason: 'Bugun hatirlatma secen yok.', sent: 0 });
  }

  // 2) Defter ve bu ayın alımları. Okunamıyorsa DUR: defteri okumadan
  //    göndermek çift push, alımı okumadan göndermek gereksiz push riskidir.
  const zatenGonderilen = new Set<string>();
  const buAyAlimiOlan = new Set<string>();
  const ayBasi = trAyBasiUtc(yil, ay);
  for (const parca of parcala(secenler)) {
    const defter = await admin
      .from('birikim_hatirlatma_log')
      .select('user_id')
      .eq('period', donem)
      .in('user_id', parca);
    if (defter.error) throw new Error(`Defter okunamadi: ${defter.error.message}`);
    for (const r of (defter.data ?? []) as Array<{ user_id: string }>) {
      zatenGonderilen.add(String(r.user_id));
    }

    // Alım: `kind = 'buy'` (satış, temettü, silme kaydı sayılmaz). BES'in
    // otomatik yazılan katkısı da bir alım satırıdır — o kullanıcıya gitmez.
    const alimlar = await admin
      .from('assets')
      .select('user_id')
      .eq('kind', 'buy')
      .is('deleted_at', null)
      .gte('added_date', ayBasi)
      .in('user_id', parca);
    if (alimlar.error) throw new Error(`Alimlar okunamadi: ${alimlar.error.message}`);
    for (const r of (alimlar.data ?? []) as Array<{ user_id: string }>) {
      buAyAlimiOlan.add(String(r.user_id));
    }
  }

  const hedefKullanicilar = birikimHedefleri(secenler, zatenGonderilen, buAyAlimiOlan);
  if (hedefKullanicilar.length === 0) {
    return jsonResponse({
      ok: true,
      occasion: BIRIKIM,
      reason: 'Hedef yok (bu ay eklemesi olan ya da zaten hatirlatilan).',
      sent: 0,
      skipped_has_contribution: buAyAlimiOlan.size,
    });
  }

  // 3) Token'lar — yalnız hedef kullanıcılarınki.
  const tokenRows: TokenRow[] = [];
  for (const parca of parcala(hedefKullanicilar)) {
    const { data } = await admin
      .from('user_push_tokens')
      .select('token, user_id, device_id, platform, updated_at')
      .in('user_id', parca);
    tokenRows.push(...((data ?? []) as TokenRow[]));
    tokenRows.push(...await ekHesapSatirlari(admin, parca));
  }
  const hedefler = collapseTokens(tokenRows);
  const mesaj = birikimMesaji();
  if (p.dryRun) {
    return jsonResponse({
      ok: true,
      dry_run: true,
      occasion: BIRIKIM,
      would_send: hedefler.length,
      users: hedefKullanicilar.length,
      title: mesaj.title,
    });
  }
  if (hedefler.length === 0) {
    return jsonResponse({ ok: true, occasion: BIRIKIM, reason: 'Token yok.', sent: 0 });
  }

  const accessToken = await createAccessToken(
    JSON.parse(p.fcmServiceAccountJson) as ServiceAccount,
  );
  let sent = 0;
  let skippedQuietHours = 0;
  const failures: string[] = [];
  const cankaydi = new Set<string>();
  const gonderilenKullanicilar = new Set<string>();
  const sessiz = await sessizKullanicilar(admin, hedefler.map((t) => t.user_id), now);
  for (const t of hedefler) {
    if (sessiz.has(t.user_id)) { skippedQuietHours += 1; continue; }
    const kayitHatasi = await recordAppNotification(
      admin,
      appNotificationRow({
        userId: t.user_id,
        type: 'calendar_nudge',
        title: mesaj.title,
        body: mesaj.body,
        data: { occasion: BIRIKIM },
      }),
      cankaydi,
    );
    if (kayitHatasi) failures.push(kayitHatasi);

    const r = await sendFcmNotification({
      accessToken,
      projectId: p.fcmProjectId,
      token: t.token,
      hesap: ekHesap(t),
      title: mesaj.title,
      body: mesaj.body,
      channelId: CHANNEL_ID,
      // Brifing/özet acil değil: iOS'ta sessiz, Bildirim Özeti'ne düşer
      // (müşteri raporu 2026-10-26 21:15 #1, `_shared/fcm.ts` › onem).
      onem: 'passive',
      data: { type: 'calendar_nudge', occasion: BIRIKIM },
    });
    if (r.ok) {
      sent += 1;
      gonderilenKullanicilar.add(t.user_id);
    } else {
      console.error('[calendar-nudge] birikim FCM basarisiz:', r.rawText.slice(0, 500));
      failures.push(`fcm: ${r.hataKodu}`);
      if (r.shouldDeleteToken) {
        await admin.from('user_push_tokens').delete().eq('token', t.token);
      }
    }
  }

  // Defter: yalnız en az bir cihazına gerçekten giden kullanıcılar. Sessiz
  // saatte atlanan kullanıcı defterlenmez; ama cron günde bir koştuğu için
  // o ay o kullanıcıya yeniden denenmez (sessiz saat 10:30'u kapsıyorsa
  // hatırlatmayı istememiş sayılır).
  // Saklama: yalnız bu ay ve bir önceki ay tutulur (defterin tek işi aynı
  // ayın ikinci push'unu durdurmak). KVKK aydınlatma metni "bildirim
  // kayıtları 90 gün" diyor; bu, o sınırın içinde kalır.
  try {
    await admin
      .from('birikim_hatirlatma_log')
      .delete()
      .lt('period', birikimDonemi(ay === 1 ? yil - 1 : yil, ay === 1 ? 12 : ay - 1));
  } catch (_) { /* bir sonraki koşuda yeniden denenir */ }

  if (gonderilenKullanicilar.size > 0) {
    try {
      await admin.from('birikim_hatirlatma_log').upsert(
        [...gonderilenKullanicilar].map((u) => ({ user_id: u, period: donem })),
        { onConflict: 'user_id,period' },
      );
    } catch (_) { /* en kötü: elle ikinci tetikte ikinci bildirim */ }
  }

  return jsonResponse({
    ok: true,
    occasion: BIRIKIM,
    sent,
    users: gonderilenKullanicilar.size,
    skipped_quiet_hours: skippedQuietHours,
    failures: failures.slice(0, 5),
  });
}

// ── Premium hediyesi bitiyor (0142) ─────────────────────────────────────────
// Paywall açılış günü mevcut kullanıcılara 90 günlük hediye verilir (0116).
// Sessizce biterse kullanıcı bir sabah kilitlerle karşılaşır; bitişten 10
// gün önce bir kez söylemek, hem dürüst hem de karar için zaman tanır.
// Kişiye özel rakam yok; yalnız tarih.

/// Gövdedeki an adı — `trigger_calendar_nudge_premium_hediye()` yollar.
export const HEDIYE_BITIYOR = 'premium_gift_ending';

/// Hatırlatma penceresi: bitişi [şimdi+9g, şimdi+11g) aralığında olan
/// hediyeler. İki gün: cron bir gün kaçarsa ertesi gün yakalar; defter
/// ikinci push'u durdurur.
export function hediyePenceresi(now: Date): { bas: string; son: string } {
  const gun = 24 * 60 * 60 * 1000;
  return {
    bas: new Date(now.getTime() + 9 * gun).toISOString(),
    son: new Date(now.getTime() + 11 * gun).toISOString(),
  };
}

/// Hedefler: penceredeki hediye satırlarından geçerli aboneliği OLMAYAN ve
/// bu bitiş için defterde kaydı olmayanlar. Saf — sorgular çağıranda.
export function hediyeHedefleri(
  hediyeler: Array<{ user_id: string; bitis: string }>,
  aboneler: Set<string>,
  defter: Set<string>,
): Array<{ user_id: string; bitis: string }> {
  return hediyeler.filter((h) =>
    !aboneler.has(h.user_id) && !defter.has(`${h.user_id}|${h.bitis}`)
  );
}

/// Bitiş tarihi TR takviminde, "12 Ocak" biçiminde.
export function hediyeBitisTarihi(bitis: Date): string {
  const aylar = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
  const { ay, gun } = trTarihi(bitis);
  return `${gun} ${aylar[ay - 1]}`;
}

export function hediyeMesaji(bitis: Date): { title: string; body: string } {
  return {
    title: 'Premium hediyen bitiyor',
    body: `Hediye Premium'un ${hediyeBitisTarihi(bitis)} tarihinde bitiyor. `
      + 'Portföyün ve verilerin olduğu gibi kalır; devam etmek istersen '
      + 'Profil\'den Premium\'a geçebilirsin.',
  };
}

async function hediyeAni(p: {
  admin: SupabaseClient;
  fcmProjectId: string;
  fcmServiceAccountJson: string;
  dryRun: boolean;
  now: Date;
}): Promise<Response> {
  const { admin, now } = p;
  const { bas, son } = hediyePenceresi(now);

  // 1) Penceredeki hediyeler — sayfalı (max_rows 1000).
  const hediyeler: Array<{ user_id: string; bitis: string }> = [];
  const SAYFA = 1000;
  for (let i = 0;; i += SAYFA) {
    const { data, error } = await admin
      .from('premium_haklari')
      .select('user_id, bitis')
      .eq('kaynak', 'erken_kullanici')
      .gte('bitis', bas)
      .lt('bitis', son)
      .order('user_id')
      .range(i, i + SAYFA - 1);
    if (error) throw new Error(`Hediyeler alinamadi: ${error.message}`);
    const satirlar = (data ?? []) as Array<{ user_id: string; bitis: string }>;
    for (const r of satirlar) hediyeler.push({ user_id: String(r.user_id), bitis: String(r.bitis) });
    if (satirlar.length < SAYFA) break;
  }
  if (hediyeler.length === 0) {
    return jsonResponse({ ok: true, occasion: HEDIYE_BITIYOR, reason: 'Bitecek hediye yok.', sent: 0 });
  }

  // 2) Aboneler ve defter. Okunamıyorsa DUR: aboneyi okumadan göndermek
  //    ödeyen kullanıcıya "bitiyor" demek, defteri okumadan çift push.
  const aboneler = new Set<string>();
  const defter = new Set<string>();
  const kimler = [...new Set(hediyeler.map((h) => h.user_id))];
  for (const parca of parcala(kimler)) {
    const abone = await admin
      .from('premium_haklari')
      .select('user_id')
      .eq('kaynak', 'revenuecat')
      .gt('bitis', now.toISOString())
      .in('user_id', parca);
    if (abone.error) throw new Error(`Abonelik okunamadi: ${abone.error.message}`);
    for (const r of (abone.data ?? []) as Array<{ user_id: string }>) aboneler.add(String(r.user_id));

    const kayit = await admin
      .from('premium_hediye_hatirlatma_log')
      .select('user_id, bitis')
      .in('user_id', parca);
    if (kayit.error) throw new Error(`Defter okunamadi: ${kayit.error.message}`);
    for (const r of (kayit.data ?? []) as Array<{ user_id: string; bitis: string }>) {
      // PostgREST zaman damgasını `+00:00` biçiminde döner; iki taraf da
      // `toISOString()`e indirgenir ki anahtarlar eşleşsin.
      defter.add(`${r.user_id}|${new Date(r.bitis).toISOString()}`);
    }
  }
  const hedefSatirlar = hediyeHedefleri(
    hediyeler.map((h) => ({ ...h, bitis: new Date(h.bitis).toISOString() })),
    aboneler,
    defter,
  );
  if (hedefSatirlar.length === 0) {
    return jsonResponse({
      ok: true,
      occasion: HEDIYE_BITIYOR,
      reason: 'Hedef yok (abone ya da zaten hatirlatilan).',
      sent: 0,
      skipped_subscribed: aboneler.size,
    });
  }
  const bitisi = new Map(hedefSatirlar.map((h) => [h.user_id, h.bitis]));
  const hedefKullanicilar = [...bitisi.keys()];

  // 3) Token'lar.
  const tokenRows: TokenRow[] = [];
  for (const parca of parcala(hedefKullanicilar)) {
    const { data } = await admin
      .from('user_push_tokens')
      .select('token, user_id, device_id, platform, updated_at')
      .in('user_id', parca);
    tokenRows.push(...((data ?? []) as TokenRow[]));
    tokenRows.push(...await ekHesapSatirlari(admin, parca));
  }
  const hedefler = collapseTokens(tokenRows);
  if (p.dryRun) {
    return jsonResponse({
      ok: true,
      dry_run: true,
      occasion: HEDIYE_BITIYOR,
      would_send: hedefler.length,
      users: hedefKullanicilar.length,
    });
  }
  if (hedefler.length === 0) {
    return jsonResponse({ ok: true, occasion: HEDIYE_BITIYOR, reason: 'Token yok.', sent: 0 });
  }

  const accessToken = await createAccessToken(
    JSON.parse(p.fcmServiceAccountJson) as ServiceAccount,
  );
  let sent = 0;
  let skippedQuietHours = 0;
  const failures: string[] = [];
  const cankaydi = new Set<string>();
  const gonderilenKullanicilar = new Set<string>();
  const sessiz = await sessizKullanicilar(admin, hedefler.map((t) => t.user_id), now);
  for (const t of hedefler) {
    if (sessiz.has(t.user_id)) { skippedQuietHours += 1; continue; }
    // Ek hesap satırı da kendi `user_id`'siyle gelir (o hesabın hediyesi).
    const bitis = bitisi.get(t.user_id);
    if (!bitis) continue;
    const mesaj = hediyeMesaji(new Date(bitis));
    const kayitHatasi = await recordAppNotification(
      admin,
      appNotificationRow({
        userId: t.user_id,
        type: 'calendar_nudge',
        title: mesaj.title,
        body: mesaj.body,
        data: { occasion: HEDIYE_BITIYOR },
      }),
      cankaydi,
    );
    if (kayitHatasi) failures.push(kayitHatasi);

    const r = await sendFcmNotification({
      accessToken,
      projectId: p.fcmProjectId,
      token: t.token,
      hesap: ekHesap(t),
      title: mesaj.title,
      body: mesaj.body,
      channelId: CHANNEL_ID,
      // Brifing/özet acil değil: iOS'ta sessiz, Bildirim Özeti'ne düşer
      // (müşteri raporu 2026-10-26 21:15 #1, `_shared/fcm.ts` › onem).
      onem: 'passive',
      data: { type: 'calendar_nudge', occasion: HEDIYE_BITIYOR },
    });
    if (r.ok) {
      sent += 1;
      gonderilenKullanicilar.add(t.user_id);
    } else {
      console.error('[calendar-nudge] hediye FCM basarisiz:', r.rawText.slice(0, 500));
      failures.push(`fcm: ${r.hataKodu}`);
      if (r.shouldDeleteToken) {
        await admin.from('user_push_tokens').delete().eq('token', t.token);
      }
    }
  }

  // Saklama: 120 günden eski kayıtlar (hediye 90 gün; defterin tek işi aynı
  // bitişin ikinci push'unu durdurmak).
  try {
    await admin
      .from('premium_hediye_hatirlatma_log')
      .delete()
      .lt('sent_at', new Date(now.getTime() - 120 * 24 * 60 * 60 * 1000).toISOString());
  } catch (_) { /* bir sonraki koşuda yeniden denenir */ }

  if (gonderilenKullanicilar.size > 0) {
    try {
      await admin.from('premium_hediye_hatirlatma_log').upsert(
        [...gonderilenKullanicilar].map((u) => ({ user_id: u, bitis: bitisi.get(u)! })),
        { onConflict: 'user_id,bitis' },
      );
    } catch (_) { /* en kötü: ertesi gün ikinci bildirim */ }
  }

  return jsonResponse({
    ok: true,
    occasion: HEDIYE_BITIYOR,
    sent,
    users: gonderilenKullanicilar.size,
    skipped_quiet_hours: skippedQuietHours,
    failures: failures.slice(0, 5),
  });
}

// ── Mevduat vadesi doldu (0174) ────────────────────────────────────────────
//
// Kullanıcı vadeli mevduatını girer, dönem `mevduat_donemleri.vade_sonu`da
// biter. Uygulama vadesi dolan dönemde "Vadesi doldu" şeridini gösteriyordu
// ama kullanıcı uygulamayı açmazsa bunu görmüyordu; yeni faizi girmeyince
// mevduatın değeri donuk kalıyor ve portföy toplamı eskiyordu. Banka da
// aynı gün haber verir; burada tek fark, bildirim kullanıcının KENDİ
// girdiği tarihi taşır (bilgi taşıyan push, uydurma hatırlatma değil).
//
// Kararlar:
//   · Hedef dönem: sözleşme `tur = 'mevduat'`, `kapandi IS NULL` ve dönem
//     sözleşmenin EN SON dönemi (yeniden başlangıcı en büyük). Kullanıcı
//     vade dolmadan yenilediyse yeni dönem vardır; eski dönemin vadesi için
//     "yeni faizi gir" demek, zaten girene yanlış iş söylerdi.
//   · Pencere iki gün (bugün ve dün, TR): cron bir gün kaçarsa ya da sessiz
//     saat push'u atlattıysa ertesi sabah yakalanır. Defter
//     (`mevduat_vade_bildirim_log`, dönem başına bir satır) ikinci push'u
//     durdurur. Daha eskisi gönderilmez: haftalar sonra "vadesi doldu"
//     bayat bir haberdir, şerit zaten uygulamada duruyor.
//   · Kullanıcı başına TEK push, aynı gün iki mevduatı dolsa bile (bildirim
//     bütçesi); defter ikisini birden işaretler.
//   · Kişiye özel RAKAM yok (tutar, faiz): kilit ekranında görünür ve
//     sunucudaki değer istemcinin canlı hesabıyla aynı olmayabilir.
//   · Tercih: diğer takvim anlarıyla birebir — sessiz saatler
//     (`sessizKullanicilar`), aynı `brief_channel` (Android'de kanal
//     kapatılırsa susar), iOS'ta `passive`. Ayrı ayar yok.

/// Gövdedeki an adı — `trigger_calendar_nudge_mevduat_vade()` yollar.
export const MEVDUAT_VADE = 'deposit_matured';

/// TR takvim günü `YYYY-MM-DD` (date kolonuyla karşılaştırma için).
export function trGunMetni(now: Date): string {
  const { yil, ay, gun } = trTarihi(now);
  return `${yil}-${ay.toString().padStart(2, '0')}-${gun.toString().padStart(2, '0')}`;
}

/// Pencere: dün ve bugün (TR), kapsayıcı.
export function vadePenceresi(now: Date): { bas: string; son: string } {
  return {
    bas: trGunMetni(new Date(now.getTime() - 24 * 60 * 60 * 1000)),
    son: trGunMetni(now),
  };
}

export type VadeDonemi = {
  id: string;
  sozlesme_id: string;
  user_id: string;
  baslangic: string;
};

/// Hedef dönemler: açık mevduat sözleşmesinin SON dönemi olan ve defterde
/// kaydı olmayanlar. Saf — sorgular çağıranda.
///   · `acikMevduat`: `tur = 'mevduat'` ve `kapandi IS NULL` sözleşme id'leri.
///   · `sonBaslangic`: sözleşme id → en büyük dönem başlangıcı (`YYYY-MM-DD`).
export function vadeHedefleri(
  donemler: VadeDonemi[],
  acikMevduat: Set<string>,
  sonBaslangic: Map<string, string>,
  defter: Set<string>,
): VadeDonemi[] {
  return donemler.filter((d) =>
    acikMevduat.has(d.sozlesme_id) &&
    sonBaslangic.get(d.sozlesme_id) === d.baslangic &&
    !defter.has(d.id)
  );
}

export function vadeMesaji(): { title: string; body: string } {
  return {
    title: 'Mevduatının vadesi doldu',
    body: 'Yeni faiz oranını girersen değeri güncel kalır.',
  };
}

async function vadeAni(p: {
  admin: SupabaseClient;
  fcmProjectId: string;
  fcmServiceAccountJson: string;
  dryRun: boolean;
  now: Date;
}): Promise<Response> {
  const { admin, now } = p;
  const { bas, son } = vadePenceresi(now);

  // 1) Penceredeki dönemler — sayfalı (max_rows 1000).
  const donemler: VadeDonemi[] = [];
  const SAYFA = 1000;
  for (let i = 0;; i += SAYFA) {
    const { data, error } = await admin
      .from('mevduat_donemleri')
      .select('id, sozlesme_id, user_id, baslangic')
      .gte('vade_sonu', bas)
      .lte('vade_sonu', son)
      .order('id')
      .range(i, i + SAYFA - 1);
    if (error) throw new Error(`Donemler alinamadi: ${error.message}`);
    const satirlar = (data ?? []) as VadeDonemi[];
    for (const r of satirlar) {
      donemler.push({
        id: String(r.id),
        sozlesme_id: String(r.sozlesme_id),
        user_id: String(r.user_id),
        baslangic: String(r.baslangic).slice(0, 10),
      });
    }
    if (satirlar.length < SAYFA) break;
  }
  if (donemler.length === 0) {
    return jsonResponse({ ok: true, occasion: MEVDUAT_VADE, reason: 'Vadesi dolan donem yok.', sent: 0 });
  }

  // 2) Sözleşmeler, son dönemler ve defter. Okunamıyorsa DUR: sözleşmeyi
  //    okumadan göndermek kapanmış mevduata, defteri okumadan çift push.
  const acikMevduat = new Set<string>();
  const sonBaslangic = new Map<string, string>();
  const defter = new Set<string>();
  const sozlesmeIdleri = [...new Set(donemler.map((d) => d.sozlesme_id))];
  for (const parca of parcala(sozlesmeIdleri)) {
    const soz = await admin
      .from('sozlesmeler')
      .select('id')
      .eq('tur', 'mevduat')
      .is('kapandi', null)
      .in('id', parca);
    if (soz.error) throw new Error(`Sozlesmeler okunamadi: ${soz.error.message}`);
    for (const r of (soz.data ?? []) as Array<{ id: string }>) acikMevduat.add(String(r.id));

    const tum = await admin
      .from('mevduat_donemleri')
      .select('sozlesme_id, baslangic')
      .in('sozlesme_id', parca);
    if (tum.error) throw new Error(`Donem zinciri okunamadi: ${tum.error.message}`);
    for (const r of (tum.data ?? []) as Array<{ sozlesme_id: string; baslangic: string }>) {
      const id = String(r.sozlesme_id);
      const b = String(r.baslangic).slice(0, 10);
      const onceki = sonBaslangic.get(id);
      // `YYYY-MM-DD` sözlük sırası = tarih sırası.
      if (onceki === undefined || b > onceki) sonBaslangic.set(id, b);
    }
  }
  for (const parca of parcala(donemler.map((d) => d.id))) {
    const kayit = await admin
      .from('mevduat_vade_bildirim_log')
      .select('donem_id')
      .in('donem_id', parca);
    if (kayit.error) throw new Error(`Defter okunamadi: ${kayit.error.message}`);
    for (const r of (kayit.data ?? []) as Array<{ donem_id: string }>) defter.add(String(r.donem_id));
  }

  const hedefDonemler = vadeHedefleri(donemler, acikMevduat, sonBaslangic, defter);
  if (hedefDonemler.length === 0) {
    return jsonResponse({
      ok: true,
      occasion: MEVDUAT_VADE,
      reason: 'Hedef yok (kapali, yenilenmis ya da zaten bildirilen).',
      sent: 0,
    });
  }
  // Kullanıcı → o güne düşen dönemleri (tek push, hepsi deftere).
  const kullaniciDonemleri = new Map<string, VadeDonemi[]>();
  for (const d of hedefDonemler) {
    const liste = kullaniciDonemleri.get(d.user_id) ?? [];
    liste.push(d);
    kullaniciDonemleri.set(d.user_id, liste);
  }
  const hedefKullanicilar = [...kullaniciDonemleri.keys()];

  // 3) Token'lar.
  const tokenRows: TokenRow[] = [];
  for (const parca of parcala(hedefKullanicilar)) {
    const { data } = await admin
      .from('user_push_tokens')
      .select('token, user_id, device_id, platform, updated_at')
      .in('user_id', parca);
    tokenRows.push(...((data ?? []) as TokenRow[]));
    tokenRows.push(...await ekHesapSatirlari(admin, parca));
  }
  const hedefler = collapseTokens(tokenRows);
  if (p.dryRun) {
    return jsonResponse({
      ok: true,
      dry_run: true,
      occasion: MEVDUAT_VADE,
      would_send: hedefler.length,
      users: hedefKullanicilar.length,
    });
  }
  if (hedefler.length === 0) {
    return jsonResponse({ ok: true, occasion: MEVDUAT_VADE, reason: 'Token yok.', sent: 0 });
  }

  const accessToken = await createAccessToken(
    JSON.parse(p.fcmServiceAccountJson) as ServiceAccount,
  );
  const mesaj = vadeMesaji();
  let sent = 0;
  let skippedQuietHours = 0;
  const failures: string[] = [];
  const cankaydi = new Set<string>();
  const gonderilenKullanicilar = new Set<string>();
  const sessiz = await sessizKullanicilar(admin, hedefler.map((t) => t.user_id), now);
  for (const t of hedefler) {
    if (sessiz.has(t.user_id)) { skippedQuietHours += 1; continue; }
    const liste = kullaniciDonemleri.get(t.user_id);
    if (!liste) continue;
    // Tek mevduat dolduysa sözleşme id'si de gider (yeni istemci o
    // sözleşmeye götürebilsin); ikisi birden dolduysa yalnız an — uygulama
    // Portföy'ü açar. Eski build `occasion`'ı tanımaz, uygulamayı açar.
    const veri: Record<string, string> = { occasion: MEVDUAT_VADE };
    if (liste.length === 1) veri.sozlesme_id = liste[0].sozlesme_id;
    const kayitHatasi = await recordAppNotification(
      admin,
      appNotificationRow({
        userId: t.user_id,
        type: 'calendar_nudge',
        title: mesaj.title,
        body: mesaj.body,
        data: veri,
      }),
      cankaydi,
    );
    if (kayitHatasi) failures.push(kayitHatasi);

    const r = await sendFcmNotification({
      accessToken,
      projectId: p.fcmProjectId,
      token: t.token,
      hesap: ekHesap(t),
      title: mesaj.title,
      body: mesaj.body,
      channelId: CHANNEL_ID,
      onem: 'passive',
      data: { type: 'calendar_nudge', ...veri },
    });
    if (r.ok) {
      sent += 1;
      gonderilenKullanicilar.add(t.user_id);
    } else {
      console.error('[calendar-nudge] vade FCM basarisiz:', r.rawText.slice(0, 500));
      failures.push(`fcm: ${r.hataKodu}`);
      if (r.shouldDeleteToken) {
        await admin.from('user_push_tokens').delete().eq('token', t.token);
      }
    }
  }

  // Saklama: 60 günden eski kayıtlar. Defterin tek işi pencere (2 gün)
  // içindeki ikinci push'u durdurmak; dönem silinince satır cascade gider.
  try {
    await admin
      .from('mevduat_vade_bildirim_log')
      .delete()
      .lt('sent_at', new Date(now.getTime() - 60 * 24 * 60 * 60 * 1000).toISOString());
  } catch (_) { /* bir sonraki koşuda yeniden denenir */ }

  if (gonderilenKullanicilar.size > 0) {
    try {
      const satirlar = [...gonderilenKullanicilar].flatMap((u) =>
        (kullaniciDonemleri.get(u) ?? []).map((d) => ({ donem_id: d.id, user_id: u }))
      );
      await admin.from('mevduat_vade_bildirim_log').upsert(satirlar, { onConflict: 'donem_id' });
    } catch (_) { /* en kötü: ertesi sabah ikinci bildirim (pencere dün'ü kapsar) */ }
  }

  return jsonResponse({
    ok: true,
    occasion: MEVDUAT_VADE,
    sent,
    users: gonderilenKullanicilar.size,
    skipped_quiet_hours: skippedQuietHours,
    failures: failures.slice(0, 5),
  });
}

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
    const fcmProjectId = Deno.env.get('FCM_PROJECT_ID');
    const fcmServiceAccountJson = Deno.env.get('FCM_SERVICE_ACCOUNT_JSON');
    const cronSecret = Deno.env.get('CALENDAR_NUDGE_CRON_SECRET');

    // FAIL-CLOSED: secret yoksa 503 (bkz. cron_auth.ts). Sonra header kontrolü.
    const eksik = cronSecretZorunlu(cronSecret, 'CALENDAR_NUDGE_CRON_SECRET');
    if (eksik) return eksik;
    const yetkisiz = cronYetkisiVarMi(request, cronSecret);
    if (yetkisiz) return yetkisiz;

    // Env denetimi kapıdan SONRA (2026-09-23 denetimi L2): yetkisiz çağıran
    // eksik yapılandırmayı ya da secret adlarını öğrenemesin.
    if (!supabaseUrl || !serviceRoleKey) {
      throw new Error('SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY yok.');
    }
    if (!fcmProjectId || !fcmServiceAccountJson) {
      throw new Error('FCM secret\'ları eksik.');
    }

    let dryRun = false;
    let occasion: string | null = null;
    try {
      const body = await request.json();
      if (body?.dry_run === true) dryRun = true;
      if (typeof body?.occasion === 'string') occasion = body.occasion;
    } catch (_) { /* gövde opsiyonel */ }

    const admin: SupabaseClient = createClient(supabaseUrl, serviceRoleKey);

    // Yıl sonu anı (0087) kendi yolundan; gövdesiz / başka an → TÜFE günü
    // (0048'in `inflation_day` gövdesi dahil — eski davranış korunur).
    if (occasion === BIRIKIM) {
      return await birikimAni({
        admin,
        fcmProjectId,
        fcmServiceAccountJson,
        dryRun,
        now: new Date(),
      });
    }
    if (occasion === HEDIYE_BITIYOR) {
      return await hediyeAni({
        admin,
        fcmProjectId,
        fcmServiceAccountJson,
        dryRun,
        now: new Date(),
      });
    }
    if (occasion === MEVDUAT_VADE) {
      return await vadeAni({
        admin,
        fcmProjectId,
        fcmServiceAccountJson,
        dryRun,
        now: new Date(),
      });
    }
    if (occasion === YIL_SONU || occasion === YIL_KAPANIS) {
      return await yilSonuAni({
        admin,
        fcmProjectId,
        fcmServiceAccountJson,
        dryRun,
        now: new Date(),
        defterAni: occasion,
      });
    }

    // ── Endeks ──────────────────────────────────────────────────────────────
    // Son 13 ay: aylık için son iki, yıllık için 12 ay öncesi gerekiyor.
    const { data: idxRows } = await admin
      .from('inflation_index')
      .select('period, tufe_index')
      .order('period', { ascending: false })
      .limit(13);

    const seri = (idxRows ?? []) as Array<{ period: string; tufe_index: number }>;
    if (seri.length < 2) {
      // Tablo boş ya da tek satır — bildirim GÖNDERİLMEZ.
      //
      // Bu, özelliğin sessizce kapalı kalması demek ve doğrusu bu: TÜFE
      // verisi olmadan gönderilecek bir bildirim ya boş ya uydurma olurdu.
      return jsonResponse({
        ok: true,
        reason: 'Yeterli TUFE verisi yok — bildirim gonderilmedi.',
        sent: 0,
      });
    }

    // ── Bu ay YENİ mi açıklandı? ────────────────────────────────────────────
    //
    // Cron her ayın 3'ünde koşuyor ama veri o gün girilmemiş olabilir (endeks
    // elle dolduruluyor). En son satır BİR ÖNCEKİ aya aitse yeni açıklama
    // henüz yok demektir; eski rakamı "açıklandı" diye göndermek yanlış olur.
    const sonPeriod = seri[0].period.slice(0, 7); // 'YYYY-MM'
    const simdi = new Date();
    const gecenAy = new Date(Date.UTC(
      simdi.getUTCFullYear(),
      simdi.getUTCMonth() - 1,
      1,
    ));
    const beklenen = `${gecenAy.getUTCFullYear()}-` +
      `${(gecenAy.getUTCMonth() + 1).toString().padStart(2, '0')}`;
    if (sonPeriod !== beklenen) {
      return jsonResponse({
        ok: true,
        reason: `Beklenen ay ${beklenen}, tabloda ${sonPeriod} — veri girilmemis.`,
        sent: 0,
      });
    }

    // Uçlar TARİHTEN seçilir, dizi indeksinden değil ([endeksAyGeri]).
    const son = Number(seri[0].tufe_index);
    const oncekiAy = endeksAyGeri(seri, sonPeriod, 1);
    const onIkiAyOnce = endeksAyGeri(seri, sonPeriod, 12);
    const aylik = oncekiAy === null ? null : monthlyInflation(oncekiAy, son);
    const yillik = onIkiAyOnce === null
      ? null
      : annualInflation(onIkiAyOnce, son);
    if (aylik === null && yillik === null) {
      return jsonResponse({ ok: true, reason: 'Hesap yapilamadi.', sent: 0 });
    }

    const mesaj = buildInflationMessage(aylik, yillik, sonPeriod);

    // ── Bu ay ZATEN gönderildi mi? ──────────────────────────────────────────
    //
    // Gönderim defteri (`0053_fetch_inflation.sql`). Kanca artık İKİ gün
    // koşuyor — ayın 3'ü ve 4'ü — çünkü TÜFE verisi bir gün geç
    // yayımlanabiliyor ve `0048`'de o ayın kancası tamamen kaçıyordu.
    //
    // İkinci tur ancak defter varsa güvenli: veri 3'ünde zamanında
    // girildiyse 4'ündeki tur burada durur. Defter OLMADAN ikinci turu
    // açmak, `0048`'in onu kapatma sebebinin aynısını geri getirir
    // (çift bildirim).
    //
    // Anahtar GÖNDERİM GÜNÜ değil, endeksin AİT OLDUĞU ay: 3'ünde ve
    // 4'ünde koşan iki tur aynı ayı anlatıyor.
    const donem = `${sonPeriod}-01`;
    const { data: defterRows } = await admin
      .from('calendar_nudge_log')
      .select('period')
      .eq('occasion', 'inflation_day')
      .eq('period', donem)
      .limit(1);
    if ((defterRows ?? []).length > 0) {
      return jsonResponse({
        ok: true,
        reason: `${sonPeriod} kancasi zaten gonderildi.`,
        sent: 0,
      });
    }

    // ── Gönderim ────────────────────────────────────────────────────────────
    const { data: tokenRows } = await admin
      .from('user_push_tokens')
      .select('token, user_id, device_id, platform, updated_at');
    const tokens = collapseTokens([
      ...((tokenRows ?? []) as TokenRow[]),
      ...await ekHesapSatirlari(admin),
    ]);
    if (tokens.length === 0) {
      return jsonResponse({ ok: true, reason: 'Token yok.', sent: 0 });
    }

    if (dryRun) {
      return jsonResponse({
        ok: true,
        dry_run: true,
        would_send: tokens.length,
        title: mesaj.title,
      });
    }

    const accessToken = await createAccessToken(
      JSON.parse(fcmServiceAccountJson) as ServiceAccount,
    );

    let sent = 0;
    let skippedQuietHours = 0;
    const failures: string[] = [];
    // Çan kaydı kullanıcı başına TEK (çok cihaz) — bkz. app_notifications.ts.
    const cankaydi = new Set<string>();
    // Sessiz saatler (0057): takvim hatırlatması zamana bağlı değil, atlanır.
    const sessiz = await sessizKullanicilar(admin, tokens.map((t) => t.user_id));
    for (const t of tokens) {
      if (sessiz.has(t.user_id)) { skippedQuietHours += 1; continue; }
      // Çan sayfası kaydı — push'tan bağımsız (token reddedilse de kalır).
      const kayitHatasi = await recordAppNotification(
        admin,
        appNotificationRow({
          userId: t.user_id,
          type: 'calendar_nudge',
          title: mesaj.title,
          body: mesaj.body,
          data: { occasion: 'inflation_day' },
        }),
        cankaydi,
      );
      if (kayitHatasi) failures.push(kayitHatasi);

      const r = await sendFcmNotification({
        accessToken,
        projectId: fcmProjectId,
        token: t.token,
        hesap: ekHesap(t),
        title: mesaj.title,
        body: mesaj.body,
        channelId: CHANNEL_ID,
        // Brifing/özet acil değil: iOS'ta sessiz, Bildirim Özeti'ne düşer
        // (müşteri raporu 2026-10-26 21:15 #1, `_shared/fcm.ts` › onem).
        onem: 'passive',
        data: { type: 'calendar_nudge', occasion: 'inflation_day' },
      });
      if (r.ok) {
        sent += 1;
      } else {
        // Ham FCM gövdesi yalnızca günlüğe; yanıta kısa kod (2026-09-23 denetimi L2).
        console.error('[calendar-nudge] FCM gonderimi basarisiz:', r.rawText.slice(0, 500));
        failures.push(`fcm: ${r.hataKodu}`);
        if (r.shouldDeleteToken) {
          await admin.from('user_push_tokens').delete().eq('token', t.token);
        }
      }
    }

    // Defter YAZIMI — ikinci turun duracağı yer.
    //
    // Yalnızca gerçekten bir şey gönderildiyse yazılır: hepsi başarısız
    // olduysa ayın 4'ündeki tur yeniden denemeli.
    //
    // Hata YUTULUR: yazamazsak en kötü ihtimalle 4'ünde ikinci bildirim
    // gider. `daily_brief_log` ile aynı denge — bildirimi hiç
    // göndermemekten iyidir.
    if (sent > 0) {
      try {
        await admin
          .from('calendar_nudge_log')
          .upsert(
            { occasion: 'inflation_day', period: donem },
            { onConflict: 'occasion,period' },
          );
      } catch (_) { /* bkz. yukarıdaki not */ }
    }

    return jsonResponse({
      ok: true,
      sent,
      skipped_quiet_hours: skippedQuietHours,
      failures: failures.slice(0, 5),
    });
  } catch (error) {
    // Ayrıntı yalnızca günlüğe: yanıtta `error.message` dönmek tablo/sütun
    // ve secret adlarını sızdırır (CLAUDE.md sunucu kuralı, 2026-09-23 denetimi L2).
    console.error('[calendar-nudge] hata:', error);
    return jsonResponse({ error: 'Takvim hatirlatmasi basarisiz.' }, 500);
  }
});
