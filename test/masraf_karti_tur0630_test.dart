import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/config/pref_keys.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/main.dart' show SandikApp;
import 'package:portfoy_takip/services/varlik_masraflari.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/utils/money_format.dart';
import 'package:portfoy_takip/widgets/masraf_karti.dart';
import 'package:portfoy_takip/widgets/para_akisi_karti.dart' show KilitSatiri;
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/kaynak.dart';

/// Ar-Ge 7 Ara 17:08 (UI/UX turu 30): Masraflar kartı. #1 bakiye gizli ve
/// baz para birimi, #2 kilit sayısı yalnız dolu kalemler, #3 satın alma
/// sonrası döküm tam açılır, #4 satır tek odak ve "—" sözle, iç: ölçüm
/// yalnız döküm satırları çizilince.
const _odenen = MasrafKalemi(
    baslik: 'İşlem komisyonu',
    aciklama: 'Kayıtlı komisyonların toplamı.',
    nitelik: MasrafNiteligi.odendi,
    tutarTry: 400);
const _oranli = MasrafKalemi(
    baslik: 'SEC ücreti',
    aciklama: 'Satışta kesilir.',
    nitelik: MasrafNiteligi.tahmini,
    oran: 0.0000206);
const _bos = MasrafKalemi(
    baslik: 'Saklama ücreti',
    aciklama: 'Aracı kurumuna göre değişir.',
    nitelik: MasrafNiteligi.bilgi);
const _bos2 = MasrafKalemi(
    baslik: 'Döviz makası',
    aciklama: 'Bankana göre değişir.',
    nitelik: MasrafNiteligi.bilgi);

String get _olcumAnahtari => '${PrefKeys.ozellikOlcumuPrefix}masraf_dokumu';

Future<void> _ciz(WidgetTester tester, MasrafOzeti ozet,
    {BazPara baz = const BazPara.lira(), bool kilitli = false}) async {
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      locale: const Locale('tr', 'TR'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: SandikApp.buildTheme(SandikPalette.light, Brightness.light),
      home: Scaffold(
        body: SingleChildScrollView(
            child: MasrafKarti(ozet: ozet, kilitli: kilitli, baz: baz)),
      ),
    ),
  ));
  await tester.pump();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // İlk grup: `OzellikOlcumu` günü süreç belleğinde tutar; önceki
  // testlerin çizdiği kilitsiz kart sayımı tüketmesin.
  group('iç: ölçüm', () {
    testWidgets('tutarsız kart sayılmaz', (tester) async {
      await _ciz(tester, const MasrafOzeti([_bos, _bos2]));
      await tester.tap(find.text('Nasıl eklenir'));
      await tester.pump();
      expect(find.text('Saklama ücreti'), findsOneWidget);
      final sp = await SharedPreferences.getInstance();
      expect(sp.getString(_olcumAnahtari), isNull);
    });

    testWidgets('kilitli kart sayılmaz', (tester) async {
      await _ciz(tester, const MasrafOzeti([_odenen, _bos]), kilitli: true);
      final sp = await SharedPreferences.getInstance();
      expect(sp.getString(_olcumAnahtari), isNull);
    });

    testWidgets('döküm satırları çizilince sayılır', (tester) async {
      await _ciz(tester, const MasrafOzeti([_odenen, _bos]));
      await tester.pump(const Duration(milliseconds: 50));
      final sp = await SharedPreferences.getInstance();
      expect(sp.getString(_olcumAnahtari), isNotNull);
    });

    test('ekran artık kendisi saymaz', () {
      final k = ekranKaynagiSync('lib/screens/asset_detail_screen.dart');
      expect(k, isNot(contains('OzellikOlcumu.say(Ozellik.masrafDokumu)')));
    });
  });

  group('#1 tutarlar BazPara\'dan', () {
    testWidgets('bakiye gizli: tutarlar maskeli, oran açık', (tester) async {
      await _ciz(tester, const MasrafOzeti([_odenen, _oranli]),
          baz: const BazPara.lira().gizlenmis());
      expect(find.textContaining('400'), findsNothing);
      // Ödenen, Satarken tahmini ve kalem tutarı.
      expect(find.text('₺••••'), findsWidgets);
      expect(find.textContaining('%0,00206'), findsOneWidget);
    });

    testWidgets('baz USD: ₺ yazılmaz, çevrilir', (tester) async {
      await _ciz(tester, const MasrafOzeti([_odenen]),
          baz: const BazPara(BaseCurrency.usd, 40));
      expect(find.textContaining('₺'), findsNothing);
      expect(find.textContaining('\$10'), findsWidgets);
    });
  });

  testWidgets('#2 kilit sayısı "—" kalemlerini saymaz', (tester) async {
    await _ciz(tester, const MasrafOzeti([_odenen, _oranli, _bos, _bos2]),
        kilitli: true);
    final kilit = tester.widget<KilitSatiri>(find.byType(KilitSatiri));
    expect(kilit.metin, "2 kalemlik döküm Premium'da");
  });

  testWidgets('#3 satın alınca döküm tam açılır', (tester) async {
    const ozet = MasrafOzeti([_odenen, _oranli, _bos, _bos2]);
    await _ciz(tester, ozet, kilitli: true);
    final kilit = tester.widget<KilitSatiri>(find.byType(KilitSatiri));
    expect(kilit.onAcildi, isNotNull);
    kilit.onAcildi!();
    // Çağıran satın alma sonrası `kilitli: false` ile yeniden çizer.
    await _ciz(tester, ozet);
    expect(find.text('Döviz makası'), findsOneWidget);
    expect(find.text('Daha az göster'), findsOneWidget);
  });

  testWidgets('#4 satır tek odak, "—" sözle okunur', (tester) async {
    final h = tester.ensureSemantics();
    await _ciz(tester, const MasrafOzeti([_odenen, _bos]));
    expect(
        find.bySemanticsLabel(
            RegExp('Saklama ücreti.*tutar kaydı yok', dotAll: true)),
        findsOneWidget);
    expect(find.bySemanticsLabel('—'), findsNothing);
    h.dispose();
  });
}
