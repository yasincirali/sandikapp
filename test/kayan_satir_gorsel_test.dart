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
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/main.dart' show SandikApp;
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_categories.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/models/ohlc.dart';
import 'package:portfoy_takip/models/portfoy.dart';
import 'package:portfoy_takip/models/user_model.dart';
import 'package:portfoy_takip/models/watchlist_item.dart';
import 'package:portfoy_takip/providers/add_asset_form_provider.dart';
import 'package:portfoy_takip/providers/auth_provider.dart';
import 'package:portfoy_takip/providers/portfolio_provider.dart';
import 'package:portfoy_takip/providers/portfoy_provider.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart';
import 'package:portfoy_takip/providers/premium_provider.dart';
import 'package:portfoy_takip/providers/price_alert_provider.dart';
import 'package:portfoy_takip/providers/watchlist_provider.dart';
import 'package:portfoy_takip/screens/add_asset_screen.dart';
import 'package:portfoy_takip/screens/add_watchlist_screen.dart';
import 'package:portfoy_takip/screens/all_transactions_screen.dart';
import 'package:portfoy_takip/screens/asset_detail_screen.dart';
import 'package:portfoy_takip/screens/tam_ekran_grafik_screen.dart';
import 'package:portfoy_takip/services/db_logger.dart';
import 'package:portfoy_takip/services/mum_verisi.dart';
import 'package:portfoy_takip/services/price_alert_service.dart';
import 'package:portfoy_takip/services/remote_config_service.dart';
import 'package:portfoy_takip/services/symbol_search_service.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/alarm_kur_sheet.dart';
import 'package:portfoy_takip/widgets/alarm_seridi.dart';
import 'package:portfoy_takip/widgets/portfoy_secici.dart';
import 'package:portfoy_takip/widgets/quick_adjust_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Yana kayan satırların hepsi GERÇEK ekranında (yasin 2026-12-27:
/// "pill'lerin en sağında bir gariplik var, bu tarz tüm komponentleri
/// incele"). Assert etmez, `build/gorsel/kayan_satir/` altına PNG döker:
///   flutter test --run-skipped test/kayan_satir_gorsel_test.dart
///
/// Sayılar DEMO'dur.
const _uid = 'u1';

Asset _lot(String id, String ticker, AssetType tur,
        {String? ad,
        double adet = 1000,
        String para = 'TRY',
        String? alt,
        String birim = 'piece',
        DateTime? tarih,
        DateTime? silindi}) =>
    Asset(
      id: id,
      userId: _uid,
      name: ad ?? ticker,
      ticker: ticker,
      type: tur,
      quantity: adet,
      purchasePrice: 116.52,
      currency: para,
      notes: '',
      isManualPrice: false,
      currentPrice: 130,
      subCategory: alt,
      unitType: birim,
      addedDate: tarih ?? DateTime(2025, 5, 8),
      deletedAt: silindi,
    );

final _defter = [
  _lot('1', 'THYAO.IS', AssetType.hisse,
      ad: 'Türk Hava Yolları',
      tarih: DateTime.now().subtract(const Duration(days: 2))),
  _lot('2', 'TEFAS:AFT', AssetType.fon,
      ad: 'Ak Portföy Yeni Teknolojiler', adet: 250),
  _lot('3', goldTickerMap[GoldSubCategory.gr24.label]!, AssetType.altin,
      ad: GoldSubCategory.gr24.label,
      alt: GoldSubCategory.gr24.label,
      birim: 'gr',
      adet: 10),
  _lot('4', 'SISE.IS', AssetType.hisse, silindi: DateTime.now()),
];

class _Auth extends AuthNotifier {
  @override
  Future<AppUser?> build() async => AppUser(
      id: _uid,
      email: 't@example.com',
      displayName: 'T',
      createdAt: DateTime(2026));
}

class _Portfoy extends PortfolioNotifier {
  @override
  Future<PortfolioState> build() async => PortfolioState(
      assets: _defter, ownerId: _uid, usdTry: 42, eurTry: 46, gbpTry: 54);
}

class _Ortaklar extends PartnersNotifier {
  @override
  Future<List<PartnerAccount>> build() async => const [];
}

class _Takip extends WatchlistNotifier {
  @override
  Future<List<WatchlistItem>> build() async => const [];
}

class _Portfoyler extends PortfoylerNotifier {
  @override
  Future<List<Portfoy>> build() async => const [
        Portfoy(id: 'a', userId: _uid, ad: 'Emeklilik', sira: 1),
        Portfoy(id: 'b', userId: _uid, ad: 'Çocuk', sira: 2),
        Portfoy(id: 'c', userId: _uid, ad: 'Uzun vade', sira: 3),
      ];
}

