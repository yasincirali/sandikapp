import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/models/kosul_alarmi.dart';
import 'package:portfoy_takip/models/seviye_alarmi.dart' show SeviyeYon;
import 'package:portfoy_takip/services/gosterge_degeri.dart';

/// Alarmlarım koşul satırının "Şu an RSI: 42,3" değeri (2026-12-01): kurma
/// sayfasıyla aynı hesap; Pine ve `alertcondition` sayı vermez, seri yoksa
/// satır eskisi gibi (uydurma sayı yok).
void main() {
  final simdi = DateTime.now();
  // Son 80 gün, dalgalı yükseliş: RSI 50'nin üstünde, 100 değil.
  final seri = [
    for (var i = 80; i >= 1; i--)
      (
        simdi.subtract(Duration(days: i)).millisecondsSinceEpoch,
        100 + (80 - i) * 0.5 + (i % 3 == 0 ? -0.9 : 0),
      )
  ];

  KosulAlarmi alarm({String kaynak = 'yerlesik', String cizgi = 'RSI'}) =>
      KosulAlarmi(
        id: 'k1',
        userId: 'u',
        symbol: 'THYAO',
        label: "THYAO · RSI 30'un altına inerse",
        kaynak: kaynak,
        gosterge: kaynak == 'yerlesik' ? 'rsi' : null,
        parametreler: const {'periyot': 14},
        cizgi: cizgi,
        karsi: 'esik',
        esik: 30,
        yon: SeviyeYon.asagi,
        createdAt: simdi,
      );

  double? oku(KosulAlarmi a, {List<(int, double)>? noktalar}) {
    final c = ProviderContainer(overrides: [
      gostergeSerisiProvider
          .overrideWith((ref, s) async => noktalar ?? seri),
    ]);
    addTearDown(c.dispose);
    final anahtar = (alarm: a, canli: 140.5);
    c.listen(kosulDegeriProvider(anahtar), (_, __) {});
    return c.read(kosulDegeriProvider(anahtar));
  }

  test('yerleşik RSI: şu anki değer 0-100 arasında', () async {
    final a = alarm();
    final c = ProviderContainer(overrides: [
      gostergeSerisiProvider.overrideWith((ref, s) async => seri),
    ]);
    addTearDown(c.dispose);
    await c.read(gostergeSerisiProvider('THYAO').future);
    final v = c.read(kosulDegeriProvider((alarm: a, canli: 140.5)));
    expect(v, isNotNull);
    expect(v!, inExclusiveRange(50, 100));
  });

  test('Pine ve alertcondition sayı vermez', () {
    expect(oku(alarm(kaynak: 'pine')), isNull);
    expect(oku(alarm(cizgi: 'alertcondition:Yükseliş')), isNull);
  });

  test('seri yokken null', () async {
    final c = ProviderContainer(overrides: [
      gostergeSerisiProvider.overrideWith((ref, s) async => const []),
    ]);
    addTearDown(c.dispose);
    await c.read(gostergeSerisiProvider('THYAO').future);
    expect(c.read(kosulDegeriProvider((alarm: alarm(), canli: 140.5))), isNull);
  });
}
