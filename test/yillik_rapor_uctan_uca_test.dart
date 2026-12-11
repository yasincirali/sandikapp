import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_categories.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/providers/portfolio_provider.dart';
import 'package:portfoy_takip/services/disa_aktarim/rapor_belgeleri.dart';
import 'package:portfoy_takip/services/disa_aktarim/rapor_belgesi.dart';
import 'package:portfoy_takip/services/yillik_rapor.dart';

/// Yıllık rapor uçtan uca (görünürlük turu 2026-12-11, yasin "yap"):
/// Şubat-Mart'ta Premium destesi gerçekleşen kâr raporuyla açılıyor
/// (beyanname dönemi). Bir yılın gerçekçi defteri (kısmi satış, zararlı
/// satış, dövizli ABD satışı, BIST ve ABD temettüsü, başka yıl, silinmiş
/// satır, ortağın satırı) rapordan müşavire giden belgeye kadar aynı
/// sayıları taşımalı; uygulamanın özet kartındaki gerçekleşen kâr da aynı.
Asset _lot(
  String id,
  AssetKind kind, {
  required String ticker,
  required DateTime tarih,
  double qty = 10,
  double fiyat = 100,
  double? satis,
  double kur = 1,
  double? satisKuru,
  double komisyon = 0,
  double temettu = 0,
  String userId = 'u1',
  DateTime? silindi,
  bool abd = false,
}) =>
    Asset(
      id: id,
      userId: userId,
      name: ticker,
      ticker: ticker,
      type: AssetType.hisse,
      subCategory: abd ? StockSubCategory.abd.name : null,
      quantity: qty,
      purchasePrice: fiyat,
      currency: abd ? 'USD' : 'TRY',
      notes: '',
      isManualPrice: false,
      kind: kind,
      sellPrice: satis,
      purchaseFxRate: kur,
      sellFxRate: satisKuru,
      commission: komisyon,
      dividendAmount: temettu,
      addedDate: tarih,
      deletedAt: silindi,
    );

final _yilinDefteri = [
  _lot('b1', AssetKind.buy,
      ticker: 'THYAO.IS',
      qty: 100,
      fiyat: 250,
      komisyon: 10,
      tarih: DateTime(2026, 1, 15)),
  // Kısmi satış, kârlı: 40 × 300 − 40 × 250 − 6 = 1.994
  _lot('s1', AssetKind.sell,
      ticker: 'THYAO.IS',
      qty: 40,
      fiyat: 250,
      satis: 300,
      komisyon: 6,
      tarih: DateTime(2026, 3, 10)),
  // Zararlı satış: 20 × 80 − 20 × 100 − 2 = −402
  _lot('s2', AssetKind.sell,
      ticker: 'ASELS.IS',
      qty: 20,
      fiyat: 100,
      satis: 80,
      komisyon: 2,
      tarih: DateTime(2026, 5, 2)),
  // ABD, dövizli: 5 × 200 × 40 − 5 × 150 × 30 − 1 × 40 = 17.460
  _lot('s3', AssetKind.sell,
      ticker: 'AAPL',
      abd: true,
      qty: 5,
      fiyat: 150,
      kur: 30,
      satis: 200,
      satisKuru: 40,
      komisyon: 1,
      tarih: DateTime(2026, 9, 20)),
  // BIST temettü net 850, %15 → brüt 1.000, stopaj 150
  _lot('d1', AssetKind.dividend,
      ticker: 'THYAO.IS', temettu: 850, tarih: DateTime(2026, 6, 1)),
  // ABD temettü net 16 USD × 40 = 640, %20 → brüt 800, stopaj 160
  _lot('d2', AssetKind.dividend,
      ticker: 'AAPL',
      abd: true,
      kur: 40,
      temettu: 16,
      tarih: DateTime(2026, 8, 15)),
];

final _girmeyenler = [
  _lot('eski', AssetKind.sell,
      ticker: 'THYAO.IS', satis: 500, tarih: DateTime(2025, 12, 31)),
  _lot('silinen', AssetKind.sell,
      ticker: 'THYAO.IS',
      satis: 500,
      tarih: DateTime(2026, 4, 1),
      silindi: DateTime(2026, 4, 2)),
  _lot('ortak', AssetKind.sell,
      ticker: 'THYAO.IS',
      satis: 500,
      userId: 'ortak',
      tarih: DateTime(2026, 4, 1)),
];

double _tl(Object? o) => (o! as TlTutar).deger;

