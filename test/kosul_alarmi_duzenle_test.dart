import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/models/kosul_alarmi.dart';
import 'package:portfoy_takip/models/ozel_gosterge.dart';
import 'package:portfoy_takip/models/seviye_alarmi.dart' show SeviyeYon;
import 'package:portfoy_takip/providers/ozel_gosterge_provider.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart'
    show premiumKilitliProvider;
import 'package:portfoy_takip/providers/premium_provider.dart'
    show premiumOzellikleriGorunurProvider;
import 'package:portfoy_takip/services/gosterge_degeri.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/alarm_kur_sheet.dart' show AlarmAdayi;
import 'package:portfoy_takip/widgets/kosul_alarmi_sheet.dart';

class _Bos extends OzelGostergelerNotifier {
  @override
  Future<List<OzelGosterge>> build() async => const [];
}

/// Koşul alarmını düzenleme (2026-12-01): sayfa alarmın ayarlarıyla dolu
/// açılır. Eşiği 30'dan 25'e çekmek için alarmı silip kurmak gerekiyordu.
void main() {
  final simdi = DateTime.now();
  final seri = [
    for (var i = 80; i >= 1; i--)
      (
        simdi.subtract(Duration(days: i)).millisecondsSinceEpoch,
        100 + (80 - i) * 0.5 + (i % 3 == 0 ? -0.9 : 0),
      )
  ];

  Future<void> kur(WidgetTester tester, KosulAlarmi d) async {
    tester.view.physicalSize = const Size(390 * 3, 1600 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        gostergeSerisiProvider.overrideWith((ref, s) async => seri),
        ozelGostergelerProvider.overrideWith(_Bos.new),
        premiumKilitliProvider.overrideWithValue(false),
        premiumOzellikleriGorunurProvider.overrideWithValue(false),
      ],
      child: MaterialApp(
        theme: ThemeData(
            brightness: Brightness.dark,
            extensions: const [SandikPalette.dark]),
        home: Scaffold(
          body: KosulAlarmiSayfasi(
            aday: const AlarmAdayi('THYAO.IS', 'THYAO', 140.5),
            duzenlenen: d,
            kur: (_) async {},
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  KosulAlarmi rsi({double esik = 25, bool tekrar = true}) => KosulAlarmi(
        id: 'k1',
        userId: 'u',
        symbol: 'THYAO.IS',
        label: "THYAO · RSI 25'in altına inerse",
        kaynak: 'yerlesik',
        gosterge: 'rsi',
        parametreler: const {'periyot': 14},
        cizgi: 'RSI',
        karsi: 'esik',
        esik: esik,
        yon: SeviyeYon.asagi,
        tekrar: tekrar,
        createdAt: simdi,
      );

  testWidgets('farklı eşik kendi alanına yazılır, tekrar açık gelir',
      (tester) async {
    await kur(tester, rsi());
    final alan = tester.widgetList<TextField>(find.byType(TextField));
    expect(alan.any((t) => t.controller?.text == '25'), isTrue);
    final anahtar = tester.widgetList<Switch>(find.byType(Switch));
    expect(anahtar.any((s) => s.value), isTrue);
  });

  testWidgets('şablon eşiğinde alan boş kalır', (tester) async {
    await kur(tester, rsi(esik: 30, tekrar: false));
    final alan = tester.widgetList<TextField>(find.byType(TextField));
    expect(alan.every((t) => (t.controller?.text ?? '').isEmpty), isTrue);
  });
}
