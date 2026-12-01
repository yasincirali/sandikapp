// 0189 — koşul alarmı turu (yerleşik göstergeler + Pine alertcondition).
//
// Kilitlenenler:
//   1) Karar: seviye kuralı + tekrarlı satırda aynı TR gününde en fazla 1 çalış
//      (koordinatör 2026-11-30); ertesi gün yine çalar.
//   2) Tek atış enabled=false yazar; tekrar=true enabled'ı korur, triggered_at
//      ve son_taraf'ı günceller.
//   3) Premium biten kullanıcının pine / rsi-macd dışı satırı değerlendirilmez;
//      ücretsiz kümedeki (rsi) satır sürer.
//   4) kosulOlc ile uçtan uca küçük seri: RSI eşiği ve alertcondition.
//   5) Metin yatırım tavsiyesi gibi okunmaz; premium/migration/bağlantı kilidi.
//
//   deno test --allow-all supabase/tests/kosul_alarmi_test.ts
import { assert, assertEquals } from 'jsr:@std/assert@1';
import {
  kosulAlarmTuruKos,
  kosulKarari,
  kosulMesaji,
  kosulYaz,
  olcuMetni,
  premiumGerektirir,
  TUR_OLCUM_TAVANI,
} from '../functions/_shared/kosul_alarmi.ts';
import { kosulOlc } from '../functions/_shared/kosul_motoru.js';

const GUN = 24 * 60 * 60 * 1000;
const SIMDI = Date.parse('2026-11-30T09:00:00Z');
const BUGUN_SABAH = '2026-11-30T06:30:00Z'; // TR 09:30, aynı gün
const DUN = '2026-11-29T09:00:00Z';

// ── Karar ───────────────────────────────────────────────────────────────────

Deno.test('karar: tek atış ve tekrarlı, günlük tavan', () => {
  const d = new Date(SIMDI);
  const taban = { son_taraf: 'alt', yon: 'yukari', tekrar: false, triggered_at: null };
  assertEquals(kosulKarari(taban, 31, 30, d), { tur: 'cal', taraf: 'ust' });
  assertEquals(kosulKarari({ ...taban, son_taraf: null }, 31, 30, d), { tur: 'yaz', taraf: 'ust' },
    'ilk tur çalmaz');
  assertEquals(kosulKarari(taban, 29, 30, d), { tur: 'yok' });

  const tekrar = { ...taban, tekrar: true };
  assertEquals(kosulKarari({ ...tekrar, triggered_at: DUN }, 31, 30, d),
    { tur: 'cal', taraf: 'ust' }, 'dün çalmış: bugün yine çalar');
  assertEquals(kosulKarari({ ...tekrar, triggered_at: BUGUN_SABAH }, 31, 30, d),
    { tur: 'yaz', taraf: 'ust' }, 'bugün çalmış: çalmaz, yalnız taraf yazılır');
  assertEquals(kosulKarari({ ...tekrar, triggered_at: null }, 31, 30, d),
    { tur: 'cal', taraf: 'ust' }, 'hiç çalmamış');
  // TR gün sınırı: 20:59Z dün 23:59 TR; 21:01Z bugün 00:01 TR.
  assertEquals(
    kosulKarari({ ...tekrar, triggered_at: '2026-11-29T20:59:00Z' }, 31, 30, d),
    { tur: 'cal', taraf: 'ust' });
  assertEquals(
    kosulKarari({ ...tekrar, triggered_at: '2026-11-29T21:01:00Z' }, 31, 30, d),
    { tur: 'yaz', taraf: 'ust' });
});

Deno.test('premium: pine ve rsi/macd dışı Premium ister', () => {
  assertEquals(premiumGerektirir({ kaynak: 'yerlesik', gosterge: 'rsi' }), false);
  assertEquals(premiumGerektirir({ kaynak: 'yerlesik', gosterge: 'macd' }), false);
  assertEquals(premiumGerektirir({ kaynak: 'yerlesik', gosterge: 'cci' }), true);
  assertEquals(premiumGerektirir({ kaynak: 'pine', gosterge: null }), true);
});

