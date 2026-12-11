import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/demo/demo_modu.dart';
import 'package:portfoy_takip/screens/paywall_screen.dart';
import 'package:portfoy_takip/services/remote_config_service.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/paywall_neden_sheet.dart';

/// Paywall kapanışında tek dokunuşluk "neden" (görünürlük turu 2026-12-10):
/// yalnız okuyup almadan kapatana, cihaz başına bir kez; seçim zorunlu değil.
void main() {
  group('karar', () {
    test('30 sn ve üstü, almadan, ilk kez: sorulur', () {
      expect(
          paywallNedenSorulsun(
              sonuc: null,
              acikKaldi: const Duration(seconds: 30),
              dahaOnceSoruldu: false),
          isTrue);
      expect(
          paywallNedenSorulsun(
              sonuc: false,
              acikKaldi: const Duration(minutes: 3),
              dahaOnceSoruldu: false),
          isTrue);
    });

    test('satın aldıysa, hızlı kapattıysa ya da sorulduysa: sorulmaz', () {
      expect(
          paywallNedenSorulsun(
              sonuc: true,
              acikKaldi: const Duration(minutes: 3),
              dahaOnceSoruldu: false),
          isFalse);
      expect(
          paywallNedenSorulsun(
              sonuc: null,
              acikKaldi: const Duration(seconds: 29),
              dahaOnceSoruldu: false),
          isFalse);
      expect(
          paywallNedenSorulsun(
              sonuc: null,
              acikKaldi: const Duration(minutes: 3),
              dahaOnceSoruldu: true),
          isFalse);
    });

    test('analitik kodları sabit', () {
      expect(PaywallNeden.values.map((n) => n.kod).toList(),
          ['fiyat', 'gerek_yok', 'sonra']);
    });
  });

  testWidgets('üç seçenek + Kapat, her biri 44 pt ve tek dokunuşla kapanır',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(
        brightness: Brightness.dark,
        extensions: const [SandikPalette.dark],
      ),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showSandikSheet<void>(
                context: context,
                builder: (_) => const PaywallNedenSheet(source: 'test')),
            child: const Text('aç'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
    for (final metin in [
      'Fiyat yüksek geldi',
      'Şimdilik gerek duymuyorum',
      'Sonra bakacağım',
      'Kapat'
    ]) {
      expect(find.text(metin), findsOneWidget);
      expect(
          tester
              .getSize(find.ancestor(
                  of: find.text(metin),
                  matching:
                      find.byWidgetPredicate((w) => w is ButtonStyleButton)))
              .height,
          greaterThanOrEqualTo(44));
    }
    await tester.tap(find.text('Fiyat yüksek geldi'));
    await tester.pumpAndSettle();
    expect(find.byType(PaywallNedenSheet), findsNothing);
  });

  test('kapanış süresi kovası (2026-12-11): kısa / orta / uzun', () {
    expect(paywallSureKovasi(const Duration(seconds: 2)), 'kisa');
    expect(paywallSureKovasi(const Duration(seconds: 5)), 'orta');
    expect(paywallSureKovasi(const Duration(seconds: 29)), 'orta');
    expect(paywallSureKovasi(paywallNedenEsigi), 'uzun');
  });

  testWidgets('örnek portföyde paywall açılmaz, hesap sayfası istenir',
      (tester) async {
    RemoteConfigService.testAcik = {'paywall_enabled'};
    DemoModu.ac();
    final istenen = <String>[];
    final coz = DemoModu.yazmaDinleyicisiniBagla(istenen.add);
    addTearDown(() {
      coz();
      DemoModu.kapat();
      RemoteConfigService.testAcik = {};
    });
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    })));
    final sonuc = await PaywallScreen.show(ctx, source: 'asset_limit');
    await tester.pump();
    expect(sonuc, isNull);
    expect(find.byType(PaywallScreen), findsNothing);
    expect(istenen, ['premium_asset_limit']);
  });
}
