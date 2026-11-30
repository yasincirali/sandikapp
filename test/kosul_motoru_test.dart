import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/services/kosul_motoru.dart';

/// Koşul alarmı motoru (0189): yerleşik şablonlar, kendi Pine kodunun
/// `alertcondition`'ı, geçiş sayımı ve sunucu paketinin bayatlığı.
List<double> _seri(int n) => [
      for (var i = 0; i < n; i++) 100 + 10 * math.sin(i / 7) + i * 0.1,
    ];

void main() {
  final k = _seri(300);

  test('her yerleşik gösterge son çubukta bir ölçüm verir', () {
    for (final g in YerlesikKosul.hepsi) {
      final v = YerlesikKosul.varsayilanKosul(g);
      final s = kosulSerisi(
        KosulTanimi(
            gosterge: g,
            cizgi: v.cizgi,
            karsi: v.karsi,
            karsiCizgi: v.karsiCizgi,
            esik: v.esik),
        k,
      );
      expect(s.son, isNotNull, reason: g);
    }
  });

  test('RSI 0-100 aralığında; eşik seviye olarak döner', () {
    final s = kosulSerisi(
        const KosulTanimi(
            gosterge: 'rsi', cizgi: 'RSI', karsi: 'esik', esik: 30),
        k);
    expect(s.son!.deger, inInclusiveRange(0, 100));
    expect(s.son!.seviye, 30);
  });

  test('alertcondition 1/0 serisi 0,5 eşiğine karşı ölçülür', () {
    const kod = '//@version=5\nindicator("x")\nr = ta.rsi(close, 14)\n'
        'alertcondition(ta.crossover(r, 50), "RSI 50 üstü", "m")\nplot(r)';
    final secenek = betikSecenekleri(kod, k);
    expect(secenek.kosullar, ['RSI 50 üstü']);
    final s = kosulSerisi(
        const KosulTanimi(
            kod: kod,
            cizgi: '${kAlarmKosuluOneki}RSI 50 üstü',
            karsi: 'esik'),
        k);
    expect(s.seviye.last, 0.5);
    expect(s.deger.where((v) => v == 1).length, greaterThan(0));
    // Kesişim bir çubukluk olaydır: her 1'den sonra 0 gelir.
    expect(kosulGecisSayisi(s, 'yukari'),
        s.deger.where((v) => v == 1).length);
  });

  test('bulunmayan çizgi ve bozuk kod KosulHatasi', () {
    expect(
        () => kosulSerisi(
            const KosulTanimi(
                gosterge: 'rsi', cizgi: 'YOK', karsi: 'esik', esik: 1),
            k),
        throwsA(isA<KosulHatasi>()));
    expect(
        () => kosulSerisi(
            const KosulTanimi(kod: 'plot(', cizgi: 'x', karsi: 'esik', esik: 1),
            k),
        throwsA(isA<KosulHatasi>()));
  });

  test('veri yetmezse son null (uydurma yok)', () {
    final s = kosulSerisi(
        const KosulTanimi(
            gosterge: 'ema_kesisim',
            parametreler: {'kisa': 50, 'uzun': 200},
            cizgi: 'Kısa EMA',
            karsi: 'cizgi',
            karsiCizgi: 'Uzun EMA'),
        _seri(60));
    expect(s.son, isNull);
  });

  test('geçiş sayımı yönü ve ilk tarafı dikkate alır', () {
    const s = KosulSerisi([1, 3, 1, 3, 1], [2, 2, 2, 2, 2]);
    expect(kosulGecisSayisi(s, 'yukari'), 2);
    expect(kosulGecisSayisi(s, 'asagi'), 2);
    expect(kosulGecisSayisi(s, 'her_ikisi'), 4);
    expect(kosulGecisSayisi(s, 'her_ikisi', sonCubuk: 2), 2);
  });

  test('JSON gidiş-dönüş sunucu girdisiyle aynı alanlar', () {
    const t = KosulTanimi(
        gosterge: 'macd',
        parametreler: {'hizli': 12},
        cizgi: 'MACD',
        karsi: 'cizgi',
        karsiCizgi: 'Sinyal');
    final j = jsonDecode(jsonEncode(t.toJson())) as Map<String, Object?>;
    expect(j.keys, containsAll(['gosterge', 'kod', 'cizgi', 'karsi', 'karsi_cizgi', 'esik']));
    final geri = KosulTanimi.fromJson(j);
    expect(geri.karsiCizgi, 'Sinyal');
    expect(geri.parametreler['hizli'], 12);
  });

  // Sunucu paketi (`kosul_motoru.js`) Dart kaynağından üretilir; kaynak
  // değişip paket yeniden üretilmezse sunucu eski hesabı yapar ve ekranla
  // bildirim ayrışır. Özet `tool/kosul_motoru/derle.sh` ile aynı sırada.
  test('kosul_motoru.js kaynakla güncel', () {
    final dosyalar = [
      'lib/services/kosul_motoru.dart',
      ...(Directory('lib/services/gosterge_betigi')
              .listSync()
              .whereType<File>()
              .map((f) => f.path)
              .where((p) => p.endsWith('.dart'))
              .toList()
            ..sort()),
      'tool/kosul_motoru/main.dart',
    ];
    final baytlar = <int>[
      for (final p in dosyalar) ...File(p).readAsBytesSync(),
    ];
    final ozet = sha256.convert(baytlar).toString().substring(0, 16);
    final js =
        File('supabase/functions/_shared/kosul_motoru.js').readAsLinesSync();
    expect(js[1], '// kaynak-ozeti: $ozet',
        reason: 'Paket bayat: bash tool/kosul_motoru/derle.sh');
  });
}
