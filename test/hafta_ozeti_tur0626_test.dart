// Haftanın özeti, tur 0626:
// 1. Kilitli "Oku" paywall'dan Premium alınınca notu kendiliğinden açar.
// 2. Kilitli "Oku" kilit ikonunu ve "Oku, Premium" etiketini taşır.
// 3. Aylık rapor satırı kilitliyken ok yerine kilit + "Premium" gösterir.
// 4. Aylık rapor alt satırı yalnız ay ("rapor" tekrarı yok).
// 5. Sakinler gizli ve olağandışı yoksa "N varlık bu hafta sakin" + Göster.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/config/pref_keys.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/main.dart' show SandikApp;
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/models/position.dart';
import 'package:portfoy_takip/providers/analiz_provider.dart';
import 'package:portfoy_takip/providers/hafta_ozeti_provider.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart'
    show initPreferencesCache, premiumKilitliProvider;
import 'package:portfoy_takip/screens/hafta_ozeti_screen.dart';
import 'package:portfoy_takip/services/fon_akisi.dart';
import 'package:portfoy_takip/services/varlik_analizi.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/kaynak.dart';

DateTime _g(int ay, int gun) => DateTime.utc(2026, ay, gun);

HaftaSatiri _fon(String kod, double net) {
  final poz = aggregatePositions([
    Asset(
      id: kod,
      userId: 'u1',
      name: '$kod Fonu',
      ticker: 'TEFAS:$kod',
      type: AssetType.fon,
      quantity: 100,
      purchasePrice: 1,
      currency: 'TRY',
      notes: '',
      isManualPrice: false,
      currentPrice: 1,
      addedDate: DateTime(2026, 3, 14),
    ),
  ]).single;
  return fonSatiri(
      poz,
      kod,
      FonAkisOzeti(
        haftalar: [
          for (var i = 7; i >= 1; i--)
            HaftaAkisi(baslangic: DateTime.utc(2026, 9, 28 - 7 * i), net: 1e6),
          HaftaAkisi(baslangic: _g(9, 28), net: net),
        ],
        sonHaftaNet: net,
        sonHaftaIlkGun: _g(9, 28),
        veriTarihi: _g(10, 2),
        buyukluk: 1e9,
        yatirimci: null,
        yatirimciDegisimi: null,
        olaylar: const [],
        sonHaftaBasBuyukluk: 1e9,
      ));
}

final _not = {
  'TEFAS:AFT': AnalizOzeti(
      ticker: 'TEFAS:AFT',
      donem: _g(9, 28),
      baslik: 'Fona para girdi.',
      rozet: 'buyuk_giris',
      maddeSayisi: 3),
};
final _aylik = {
  'TEFAS:AFT': AnalizOzeti(
      ticker: 'TEFAS:AFT',
      donem: _g(9, 1),
      baslik: 'Eylülde fona para girdi.',
      rozet: 'buyuk_giris',
      maddeSayisi: 2),
};

Future<void> _kur(WidgetTester t, List<HaftaSatiri> liste,
    {required bool kilitli,
    bool sakinGoster = true,
    double olcek = 1,
    Map<String, AnalizOzeti> notlar = const {},
    Map<String, AnalizOzeti> aylik = const {}}) async {
  SharedPreferences.setMockInitialValues(
      {if (!sakinGoster) PrefKeys.haftaSakinGoster: false});
  await initPreferencesCache();
  t.view.physicalSize = const Size(390, 2000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [
      premiumKilitliProvider.overrideWithValue(kilitli),
      haftaOzetiProvider.overrideWith((ref) async => haftaSirasi(liste)),
      notOzetleriProvider
          .overrideWith((ref, a) async => a.$2 == 'aylik' ? aylik : notlar),
    ],
    child: MaterialApp(
      theme: SandikApp.buildTheme(SandikPalette.dark, Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('tr'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(olcek)),
        child: child!,
      ),
      home: const HaftaOzetiScreen(),
    ),
  ));
  await t.pumpAndSettle();
}

