// Yıl sonu özetinin Profil'de ÇIKIP ÇIKMAYACAĞI — sunucu eşi.
//
// ## Neden (2026-12-26)
// 26 Aralık push'u "portföyünde satır olan" herkese gitti; oysa istemci afişi
// yalnız `RecapData.isMeaningful` iken çizer. Verisi az olan kullanıcı "özetin
// hazır" bildirimine dokunup boş bir Profil'e düşüyordu.
//
// ## Değişmez
// Kural `lib/services/recap_service.dart` ile aynıdır, orası değişirse burası
// da değişir:
//
//   isMeaningful = changePct != null || bestAsset != null || trackedDays >= 5
//
//   · trackedDays: yılbaşından beri anlık görüntü olan ayrı gün sayısı,
//   · changePct: en az iki görüntü ve pozitif ortalama sermaye
//     (`paraAgirlikliGetiriPct` yalnız sermaye <= 0 iken null döner),
//   · bestAsset: maliyeti belli ve kârda olan en az bir AÇIK pozisyon.
//
// ## Bilinen fark
// Fiyat burada `assets.current_price`'tır (uygulamanın son yazdığı). Uygulama
// açılışta önce aynı son bilinen fiyatla hesaplar; arada fiyatı yalnız
// başka bir cihaz ya da ortak güncellediyse sınırdaki pozisyon ayrışabilir.
// Uzaktan ayar (`recap_enabled`) sunucudan görülmez, burada denetlenmez.

import { pozisyonAnahtari, PozisyonLot } from './positions.ts';

/// `trackedDays` eşiği — `RecapData.isMeaningful`.
const ESIK_GUN = 5;
const EPSILON = 1e-7;
const TR_OFSET_MS = 3 * 60 * 60 * 1000;
const GUN_MS = 24 * 60 * 60 * 1000;

export interface OzetLotu extends PozisyonLot {
  purchase_price?: number | null;
  current_price?: number | null;
  purchase_fx_rate?: number | null;
  sell_price?: number | null;
  sell_fx_rate?: number | null;
  commission?: number | null;
  dividend_amount?: number | null;
  deleted_at?: string | null;
  sozlesme_id?: string | null;
}

/// `assets`'ten çekilmesi gereken sütunlar ([OzetLotu]). Eksik sütun sessizce
/// `undefined` olur ve koşul yanlış çıkar.
export const OZET_LOT_SUTUNLARI =
  'id, user_id, type, ticker, name, sub_category, currency, quantity, kind, added_date, '
  + 'purchase_price, current_price, purchase_fx_rate, sell_price, sell_fx_rate, commission, '
  + 'dividend_amount, deleted_at, sozlesme_id';

export interface AnlikGoruntu {
  ts: string;
  data: unknown;
}

const sayi = (v: unknown, yedek = 0): number => {
  if (v === null || v === undefined) return yedek;
  const n = Number(v);
  return Number.isFinite(n) ? n : yedek;
};
const zaman = (v: string | null | undefined): number => new Date(v ?? NaN).getTime();

/// Özet yılının başlangıcı: 1 Ocak 00:00 TR (istemci: `DateTime(yil, 1, 1)`).
export function yilBasiUtc(yil: number): string {
  return new Date(Date.UTC(yil, 0, 1) - TR_OFSET_MS).toISOString();
}

/// Dart `isActive`: silinmiş lot ve mezar taşı hiçbir hesaba girmez.
const surenLot = (l: OzetLotu) => !l.deleted_at && (l.kind ?? 'buy') !== 'delete_log';

/// Dart `getiriAkisi`: portföye giren para +, çıkan −  (TRY).
function getiriAkisi(l: OzetLotu): number {
  const kur = sayi(l.purchase_fx_rate, 1);
  const adet = sayi(l.quantity);
  const komisyon = sayi(l.commission);
  switch (l.kind ?? 'buy') {
    case 'sell': {
      const birim = sayi(l.sell_price, sayi(l.purchase_price));
      return -((adet * birim - komisyon) * sayi(l.sell_fx_rate, kur));
    }
    case 'dividend':
      return -(sayi(l.dividend_amount) * kur);
    default:
      return (adet * sayi(l.purchase_price) + komisyon) * kur;
  }
}

/// `changePct != null` koşulu.
export function degisimHesaplanir(
  goruntuler: Array<{ ms: number; toplam: number }>,
  lotlar: OzetLotu[],
): boolean {
  if (goruntuler.length < 2) return false;
  const sirali = [...goruntuler].sort((a, b) => a.ms - b.ms);
  const bas = sirali[0];
  const son = sirali[sirali.length - 1];
  const sure = son.ms - bas.ms;
  let sermaye = bas.toplam;
  for (const l of lotlar) {
    if (!surenLot(l)) continue;
    const ms = zaman(l.added_date);
    if (!(ms > bas.ms && ms <= son.ms)) continue;
    sermaye += getiriAkisi(l) * (sure <= 0 ? 0 : (son.ms - ms) / sure);
  }
  return sermaye > 0;
}

