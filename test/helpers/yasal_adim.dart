import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/widgets/yasal_adimlar.dart';

/// Kayıt ekranı ve yeniden onay kapısı ortak adım listesinin
/// (`YasalAdimListesi`, 2026-10-05) test yardımcıları.

/// `pushGuarded`'ın çift dokunma penceresi GERÇEK saatle ölçülür (500 ms);
/// önceki itme pencerede kalmasın.
Future<void> gercekBekle(WidgetTester tester) => tester
    .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 550)));

/// Uyarı / Açık Rıza satırlarının işaretlenmemiş kutusu. Sade düzende
/// (2026-12-07) üç satır da bağlantılı cümleli [YasalIsaretSatiri]; uyarı ve
/// rıza satırı anahtarından (`yasal-satir-<tür>`) ayrılır, kutu satırı
/// `yasal-satir-kutu`.
final Finder bekleyenOkumaKutusu = find.byWidgetPredicate((w) =>
    w is YasalIsaretSatiri &&
    !w.isaretli &&
    (w.key == const ValueKey('yasal-satir-yatirimUyarisi') ||
        w.key == const ValueKey('yasal-satir-acikRiza')));

/// Kutu satırı (Koşullar + 18+ + bilgilendirildim).
final Finder kutuSatiri = find.byKey(const ValueKey('yasal-satir-kutu'));

/// Uyarı / Açık Rıza satırlarını [adet] kez kutusundan onaylar.
/// Liste tembel kurulabilir (dar ekran): her seferinde kutu görünene kadar
/// kaydırılır.
Future<void> adimlariOnayla(WidgetTester tester, {required int adet}) async {
  for (var i = 0; i < adet; i++) {
    // Sade düzende iki bekleyen satır aynı anda kurulu olabilir:
    // `scrollUntilVisible` tek eşleşme ister, `.first` ise boş bulucuda
    // hata verir. Satır kurulana kadar elle kaydır, sonra ilkini göster.
    final liste = find.byType(Scrollable).first;
    for (var j = 0; j < 50 && bekleyenOkumaKutusu.evaluate().isEmpty; j++) {
      await tester.drag(liste, const Offset(0, -200));
      await tester.pump();
    }
    await tester.ensureVisible(bekleyenOkumaKutusu.first);
    await tester.pumpAndSettle();
    await tester.tap(bekleyenOkumaKutusu.first);
    await tester.pumpAndSettle();
  }
}
