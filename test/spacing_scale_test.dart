import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Boşluk ölçeği denetimi — **cırcır (ratchet)** testi.
///
/// Tek ölçek: 4 · 8 · 12 · 16 · 24 · 32 · 48 (tasarım şartnamesi, yasin
/// 2026-12-26). 2026-08-10'da ölçek koda uydurulmuş, 2 pt adımla on iki
/// basamağa çıkmıştı; aynı iş ekrandan ekrana 10/12/14 boşlukla duruyordu.
/// Ara basamaklar (2, 6, 10, 14, 20) kalktı, ölçek dışı sayı kalmadı.
///
/// **Eşik düşerse azalt.** Bu sayı yalnızca aşağı gitmeli.
void main() {
  // Ölçek: SandikSpace'teki tüm değerler.
  const scale = <int>{4, 8, 12, 16, 24, 32, 48};

  /// Tema tanımının kendisi ham sayı kullanmak zorunda.
  /// PDF yazıcıları kâğıt çizer, ekran ölçeği orada geçersiz (2026-10-30).
  bool skip(String path) =>
      path.endsWith('sandik.dart') ||
      path.endsWith('main.dart') ||
      path.replaceAll(r'\', '/').contains('lib/services/disa_aktarim/');

  List<({String file, int line, int value})> collect() {
    final out = <({String file, int line, int value})>[];
    final patterns = <RegExp>[
      // Çocuksuz SizedBox boşluktur; çocuklu olan bir boyuttur (44'lük
      // dokunma alanı, 22'lik ikon kutusu), ölçek onu bağlamaz.
      RegExp(r'SizedBox\(\s*(?:height|width):\s*(\d+)(?:\.0)?\s*,?\s*\)'),
      RegExp(r'EdgeInsets\.all\(\s*(\d+)(?:\.0)?\s*\)'),
    ];

    for (final e in Directory('lib').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      if (skip(e.path)) continue;
      final src = e.readAsStringSync();
      for (final p in patterns) {
        for (final m in p.allMatches(src)) {
          final v = int.parse(m.group(1)!);
          // Çok büyük değerler boşluk değil, boyut kısıtıdır (örn. 300pt
          // grafik yüksekliği) — ölçek onları kapsamaz.
          if (v > 48) continue;
          if (scale.contains(v)) continue;
          final line = '\n'.allMatches(src.substring(0, m.start)).length + 1;
          out.add((file: e.path, line: line, value: v));
        }
      }
    }
    return out;
  }

  test('ölçek dışı boşluk sayısı artmamalı', () {
    // 2026-08-10 ölçümü: ölçek genişletildikten SONRA kalan tam sayı.
    // Boşluk bırakılmadı — gevşek eşik cırcırı işlevsiz kılar.
    // Kalanlar: 3 (×14), 28 (×13), 18 (×9), 22, 36, 40, 44, 46, 1, 5.
    // 2026-10-30: PDF yazıcıları sayımdan çıktı → 40.
    // 2026-11-12: gerçek 36'ya inmişti (eşik güncellenmemişti; Varlık Ekle
    // turunda yeni ölçek dışı boşluk eklenmedi) → 36.
    // 2026-11-26: Ayarlar'ın bölüm araları tek değere (SandikSpace.xl)
    // indi, yedi ham 28 kalktı (Ar-Ge 26 Kas 02:03 #5) → 29.
    // 2026-12-26: ara basamaklar kalktı; kalan ikisi boşluk değil (saç teli
    // çizgi, bir yorum satırı) → 2.
    const esik = 2;

    final offenders = collect();

    expect(
      offenders.length,
      lessThanOrEqualTo(esik),
      reason: 'Ölçek dışı boşluk sayısı $esik idi, şimdi '
          '${offenders.length}. Yeni boşluklar `SandikSpace` içinden '
          'seçilmeli (4/8/12/16/24/32/48).\n'
          '${offenders.take(15).map((o) => "${o.file}:${o.line} — ${o.value}").join("\n")}',
    );
  });

  test('ölçek 4pt adımlı ve tutarlı', () {
    final sorted = scale.toList()..sort();
    for (final v in sorted) {
      expect(v % 4, 0, reason: '$v: ölçek 4pt adımlı olmalı.');
    }
    // Ölçeğin kendisi kaynakta gerçekten tanımlı mı?
    final src = File('lib/theme/sandik.dart').readAsStringSync();
    for (final v in sorted) {
      expect(
        RegExp(r'static const double \w+ = ' + v.toString() + r'\s*;')
            .hasMatch(src),
        isTrue,
        reason: '$v ölçekte sayılıyor ama SandikSpace içinde tanımlı değil.',
      );
    }
  });
}