Deno.test('metin: olanı söyler, tavsiye dili yok', () => {
  const rsi = {
    label: "THYAO · RSI 30'un altına inerse", kaynak: 'yerlesik', gosterge: 'rsi',
    cizgi: 'RSI', karsi: 'esik', karsi_cizgi: null, esik: 30, tekrar: true,
  };
  const m = kosulMesaji(rsi, 'alt', 28.4);
  assertEquals(m.title, "THYAO · RSI 30'un altına inerse");
  assertEquals(m.body, 'RSI 28,4 oldu, senin eşiğin 30.');
  assertEquals(kosulMesaji({ ...rsi, tekrar: false }, 'alt', 28.4).body,
    'RSI 28,4 oldu, senin eşiğin 30. Tek seferlik alarmdı, kapatıldı.');
  const macd = {
    ...rsi, gosterge: 'macd', cizgi: 'MACD', karsi: 'cizgi', karsi_cizgi: 'Sinyal', esik: null,
  };
  assertEquals(kosulMesaji(macd, 'alt', 1).body, 'MACD sinyal çizgisini aşağı kesti.');
  assertEquals(kosulMesaji(macd, 'ust', 1).body, 'MACD sinyal çizgisini yukarı kesti.');
  const pine = {
    ...rsi, kaynak: 'pine', gosterge: null, cizgi: 'alertcondition:Yükseliş', karsi: 'esik',
  };
  assertEquals(kosulMesaji(pine, 'ust', 1).body,
    'Kendi göstergenin "Yükseliş" koşulu oluştu.');
  for (const s of [m.body, kosulMesaji(macd, 'alt', 1).body]) {
    assert(!/\b(al|sat)\b|fırsat|güven|başarı/i.test(s), s);
  }
  assertEquals(olcuMetni(28.44), '28,4');
  // Fiyat biliniyorsa söylenir; bilinmiyorsa (0/NaN) cümle hiç yok.
  assertEquals(kosulMesaji(rsi, 'alt', 28.4, { deger: 312.4, simge: '₺' }).body,
    'RSI 28,4 oldu, senin eşiğin 30. Fiyat şu an ₺312,40.');
  assertEquals(kosulMesaji({ ...rsi, tekrar: false }, 'alt', 28.4, { deger: 312.4, simge: '₺' }).body,
    'RSI 28,4 oldu, senin eşiğin 30. Fiyat şu an ₺312,40. Tek seferlik alarmdı, kapatıldı.');
  assertEquals(kosulMesaji(rsi, 'alt', 28.4, { deger: 0, simge: '₺' }).body,
    'RSI 28,4 oldu, senin eşiğin 30.');
  assertEquals(kosulMesaji(rsi, 'alt', 28.4, { deger: NaN, simge: null }).body,
    'RSI 28,4 oldu, senin eşiğin 30.');
});

// ── Motor uçtan uca ─────────────────────────────────────────────────────────

// Hafif gürültülü yükseliş: RSI 50'nin üstünde, ama 100 değil.
const YUKARI = Array.from({ length: 80 }, (_, i) => 100 + i * 0.5 + (i % 3 === 0 ? -0.9 : 0));

Deno.test('motor: RSI eşik ölçümü ve alertcondition', () => {
  const r = JSON.parse(kosulOlc(JSON.stringify({
    tanim: {
      gosterge: 'rsi', parametreler: { periyot: 14 }, kod: null, cizgi: 'RSI',
      karsi: 'esik', karsi_cizgi: null, esik: 50,
    },
    kapanislar: YUKARI,
  })));
  assert(r.deger > 50 && r.deger < 100, JSON.stringify(r));
  assertEquals(r.seviye, 50);
  const a = JSON.parse(kosulOlc(JSON.stringify({
    tanim: {
      gosterge: null, parametreler: {}, cizgi: 'alertcondition:Yukarda', karsi: 'esik',
      kod: '//@version=5\nindicator("t")\nalertcondition(close > ta.sma(close, 5), "Yukarda")',
    },
    kapanislar: YUKARI,
  })));
  assertEquals(a.seviye, 0.5);
  assertEquals(a.deger, 1);
  const az = JSON.parse(kosulOlc(JSON.stringify({
    tanim: { gosterge: 'rsi', parametreler: {}, cizgi: 'RSI', karsi: 'esik', esik: 50 },
    kapanislar: [1, 2, 3],
  })));
  assertEquals(az.yok, true, 'veri yetmedi: uydurma yok');
});

