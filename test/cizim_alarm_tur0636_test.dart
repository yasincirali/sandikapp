import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/main.dart' show SandikApp;
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/models/grafik_cizimi.dart';
import 'package:portfoy_takip/models/ohlc.dart';
import 'package:portfoy_takip/models/price_alert.dart';
import 'package:portfoy_takip/models/seviye_alarmi.dart';
import 'package:portfoy_takip/models/yuzde_alarmi.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart'
    show premiumKilitliProvider;
import 'package:portfoy_takip/providers/price_alert_provider.dart';
import 'package:portfoy_takip/providers/seviye_alarmi_provider.dart';
import 'package:portfoy_takip/providers/yuzde_alarmi_provider.dart';
import 'package:portfoy_takip/screens/price_alerts_screen.dart';
import 'package:portfoy_takip/screens/tam_ekran_grafik_screen.dart';
import 'package:portfoy_takip/services/cizim_deposu.dart';
import 'package:portfoy_takip/services/mum_verisi.dart';
import 'package:portfoy_takip/services/ozellik_olcumu.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/tam_ekran/cizim_alarm_dugmesi.dart';
import 'package:portfoy_takip/widgets/tam_ekran/grafik_olcegi.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'helpers/kaynak.dart';

/// Ar-Ge 8 Ara 22:06 (UI/UX tur 36): grafikte çizgi alarmı.
///  1. Bitişi geçmiş çizgi alarmı satırında "Yeniden kur" yok, alt satır
///     `tegAlarmBitti` der.
///  2. Premium bitince çizgi taşıma reddedilir: grafik "alarmı eski
///     seviyede bekliyor" der, alarm silinmez.
///  3. Zilden kaldırma "Geri al" sunar; alarm (ve yatay bağ) geri gelir.
///  4. Paywall alarm kartı çizgi alarmını da söyler; yatay alarm ölçümde
///     Premium sayılmaz.
const _gun = 86400000;

class _F extends PriceAlertsNotifier {
  _F(this._liste);
  final List<PriceAlert> _liste;
  var _sira = 0;

  @override
  Future<List<PriceAlert>> build() async => _liste;

  @override
  Future<PriceAlert> create(PriceAlert a) async {
    final k = PriceAlert(
        id: 'yeni${++_sira}',
        userId: a.userId,
        symbol: a.symbol,
        label: a.label,
        targetPrice: a.targetPrice,
        direction: a.direction,
        enabled: true,
        createdAt: a.createdAt);
    state = AsyncData([k, ...liste]);
    return k;
  }

  @override
  Future<void> delete(String id) async =>
      state = AsyncData([for (final a in liste) if (a.id != id) a]);
}

class _Y extends YuzdeAlarmlariNotifier {
  @override
  Future<List<YuzdeAlarmi>> build() async => const [];
}

class _G extends GostergeAlarmlariNotifier {
  @override
  Future<List<GostergeAlarmi>> build() async => const [];
}

class _C extends CizimAlarmlariNotifier {
  _C(this._liste, {this.tasimaReddi = false});
  final List<CizimAlarmi> _liste;
  final bool tasimaReddi;

  @override
  Future<List<CizimAlarmi>> build() async => _liste;

  @override
  Future<CizimAlarmi> tasi(String id, CizimAlarmi yeni) async {
    if (tasimaReddi) {
      throw const PostgrestException(
          message: 'new row violates row-level security policy',
          code: '42501');
    }
    throw StateError('tasi beklenmiyordu');
  }

  @override
  Future<void> delete(String id) async =>
      state = AsyncData([for (final a in liste) if (a.id != id) a]);
}

CizimAlarmi _cizgi(String id,
        {required bool uzanir,
        required int t1,
        required int t2,
        DateTime? caldi,
        String cizimId = 'z1',
        String symbol = 'EREGL.IS'}) =>
    CizimAlarmi(
      id: id,
      userId: 'u1',
      symbol: symbol,
      label: 'Ereğli',
      cizimId: cizimId,
      cizimImzasi: 'x',
      t1: t1,
      p1: 40,
      t2: t2,
      p2: 41,
      uzanir: uzanir,
      yon: SeviyeYon.asagi,
      triggeredAt: caldi,
      createdAt: DateTime(2026, 10, 3),
    );

