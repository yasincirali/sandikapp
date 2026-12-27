import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/main.dart' show SandikApp;
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/kayan_satir.dart';
import 'package:portfoy_takip/widgets/tur_filtre_cipleri.dart';

/// Yana kayan çip satırı (yasin 2026-12-27: "pill'lerin en sağında bir
/// gariplik var"). Kilitlenen kurallar `KayanSatir` başlığında yazılı.
const _adlar = ['1', '5', '10', '100', '1000', '5000', '10000'];

class _Satir extends StatefulWidget {
  const _Satir({super.key, this.secili, this.adlar = _adlar});
  final int? secili;
  final List<String> adlar;
  @override
  State<_Satir> createState() => _SatirState();
}

class _SatirState extends State<_Satir> {
  late int? secili = widget.secili;
  late List<String> adlar = widget.adlar;
  void degistir(VoidCallback f) => setState(f);
  @override
  Widget build(BuildContext context) => KayanSatir(
        secili: secili,
        children: [
          for (final (i, ad) in adlar.indexed)
            SandikFiltreCipi(ad: ad, secili: i == secili, onTap: () {}),
        ],
      );
}

void main() {
  final anahtar = GlobalKey<_SatirState>();
  const cerceve = ValueKey('cerceve');

  Future<void> kur(
    WidgetTester t, {
    int? secili,
    List<String> adlar = _adlar,
    double en = 300,
    double yazi = 1,
    bool koyu = true,
    bool hareketiAzalt = false,
  }) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      theme: SandikApp.buildTheme(
          koyu ? SandikPalette.dark : SandikPalette.light,
          koyu ? Brightness.dark : Brightness.light),
      builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
              textScaler: TextScaler.linear(yazi),
              disableAnimations: hareketiAzalt),
          child: child!),
      home: Builder(
        builder: (context) => Scaffold(
          backgroundColor: context.c.background,
          body: ListView(children: [
            const SizedBox(height: 700),
            Align(
              alignment: Alignment.topLeft,
              child: RepaintBoundary(
                key: cerceve,
                child: ColoredBox(
                  color: context.c.background,
                  child: SizedBox(
                      width: en,
                      child: _Satir(
                          key: anahtar, secili: secili, adlar: adlar)),
                ),
              ),
            ),
            const SizedBox(height: 700),
          ]),
        ),
      ),
    ));
    await t.pump();
    await t.pump();
  }

  ScrollPosition konum(WidgetTester t) => t
      .state<ScrollableState>(find.descendant(
          of: find.byType(KayanSatir), matching: find.byType(Scrollable)))
      .position;

  double okGorunurlugu(WidgetTester t) => t
      .widget<Opacity>(find.ancestor(
          of: find.byIcon(Icons.chevron_right_rounded),
          matching: find.byType(Opacity)))
      .opacity;

  void tamGorunur(WidgetTester t, String ad) {
    final satir = t.getRect(find.byType(KayanSatir));
    final cip = t.getRect(find.widgetWithText(SandikFiltreCipi, ad));
    expect(cip.left, greaterThanOrEqualTo(satir.left - 0.5), reason: ad);
    expect(cip.right, lessThanOrEqualTo(satir.right + 0.5), reason: ad);
  }

  /// Satırın verilen sütunundaki farklı piksel renkleri.
  Future<Set<int>> sutun(WidgetTester t, int Function(int en) x) async =>
      (await t.runAsync(() async {
        final b = t.renderObject<RenderRepaintBoundary>(find.byKey(cerceve));
        final img = await b.toImage();
        final d = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        final px = x(img.width);
        return {
          for (var y = 0; y < img.height; y++)
            d.getUint32((y * img.width + px) * 4)
        };
      }))!;

  for (final koyu in [true, false]) {
    testWidgets(
        'seçili (amber) çip sağ kenardayken blok yok, tamamen solar '
        '(${koyu ? 'koyu' : 'açık'})', (t) async {
      // Asıl kusur: okun kutusu yalnız ikon boyundaydı, amber üstünden ve
      // altından düz bant hâlinde taşıyordu.
      await kur(t, secili: 4);
      konum(t).jumpTo(0);
      // Amber çipi sağ kenarın tam altına getir.
      final satir = t.getRect(find.byType(KayanSatir));
      final cip = t.getRect(find.widgetWithText(SandikFiltreCipi, '1000'));
      konum(t).jumpTo(cip.center.dx - satir.right);
      await t.pumpAndSettle();
      expect(okGorunurlugu(t), 1);
      expect(await sutun(t, (en) => en - 1), hasLength(1),
          reason: 'Kenar sütunu baştan sona zemin rengi olmalı');
      // Solma payının solunda çip hâlâ dolu renginde.
      expect((await sutun(t, (en) => en - 44)).length, greaterThan(1));
    });
  }

  testWidgets('sığan satırda ne solma ne ok', (t) async {
    await kur(t, adlar: ['1', '5'], secili: 1);
    expect(konum(t).maxScrollExtent, 0);
    expect(okGorunurlugu(t), 0);
    expect((await sutun(t, (_) => 20)).length, greaterThan(1),
        reason: 'İlk çip solda tam renginde');
  });

  testWidgets('seçili çip açılışta tamamen görünür (sonda, ortada, ×2 yazı)',
      (t) async {
    for (final i in [6, 3, 0]) {
      await t.pumpWidget(const SizedBox.shrink());
      await kur(t, secili: i);
      tamGorunur(t, _adlar[i]);
      await t.pumpWidget(const SizedBox.shrink());
      await kur(t, secili: i, yazi: 2);
      tamGorunur(t, _adlar[i]);
    }
  });

  testWidgets('sona gelince ok ve sağ solma kapanır', (t) async {
    await kur(t, secili: 6);
    expect(konum(t).extentAfter, 0);
    expect(okGorunurlugu(t), 0);
  });

  testWidgets('seçim değişince kayarak görünür; hareketi azaltta anında',
      (t) async {
    await kur(t, secili: 0);
    anahtar.currentState!.degistir(() => anahtar.currentState!.secili = 6);
    await t.pump();
    await t.pump(); // animasyonun ilk karesi (geçen süre 0)
    await t.pump(const Duration(milliseconds: 60));
    expect(konum(t).pixels, greaterThan(0));
    expect(konum(t).extentAfter, greaterThan(0), reason: 'hâlâ yolda');
    await t.pumpAndSettle();
    tamGorunur(t, '10000');

    await t.pumpWidget(const SizedBox.shrink());
    await kur(t, secili: 0, hareketiAzalt: true);
    anahtar.currentState!.degistir(() => anahtar.currentState!.secili = 6);
    await t.pump();
    await t.pump();
    tamGorunur(t, '10000');
  });

  testWidgets('açılış ve seçim üst sayfayı kaydırmaz', (t) async {
    await kur(t, secili: 6);
    final sayfa = t
        .state<ScrollableState>(find
            .descendant(
                of: find.byType(ListView), matching: find.byType(Scrollable))
            .first)
        .position;
    expect(sayfa.pixels, 0);
  });

  testWidgets('elle kaydıran geri çekilmez; yeni seçim yine gösterilir',
      (t) async {
    await kur(t, secili: 0);
    await t.drag(find.byType(KayanSatir), const Offset(-150, 0));
    await t.pumpAndSettle();
    final yer = konum(t).pixels;
    expect(yer, greaterThan(100));
    // Aynı seçimle yeniden çizim ve yeni çip satırı geri almaz.
    anahtar.currentState!
        .degistir(() => anahtar.currentState!.adlar = [..._adlar, '50000']);
    await t.pumpAndSettle();
    expect(konum(t).pixels, yer);
    anahtar.currentState!.degistir(() => anahtar.currentState!.secili = 1);
    await t.pumpAndSettle();
    tamGorunur(t, '5');
  });

  testWidgets('içerik sonradan büyürse ok bayat kalmaz', (t) async {
    await kur(t, adlar: ['1', '5']);
    expect(okGorunurlugu(t), 0);
    anahtar.currentState!.degistir(() => anahtar.currentState!.adlar = _adlar);
    await t.pump();
    await t.pump();
    expect(okGorunurlugu(t), 1);
  });

  test('yatay kaydırma yalnız KayanSatir\'da yazılır', () {
    final ihlal = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.path.endsWith('widgets/kayan_satir.dart') &&
            !f.path.endsWith(r'widgets\kayan_satir.dart') &&
            f.readAsStringSync().contains('scrollDirection: Axis.horizontal'))
          f.path
    ];
    expect(ihlal, isEmpty,
        reason: 'Yana kayan çip satırı için KayanSatir kullan');
  });
}
