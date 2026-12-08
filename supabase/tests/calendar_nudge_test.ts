// Takvim kancası — saf yardımcıların testleri.
//
// Bu bildirim ULUSAL bir rakam taşıyor ve TÜİK'in açıkladığı sayıyla
// birebir tutmak zorunda: kullanıcı bildirimi gördükten dakikalar sonra
// aynı rakamı haberlerde görecek. Tutmazsa uygulamanın bütün sayılarına
// olan güven sarsılır.
//
// Çalıştır:
//   deno test supabase/tests/calendar_nudge_test.ts

import { assertEquals } from 'jsr:@std/assert@1';
import {
  annualInflation,
  ayinSonGunu,
  birikimDonemi,
  birikimHedefleri,
  birikimMesaji,
  bugununSecimleri,
  trAyBasiUtc,
  buildInflationMessage,
  endeksAyGeri,
  formatPct,
  hediyeBitisTarihi,
  hediyeHedefleri,
  hediyeMesaji,
  hediyePenceresi,
  monthlyInflation,
  trGunMetni,
  vadeHedefleri,
  vadeMesaji,
  vadePenceresi,
  YIL_KAPANIS,
  YIL_SONU,
  yilKapanisMesaji,
  yilSonuPenceresindeMi,
} from '../functions/calendar-nudge/index.ts';

/// Kayan nokta: 102/100-1 tam olarak 0.02 değildir.
function yakin(a: number | null, b: number, eps = 1e-9) {
  assertEquals(a !== null && Math.abs(a - b) < eps, true, `${a} != ${b}`);
}

Deno.test('yüzde Türkçe virgülle yazılır', () => {
  assertEquals(formatPct(2.487), '2,49');
  assertEquals(formatPct(40), '40,00');
});

Deno.test('aylık enflasyon endeks oranından', () => {
  yakin(monthlyInflation(100, 102), 2);
  yakin(monthlyInflation(2000, 2050), 2.5);
});

Deno.test('yıllık enflasyon 12 ay öncesine göre', () => {
  yakin(annualInflation(100, 140), 40);
});

Deno.test('geçersiz endeks null döner — uydurma rakam gitmez', () => {
  assertEquals(monthlyInflation(0, 100), null);
  assertEquals(monthlyInflation(Number.NaN, 100), null);
  assertEquals(annualInflation(100, Number.NaN), null);
});

Deno.test('mesaj iki rakamı da taşır', () => {
  const m = buildInflationMessage(2.49, 40.12);
  assertEquals(m.title.includes('aylık %2,49'), true, m.title);
  assertEquals(m.title.includes('yıllık %40,12'), true, m.title);
});

Deno.test('yıllık hesaplanamıyorsa yalnız aylık yazılır', () => {
  const m = buildInflationMessage(2.49, null);
  assertEquals(m.title.includes('aylık %2,49'), true);
  assertEquals(m.title.includes('yıllık'), false);
});

Deno.test('mesaj KİŞİYE ÖZEL rakam iddia etmez', () => {
  // Bildirim ulusal rakamı taşır. "Senin portföyün %X" demek uydurma
  // olurdu: kişiye özel hesap sunucuda yok (canlı kur ve tüm geçmiş
  // gerekir). Kullanıcı uygulamayı açtığında reel getiri rozeti karşılıyor.
  const m = buildInflationMessage(2.49, 40.12);
  const s = `${m.title} ${m.body}`.toLowerCase();
  for (const yasak of ['portföyün %', 'senin getirin', 'kazandın']) {
    assertEquals(s.includes(yasak), false, `iddia: ${yasak}`);
  }
});


// ── Uçlar TARİHTEN seçilir, dizi indeksinden değil (2026-09-16) ──────────
//
// Eskiden `seri[12]` "12 ay öncesi" varsayılıyordu. `limit(13)` SATIR
// sayısıdır: seride bir ay eksikse `seri[12]` 13 ay öncesi olur ve bildirim
// yanlış bir yıllık TÜFE taşır. Bu projede tam olarak öyle bir kesinti
// yaşandı (TÜİK Ocak 2026'da baz yılını değiştirdi).

function seri(
  aylar: Array<[string, number]>,
): Array<{ period: string; tufe_index: number }> {
  // Sorgu azalan sırada geliyor; test de o şekli taklit eder.
  return aylar.map(([period, tufe_index]) => ({
    period: `${period}-01`,
    tufe_index,
  }));
}

