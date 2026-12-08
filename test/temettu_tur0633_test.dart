import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations_en.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations_tr.dart';
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/services/hisse_hacmi.dart';
import 'package:portfoy_takip/services/temettu_gecmisi.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/hacim_radari_karti.dart'
    show kriptoKilitMetni;
import 'package:portfoy_takip/widgets/temettu_gecmisi_karti.dart';

/// Tur 0633 (Ar-Ge 8 Ara 07:05 #1-#5): temettü kartı metin/semantik/tarih,
/// kripto kilit metni ve maliyete göre verimin pay başı düzeltmesi.

Asset _a(String id, AssetKind kind, DateTime tarih,
        {double quantity = 100, double temettu = 0}) =>
    Asset(
      id: id,
      userId: 'u',
      name: 'THY',
      ticker: 'THYAO.IS',
      type: AssetType.hisse,
      quantity: quantity,
      purchasePrice: 10,
      currency: 'TRY',
      notes: '',
      currentPrice: 12,
      addedDate: tarih,
      kind: kind,
      dividendAmount: temettu,
    );

void main() {
  final simdi = DateTime.utc(2025, 9, 1, 12);
  final hak = DateTime.utc(2025, 6, 16);
  final olay = [TemettuOlayi(hakTarihi: hak, tutarPay: 0.42)];
  final alim = _a('al', AssetKind.buy, DateTime.utc(2025, 1, 5, 9));
  final temettu =
      _a('t', AssetKind.dividend, DateTime.utc(2025, 6, 17, 9),
          quantity: 0, temettu: 42);

  double? verim(List<Asset> d, {List<TemettuOlayi> o = const []}) =>
      TemettuGecmisi.maliyeteGoreVerim(d, alim, simdi: simdi, olaylar: o);

  group('#5 maliyete göre verim pay başı', () {
    test('baz: 42 / 100 lot / 10 birim maliyet = %4,2', () {
      expect(verim([alim, temettu], o: olay), closeTo(4.2, 1e-9));
    });

    test('temettüden sonra yarısı satılınca verim DEĞİŞMEZ', () {
      final sat = _a('s', AssetKind.sell, DateTime.utc(2025, 7, 1, 9),
          quantity: 50);
      expect(verim([alim, temettu, sat], o: olay), closeTo(4.2, 1e-9));
    });

    test('temettüden sonra alım verimi yarıya indirmez', () {
      final al2 = _a('al2', AssetKind.buy, DateTime.utc(2025, 7, 1, 9));
      expect(verim([alim, temettu, al2], o: olay), closeTo(4.2, 1e-9));
    });

    test('eşleşmeyen kayıt kayıt günündeki lotla hesaplanır', () {
      // Olay listesi boş: eşleme yok → 17 Haziran'daki 100 lot.
      final sat = _a('s', AssetKind.sell, DateTime.utc(2025, 7, 1, 9),
          quantity: 50);
      expect(verim([alim, temettu, sat]), closeTo(4.2, 1e-9));
    });

    test('lotu 0 olan kayıt atlanır; kullanılabilir veri yoksa null', () {
      final erken = _a('e', AssetKind.dividend, DateTime.utc(2025, 1, 1, 9),
          quantity: 0, temettu: 42);
      expect(verim([alim, erken]), isNull);
    });
  });

  group('#1 #2 #3 temettü kartı', () {
    test('#1 metinler', () {
      expect(AppLocalizationsTr().dividendRecordedTotal('₺1'),
          'Kaydettiğin (net): ₺1');
      expect(AppLocalizationsEn().dividendRecordedTotal('\$1'),
          'Recorded (net): \$1');
      expect(AppLocalizationsTr().dividendSourceNote,
          'Kaynak: Yahoo Finance · olay tutarları brüt');
      expect(AppLocalizationsEn().dividendSourceNote,
          'Source: Yahoo Finance · event amounts are gross');
    });

    testWidgets('#2 #3 Kaydet etiketi tarihli, İngilizce tarih "Jun"',
        (t) async {
      final handle = t.ensureSemantics();
      final bugun = trGunu(DateTime.now());
      final hakGunu = bugun.subtract(const Duration(days: 100));
      final al = _a('al', AssetKind.buy, bugun.subtract(const Duration(days: 300)));
      await t.pumpWidget(ProviderScope(
        child: MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            extensions: const [SandikPalette.dark],
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: TemettuGecmisiKarti(
                varlik: al,
                defter: [al],
                etkin: true,
                olayCekici: (_) async =>
                    [TemettuOlayi(hakTarihi: hakGunu, tutarPay: 1)],
              ),
            ),
          ),
        ),
      ));
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 300));
      }
      final ay = const [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ][hakGunu.month - 1];
      final tarih = '${hakGunu.day} $ay ${hakGunu.year}';
      expect(find.text(tarih), findsOneWidget);
      final dugme = find.bySemanticsLabel('Record the $tarih dividend');
      expect(dugme, findsOneWidget);
      expect(t.getSemantics(dugme).flagsCollection.isButton, isTrue);
      // Görünen metin aynı: çift okuma yok (excludeSemantics).
      expect(find.bySemanticsLabel('Record'), findsNothing);
      handle.dispose();
    });
  });

  group('#4 kripto kilit metni', () {
    HacimOzeti ozet(int gun) => HacimOzeti(
          gunler: [
            for (var i = 0; i < gun; i++)
              HacimGunu(
                  tarih: DateTime.utc(2026, 9, 1 + i),
                  kapanis: 1,
                  paraHacmi: 1),
          ],
          sonGun: HacimGunu(
              tarih: DateTime.utc(2026, 9, 21), kapanis: 1, paraHacmi: 1),
          ortalama: null,
          kat: null,
          fiyatDegisim: null,
          olaylar: const [],
        );

    test('gün varsa sayılı metin, 0 ise eski genel metin', () {
      final tr = AppLocalizationsTr();
      final en = AppLocalizationsEn();
      expect(kriptoKilitMetni(tr, ozet(20)),
          "20 günlük alıcı-satıcı grafiği ve son 24 saat saat saat Premium'da");
      expect(kriptoKilitMetni(en, ozet(20)),
          '20-day buyer-seller chart and the last 24 hours hour by hour are in Premium');
      expect(kriptoKilitMetni(tr, ozet(0)), tr.prmKilitKriptoBaski);
    });
  });
}
