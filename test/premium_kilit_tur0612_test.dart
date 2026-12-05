// UI/UX turu 22 (2026-12-05): Premium kilidi ve süre bitişi.
// - Tam yüzey kilit kartının gövdesi de paywall'u açar (satırla aynı yol).
// - Ücretli bitiş sayfası ücretsiz varlık sınırını ve kişinin sınır üstü
//   kullanımını söyler; "Şimdi değil" ikincil renkte.
// - Premium kilit simgesi tek biçim (dış hatlı); aylık rapor değerlendirme
//   istemini tetikler.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/providers/premium_provider.dart';
import 'package:portfoy_takip/screens/paywall_screen.dart';
import 'package:portfoy_takip/services/remote_config_service.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/premium_hediye_sayfasi.dart';
import 'package:portfoy_takip/widgets/premium_kilit_karti.dart';

import 'helpers/kaynak.dart';

Widget _uygulama(Widget home) => ProviderScope(
      overrides: [denemeHakkiGunuProvider.overrideWith((ref) async => null)],
      child: MaterialApp(
        theme: ThemeData(extensions: const [SandikPalette.dark]),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: home)),
      ),
    );

void main() {
  tearDown(() => RemoteConfigService.testAcik = {});

  testWidgets('kilit kartının gövdesine dokunuş paywall açar', (t) async {
    RemoteConfigService.testAcik = {'paywall_enabled'};
    await t.pumpWidget(_uygulama(const PremiumKilitKarti(
      ikon: Icons.summarize_rounded,
      baslik: 'Aylık rapor',
      govde: 'Her ay sonunda portföyünün derlemesi.',
      kilitMetni: "Aylık rapor Premium'da",
      kaynak: 'aylik_rapor',
    )));
    await t.pumpAndSettle();
    // Satır değil, gövde paragrafı.
    await t.tap(find.text('Her ay sonunda portföyünün derlemesi.'));
    await t.pumpAndSettle();
    expect(find.byType(PaywallScreen), findsOneWidget);
  });

  group('ücretli bitiş sayfası', () {
    setUpAll(() => initializeDateFormatting('tr_TR'));

    Future<void> ac(WidgetTester t, {String? kullanim}) async {
      await t.pumpWidget(_uygulama(PremiumBittiSayfasi(
        bitis: PremiumBitisi(
            bitis: DateTime(2026, 11, 13, 12), kaynak: 'revenuecat'),
        kullanim: kullanim,
      )));
      await t.pump();
    }

    testWidgets('sınır sayısı ve kullanım satırı', (t) async {
      const satir = "Premium'la kullandıkların: 14 varlık";
      await ac(t, kullanim: satir);
      final sinir = RemoteConfigService.instance.freeAssetLimit;
      expect(find.textContaining('$sinir varlık ve temel özellikler'),
          findsOneWidget);
      expect(find.text(satir), findsOneWidget);
    });

    testWidgets('kullanım yoksa satır yok', (t) async {
      await ac(t);
      expect(find.textContaining("Premium'la kullandıkların"), findsNothing);
    });

    testWidgets('"Şimdi değil" ikincil renkte', (t) async {
      await ac(t);
      final ctx = t.element(find.byType(PremiumBittiSayfasi));
      final renk =
          DefaultTextStyle.of(t.element(find.text('Şimdi değil'))).style.color;
      expect(renk, ctx.c.text58);
    });
  });

  test('Premium kilidi dolu simgeyle çizilmez', () {
    for (final yol in [
      'lib/widgets/grafik_arac_cubugu.dart',
      'lib/widgets/zirve_varlik_siralamasi.dart',
      'lib/widgets/kosul_alarmi_sheet.dart',
    ]) {
      final k = ekranKaynagiSync(yol);
      expect(RegExp(r'Icons\.lock(_rounded)?\b').hasMatch(k), isFalse,
          reason: yol);
      expect(k, contains('Icons.lock_outline_rounded'), reason: yol);
    }
  });

  test('aylık rapor değerlendirme istemini tetikler', () {
    final k = ekranKaynagiSync('lib/screens/aylik_rapor_screen.dart');
    expect(k, contains('ReviewAni.aylikRaporGoruldu'));
  });
}
