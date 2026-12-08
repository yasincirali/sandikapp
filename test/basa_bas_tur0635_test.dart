import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoy_takip/config/pref_keys.dart';
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/models/user_model.dart';
import 'package:portfoy_takip/providers/auth_provider.dart';
import 'package:portfoy_takip/providers/portfolio_provider.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart';
import 'package:portfoy_takip/providers/premium_provider.dart';
import 'package:portfoy_takip/screens/asset_detail_screen.dart';
import 'package:portfoy_takip/screens/portfolio_screen.dart';
import 'package:portfoy_takip/widgets/basa_bas_satiri.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ar-Ge 2026-12-08 #1-#3: varlık sayfası ve Portföy paneli aynı
/// temettü dahil başa baş sayısını söyler; satır-içi kip; yakınlık metni.
const _uid = 'user-1';

/// 10 × ₺250 maliyet, fiyat [fiyat]; [temettu] TL.
Asset _lot(double fiyat, {bool temettuSatiri = false, double temettu = 0}) =>
    Asset(
      id: temettuSatiri ? 'd' : 'a',
      userId: _uid,
      name: 'THYAO',
      ticker: 'THYAO.IS',
      type: AssetType.hisse,
      quantity: temettuSatiri ? 0 : 10,
      purchasePrice: temettuSatiri ? 0 : 250,
      currency: 'TRY',
      notes: '',
      isManualPrice: true,
      currentPrice: fiyat,
      addedDate: DateTime(2026, 3, 14),
      kind: temettuSatiri ? AssetKind.dividend : AssetKind.buy,
      dividendAmount: temettu,
    );

class _FakeAuth extends AuthNotifier {
  @override
  Future<AppUser?> build() async => AppUser(
        id: _uid,
        email: 'test@example.com',
        displayName: 'Test',
        createdAt: DateTime(2026, 1, 1),
      );
}

class _FakePortfolio extends PortfolioNotifier {
  _FakePortfolio(this._a);
  final List<Asset> _a;
  @override
  Future<PortfolioState> build() async =>
      PortfolioState(assets: _a, usdTry: 42, eurTry: 46, gbpTry: 54);
}

class _FakePartners extends PartnersNotifier {
  @override
  Future<List<PartnerAccount>> build() async => const [];
}

List<Override> _ov(List<Asset> a) => [
      authProvider.overrideWith(_FakeAuth.new),
      portfolioProvider.overrideWith(() => _FakePortfolio(a)),
      partnersProvider.overrideWith(_FakePartners.new),
      premiumOzellikleriGorunurProvider.overrideWithValue(true),
      premiumKilitliProvider.overrideWithValue(false),
    ];

Future<void> _portfoy(WidgetTester t, List<Asset> a) async {
  t.view.physicalSize = const Size(390 * 3, 1400 * 3);
  t.view.devicePixelRatio = 3.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: _ov(a),
    child: MaterialApp(theme: ThemeData.dark(), home: const PortfolioScreen()),
  ));
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
  await t.tap(find.byIcon(Icons.keyboard_arrow_down_rounded).first);
  await t.pumpAndSettle();
}

Future<void> _varlik(WidgetTester t, List<Asset> a) async {
  t.view.physicalSize = const Size(390 * 3, 4000 * 3);
  t.view.devicePixelRatio = 3.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: _ov(a),
    child: MaterialApp(
      theme: ThemeData.dark(),
      home: AssetDetailScreen(asset: a.first, showBackButton: true),
    ),
  ));
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
}

Future<void> _satir(WidgetTester t, double olcek) async {
  t.view.physicalSize = const Size(390 * 3, 800 * 3);
  t.view.devicePixelRatio = 3.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [
      premiumOzellikleriGorunurProvider.overrideWithValue(true),
      premiumKilitliProvider.overrideWithValue(false),
    ],
    child: MaterialApp(
      theme: ThemeData.dark(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(olcek)),
        child: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: BasaBasSatiri(
                oran: 25,
                kaynak: 'varlik_basa_bas',
                temettuDahil: true,
                satirIci: true),
          ),
        ),
      ),
    ),
  ));
  await t.pump();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
    SharedPreferences.setMockInitialValues({PrefKeys.yatayGrafikIpucu: true});
    await initPreferencesCache();
  });

  // Maliyet 2500, değer 2000, temettü 100 → net 2400 → %20 (temettüsüz %25).
  final temettulu = [
    _lot(200),
    _lot(200, temettuSatiri: true, temettu: 100),
  ];

  testWidgets('Portföy paneli: temettü dahil etiket + %20', (t) async {
    await _portfoy(t, temettulu);
    expect(find.text('Başa baş için (temettü dahil)'), findsOneWidget);
    expect(find.text('%20 yükselmeli'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('varlık sayfası: panelle aynı %20 ve temettü dahil etiket',
      (t) async {
    await _varlik(t, temettulu);
    expect(find.textContaining('Başa baş için (temettü dahil)',
        findRichText: true), findsOneWidget);
    expect(find.textContaining('%20 yükselmeli', findRichText: true),
        findsOneWidget);
    expect(find.textContaining('%25', findRichText: true), findsNothing);
    expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('varlık sayfası: temettüsüz etiket eski, %25', (t) async {
    await _varlik(t, [_lot(200)]);
    expect(find.textContaining('temettü dahil', findRichText: true),
        findsNothing);
    expect(find.textContaining('Başa baş için %25 yükselmeli',
        findRichText: true), findsOneWidget);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('varlık sayfası: temettü zararı karşılıyorsa satır yok',
      (t) async {
    await _varlik(t, [_lot(200), _lot(200, temettuSatiri: true, temettu: 500)]);
    expect(find.byType(BasaBasSatiri), findsNothing);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('oran < 1: "Başa başa %0,42 kaldı"; 25: eski metin', (t) async {
    // 2500 → 2489,5: %0,42.
    await _portfoy(t, [_lot(248.95)]);
    expect(find.text('Başa başa %0,42 kaldı'), findsOneWidget);
    expect(find.textContaining('yükselmeli'), findsNothing);
    expect(find.bySemanticsLabel('Başa başa %0,42 kaldı'), findsOneWidget);
  });

  testWidgets('oran 25: eski metin ve anlam cümlesi', (t) async {
    await _portfoy(t, [_lot(200)]);
    expect(find.text('%25 yükselmeli'), findsOneWidget);
    expect(find.bySemanticsLabel('Başa baş için %25 yükselmeli'),
        findsOneWidget);
  });

  for (final olcek in [1.0, 3.1]) {
    testWidgets('satirIci ×$olcek: taşma yok, bayrak ikonu var', (t) async {
      await _satir(t, olcek);
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
      expect(find.textContaining('%25 yükselmeli', findRichText: true),
          findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