Finder _kilit() => find.byIcon(Icons.lock_outline_rounded);

void main() {
  testWidgets('kilitli Oku: kilit ikonu ve "Oku, Premium" etiketi', (t) async {
    final sem = t.ensureSemantics();
    await _kur(t, [_fon('AFT', 412e6)], kilitli: true, notlar: _not);
    expect(_kilit(), findsOneWidget);
    expect(find.bySemanticsLabel('Oku, Premium'), findsOneWidget);
    sem.dispose();
  });

  testWidgets('Premium iken Oku kilitsiz', (t) async {
    await _kur(t, [_fon('AFT', 412e6)], kilitli: false, notlar: _not);
    expect(find.text('Oku'), findsOneWidget);
    expect(_kilit(), findsNothing);
  });

  testWidgets('kilitli Oku büyük yazıda (2×) taşmaz', (t) async {
    await _kur(t, [_fon('AFT', 412e6)],
        kilitli: true, notlar: _not, olcek: 2);
    expect(t.takeException(), isNull);
    expect(t.getSize(find.byType(TextButton)).height,
        greaterThanOrEqualTo(44));
  });

  testWidgets('aylık rapor: kilitliyken ok yerine kilit + Premium; alt satır '
      'yalnız ay', (t) async {
    await _kur(t, [_fon('AFT', 412e6)], kilitli: true, aylik: _aylik);
    expect(find.text('Eylül 2026'), findsOneWidget);
    expect(find.text('Eylül 2026 raporu'), findsNothing);
    expect(find.text('Premium'), findsOneWidget);
    expect(_kilit(), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });

  testWidgets('aylık rapor: Premium iken ok, kilit yok', (t) async {
    await _kur(t, [_fon('AFT', 412e6)], kilitli: false, aylik: _aylik);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(_kilit(), findsNothing);
    expect(find.text('Premium'), findsNothing);
  });

  testWidgets('sakinler gizli, olağandışı yok: kısayol tercihi açar',
      (t) async {
    await _kur(t, [_fon('SAKA', 1e6), _fon('SAKB', 1e6)],
        kilitli: false, sakinGoster: false);
    expect(find.text('SAKA'), findsNothing);
    expect(find.text('2 varlık bu hafta sakin'), findsOneWidget);
    final dugme = find.widgetWithText(TextButton, 'Göster');
    expect(t.getSize(dugme).height, greaterThanOrEqualTo(44));
    await t.tap(dugme);
    await t.pumpAndSettle();
    expect(find.text('SAKA'), findsOneWidget);
    expect(find.text('SAKB'), findsOneWidget);
    expect(find.text('2 varlık bu hafta sakin'), findsNothing);
  });

  testWidgets('sakinler görünürken kısayol yok', (t) async {
    await _kur(t, [_fon('SAKA', 1e6)], kilitli: false);
    expect(find.textContaining('bu hafta sakin'), findsNothing);
  });

  // Paywall satın alma akışı testte sürülemiyor (mağaza); sözleşme kaynakta
  // kilitlenir: kilitli Oku `onAcildi` verir ve o da açık yolla aynı rotayı
  // açar (kosul_alarmi_tur0613 ile aynı yöntem).
  test('kilitli Oku Premium sonrası notu açar (onAcildi)', () {
    final k = ekranKaynagiSync('lib/screens/hafta_ozeti_screen.dart');
    final i = k.indexOf("kaynak: 'analiz_notu'");
    expect(i, isNonNegative);
    final blok = k.substring(i, k.indexOf('child: notKilitli', i));
    expect(blok, contains('onAcildi:'));
    expect(blok, contains('_notuAc(context, not, kod)'));
    expect(RegExp(r'_notuAc\(context, not, kod\)').allMatches(blok).length, 2,
        reason: 'kilitli ve açık yol aynı rotayı açmalı');
  });
}
