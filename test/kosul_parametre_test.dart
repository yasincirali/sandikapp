import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/services/kosul_motoru.dart';
import 'package:portfoy_takip/widgets/kosul_alarmi_sheet.dart';

/// Koşul alarmında pencere ayarı (2026-11-30): her yerleşik gösterge
/// ayarlanabilir, değer hesaba gerçekten girer.
void main() {
  test('her yerleşik göstergenin ayarı var; anahtarlar şablonla aynı', () {
    for (final g in YerlesikKosul.hepsi) {
      final t = kosulParametreTanimlari(g);
      expect(t, isNotEmpty, reason: g);
      expect(t.map((e) => e.anahtar).toSet(),
          YerlesikKosul.varsayilan(g).keys.toSet(),
          reason: g);
    }
  });

  test('EMA 50/200 kesişimi kurulabilir kalır', () {
    final uzun = kosulParametreTanimlari(YerlesikKosul.emaKesisim)
        .firstWhere((t) => t.anahtar == 'uzun');
    expect(uzun.enCok, greaterThanOrEqualTo(200));
  });

  test('periyot hesabı değiştirir', () {
    final k = [for (var i = 0; i < 300; i++) 100 + 10 * math.sin(i / 7)];
    KosulSerisi s(int p) => kosulSerisi(
        KosulTanimi(
            gosterge: 'rsi',
            parametreler: {'periyot': p},
            cizgi: 'RSI',
            karsi: 'esik',
            esik: 30),
        k);
    expect(s(14).son!.deger, isNot(closeTo(s(30).son!.deger, 1e-9)));
  });

  // Teknik analiz panelinden alarm (2026-12-01): alarmı olan her panel
  // göstergesi bir yerleşik koşula düşer; Bollinger ve ADX'in koşul alarmı yok.
  test('panel göstergesi → yerleşik koşul', () {
    expect(kosulYerlesikKarsiligi('rsi'), YerlesikKosul.rsi);
    expect(kosulYerlesikKarsiligi('macd'), YerlesikKosul.macd);
    expect(kosulYerlesikKarsiligi('stochastic'), YerlesikKosul.stochastic);
    expect(kosulYerlesikKarsiligi('williams_r'), YerlesikKosul.williamsR);
    expect(kosulYerlesikKarsiligi('cci'), YerlesikKosul.cci);
    expect(kosulYerlesikKarsiligi('ema'), YerlesikKosul.emaKesisim);
    expect(kosulYerlesikKarsiligi('bollinger'), isNull);
    expect(kosulYerlesikKarsiligi('adx'), isNull);
    expect(kosulYerlesikKarsiligi(null), isNull);
  });
}