/// Pozisyon kimliği: [pozisyonAnahtari] + istemcinin iki eki. Fon kodunun
/// önekli/öneksiz yazımı tek pozisyondur (Dart `kanonikTicker`); BES'te
/// sözleşme ayrı pozisyondur (Dart `positionKey`).
function anahtar(l: OzetLotu): string {
  const fon = l.type === 'fon' || l.type === 'bes';
  const kok = pozisyonAnahtari(
    fon ? { ...l, ticker: (l.ticker ?? '').trim().replace(/^TEFAS:/i, '') } : l,
  );
  return l.type === 'bes' ? `${kok}|soz:${(l.sozlesme_id ?? '').trim().toLowerCase()}` : kok;
}

/// `bestAsset != null` koşulu: maliyeti belli, kârda bir açık pozisyon.
/// Maliyet istemcideki gibi YÜRÜYEN ortalama (`_yuruyenOrtalama`).
export function kardaPozisyonVar(lotlar: OzetLotu[]): boolean {
  const gruplar = new Map<string, OzetLotu[]>();
  for (const l of lotlar) {
    if (!surenLot(l)) continue;
    const k = anahtar(l);
    const g = gruplar.get(k);
    if (g) g.push(l);
    else gruplar.set(k, [l]);
  }
  for (const g of gruplar.values()) {
    const alimlar = g.filter((l) => (l.kind ?? 'buy') === 'buy');
    if (alimlar.length === 0) continue;
    const hareketler = g.filter((l) => l.kind !== 'dividend').sort((a, b) =>
      zaman(a.added_date) - zaman(b.added_date)
      || Number(a.kind === 'sell') - Number(b.kind === 'sell')
    );
    let adet = 0;
    let maliyet = 0;
    let tutarli = true;
    for (const l of hareketler) {
      const q = sayi(l.quantity);
      if (l.kind !== 'sell') {
        adet += q;
        maliyet += q * sayi(l.purchase_price);
        continue;
      }
      if (q > adet + EPSILON) tutarli = false;
      const kalan = adet - q;
      maliyet = kalan <= EPSILON ? 0 : maliyet * (kalan / adet);
      adet = kalan <= EPSILON ? 0 : kalan;
    }
    const alinan = alimlar.reduce((t, l) => t + sayi(l.quantity), 0);
    const net = alinan
      - g.reduce((t, l) => t + (l.kind === 'sell' ? sayi(l.quantity) : 0), 0);
    if (net <= EPSILON) continue;
    // Tarihi tutarsız defter: istemci tüm alımların ortalamasına düşer.
    const ortalama = tutarli && adet > EPSILON
      ? maliyet / adet
      : alimlar.reduce((t, l) => t + sayi(l.quantity) * sayi(l.purchase_price), 0) / alinan;
    // Satış komisyonu açık pozisyonun maliyetine girmez; alım ve temettü girer.
    const komisyon = g.reduce((t, l) => t + (l.kind === 'sell' ? 0 : sayi(l.commission)), 0);
    const enYeni = alimlar.reduce((a, b) => zaman(b.added_date) > zaman(a.added_date) ? b : a);
    const toplamMaliyet = net * ortalama + komisyon;
    if (toplamMaliyet > 0 && net * sayi(enYeni.current_price) > toplamMaliyet) return true;
  }
  return false;
}

/// Tek kullanıcının özeti Profil'de çıkar mı? Girdi yalnız o kullanıcının
/// satırları olmalı; [goruntuler] özet yılının başından beri ([yilBasiUtc]).
export function ozetCikarMi(goruntuler: AnlikGoruntu[], lotlar: OzetLotu[]): boolean {
  const gecerli: Array<{ ms: number; toplam: number }> = [];
  for (const g of goruntuler) {
    const ms = zaman(g.ts);
    if (!Number.isFinite(ms) || typeof g.data !== 'object' || g.data === null) continue;
    // İstemci boş görüntüyü atar (`fetchSnapshots`).
    const degerler = Object.values(g.data).filter((v): v is number => typeof v === 'number');
    if (degerler.length === 0) continue;
    gecerli.push({ ms, toplam: degerler.reduce((a, b) => a + b, 0) });
  }
  const gunler = new Set(gecerli.map((g) => Math.floor((g.ms + TR_OFSET_MS) / GUN_MS)));
  return gunler.size >= ESIK_GUN
    || degisimHesaplanir(gecerli, lotlar)
    || kardaPozisyonVar(lotlar);
}
