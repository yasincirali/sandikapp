// Yıl sonu push'unun alıcı koşulu — istemcideki `RecapData.isMeaningful` eşi.
//
// Çalıştır:
//   deno test --allow-all supabase/tests/yil_ozeti_kosulu_test.ts

import { assertEquals } from 'jsr:@std/assert@1';
import {
  AnlikGoruntu,
  kardaPozisyonVar,
  OZET_LOT_SUTUNLARI,
  ozetCikarMi,
  OzetLotu,
  yilBasiUtc,
} from '../functions/_shared/yil_ozeti_kosulu.ts';

let sira = 0;
const lot = (o: Partial<OzetLotu> = {}): OzetLotu => ({
  id: `l${++sira}`,
  user_id: 'u',
  type: 'hisse',
  ticker: 'AAA.IS',
  name: 'Aaa',
  currency: 'TRY',
  kind: 'buy',
  quantity: 10,
  purchase_price: 100,
  current_price: 100,
  added_date: '2026-10-01T09:00:00Z',
  ...o,
});
const g = (ts: string, toplam = 1000): AnlikGoruntu => ({ ts, data: { hisse: toplam } });

Deno.test('tek görüntü, kârda varlık yok: özet çıkmaz, push gitmez', () => {
  assertEquals(ozetCikarMi([g('2026-10-01T10:00:00Z')], [lot()]), false);
  assertEquals(ozetCikarMi([g('2026-10-01T10:00:00Z')], [lot({ current_price: 90 })]), false);
  assertEquals(ozetCikarMi([], [lot({ current_price: 90 })]), false);
});

Deno.test('tek görüntü ama kârda varlık var: çıkar (bestAsset)', () => {
  assertEquals(ozetCikarMi([g('2026-10-01T10:00:00Z')], [lot({ current_price: 101 })]), true);
});

Deno.test('iki görüntü: değişim hesaplanır, çıkar (changePct)', () => {
  const iki = [g('2026-10-01T10:00:00Z'), g('2026-10-02T10:00:00Z', 900)];
  assertEquals(ozetCikarMi(iki, [lot({ current_price: 90 })]), true);
});

Deno.test('iki görüntü ama ortalama sermaye pozitif değil: değişim yok', () => {
  // İlk görüntüden hemen sonra tamamı satılmış; payda sıfırın altında.
  const iki = [g('2026-10-01T10:00:00Z', 100), g('2026-11-01T10:00:00Z', 0)];
  const defter = [
    lot({ current_price: 90 }),
    lot({ kind: 'sell', quantity: 10, sell_price: 90, added_date: '2026-10-01T11:00:00Z' }),
  ];
  assertEquals(ozetCikarMi(iki, defter), false);
});

Deno.test('beş AYRI gün yeter; aynı günün beş kaydı bir gündür (TR günü)', () => {
  const bes = [1, 2, 3, 4, 5].map((n) => g(`2026-10-0${n}T10:00:00Z`, 0));
  assertEquals(ozetCikarMi(bes, [lot({ current_price: 90 })]), true);
  assertEquals(ozetCikarMi(bes.slice(0, 4), [lot({ current_price: 90 })]), false);
  const ayni = [1, 2, 3, 4, 5].map((n) => g(`2026-10-01T1${n}:00:00Z`, 0));
  assertEquals(ozetCikarMi(ayni, [lot({ current_price: 90 })]), false);
});

Deno.test('boş görüntü sayılmaz (istemci de atar)', () => {
  const bos = [1, 2, 3, 4, 5].map((n) => ({ ts: `2026-10-0${n}T10:00:00Z`, data: {} }));
  assertEquals(ozetCikarMi(bos, [lot({ current_price: 90 })]), false);
});

Deno.test('kâr: komisyon maliyete girer, satılan ve silinen sayılmaz', () => {
  assertEquals(kardaPozisyonVar([lot({ current_price: 101, commission: 20 })]), false);
  assertEquals(kardaPozisyonVar([
    lot({ current_price: 150 }),
    lot({ kind: 'sell', added_date: '2026-10-02T09:00:00Z' }),
  ]), false);
  assertEquals(kardaPozisyonVar([lot({ current_price: 150, kind: 'delete_log' })]), false);
  assertEquals(
    kardaPozisyonVar([lot({ current_price: 150, deleted_at: '2026-10-02T09:00:00Z' })]),
    false,
  );
  // Maliyeti olmayan varlık "kârda" sayılmaz (gainLossPercentage = 0).
  assertEquals(kardaPozisyonVar([lot({ purchase_price: 0, current_price: 150 })]), false);
});

Deno.test('kâr lot lot değil POZİSYON bazında, yürüyen ortalamayla', () => {
  // Biri kârda biri zararda iki lot: pozisyon toplamı zararda.
  assertEquals(kardaPozisyonVar([
    lot({ purchase_price: 80, current_price: 100 }),
    lot({ purchase_price: 140, current_price: 100, added_date: '2026-10-05T09:00:00Z' }),
  ]), false);
  // Tamamı satılıp yeniden alınan: eski ucuz alım ortalamaya karışmaz.
  assertEquals(kardaPozisyonVar([
    lot({ purchase_price: 10 }),
    lot({ kind: 'sell', added_date: '2026-10-02T09:00:00Z' }),
    lot({ purchase_price: 110, current_price: 100, added_date: '2026-10-03T09:00:00Z' }),
  ]), false);
  // Fon kodu önekli/öneksiz tek pozisyondur.
  assertEquals(kardaPozisyonVar([
    lot({ type: 'fon', ticker: 'AFT', purchase_price: 80 }),
    lot({
      type: 'fon', ticker: 'TEFAS:AFT', purchase_price: 140, added_date: '2026-10-05T09:00:00Z',
    }),
  ]), false);
});

Deno.test('yıl başı TR gece yarısıdır', () => {
  assertEquals(yilBasiUtc(2026), '2025-12-31T21:00:00.000Z');
});

const oku = (yol: string) => Deno.readTextFile(new URL(yol, import.meta.url));

Deno.test('istemci kuralı değişirse bu test kırılır (iki yer birlikte değişir)', async () => {
  const dart = (await oku('../../lib/services/recap_service.dart')).replace(/\s+/g, ' ');
  assertEquals(
    dart.includes(
      'bool get isMeaningful => changePct != null || bestAsset != null || trackedDays >= 5;',
    ),
    true,
  );
});

Deno.test('gönderim yolu koşulu kullanır ve koşulun okuduğu sütunları çeker', async () => {
  const kaynak = await oku('../functions/calendar-nudge/index.ts');
  const govde = kaynak.slice(kaynak.indexOf('async function yilSonuAni('));
  assertEquals(govde.includes('await ozetiCikanlar(admin, yil,'), true);
  assertEquals(kaynak.includes('.select(OZET_LOT_SUTUNLARI)'), true);
  for (const s of Object.keys(lot({
    purchase_fx_rate: 1, sell_price: 1, sell_fx_rate: 1, commission: 0,
    dividend_amount: 0, deleted_at: null, sozlesme_id: null, sub_category: null,
  }))) {
    assertEquals(OZET_LOT_SUTUNLARI.split(', ').includes(s), true, s);
  }
});
