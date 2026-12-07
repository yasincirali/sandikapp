// Ar-Ge 2026-12-07 12:05 (UI/UX tur 29): kısmi aktarım sayfası ve çizgi
// alarmının Premium kapısı. Kilitler: açıklama varlığı söyler, toplamı aşan
// miktar hemen hata verir, düğme ne yapacağını söyler, kilitli "Bir kısmı"
// değer cümlesini gösterir, çizgi paywall'dan önce doğrulanır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/main.dart' show SandikApp;
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/providers/portfoy_provider.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/kismi_aktarim_sayfasi.dart';

import 'helpers/kaynak.dart';
import 'helpers/yazi_olcegi.dart';

final _thyao = Asset(
  id: 'a',
  userId: 'u',
  name: 'Türk Hava Yolları',
  ticker: 'THYAO.IS',
  type: AssetType.hisse,
  quantity: 10,
  purchasePrice: 280,
  currency: 'TRY',
  notes: '',
  isManualPrice: true,
  currentPrice: 312,
  addedDate: DateTime(2025, 3, 14),
);

Future<void> _ac(WidgetTester t,
    {bool kilitli = false, bool kismi = false}) async {
  yaziOlceginiUygula(t);
  await t.pumpWidget(ProviderScope(
    overrides: [portfoyPremiumKilitliProvider.overrideWithValue(kilitli)],
    child: MaterialApp(
      theme: SandikApp.buildTheme(SandikPalette.dark, Brightness.dark),
      home: Scaffold(
        body: SingleChildScrollView(
          child: KismiAktarimIcerik(
            gorunum: _thyao,
            toplam: 10,
            kaynakAdi: 'Ana',
            hedefAdi: 'Emeklilik',
            aktar: (_) async => false,
            ilkKismi: kismi,
          ),
        ),
      ),
    ),
  ));
  await t.pumpAndSettle();
}

Finder _dugmeMetni(String s) => find.descendant(
    of: find.byKey(const ValueKey('kismi-aktarim-dugme')),
    matching: find.text(s));

void main() {
  yaziOlcegiEkseni(() {
    testWidgets('açıklama varlığın kısa adıyla başlar, taşma yok', (t) async {
      await _ac(t);
      expect(find.textContaining('THYAO · Emeklilik portföyüne.'),
          findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('kilitliyken değer cümlesi ve "Premium ile." görünür',
        (t) async {
      await _ac(t, kilitli: true);
      expect(find.textContaining('aynı oranla bölünür'), findsOneWidget);
      expect(find.text('Premium ile.'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('Tamamı seçiliyken düğme "Tamamını aktar"', (t) async {
    await _ac(t);
    expect(_dugmeMetni('Tamamını aktar'), findsOneWidget);
  });

  testWidgets('toplamı aşan miktar hemen hata, geçerli miktar düğmeye yazılır',
      (t) async {
    await _ac(t, kismi: true);
    final alan = find.byKey(const ValueKey('kismi-aktarim-miktar'));
    // Boşken hata yok, düğme düz "Aktar".
    expect(find.textContaining('arasında bir miktar yaz'), findsNothing);
    expect(_dugmeMetni('Aktar'), findsOneWidget);

    await t.enterText(alan, '12');
    await t.pump();
    expect(find.textContaining('arasında bir miktar yaz'), findsOneWidget);
    expect(_dugmeMetni('Aktar'), findsOneWidget);

    await t.enterText(alan, '4');
    await t.pump();
    expect(find.textContaining('arasında bir miktar yaz'), findsNothing);
    expect(_dugmeMetni('4 lot aktar'), findsOneWidget);

    // 0 düğmeye kadar sessiz kalır (davranış düğmede).
    await t.enterText(alan, '0');
    await t.pump();
    expect(find.textContaining('arasında bir miktar yaz'), findsNothing);
    expect(_dugmeMetni('Aktar'), findsOneWidget);
  });

  test('çizgi alarmı: doğrulama paywall\'dan önce', () {
    final src = ekranKaynagiSync('lib/widgets/tam_ekran/cizim_alarm_dugmesi.dart');
    final dogrula = src.indexOf('cizimAlarmDogrusu(cizim,');
    final engel = src.indexOf('l10n.tegAlarmBitti');
    final paywall = src.indexOf("source: 'cizim_alarmi'");
    expect(dogrula, greaterThan(0));
    expect(paywall, greaterThan(0));
    expect(dogrula, lessThan(paywall));
    expect(engel, lessThan(paywall));
  });
}