Deno.test('endeksAyGeri tarihle bulur — tam seri', () => {
  const s = seri([
    ['2026-08', 131.51],
    ['2026-07', 129.0],
    ['2025-08', 100.0],
  ]);
  assertEquals(endeksAyGeri(s, '2026-08', 1), 129.0);
  assertEquals(endeksAyGeri(s, '2026-08', 12), 100.0);
});

Deno.test('EKSİK ay: null döner — komşu satır 12 ay sanılmaz', () => {
  // 2025-08 yok; indeks tabanlı eski kod 2025-07'yi (13 ay öncesi) alır ve
  // yıllık TÜFE'yi olduğundan YÜKSEK gösterirdi.
  const s = seri([
    ['2026-08', 131.51],
    ['2025-07', 98.0],
  ]);
  assertEquals(endeksAyGeri(s, '2026-08', 12), null);
  assertEquals(annualInflation(98.0, 131.51) !== null, true,
    'hesap kendi başına çalışıyor — kapı UÇ SEÇİMİNDE');
});

Deno.test('yıl sınırını doğru geçer — Ocak ayından 12 ay geri', () => {
  const s = seri([
    ['2026-01', 120.0],
    ['2025-01', 100.0],
  ]);
  assertEquals(endeksAyGeri(s, '2026-01', 12), 100.0);
  assertEquals(endeksAyGeri(s, '2026-01', 1), null); // 2025-12 tabloda yok
});

Deno.test('bozuk endeks değeri null sayılır', () => {
  const s = seri([['2026-08', 131.51], ['2025-08', 0]]);
  assertEquals(endeksAyGeri(s, '2026-08', 12), null);
});

// ── Maaş günü birikim hatırlatması (0119) ───────────────────────────────────

Deno.test('birikim: ayın son günü (artık yıl dahil)', () => {
  assertEquals(ayinSonGunu(2026, 2), 28);
  assertEquals(ayinSonGunu(2028, 2), 29);
  assertEquals(ayinSonGunu(2026, 10), 31);
  assertEquals(ayinSonGunu(2026, 4), 30);
});

Deno.test('birikim: ayın içinde yalnız o gün; son günde taşan seçimler de', () => {
  assertEquals(bugununSecimleri(15, 31), [15]);
  // Şubat 28: 28, 29, 30, 31 seçenlerin hepsi bugün.
  assertEquals(bugununSecimleri(28, 28), [28, 29, 30, 31]);
  assertEquals(bugununSecimleri(30, 30), [30, 31]);
  assertEquals(bugununSecimleri(31, 31), [31]);
});

Deno.test('birikim: dönem ve TR ay başı (UTC+3)', () => {
  assertEquals(birikimDonemi(2026, 3), '2026-03-01');
  // 1 Ekim 00:00 TR = 30 Eylül 21:00 UTC — ayın ilk saatlerindeki alım sayılır.
  assertEquals(trAyBasiUtc(2026, 10), '2026-09-30T21:00:00.000Z');
});

Deno.test('birikim: bu ay alımı olan ve zaten hatırlatılan hedef değil', () => {
  assertEquals(
    birikimHedefleri(['a', 'b', 'c', 'd'], new Set(['b']), new Set(['c'])),
    ['a', 'd'],
  );
});

Deno.test('birikim: mesaj rakam ve korku dili taşımaz', () => {
  const m = birikimMesaji();
  const metin = `${m.title} ${m.body}`;
  assertEquals(/\d/.test(metin), false, 'kişiye özel rakam yok');
  assertEquals(/bozul|kaybet|son şans|kaçırma/i.test(metin), false);
});

// ── Premium hediyesi bitiyor (0142) ─────────────────────────────────────────

Deno.test('hediye penceresi: 9–11 gün sonrası', () => {
  const now = new Date('2026-12-01T09:15:00Z');
  const { bas, son } = hediyePenceresi(now);
  assertEquals(bas, '2026-12-10T09:15:00.000Z');
  assertEquals(son, '2026-12-12T09:15:00.000Z');
});

Deno.test('hediye hedefleri: abone ve zaten hatırlatılan çıkar', () => {
  const b = '2026-12-11T00:00:00.000Z';
  const hedef = hediyeHedefleri(
    [
      { user_id: 'a', bitis: b },
      { user_id: 'abone', bitis: b },
      { user_id: 'eski', bitis: b },
      { user_id: 'yeni_hediye', bitis: b },
    ],
    new Set(['abone']),
    // Aynı kullanıcının ÖNCEKİ hediyesi için kayıt yeni hediyeyi durdurmaz.
    new Set([`eski|${b}`, 'yeni_hediye|2026-09-01T00:00:00.000Z']),
  );
  assertEquals(hedef.map((h) => h.user_id), ['a', 'yeni_hediye']);
});

