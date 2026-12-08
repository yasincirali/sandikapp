import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/models/gecmis_fiyatlar.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart';
import 'package:portfoy_takip/providers/premium_provider.dart';
import 'package:portfoy_takip/services/ozellik_olcumu.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/utils/tr_format.dart';
import 'package:portfoy_takip/widgets/gecmis_fiyatlar.dart';

import 'helpers/kaynak.dart';

/// Ar-Ge 8 Ara 12:05 (tur 34): haftalık seri, kilit/tablo tek sayım,
/// kesilme metni, Dynamic Type iki satır, ölçüm.
Asset _alis(DateTime added) => Asset(
      id: 'a${added.millisecondsSinceEpoch}',
      userId: 'u',
      name: 'THYAO',
      ticker: 'THYAO',
      type: AssetType.hisse,
      quantity: 5,
      purchasePrice: 100,
      currency: 'TRY',
      notes: '',
      isManualPrice: false,
      currentPrice: 100,
      addedDate: added,
      kind: AssetKind.buy,
    );

void main() {
  int ms(DateTime d) => d.millisecondsSinceEpoch;

  /// [n] haftalık nokta, her pazartesi 00:00; ilki 5 Oca 2026 (pzt).
  Map<int, double> haftalik(int n) => {
        for (var i = 0; i < n; i++)
          ms(DateTime(2026, 1, 5 + 7 * i)): 100.0 + i,
      };

  group('haftalık bayrağı', () {
    test('haftalık seri → true; günlük → false; tek satır → false', () {
      expect(gunlukKapanisTablosu(haftalik(20)).haftalik, isTrue);
      final gunluk = {
        for (var i = 0; i < 20; i++) ms(DateTime(2026, 1, 1 + i, 18)): 100.0 + i
      };
      expect(gunlukKapanisTablosu(gunluk).haftalik, isFalse);
      expect(gunlukKapanisTablosu({ms(DateTime(2026, 1, 1)): 1.0}).haftalik,
          isFalse);
    });

    test('hafta sonu boşluklu günlük seri haftalık sayılmaz (medyan 1)', () {
      final s = {
        for (var h = 0; h < 6; h++)
          for (var g = 0; g < 5; g++)
            ms(DateTime(2026, 1, 5 + 7 * h + g, 18)): 100.0 + h * 5 + g
      };
      expect(gunlukKapanisTablosu(s).haftalik, isFalse);
    });

    test('kesildi: 250 günlük nokta → 60 satır, tum 250', () {
      final s = {
        for (var i = 0; i < 250; i++) ms(DateTime(2026, 1, 1 + i, 18)): 100.0 + i
      };
      final t = gunlukKapanisTablosu(s);
      expect(t.satirlar.length, 60);
      expect(t.tum.length, 250);
      expect(t.kesildi, isTrue);
    });
  });

  group('sonAlistanBeri — haftalık satıra bağlanır', () {
    test('alış çarşamba, satır pazartesi: alış haftasının satırı', () {
      final t = gunlukKapanisTablosu(haftalik(10));
      // 14 Oca 2026 Çarşamba, satır 12 Oca (pzt, i=1, fiyat 101).
      final islemler = islemGunleri([_alis(DateTime(2026, 1, 14, 10))]);
      final r = sonAlistanBeri(t.tum, islemler, haftalik: true)!;
      expect(r.gun, DateTime(2026, 1, 14));
      expect(r.pct, closeTo((109 / 101 - 1) * 100, 1e-9));
      // Günlük kuralla eşleşmezdi (14 Oca satır değil).
      expect(sonAlistanBeri(t.tum, islemler), isNull);
    });

    test('alış en yeni satırın haftasındaysa null', () {
      final t = gunlukKapanisTablosu(haftalik(10));
      // son satır 9 Mar (pzt); 11 Mar aynı hafta.
      final islemler = islemGunleri([_alis(DateTime(2026, 3, 11, 10))]);
      expect(sonAlistanBeri(t.tum, islemler, haftalik: true), isNull);
    });
  });

  group('kilit özeti = tablo (tek kaynak)', () {
    test('250 noktalı seri: kilit sayısı 60, en yüksek 60 satırdan', () {
      final s = {
        for (var i = 0; i < 250; i++)
          ms(DateTime(2026, 1, 1 + i, 18)): i == 10 ? 9999.0 : 100.0 + i
      };
      final k = kilitOzeti(s)!;
      expect(k.sayi, 60);
      final tablo = gunlukKapanisTablosu(s).satirlar;
      expect(tablo.map((r) => r.gun), contains(k.enYuksekGun));
    });
  });

  group('GecmisFiyatlarSatiri metinleri', () {
    Future<void> pump(WidgetTester tester, Map<int, double> seri,
        {List<Asset> lotlar = const []}) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          premiumOzellikleriGorunurProvider.overrideWithValue(true),
          premiumKilitliProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          theme: ThemeData(extensions: const [SandikPalette.dark]),
          home: Scaffold(
            body: Center(
              child: GecmisFiyatlarSatiri(
                seri: seri,
                lotlar: lotlar,
                bicim: ayniOndalikFiyatBicimi(150),
                donemEtiketi: '1 yıl',
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('Tablo olarak gör'));
      await tester.pumpAndSettle();
    }

    testWidgets('haftalık, kesilmemiş: alt metin, hafta aralığı, dipnot',
        (tester) async {
      await pump(tester, haftalik(12));
      expect(find.text('1 yıl · 12 haftalık kapanış'), findsOneWidget);
      // En yeni satır 23 Mar (pzt) haftası → "23-27 Mar 2026".
      expect(find.text('23-27 Mar 2026'), findsOneWidget);
      await tester.dragUntilVisible(
          find.text(
              'Her satır o haftanın son fiyatı; değişim bir önceki haftaya göre.'),
          find.byType(ListView),
          const Offset(0, -200));
    });

    testWidgets('haftalık, kesilmiş: "son N haftalık kapanış"', (tester) async {
      await pump(tester, haftalik(80));
      expect(find.text('1 yıl · son 60 haftalık kapanış, en yeni üstte'),
          findsOneWidget);
    });

    testWidgets('haftalık satırda alış etiketi alış haftasının satırında',
        (tester) async {
      await pump(tester, haftalik(8),
          lotlar: [_alis(DateTime(2026, 1, 21, 10))]); // Çarşamba
      expect(find.text('Alış · 5 lot'), findsOneWidget);
      expect(find.textContaining('Son alışın 21 Oca'), findsOneWidget);
    });

    testWidgets('günlük, kesilmemiş: eski metin', (tester) async {
      await pump(tester, {
        for (var i = 0; i < 30; i++) ms(DateTime(2026, 6, 1 + i, 18)): 100.0 + i
      });
      expect(find.text('1 yıl · 30 kapanış, en yeni üstte'), findsOneWidget);
    });
  });

  group('Dynamic Type: iki satır, küçülme yok', () {
    for (final olcek in [2.0, 3.1]) {
      testWidgets('×$olcek: taşma yok, tarih ve fiyat ölçeklenmiyor',
          (tester) async {
        tester.view.physicalSize = const Size(960, 1800);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(
          theme: ThemeData(extensions: const [SandikPalette.light]),
          home: MediaQuery(
            data: MediaQueryData(
                size: const Size(320, 600),
                textScaler: TextScaler.linear(olcek)),
            child: Scaffold(
              body: GecmisFiyatlarTablosu(
                bicim: ayniOndalikFiyatBicimi(312.4),
                satirlar: [
                  GunlukKapanis(
                      gun: DateTime(2026, 11, 6),
                      kapanis: 312.4,
                      degisimPct: 1.25),
                  GunlukKapanis(
                      gun: DateTime(2026, 11, 5),
                      kapanis: 308.54,
                      degisimPct: -0.8),
                ],
              ),
            ),
          ),
        ));
        expect(tester.takeException(), isNull);
        final tarih = find.text('6 Kas 2026');
        expect(tarih, findsOneWidget);
        // Veri satırında FittedBox yok: tarih/fiyat sistem boyunda.
        expect(
            find.ancestor(of: tarih, matching: find.byType(FittedBox)),
            findsNothing);
        final fiyat = find.textContaining('312');
        expect(
            find.ancestor(of: fiyat, matching: find.byType(FittedBox)),
            findsNothing);
        // Fiyat tarihin ALTINDA (iki satır).
        expect(tester.getTopLeft(fiyat).dy,
            greaterThan(tester.getBottomLeft(tarih).dy - 1));
        // Başlık satırı eskisi gibi FittedBox'lı.
        expect(
            find.ancestor(
                of: find.text('Tarih'), matching: find.byType(FittedBox)),
            findsOneWidget);
      });
    }

    testWidgets('×1: satır tek satır (FittedBox düzeni korunur)',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(extensions: const [SandikPalette.light]),
        home: Scaffold(
          body: GecmisFiyatlarTablosu(
            bicim: ayniOndalikFiyatBicimi(312.4),
            satirlar: [
              GunlukKapanis(
                  gun: DateTime(2026, 11, 6), kapanis: 312.4, degisimPct: 1.25),
            ],
          ),
        ),
      ));
      expect(
          find.ancestor(
              of: find.text('6 Kas 2026'), matching: find.byType(FittedBox)),
          findsOneWidget);
    });
  });

  group('ölçüm', () {
    test('say çizimde değil sayfa açılışında; grafikPaylas premium değil', () {
      final src = ekranKaynagiSync('lib/widgets/gecmis_fiyatlar.dart');
      final build = src.substring(
          src.indexOf('Widget build(BuildContext context, WidgetRef ref)'),
          src.indexOf('void _ac('));
      expect(build, isNot(contains('OzellikOlcumu.say')));
      expect(src.substring(src.indexOf('void _ac(')),
          contains('OzellikOlcumu.say(Ozellik.gecmisFiyatlar)'));
      expect(Ozellik.grafikPaylas.premium, isFalse);
      expect(Ozellik.gecmisFiyatlar.premium, isTrue);
    });
  });
}
