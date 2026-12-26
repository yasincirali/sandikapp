import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/main.dart';
import 'package:portfoy_takip/theme/sandik.dart';

/// Yazı rolleri (tasarım şartnamesi 2026-12-26).
///
/// Tema yalnız yedi boy kullanır ve 11'in altına inmez (Apple HIG iOS alt
/// sınırı). Eskiden etiketler 9-10 puntoydu; 143 kullanım okunamayacak
/// kadar küçüktü. Ara boy eklemek hiyerarşiyi bulanıklaştırır.
void main() {
  final roller = {34.0, 28.0, 22.0, 17.0, 15.0, 13.0, 11.0};

  for (final (palet, parlaklik) in [
    (SandikPalette.dark, Brightness.dark),
    (SandikPalette.light, Brightness.light),
  ]) {
    test('tema stilleri yedi rolden biridir ($parlaklik)', () {
      final t = SandikApp.buildTheme(palet, parlaklik).textTheme;
      final stiller = [
        t.displayLarge, t.displayMedium, t.displaySmall, //
        t.headlineLarge, t.headlineMedium, t.headlineSmall,
        t.titleLarge, t.titleMedium, t.titleSmall,
        t.bodyLarge, t.bodyMedium, t.bodySmall,
        t.labelLarge, t.labelMedium, t.labelSmall,
      ];
      for (final s in stiller) {
        expect(roller, contains(s?.fontSize));
      }
    });
  }

  test('ekran kodunda 11 altı ham yazı boyu yok', () {
    final desen = RegExp(r'fontSize: *([0-9.]+)');
    final kucukler = <String>[];
    for (final f in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        // PDF çıktısı basılı sayfadır, ekran değil.
        .where((f) => !f.path.contains('disa_aktarim'))) {
      for (final m in desen.allMatches(f.readAsStringSync())) {
        if (double.parse(m[1]!) < 11) kucukler.add('${f.path}: ${m[1]}');
      }
    }
    expect(kucukler, isEmpty);
  });
}