Deno.test('hediye mesajı: TR tarihi, rakam ya da tehdit yok', () => {
  // 21:30 UTC = ertesi gün 00:30 TR → 12 Ocak.
  const m = hediyeMesaji(new Date('2027-01-11T21:30:00Z'));
  assertEquals(m.title, 'Premium hediyen bitiyor');
  assertEquals(m.body.includes('12 Ocak'), true);
  assertEquals(m.body.includes('olduğu gibi kalır'), true);
  assertEquals(hediyeBitisTarihi(new Date('2026-02-28T12:00:00Z')), '28 Şubat');
});

Deno.test('vade penceresi: dün ve bugün, TR takvimi', () => {
  // 2026-11-06 22:30 UTC = 7 Kasım 01:30 TR → bugün 7, dün 6.
  const now = new Date('2026-11-06T22:30:00Z');
  assertEquals(trGunMetni(now), '2026-11-07');
  assertEquals(vadePenceresi(now), { bas: '2026-11-06', son: '2026-11-07' });
  // Yıl sınırı.
  assertEquals(
    vadePenceresi(new Date('2027-01-01T06:30:00Z')),
    { bas: '2026-12-31', son: '2027-01-01' },
  );
});

Deno.test('vade hedefleri: kapalı, yenilenmiş ve bildirilmiş dönem çıkar', () => {
  const d = (id: string, soz: string, bas: string) => ({
    id, sozlesme_id: soz, user_id: `u-${soz}`, baslangic: bas,
  });
  const donemler = [
    d('d1', 's1', '2026-08-07'), // açık, son dönem → hedef
    d('d2', 's2', '2026-08-07'), // sözleşme kapalı
    d('d3', 's3', '2026-08-07'), // yenilenmiş (daha yeni dönem var)
    d('d4', 's4', '2026-08-07'), // zaten bildirildi
  ];
  const acik = new Set(['s1', 's3', 's4']);
  const son = new Map([
    ['s1', '2026-08-07'],
    ['s3', '2026-11-01'],
    ['s4', '2026-08-07'],
  ]);
  const hedef = vadeHedefleri(donemler, acik, son, new Set(['d4']));
  assertEquals(hedef.map((h) => h.id), ['d1']);
});

Deno.test('vade mesajı: tutar, faiz ya da tehdit yok', () => {
  const m = vadeMesaji();
  assertEquals(m.title, 'Mevduatının vadesi doldu');
  assertEquals(m.body, 'Yeni faiz oranını girersen değeri güncel kalır.');
  assertEquals(/\d/.test(m.title + m.body), false);
});

Deno.test('dönem verilirse başlık hangi ayın enflasyonu olduğunu yazar', () => {
  const m = buildInflationMessage(2.49, 40.12, '2026-10');
  assertEquals(m.title, 'Ekim 2026 enflasyonu açıklandı: aylık %2,49 · yıllık %40,12');
  assertEquals(
    buildInflationMessage(2.49, null).title,
    'Enflasyon açıklandı: aylık %2,49',
  );
});

// ── Yıl kapanışı (0191) ─────────────────────────────────────────────────────

Deno.test('yıl kapanışı 31 Aralık 20:00 TR yıl sonu penceresinde', () => {
  // 0191 cron'u: 31 Aralık 17:00 UTC. Pencere dışında fonksiyon susar.
  assertEquals(yilSonuPenceresindeMi(new Date('2026-12-31T17:00:00Z')), true);
});

Deno.test('yıl kapanışı defteri 26 Aralık anından ayrı', () => {
  // Aynı anahtar olsaydı 26 Aralık gönderimi 31 Aralık'ı susturur.
  assertEquals((YIL_KAPANIS as string) === (YIL_SONU as string), false);
});

Deno.test('Premium metni yıllık raporu, ücretsiz metni özeti anlatır', () => {
  const p = yilKapanisMesaji(2026, true);
  const u = yilKapanisMesaji(2026, false);
  assertEquals(p.title, '2026 yıllık raporun hazır');
  assertEquals(u.title, '2026 özetin hazır');
  // Premium kullanıcıya "Premium'da" denmez.
  assertEquals(p.body.includes("Premium'da"), false);
  assertEquals(u.body.includes("Premium'da"), true);
});

Deno.test('ücretsiz metin deneme vaadi vermez', () => {
  // Sunucu deneme hakkını bilmez; hakkı bitmiş kişiye yanlış söz olur.
  const u = yilKapanisMesaji(2026, false);
  assertEquals(/deneme|ücretsiz|7 gün/i.test(u.body + u.title), false);
});
