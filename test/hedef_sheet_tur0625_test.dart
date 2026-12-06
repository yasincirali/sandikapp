import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoy_takip/config/pref_keys.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart';
import 'package:portfoy_takip/utils/tr_format.dart';
import 'package:portfoy_takip/widgets/hedef_sheet.dart';
import 'package:portfoy_takip/widgets/para_akisi_karti.dart' show KilitSatiri;
import 'package:shared_preferences/shared_preferences.dart';

/// Hedef sayfası Tur 0625:
/// 1. Kayıtlı gün + kilit: "Hedef günün kayıtlı" (gün/tutar yazılmaz).
/// 2. "Hedefi kaldır" → snack → "Geri al" hedefi ve günü geri yazar.
/// 3. Kilit metni yazılan hedefin kalanını söyler; hedef geçilmişse satır yok.
/// 5. Tarihsiz çipi.
void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  late WidgetRef sonRef;

  Future<void> ac(
    WidgetTester tester, {
    required OzellikDurumu durum,
    double deger = 484020,
    bool gizli = false,
    Map<String, Object> prefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [hedefTarihiDurumuProvider.overrideWithValue(durum)],
      child: MaterialApp(
        theme: ThemeData.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('tr'),
        home: Scaffold(
          body: Consumer(builder: (context, ref, _) {
            sonRef = ref;
            // Okuma, notifier'ın prefs'ten yüklenmesini başlatır.
            ref.watch(portfolioGoalProvider);
            ref.watch(kapsamHedefTarihiProvider(''));
            return TextButton(
              onPressed: () =>
                  showHedefSheet(context, ref, deger: deger, gizli: gizli),
              child: const Text('aç'),
            );
          }),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
  }

  Future<void> hedefYaz(WidgetTester tester, String tutar) async {
    await tester.enterText(find.byType(TextField), tutar);
    await tester.pumpAndSettle();
  }

  final gun = DateTime(DateTime.now().year + 2, 1, 1);

  testWidgets('1. kayıtlı gün + kilit: "kayıtlı" metni, gün yazılmaz',
      (tester) async {
    await ac(tester, durum: OzellikDurumu.kilitli, prefs: {
      PrefKeys.portfolioGoalTRY: 1000000,
      PrefKeys.portfolioGoalDate: gun.millisecondsSinceEpoch,
    });
    expect(find.text("Hedef günün kayıtlı · Premium'la görünür"),
        findsOneWidget);
    expect(find.text('Hedefine tarih koy, Premium ile'), findsNothing);
    expect(find.textContaining('${gun.year}'), findsNothing);
  });

  testWidgets('2. hedefi kaldır → snack → Geri al hedefi ve günü geri yazar',
      (tester) async {
    await ac(tester, durum: OzellikDurumu.kilitli, prefs: {
      PrefKeys.portfolioGoalTRY: 1000000,
      PrefKeys.portfolioGoalDate: gun.millisecondsSinceEpoch,
    });
    await tester.tap(find.text('Hedefi kaldır'));
    await tester.pumpAndSettle();
    expect(sonRef.read(portfolioGoalProvider), 0);
    expect(sonRef.read(kapsamHedefTarihiProvider('')), isNull);
    expect(find.text('Hedef kaldırıldı'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(sonRef.read(portfolioGoalProvider), 1000000);
    expect(sonRef.read(kapsamHedefTarihiProvider('')), gun);
  });

  testWidgets('3. kilit metni kalanı söyler; gizliyken tutarsız',
      (tester) async {
    await ac(tester, durum: OzellikDurumu.kilitli);
    expect(find.text('Hedefine tarih koy, Premium ile'), findsOneWidget);
    await hedefYaz(tester, '1.000.000');
    expect(
        find.text('Kalan ${fmtTRY(1000000 - 484020)} için ayda ne kadar '
            'gerektiğini gör'),
        findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await ac(tester, durum: OzellikDurumu.kilitli, gizli: true);
    await hedefYaz(tester, '1.000.000');
    expect(find.text('Hedefine ayda ne kadar gerektiğini gör'), findsOneWidget);
  });

  testWidgets('3. hedef bugünkü değerin altında: kilit satırı yok',
      (tester) async {
    await ac(tester, durum: OzellikDurumu.kilitli);
    expect(find.byType(KilitSatiri), findsOneWidget);
    await hedefYaz(tester, '400.000');
    expect(find.byType(KilitSatiri), findsNothing);
  });

  testWidgets('5. "Tarihsiz" çipi (Premium)', (tester) async {
    await ac(tester, durum: OzellikDurumu.acik);
    expect(find.text('Tarihsiz'), findsOneWidget);
    expect(find.text('Yok'), findsNothing);
  });
}
