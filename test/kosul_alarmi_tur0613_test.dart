import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/models/kosul_alarmi.dart';
import 'package:portfoy_takip/models/ozel_gosterge.dart';
import 'package:portfoy_takip/models/seviye_alarmi.dart' show SeviyeYon;
import 'package:portfoy_takip/providers/kosul_alarmi_provider.dart';
import 'package:portfoy_takip/providers/ozel_gosterge_provider.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart'
    show premiumKilitliProvider;
import 'package:portfoy_takip/providers/premium_provider.dart'
    show denemeHakkiGunuProvider, premiumOzellikleriGorunurProvider;
import 'package:portfoy_takip/services/gosterge_degeri.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/alarm_kur_sheet.dart' show AlarmAdayi;
import 'package:portfoy_takip/widgets/kosul_alarmi_sheet.dart';
import 'package:portfoy_takip/widgets/para_akisi_karti.dart' show KilitSatiri;
import 'package:portfoy_takip/widgets/sandik_adimlayici.dart';

import 'helpers/kaynak.dart';

class _Bos extends OzelGostergelerNotifier {
  @override
  Future<List<OzelGosterge>> build() async => const [];
}

/// Koşul alarmı Premium kapıları, tur 23: kilit kişiye Kaydet'ten önce
/// söylenir, periyot adımlayıcısı kilitliyken etkin görünmez, satın alıp
/// dönen kişinin "Yeniden kur"u ikinci dokunuş istemez.
void main() {
  final simdi = DateTime.now();
  final seri = [
    for (var i = 80; i >= 1; i--)
      (
        simdi.subtract(Duration(days: i)).millisecondsSinceEpoch,
        100 + (80 - i) * 0.5 + (i % 3 == 0 ? -0.9 : 0),
      )
  ];

  final mevcut = KosulAlarmi(
    id: 'k1',
    userId: 'u',
    symbol: 'THYAO.IS',
    label: "THYAO · RSI 30'un altına inerse",
    kaynak: 'yerlesik',
    gosterge: 'rsi',
    parametreler: const {'periyot': 14},
    cizgi: 'RSI',
    karsi: 'esik',
    esik: 30,
    yon: SeviyeYon.asagi,
    tekrar: false,
    createdAt: simdi,
  );

  Future<void> kur(
    WidgetTester tester, {
    required bool kilitli,
    List<KosulAlarmi> alarmlar = const [],
    KosulAlarmi? duzenlenen,
  }) async {
    tester.view.physicalSize = const Size(390 * 3, 1600 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        gostergeSerisiProvider.overrideWith((ref, s) async => seri),
        ozelGostergelerProvider.overrideWith(_Bos.new),
        kosulAlarmlariProvider.overrideWith(() => _Alarmlar(alarmlar)),
        premiumKilitliProvider.overrideWithValue(kilitli),
        premiumOzellikleriGorunurProvider.overrideWithValue(false),
        denemeHakkiGunuProvider.overrideWith((ref) async => null),
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
            brightness: Brightness.dark,
            extensions: const [SandikPalette.dark]),
        home: Scaffold(
          body: KosulAlarmiSayfasi(
            aday: const AlarmAdayi('THYAO.IS', 'THYAO', 140.5),
            duzenlenen: duzenlenen,
            kur: (_) async {},
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  final tekAlarm = find.byKey(const ValueKey('kosulTekAlarmKilidi'));

  group('ücretsizdeki tek koşul alarmı açılışta söylenir', () {
    testWidgets('kilitli + başka koşul alarmı var → satır görünür',
        (tester) async {
      await kur(tester, kilitli: true, alarmlar: [mevcut]);
      expect(tekAlarm, findsOneWidget);
      expect(find.text(trMetni('kosulUcretsizTekAlarm')), findsOneWidget);
    });

    testWidgets('o alarmı düzenlerken satır yok', (tester) async {
      await kur(tester, kilitli: true, alarmlar: [mevcut], duzenlenen: mevcut);
      expect(tekAlarm, findsNothing);
    });

    testWidgets('Premium’da satır yok', (tester) async {
      await kur(tester, kilitli: false, alarmlar: [mevcut]);
      expect(tekAlarm, findsNothing);
    });

    testWidgets('hiç koşul alarmı yokken satır yok', (tester) async {
      await kur(tester, kilitli: true);
      expect(tekAlarm, findsNothing);
    });
  });

  group('periyot ayarı', () {
    testWidgets('kilitliyken KilitSatiri + adımlayıcı soluk, değer görünür',
        (tester) async {
      await kur(tester, kilitli: true);
      final kilit = find.byKey(const ValueKey('kosulAyarKilidi'));
      expect(kilit, findsOneWidget);
      expect(tester.widget<KilitSatiri>(kilit).ozellik, 'kosul_parametre');
      final ad = tester.widget<SandikAdimlayici>(
          find.byKey(const ValueKey('kosulAyar_periyot')));
      expect(ad.onDegis, isNull);
      expect(ad.ipucu, trMetni('alarmPremiumGerekli'));
      for (final b in tester.widgetList<IconButton>(find.descendant(
          of: find.byKey(const ValueKey('kosulAyar_periyot')),
          matching: find.byType(IconButton)))) {
        expect(b.onPressed, isNull);
      }
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('kosulAyar_periyot')),
              matching: find.text('14')),
          findsOneWidget);
    });

    testWidgets('Premium’da kilit yok, adımlayıcı etkin', (tester) async {
      await kur(tester, kilitli: false);
      expect(find.byKey(const ValueKey('kosulAyarKilidi')), findsNothing);
      final ad = tester.widget<SandikAdimlayici>(
          find.byKey(const ValueKey('kosulAyar_periyot')));
      expect(ad.onDegis, isNotNull);
      expect(ad.ipucu, isNull);
    });
  });

  // Satın alma akışı (RevenueCat) testte sahtelenemiyor; karar kaynakta
  // kilitlenir: kilitli "Yeniden kur" paywall sonucunu bekler ve kilit
  // kalktıysa aynı yeniden kurma yoluna düşer.
  test('kilitli "Yeniden kur" satın alma sonrası alarmı kurar', () {
    final s = ekranKaynagiSync('lib/screens/price_alerts_screen.dart');
    final i =
        s.indexOf("final kaynak = k.pine ? 'pine_alarmi' : 'kosul_alarmi';");
    expect(i, greaterThan(0));
    final govde = s.substring(i, i + 700);
    expect(govde, contains('final aldi ='));
    expect(
        govde, contains('await PaywallScreen.show(context, source: kaynak)'));
    expect(govde, contains('aldi != true && ref.read(premiumKilitliProvider)'));
    expect(govde, contains('await _yenidenKur('));
  });
}

class _Alarmlar extends KosulAlarmlariNotifier {
  _Alarmlar(this.liste);
  final List<KosulAlarmi> liste;
  @override
  Future<List<KosulAlarmi>> build() async => liste;
}
