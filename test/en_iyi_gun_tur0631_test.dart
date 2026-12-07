import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoy_takip/services/period_summary_service.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/utils/money_format.dart';
import 'package:portfoy_takip/widgets/para_akisi_karti.dart' show KilitSatiri;
import 'package:portfoy_takip/widgets/period_summary_view.dart';

/// "En iyi ve en zor gün" kartı, Ar-Ge 7 Ara 22:06 (tur 31):
///  1. Başlık satırlarla aynı kuraldan: tek gün → o günün adı; hiç artı ya
///     da hiç eksi gün yoksa nötr "uç günler".
///  2. Kilitli hâl açık hâlin iki satırını çizer: nokta + etiket + kilit;
///     ok/renk/yüzde sızmaz, altta tek kilit satırı.
///  3. Günün TL hareketi yüzdenin altında; bakiye gizliyken maskeli.
///  4. Kilit satırı, etkileyen ölçüldüyse nedenin varlığını söyler.

final _bugun = DateTime(2026, 11, 11, 12);

/// Gün satırının işaretli gri tutarı ("+₺3.100" / "−₺3.420"). Renk şartı:
/// dönem kartının kendi "+₺3.000"ı kazanç renginde, karışmasın.
final _gunTutari = find.byWidgetPredicate((w) =>
    w is Text &&
    w.style?.color == SandikPalette.light.text58 &&
    RegExp(r'^[+−]₺').hasMatch(w.data ?? ''));

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  test('servis günün akıştan arındırılmış TL hareketini taşır', () {
    // 2-10 Kas hafta içi; 9 Kas +%3 (en iyi), 10 Kas −%2 (en zor).
    final gunler = [
      for (final d in [2, 3, 4, 5, 6, 9, 10]) DateTime(2026, 11, d, 18),
    ];
    const carpan = [1.0, 1.01, 1.005, 1.02, 0.99, 1.03, 0.98];
    final seri = <int, double>{};
    var v = 1000.0;
    final degerler = <double>[];
    for (var i = 0; i < gunler.length; i++) {
      v *= carpan[i];
      degerler.add(v);
      seri[gunler[i].millisecondsSinceEpoch] = v;
    }
    final r = PeriodSummaryService.enIyiEnZorGun(seri,
        lotlar: const [],
        fromMs: DateTime(2026, 10, 1).millisecondsSinceEpoch,
        toMs: _bugun.millisecondsSinceEpoch,
        bugun: _bugun)!;
    expect(r.enIyi.piyasaTRY, closeTo(degerler[5] - degerler[4], 1e-9));
    expect(r.enZor!.piyasaTRY, closeTo(degerler[6] - degerler[5], 1e-9));
  });

  Future<void> kur(WidgetTester tester,
      {required ({DonemGunu enIyi, DonemGunu? enZor}) gunler,
      bool kilitli = false,
      BazPara baz = const BazPara.lira(),
      double olcek = 1,
      double genislik = 390}) async {
    tester.view.physicalSize = Size(genislik, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
      theme: ThemeData(
          brightness: Brightness.light, extensions: [SandikPalette.light]),
      home: MediaQuery(
        data: MediaQueryData(
            size: Size(genislik, 2400), textScaler: TextScaler.linear(olcek)),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: PeriodSummaryView(
              summary: PeriodSummary(
                period: SummaryPeriod.birAy,
                start: DateTime(2026, 10, 11),
                end: _bugun,
                baslangicTRY: 100000,
                sonTRY: 103000,
                katkiTRY: 0,
                piyasaTRY: 3000,
                getiriPct: 3,
                enIyiEnZorGun: gunler,
              ),
              simdi: _bugun,
              anaRakamGizli: true,
              enIyiGunGorunur: true,
              enIyiGunKilitli: kilitli,
              baz: baz,
            ),
          ),
        ),
      ),
    )));
    await tester.pumpAndSettle();
  }

  final iyi = DonemGunu(DateTime(2026, 11, 4), 3.2);
  final zor = DonemGunu(DateTime(2026, 10, 23), -2.1);

  group('1 · başlık satırla aynı kuraldan', () {
    for (final kilitli in [false, true]) {
      final k = kilitli ? 'kilitli' : 'açık';
      testWidgets('$k: tek artı gün → "en iyi günü"', (tester) async {
        await kur(tester, kilitli: kilitli, gunler: (enIyi: iyi, enZor: null));
        expect(find.text('Dönemin en iyi günü'), findsOneWidget);
        expect(find.text('Dönemin en iyi ve en zor günü'), findsNothing);
      });
      testWidgets('$k: tek eksi gün → "en az düşen günü"', (tester) async {
        await kur(tester,
            kilitli: kilitli,
            gunler: (enIyi: DonemGunu(DateTime(2026, 11, 4), -0.3), enZor: null));
        expect(find.text('Dönemin en az düşen günü'), findsOneWidget);
      });
      testWidgets('$k: karışık iki gün → eski başlık', (tester) async {
        await kur(tester, kilitli: kilitli, gunler: (enIyi: iyi, enZor: zor));
        expect(find.text('Dönemin en iyi ve en zor günü'), findsOneWidget);
      });
      testWidgets('$k: hepsi eksi → nötr "uç günleri"', (tester) async {
        await kur(tester, kilitli: kilitli, gunler: (
          enIyi: DonemGunu(DateTime(2026, 11, 4), -0.3),
          enZor: zor,
        ));
        expect(find.text('Dönemin uç günleri'), findsOneWidget);
        expect(find.textContaining('en iyi'), findsNothing);
      });
      testWidgets('$k: hepsi artı → nötr "uç günleri"', (tester) async {
        await kur(tester, kilitli: kilitli, gunler: (
          enIyi: iyi,
          enZor: DonemGunu(DateTime(2026, 10, 23), 0.4),
        ));
        expect(find.text('Dönemin uç günleri'), findsOneWidget);
      });
    }
  });

  group('2 · kilitli hâl açık hâlin düzenini çizer', () {
    testWidgets('iki satır + kilit ikonu, ok/yüzde yok, tek kilit satırı',
        (tester) async {
      await kur(tester, kilitli: true, gunler: (
        enIyi: DonemGunu(iyi.gun, iyi.pct, piyasaTRY: 3100),
        enZor: DonemGunu(zor.gun, zor.pct,
            piyasaTRY: -2100, oGundenBeriPct: 6.1),
      ));
      expect(find.text('En iyi gün · 4 Kasım'), findsOneWidget);
      expect(find.text('En zor gün · 23 Ekim'), findsOneWidget);
      // İki satırın kilidi + alttaki KilitSatiri'nin kendi kilidi.
      expect(find.byIcon(Icons.lock_outline_rounded), findsNWidgets(3));
      final kilit =
          tester.widget<Icon>(find.byIcon(Icons.lock_outline_rounded).first);
      expect(kilit.size, SandikSpace.md);
      expect(kilit.color, SandikPalette.light.amberText);
      expect(kilit.semanticLabel, 'Kilitli');
      expect(find.byIcon(Icons.circle), findsNWidgets(2));
      expect(find.byIcon(Icons.arrow_upward_rounded), findsNothing);
      expect(find.byIcon(Icons.arrow_downward_rounded), findsNothing);
      expect(find.textContaining('%'), findsNothing);
      expect(_gunTutari, findsNothing);
      expect(find.byType(KilitSatiri), findsOneWidget);
      final satir = tester.widget<KilitSatiri>(find.byType(KilitSatiri));
      expect(satir.kaynak, 'en_iyi_gun');
      expect(satir.kilitEtiketi, isNull);
      // Renk sızmaz: hiçbir ikon kazanç/kayıp renginde değil.
      for (final i in tester.widgetList<Icon>(find.byType(Icon))) {
        expect(i.color, isNot(SandikPalette.light.gain));
        expect(i.color, isNot(SandikPalette.light.loss));
      }
    });

    testWidgets('3.1× ve 320 pt: kilitli iki satır taşmaz', (tester) async {
      await kur(tester,
          kilitli: true,
          olcek: 3.1,
          genislik: 320,
          gunler: (
            enIyi: DonemGunu(iyi.gun, iyi.pct, etkileyen: 'GARAN'),
            enZor: zor,
          ));
      expect(tester.takeException(), isNull);
      expect(find.text('En zor gün · 23 Ekim'), findsOneWidget);
    });
  });

  group('3 · günün TL hareketi', () {
    testWidgets('yüzdenin altında gri tutar, a11y cümlesinde',
        (tester) async {
      final semantik = tester.ensureSemantics();
      await kur(tester, gunler: (
        enIyi: DonemGunu(iyi.gun, iyi.pct, piyasaTRY: 3100),
        enZor: DonemGunu(zor.gun, zor.pct, piyasaTRY: -3420),
      ));
      final eksi = find.text('−₺3.420');
      expect(eksi, findsOneWidget);
      expect(find.text('+₺3.100'), findsOneWidget);
      expect(tester.widget<Text>(eksi).style?.color, SandikPalette.light.text58);
      expect(find.bySemanticsLabel('En zor gün · 23 Ekim, −%2,1, −₺3.420.'),
          findsOneWidget);
      semantik.dispose();
    });

    testWidgets('bakiye gizliyken maskeli', (tester) async {
      await kur(tester,
          baz: const BazPara.lira().gizlenmis(),
          gunler: (
            enIyi: DonemGunu(iyi.gun, iyi.pct, piyasaTRY: 3100),
            enZor: DonemGunu(zor.gun, zor.pct, piyasaTRY: -3420),
          ));
      expect(find.textContaining('3.420'), findsNothing);
      expect(find.textContaining('3.100'), findsNothing);
      expect(find.text('−₺••••'), findsOneWidget);
    });

    testWidgets('ölçülmediyse (null) satır yok', (tester) async {
      await kur(tester, gunler: (enIyi: iyi, enZor: zor));
      expect(_gunTutari, findsNothing);
    });

    testWidgets('3.1× ve 320 pt: tutar satırıyla taşma yok', (tester) async {
      await kur(tester,
          olcek: 3.1,
          genislik: 320,
          gunler: (
            enIyi: DonemGunu(iyi.gun, iyi.pct, piyasaTRY: 123456),
            enZor: DonemGunu(zor.gun, zor.pct,
                piyasaTRY: -98765, oGundenBeriPct: 6.1),
          ));
      expect(tester.takeException(), isNull);
    });
  });

  group('4 · kilit satırı metni', () {
    testWidgets('etkileyen ölçüldüyse nedenin varlığını söyler',
        (tester) async {
      await kur(tester, kilitli: true, gunler: (
        enIyi: iyi,
        enZor: DonemGunu(zor.gun, zor.pct,
            etkileyen: 'THYAO', etkileyenTRY: -1240),
      ));
      expect(
          find.text(
              "Ne kadar olduğu ve o gün seni en çok etkileyen varlık Premium'da"),
          findsOneWidget);
      expect(find.textContaining('THYAO'), findsNothing);
    });

    testWidgets('etkileyen yoksa yalnız tutar vaat edilir', (tester) async {
      await kur(tester, kilitli: true, gunler: (enIyi: iyi, enZor: zor));
      expect(find.text("Ne kadar olduğu Premium'da"), findsOneWidget);
    });
  });
}