void main() {
  final rapor = yillikRapor(
    lotlar: [..._yilinDefteri, ..._girmeyenler],
    userId: 'u1',
    yil: 2026,
    bistStopajOrani: 0.15,
  );
  final belge = yillikRaporBelgesi(rapor,
      kim: 'test', olusturma: DateTime(2027, 2, 10), bistStopajOrani: 0.15);
  final ozet = {for (final (k, v) in belge.ozet) k: v};
  RaporTablosu tablo(String ad) =>
      belge.tablolar.firstWhere((t) => t.baslik == ad);

  test('rapor: yalnız o yılın, kendi, silinmemiş satırları', () {
    expect(rapor.satislar.length, 3);
    expect(rapor.temettuler.length, 2);
    expect(rapor.gerceklesenKarTry, closeTo(1994 - 402 + 17460, 1e-6));
    expect(rapor.yurtDisiKarTry, closeTo(17460, 1e-6));
    expect(rapor.stopajTry, closeTo(150 + 160, 1e-6));
    expect(rapor.temettuNetTry, closeTo(850 + 640, 1e-6));
    expect(rapor.masrafTry, closeTo(10 + 6 + 2 + 40, 1e-6));
  });

  test('uygulamanın gerçekleşen kâr kartı raporla aynı sayı', () {
    final durum = PortfolioState(assets: _yilinDefteri);
    expect(durum.realizedGainLoss, closeTo(rapor.gerceklesenKarTry, 1e-6));
  });

  test('belge özeti raporla aynı', () {
    expect(_tl(ozet['Gerçekleşen kâr/zarar (satışlar)']),
        closeTo(rapor.gerceklesenKarTry, 1e-6));
    expect(_tl(ozet['  bunun yurt dışı (ABD) hisse kısmı']),
        closeTo(17460, 1e-6));
    expect(_tl(ozet['Temettü (net, ele geçen)']), closeTo(1490, 1e-6));
    expect(_tl(ozet['Temettü stopajı']), closeTo(310, 1e-6));
    expect(_tl(ozet['İşlem masrafları (komisyon)']), closeTo(58, 1e-6));
  });

  test('satış tablosu: satırlar toplamı toplam satırına eşit, ABD işaretli',
      () {
    final t = tablo('Satışlar');
    final karSutunu = t.sutunlar.indexOf('Kâr/zarar (TL)');
    final satirToplami =
        t.satirlar.fold(0.0, (s, r) => s + _tl(r[karSutunu]));
    expect(satirToplami, closeTo(rapor.gerceklesenKarTry, 1e-6));
    expect(_tl(t.toplam![karSutunu]), closeTo(satirToplami, 1e-6));
    final ydSutunu = t.sutunlar.indexOf('Yurt dışı');
    expect([for (final r in t.satirlar) r[ydSutunu]],
        ['Hayır', 'Hayır', 'Evet']);
  });

  test('temettü tablosu: satır stopajları özetteki stopaja eşit', () {
    final t = tablo('Temettüler');
    final stopajSutunu = t.sutunlar.indexOf('Stopaj (TL)');
    final oranSutunu = t.sutunlar.indexOf('Stopaj oranı');
    final satirToplami =
        t.satirlar.fold(0.0, (s, r) => s + _tl(r[stopajSutunu]));
    expect(satirToplami, closeTo(310, 1e-6));
    expect(_tl(t.toplam![stopajSutunu]), closeTo(310, 1e-6));
    expect([for (final r in t.satirlar) r[oranSutunu]], ['%15', '%20']);
  });

  test('BIST oranı bilinmezse belge uydurmaz, ABD stopajı yine yazılır', () {
    final r = yillikRapor(
        lotlar: _yilinDefteri, userId: 'u1', yil: 2026, bistStopajOrani: null);
    final b = yillikRaporBelgesi(r,
        kim: 'test', olusturma: DateTime(2027, 2, 10), bistStopajOrani: null);
    final o = {for (final (k, v) in b.ozet) k: v};
    expect(o['Temettü stopajı'], 'oran bilinmiyor');
    final t = b.tablolar.firstWhere((t) => t.baslik == 'Temettüler');
    final stopajSutunu = t.sutunlar.indexOf('Stopaj (TL)');
    expect(t.satirlar.first[stopajSutunu], isNull);
    expect(_tl(t.satirlar.last[stopajSutunu]), closeTo(160, 1e-6));
  });
}
