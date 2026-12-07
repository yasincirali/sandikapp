import 'dart:async';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/main.dart' show SandikApp;
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/providers/analiz_provider.dart';
import 'package:portfoy_takip/providers/aylik_rapor_provider.dart';
import 'package:portfoy_takip/screens/aylik_rapor_screen.dart';
import 'package:portfoy_takip/services/aylik_rapor_ozeti.dart';
import 'package:portfoy_takip/services/disa_aktarim/aylik_rapor_belgesi.dart';
import 'package:portfoy_takip/services/disa_aktarim/pdf_marka.dart';
import 'package:portfoy_takip/services/disa_aktarim/pdf_yazici.dart';
import 'package:portfoy_takip/services/disa_aktarim/rapor_belgeleri.dart';
import 'package:portfoy_takip/services/disa_aktarim/rapor_belgesi.dart';
import 'package:portfoy_takip/services/disa_aktarim/xlsx_yazici.dart';
import 'package:portfoy_takip/services/disa_aktarim/yorum_notu_pdf.dart';
import 'package:portfoy_takip/services/varlik_analizi.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/sandik_async_button.dart';

import 'helpers/kaynak.dart';

/// PDF turu 32 (8 Ara 2026, fikirler/2026-12-08_0205.md):
/// 1. Aylık raporun PDF'i başlıktaki etiketsiz simgede değil, listenin
///    sonunda metinli düğmede; yüklenirken/boşken düğme yok.
/// 2. PDF tablo başlığında hücrenin taşıdığı birim kırpılır; Excel aynı.
/// 3. Çubuk alt sınırı 60/1000, uç düz.
/// 4. "Ayın getirisi" kutusu işaret rengini alır.
/// 5. Değerlendirme notu künyesinde "14 Ekim 2026".
void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  group('1 aylık rapor PDF düğmesi', () {
    final ay = DateTime.utc(2026, 9, 1);
    final not = AnalizOzeti(
        ticker: 'THYAO.IS',
        donem: ay,
        baslik: 'THYAO başlığı',
        rozet: 'sakin',
        maddeSayisi: 2,
        veriBaslangic: DateTime.utc(2026, 9, 1),
        veriBitis: DateTime.utc(2026, 9, 30));

    Widget ekran({
      bool notVar = true,
      Future<AylikRaporOzeti?> Function()? ozet,
      double yazi = 1,
    }) =>
        ProviderScope(
          overrides: [
            tutulanNotAnahtarlariProvider.overrideWithValue(['THYAO.IS']),
            notOzetleriProvider.overrideWith(
                (ref, a) async => notVar ? {'THYAO.IS': not} : {}),
            aylikRaporOzetiProvider
                .overrideWith((ref, d) => (ozet ?? () async => null)()),
          ],
          child: MaterialApp(
            theme: SandikApp.buildTheme(SandikPalette.light, Brightness.light),
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                  size: const Size(390, 844),
                  textScaler: TextScaler.linear(yazi)),
              child: child!,
            ),
            home: AylikRaporScreen(donem: ay),
          ),
        );

    AppLocalizations l(WidgetTester t) =>
        AppLocalizations.of(t.element(find.byType(AylikRaporScreen)))!;

    Finder dugme(WidgetTester t) =>
        find.widgetWithText(SandikAsyncButton, l(t).anzAylikPdfPaylas);

    testWidgets('içerik varken listenin sonunda, başlıkta simge yok',
        (t) async {
      await t.pumpWidget(ekran());
      await t.pumpAndSettle();
      final l10n = l(t);
      expect(find.byTooltip(l10n.anzAylikPdfPaylas), findsNothing);
      expect(find.byIcon(Icons.adaptive.share), findsNothing);
      await t.scrollUntilVisible(dugme(t), 200);
      expect(dugme(t), findsOneWidget);
      expect(
          find.descendant(
              of: dugme(t), matching: find.byIcon(Icons.picture_as_pdf_outlined)),
          findsOneWidget);
      // Kaynak dipnotunun altında: raporun son öğesi.
      expect(t.getTopLeft(dugme(t)).dy,
          greaterThan(t.getTopLeft(find.text(l10n.anzAylikKaynak)).dy));
      expect(t.getSize(dugme(t)).height, greaterThanOrEqualTo(44));
    });

    testWidgets('3.1× yazıda etiket sarar, taşma yok', (t) async {
      await t.pumpWidget(ekran(yazi: 3.1));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(dugme(t), 200);
      expect(t.takeException(), isNull);
      expect(t.getSize(dugme(t)).height, greaterThanOrEqualTo(44));
    });

    testWidgets('sayısal bölümler yüklenirken düğme yok', (t) async {
      final bekle = Completer<AylikRaporOzeti?>();
      await t.pumpWidget(ekran(ozet: () => bekle.future));
      await t.pump();
      await t.pump();
      expect(find.byType(AylikRaporScreen), findsOneWidget);
      expect(find.text(l(t).anzAylikPdfPaylas), findsNothing);
      bekle.complete(null);
      await t.pumpAndSettle();
    });

    testWidgets('boş raporda düğme yok', (t) async {
      await t.pumpWidget(ekran(notVar: false));
      await t.pumpAndSettle();
      final l10n = l(t);
      expect(find.text(l10n.anzAylikBos), findsOneWidget);
      expect(find.text(l10n.anzAylikPdfPaylas), findsNothing);
    });
  });

  group('2 başlıkta birim kırpılır', () {
    test('portföy dökümü: (TL) ve (%) PDF başlığında yok, Excel aynı', () {
      final b = portfoyBelgesi(
        lotlar: [
          Asset(
            id: 'a',
            userId: 'u1',
            name: 'Türk Hava Yolları',
            ticker: 'THYAO.IS',
            type: AssetType.hisse,
            quantity: 10,
            purchasePrice: 100,
            currentPrice: 120,
            currency: 'TRY',
            notes: '',
            isManualPrice: false,
            kind: AssetKind.buy,
            addedDate: DateTime(2025, 6, 1),
          ),
        ],
        tlYap: (t, _) => t,
        kim: 'yasin',
        olusturma: DateTime(2026, 1, 5),
      );
      final t = b.tablolar.firstWhere((t) => t.sutunlar.contains('Pay (%)'));
      String bas(String ad) => pdfSutunBasligi(t, t.sutunlar.indexOf(ad));
      expect(bas('Değer (TL)'), 'Değer');
      expect(bas('Maliyet (TL)'), 'Maliyet');
      expect(bas('Kâr/zarar (TL)'), 'Kâr/zarar');
      expect(bas('Pay (%)'), 'Pay');
      // Hücresi TlTutar olmayan sütun dokunulmaz.
      for (var i = 0; i < t.sutunlar.length; i++) {
        final ad = t.sutunlar[i];
        if (!ad.endsWith(' (TL)') && !ad.endsWith(' (%)')) {
          expect(pdfSutunBasligi(t, i), ad);
        }
      }
      // Belge modeli ve Excel birimi korur.
      expect(t.sutunlar, containsAll(['Değer (TL)', 'Pay (%)']));
      final a = ZipDecoder().decodeBytes(xlsxYaz(b));
      final xml = [
        for (final f in a.files)
          if (f.isFile) utf8.decode(f.content as List<int>)
      ].join();
      expect(xml, contains('Değer (TL)'));
      expect(xml, contains('Pay (%)'));
    });

    test('hücre düz sayıysa birim kalır; boş sütun dokunulmaz', () {
      const t = RaporTablosu(
        baslik: 'x',
        sutunlar: ['Fiyat (TL)', 'Oran (%)', 'Boş (TL)'],
        satirlar: [
          [12.5, 0.15, null],
        ],
      );
      expect(pdfSutunBasligi(t, 0), 'Fiyat (TL)');
      expect(pdfSutunBasligi(t, 1), 'Oran (%)');
      expect(pdfSutunBasligi(t, 2), 'Boş (TL)');
    });
  });

  group('3 çubuk', () {
    test('alt sınır 60/1000, oran üstünde korunur', () {
      expect(pdfCubukPayi(1, 1000), cubukEnAzPay);
      expect(pdfCubukPayi(-10, 1000), 60);
      expect(pdfCubukPayi(-500, 1000), 500);
      expect(pdfCubukPayi(1000, 1000), 1000);
    });

    test('uç düz (yarıçap 0,5)', () {
      final k = ekranKaynagiSync('lib/services/disa_aktarim/pdf_yazici.dart');
      final cubuk = k.substring(k.indexOf('pw.Widget _cubuklar('));
      final govde = cubuk.substring(0, cubuk.indexOf('\n}\n'));
      expect(govde, contains('BorderRadius.circular(0.5)'));
      expect(govde, isNot(contains('BorderRadius.circular(2)')));
    });
  });

  group('4 ayın getirisi yönlü', () {
    (String, Object?) getiri(double pct) => aylikRaporBelgesi(
          donem: DateTime(2026, 10),
          notlar: const [],
          ozetCumlesi: 'x',
          eksikCumlesi: null,
          kim: 'yasin',
          olusturma: DateTime(2026, 11, 1, 9),
          getiriPct: pct,
          tufePct: 2,
        ).ozet.firstWhere((k) => k.$1 == 'Ayın getirisi');

    test('işaret rengi; işaret metinde kalır', () {
      final art = getiri(3.42);
      expect(art.$2, startsWith('+'));
      expect(pdfKutuRengi(art), PdfMarka.kazanc);
      final eksi = getiri(-1.2);
      expect(eksi.$2, startsWith('−'));
      expect(pdfKutuRengi(eksi), PdfMarka.kayip);
      expect(pdfKutuRengi(getiri(0)), PdfMarka.murekkep);
    });

    test('yönsüz kutu renksiz', () {
      expect(pdfKutuRengi(('Ayın TÜFE\'si', '%2,00')), PdfMarka.murekkep);
    });
  });

  group('5 değerlendirme notu tarihi', () {
    test('künye "14 Ekim 2026", gg.aa.yyyy yok', () {
      expect(yorumNotuTarihi(DateTime(2026, 10, 14, 9, 30)), '14 Ekim 2026');
      expect(ekranKaynagiSync('lib/services/disa_aktarim/yorum_notu_pdf.dart'),
          isNot(contains('dd.MM.yyyy')));
    });
  });
}
