import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/models/ozel_gosterge.dart';
import 'package:portfoy_takip/providers/ozel_gosterge_provider.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart'
    show premiumKilitliProvider;
import 'package:portfoy_takip/screens/ozel_gosterge_screen.dart';
import 'package:portfoy_takip/services/gosterge_betigi/betik.dart';
import 'package:portfoy_takip/services/gosterge_betigi/katalog.dart';
import 'package:portfoy_takip/widgets/kosul_alarmi_sheet.dart'
    show grafikKosulAdayi;

import 'helpers/kaynak.dart';

/// Ar-Ge 2026-12-07 tur 28 (Göstergelerim + düzenleyici): şablondan açılıp
/// dokunulmadan çıkış sormaz, önizleme metni aralığı söyler, kilitli sayfa
/// neyin serbest olduğunu yazar, gösterge zili üç grafik yüzeyinde aynı.
class _Bos extends OzelGostergelerNotifier {
  @override
  Future<List<OzelGosterge>> build() async => const [];
}

BetikVerisi _veri() => BetikVerisi.yalnizKapanis(
      [for (var i = 0; i < 120; i++) i.toDouble()],
      [for (var i = 0; i < 120; i++) 100.0 + (i % 17)],
    );

void _buyukEkran(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Widget _uygulama(Widget ekran, {bool kilitli = false}) => ProviderScope(
      overrides: [
        ozelGostergelerProvider.overrideWith(_Bos.new),
        premiumKilitliProvider.overrideWithValue(kilitli),
      ],
      child: MaterialApp(home: ekran),
    );

void main() {
  group('#1 şablondan açılan düzenleyici', () {
    Future<NavigatorState> ac(WidgetTester tester) async {
      _buyukEkran(tester);
      await tester.pumpWidget(_uygulama(const Scaffold(body: SizedBox())));
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute<void>(
          builder: (_) => OzelGostergeEditorScreen(
              sablon: kBetikSablonlari.first, onizleme: _veri())));
      await tester.pumpAndSettle();
      expect(find.text(kBetikSablonlari.first.adTr), findsWidgets,
          reason: 'şablon adı forma yazıldı');
      return nav;
    }

    testWidgets('dokunmadan geri: diyalog yok, sayfa kapanır',
        (tester) async {
      final nav = await ac(tester);
      await nav.maybePop();
      await tester.pumpAndSettle();
      expect(find.text('Değişiklikler kaydedilmedi'), findsNothing);
      expect(find.byType(OzelGostergeEditorScreen), findsNothing);
    });

    testWidgets('kod değişince geri sorar', (tester) async {
      final nav = await ac(tester);
      await tester.enterText(find.byType(TextField).at(1), 'plot(close)');
      await tester.pumpAndSettle();
      await nav.maybePop();
      await tester.pumpAndSettle();
      expect(find.text('Değişiklikler kaydedilmedi'), findsOneWidget);
    });
  });

  testWidgets('#2 önizleme verisi yokken aralık metni', (tester) async {
    _buyukEkran(tester);
    await tester.pumpWidget(_uygulama(
        OzelGostergeEditorScreen(sablon: kBetikSablonlari.first)));
    await tester.pump();
    expect(
        find.text('Bu aralıkta önizleme için yeterli çubuk yok. '
            'Grafikte daha uzun bir aralık seç.'),
        findsOneWidget);
  });

  group('#3 kilitli Göstergelerim satırı', () {
    const satir = 'Yaz, şablonları dene, kendi grafiğinde önizle. '
        'Kaydedip grafikte tutmak Premium.';
    testWidgets('kilitliyken kilit simgesi + satır', (tester) async {
      _buyukEkran(tester);
      await tester.pumpWidget(_uygulama(
          const Scaffold(body: OzelGostergeListesi(kilitli: true)),
          kilitli: true));
      await tester.pump();
      expect(find.text(satir), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    });

    testWidgets('Premium kullanıcıda yok', (tester) async {
      _buyukEkran(tester);
      await tester.pumpWidget(_uygulama(
          const Scaffold(body: OzelGostergeListesi(kilitli: true))));
      await tester.pump();
      expect(find.text(satir), findsNothing);
    });
  });

  group('#4 gösterge zili tam ekran ve katmanlı grafikte', () {
    Asset varlik(String ticker, AssetType tur) => Asset(
        id: 'a',
        userId: 'u',
        name: ticker,
        ticker: ticker,
        type: tur,
        quantity: 1,
        purchasePrice: 1,
        currency: 'TRY',
        notes: '',
        currentPrice: 300);

    test('aday: hisse var, mevduat yok', () {
      final a = grafikKosulAdayi(varlik('THYAO', AssetType.hisse), 300);
      expect(a?.sembol, isNotNull);
      expect(a?.guncelFiyat, 300);
      expect(grafikKosulAdayi(varlik('X', AssetType.mevduat), 1), isNull);
    });

    test('iki yüzey de onBildirim geçiyor (aynı aday kuralı)', () {
      for (final yol in [
        'lib/screens/tam_ekran_grafik_screen.dart',
        'lib/widgets/katmanli_fiyat_grafigi.dart',
      ]) {
        final k = ekranKaynagiSync(yol);
        expect(k, contains('grafikKosulAdayi('), reason: yol);
        expect(k, contains('onBildirim: aday == null'), reason: yol);
        expect(k, contains('kosulAlarmiKurAkisi('), reason: yol);
      }
    });
  });
}
