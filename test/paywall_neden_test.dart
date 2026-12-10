import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