Asset _thy() => Asset(
      id: 'thy-1',
      userId: 'u1',
      name: 'Türk Hava Yolları',
      ticker: 'THYAO.IS',
      type: AssetType.hisse,
      quantity: 1,
      purchasePrice: 100,
      currency: 'TRY',
      notes: '',
      isManualPrice: false,
      currentPrice: 101,
      addedDate: DateTime(2025, 3, 14),
    );

List<OhlcBar> _barlar(int n, {required int bas}) => [
      for (var i = 0; i < n; i++)
        OhlcBar(
          t: bas + i * _gun,
          acilis: 100 + 10 * math.sin(i / 9),
          enYuksek: 104 + 10 * math.sin(i / 9),
          enDusuk: 96 + 10 * math.sin(i / 9),
          kapanis: 101 + 10 * math.sin(i / 9),
          hacim: 1000 + i.toDouble(),
        ),
    ];

final _tr = lookupAppLocalizations(const Locale('tr'));

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    MumVerisi.instance.onbellegiTemizle();
  });
  tearDown(() => MumVerisi.testCekici = null);

  group('Alarmlarım: bitişi geçmiş çizgi (1)', () {
    Future<void> pump(WidgetTester t, List<CizimAlarmi> liste) async {
      t.view.physicalSize = const Size(375 * 3, 1400 * 3);
      t.view.devicePixelRatio = 3.0;
      addTearDown(t.view.reset);
      await t.pumpWidget(ProviderScope(
        overrides: [
          priceAlertsProvider.overrideWith(() => _F(const [])),
          yuzdeAlarmlariProvider.overrideWith(_Y.new),
          gostergeAlarmlariProvider.overrideWith(_G.new),
          cizimAlarmlariProvider.overrideWith(() => _C(liste)),
        ],
        child: MaterialApp(
          theme: ThemeData(
              brightness: Brightness.dark,
              extensions: const [SandikPalette.dark]),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PriceAlertsScreen(),
        ),
      ));
      await t.pumpAndSettle();
    }

    final dun = DateTime.now().subtract(const Duration(minutes: 30));

    testWidgets('çalmış, bitişi geçmiş parça: Yeniden kur yok, bitti metni',
        (t) async {
      await pump(t, [
        _cizgi('c1', uzanir: false, t1: 1, t2: 2, caldi: dun),
      ]);
      final satir = find.byKey(const ValueKey('cizim_c1'));
      expect(satir, findsOneWidget);
      expect(find.descendant(of: satir, matching: find.text('Yeniden kur')),
          findsNothing);
      expect(
          find.descendant(of: satir, matching: find.text(_tr.tegAlarmBitti)),
          findsOneWidget);
    });

    testWidgets('aktif, bitişi geçmiş parça: aynı alt satır', (t) async {
      await pump(t, [_cizgi('c1', uzanir: false, t1: 1, t2: 2)]);
      expect(find.text(_tr.tegAlarmBitti), findsOneWidget);
    });

    testWidgets('çalmış ışın ve bitişi gelecekte parça: eskisi gibi',
        (t) async {
      final simdi = DateTime.now().millisecondsSinceEpoch;
      await pump(t, [
        _cizgi('c1', uzanir: true, t1: 1, t2: 2, caldi: dun),
        _cizgi('c2',
            uzanir: false,
            t1: simdi - _gun,
            t2: simdi + _gun,
            cizimId: 'z2',
            symbol: 'TUPRS.IS'),
      ]);
      expect(find.text('Yeniden kur'), findsOneWidget);
      expect(find.text(_tr.tegAlarmBitti), findsNothing);
    });
  });

  group('taşıma reddi (2)', () {
    // Işın: son mumdan sonrası da geçerli; ölçek şimdiye göre kurulu.
    GrafikCizimi isin(int simdi) => GrafikCizimi(
          tur: CizimTuru.isin,
          a: CizimNoktasi(simdi - 2 * _gun, 90),
          b: CizimNoktasi(simdi - _gun, 95),
          id: 'z1',
        );

    Future<(List<String>, ProviderContainer)> kos(WidgetTester t,
        {required bool kilitli, required bool reddet}) async {
      final simdi = DateTime.now().millisecondsSinceEpoch;
      final bildirimler = <String>[];
      late WidgetRef ref;
      await t.pumpWidget(ProviderScope(
        overrides: [
          priceAlertsProvider.overrideWith(() => _F(const [])),
          yuzdeAlarmlariProvider.overrideWith(_Y.new),
          gostergeAlarmlariProvider.overrideWith(_G.new),
          premiumKilitliProvider.overrideWithValue(kilitli),
          cizimAlarmlariProvider.overrideWith(() => _C([
                _cizgi('c1',
                    uzanir: true,
                    t1: simdi - _gun,
                    t2: simdi + _gun,
                    symbol: 'THYAO.IS'),
              ], tasimaReddi: reddet)),
        ],
        child: Consumer(builder: (_, r, __) {
          ref = r;
          r.watch(cizimAlarmlariProvider);
          r.watch(priceAlertsProvider);
          return const SizedBox();
        }),
      ));
      await t.pump(const Duration(milliseconds: 50));
      final o = GrafikOlcegi(
        zamanlar: [for (var i = 3; i >= 0; i--) simdi - i * _gun],
        aralikMs: _gun,
        gorunum: (bas: 0, son: 3),
        genislik: 300,
        fiyatAlani: 200,
        dusuk: 80,
        yuksek: 130,
      );
      await t.runAsync(() => cizimAlarmlariniEsitle(ref,
          varlik: _thy(),
          canliBirim: 101,
          cizimler: [isin(simdi)],
          olcek: o,
          bildir: bildirimler.add,
          l10n: _tr));
      return (bildirimler, ProviderScope.containerOf(t.element(find.byType(SizedBox))));
    }

    testWidgets('RLS reddi: bildirim, alarm silinmez', (t) async {
      final (b, c) = await kos(t, kilitli: false, reddet: true);
      expect(b, [_tr.tegAlarmEskiYerde]);
      expect(c.read(cizimAlarmlariProvider).value!.map((a) => a.id), ['c1']);
    });

    testWidgets('kilitli (Premium yok): aynı bildirim, alarm silinmez',
        (t) async {
      final (b, c) = await kos(t, kilitli: true, reddet: false);
      // tasi StateError atar (ağ benzeri hata); kilit tek başına yeter.
      expect(b, [_tr.tegAlarmEskiYerde]);
      expect(c.read(cizimAlarmlariProvider).value!.map((a) => a.id), ['c1']);
    });

    testWidgets('kilit yok, ağ hatası: Premium cümlesi söylenmez', (t) async {
      final (b, _) = await kos(t, kilitli: false, reddet: false);
      expect(b, isEmpty);
    });

    test('metin: TR ve EN, Premium yolunu söyler', () {
      expect(_tr.tegAlarmEskiYerde,
          'Çizgi taşındı; alarmı eski seviyede bekliyor. Taşımak için Premium');
      expect(lookupAppLocalizations(const Locale('en')).tegAlarmEskiYerde,
          contains('Premium'));
    });
  });

  group('zilden kaldırma: geri al (3)', () {
    Future<(TamEkranGrafikEkraniState, ProviderContainer)> ac(
        WidgetTester t, List<PriceAlert> alarmlar,
        {double yazi = 1}) async {
      final simdi = DateTime.now();
      final bas = DateTime(simdi.year, simdi.month, simdi.day)
          .subtract(const Duration(days: 199))
          .millisecondsSinceEpoch;
      MumVerisi.testCekici = (a, ar, b, s) async => _barlar(200, bas: bas);
      SharedPreferences.setMockInitialValues({
        'pref_grafik_cizim_alarm_baglari_v1': '{"y1":{"a":"a1","p":100.0}}',
      });
      await CizimDeposu.instance.yaz('THYAO.IS', [
        GrafikCizimi(
            tur: CizimTuru.yatay, a: CizimNoktasi(bas + 150 * _gun, 100), id: 'y1'),
      ]);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(844, 390);
      addTearDown(t.view.reset);
      await t.pumpWidget(ProviderScope(
        overrides: [
          priceAlertsProvider.overrideWith(() => _F(alarmlar)),
          yuzdeAlarmlariProvider.overrideWith(_Y.new),
          gostergeAlarmlariProvider.overrideWith(_G.new),
          cizimAlarmlariProvider.overrideWith(() => _C(const [])),
        ],
        child: MaterialApp(
          theme: SandikApp.buildTheme(SandikPalette.dark, Brightness.dark),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (c, w) => MediaQuery(
              data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(yazi)),
              child: w!),
          home: TamEkranGrafikEkrani(
              varlik: _thy(),
              ad: 'THYAO',
              canliBirim: 101,
              odakCizim: 'y1',
              dikteKapan: false),
        ),
      ));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      await t.pump();
      return (
        t.state<TamEkranGrafikEkraniState>(find.byType(TamEkranGrafikEkrani)),
        ProviderScope.containerOf(t.element(find.byType(TamEkranGrafikEkrani)))
      );
    }

    PriceAlert alarm() => PriceAlert(
        id: 'a1',
        userId: 'u1',
        symbol: 'THYAO.IS',
        label: 'THY · direnç',
        targetPrice: 100,
        direction: 'above',
        enabled: true,
        createdAt: DateTime(2026, 12, 1));

    testWidgets('kaldır → Geri al → alarm ve yatay bağ geri', (t) async {
      final (_, c) = await ac(t, [alarm()]);
      expect(c.read(yatayAlarmBaglariProvider)['y1']?.alarmId, 'a1');
      await t.tap(find.byKey(const ValueKey('tamEkranCizimAlarmi')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(c.read(priceAlertsProvider).value, isEmpty);
      expect(c.read(yatayAlarmBaglariProvider), isEmpty);
      expect(find.text(_tr.tegAlarmKaldirildi), findsOneWidget);

      final geriAl = find.byKey(const ValueKey('tamEkranBildirimGeriAl'));
      expect(geriAl, findsOneWidget);
      expect(t.getSize(geriAl).height, greaterThanOrEqualTo(SandikTouch.min));
      expect(find.bySemanticsLabel(_tr.tegCizgiGeriAlEtiket), findsOneWidget);

      await t.tap(geriAl);
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      final liste = c.read(priceAlertsProvider).value!;
      expect(liste, hasLength(1));
      expect(liste.single.label, 'THY · direnç');
      expect(liste.single.targetPrice, 100);
      final bag = c.read(yatayAlarmBaglariProvider)['y1'];
      expect(bag?.alarmId, liste.single.id);
      expect(bag?.fiyat, 100);
      expect(find.text(_tr.tegAlarmKaldirildi), findsNothing);
      await t.pump(const Duration(seconds: 6));
    });

    testWidgets('Geri al\'a basılmazsa bildirim kapanır, alarm kaldırılmış kalır',
        (t) async {
      final (_, c) = await ac(t, [alarm()]);
      await t.tap(find.byKey(const ValueKey('tamEkranCizimAlarmi')));
      await t.pump();
      await t.pump(const Duration(seconds: 6));
      expect(find.byKey(const ValueKey('tamEkranBildirimGeriAl')), findsNothing);
      expect(c.read(priceAlertsProvider).value, isEmpty);
    });

    testWidgets('3.1x: uzun bildirim ve eylem sarılır, taşma yok',
        (t) async {
      final (s, _) = await ac(t, [alarm()], yazi: 3.1);
      s.bildirGoster(_tr.tegAlarmEskiYerde);
      await t.pump();
      expect(find.text(_tr.tegAlarmEskiYerde), findsOneWidget);
      expect(t.takeException(), isNull);
      s.bildirGoster(_tr.tegAlarmEskiYerde, geriAl: () {});
      await t.pump();
      final geriAl = find.byKey(const ValueKey('tamEkranBildirimGeriAl'));
      expect(geriAl, findsOneWidget);
      expect(t.getSize(geriAl).height, greaterThanOrEqualTo(SandikTouch.min));
      expect(t.takeException(), isNull);
      await t.pump(const Duration(seconds: 6));
    });

    test('bildirim işlevi geriAl\'ı taşır (imza kilidi)', () {
      final k = ekranKaynagiSync('lib/widgets/tam_ekran/cizim_alarm_dugmesi.dart');
      expect(k, contains('typedef CizimBildirimi'));
      expect(k, contains('geriAl:'));
    });
  });

  group('paywall ve ölçüm (4, İç 1)', () {
    test('alarm kartı çizgi alarmını söyler', () {
      expect(_tr.pwdAlarmKartPremium,
          'Her gösterge, çizgi alarmı ve kendi Pine kodun');
      expect(lookupAppLocalizations(const Locale('en')).pwdAlarmKartPremium,
          'Every indicator, trendline alerts and your own Pine code');
    });

    test('yatay çizgi alarmı Premium sayılmaz, trend çizgisi sayılır', () {
      expect(Ozellik.yatayCizgiAlarm.premium, isFalse);
      expect(Ozellik.cizimAlarm.premium, isTrue);
    });
  });
}
