import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations_tr.dart';
import 'package:portfoy_takip/main.dart' show SandikApp;
import 'package:portfoy_takip/providers/premium_provider.dart';
import 'package:portfoy_takip/screens/forgot_password_screen.dart';
import 'package:portfoy_takip/screens/login_screen.dart';
import 'package:portfoy_takip/screens/paywall_screen.dart';
import 'package:portfoy_takip/services/analytics_service.dart';
import 'package:portfoy_takip/services/satin_alma_service.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:purchases_flutter/purchases_flutter.dart'
    show Package, PackageType, PresentedOfferingContext, StoreProduct;
import 'package:shared_preferences/shared_preferences.dart';

/// GA4 turu (6 Ara): şifremi unuttum hunisi (69 açılış / 5 kod / 0 giriş)
/// ve paywall'da satın al basışı. Olaylar `AnalyticsService.testDinleyici`
/// ile okunur; Firebase yok.
class _SahteServis implements SatinAlmaService {
  _SahteServis(this.t);
  final MagazaTeklifi? t;

  @override
  bool get yapilandirildi => true;

  @override
  Future<MagazaTeklifi?> teklif() async => t;

  @override
  Future<SatinAlmaSonucu> satinAl(Package paket) async =>
      SatinAlmaSonucu.vazgecti;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Package _paket(String id, PackageType tur) => Package(
      id,
      tur,
      StoreProduct(id, '', '', 649.99, '649,99 ₺', 'TRY'),
      const PresentedOfferingContext('o', null, null),
    );

void main() {
  final l = AppLocalizationsTr();
  final olaylar = <(String, Map<String, Object>?)>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    olaylar.clear();
    AnalyticsService.testDinleyici = (ad, p) => olaylar.add((ad, p));
  });
  tearDown(() => AnalyticsService.testDinleyici = null);

  Iterable<String> adlar() => olaylar.map((o) => o.$1);

  Future<void> sar(WidgetTester t, Widget ekran) async {
    t.view.physicalSize = const Size(700, 1600) * 3;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      child: MaterialApp(
        locale: const Locale('tr', 'TR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ekran,
      ),
    ));
    await t.pump(const Duration(milliseconds: 300));
  }

  Finder epostaAlani() =>
      find.ancestor(of: find.text(l.email), matching: find.byType(TextField));

  group('şifremi unuttum', () {
    testWidgets('girişte yazılan e-posta ekrana taşınır', (t) async {
      await sar(t, const LoginScreen());
      await t.enterText(epostaAlani().first, ' ali@ornek.com ');
      await t.tap(find.text(l.forgotPassword));
      await t.pumpAndSettle();
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      final alan = find.descendant(
          of: find.byType(ForgotPasswordScreen), matching: epostaAlani());
      expect(t.widget<TextField>(alan.first).controller!.text,
          'ali@ornek.com');
      // Taşınan adreste klavye açılıp düğmeyi örtmez.
      expect(t.widget<TextField>(alan.first).autofocus, isFalse);
    });

    testWidgets('kod istenmeden çıkınca vazgecti bir kez atılır', (t) async {
      await sar(t, const ForgotPasswordScreen());
      await t.pumpWidget(const SizedBox());
      expect(adlar().where((a) => a == 'sifre_sifirlama_vazgecti').length, 1);
    });

    testWidgets('geçersiz adresle basıp çıkan da vazgeçmiş sayılır',
        (t) async {
      await sar(t, const ForgotPasswordScreen());
      await t.enterText(epostaAlani().first, 'gecersiz');
      await t.tap(find.text(l.sendCode));
      await t.pump();
      expect(find.text(l.emailInvalid), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      expect(adlar(), contains('sifre_sifirlama_vazgecti'));
    });

    testWidgets('kod istendiyse vazgecti atılmaz (hata alsa da)', (t) async {
      await sar(t, const ForgotPasswordScreen(initialEmail: 'ali@ornek.com'));
      // Testte Supabase yok: istek hata ile döner; istek yine de yapıldı.
      await t.tap(find.text(l.sendCode));
      await t.pump(const Duration(seconds: 1));
      expect(adlar(), contains('sifre_sifirlama_kod_hatasi'));
      await t.pumpWidget(const SizedBox());
      expect(adlar(), isNot(contains('sifre_sifirlama_vazgecti')));
    });
  });

  group('paywall satın al basışı', () {
    final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

    Future<void> ac(WidgetTester t, MagazaTeklifi? teklif,
        {required bool yillik}) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final kap = ProviderContainer(overrides: [
        satinAlmaServisiProvider.overrideWithValue(_SahteServis(teklif)),
        premiumHaklariProvider
            .overrideWith((ref) async => const <PremiumHakki>[]),
      ]);
      addTearDown(kap.dispose);
      await t.pumpWidget(UncontrolledProviderScope(
        container: kap,
        child: MaterialApp(
          theme: SandikApp.buildTheme(SandikPalette.dark, Brightness.dark),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => PaywallScreen.show(ctx,
                      source: 'deneme_kaynak', yillikSecili: yillik),
                  child: const Text('aç'),
                ),
              ),
            ),
          ),
        ),
      ));
      await t.tap(find.text('aç'));
      await t.pumpAndSettle();
    }

    Map<String, Object>? basis() => olaylar
        .where((o) => o.$1 == 'premium_satin_al_basildi')
        .single
        .$2;

    testWidgets('yıllık: kaynak ve plan ile, mağazadan önce', (t) async {
      await ac(t, MagazaTeklifi(yillik: _paket('y', PackageType.annual)),
          yillik: true);
      expect(adlar(), contains('premium_upgrade_started'));
      await t.tap(find.text(l.pwdYillikAboneOl));
      await t.pumpAndSettle();
      expect(basis(), {'source': 'deneme_kaynak', 'plan': 'yillik'});
      final i = adlar().toList();
      expect(i.indexOf('premium_satin_al_basildi'),
          lessThan(i.indexOf('premium_purchase_result')));
    }, variant: ios);

    testWidgets('aylık; teklif okunamasa da basış sayılır', (t) async {
      await ac(t, null, yillik: false);
      await t.tap(find.text(l.pwdAylikAboneOl));
      await t.pumpAndSettle();
      expect(basis(), {'source': 'deneme_kaynak', 'plan': 'aylik'});
    }, variant: ios);
  });
}
