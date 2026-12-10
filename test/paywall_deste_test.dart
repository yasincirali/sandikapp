import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/providers/premium_kullanim_provider.dart';
import 'package:portfoy_takip/screens/paywall_screen.dart';
import 'package:portfoy_takip/services/remote_config_service.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/kart_destesi.dart';

import 'helpers/kaynak.dart';

/// Kart desteli paywall (bayrak `paywall_deste`, yasin 2026-10-08).
///
/// Üç katman: (1) hangi kilitten açıldıysa deste o kartla başlar ve açık
/// olmayan özelliğin kartı çıkmaz; (2) destenin geometrisi prototiple aynı
/// (dolanma kareleri, katman değişim anı, geçme eşiği); (3) bayrak kapalıyken
/// eski paywall birebir, açıkken yeni gövde.
void main() {
  group('desteSirasi — kaynağın kartı başta', () {
    test('kaynaklar doğru karta eşlenir', () {
      const beklenen = {
        'asset_limit_7': PaywallKarti.varlik,
        'asset_limit_form': PaywallKarti.varlik,
        'bulk_add_asset_limit': PaywallKarti.varlik,
        'watchlist_limit': PaywallKarti.varlik,
        // Alarm sınırı artık kural kartında (2026-11-30); sayı satan varlık
        // kartı yalnız Profil bandında kalır.
        'alarm_limit': PaywallKarti.alarm,
        'profile_banner_sinir': PaywallKarti.varlik,
        'kosul_alarmi': PaywallKarti.alarm,
        'pine_alarmi': PaywallKarti.alarm,
        // Sinyal üç katman (2026-10-10 20:38): kilitli gösterge, paneldeki
        // "5 gösterge daha", periyot ayarı.
        'signal_settings_adx': PaywallKarti.sinyal,
        'signal_frequency': PaywallKarti.sinyal,
        'signal_on_ayar': PaywallKarti.sinyal,
        'sinyal_gosterge': PaywallKarti.sinyal,
        'gosterge_parametre': PaywallKarti.sinyal,
        'compare_series': PaywallKarti.karsilastir,
        'partner_limit': PaywallKarti.ortak,
        'para_akisi_karti': PaywallKarti.akis,
        'hacim_radari': PaywallKarti.hacim,
        'kripto_baski': PaywallKarti.hacim,
        'analiz_notu': PaywallKarti.not,
        'ekstre_ai': PaywallKarti.ekstre,
        'ekran_goruntusu': PaywallKarti.ekstre,
        // Saatli fiyat bildirimi (0188).
        'saatli_bildirim': PaywallKarti.saatli,
        'yillik_rapor': PaywallKarti.rapor,
        'portfoy_disa_aktar': PaywallKarti.rapor,
        // Masraf dökümü X-Ray'in yanında; aylık rapor rapor kartında
        // (radar kapalıyken haftalık not kartı destede yoktu).
        'masraf_dokumu': PaywallKarti.xray,
        'temettu_tahmini': PaywallKarti.temettu,
        // Temettü kartındaki "maliyetine göre verim" (2026-11-07).
        'temettu_verimi': PaywallKarti.temettu,
        'aylik_rapor': PaywallKarti.rapor,
        // Varlık grafiğinin geçmiş fiyat tablosu (2026-11-10).
        'gecmis_fiyatlar': PaywallKarti.rapor,
        // Portföy › Sattıkların (2026-11-12).
        'sattiklarin': PaywallKarti.rapor,
        // Fon X-Ray (2026-10-10): varlık kartı ve portföy ekranı.
        'fon_xray': PaywallKarti.xray,
        'portfoy_xray': PaywallKarti.xray,
        // Varlık detayında "Fiyattan · Kurdan" (2026-11-07).
        'kur_ayrismasi': PaywallKarti.xray,
        // Varlık detayında yıllık ortalama getiri (Ar-Ge 7 Kas 20:30 #6).
        'yillik_getiri': PaywallKarti.xray,
        // Performans'ta en iyi / en zor gün (2026-11-11).
        'en_iyi_gun': PaywallKarti.xray,
        // Portföy kart panelinde başa baş satırı (2026-11-11).
        'basa_bas': PaywallKarti.xray,
        'varlik_basa_bas': PaywallKarti.xray,
        // Hızlı Sat'ta Anaparam çipi (2026-11-12).
        'anaparam': PaywallKarti.xray,
        // Performans'ta aylık getiri tablosu (2026-11-11).
        'aylik_getiri': PaywallKarti.xray,
        'portfoy_limit': PaywallKarti.portfoy,
        // #148/#150 kilitleri (2026-10-10): kısmi aktarım ve ortağın
        // göreceği portföy → portföy kartı.
        'portfoy_kismi_aktar': PaywallKarti.portfoy,
        'ortak_paylasim': PaywallKarti.portfoy,
        // Kendi göstergeni yaz (0141); mum/EMA ücretsiz, kaynakları yok.
        'grafik_ozel_gosterge': PaywallKarti.ozelGosterge,
      };
      beklenen.forEach((kaynak, kart) {
        expect(kaynaktanKart(kaynak), kart, reason: kaynak);
      });
      expect(kaynaktanKart('profile_banner'), isNull);
      // Sökülen kapılar (2026-10-10): artık kartları da yok.
      for (final eski in [
        'sinyal_varlik',
        'sinyal_kilit',
        'grafik_mum',
        'grafik_ema',
      ]) {
        expect(kaynaktanKart(eski), isNull, reason: eski);
      }
    });

    test('koddaki her paywall kaynağı bir karta düşer ya da bilinçli null', () {
      // Yeni bir kilit eklenip burada eşlenmezse deste varlık kartıyla
      // açılır: kullanıcı neden paywall'da olduğunu göremez.
      // `portfoy_hedef` bilerek eşlemesiz (`kaynaktanKart` yorumu, Ar-Ge
      // 22 Kas 2203 #1); yönetim ekranındaki kilit satırı (tur 24) onu taşır.
      const bilerekGenel = {'profile_banner', 'portfoy_hedef'};
      final kaynaklar = <String>{};
      for (final yol in [
        'lib/screens/add_asset_screen.dart',
        'lib/screens/bulk_add_asset_screen.dart',
        'lib/screens/comparison_screen.dart',
        'lib/screens/signal_settings_screen.dart',
        'lib/screens/profile_screen.dart',
        'lib/screens/paywall_screen.dart',
        'lib/screens/csv_import_screen.dart',
        'lib/screens/analiz_notu_screen.dart',
        'lib/widgets/para_akisi_karti.dart',
        'lib/widgets/hacim_radari_karti.dart',
        'lib/screens/asset_detail/sinyal_widgetlari.dart',
        // Olgun Premium seti (2026-10-10).
        'lib/widgets/masraf_karti.dart',
        'lib/screens/yillik_rapor_screen.dart',
        'lib/screens/temettu_tahmini_screen.dart',
        'lib/screens/aylik_rapor_screen.dart',
        'lib/screens/settings_screen.dart',
        // Fon X-Ray (2026-10-10).
        'lib/widgets/fon_dagilimi_karti.dart',
        'lib/screens/portfoy_xray_screen.dart',
        // Çoklu portföy (2026-10-10).
        'lib/widgets/portfoy_secici.dart',
        'lib/widgets/portfoy_secim_sayfasi.dart',
        'lib/screens/portfoy_yonetimi_screen.dart',
        'lib/widgets/kismi_aktarim_sayfasi.dart',
        'lib/widgets/ortak_paylasim_sayfasi.dart',
        // Kendi göstergeni yaz (0141) ve ortak sınır uyarısı (takip, alarm).
        // ƒx kaydet düğmesi (tadımlık, 2026-11-13; eskiden çipte).
        'lib/screens/ozel_gosterge_screen.dart',
        'lib/widgets/sinir_uyarisi.dart',
        // Maliyetine göre temettü verimi (2026-11-07).
        'lib/widgets/temettu_gecmisi_karti.dart',
        // Kur ayrışması satırı (2026-11-07).
        'lib/widgets/kur_ayrismasi_satiri.dart',
        // Geçmiş fiyat tablosu (2026-11-10).
        'lib/widgets/gecmis_fiyatlar.dart',
        // En iyi / en zor gün (2026-11-11).
        'lib/widgets/period_summary_view.dart',
        // Başa baş satırı (2026-11-11).
        'lib/widgets/basa_bas_satiri.dart',
        // Başa baş satırının kaynakları çağıranda (2026-11-15): Portföy
        // kart paneli ve varlık detayı pozisyon kartı.
        'lib/screens/portfolio_screen.dart',
        'lib/screens/asset_detail/katmanlar.dart',
        // Hızlı Sat Anaparam çipi (2026-11-12).
        'lib/widgets/quick_adjust_dialog.dart',
        // Aylık getiri tablosu (2026-11-11).
        'lib/widgets/aylik_getiri_karti.dart',
        // Sattıkların (2026-11-12).
        'lib/widgets/sattiklarin.dart',
      ]) {
        final src = ekranKaynagiSync(yol);
        for (final m
            in RegExp(r"(?:source|kaynak): '([a-z_]+)").allMatches(src)) {
          kaynaklar.add(m.group(1)!);
        }
      }
      expect(
          kaynaklar,
          containsAll([
            'grafik_ozel_gosterge',
            'watchlist_limit',
            'alarm_limit',
            'sinyal_gosterge',
            'gosterge_parametre',
            'kur_ayrismasi',
            'en_iyi_gun',
            'basa_bas',
            'varlik_basa_bas',
            'anaparam',
            'aylik_getiri',
            'sattiklarin',
          ]));
      // Mum/EMA ücretsiz (yasin 2026-10-10 20:38): grafik katmanları paywall
      // açmaz.
      expect(
          ekranKaynagiSync('lib/screens/asset_detail/grafik_katmanlari.dart'),
          isNot(contains('PaywallScreen')));
      kaynaklar.remove('invite'); // mağaza bağlantısı kaynağı, paywall değil
      // Karşılaştır'daki kıyası paylaş kartının mağaza bağlantısı (7 Kas):
      // `Magaza.indirBaglantisi(kaynak: 'share_card')`, paywall değil.
      kaynaklar.remove('share_card');
      for (final k in kaynaklar) {
        if (bilerekGenel.contains(k)) continue;
        expect(kaynaktanKart(k), isNotNull, reason: 'eşlenmemiş kaynak: $k');
      }
    });

    test('varsayılan sıra, radar, ekstre ve portföy açıkken tüm kartlar', () {
      expect(
          desteSirasi('profile_banner',
              radar: true, ekstreAi: true, portfoy: true, zirve: true),
          // Saatli kartı yalnız kendi kaynağından açılır (tablo yokken
          // özellik gizli; genel destede vaat etmez).
          PaywallKarti.values.where((k) => k != PaywallKarti.saatli));
    });

    test('zirve kartı yalnız kapı canlıyken; zirve kaynağı onunla açılır', () {
      expect(kaynaktanKart('zirve'), PaywallKarti.zirve);
      expect(desteSirasi('profile_banner', radar: true, ekstreAi: true),
          isNot(contains(PaywallKarti.zirve)));
      // 2026-10-20 kuralı: kaynağın kartı her zaman destede; Zirve kilidine
      // dokunan kullanıcı kapıyı zaten görmüştür.
      expect(desteSirasi('zirve', radar: false, ekstreAi: false).first,
          PaywallKarti.zirve,
          reason: 'kaynağın kartı bayrak kapalı görünse de başta');
      expect(
          desteSirasi('zirve', radar: false, ekstreAi: false, zirve: true)
              .first,
          PaywallKarti.zirve);
    });

    test('çoklu hesap destede yok: ücretsiz (yasin 2026-10-10)', () {
      expect(kaynaktanKart('coklu_hesap'), isNull);
      expect(ekranKaynagiSync('lib/widgets/hesap_secici.dart'),
          isNot(contains('PaywallScreen')));
    });

    test('portföy kartı yalnız coklu_portfoy açıkken (varsayılan yok)', () {
      expect(desteSirasi('profile_banner', radar: true, ekstreAi: true),
          isNot(contains(PaywallKarti.portfoy)));
      // Kaynak `portfoy_limit` yalnız özellik canlıyken tetiklenebilir;
      // bayrak kapalı görünse de kart başta (2026-10-20 kuralı: kaynağın
      // kartı her zaman destede, yoksa kullanıcı neden burada olduğunu
      // göremez). Eskiden varsayılan sıraya düşüyordu.
      expect(desteSirasi('portfoy_limit', radar: false, ekstreAi: false).first,
          PaywallKarti.portfoy,
          reason: 'dokunulan kilidin kartı bayrağa bakılmaksızın başta');
      expect(
          desteSirasi('portfoy_limit',
                  radar: false, ekstreAi: false, portfoy: true)
              .first,
          PaywallKarti.portfoy);
    });

    test('kaynağın kartı başa alınır, gerisi sırasını korur', () {
      expect(
        desteSirasi('compare_series', radar: false, ekstreAi: false),
        [
          PaywallKarti.karsilastir,
          PaywallKarti.varlik,
          PaywallKarti.rapor,
          PaywallKarti.temettu,
          PaywallKarti.xray,
          PaywallKarti.alarm,
          PaywallKarti.sinyal,
          PaywallKarti.ozelGosterge,
          PaywallKarti.ortak,
        ],
      );
    });

    test('açık olmayan özelliğin kartı çıkmaz', () {
      final s = desteSirasi('profile_banner', radar: false, ekstreAi: false);
      expect(s, isNot(contains(PaywallKarti.akis)));
      expect(s, isNot(contains(PaywallKarti.hacim)));
      expect(s, isNot(contains(PaywallKarti.not)));
      expect(s, isNot(contains(PaywallKarti.ekstre)));
      // Kaynağın kartı bayrağa bakılmaksızın destede ve başta: kullanıcı
      // o kilide dokunduysa özellik canlıdır (paywall incelemesi, 2026-10-20).
      expect(desteSirasi('hacim_radari', radar: false, ekstreAi: false).first,
          PaywallKarti.hacim);
    });

    test('saatli bildirim kartı yalnız kendi kilidinden açılan destede', () {
      // Tablo canlıda yokken özellik gizli; deste bunu bilmediği için kart
      // yalnız dokunulan kilitle gelir (0188).
      expect(desteSirasi('profile_banner', radar: true, ekstreAi: true),
          isNot(contains(PaywallKarti.saatli)));
      expect(desteSirasi('saatli_bildirim', radar: false, ekstreAi: false).first,
          PaywallKarti.saatli);
    });

    test(
        'ekran görüntüsü kaynağı ekstre AI kapalıyken de ekstre kartıyla açılır',
        () {
      // `ekran_goruntusu` Premium kapısıyla (`radarKilitli`) açılır ama kartı
      // ekstre; `ekstreAiEsleme` kapalıyken deste o kartsız açılıyor,
      // kullanıcı neden burada olduğunu göremiyordu.
      final s = desteSirasi('ekran_goruntusu', radar: true, ekstreAi: false);
      expect(s.first, PaywallKarti.ekstre);
      expect(s.where((k) => k == PaywallKarti.ekstre), hasLength(1));
    });
  });

  group('persona — tetikleyicisiz girişte deste kullanıcının işiyle açılır',
      () {
    test('saf karar: sinyal > ortak > fon > hisse > genel', () {
      expect(
          paywallPersona(
              fonSayisi: 5, hisseSayisi: 0, sinyalVar: true, ortakVar: true),
          PaywallPersona.teknik);
      expect(
          paywallPersona(
              fonSayisi: 5, hisseSayisi: 0, sinyalVar: false, ortakVar: true),
          PaywallPersona.ortakli);
      expect(
          paywallPersona(
              fonSayisi: 3, hisseSayisi: 3, sinyalVar: false, ortakVar: false),
          PaywallPersona.fon);
      expect(
          paywallPersona(
              fonSayisi: 2, hisseSayisi: 3, sinyalVar: false, ortakVar: false),
          PaywallPersona.hisse);
      expect(
          paywallPersona(
              fonSayisi: 0, hisseSayisi: 0, sinyalVar: false, ortakVar: false),
          PaywallPersona.genel);
    });

    test('fon yatırımcısı X-Ray, rapor, temettü ile açılır; gerisi varsayılan',
        () {
      final s = desteSirasi('profile_banner',
          radar: false, ekstreAi: false, persona: PaywallPersona.fon);
      expect(s.take(3),
          [PaywallKarti.xray, PaywallKarti.rapor, PaywallKarti.temettu]);
      expect(s[3], PaywallKarti.varlik);
      expect(s.toSet().length, s.length);
    });

    test('teknik analizci alarm, sinyal ve kendi göstergesiyle açılır', () {
      final s = desteSirasi('profile_banner',
          radar: false, ekstreAi: false, persona: PaywallPersona.teknik);
      expect(s.take(3),
          [PaywallKarti.alarm, PaywallKarti.sinyal, PaywallKarti.ozelGosterge]);
    });

    test('ortaklı: portföy kartı kapalıysa yalnız ortak öne gelir', () {
      final s = desteSirasi('profile_banner',
          radar: false, ekstreAi: false, persona: PaywallPersona.ortakli);
      expect(s.first, PaywallKarti.ortak);
      expect(s, isNot(contains(PaywallKarti.portfoy)));
    });

    test('tetikleyici varsa persona sırayı değiştirmez', () {
      final s = desteSirasi('compare_series',
          radar: false, ekstreAi: false, persona: PaywallPersona.fon);
      expect(s.first, PaywallKarti.karsilastir);
      expect(s[1], PaywallKarti.varlik);
    });
  });

  group('deste geometrisi', () {
    test('kademeler: ön, iki görünen arka, dipte görünmez', () {
      expect(desteKonumu(0).y, 0);
      expect(desteKonumu(0).olcek, 1);
      expect(desteKonumu(1).y, 13);
      expect(desteKonumu(2).olcek, closeTo(0.91, 1e-9));
      expect(desteKonumu(2).opaklik, 1);
      expect(desteKonumu(2.5).opaklik, closeTo(0.5, 1e-9));
      expect(desteKonumu(3).opaklik, 0);
      expect(desteKonumu(7).y, desteKonumu(3).y);
    });

    test('dolanma: sürüklemenin bıraktığı yerden başlar, dipte biter', () {
      const bas = DestePozu(x: -120, y: -3.6);
      final ilk =
          alttaGidenPoz(0, genislik: 350, taraf: -1, kartSayisi: 5, bas: bas);
      expect(ilk.x, -120);
      final tepe = alttaGidenPoz(0.42,
          genislik: 350, taraf: -1, kartSayisi: 5, bas: bas);
      expect(tepe.x, closeTo(-350 * 0.66, 1e-6));
      final son =
          alttaGidenPoz(1, genislik: 350, taraf: -1, kartSayisi: 5, bas: bas);
      expect(son.y, desteKonumu(4).y);
      expect(son.opaklik, 0);
    });

    test('katman değişimi destenin yanındayken olur', () {
      expect(alttaGidenUstte(0.40), isTrue);
      expect(alttaGidenUstte(0.43), isFalse);
      expect(ustteGelenUstte(0.57), isFalse);
      expect(ustteGelenUstte(0.58), isTrue);
    });

    test('geri: dipten gelen kart öne oturur', () {
      final son = ustteGelenPoz(1, genislik: 350, kartSayisi: 5);
      expect(son.x, 0);
      expect(son.y, 0);
      expect(son.olcek, 1);
      expect(son.opaklik, 1);
      expect(ustteGelenPoz(0, genislik: 350, kartSayisi: 5).opaklik, 0);
    });

    test('geçme eşiği: uzun çekiş ya da hızlı fiske', () {
      expect(suruklemeGecer(100, 0, 350), isTrue); // > %26
      expect(suruklemeGecer(80, 0, 350), isFalse);
      expect(suruklemeGecer(30, 800, 350), isTrue); // fiske
      expect(suruklemeGecer(10, 2000, 350), isFalse); // dokunuş titremesi
    });
  });

  group('KartDestesi widget', () {
    Widget deste(GlobalKey<KartDestesiState> key, {bool hareketAz = false}) =>
        MaterialApp(
          theme: ThemeData(extensions: const [SandikPalette.dark]),
          home: MediaQuery(
            data: MediaQueryData(
                size: const Size(400, 800), disableAnimations: hareketAz),
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(SandikSpace.lgs),
                child: KartDestesi(
                  key: key,
                  oncekiEtiketi: 'önceki',
                  sonrakiEtiketi: 'sonraki',
                  ipucu: 'kaydır',
                  kartlar: [
                    for (final ad in ['A', 'B', 'C', 'D'])
                      DesteKarti(
                          zemin: SandikPalette.dark.surface2,
                          semantik: ad,
                          child: Text('kart $ad')),
                  ],
                ),
              ),
            ),
          ),
        );

    testWidgets('sonraki oku ve iki yöne kaydırma ileri sayar', (t) async {
      final key = GlobalKey<KartDestesiState>();
      await t.pumpWidget(deste(key));
      expect(key.currentState!.onIndeks, 0);

      await t.tap(find.byTooltip('sonraki'));
      await t.pumpAndSettle();
      expect(key.currentState!.onIndeks, 1);

      // Sola uzun çekiş.
      await t.drag(find.text('kart B'), const Offset(-200, 0));
      await t.pumpAndSettle();
      expect(key.currentState!.onIndeks, 2);

      // Sağa uzun çekiş de ileri sayar (deste sonsuz).
      await t.drag(find.text('kart C'), const Offset(200, 0));
      await t.pumpAndSettle();
      expect(key.currentState!.onIndeks, 3);

      // Sonsuz: sondan başa döner.
      await t.tap(find.byTooltip('sonraki'));
      await t.pumpAndSettle();
      expect(key.currentState!.onIndeks, 0);
    });

    testWidgets('kısa çekiş geri yaylanır, geri oku dipteki kartı getirir',
        (t) async {
      final key = GlobalKey<KartDestesiState>();
      await t.pumpWidget(deste(key));
      await t.timedDrag(find.text('kart A'), const Offset(-40, 0),
          const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(key.currentState!.onIndeks, 0);

      await t.tap(find.byTooltip('önceki'));
      await t.pumpAndSettle();
      expect(key.currentState!.onIndeks, 3);
    });

    testWidgets('dokunuş süren geçişi bitirir, ikinci dokunuş yutulmaz',
        (t) async {
      final key = GlobalKey<KartDestesiState>();
      await t.pumpWidget(deste(key));
      await t.tap(find.byTooltip('sonraki'));
      await t.pump(SandikMotion.state);
      await t.tap(find.byTooltip('sonraki'));
      await t.pumpAndSettle();
      expect(key.currentState!.onIndeks, 2);
    });

    testWidgets('hareketi azalt: geçiş animasyonsuz', (t) async {
      final key = GlobalKey<KartDestesiState>();
      await t.pumpWidget(deste(key, hareketAz: true));
      await t.tap(find.byTooltip('sonraki'));
      await t.pump();
      expect(key.currentState!.onIndeks, 1);
      // Tek karede yerinde: sonraki karelerde kart kımıldamaz.
      final ilk = t.getTopLeft(find.text('kart B'));
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.text('kart B')), ilk);
    });

    testWidgets('ekran okuyucu yalnız öndeki kartı duyar', (t) async {
      final key = GlobalKey<KartDestesiState>();
      final h = t.ensureSemantics();
      await t.pumpWidget(deste(key));
      expect(find.bySemanticsLabel(RegExp(r'^A, 1 / 4$')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('kart B')), findsNothing);
      h.dispose();
    });
  });

  group('PaywallScreen bayrağı', () {
    tearDown(() => RemoteConfigService.testAcik = {});

    Widget ekran(String kaynak) => ProviderScope(
          child: MaterialApp(
            theme: ThemeData(extensions: const [SandikPalette.dark]),
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PaywallScreen(source: kaynak),
          ),
        );

    testWidgets('bayraksız da deste: tek tasarım (yasin 10 Kas)', (t) async {
      RemoteConfigService.testAcik = {};
      await t.pumpWidget(ekran('compare_series'));
      await t.pumpAndSettle();
      expect(find.byType(KartDestesi), findsOneWidget);
    });

    testWidgets('açıkken deste kaynağın kartıyla açılır, fiyat en büyük',
        (t) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(ekran('compare_series'));
      await t.pumpAndSettle();

      final deste = t.state<KartDestesiState>(find.byType(KartDestesi));
      expect(deste.onIndeks, 0);
      expect(find.text('Karşılaştır'), findsOneWidget);

      // Mağaza yanıt vermedi: RC fiyatı, deneme vaadi yok. Tutar iki yerde:
      // gövdede büyük, düğmenin altında küçük (Premium dengesi turu 3).
      expect(find.text('649,99₺/yıl'), findsNWidgets(2));
      expect(find.text('Bugün'), findsNothing);
      expect(find.text('Yıllık abone ol'), findsOneWidget);
      // Geri yükle başlıkta bir kez.
      expect(find.text('Satın alımı geri yükle'), findsOneWidget);

      final fiyat =
          t.widget<Text>(find.text('649,99₺/yıl').first).style!.fontSize!;
      final slogan =
          t.widget<Text>(find.text('Sandığının içini aç.')).style!.fontSize!;
      expect(fiyat, greaterThan(slogan));

      await t.tap(find.text('Aylık'));
      await t.pumpAndSettle();
      expect(find.text('79,99₺/ay'), findsNWidgets(2));
      expect(find.text('Aylık abone ol'), findsOneWidget);

      // Aylıkta yıllığın farkı görünür, dokununca yıllığa geçer
      // (Premium dengesi turu 6).
      final gec = find.text('Yıllıkta %32 daha az ödersin');
      expect(gec, findsOneWidget);
      t.widget<TextButton>(find.ancestor(
              of: gec, matching: find.byType(TextButton)))
          .onPressed!();
      await t.pumpAndSettle();
      expect(find.text('Yıllık abone ol'), findsOneWidget);
      expect(find.text('Yıllıkta %32 daha az ödersin'), findsNothing);
    });
  });

  // Premium dengesi turu (29 Kas): X-Ray kartına düşen kilitler kartta
  // kendi işini okur.
  group('xrayKonusu', () {
    test('başa baş ve getiri kilitleri analiz anlatır', () {
      for (final k in [
        'basa_bas', 'varlik_basa_bas', 'anaparam', 'aylik_getiri',
        'en_iyi_gun', 'yillik_getiri', 'kur_ayrismasi',
      ]) {
        expect(kaynaktanKart(k), PaywallKarti.xray, reason: k);
        expect(xrayKonusu(k), XrayKonusu.analiz, reason: k);
      }
    });
    test('AI yorumu kilitleri yorum anlatır', () {
      expect(xrayKonusu('portfoy_yorumu'), XrayKonusu.yorum);
      expect(xrayKonusu('varlik_yorumu'), XrayKonusu.yorum);
    });
    test('fon ve masraf kilitleri ile bilinmeyen kaynak X-Ray kalır', () {
      for (final k in ['fon_xray', 'portfoy_xray', 'masraf_dokumu', 'settings']) {
        expect(xrayKonusu(k), XrayKonusu.xray, reason: k);
      }
    });
  });

  // Premium dengesi turu 3 (29 Kas): sınır kartı dokunulan kalemi anlatır.
  group('sinirKalemi', () {
    test('takip ve alarm sınırları kendi kalemini açar', () {
      expect(sinirKalemi('watchlist_limit', null), SinirKalemi.takip);
      expect(sinirKalemi('alarm_limit', null), SinirKalemi.alarm);
      expect(sinirKalemi('alarm_sayaci', null), SinirKalemi.alarm);
    });
    test('Profil sayacı o an gösterdiği kalemi açar', () {
      expect(sinirKalemi('profile_banner_sinir', SinirKalemi.takip),
          SinirKalemi.takip);
      expect(sinirKalemi('profile_banner_sinir', null), SinirKalemi.varlik);
    });
    test('varlık sınırı ve bilinmeyen kaynak varlık kalır', () {
      expect(sinirKalemi('asset_limit_10', SinirKalemi.alarm),
          SinirKalemi.varlik);
      expect(sinirKalemi('settings', null), SinirKalemi.varlik);
    });
  });

  // Premium dengesi turu 4 (29 Kas): tetikleyicisiz girişte deste değerle
  // açılır; sınır kartı yalnız sınıra yakın kullanıcıda önde.
  group('deste sırası sınıra ve hisseye göre', () {
    test('sınıra uzak kullanıcıda varlık kartı sona iner', () {
      final sira = desteSirasi('profile_banner',
          radar: false, ekstreAi: false, sinirYakin: false);
      expect(sira.last, PaywallKarti.varlik);
      expect(sira.first, isNot(PaywallKarti.varlik));
    });
    test('sınıra yakın kullanıcıda ve sınır kaynağında eski sıra', () {
      expect(desteSirasi('profile_banner', radar: false, ekstreAi: false).first,
          PaywallKarti.varlik);
      expect(
          desteSirasi('asset_limit_10',
                  radar: false, ekstreAi: false, sinirYakin: false)
              .first,
          PaywallKarti.varlik);
    });
    test('hisse ağırlıklı kullanıcıda temettü ve rapor önde', () {
      final sira = desteSirasi('profile_banner',
          radar: false,
          ekstreAi: false,
          persona: PaywallPersona.hisse,
          sinirYakin: false);
      expect(sira.take(2), [PaywallKarti.temettu, PaywallKarti.rapor]);
    });
  });

  group('mevsim kartı (2026-12-10)', () {
    test('ay → kart; diğer aylarda yok', () {
      expect(sezonKarti(DateTime(2027, 1, 5)), PaywallKarti.xray);
      expect(sezonKarti(DateTime(2027, 2, 1)), PaywallKarti.rapor);
      expect(sezonKarti(DateTime(2027, 3, 31)), PaywallKarti.rapor);
      expect(sezonKarti(DateTime(2027, 4, 1)), PaywallKarti.temettu);
      expect(sezonKarti(DateTime(2027, 5, 20)), PaywallKarti.temettu);
      for (final ay in [6, 7, 8, 9, 10, 11, 12]) {
        expect(sezonKarti(DateTime(2026, ay, 10)), isNull);
      }
    });

    test('tetikleyicisiz girişte persona kartlarının önüne geçer', () {
      final sira = desteSirasi('profile_banner',
          radar: true,
          ekstreAi: true,
          persona: PaywallPersona.hisse,
          an: DateTime(2027, 2, 10));
      expect(sira.take(2), [PaywallKarti.rapor, PaywallKarti.temettu]);
      expect(sira.toSet().length, sira.length, reason: 'kart tekrar etmez');
    });

    test('kaynaklı girişte ve an verilmeyince sıra değişmez', () {
      final ocak = DateTime(2027, 1, 10);
      expect(
          desteSirasi('portfoy_yorumu',
                  radar: true, ekstreAi: true, an: DateTime(2027, 4, 1))
              .first,
          kaynaktanKart('portfoy_yorumu'));
      expect(desteSirasi('profile_banner', radar: true, ekstreAi: true),
          desteSirasi('profile_banner',
              radar: true, ekstreAi: true, an: DateTime(2026, 12, 10)));
      expect(
          desteSirasi('profile_banner', radar: true, ekstreAi: true, an: ocak)
              .first,
          PaywallKarti.xray);
    });

    test('ocakta genel destede X-Ray kartı AI yorumunu anlatır', () {
      final ocak = DateTime(2027, 1, 10);
      expect(desteXrayKonusu('profile_banner', ocak), XrayKonusu.yorum);
      expect(desteXrayKonusu('profile_banner', DateTime(2027, 2, 1)),
          XrayKonusu.xray);
      expect(desteXrayKonusu('profile_banner', null), XrayKonusu.xray);
      expect(desteXrayKonusu('basa_bas', ocak), XrayKonusu.analiz);
    });
  });
}