// ── Sahte veritabanı + sahte FCM ────────────────────────────────────────────

type Satir = Record<string, unknown>;

function sahteDb(tablolar: Record<string, Satir[]>, gonderilmez: string[] = []) {
  const yazilar: Array<{ tablo: string; alanlar: Satir; id: unknown }> = [];
  const eklenen: Array<{ tablo: string; satir: Satir }> = [];
  function sorgu(tablo: string) {
    const filtre: Array<(r: Satir) => boolean> = [];
    let guncelle: Satir | null = null;
    const z: Record<string, unknown> = {
      select: () => z,
      update: (v: Satir) => { guncelle = v; return z; },
      insert: (r: Satir) => {
        eklenen.push({ tablo, satir: r });
        return Promise.resolve({ error: null });
      },
      delete: () => z,
      eq: (k: string, v: unknown) => { filtre.push((r) => r[k] === v); return z; },
      is: (k: string, v: unknown) => { filtre.push((r) => (r[k] ?? null) === v); return z; },
      in: (k: string, v: unknown[]) => { filtre.push((r) => v.includes(r[k])); return z; },
      then: (ok: (x: unknown) => unknown) => {
        const satirlar = (tablolar[tablo] ?? []).filter((r) => filtre.every((f) => f(r)));
        if (guncelle) {
          for (const r of satirlar) {
            Object.assign(r, guncelle);
            yazilar.push({ tablo, alanlar: guncelle, id: r.id });
          }
        }
        return Promise.resolve({ data: satirlar.map((r) => ({ ...r })), error: null }).then(ok);
      },
    };
    return z;
  }
  return {
    admin: {
      from: sorgu,
      rpc: (ad: string) =>
        Promise.resolve({ data: ad === 'saatli_gonderilmez_kullanicilar' ? gonderilmez : [], error: null }),
    },
    yazilar,
    eklenen,
  };
}