class _Fiyatsiz implements AddAssetPriceLookup {
  const _Fiyatsiz();
  @override
  Future<double?> historicalClose(String ticker, DateTime date) async => null;
  @override
  Future<double?> spot(String ticker) async => null;
  @override
  Future<String?> companyName(String ticker) async => null;
}

class _AlarmKapisi implements PriceAlertStore {
  @override
  Future<List<Map<String, dynamic>>> select(String userId) async => [
        for (var i = 0; i < 4; i++)
          {
            'id': 'a$i',
            'user_id': _uid,
            'symbol': 'THYAO.IS',
            'label': 'Türk Hava Yolları',
            'target_price': 250.0 + i * 12.345,
            'direction': i.isEven ? 'above' : 'below',
            'enabled': true,
          },
      ];
  @override
  Future<Map<String, dynamic>> insert(Map<String, dynamic> row) async => row;
  @override
  Future<void> delete(String id) async {}
  @override
  Future<void> update(String id, Map<String, dynamic> patch) async {}
}

typedef _Sahne = ({
  String ad,
  Size boy,
  Widget Function() ekran,
  Future<void> Function(WidgetTester t)? hazirla,
});

Widget _kutu(Widget w) => Builder(
    builder: (c) => Scaffold(
        backgroundColor: c.c.background,
        body: SafeArea(
            child: Padding(
                padding: const EdgeInsets.all(SandikSpace.md),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [w])))));

