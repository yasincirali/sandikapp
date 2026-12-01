@Tags(['gorsel'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoy_takip/main.dart' show SandikApp;
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/models/kosul_alarmi.dart';
import 'package:portfoy_takip/models/price_alert.dart';
import 'package:portfoy_takip/models/seviye_alarmi.dart';
import 'package:portfoy_takip/models/yuzde_alarmi.dart';
import 'package:portfoy_takip/providers/kosul_alarmi_provider.dart';
import 'package:portfoy_takip/providers/portfolio_provider.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart';
import 'package:portfoy_takip/providers/price_alert_provider.dart';
import 'package:portfoy_takip/providers/seviye_alarmi_provider.dart';
import 'package:portfoy_takip/providers/yuzde_alarmi_provider.dart';
import 'package:portfoy_takip/screens/price_alerts_screen.dart';
import 'package:portfoy_takip/services/db_logger.dart';
import 'package:portfoy_takip/services/gosterge_degeri.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Premium parlatma (2026-12-01) önce/sonra karesi: Alarmlarım'da koşul
/// alarmının şu anki değeri ve çalmış gösterge alarmında "Yeniden kur".
/// Assert etmez; `gorsel` etiketi varsayılanda atlanır.
///   flutter test --run-skipped --dart-define=ON_EK=sonra \
///     test/premium_parlatma_gorsel_test.dart
const _onEk = String.fromEnvironment('ON_EK', defaultValue: 'sonra');
const _cikti = String.fromEnvironment('CIKTI', defaultValue: 'build/gorsel');
final _simdi = DateTime(2026, 12, 1, 14, 0);

class _F extends PriceAlertsNotifier {
  @override
  Future<List<PriceAlert>> build() async => const [];
}

class _Y extends YuzdeAlarmlariNotifier {
  @override
  Future<List<YuzdeAlarmi>> build() async => const [];
}

class _G extends GostergeAlarmlariNotifier {
  @override
  Future<List<GostergeAlarmi>> build() async => [
        GostergeAlarmi(
          id: 'g1',
          userId: 'u1',
          symbol: 'TUPRS.IS',
          label: 'Tüpraş',
          gosterge: GostergeKodu.ema50,
          yon: SeviyeYon.yukari,
          triggeredAt: _simdi.subtract(const Duration(hours: 2)),
          createdAt: DateTime(2026, 11, 2),
        ),
      ];
}

class _C extends CizimAlarmlariNotifier {
  @override
  Future<List<CizimAlarmi>> build() async => const [];
}

class _K extends KosulAlarmlariNotifier {
  @override
  Future<List<KosulAlarmi>> build() async => [
        KosulAlarmi(
          id: 'k1',
          userId: 'u1',
          symbol: 'THYAO.IS',
          label: "THYAO · RSI 30'un altına inerse",
          kaynak: 'yerlesik',
          gosterge: 'rsi',
          parametreler: const {'periyot': 14},
          cizgi: 'RSI',
          karsi: 'esik',
          esik: 30,
          yon: SeviyeYon.asagi,
          tekrar: true,
          createdAt: DateTime(2026, 11, 20),
        ),
      ];
}

class _P extends PortfolioNotifier {
  @override
  Future<PortfolioState> build() async => PortfolioState(assets: [
        Asset(
          id: 'a',
          userId: 'u1',
          name: 'Türk Hava Yolları',
          ticker: 'THYAO.IS',
          type: AssetType.hisse,
          quantity: 10,
          purchasePrice: 280,
          currency: 'TRY',
          notes: '',
          isManualPrice: false,
          currentPrice: 312.4,
          addedDate: DateTime(2026, 1, 1),
        ),
      ]);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
    final dm = FontLoader(kSandikFontFamily);
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      dm.addFont(rootBundle.load('assets/fonts/DMSans-$w.ttf'));
    }
    await dm.load();
    final ikon = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await ikon.load();
    DbLogger.silentInTests = true;
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initPreferencesCache();
  });

  final seri = [
    for (var i = 120; i >= 1; i--)
      (
        _simdi.subtract(Duration(days: i)).millisecondsSinceEpoch,
        330 - (120 - i) * 0.3 + (i % 4 == 0 ? 2.5 : -1.2),
      )
  ];

  for (final olcek in [1.0, 2.0]) {
    final ad = 'alarmlarim_${olcek.toStringAsFixed(1)}x';
    testWidgets(ad, (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 1000 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      const k = ValueKey('kok');
      await tester.pumpWidget(ProviderScope(
        overrides: [
          priceAlertsProvider.overrideWith(_F.new),
          yuzdeAlarmlariProvider.overrideWith(_Y.new),
          gostergeAlarmlariProvider.overrideWith(_G.new),
          cizimAlarmlariProvider.overrideWith(_C.new),
          kosulAlarmlariProvider.overrideWith(_K.new),
          portfolioProvider.overrideWith(_P.new),
          gostergeSerisiProvider.overrideWith((ref, s) async => seri),
          premiumKilitliProvider.overrideWithValue(false),
          alarmSaatProvider.overrideWithValue(() => _simdi),
        ],
        child: RepaintBoundary(
          key: k,
          child: MediaQuery(
            data: MediaQueryData(
                size: const Size(390, 1000),
                textScaler: TextScaler.linear(olcek)),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: SandikApp.buildTheme(SandikPalette.dark, Brightness.dark),
              home: const PriceAlertsScreen(),
            ),
          ),
        ),
      ));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.runAsync(() async {
        final b = tester.renderObject<RenderRepaintBoundary>(find.byKey(k));
        final img = await b.toImage(pixelRatio: 2.0);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        Directory(_cikti).createSync(recursive: true);
        File('$_cikti/${_onEk}_$ad.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 1));
    });
  }
}