async function sahteFcm() {
  const k = await crypto.subtle.generateKey(
    { name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' },
    true, ['sign', 'verify'],
  );
  const der = new Uint8Array(await crypto.subtle.exportKey('pkcs8', k.privateKey));
  const b64 = btoa(String.fromCharCode(...der));
  const pem = `-----BEGIN PRIVATE KEY-----\n${b64}\n-----END PRIVATE KEY-----`;
  return {
    projectId: 'p',
    serviceAccountJson: JSON.stringify({ client_email: 'x@y.z', private_key: pem }),
  };
}

const gercekFetch = globalThis.fetch;
function fetchiTaklitEt() {
  let push = 0;
  globalThis.fetch = (() => {
    push += 1;
    return Promise.resolve(new Response(JSON.stringify({ access_token: 'a', name: 'm' }), { status: 200 }));
  }) as typeof fetch;
  return { say: () => push, geri: () => { globalThis.fetch = gercekFetch; } };
}

const seri = YUKARI.map((v, i) => [SIMDI - (YUKARI.length - i) * GUN, v] as [number, number]);
const rsiSatiri = (o: Satir = {}): Satir => ({
  id: 'k1', user_id: 'u1', symbol: 'THYAO.IS', label: 'THYAO · RSI 50 üstü', kaynak: 'yerlesik',
  gosterge: 'rsi', parametreler: { periyot: 14 }, gosterge_id: null, cizgi: 'RSI',
  karsi: 'esik', karsi_cizgi: null, esik: 50, yon: 'yukari', tekrar: false,
  son_taraf: 'alt', triggered_at: null, enabled: true, ...o,
});
const tokenSatiri = [{ user_id: 'u1', token: 't1', platform: 'android', device_id: 'd1' }];

async function turKos(db: ReturnType<typeof sahteDb>, fcm: Awaited<ReturnType<typeof sahteFcm>> | null) {
  // deno-lint-ignore no-explicit-any
  return await kosulAlarmTuruKos(db.admin as any, {
    dryRun: false,
    turaGirer: () => true,
    fcm,
    simdi: new Date(SIMDI),
    fiyatlar: () => Promise.resolve(new Map([['THYAO.IS', YUKARI[YUKARI.length - 1]]])),
    seriler: (s) => Promise.resolve(new Map(s.map((x) => [x, seri]))),
  });
}

Deno.test('tur: tek atış enabled=false yazar, push bir kez', async () => {
  const f = fetchiTaklitEt();
  try {
    const satir = rsiSatiri();
    const db = sahteDb({ kosul_alarmlari: [satir], user_push_tokens: tokenSatiri });
    const r = await turKos(db, await sahteFcm());
    assertEquals(r.triggered, 1);
    assertEquals(satir.enabled, false);
    assert(typeof satir.triggered_at === 'string');
    assertEquals(satir.son_taraf, 'ust');
    assertEquals(db.eklenen.filter((e) => e.tablo === 'app_notifications').length, 1);
    assertEquals(db.eklenen[0].satir.type, 'kosul_alarm');
    // İkinci tur: satır artık enabled=false, okunmaz.
    assertEquals((await turKos(db, await sahteFcm())).checked, 0);
  } finally {
    f.geri();
  }
});

Deno.test('tur: tekrarlı enabled kalır; aynı gün ikinci geçiş çalmaz', async () => {
  const f = fetchiTaklitEt();
  try {
    const satir = rsiSatiri({ tekrar: true });
    const db = sahteDb({ kosul_alarmlari: [satir], user_push_tokens: tokenSatiri });
    const fcm = await sahteFcm();
    assertEquals((await turKos(db, fcm)).triggered, 1);
    assertEquals(satir.enabled, true);
    assertEquals(satir.son_taraf, 'ust');
    assertEquals(typeof satir.triggered_at, 'string');
    assertEquals(satir.tetik_seviye, 50);

    // Koşul gün içinde geri gitti, sonra yine geçti: taraf 'alt'a yazılır
    // (çalmaz, yön 'yukari'), yeniden 'ust' → bugün çalmıştı, çalmaz.
    satir.son_taraf = 'alt';
    const sayi = db.eklenen.length;
    const r = await turKos(db, fcm);
    assertEquals(r.triggered, undefined);
    assertEquals(satir.son_taraf, 'ust', 'taraf güncellendi');
    assertEquals(db.eklenen.length, sayi, 'yeni bildirim yok');

    // Ertesi gün aynı geçiş yine çalar.
    satir.son_taraf = 'alt';
    satir.triggered_at = DUN;
    assertEquals((await turKos(db, fcm)).triggered, 1);
  } finally {
    f.geri();
  }
});

Deno.test('tur: Premium biten kullanıcıda pine ve cci atlanır, rsi sürer', async () => {
  const f = fetchiTaklitEt();
  try {
    const rsi = rsiSatiri({ id: 'a' });
    const cci = rsiSatiri({ id: 'b', gosterge: 'cci', cizgi: 'CCI', esik: 0 });
    const pine = rsiSatiri({
      id: 'c', kaynak: 'pine', gosterge: null, gosterge_id: 'g1',
      cizgi: 'alertcondition:Yukarda', karsi: 'esik', esik: null,
    });
    const db = sahteDb({
      kosul_alarmlari: [rsi, cci, pine],
      kullanici_gostergeleri: [{
        id: 'g1',
        kod: '//@version=5\nindicator("t")\nalertcondition(close > ta.sma(close, 5), "Yukarda")',
      }],
      user_push_tokens: tokenSatiri,
    }, ['u1']);
    const r = await turKos(db, null);
    assertEquals(r.checked, 1, 'yalnız rsi değerlendirildi');
    assertEquals(cci.son_taraf, 'alt');
    assertEquals(pine.son_taraf, 'alt');

    // Premium'luyken (kapı listesi boş) üçü de değerlendirilir; pine koşulu doğru.
    const db2 = sahteDb({
      kosul_alarmlari: [rsiSatiri({ id: 'a' }), pine],
      kullanici_gostergeleri: [{
        id: 'g1',
        kod: '//@version=5\nindicator("t")\nalertcondition(close > ta.sma(close, 5), "Yukarda")',
      }],
      user_push_tokens: tokenSatiri,
    });
    const r2 = await turKos(db2, await sahteFcm());
    assertEquals(r2.checked, 2);
    assertEquals(r2.triggered, 2);
    const govdeler = db2.eklenen.map((e) => e.satir.body as string);
    assert(govdeler.some((g) => g.includes('Kendi göstergenin "Yukarda" koşulu oluştu.')));
  } finally {
    f.geri();
  }
});

Deno.test('koşullu yazım: son_taraf yerinde değilse yazmaz', async () => {
  const db = sahteDb({ kosul_alarmlari: [{ id: 'k', son_taraf: 'ust', enabled: true }] });
  // deno-lint-ignore no-explicit-any
  const admin = db.admin as any;
  assertEquals(await kosulYaz(admin, 'k', 'alt', { son_taraf: 'alt' }), 'zaten');
  assertEquals(await kosulYaz(admin, 'k', 'ust', { son_taraf: 'alt' }), 'yazildi');
});

// ── Bağlantı ve migration kilitleri ─────────────────────────────────────────

const oku = (p: string) => Deno.readTextFile(new URL(p, import.meta.url));
const FONKSIYON = await oku('../functions/check-price-alerts/index.ts');
const MIGRATION = await oku('../migrations/0189_kosul_alarmlari.sql');

Deno.test('fonksiyon: koşul turu seviyeden sonra, fiyat alarmından önce, hata yutulur', () => {
  const seviye = FONKSIYON.indexOf('await seviyeAlarmTuruKos(');
  const kosul = FONKSIYON.indexOf('await kosulAlarmTuruKos(');
  const fiyat = FONKSIYON.indexOf(".from('price_alerts')\n      .select(");
  assert(seviye > 0 && kosul > seviye && fiyat > kosul);
  const blok = FONKSIYON.slice(FONKSIYON.lastIndexOf('try {', kosul), fiyat);
  assert(blok.includes('} catch (e) {'));
  assertEquals(TUR_OLCUM_TAVANI, 300);
});

Deno.test('migration: RLS + açık GRANT, anon yok, sınır işaretleri, 0181 dalları', () => {
  assert(MIGRATION.includes('alter table public.kosul_alarmlari enable row level security'));
  assert(MIGRATION.includes('alter table public.kosul_alarmlari force row level security'));
  assert(!/grant [a-z, ]+ on table public\.kosul_alarmlari to anon/.test(MIGRATION));
  assert(MIGRATION.includes("'kosul_siniri'") && MIGRATION.includes("'pine_siniri'"));
  assert(MIGRATION.includes("gosterge in ('rsi', 'macd')"));
  assert(MIGRATION.includes("'kosul_alarm'"));
  // 0181'den korunan dallar.
  for (const d of ["'price_alerts'", "'yuzde_alarmlari'", "'gosterge_alarmlari'", "'cizim_alarmlari'"]) {
    assert(MIGRATION.includes(`when ${d} then`), d);
  }
  assert(MIGRATION.includes("when 'kosul_alarmlari' then"));
  assert(MIGRATION.includes('create trigger alarm_tavani\n  before insert or update on public.kosul_alarmlari'));
});