final _sahneler = <_Sahne>[
  (
    ad: '01_miktar_ve_tarih',
    boy: const Size(402, 874),
    ekran: () => AddAssetScreen(
        editingAsset:
            _lot('x', 'ARM', AssetType.hisse, ad: 'Arm Holdings',
            para: 'USD',
            alt: StockSubCategory.abd.name)),
    hazirla: null,
  ),
  (
    ad: '02_altin_turleri',
    boy: const Size(375, 812),
    ekran: () => AddAssetScreen(
        editingAsset: _lot(
            'x', goldTickerMap[GoldSubCategory.ceyrek.label]!, AssetType.altin,
            ad: GoldSubCategory.ceyrek.label,
            alt: GoldSubCategory.ceyrek.label,
            adet: 5)),
    hazirla: null,
  ),
  (
    ad: '03_tekrar_al',
    boy: const Size(375, 500),
    ekran: () => const AddAssetScreen(),
    hazirla: null,
  ),
  (
    ad: '04_hareket_filtreleri',
    boy: const Size(375, 500),
    ekran: () => const AllTransactionsScreen(
        allPartnerAssets: {}, partners: [], initialView: ''),
    hazirla: (t) async {
      await t.tap(find.text('Filtrele'));
      await t.pumpAndSettle();
      await t.tap(find.text('Son 30 gün').last);
      await t.pumpAndSettle();
      if (find.text('Hisse').evaluate().isNotEmpty) {
        await t.tap(find.text('Hisse').last);
        await t.pumpAndSettle();
      }
      await t.tap(find.textContaining('göster').last);
      await t.pumpAndSettle();
    },
  ),
  (
    ad: '05_hizli_al',
    boy: const Size(375, 812),
    ekran: () => Consumer(
        builder: (context, ref, _) => Scaffold(
            body: TextButton(
                onPressed: () async {
                  await ref.read(portfolioProvider.future);
                  if (!context.mounted) return;
                  await showQuickAdjustDialog(context, ref,
                      asset: _defter.first,
                      mode: QuickAdjustMode.remove,
                      baslangicMiktar: 1000);
                },
                child: const Text('ac')))),
    hazirla: (t) async {
      await t.tap(find.text('ac'));
      await t.pumpAndSettle();
    },
  ),
  (
    ad: '06_alarm_kur',
    boy: const Size(375, 640),
    ekran: () => const Scaffold(
        body: AlarmKurSheet(adaylar: [
      AlarmAdayi('THYAO.IS', 'THY', 300,
          maliyet: 200, yil52: (zirve: 350.5, dip: 240.25))
    ], sabit: true)),
    hazirla: (t) async {
      // Kullanıcı hedefi elle yazdı: eşleşen çip ("52 hafta dibi") sonda.
      await t.enterText(find.byType(TextField).first, '240,25');
      await t.pumpAndSettle();
    },
  ),
  (
    ad: '07_alarm_seridi',
    boy: const Size(375, 120),
    ekran: () => _kutu(const AlarmSeridi(
        sembol: 'THYAO.IS', ad: 'Türk Hava Yolları', guncelFiyat: 312.4)),
    hazirla: null,
  ),
  (
    ad: '08_portfoy_secici',
    boy: const Size(375, 220),
    ekran: () => _kutu(Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PortfoySecici(),
            const SizedBox(height: SandikSpace.md),
            PortfoyFormSecici(secili: 'c', onSec: (_) {}),
          ],
        )),
    hazirla: null,
  ),
  (
    ad: '09_tam_ekran_grafik',
    boy: const Size(667, 375),
    ekran: () =>
        TamEkranGrafikEkrani(varlik: _defter.first, ad: 'THYAO', canliBirim: 300),
    hazirla: null,
  ),
  (
    ad: '10_takip_arama',
    boy: const Size(375, 420),
    ekran: () => const AddWatchlistScreen(),
    hazirla: (t) async {
      await t.enterText(find.byType(EditableText), 'a');
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    },
  ),
  (
    ad: '11_varlik_karsilastir',
    boy: const Size(375, 1300),
    ekran: () => AssetDetailScreen(asset: _defter.first, showBackButton: true),
    hazirla: null,
  ),
];

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
    DbLogger.silentInTests = true;
    final dm = FontLoader(kSandikFontFamily);
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      dm.addFont(rootBundle.load('assets/fonts/DMSans-$w.ttf'));
    }
    await dm.load();
    final ikon = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await ikon.load();
  });
  tearDown(() {
    MumVerisi.testCekici = null;
    MumVerisi.instance.onbellegiTemizle();
    RemoteConfigService.testAcik = {};
  });

  for (final s in _sahneler) {
    for (final (kip, koyu, olcek, genislik) in [
      ('koyu', true, 1.0, null),
      ('acik', false, 1.0, null),
      ('koyu_dar_buyuk', true, 1.6, 320.0),
    ]) {
      testWidgets('${s.ad} $kip', (t) async {
        SharedPreferences.setMockInitialValues({
          if (s.ad.startsWith('08')) ...{
            'pref_secili_portfoy': 'c',
            'pref_secili_portfoy_$_uid': 'c',
          },
        });
        await initPreferencesCache();
        SymbolSearchService.clearCacheForTest();
        RemoteConfigService.testAcik = {
          'abd_hisse',
          'coklu_portfoy',
          'paywall_enabled',
          'goz_alici',
        };
        MumVerisi.testCekici = (a, ar, b, c) async => [
              for (var i = 0; i < 60; i++)
                OhlcBar(
                    t: DateTime(2026, 9, 1 + i).millisecondsSinceEpoch,
                    acilis: 290.0 + i % 7,
                    enYuksek: 300.0 + i % 7,
                    enDusuk: 285.0 + i % 7,
                    kapanis: 292.0 + i % 5,
                    hacim: 1e6)
            ];
        t.view.devicePixelRatio = 3;
        // Yatay ekran daraltılmaz: orada "dar telefon" en küçük yatay boydur.
        final yatay = s.boy.width > s.boy.height && s.boy.width > 500;
        t.view.physicalSize =
            Size(yatay ? s.boy.width : (genislik ?? s.boy.width), s.boy.height) *
                3;
        addTearDown(t.view.reset);
        const k = ValueKey('cerceve');
        await t.pumpWidget(ProviderScope(
          overrides: [
            authProvider.overrideWith(_Auth.new),
            portfolioProvider.overrideWith(_Portfoy.new),
            partnersProvider.overrideWith(_Ortaklar.new),
            watchlistProvider.overrideWith(_Takip.new),
            portfoylerProvider.overrideWith(_Portfoyler.new),
            isPushAdminProvider.overrideWith((_) async => false),
            gelistiriciAnahtariSayilirProvider.overrideWithValue(false),
            magazaPremiumProvider.overrideWith((_) => true),
            gecerliPremiumHakkiProvider.overrideWithValue(null),
            addAssetPriceLookupProvider.overrideWithValue(const _Fiyatsiz()),
            priceAlertServiceProvider
                .overrideWithValue(PriceAlertService(_AlarmKapisi())),
          ],
          child: RepaintBoundary(
            key: k,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: SandikApp.buildTheme(
                  koyu ? SandikPalette.dark : SandikPalette.light,
                  koyu ? Brightness.dark : Brightness.light),
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (c, child) => MediaQuery(
                  data: MediaQuery.of(c)
                      .copyWith(textScaler: TextScaler.linear(olcek)),
                  child: child!),
              home: s.ekran(),
            ),
          ),
        ));
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        try {
          await s.hazirla?.call(t);
        } catch (e) {
          debugPrint('hazırlık ${s.ad} $kip: $e');
        }
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        await t.runAsync(() async {
          final b = t.renderObject<RenderRepaintBoundary>(find.byKey(k));
          final img = await b.toImage(pixelRatio: 2);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          Directory('build/gorsel/kayan_satir').createSync(recursive: true);
          File('build/gorsel/kayan_satir/${s.ad}_$kip.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
        await t.pumpWidget(const SizedBox.shrink());
        await t.pump(const Duration(seconds: 10));
        Object? e;
        while ((e = t.takeException()) != null) {
          debugPrint('istisna ${s.ad} $kip: ${'$e'.split('\n').first}');
        }
      });
    }
  }
}
