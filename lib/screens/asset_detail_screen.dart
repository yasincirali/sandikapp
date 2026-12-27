import 'dart:math' as math;
import '../widgets/sandik_yenile.dart';
import 'package:flutter/foundation.dart'
    show SynchronousFuture, debugPrint, kDebugMode, listEquals, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../demo/demo_modu.dart';
import '../l10n/l10n.dart';
import '../models/asset.dart';
import '../models/asset_type.dart';
import '../models/elde_tutma.dart';
import '../models/gunluk_getiri.dart';
import '../models/gorunum_kapsami.dart';
import '../models/kur_ayrismasi.dart';
import '../models/portfoy.dart';
import '../models/portfoy_payi.dart';
import '../models/position.dart';
import '../providers/portfoy_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/base_currency_provider.dart';
import '../providers/portfolio_provider.dart';
import '../theme/sandik.dart';
import '../widgets/elde_tutma_satiri.dart';
import '../widgets/gunluk_getiri_satiri.dart';
import '../widgets/kripto_gecikme_etiketi.dart';
import '../widgets/gecmis_fiyatlar.dart';
import '../widgets/kopyala_menusu.dart';
import '../widgets/kur_ayrismasi_satiri.dart';
import '../widgets/bekleyen_fon_alimi_satiri.dart';
import '../widgets/bedelli_artirim_sheet.dart';
import '../models/bedelli_artirim.dart';
import '../widgets/fon_fiyat_gunu_etiketi.dart';
import '../widgets/sandik_app_bar.dart';
import '../utils/grafik_ozeti.dart';
import '../utils/chart_line_width.dart';
import '../utils/sandik_snack.dart';
import '../utils/tr_format.dart';
import '../utils/dot_thinning.dart';
import '../utils/islem_isaretleri.dart';
import '../utils/seans_sikistirma.dart';
import '../utils/spot_lookup.dart';
import '../services/bist_hisse_katalogu.dart';
import '../services/history_service.dart';
import '../services/period_summary_service.dart';
import '../services/real_return_service.dart';
import '../models/technical_signal.dart';
import '../services/technical_analysis_service.dart';
import '../widgets/disclaimer_widget.dart';
import '../widgets/fiyat_grafigi.dart' show donemUclariX;
import '../widgets/zoomable_chart.dart';
import '../models/yatirimci_seviyesi.dart';
import '../providers/preferences_provider.dart';
import '../widgets/transaction_segment.dart';
import 'signal_settings_screen.dart';
import '../models/signal_alert.dart';
import '../providers/signal_provider.dart';
import '../services/tefas_service.dart';
import '../services/tazelik_ritmi.dart';
import '../widgets/custom_loading_indicator.dart';
import '../providers/sembol_alarmlari_provider.dart';
import '../models/price_alert.dart';
import '../models/grafik_alarm_cizgisi.dart';
import '../widgets/alarm_kur_sheet.dart';
import '../widgets/kosul_alarmi_sheet.dart'
    show kosulAlarmiKurAkisi, kosulAlarmiSunulur, kosulYerlesikKarsiligi;
import '../widgets/saatli_bildirim.dart' show saatliBildirimAkisi;
import '../widgets/sandik_baglam_menusu.dart' show SandikBaglamEylemi, showSandikAcilirMenu;
import '../providers/saatli_bildirim_provider.dart' show saatliBildirimDurumuProvider;
import '../widgets/alarm_caldi_bandi.dart';
import '../widgets/alarm_seridi.dart';
import '../models/varlik_kimligi.dart';
import '../models/yillik_aralik.dart';
import '../widgets/sandik_icerik_sutunu.dart';
import '../models/ozel_gosterge.dart';
import '../providers/ozel_gosterge_provider.dart';
import '../services/gosterge_betigi/betik.dart';
import '../services/ozel_gosterge_calistirici.dart';
import '../widgets/gosterge_cizimi.dart';
import 'ozel_gosterge_screen.dart';
import '../services/crash_reporter.dart';
import '../services/varlik_istatistik.dart';
import '../widgets/donem_istatistik.dart';
import '../widgets/sandik_skeleton.dart';
import '../widgets/seri_son_guncelleme.dart';
import '../widgets/donem_secici.dart';
import '../widgets/varlik_iskeleti.dart';
import '../widgets/varlik_ozeti.dart';
import '../widgets/bozdur_al_satiri.dart';
import '../widgets/grafik_stili.dart';
import '../utils/acilis_kapisi.dart';
import '../utils/chart_axis.dart';
import '../widgets/takip_yildizi.dart';
import '../widgets/fon_karnesi_karti.dart';
import '../widgets/fon_dagilimi_karti.dart';
import '../widgets/basa_bas_satiri.dart';
import '../widgets/para_akisi_karti.dart';
import '../widgets/hacim_radari_karti.dart';
import '../widgets/sandik_acilir.dart';
import '../widgets/sandik_cam.dart';
import '../providers/fon_karnesi_provider.dart'
    show fonKarnesiAcikProvider, fonKarnesiProvider, paraPiyasasiFonuProvider;
import '../providers/fon_akisi_provider.dart'
    show
        balinaRadariAcikProvider,
        fonAkisiProvider,
        hisseHacmiProvider,
        kriptoBaskiProvider;
import '../providers/analiz_provider.dart'
    show notAnahtari, varlikNotOzetiProvider;
import '../services/fon_karnesi.dart' show fonKoduOf;
import '../services/radar_okuma.dart' show kriptoOkunusu;
import '../services/remote_config_service.dart';
import '../widgets/sandik_segment.dart';
import '../widgets/analiz_notu_kutusu.dart';
import '../services/daily_summary.dart' show DailySummary;
import '../services/portfoy_yorumu_service.dart';
import '../widgets/portfoy_yorumu_karti.dart';
import '../widgets/kap_baglantisi.dart';
import '../widgets/temettu_gecmisi_karti.dart';
import '../widgets/masraf_karti.dart';
import '../widgets/eurobond_karti.dart';
import '../services/varlik_masraflari.dart';
import '../widgets/sozlesme_karti.dart';
import '../providers/sozlesme_provider.dart';
import '../providers/secili_donem_provider.dart';
import '../services/sozlesme_deposu.dart';
import '../services/mevduat_hesabi.dart';
import '../widgets/pozisyon_islemleri.dart';
import '../widgets/varlik_guncelle.dart';
import 'comparison_screen.dart';
import '../providers/premium_provider.dart'
    show premiumOzellikleriGorunurProvider;
import '../utils/hareketli_ortalama.dart';
import '../utils/mum_turetici.dart' show Mum, mumlariGrafikUzayinda;
import '../models/ohlc.dart';
import '../widgets/grafik_arac_cubugu.dart';
import '../widgets/tam_ekran/yan_cevirince_tam_ekran.dart';
import 'tam_ekran_grafik_screen.dart';
import '../services/mum_verisi.dart';
import '../services/mum_yukleyici.dart';
import '../utils/maliyet_kesisimi.dart';
import '../services/ozellik_olcumu.dart';
import '../widgets/kayan_satir.dart';

part 'asset_detail/eylemler.dart';
part 'asset_detail/sinyal_widgetlari.dart';
part 'asset_detail/seritler.dart';
part 'asset_detail/karsilastirma_secici.dart';
part 'asset_detail/ozet.dart';
part 'asset_detail/katmanlar.dart';
part 'asset_detail/grafik_katmanlari.dart';
part 'asset_detail/ozel_gostergeler.dart';
part 'asset_detail/alarm_cizgileri.dart';

// ── Models ───────────────────────────────────────────────────────────────────

// ── Teknik Sinyal Paneli ─────────────────────────────────────────────────────

// ── Kayıtlı sinyal rozeti ────────────────────────────────────────────────────

// ── Sinyal dağılımı: oran çubuğu + gruplu gösterge listesi ───────────────────

// ─────────────────────────────────────────────────────────────────────────────

// ── Widget ───────────────────────────────────────────────────────────────────

class AssetDetailScreen extends ConsumerStatefulWidget {
  final Asset asset;
  final bool showBackButton;
  /// Aggregate edilmiş pozisyonun tüm lot'ları (buy + sell). Grafik üstünde
  /// işlem marker'ları çizmek için kullanılır. Boş bırakılırsa sadece
  /// [asset]'in kendisi tek buy olarak varsayılır.
  final List<Asset>? lots;
  /// Landscape fullscreen'de açılınca grafik hemen görünsün diye body
  /// başlangıçta bu offset kadar aşağı kayar. Kullanıcı yukarı swipe ile
  /// header'a döner.
  final double initialScrollOffset;

  /// Açılışta seçili olacak periyot (`_allPeriods[].days`). null → varsayılan.
  ///
  /// **Neden gerekli:** fiyat alarmı bildirimine dokunan kullanıcı TEK BİR
  /// SEANSI sorar ("altın hedefi geçti, bugün ne oldu?"), trendi değil.
  /// Varsayılan sekme (1H) o soruyu cevaplamıyordu ve kullanıcı her seferinde
  /// elle GÜNLÜK'e geçiyordu.
  ///
  /// Desteklenmeyen bir değer (örn. elle fiyatlanan varlıkta `days: 0`)
  /// sessizce YOK SAYILIR ve varsayılan seçilir — bkz. `_gunIciDestekli`.
  final int? initialPeriodDays;

  /// Portföy satırından gelen başlık uçuşunun etiketi (yol haritası 2.14,
  /// bayrak `varlik_hero_gecisi`). Satır verir; ekran kendisi uydurmaz.
  final Object? heroEtiketi;

  /// Sayfayı açan fiyat alarmının kimliği (push / çan `alert_id`,
  /// 2026-11-11). Verilirse sayfanın başında "Alarmın çaldı" bandı durur
  /// ([AlarmCaldiBandi]); alarm bulunamazsa bant çıkmaz. `null` → sayfa
  /// birebir eskisi gibi.
  final String? gelenAlarmId;

  const AssetDetailScreen({
    super.key,
    required this.asset,
    this.showBackButton = false,
    this.lots,
    this.initialScrollOffset = 0,
    this.initialPeriodDays,
    this.heroEtiketi,
    this.gelenAlarmId,
  });


  // ── Basma anında ön istek (2026-11-11) ──────────────────────────────────
  // Satıra dokunulunca seri isteği eskiden `initState`'te başlıyordu: geçiş
  // animasyonu (~350 ms) boyunca ağ boştaydı. Satır artık parmak değdiği an
  // (`onTapDown`) [seriyiOnIste] çağırır; ekran açılınca AYNI çağrıyı yapar
  // ve `HistoryService.seriCek`'in uçuşan istek birleştirmesi
  // (`_ucusanIstekler`) ya da süreli önbelleği ikinci GET'i keser. Bunun
  // tutması için ön istek ekranın ilk açılıştaki seçimini ve fonksiyonunu
  // KOPYALAMAZ, paylaşır: [ilkDonemGunu] ve [_donemSerisi] ekranın da
  // kullandığı tek yer. Sembol kararı yine `FiyatKaynagi.birimVarlik`'te.

  /// Testler için: tur sonrası uç yenilemesinin her `setState`'inde
  /// yazılan dönemler (bkz. `_turSonrasiUclariYenile`). Bir tur = bir kayıt.
  @visibleForTesting
  static final List<List<int>> debugTurSonrasiYenilemeler = [];

  /// Elle fiyatlanan varlığın ("Ev", "Araba") piyasa serisi yok — gerekçe
  /// `_AssetDetailScreenState._gunIciDestekli`.
  static bool _gunIciDestekliMi(Asset a) =>
      !a.isManualPrice && a.type != AssetType.diger;

  static List<SummaryPeriod> _donemlerOf(bool gunIciDestekli) => [
        for (final p in SummaryPeriod.sembolDonemleri)
          if (!p.intraday || gunIciDestekli) p,
      ];

  /// Ekranın [initialPeriodDays] verilmeden açıldığında seçeceği dönemin
  /// gün sayısı — `initState`'teki `_ortakDonemIdx` ile aynı süzgeç ve eşleme.
  static int ilkDonemGunu(Asset asset, SummaryPeriod ortakDonem) {
    final donemler = _donemlerOf(_gunIciDestekliMi(asset));
    return gosterilebilirDonem(ortakDonem, donemler).days;
  }

  /// Varlık ekranının ilk açılışta isteyeceği birim seriyi şimdiden başlatır;
  /// sonuç beklenmez ve atılır (değeri `HistoryService` önbelleğinde kalır).
  ///
  /// Hata sessiz: `seriCek` hatayı zaten boş listeye çevirir ve süreli
  /// önbelleğe yazmaz; ekran normal yolunu dener. Hesap katmanının nadir
  /// istisnası burada yalnız debug log'a düşer — Crashlytics'e DEĞİL: aynı
  /// hesabı ekran saniyeler içinde kendisi yapıp hatasını
  /// `CrashReporter.report` ile bildiriyor; ön istek de bildirse her arıza
  /// iki kez sayılır, kaydırırken iptal edilen basmalar da gürültü ekler.
  /// Basma kaydırmayla iptal edilirse istek yine gider (tek GET, kabul).
  static void seriyiOnIste(Asset asset, SummaryPeriod ortakDonem) {
    final Future<void> istek;
    try {
      istek = _donemSerisi(
          [FiyatKaynagi.birimVarlik(asset)], ilkDonemGunu(asset, ortakDonem));
    } catch (e) {
      if (kDebugMode) debugPrint('seriyiOnIste(${asset.ticker}): $e');
      return;
    }
    istek.then<void>((_) {}, onError: (Object e) {
      if (kDebugMode) debugPrint('seriyiOnIste(${asset.ticker}): $e');
    });
  }

  /// Seçili dönemin BAŞLANGICI — Performans ekranıyla AYNI pencere.
  ///
  /// Eskiden `now − gün` idi (gün ortasından başlayan, "1A" = 30 gün).
  /// Performans ise takvimden ve gün başından sayıyor (`PeriodSummaryService
  /// .pencere`: "1A" = bir önceki ayın aynı günü, 00:00). İki ekran farklı
  /// dönem başı kullanınca aynı "1A" farklı iki fiyattan ölçülüyordu ve
  /// kullanıcının istediği eşitlik (varlık ekranı ↔ Performans › tür filtresi,
  /// 2026-09-23) tanım gereği sağlanamıyordu.
  static DateTime _donemBaslangici(int days, DateTime now) {
    for (final p in SummaryPeriod.sembolDonemleri) {
      if (!p.intraday && p.days == days) {
        return PeriodSummaryService.pencere(p, now).start;
      }
    }
    return dayKey(now.subtract(Duration(days: days)));
  }

  /// [a]'nın BİRİM fiyat serisi (1 gram / 1 adet / 1 pay, TL) — seçili
  /// dönem için, Performans ekranıyla AYNI motor ve çözünürlükten.
  ///
  /// Motor: gün içi → `...HourlyBreakdown` (Performans GÜNLÜK), diğerleri →
  /// `...BreakdownAtResolution` + `pickForSpan` (Performans'ın
  /// `ZoomDataController`'ı). Eskiden bu ekran `getPortfolioHistory(days)`
  /// kullanıyordu: farklı tarih kapısı (gün/saate YUVARLANMIŞ `addedDate`)
  /// ve farklı son-nokta kuralı. Aynı ürün iki ekranda iki motordan
  /// geçince uçlar da ayrışıyordu.
  static Future<PortfolioHistoryBreakdown> _donemSerisi(
      List<Asset> defter, int days) {
    if (days == 0) {
      // Tur beklemesi çağıranda (`_loadHistory`), defter kurulmadan önce.
      return HistoryService.instance
          .getPortfolioHistoryHourlyBreakdown(defter, 24);
    }
    final now = DateTime.now();
    final from = _donemBaslangici(days, now);
    return HistoryService.instance.getPortfolioHistoryBreakdownAtResolution(
      assets: defter,
      from: from,
      to: now,
      tier: ResolutionTierMeta.pickForSpan(
          now.difference(from).inMinutes / (60.0 * 24.0)),
    );
  }

  @override
  ConsumerState<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends ConsumerState<AssetDetailScreen> {
  /// Fiyat kaynağının anladığı sembol; yoksa alarm kurulamaz.
  // Mevduat ve BES'e fiyat alarmı kurulmaz: mevduatın "fiyatı" sözleşmenin
  // tahakkukudur, BES fonu da katılımcının alıp sattığı bir menkul değil
  // (2026-10-01 emülatör testi: ikisinde de alarm zili duruyordu).
  String? get _alarmSembolu => widget.asset.type.sozlesmeli
      ? null
      : alarmSembolu(widget.asset.ticker, widget.asset.subCategory);

  late int _selectedPeriodIdx;

  /// Açılış kapısı açıldı mı — seçili dönem, öteki dönemler ve sinyal
  /// serisi geldi (ya da `acilisSiniri` doldu). Bir kez `true` olur; dönem
  /// değişimi ve nabız tazelemesi ekranı yeniden iskelete DÖNDÜRMEZ.
  bool _acildi = false;

  /// Grafik alanı veri beklerken/boşken çizilen kutunun anahtarı —
  /// [SandikIcerikGecisi] dalı buradan ayırt eder.
  static const _grafikYokAnahtari = ValueKey('varlikGrafikYok');
  late Future<Map<int, double>> _historyFuture;
  late ScrollController _scrollController;

  /// Gövdedeki başlık bloğu ve kaydırma alanı — başlığın üst çubuğun altına
  /// girip girmediği ikisinin ÇİZİLMİŞ konumundan ölçülür
  /// (`_baslikEsiginiDenetle`). Sabit piksel eşiği yazılmaz: Dynamic Type
  /// ×2'de, uzun adda ya da iPad sütununda başlık bloğunun boyu değişir.
  final _baslikAnahtari = GlobalKey();
  final _kaydirmaAnahtari = GlobalKey();

  /// Başlık bloğu çubuğun altında mı — üst çubuktaki "THYAO · ₺312,40"
  /// yalnız bunu dinler (Ar-Ge 11 Kas 19:04 #1). Kaydırmanın her karesinde
  /// bütün ekran yeniden kurulmasın diye `setState` değil, yalnız bu bayrak.
  final _baslikCubukta = ValueNotifier<bool>(false);
  // Compare mode: seçili karşılaştırma varlığı (kullanıcının portföyünden).
  // null = compare kapalı. Bu varlığın history serisi ana varlıkla aynı
  // periyotta fetch edilir, ilk nokta 100 kabul edilip % normalize edilir.
  Asset? _compareAsset;
  Future<Map<int, double>>? _compareHistoryFuture;

  /// "Aldığından beri enflasyona göre" işi — lot defteri değişmedikçe bir
  /// kez başlar (`_enflasyonIsiAl`, katmanlar.dart). Anahtar lot parmak izi.
  Future<RealReturn?>? _enflasyonIsi;
  String? _enflasyonAnahtari;

  /// Grafikte gezinen imlecin (fiyat, tarih) etiketi; başlıktaki büyük
  /// fiyat bunu dinler (bayrak `goz_alici`, varlık sayfasıyla aynı).
  final _imlec = ValueNotifier<(String, String)?>(null);

  /// İmleç fiyatın maliyeti kestiği güne oturunca kısa satır ("Maliyetinin
  /// üstüne çıktı"); başka günde `null`. [_imlec]'ten ayrı: tuple'ın tarih
  /// alanına eklemek satırı her adımda yeniden kurardı, ayrı dinleyiciyle
  /// yalnız bu parça solarak girip çıkar (2026-11-11).
  final _imlecNotu = ValueNotifier<String?>(null);

  /// Mevduat tutar serisinin son girdisi ve sonucu — aynı birim seri ve
  /// aynı defterle her karede yeniden hesaplanmasın (`_mevduatTutarSerisi`,
  /// asset_detail/ozet.dart).
  ({Map<int, double> birim, List<Asset> defter, Map<int, double> tutar})?
      _mevduatTutarOnbellek;

  /// Periyot sekmeleri. `days: 0` → GÜN İÇİ (5 dakikalık çözünürlük).
  ///
  /// Etiketler portföy performans ekranıyla AYNI: iki ekran aynı soruyu
  /// soruyor, farklı kelimelerle sormamalı. Ayrıca beş uzun etiket
  /// ("HAFTALIK", "6 AYLIK"…) 360pt genişlikte yan yana sığmıyordu.
  ///
  /// 5Y (A tasarımı, 2026-09-28): varlık sayfasıyla aynı dönem kümesi —
  /// "bu varlık uzun vadede ne yaptı" portföydeki varlık için de sorulur.
  /// Haftalık katman zaten 5 yıllık seri çeker (`yahooRange: 5y`), ek istek
  /// yok. Dönem penceresi takvimden (`_donemBaslangici`).
  ///
  /// 3A ve tek kaynak (2026-09-28): liste uygulamanın tek dönem kümesinden
  /// ([SummaryPeriod]) türetilir; 3A Karşılaştır'da vardı, burada yoktu.
  /// 3A'nın dönem başı da takvimden (`_donemBaslangici` → `ucAy`).
  ///
  /// YB yok ([SummaryPeriod.sembolDonemleri], gerekçe enum'daki "YB"
  /// notu): pencere gün sayısıyla (`_donemBaslangici(days)`) kuruluyor ve
  /// soru portföyün sorusu. Ortak dönem YB iken 1Y gösterilir
  /// (`gosterilebilirDonem`).
  static final List<({String label, int days})> _allPeriods = [
    for (final p in SummaryPeriod.sembolDonemleri) (label: p.label, days: p.days),
  ];

  /// Bu varlık için gün içi fiyat verisi ANLAMLI mı?
  ///
  /// Elle fiyatlanan varlıkların ("Ev", "Araba") bir
  /// piyasa serisi yoktur; onlarda GÜNLÜK sekmesi kullanıcıya boş ya da
  /// dümdüz bir grafik gösterir ve sekmeyi açmanın hiçbir karşılığı olmaz.
  ///
  /// Fon DAHİLDİR: TEFAS gün içi NAV yayınlamasa da seri, gün içinde bir
  /// basamak olarak fonun günlük NAV değişimini taşır
  /// (bkz. `HistoryService.gunIciFonBirimFiyati`).
  bool get _gunIciDestekli => AssetDetailScreen._gunIciDestekliMi(widget.asset);

  List<({String label, int days})> get _periods =>
      _gunIciDestekli ? _allPeriods : _allPeriods.sublist(1);

  /// [_periods]'un [SummaryPeriod] karşılığı — aynı süzgeç, aynı sıra.
  /// Ortak dönem (`donem_hafizasi`) ham indeksle değil dönem DEĞERİYLE
  /// eşlenir: GÜNLÜK'süz listede indeksler bir kayıktır.
  List<SummaryPeriod> get _donemler =>
      AssetDetailScreen._donemlerOf(_gunIciDestekli);

  /// Ortak dönemin bu ekrandaki indeksi; yoksa en yakın dönemin.
  int _ortakDonemIdx(SummaryPeriod d) =>
      _donemler.indexOf(gosterilebilirDonem(d, _donemler));

  /// Alttaki teknik gösterge panelinin konumu.
  ///
  /// Üstteki sinyal şeridi yalnızca ÖZET verir (yön + kaç gösterge + güven).
  /// "Hangi gösterge ne diyor" sorusunun cevabı sayfanın dibindeki panelde;
  /// kullanıcı şeride dokununca oraya kaydırılır. Aksi halde özet, cevabı
  /// olmayan bir merak uyandırırdı.
  final GlobalKey _sinyalPaneliKey = GlobalKey();

  /// Teknik sinyal yüzeyleri (kart + gösterge paneli) çizilsin mi?
  /// Yatırımcı seviyesi Başlangıç ise hayır — bkz. `sinyalYuzeyiProvider`.
  /// Paywall açıkken ücretsizde de çizilir (üç gösterge, 2026-10-10).
  bool get _sinyalYuzeyleri =>
      ref.watch(sinyalYuzeyiProvider) == SinyalYuzeyi.acik &&
      // Mevduatın piyasa serisi yok; eğrisi sözleşmenin tahakkukudur ve
      // teknik sinyal anlamsızdır (sunucu da analiz etmez, ANALYZABLE).
      // BES de öyle (2026-10-01 emülatör testi): katılımcı fonu alıp
      // satamaz, yalnız dağılımı değiştirir; devlet katkısı fonunda o da
      // yok. AL/SAT göstergesi orada yanıltıcıdır.
      !widget.asset.type.sozlesmeli;

  /// Gün içi serinin çizildiği günün 00:00'ı.
  ///
  /// Bugün olmak ZORUNDA değil: piyasa kapalıyken (hafta sonu, tatil,
  /// açılıştan önce) servis SON SEANSI döndürür. Seri geldiğinde
  /// buradan okunur; X ekseni ve saat etiketleri o güne oturur.
  DateTime? _gunIciBaslangic;

  // Son başarılı history sonucu. Periyot değiştiğinde FutureBuilder yeni
  // future'ı "waiting" sayar ve snapshot.data null olur; bu alan olmadan
  // grafik + altındaki tüm kontroller (compare, MA20/LOG, fullscreen) o
  // sürede ağaçtan düşüyordu. Artık eski seri yerinde kalır, sadece grafik
  // alanı "yükleniyor" hissi verir ve filtreler tıklanabilir kalır.
  Map<int, double>? _lastHistory;

  /// Grafikteki seri ESKİ bir kopyadan (önce-eski-seri, 2026-10-24; bkz.
  /// `_eldekiSeriyiGoster`): hangi dönem, kopyanın ölçüldüğü an ve taze
  /// çekimin sürüp sürmediği. `yolda` iken grafik soluk (`isStale`); taze
  /// çekim düştüyse (`yolda: false`) seri net, altında "Son güncelleme".
  /// `seans`: GÜNLÜK kopyanın çizdiği gün (eksen ona kurulur; taze çekim
  /// düşüp eski kopya kalırsa taze sonucun boş seansı onu ezmesin).
  ({int days, DateTime zaman, bool yolda, DateTime? seans})? _eskiSeri;

  /// Dönem (gün) → birim seri, dönem başı ve istatistik — çip getirileri,
  /// başlık ve istatistik ızgarası buradan okur (bkz. `asset_detail/ozet.dart`).
  final Map<int, Map<int, double>> _donemSerileri = {};
  final Map<int, double?> _donemIlk = {};
  final Map<int, DonemIstatistigi?> _donemIstatistikleri = {};

  /// 52 haftalık aralığın seriden gelen uçları — 1Y dönem serisi
  /// kaydedilirken BİR KEZ hesaplanır (`_donemKaydet`), build yalnız canlı
  /// fiyatı ekler (bkz. `models/yillik_aralik.dart`).
  YillikUclar? _yillikUclar;
  DateTime? _gunIciSeansOnbellek;

  /// GÜNLÜK seride tek gerçek nokta yok (`gunIciVerisiYokTurler`): seri son
  /// bilinen fiyatın düz taşınmasıdır. Başlık "değişim yok" değil "verisi
  /// henüz gelmedi" der, çip yüzdesi boş kalır (UX raporu 30 Eki §1).
  bool _gunIciVeriGelmedi = false;

  @override
  void initState() {
    super.initState();
    // Varsayılan sekme HAFTALIK olarak KALIR.
    //
    // GÜNLÜK sekmesi listeye eklendi ama varsayılan yapılmadı: varlık
    // detayına giren kullanıcı çoğunlukla trendi arıyor, tek seansı değil.
    // Gün içi görünüm bir tıkla, hep aynı yerde (en solda) duruyor.
    _selectedPeriodIdx = _gunIciDestekli ? 1 : 0;

    // Çağıran özel bir periyot istediyse (fiyat alarmı bildirimi → GÜNLÜK)
    // onu seç. `indexWhere` -1 dönerse istek DESTEKLENMİYOR demektir
    // (elle fiyatlanan varlıkta gün içi yok) ve varsayılan korunur —
    // sessizce düşmesi kasıtlı: bildirim yine de doğru varlığı açmalı.
    final istenen = widget.initialPeriodDays;
    if (istenen != null) {
      final idx = _periods.indexWhere((p) => p.days == istenen);
      if (idx >= 0) _selectedPeriodIdx = idx;
    }
    // `donem_hafizasi` (Sadeleştirme 2; bayrak 2026-10-20'de emekliye
    // ayrıldı): HAFTALIK varsayılanı yerine uygulamanın ortak dönemi.
    // Çağıranın isteği (bildirim → GÜNLÜK) yine önce gelir ve ortak döneme
    // yazılır. Ortak dönem burada yoksa (elle fiyatlanan varlıkta GÜNLÜK)
    // en yakını gösterilir, ortak değer kalır.
    final istekIdx =
        istenen == null ? -1 : _periods.indexWhere((p) => p.days == istenen);
    if (istekIdx >= 0) {
      // Sağlayıcı kurulum sırasında değiştirilemez; kareden sonra yazılır.
      Future.microtask(() {
        if (mounted) {
          ref.read(seciliDonemProvider.notifier).state = _donemler[istekIdx];
        }
      });
    } else {
      _selectedPeriodIdx = _ortakDonemIdx(ref.read(seciliDonemProvider));
    }
    _historyFuture = _loadHistory(_periods[_selectedPeriodIdx].days);
    // Önce eski seri: taze çekimle AYNI ANDA, ağa çıkmadan.
    final eldeki = _eldekiSeriyiGoster(_periods[_selectedPeriodIdx].days);
    // Öteki dönemler seçiliyi beklemeden, paralel (çip getirileri).
    final digerleri = _digerDonemleriYukle();
    CrashReporter.arkaPlan(digerleri, reason: 'AssetDetail.digerDonemler');
    // Açılış kapısı (kullanıcı kararı 2026-09-28, `acilis_kapisi.dart`):
    // ekran parça parça değil, hepsi gelince BİRLİKTE dolar. Sinyal şeridi
    // ve paneli aynı sembol serisini okur; burada aynı anda istenir,
    // `HistoryService` önbelleği onlara ağa çıkmadan verir.
    final sinyalSerisi =
        ref.read(sinyalYuzeyiProvider) == SinyalYuzeyi.acik &&
                widget.asset.ticker.trim().isNotEmpty
            ? HistoryService.instance.getSymbolHistory(widget.asset.ticker,
                periodDays: kSinyalPenceresiGun,
                cozunurluk: kSinyalCozunurlugu)
            : null;
    // Eski seri çizildiyse kapı tazeyi BEKLEMEZ: ekran soluk grafikle hemen
    // açılır, çipler ve sinyal kendi yerinde dolar. Çizilemediyse (kopya
    // yok, çok eski, gün içi) eskisi gibi hepsini bekler.
    final hepsi = Future.wait<Object?>([
      _historyFuture,
      digerleri,
      if (sinyalSerisi != null) sinyalSerisi,
    ]);
    CrashReporter.arkaPlan(
      acilisKapisi([
        Future.any<Object?>([
          hepsi,
          eldeki.then<Object?>((cizildi) => cizildi ? null : hepsi),
        ]),
      ]).then<void>((_) async {
        if (!mounted) return;
        await rotaGecisiniBekle(context);
        if (mounted) setState(() => _acildi = true);
      }),
      reason: 'AssetDetail.acilis',
    );
    _scrollController =
        ScrollController(initialScrollOffset: widget.initialScrollOffset)
          ..addListener(_baslikEsiginiDenetle);
    // Ekran kaydırılmış açılabilir (`initialScrollOffset`): ilk çizimden
    // sonra bir kez ölç ki çubuk başlığı kaydırma beklemeden doğru dursun.
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _baslikEsiginiDenetle());
    _nabziBirak = TazelikRitmi.nabiz.dinle(_nabizGeldi);
  }

  /// Bkz. [AssetDetailScreen._donemSerisi] — ön istek (`seriyiOnIste`) ile
  /// AYNI fonksiyon olsun diye widget sınıfında duruyor; part'lardaki
  /// `extension`lar static üyeye niteliksiz erişemediği için bu ince sarmal.
  Future<PortfolioHistoryBreakdown> _donemSerisi(List<Asset> defter, int days) =>
      AssetDetailScreen._donemSerisi(defter, days);

  /// Bkz. [AssetDetailScreen._donemBaslangici] (part'lar bu adla çağırır).
  static DateTime _donemBaslangici(int days, DateTime now) =>
      AssetDetailScreen._donemBaslangici(days, now);

  /// Son başlatılan yüklemenin sırası — geç dönen ESKİ bir dönemin sonucu
  /// yenisinin alanlarını ezmesin (hızlı sekme değişimi).
  int _yuklemeSirasi = 0;

  /// Fiyat turu sürerken turu BEKLEMEDEN kurulan dönemler — tur bitince
  /// uçları yeni fiyatla tek `setState`'te yenilenir
  /// ([_turSonrasiUcuYenile], ozet.dart). Seçili dönem ve çipler aynı
  /// kümede birikir ki her biri ayrı tam ekran yeniden kurulum yapmasın.
  final Set<int> _turSonrasiDonemler = {};
  Future<void>? _turSonrasiYenileme;

  /// Dönemin BİRİM fiyat serisini yükler (grafik, yüzde VE kazanç tutarı).
  ///
  /// ## Neden birim seri (kullanıcı kararı, 2026-09-23)
  /// *"Portföyden varlığa girildiğinde zaman aralığına göre 1 gram ya da bir
  /// lot varlığın grafiğini göstermeli; diğer alanlarda da kazanç
  /// hesaplanarak yazılmalı."*
  ///
  /// Grafik ve yüzde ÜRÜNÜ anlatır (alım/satım onları oynatamaz), tutar
  /// SAHİBİ anlatır: `PeriodSummaryService.birimPiyasaEtkisi` bu seriyle
  /// lot miktarlarından hesaplar.
  ///
  /// **Pozisyon serisi artık çekilmiyor** (emülatörde ölçüldü, aynı gün).
  /// İlk sürüm tutarı motorun pozisyon serisinden alıyordu; bugün açılan
  /// 100 gr gramda **−₺619.300** yazdı — motor alım saatini 5 dk'lık kovaya
  /// yuvarlıyor, katkı sınırı ham damgayı kullanıyordu; alım hem tabanda hem
  /// katkıda sayıldı.
  Future<Map<int, double>> _loadHistory(int days) async {
    final sira = ++_yuklemeSirasi;
    // CANLI görünüm: motor gün içi serinin ucunu (ve altında gün başını)
    // lot'un `currentPrice`'ından kurar; ekran açıldığı andaki kopya
    // (`widget.asset`) her nabızda bir tur daha bayatlardı.
    //
    // GÜNLÜK'te süren fiyat turu `_canli` OKUNMADAN önce beklenir
    // (2026-09-24): bildirimden soğuk açılan ekran açılış turunun ortasına
    // düşer ve `_canli` o anki (DB'den gelen) fiyatı taşır; gün içi seri
    // altın/döviz gün başı referansını o turda bulur. `_canli` provider'ı
    // doğrudan okuduğu için kare beklemeye gerek yok — gerekçe
    // `TazelikRitmi.turuBekle`.
    //
    // ## Öteki dönemler turu beklemez (Ar-Ge 12 Kas §3, ölçüldü)
    // Günlük kapanış serisi canlı fiyata bağlı değil; canlı olan yalnız uç
    // (bugünkü nokta `currentPrice`) ve ölçek hizası (altın kalibrasyonu,
    // kur hizası). Eskiden 1H/1A/… da turu bekliyordu: sahte 2 sn'lik turla
    // seri isteği ve ilk çizim 2,05 sn'de; şimdi ilk karede
    // (`varlik_seri_tur_paralel_test`). Seri turdan önceki fiyatla kurulur
    // — ekranın o anda gösterdiği fiyatla AYNI, yani ölçek sözleşmesi
    // (fiyat_kaynagi.dart, madde 2) o karede de tutar; tur bitince uç ve
    // ölçek tek `setState`'le yeni fiyata yenilenir
    // ([_turSonrasiUcuYenile]). Ağ önbellekten, ikinci GET yok.
    // İstisna: ölçeği CANLI KURA hizalanan tür (USD kote, altın) canlı kur
    // henüz bilinmiyorken (soğuk açılışın ilk turu) bekler — yoksa hizasız
    // seri çizilir ve tur bitince grafiğin seviyesi sıçrardı.
    final notifier = ref.read(portfolioProvider.notifier);
    final turSuruyor = notifier.fiyatTuruSuruyor;
    final tur = notifier
        .fiyatTurunuBekle(enFazla: TazelikRitmi.gunIciSeriOmru);
    final bekle = days == 0 || !turSuruyor || _olcekTuruBekler;
    if (bekle) await tur;
    if (!mounted) return const {};
    var turBitti = bekle;
    if (!bekle) {
      CrashReporter.arkaPlan(tur.then<void>((_) => turBitti = true),
          reason: 'varlik_seri_tur_paralel');
    }
    Future<({PortfolioHistoryBreakdown sonuc, DateTime? bayatZaman,
            bool bosBilesen})> cek() =>
        HistoryService.tazelikle(() =>
            _donemSerisi([FiyatKaynagi.birimVarlik(_canli.asset)], days));
    // `tazelikle`: dönen seri ağdan mı, son iyi kopyadan mı (ağ düştü)?
    var r = await cek();
    if (!bekle) {
      if (turBitti) {
        // Tur hesap sürerken bitti: seri turdan ÖNCEKİ fiyatla kuruldu.
        // Bir kez daha (önbellekten) — eski uçlu kare hiç çizilmez.
        if (!mounted) return const {};
        r = await cek();
      } else {
        _turSonrasiUcuYenile(days, tur);
      }
    }
    final birim = r.sonuc;
    var seri = birim.total;
    var seans = birim.seansGunu;
    var bayatZaman = seri.length < 2 ? null : r.bayatZaman;
    // Taze çekim boş döndü ama ekranda bu dönemin eski kopyası var: o kalır
    // (boş sonuç eski ölçümü silmez), altında "Son güncelleme".
    final eski = _eskiSeri;
    final eldeki = _lastHistory;
    if (seri.length < 2 &&
        eski != null &&
        eski.days == days &&
        eldeki != null &&
        eldeki.length >= 2) {
      seri = eldeki;
      bayatZaman = eski.zaman;
      if (days == 0) seans = eski.seans ?? seans;
    }
    if (mounted && sira == _yuklemeSirasi) {
      if (days == 0) _gunIciBaslangic = seans;
      if (seri.isNotEmpty) _lastHistory = seri;
      final z = bayatZaman;
      _eskiSeri = z == null
          ? null
          : (days: days, zaman: z, yolda: false, seans: days == 0 ? seans : null);
    }
    // Dönem önbelleği sıradan bağımsız: geç dönen eski dönemin serisi de
    // KENDİ çipine yazılır, seçili dönemi ezmez.
    // Eski kopya çiziliyorsa (taze çekim boş) o ölçülmüş seridir; "veri
    // gelmedi" yalnız taze sonucun kendisi tohumsa.
    final veriYok = identical(seri, birim.total) &&
        birim.gunIciVerisiYokTurler.isNotEmpty;
    if (mounted) {
      _guncelle(() => _donemKaydet(days, seri, seans, veriYok: veriYok));
    }
    return seri;
  }

  /// Kazanç tutarının lot defteri — birleşik varlık DEĞİL, gerçek lot'lar.
  ///
  /// `widget.asset` bir POZİSYON görünümüdür (`Position.asDisplayAsset`):
  /// `quantity` bugünkü TOPLAM, `addedDate` İLK alım. Onunla hesaplanan
  /// kazanç, bugün alınan lot'u dönemin tamamında varmış gibi sayar ve
  /// alımı piyasa hareketi sanır (ölçüldü 2026-09-23: 10 gram varken 10
  /// gram daha alınınca −%0,78'lik gün −%50 görünüyordu). Lot listesi yoksa
  /// birleşik varlığa düşülür — uydurma yok.
  List<Asset> get _seriDefteri {
    final canli = _canli;
    final lots = canli.lots;
    if (lots.isEmpty) return [canli.asset];
    final gecerli = [for (final l in lots) if (!l.isDeleted) l];
    return gecerli.isEmpty ? [canli.asset] : gecerli;
  }

  /// Varlığın CANLI pozisyon görünümü: güncel defterden, güncel fiyatla.
  ///
  /// ## Neden (kullanıcı isteği, 2026-09-24)
  /// *"Anasayfa günlük, varlık günlük performans, Performans günlük'te
  /// grafik ve özet kısmı her varlık tipi için birbirleriyle aynı kaynaktan
  /// tutarlı değerleri göstermeli. Ve senkron şekilde yenilenmeliler."*
  ///
  /// `widget.asset` açılış anında kurulmuş bir KOPYADIR
  /// (`Position.asDisplayAsset` yeni bir `Asset` döner). `refreshPrices`
  /// fiyatı defterdeki lot'lara yazar, bu kopyaya değil: ekran açık
  /// kaldıkça ana sayfa ve Performans yeni fiyatla ilerlerken burada
  /// değer, yüzde ve grafiğin ucu açılış anının fiyatında DONUYORDU.
  ///
  /// Sahibin lot'ları defterden (kendi) ya da ortak listesinden süzülür —
  /// `userId` ile, çünkü iki sahibin aynı ürünü aynı pozisyon anahtarını
  /// taşır. Pozisyon artık yoksa (hepsi satıldı/silindi) açılış görünümü
  /// kalır; uydurma yok. Kaynak listeler değişmedikçe yeniden kurulmaz.
  ({Asset asset, List<Asset> lots, bool acik}) get _canli {
    final pState = ref.read(portfolioProvider).valueOrNull;
    final ortaklar = ref.read(allPartnerAssetsProvider).valueOrNull;
    final kendi = pState?.assets;
    if (_canliOnbellek != null &&
        identical(kendi, _canliKendi) &&
        identical(ortaklar, _canliOrtaklar)) {
      return _canliOnbellek!;
    }
    final sahip = widget.asset.userId;
    var sahipLotlari = <Asset>[
      for (final a in kendi ?? const <Asset>[])
        if (a.userId == sahip) a,
      for (final lots in (ortaklar ?? const <String, List<Asset>>{}).values)
        for (final a in lots)
          if (a.userId == sahip) a,
    ];
    // Çoklu portföy (0133): ekran bir PORTFÖYÜN pozisyonundan açıldıysa
    // (görünüm karışık değil) canlı pozisyon da o portföyün lotlarından
    // kurulur — yoksa "Emeklilik"teki ASELS'e girip Al/Sat'a basan kullanıcı
    // bütün portföylerin havuzunu görür ve satış yanlış maliyetle yazılırdı.
    // Yalnız KENDİ lotlarında (ortağın portföy kimliği bu kullanıcıda
    // anlamsız) ve bayrak açıkken; kapalıyken bu blok hiç koşmaz.
    if (RemoteConfigService.instance.cokluPortfoy &&
        !widget.asset.portfoyKarisik &&
        sahip == pState?.ownerId) {
      final bilinen = {
        for (final p in ref.read(portfoylerProvider).valueOrNull ??
            const <Portfoy>[])
          p.id,
      };
      final hedef = lotunPortfoyu(widget.asset, bilinen);
      sahipLotlari = [
        for (final a in sahipLotlari)
          if (lotunPortfoyu(a, bilinen) == hedef) a,
      ];
    }
    final p = _positionOf(sahipLotlari);
    // `acik`: sahibin bu üründe BUGÜN açık pozisyonu var mı
    // (`aggregatePositions` kapanmışı döndürmez, CLAUDE.md "Kapanmış
    // pozisyon"). İşlem çubuğu buna bakar — Portföy listesi de yalnız açık
    // pozisyonu satır yapar, kaydırma yalnız orada vardır.
    final sonuc = p == null
        ? (asset: widget.asset, lots: widget.lots ?? [widget.asset], acik: false)
        : (asset: p.asDisplayAsset(), lots: p.lots, acik: true);
    _canliKendi = kendi;
    _canliOrtaklar = ortaklar;
    _canliDefter = sahipLotlari;
    _canliOnbellek = sonuc;
    return sonuc;
  }

  ({Asset asset, List<Asset> lots, bool acik})? _canliOnbellek;

  /// Elde tutma satırının hesabı (`eldeTutma`) — build'de değil: aynı lot
  /// listesi ve aynı değerle bir kez koşar (`_eldeTutma`, ozet.dart).
  ({List<Asset> lots, double deger, EldeTutma? sonuc})? _eldeTutmaOnbellek;

  /// Para piyasası fonunun "günde ortalama ~₺X" hesabı (`gunlukOrtalamaGetiri`)
  /// — build'de değil: aynı seriler, değer ve fiyatla bir kez koşar
  /// (`_gunlukGetiri`, ozet.dart).
  ({List<Map<int, double>?> seriler, double deger, double birim, double? sonuc})?
      _gunlukGetiriOnbellek;
  List<Asset>? _canliKendi;

  /// Sahibin (çoklu portföyde o portföyün) BÜTÜN ürünlerdeki ham defteri —
  /// `_canli`'nin süzdüğü liste. "Portföyündeki payı"nın paydası buradan
  /// (`_portfoyPayi`, ozet.dart): pozisyonla aynı kapsam, ayrı süzgeç yok.
  List<Asset>? _canliDefter;

  /// "Portföyündeki payı" hesabının son girdisi ve sonucu — aynı defter ve
  /// aynı fiyat durumuyla her karede yeniden hesaplanmasın.
  ({List<Asset> defter, PortfolioState pState, double deger, double? pay})?
      _portfoyPayiOnbellek;
  Map<String, List<Asset>>? _canliOrtaklar;

  /// Ortak nabzın dinleyicisini kaldıran işlev (bkz. [_nabizGeldi]).
  VoidCallback? _nabziBirak;

  /// Ortak nabız — ana sayfa Bugün kartı ve Performans ile AYNI tick.
  ///
  /// Bu ekran nabzı hiç dinlemiyordu: GÜNLÜK seri açılışta bir kez
  /// çekiliyor ve öyle kalıyordu. Nabız fiyat turunu dinleyicilerden ÖNCE
  /// bitirir (`TazelikNabzi.fiyatTuruBagla`), yani seri burada o turun
  /// fiyatıyla çekilir — diğer yüzeylerle aynı anın verisi.
  ///
  /// Sessiz tazeleme: yeni seri gelene kadar eskisi çizili kalır ve
  /// future ancak sonuç ELDEYKEN değiştirilir (`SynchronousFuture`);
  /// aksi halde her 30 sn'de yükleme çubuğu yanıp sönerdi. Başarısız ya
  /// da boş çekim eldekini EZMEZ.
  Future<void> _nabizGeldi() async {
    if (!mounted || !_gunIciMi) return;
    final Map<int, double> seri;
    final yukleme = _loadHistory(0);
    final sira = _yuklemeSirasi;
    try {
      seri = await yukleme;
    } catch (_) {
      return; // eldeki seri kalır; ağ hatası bir sonraki nabızda denenir
    }
    if (!mounted || sira != _yuklemeSirasi || !_gunIciMi) return;
    if (seri.length < 2) return;
    // Blok gövde: ok fonksiyonu atamanın değerini (Future) döndürür ve
    // setState bunu "async geri çağrı" sayıp hata verir.
    _guncelle(() {
      _historyFuture = SynchronousFuture(seri);
    });
  }

  @override
  void dispose() {
    _imlec.dispose();
    _imlecNotu.dispose();
    _baslikCubukta.dispose();
    _ozelGorunum.dispose();
    _ohlcYukleyici.kapat();
    _nabziBirak?.call();
    _scrollController.dispose();
    super.dispose();
  }

  /// Karşılaştırma varlığının serisi — periyoda göre doğru yoldan.
  ///
  /// Gün içi (`days == 0`) eskiden KAPALIYDI: seri `getPortfolioHistory`
  /// ile çekiliyordu ve o çağrı 0 günlük bir pencere isterdi. Şimdi ana
  /// varlıkla AYNI servisten (`...HourlyBreakdown`) gelir; iki seri de 5
  /// dakikalık ızgarada, ikisi de kendi ilk noktasına göre yüzdeye
  /// normalize edilir — yani gün içi karşılaştırma "açılıştan bu yana %
  /// değişim"dir. Slotları örtüşmeyen çiftlerde (BIST 10-18 ile 7/24 döviz)
  /// her seri kendi açılışından başlar; bu, diğer periyotlarda da geçerli
  /// olan sözleşmenin aynısı (her seri kendi ilk noktasına göre).
  ///
  /// Tek tuzak: piyasa kapalıyken iki varlığın ÇİZİLEN GÜNÜ farklı olabilir
  /// (hisse Cuma seansını, döviz bugünü döndürür). Eksen ana varlığın
  /// gününe kurulu; başka güne ait noktalar ya `x < 0` ile atlanır ya da
  /// sağa taşardı. O durumda seri BOŞ döner ve kullanıcıya söylenir —
  /// yanlış güne ait bir çizgi çizmekten iyidir.
  ///
  /// **Karşılaştırma da BİRİM seridir** (2026-09-23). Portföyden seçilen
  /// varlık eskiden olduğu gibi (birleşik pozisyon) çekiliyordu: dönem
  /// içinde alınmışsa çizgisi alım anında başlıyor ya da sıçrıyordu —
  /// yüzde normalizasyonu miktar değişimini fiyat hareketi gibi okuyordu.
  /// Ana seriyle aynı motor ve pencereden gelir ki iki çizgi aynı soruyu
  /// ("ürün ne yaptı") yanıtlasın.
  Future<Map<int, double>> _karsilastirmaSerisi(Asset asset, int days) async {
    final birim = FiyatKaynagi.birimVarlik(asset);
    if (days != 0) {
      return (await _donemSerisi([birim], days)).total;
    }
    // Ana serinin future'ı ŞİMDİ yakalanır: `_selectPeriod` ikisini aynı
    // `setState` içinde başlatıyor ve alan sonra değişebilir.
    final anaSeri = _historyFuture;
    final b = await _donemSerisi([birim], 0);
    // `_gunIciBaslangic` ANA seri çözülünce yazılıyor. Karşılaştırma önce
    // dönerse alan ya boş (ilk seçim) ya da önceki seansın günü olur —
    // ikisinde de kapı yanlış karar verir ve başka güne ait noktalar
    // eksene sızar. Bu yüzden önce ana seri beklenir.
    try {
      await anaSeri;
    } catch (_) {
      // Ana seri düştüyse karşılaştırmayı da çizmeyiz: eksen zaten yok.
      return const <int, double>{};
    }
    {
      final anaGun = _gunIciBaslangic;
      if (anaGun != null && b.seansGunu != null && b.seansGunu != anaGun) {
        if (mounted) {
          sandikSnack(
            context,
            '${asset.ticker} için gün içi verisi farklı bir seans gününe ait; '
            'karşılaştırma bu sekmede çizilemedi.',
            kind: SandikSnackKind.warning,
          );
        }
        return const <int, double>{};
      }
    }
    return b.total;
  }

  /// Seçili sekme gün içi mi?
  bool get _gunIciMi => _periods[_selectedPeriodIdx].days == 0;

  /// Bir sahibin lot'ları arasından BU ekranın varlığına karşılık gelen
  /// pozisyonu döndürür — yoksa `null`.
  ///
  /// **Neden `firstWhere` değil.** Burada eskiden `assets.where(...).first`
  /// vardı ve sahibin YALNIZCA İLK lot'unu alıyordu. Kendi tarafımızda
  /// `widget.asset` `aggregatePositions`'tan gelen bir pozisyon temsilcisidir
  /// (ağırlıklı ortalama maliyet, toplam miktar); ortak tarafında ise tek bir
  /// lot'tu. Aynı değişken, iki farklı anlam → aynı üründe iki farklı
  /// kâr/zarar. Ortak birden çok kez alım yaptıysa oranı yalnızca bir
  /// alımına göre hesaplanıyordu.
  ///
  /// `aggregatePositions` sahip başına AYRI çağrılır: farklı sahiplerin
  /// lot'ları asla tek havuzda toplanmaz (bkz. `aggregatePositionsByOwner`
  /// açıklaması) — aksi halde iki kişinin aynı hissesi tek pozisyonda
  /// birleşir ve toplam değer tek kişinin fiyatıyla hesaplanırdı.
  Position? _positionOf(List<Asset> ownerLots) {
    final hedef = positionKey(widget.asset);
    for (final p in aggregatePositions(ownerLots)) {
      if (p.key == hedef) return p;
    }
    return null;
  }

  /// `setState` sarmalayıcısı — part dosyalarındaki extension'lar için.
  ///
  /// Ekran 3.800 satırdı; sinyal widget'ları, şeritler, karşılaştırma seçici
  /// ve eylemler `asset_detail/` altındaki part dosyalarına bölündü (aynı
  /// kütüphane, private erişim aynen). `setState` `@protected` olduğu için
  /// extension içinden çağrılamaz; bu ince sarmalayıcı tek geçiş noktasıdır.
  void _guncelle(VoidCallback fn) => setState(fn);

  /// EMA ısınma serisi (dönem öncesi çubuklar) ve hangi dönem için istendiği
  /// — `asset_detail/grafik_katmanlari.dart`.
  ({int gun, Map<int, double> seri})? _emaOnSeri;
  int? _emaOnSeriGun;

  /// Mumun GÜNLÜK seri kaynağı (grafik haftalık çizerken) — aynı dosya.
  ({int gun, Map<int, double> seri})? _mumSerisi;
  int? _mumSerisiGun;

  /// Kendi göstergeni yaz — `asset_detail/ozel_gostergeler.dart`. Alt
  /// panellerin X penceresi (ana grafikle aynı), son bildirilen odak ve
  /// düzenleyici önizlemesine giden son çubuklar.
  final _ozelGorunum = ValueNotifier<({double min, double max})?>(null);

  /// Ana grafiğin seans sıkıştırması (yoksa null) — alt paneller aynı
  /// eşlemeyle hizalanır. Build'de grafikle birlikte kurulur.
  SeansSikistirma? _seansSik;
  ({double min, double max})? _ozelOdak;
  BetikVerisi? _ozelVeri;

  /// Göstergelerin gerçek mumları (ısınmalı) ve istek anahtarı — aynı part.
  ({MumAraligi aralik, int basMs, List<OhlcBar> barlar})? _betikOhlc;
  String? _betikOhlcIstenen;
  /// Gerçek çubuklar (mum ve göstergeler, ısınmalı) — varlık sayfası ve
  /// Karşılaştır'la aynı yükleyici (`MumYukleyici`, 2026-10-11).
  late final _ohlcYukleyici = MumYukleyici(
      onDegisti: () {
        if (mounted) setState(() {});
      },
      neden: 'AssetDetail.ohlc');

  @override
  Widget build(BuildContext context) {
    // Baz para birimi BİR KEZ burada okunur: alt widget'lara parametre
    // gider. Yalnızca DEĞER tutarları (PnL, dönem değişimi) çevrilir;
    // grafiğin ekseni/ipucu kote FİYATTIR ve ₺ kalır. "Bakiyeyi gizle"
    // açıksa bu DEĞER tutarları maskelenir (`gosterimBazParaProvider`,
    // bulgu #3); fiyat bakiye değildir, açık kalır.
    final baz = ref.watch(gosterimBazParaProvider);
    // Ortak dönem başka yüzeyde (üstte açılan Karşılaştır ya da varlık
    // sayfası) değişirse bu ekran da geçer.
    ref.listen<SummaryPeriod>(seciliDonemProvider, (_, yeni) {
      final idx = _ortakDonemIdx(yeni);
      if (idx != _selectedPeriodIdx) _selectPeriod(idx);
    });
    final endDate = DateTime.now();
    final period = _periods[_selectedPeriodIdx];
    final isIntraday = period.days == 0;
    // GÜNLÜK sekmesinde X'in sıfırı ÇİZİLEN GÜNÜN 00:00'ıdır.
    //
    // İki karar da bilinçli:
    //   · 00:00: kullanıcı isteği — "GÜNLÜK seçildiğinde 00:00'dan
    //     başlayarak gözükmeli" (2026-09-10). Ekseni ilk fiyat noktasında
    //     başlatmak, sabah 09:00'da bakınca başka, öğlen bakınca başka bir
    //     zaman ölçeği gösterirdi.
    //     2026-10-30 (yasin, karar kartı "Seanstan başlasın"): HİSSEDE
    //     görünür pencere önceki kapanış noktasından başlar; gece veri yok,
    //     sol yarı boş kalıyordu. Diğer türler 00:00'da kalır. Pencere
    //     `gunIciEksenBasiDk` ile aşağıda (focusMin) kurulur; X'in sıfırı
    //     yine 00:00.
    //   · Çizilen gün bugün OLMAYABİLİR: piyasa kapalıyken servis son
    //     seansı döndürür (`seansGunu`). Ekseni `now`'a kurmak hafta sonu
    //     Cuma seansını grafiğin dışına atardı.
    //   · Diğer dönemler Performans ekranıyla AYNI pencerede başlar
    //     (takvim + gün başı, bkz. `_donemBaslangici`).
    final startDate = isIntraday
        ? (_gunIciBaslangic ??
            dayKey(endDate))
        : _donemBaslangici(period.days, endDate);
    // Kesirli gün — saatlik veride son X gün sınırında değil, gerçek
    // anlarında olmalı. Yoksa nokta grafiğin ortasında yalnız kalır.
    final maxX = isIntraday
        ? 1.0
        : endDate.difference(startDate).inMinutes / (60.0 * 24.0);

    // Logic moved inside FutureBuilder

    // Ortak lot'ları değişince ekran yeniden kurulsun: ortağın varlığı
    // açıksa `_canli` onları `ref.read` ile okur, tetikleyici bu izlemedir.
    //
    // Ölü kod temizliği (Sadeleştirme 2, madde 11, 2026-10-04): burada bir
    // de "Ben / ortak / Tümü" sekmesi (`OrtakSecici`, `_view`) ve üst
    // çubukta "Sil" menüsü vardı; ikisi de `!showBackButton` koşuluyla
    // çiziliyordu ama ekranı açan HER yol (Ana, Portföy, `pozisyonuAc`,
    // bildirim) `showBackButton: true` verir — hiç görünmüyorlardı. Silme
    // Portföy kartının kaydırmasında; ortak görünümü Portföy'ün kendi
    // seçicisinde.
    ref.watch(allPartnerAssetsProvider);
    final pState = ref.watch(portfolioProvider).valueOrNull;
    // Mevduat dönemi eklenince seri yeniden üretilir (bkz.
    // `_sozlesmeSerileriniTazele`). Varlık sayfa ömrü boyunca değişmez,
    // dinleyici koşulu sabittir.
    final sozlesmeId = widget.asset.sozlesmeId;
    if (sozlesmeId != null && widget.asset.type == AssetType.mevduat) {
      ref.listen(sozlesmeProvider, (onceki, sonraki) {
        final a = onceki?.valueOrNull?.donemleri(sozlesmeId).length;
        final b = sonraki.valueOrNull?.donemleri(sozlesmeId).length;
        if (a != null && b != null && a != b) _sozlesmeSerileriniTazele();
      });
    }

    final currentUserId = ref.watch(authProvider).valueOrNull?.id;
    final isOwnAsset = currentUserId != null && widget.asset.userId == currentUserId;
    final pnl = _pnlOzeti(pState);
    // Katmanlı düzen (S4, `varlik_detay_katmanli`): grafiğin altı
    // `asset_detail/katmanlar.dart`'ta. Kapalıyken aşağıdaki eski yığın
    // birebir.
    final katmanli = RemoteConfigService.instance.varlikDetayKatmanli;

    return Scaffold(
      backgroundColor: context.c.background,
      appBar: SandikAppBar(
        // Başlık gövdede (kısa etiket + ad · tür, varlık sayfasıyla aynı);
        // gövde başlığı görünürken üst çubukta ikinci kez YAZILMAZ.
        // Ar-Ge 11 Kas 19:04 #1: başlık bloğu kaydırılıp çubuğun altına
        // girince çubukta kısa etiket + canlı fiyat soluklaşarak belirir
        // (iOS büyük başlık kalıbı; Borsa, Midas aynı). Sayfa uzun — grafik,
        // pozisyon, analiz — ve aşağıda "hangi varlık, fiyat ne" kayboluyordu.
        // Aynı anda iki yerde görünmez: biri girerken öteki çubuğun altında.
        titleWidget: _cubukBasligi(pnl, baz),
        transparent: true,
        showBack: widget.showBackButton,
        actions: [
          TakipYildizi(kimlik: _kimlik),
          // Fiyat alarmı BURADAN kurulur (2026-09-14): alarm varlığa aittir,
          // Ayarlar'daki liste yalnızca gösterir. Sembolü olmayan (manuel
          // fiyatlı) varlıkta zil yok — sunucu fiyatını izleyemez.
          //
          // Tek giriş noktası burası (2026-09-18): sinyal kartının altındaki
          // "Alarm kur" butonu kaldırıldı, aynı eylem iki yerde duruyordu.
          // Zil DURUM taşır: aktif alarm varsa dolu ikon + amber — kullanıcı
          // ekrana girer girmez "bu varlıkta alarmım var" der. Dört alarm
          // türüne bakar (`sembolAlarmlariProvider`, Ar-Ge 29 Eki 20:45 #0):
          // yalnız yüzde alarmı kuranın şeridi çipi gösterirken zil boştu.
          //
          // Saatli bildirim (0188, Premium): özellik bu kullanıcıda
          // görünürse zil doğrudan alarm sayfasını değil iki satırlık
          // açılır menüyü açar (HIG pull-down menü; "⋯" ile aynı bileşen).
          // Gizliyken (tablo yok, paywall kapalı ve admin değil) zil birebir
          // eskisi: tek dokunuş alarm sayfası.
          if (_alarmSembolu != null)
            Builder(builder: (zil) {
              void alarmKur() => alarmKurAkisi(
                    context,
                    ref,
                    // Maliyet çipleri yalnız KENDİ açık pozisyonunda: ortağın
                    // maliyeti bu kullanıcının alarm sorusu değildir.
                    sabit: _alarmAdayi(kendi: isOwnAsset),
                  );
              final saatli = ref.watch(saatliBildirimDurumuProvider);
              return IconButton(
                key: const ValueKey('varlikZil'),
                tooltip: context.l10n.setPriceAlert,
                icon: ref.watch(sembolAlarmlariProvider(_alarmSembolu!)).aktif >
                        0
                    ? Icon(Icons.notifications_active_rounded,
                        color: context.c.amberText)
                    : Icon(Icons.add_alert_outlined, color: context.c.text90),
                onPressed: saatli == OzellikDurumu.gizli
                    ? alarmKur
                    : () => showSandikAcilirMenu(zil, eylemler: [
                          SandikBaglamEylemi(
                            anahtar: const ValueKey('zilFiyatAlarmi'),
                            etiket: context.l10n.setPriceAlert,
                            ikon: Icons.add_alert_outlined,
                            onSec: alarmKur,
                          ),
                          SandikBaglamEylemi(
                            anahtar: const ValueKey('zilSaatli'),
                            etiket: context.l10n.saatliTekil,
                            ikon: Icons.schedule_rounded,
                            altMetin: saatli == OzellikDurumu.kilitli
                                ? context.l10n.saatliKilitSatiri
                                : null,
                            onSec: () => saatliBildirimAkisi(context, ref,
                                sembol: _alarmSembolu, ad: widget.asset.name),
                          ),
                        ]),
              );
            }),
          // "Varlığı güncelle" (`varlik_guncelle.dart`): kaydırmadaki
          // eylemle aynı akış, aynı kurallar — yalnız KENDİ açık
          // pozisyonunda (işlem çubuğuyla aynı kapı) ve güncellenebilir
          // türde. Kilitliyken kilit ikonu, dokunuş paywall'a gider.
          if (_guncelleDugmesi(isOwnAsset) case final d?) d,
          // "⋯" (bedelli artırım, Ar-Ge 2026-11-07): yalnız KENDİ açık BIST
          // hissesi; kapı `_digerIslemlerDugmesi`.
          if (_digerIslemlerDugmesi(isOwnAsset) case final d?) d,
        ],
      ),
      bottomNavigationBar: _islemCubugu(isOwnAsset),
      // Yüzen kapsül (bayrak `goz_alici`): gövde kapsülün altından akar;
      // Scaffold gövdeye kapsül boyunu alt pay olarak verir, içerik sonuna
      // o kadar boşluk eklenir (son satır kapsülün altında kalmaz).
      extendBody: SandikCam.acik,
      body: Builder(builder: (govdeBaglami) {
        // Scaffold'un verdiği alt pay (kapsül + ana çubuk); kapalıyken 0,
        // SafeArea eskisi gibi tüketir.
        final kapsulPayi =
            SandikCam.acik ? MediaQuery.paddingOf(govdeBaglami).bottom : 0.0;
        return SafeArea(
        bottom: !SandikCam.acik,
        child: SandikYenile(
      color: context.c.amberText,
      onRefresh: () => ref.read(portfolioProvider.notifier).refreshPrices(force: true),
      // Boy değişince (Dynamic Type, iskelet → içerik, döndürme) kaydırma
      // olmadan da yeniden ölç: başlık bloğunun yeri kaymış olabilir.
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) {
          _baslikEsiginiDenetle();
          return false;
        },
        child: SingleChildScrollView(
      key: _kaydirmaAnahtari,
      physics: const AlwaysScrollableScrollPhysics(),
          controller: _scrollController,
          // iPad'de okunabilir sütun (Ar-Ge 2026-11-07 #3): kaydırma alanı
          // kenara uzanır, içerik en fazla 720 pt; iPhone'da boşluk 0.
          child: SandikIcerikSutunu(child: Padding(
            padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context), 12,
                SandikSpace.screenH(context), 24 + kapsulPayi),
            child: Column(
              children: [
                // Başlık + güncel fiyat + pozisyon satırı (A tasarımı).
                Align(
                    key: _baslikAnahtari,
                    alignment: Alignment.centerLeft,
                    child: _kopyalanir(pnl, _baslik())),
                const SizedBox(height: SandikSpace.md),
                // Alarmdan gelişte "Alarmın çaldı" bandı — grafik ve
                // özetten önce, açılış kapısının DIŞINDA: sayfanın neden
                // açıldığı içerik yüklenmeden söylenir. Alt boşluğunu
                // kendi taşır; yoksa yer kaplamaz.
                if (_alarmCaldiBandi(isOwnAsset) case final bant?) bant,
                // Başlık yerelden gelir, hemen yazılır; geri kalan her şey
                // açılış kapısı açılınca BİRLİKTE (bkz. `_acildi`).
                // İskelet → ekran çapraz solar, boy farkı akar (2026-10-14): kapı açılınca içerik tek karede
                // geliyordu, hızlı ağda "keskin" okundu.
                SandikYuklemeGecisi(
                  yukleniyor: !_acildi,
                  iskelet: const VarlikIskeleti(),
                  // Gövde girintisi bilerek eski düzeyde: 1400 satırı
                  // yeniden girintilemek paralel dallarla çakışır.
                  icerik: (context) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _kopyalanir(pnl, _fiyatBlogu(pnl, baz)),
                ),
                const SizedBox(height: SandikSpace.md),
                // Sinyal özeti fiyatın hemen altında — dokununca aşağıdaki
                // panele kaydırır (kullanıcı: "işlevi güzel").
                //
                // Şerit ÖNCE canlı göstergeleri okur, kayıtlı bildirimi
                // beklemez. İlk sürümde yalnızca `signal_notifications`
                // satırı varsa çiziliyordu; o satır ancak bir sinyal güven
                // eşiğini geçtiğinde VE öncekinden farklı olduğunda yazılır,
                // yani çoğu varlıkta çoğu zaman hiç yoktu ve sinyal bilgisi
                // pratikte yalnızca sayfanın dibindeki panelde kalıyordu
                // (kullanıcı bildirimi 2026-09-10: "sinyaller varlık
                // performansta gözükmeli").
                //
                // Kayıtlı bildirim varsa şeridin ikinci satırında durur —
                // "şu an ne diyor" ile "bana ne bildirilmişti" farklı
                // sorulardır.
                // Sinyal kartı ve aşağıdaki gösterge paneli Başlangıç
                // seviyesinde GİZLİ (`seviyeGorunurlugu`): AL/SAT göstergesi
                // yorumlanmadan okunduğunda yanıltıcıdır. Varsayılan Orta.
                // Katmanlı düzende kart "Analiz" bölümüne, gösterge
                // panelinin yanına taşınır (`_analizKatmanlari`).
                if (_sinyalYuzeyleri && !katmanli)
                  AssetSignalCard(
                    asset: widget.asset,
                    onTap: _sinyalPaneline,
                  ),
                // Kurulu alarmlar (boşken hiç çizilmez; alt boşluğunu kendi
                // taşır — bkz. AlarmSeridi).
                if (_alarmSembolu != null)
                  AlarmSeridi(
                    sembol: _alarmSembolu!,
                    ad: widget.asset.name,
                    guncelFiyat: _canli.asset.currentPrice,
                    yil52: _alarmYil52,
                  ),
                const SizedBox(height: SandikSpace.sm),
                FutureBuilder<Map<int, double>>(
                  future: _historyFuture,
                  builder: (context, snapshot) {
                    // İskelet → grafik çapraz solar, boy farkı akar (2026-10-14). Dal, gövdenin anahtarından
                    // okunur: koşul (bayat seriye düşüş dahil) tek yerde kalır.
                    final govde = ((BuildContext context,
                        AsyncSnapshot<Map<int, double>> snapshot) {
                    final waiting =
                        snapshot.connectionState == ConnectionState.waiting;
                    // Periyot değişiminde eski seriye düş — böylece bu
                    // FutureBuilder'ın altındaki compare/MA20/LOG kontrolleri
                    // ve özet şeritleri ağaçta kalır. Hiç veri yoksa (ilk
                    // açılış) yalnızca grafik alanı spinner gösterir.
                    // Bayat seri ÖNCEKİ periyoda ait. Yeni periyot daha darsa
                    // aralık dışı noktalar negatif X'e düşüp ekseni kaydırırdı
                    // — bu yüzden seçili pencereye kırpılır.
                    Map<int, double>? fallback;
                    if (snapshot.data == null && _lastHistory != null) {
                      final fromMs = startDate.millisecondsSinceEpoch;
                      final toMs = endDate.millisecondsSinceEpoch;
                      final clipped = <int, double>{
                        for (final e in _lastHistory!.entries)
                          if (e.key >= fromMs && e.key <= toMs) e.key: e.value,
                      };
                      if (clipped.length >= 2) fallback = clipped;
                    }
                    final hamData = snapshot.data ?? fallback;
                    final isStale = snapshot.data == null && hamData != null;
                    // Mevduat: çizgi BİRİM değer değil, mevduattaki TOPLAM
                    // tutar (kullanıcı isteği 2026-10-26; gerekçe
                    // `MevduatHesabi.tutarSerisi`). Karşılaştırmada birim
                    // seri kalır — % kıyası ürünün hareketidir, para
                    // ekleme/çekme onu oynatmamalı. Dönem değişimi satırı
                    // ve çipler `_donemSerileri`'nden (birim) okumaya devam
                    // eder: yüzde sözleşmeden, tutar piyasa etkisinden.
                    final mevduatTutari =
                        widget.asset.type == AssetType.mevduat &&
                            _compareAsset == null;
                    final data = hamData != null && mevduatTutari
                        ? _mevduatTutarSerisi(hamData)
                        : hamData;
                    // Taze çekim düştü, seri eski kopyadan: net çizilir,
                    // altında ne zaman ölçüldüğü yazılır.
                    final eskiSeri = _eskiSeri;
                    final sonGuncelleme = !isStale &&
                            eskiSeri != null &&
                            !eskiSeri.yolda &&
                            eskiSeri.days ==
                                _periods[_selectedPeriodIdx].days
                        ? eskiSeri.zaman
                        : null;
                    // BOŞ seri de "veri yok" demektir.
                    //
                    // `getPortfolioHistoryHourlyBreakdown` başarısız
                    // çekimde `null` değil BOŞ MAP döndürüyor. `data == null`
                    // kontrolü bunu yakalamıyordu: ekran "veri var" sanıp
                    // eksenleri ve "AÇILIŞ" etiketini çiziyor, ama çizgi
                    // olmuyordu. Kullanıcı bunu hata sanıyordu — oysa
                    // çekim hâlâ sürüyordu (bildirim 2026-09-13).
                    //
                    // İki nokta altı: `fl_chart` çizgi çizemez, eksen
                    // tek başına yanıltıcıdır.
                    if (data == null || data.length < 2) {
                      // Çekim SÜRÜYORSA spinner; BİTTİ ve hâlâ boşsa
                      // dürüst bir mesaj. Sonsuz spinner, veri hiç
                      // gelmeyecekken bile "birazdan gelir" der.
                      return SizedBox(
                        key: _grafikYokAnahtari,
                        height: GrafikStili.kartYuksekligi,
                        child: waiting
                            ? const SandikSkeletonChart(
                                height: GrafikStili.kartYuksekligi)
                            : Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(SandikSpace.lg),
                                  child: Text(
                                    context.l10n.priceHistoryFailed,
                                    textAlign: TextAlign.center,
                                    style: context.t.bodyMedium
                                        ?.copyWith(color: context.c.text58),
                                  ),
                                ),
                              ),
                      );
                    }

                    final historyMap = data;

                    // ── PnL: KART İLE BİREBİR AYNI FORMÜL ───────────────────
                    // Grafiğin son noktasını da bu canlı değerle sabitliyoruz
                    // (aşağıdaki `currentUnitPriceOverride`) — böylece grafik
                    // bitiş noktası ve chip her zaman aynı sayıyı gösterir.
                    // Canlı görünüm — `_pnlOzeti` (asset_detail/ozet.dart):
                    // başlıktaki satır, PnL şeridi ve uç rengi aynı sayılar.
                    final currentUnitTRY = pnl.currentUnitTRY;

                    // Compare mode devrede mi? Öncelikli — log-scale ile
                    // aynı anda anlamlı değil (biri % biri log), compare
                    // aktifken log ignore edilir.
                    final compareOn = _compareAsset != null;
                    final logOnPref = ref.watch(chartLogScaleProvider);
                    // Araçlar gizliyse (sade Başlangıç) önceden açılmış
                    // MA20/LOG kapatılamaz hâlde kalmasın: etkisiz sayılır.
                    final araclar =
                        ref.watch(seviyeGorunurlukProvider).grafikAraclari;
                    final logOn = compareOn || !araclar ? false : logOnPref;
                    // Göz alıcılık (bayrak `goz_alici`): büyük fiyat imleci
                    // izler. Karşılaştırmada YOK — çizgi % ölçeğinde, başlık
                    // ise birim fiyat; % değeri fiyat yerine yazılırsa
                    // "₺" başlığında "+%12" okunurdu. Mevduatta başlık
                    // pozisyon değeridir; 2026-10-26'dan beri seri de
                    // (`mevduatTutari`), imleç o tarihteki toplamı yazar.
                    final imlecAcik =
                        RemoteConfigService.instance.gozAlici && !compareOn;

                    // Sağ uç başlıkla aynı sayı: birimde canlı birim fiyat,
                    // mevduat tutarında canlı pozisyon değeri.
                    final rawSegments = _convertHistoryToSegments(
                        historyMap, startDate, endDate,
                        currentUnitPriceOverride: mevduatTutari
                            ? pnl.currentValueTRY
                            : currentUnitTRY);

                    // Normalize base: aktif segmentin ilk noktası. Bunun
                    // altında ana varlığın Y'leri (y / base) * 100 → % olur.
                    final rawActiveForBase = rawSegments.firstWhere(
                      (s) => !s.piyasaKapali && s.spots.isNotEmpty,
                      orElse: () => TransactionSegment(
                        spots: const [],
                        lineColor: context.c.amberText,
                        areaGradientStart: Colors.transparent,
                        areaGradientEnd: Colors.transparent,
                        thickness: 3.5,
                      ),
                    );
                    final normBase = rawActiveForBase.spots.isNotEmpty
                        ? rawActiveForBase.spots.first.y
                        : 1.0;

                    // Y ekseni transform: compare → % normalize; log → log10;
                    // default → identity. `fromY` label/tooltip'te ters
                    // çeviren fonksiyon (compare'de gösterim değişik: "+%12.4"
                    // formatı için ayrıca handle edilir).
                    double toY(double y) {
                      if (compareOn) return (y / (normBase.abs() < 1e-9 ? 1 : normBase)) * 100.0;
                      if (logOn) return log10Fiyat(y);
                      return y;
                    }
                    double fromY(double v) {
                      if (compareOn) return v; // % zaten, ters çevirme yok
                      if (logOn) return math.pow(10, v).toDouble();
                      return v;
                    }

                    final segments = (compareOn || logOn)
                        ? rawSegments
                            .map((s) => TransactionSegment(
                                  spots: s.spots
                                      .map((sp) =>
                                          FlSpot(sp.x, toY(sp.y)))
                                      .toList(),
                                  lineColor: s.lineColor,
                                  areaGradientStart: s.areaGradientStart,
                                  areaGradientEnd: s.areaGradientEnd,
                                  thickness: s.thickness,
                                  piyasaKapali: s.piyasaKapali,
                                ))
                            .toList()
                        : rawSegments;

                    // Aktif segmenti bul (kesikli olmayan, yani alım sonrası)
                    final activeSeg = segments.firstWhere(
                      (s) => !s.piyasaKapali && s.spots.isNotEmpty,
                      orElse: () => TransactionSegment(
                        spots: const [],
                        lineColor: context.c.amberText,
                        areaGradientStart: Colors.transparent,
                        areaGradientEnd: Colors.transparent,
                        thickness: 3.5,
                      ),
                    );
                    final anchorSpot =
                        activeSeg.spots.isNotEmpty ? activeSeg.spots.first : null;
                    final lastSpot =
                        activeSeg.spots.isNotEmpty ? activeSeg.spots.last : null;

                    // Compare mode: ikinci varlığın history'sini alt bir
                    // FutureBuilder ile fetch ediyoruz. Veri hazır olunca
                    // ilk noktası 100 kabul edilip (val/first)*100 normalize.

                    // MA20 overlay: aktif segmentin fiyat serisi üzerinden
                    // hesaplanır. İlk 19 nokta NaN olur (yetersiz veri) →
                    // atlanır. Kullanıcı chip ile açıp kapatır.
                    final ma20On = araclar && ref.watch(chartMA20Provider);
                    // EMA50 / EMA200 ve mum — ücretsiz katmanlar
                    // (`asset_detail/grafik_katmanlari.dart`). Görünmüyorsa
                    // (paywall kapalı, admin değil) hiçbiri çizilmez; eski
                    // grafik birebir. Kendi göstergeni yaz ayrıca kilitli
                    // (`_acikOzelGostergeler`).
                    // Karşılaştırmada mum yok (çizgi % ölçeğinde, iki seri
                    // aynı eksende kıyaslanır); EMA da yok — ikinci serinin
                    // ortalaması çizilmediği için yalnız birine ait olurdu.
                    final katmanAcik = araclar && _katmanlarGorunur;
                    final mumOn = katmanAcik &&
                        !compareOn &&
                        ref.watch(chartCandleProvider);
                    final ema50On = katmanAcik &&
                        !compareOn &&
                        ref.watch(chartEma50Provider);
                    final ema200On = katmanAcik &&
                        !compareOn &&
                        ref.watch(chartEma200Provider);
                    final hamAktif = rawSegments
                        .firstWhere(
                          (s) => !s.piyasaKapali && s.spots.isNotEmpty,
                          orElse: () => rawActiveForBase,
                        )
                        .spots;
                    final seciliGun = _periods[_selectedPeriodIdx].days;
                    // Kendi göstergeni yaz: EMA ile aynı seri ve ısınma.
                    final ozelAcik = katmanAcik && !compareOn
                        ? _acikOzelGostergeler
                        : const <OzelGosterge>[];
                    if (mumOn) _mumSerisiniIste(seciliGun);
                    // Sıklık ve gerçek çubuklar (2026-10-11): mum YA DA bir
                    // ortalama açıkken seçili sıklığın çubukları ısınmayla
                    // istenir; MA20/EMA o çubuklardan hesaplanır (TradingView;
                    // gerekçe `cubukOrtalamasi`). Varlık sayfası ve
                    // Karşılaştır'la aynı kural (`aralikGerekli`). Çubuk
                    // yoksa (kaynak yok, sıklık yok, boş yanıt) eski yol:
                    // çizginin noktaları + dönem öncesi seri.
                    final cubukGerekli = katmanAcik &&
                        !compareOn &&
                        aralikGerekli(
                          mum: mumOn,
                          ma20: ma20On,
                          ema50: ema50On,
                          ema200: ema200On,
                          ozel: ozelAcik.isNotEmpty,
                        );
                    final mumAr = cubukGerekli
                        ? _mumAraligi(isIntraday, startDate, endDate)
                        : null;
                    final ohlcAr = mumAr?.aralik;
                    final ohlcBarlar = ohlcAr == null
                        ? null
                        : _ohlcBarlari(ohlcAr, isIntraday, startDate,
                            endDate, currentUnitTRY);
                    // Gerçek mum pencereyi örtmüyorsa (altın: COMEX tatilde
                    // birkaç saatlik) çizgiden türetilen mum çizilir,
                    // `gunIciMumEksikMi`.
                    final mumEksik = ohlcAr != null &&
                        ohlcBarlar != null &&
                        isIntraday &&
                        gunIciMumEksikMi(
                            _canli.asset,
                            ohlcAr,
                            endDate.difference(startDate).inMinutes.toDouble(),
                            ohlcBarlar,
                            startDate.millisecondsSinceEpoch);
                    final cubuklar =
                        ohlcAr != null && ohlcBarlar != null && !mumEksik
                            ? (aralik: ohlcAr, barlar: ohlcBarlar)
                            : null;
                    // Çubuklar YOLDAYKEN ortalama çizilmez, gelince bir kez
                    // belirir (yoldayken çizgiden çizip sonra çubuğa atlamak
                    // "grafik yeniden çiziliyor" diye okunuyordu).
                    final cubukYolda =
                        cubuklar == null && ohlcAr != null && _ohlcYolda;

                    // MA20 overlay. Katmanları gören hesapta çubuklardan
                    // (yukarıda); görmeyen hesapta BİREBİR eskisi: aktif
                    // segmentin fiyat serisi, ilk 19 nokta NaN → atlanır.
                    List<FlSpot>? ma20Spots;
                    if (ma20On && cubuklar != null && !compareOn) {
                      ma20Spots = _cubukOrtalamasi(cubuklar.barlar,
                          cubuklar.aralik, startDate, toY,
                          periyot: 20, tur: OrtalamaTuru.basit);
                    } else if (ma20On &&
                        !cubukYolda &&
                        activeSeg.spots.length >= 20) {
                      // MA20 her zaman ham fiyat serisinden hesaplanır;
                      // sonra grafiğe koyulurken log domain'e alınır.
                      final rawActive = rawSegments.firstWhere(
                        (s) => !s.piyasaKapali && s.spots.isNotEmpty,
                        orElse: () => TransactionSegment(
                          spots: const [],
                          lineColor: context.c.amberText,
                          areaGradientStart: Colors.transparent,
                          areaGradientEnd: Colors.transparent,
                          thickness: 3.5,
                        ),
                      );
                      final prices =
                          rawActive.spots.map((s) => s.y).toList();
                      final sma = TechnicalAnalysisService.smaSeries(
                          prices, 20);
                      ma20Spots = <FlSpot>[];
                      for (int i = 0; i < sma.length; i++) {
                        if (sma[i].isNaN) continue;
                        ma20Spots
                            .add(FlSpot(rawActive.spots[i].x, toY(sma[i])));
                      }
                    }
                    final mumHam = mumOn
                        ? _mumNoktalari(seciliGun, startDate, endDate,
                                currentUnitTRY) ??
                            hamAktif
                        : hamAktif;
                    // Eksik gerçek mumda da çipteki sıklık korunur: çizgiden
                    // türetilen mum SEÇİLİ aralığın kovasında (çip "4 sa"
                    // derken grafik başka kovada çizilmesin).
                    final ohlcMumlar = !mumOn
                        ? const <Mum>[]
                        : cubuklar != null
                            ? _ohlcMumlari(
                                cubuklar.barlar, cubuklar.aralik, startDate)
                            : mumEksik
                                ? mumlariGrafikUzayinda(mumHam,
                                    baslangicMs: startDate
                                        .millisecondsSinceEpoch
                                        .toDouble(),
                                    birimMs: 24 * 60 * 60 * 1000.0,
                                    kovaMs: ohlcAr.dakika * 60 * 1000.0)
                                : const <Mum>[];
                    final emaCizgileri = !(ema50On || ema200On) || cubukYolda
                        ? const <({List<FlSpot> spots, Color renk})>[]
                        : cubuklar != null
                            ? [
                                for (final (acik, periyot, renk) in [
                                  (ema50On, kEmaKisa, context.c.gain),
                                  (ema200On, kEmaUzun, context.c.loss),
                                ])
                                  if (acik)
                                    (
                                      spots: _cubukOrtalamasi(
                                          cubuklar.barlar,
                                          cubuklar.aralik,
                                          startDate,
                                          toY,
                                          periyot: periyot,
                                          tur: OrtalamaTuru.ustel),
                                      renk: renk,
                                    ),
                              ]
                            : () {
                                _emaOnSeriniIste(seciliGun);
                                return _emaCizgileri(
                                  hamSeri: hamAktif,
                                  onSeri:
                                      _emaOnNoktalari(seciliGun, startDate),
                                  toY: toY,
                                  ema50: ema50On,
                                  ema200: ema200On,
                                );
                              }();
                    if (ozelAcik.isNotEmpty) _emaOnSeriniIste(seciliGun);
                    // Gerçek mum varsa betik onda çalışır (OHLCV); aralık
                    // mum grafiğininki. Gelene kadar kapanış çizgisi.
                    final betikAr = ozelAcik.isEmpty ||
                            !FiyatKaynagi.mumKaynagi(_canli.asset).gercekOhlc
                        ? null
                        : (mumAr ?? _mumAraligi(isIntraday, startDate, endDate))
                            .aralik;
                    final betikMumlari = betikAr == null
                        ? null
                        : _betikMumlari(betikAr, isIntraday, startDate,
                            endDate, currentUnitTRY);
                    if (katmanAcik && !compareOn) {
                      _ozelVeri = betikMumlari != null && betikAr != null
                          ? _betikVerisiMumdan(betikMumlari, betikAr, startDate)
                          : _betikVerisi(hamAktif,
                              _emaOnNoktalari(seciliGun, startDate), startDate);
                    }
                    final ozelVeri = _ozelVeri;
                    final ozelSonuclar = ozelVeri == null
                        ? const <_OzelSonuc>[]
                        : _ozelGostergeleriCalistir(ozelAcik, ozelVeri);
                    final anchorY = anchorSpot?.y ?? 0.0;
                    // Kurulu fiyat alarmları — `asset_detail/alarm_cizgileri.dart`
                    // (LOG/Karşılaştır'da boş).
                    final alarmAdaylari = _grafikAlarmAdaylari(
                        compareOn: compareOn, logOn: logOn);
                    // Ortalama maliyet — `asset_detail/alarm_cizgileri.dart`
                    // (yalnız kendi açık TL pozisyonu; LOG/Karşılaştır'da yok).
                    final grafikMaliyeti = _grafikMaliyeti(
                        isOwnAsset: isOwnAsset,
                        compareOn: compareOn,
                        logOn: logOn);
                    // Fiyatın maliyeti kestiği günler (imleç titreşimi +
                    // kısa satır). Mevduatta seri pozisyon TUTARI, maliyet
                    // birim fiyat → ölçek farklı, kesişim anlamsız.
                    final maliyetKesisim = imlecAcik && !mevduatTutari
                        ? maliyetKesisimleri(activeSeg.spots,
                            maliyet: grafikMaliyeti, acik: _canli.acik)
                        : const <double, MaliyetKesisimi>{};

                    // İşlem işaretleri — GERÇEK işlem anında, ÇİZGİNİN
                    // ÜZERİNDE; gerçek işlem fiyatı crosshair'da yazılır
                    // (gerekçe ve karar geçmişi `islemIsaretleri`).
                    final activeLots = _canli.lots;
                    final primarySpots = segments
                        .firstWhere((s) => !s.piyasaKapali && s.spots.isNotEmpty,
                            orElse: () => TransactionSegment(
                                  spots: const [],
                                  lineColor: context.c.amberText,
                                  areaGradientStart: Colors.transparent,
                                  areaGradientEnd: Colors.transparent,
                                  thickness: 3.5,
                                ))
                        .spots;
                    final islemler = primarySpots.isEmpty
                        ? const <IslemIsareti>[]
                        : islemIsaretleri(
                            lotlar: activeLots,
                            eksenBasi: startDate,
                            ilkX: primarySpots.first.x,
                            sonX: primarySpots.last.x,
                          );
                    // Varlık ekranının çizgisi TEK segmenttir
                    // (`_convertHistoryToSegments`, eylemler.dart) ve
                    // işaretler onun X aralığına kırpılır (`ilkX`/`sonX`),
                    // yani değer her zaman vardır. Spot'lar `toY` uzayında.
                    final islemSpots = [
                      for (final t in islemler)
                        FlSpot(t.x, cizgiDegeri(primarySpots, t.x)!),
                    ];

                    // Y sınırlarını görünür X aralığındaki spot'lara göre
                    // hesaplayan closure — zoom sırasında yeniden çağrılır.
                    // Fiyat bandı Performans ile AYNI kuraldan (`gorunurYBandi`,
                    // grafik stili kararı 2026-09-28): eskiden bu ekran bandı
                    // dönem başına ortalayıp %35 pay bırakıyordu; çizgi kartın
                    // ortasında ince bir şeride sıkışıyor ve iki ekran aynı
                    // seriyi farklı ölçekte çiziyordu. Karşılaştırma ve
                    // işlem işaretleri de banda girer (`extraSpots`).
                    // Asgari bant %2: fiyat grafiği (varlık sayfasıyla
                    // aynı); Performans'ın %8'i portföy DEĞERİ içindir ve
                    // tek hissenin haftalık hareketini düzleştirirdi.
                    ({double minY, double maxY, double interval}) computeY(
                        double viewMinX, double viewMaxX,
                        {List<FlSpot>? extraSpots,
                        List<FlSpot> gostergeSpots = const []}) {
                      double minY = double.infinity;
                      double maxY = -double.infinity;
                      double top = 0;
                      int adet = 0;
                      void kat(FlSpot spot) {
                        if (spot.x < viewMinX || spot.x > viewMaxX) return;
                        if (spot.y > maxY) maxY = spot.y;
                        if (spot.y < minY) minY = spot.y;
                        top += spot.y;
                        adet++;
                      }
                      for (final seg in segments) {
                        seg.spots.forEach(kat);
                      }
                      extraSpots?.forEach(kat);
                      if (adet == 0) {
                        final y = anchorY > 0 ? anchorY : 1.0;
                        minY = y;
                        maxY = y;
                        top = y;
                        adet = 1;
                      }
                      // LOG'da oran 0, taban log biriminde
                      // (`fiyatAsgariBantOrani`, TestFlight 2026-10-12).
                      final asgariOran = compareOn
                          ? (isIntraday ? gunIciAsgariBantOrani : 0.0)
                          : fiyatAsgariBantOrani(
                              gunIci: isIntraday, log: logOn);
                      // LOG bandı (log10 biriminde) — eskiden ₺ için olan
                      // 1'lik taban bütün bir onluk demekti; mum ve EMA
                      // düz çizgiye eziliyordu. Şimdilik yalnız Premium
                      // katmanları gören hesapta (paywall_enabled/admin):
                      // ücretsiz LOG kullanıcısının ekranı birebir kalır.
                      //
                      // 2026-10-11 (denetim bulgu 9): fiyatta ₺1 sabit taban
                      // ucuz varlıkları düzleştiriyordu; LOG tabanı da artık
                      // herkes için log biriminde (ücretsiz LOG'da 1 = bir
                      // onluk, hareket düz çizgiye eziliyordu — hata
                      // düzeltmesi). Karşılaştır'da Y yüzdedir; orada eski
                      // taban (1 puan) kalır.
                      final asgariAralik = compareOn
                          ? 1.0
                          : fiyatAsgariAraligi(
                              log: logOn,
                              ortalama: top / adet,
                              gunIci: isIntraday);
                      // Göstergeler yalnız fiyat bandının DIŞINA taşarsa
                      // bandı genişletir (yasin 2026-10-11) — kural ve
                      // gerekçe `gostergeyiKapsayanBant`.
                      var gMin = double.infinity;
                      var gMax = double.negativeInfinity;
                      for (final s in gostergeSpots) {
                        if (s.x < viewMinX || s.x > viewMaxX) continue;
                        if (!s.y.isFinite) continue;
                        if (s.y < gMin) gMin = s.y;
                        if (s.y > gMax) gMax = s.y;
                      }
                      return gostergeyiKapsayanBant(
                        gorunurYBandi(
                          dataMinY: minY,
                          dataMaxY: maxY,
                          avgY: top / adet,
                          asgariBantOrani: asgariOran,
                          asgariAralik: asgariAralik,
                        ),
                        fiyatMin: minY,
                        fiyatMax: maxY,
                        gostergeMin: gMin,
                        gostergeMax: gMax,
                        kur: (a, b) => gorunurYBandi(
                          dataMinY: a,
                          dataMaxY: b,
                          avgY: (a + b) / 2,
                          asgariBantOrani: asgariOran,
                          asgariAralik: asgariAralik,
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Yeni periyot yüklenirken ince bar — eski grafik
                        // ekranda kalır, kontroller tıklanabilir.
                        if (waiting)
                          SizedBox(
                            height: 2,
                            child: LinearProgressIndicator(
                              minHeight: 2,
                              backgroundColor: Colors.transparent,
                              color: context.c.amberFill,
                            ),
                          ),
                        // PnL şeridi ve dönem değişimi satırı grafiğin
                        // ALTINDAKİ pozisyon bölümüne taşındı (A tasarımı,
                        // 2026-09-28); ikisi de artık seri beklemeden durur.
                        //
                        // Dönem seçici grafiğin ÜSTÜNDE — Performans ve
                        // varlık sayfasıyla aynı sıra (kullanıcı kararı
                        // 2026-09-28: altındayken GÜNLÜK ↔ diğer geçişinde
                        // grafik boyu değişince seçici zıplıyordu; gerekçe
                        // `portfolio_performance/kartlar.dart`). Getiri
                        // satırı çipin altında kalır — veri kaybı yok.
                        _donemCipleri(pnl.currentUnitTRY),
                        // Seçici grafiğe bitişik (Ar-Ge 7 Kas 14:00 #1):
                        // 52 haftalık aralık buradan aşağıdaki "Aralık"
                        // kartına indi (`_istatistikler`) — denetim
                        // etkilediği grafiğin yanında durur.
                        const SizedBox(height: SandikSpace.sm),
                        // Grafik overlay chip'leri (MA20 vb.). Basit toggle.
                        // Sade Başlangıç'ta (`seviye_anketi`) gizli.
                        if (araclar)
                          // Ortak araç çubuğu (`widgets/grafik_arac_cubugu.dart`):
                          // varlık sayfası ve Karşılaştır aynı çipleri, aynı
                          // sırada gösterir (yasin 2026-10-10, üç ekran
                          // tutarlı). Katmanlar görünmüyorsa satır BİREBİR
                          // eskisi: MA20 · LOG (canlıdaki kullanıcı etkilenmez).
                          // Tam ekran çipi KALDIRILDI (kullanıcı kararı,
                          // 2026-09-17; geçmiş uygulama ea7bc0a).
                          GrafikAracCubugu(
                            katmanlar: _katmanlarGorunur,
                            ma20Acik: ma20On,
                            logAcik: logOn,
                            mumAcik: mumOn,
                            ema50Acik: ema50On,
                            ema200Acik: ema200On,
                            ozel: _ozelGostergeGorunur
                                ? _ozelGostergeCipi(ozelSonuclar.length)
                                : null,
                            aralik: mumAr?.aralik,
                            gecerliAraliklar:
                                mumAr?.gecerli ?? const <MumAraligi>[],
                            pencereDakika: mumAr?.span,
                            kapanistan: mumEksik ||
                                !FiyatKaynagi.mumKaynagi(_canli.asset)
                                    .gercekOhlc,
                          ),
                        // TEFAS fonu günde tek fiyat açıklar; GÜNLÜK'te mum
                        // aralığı seçicisi bu yüzden çıkmaz (<3 mum). Kullanıcı
                        // bunu arıza sanıyordu (yasin 2 Kas 2026): neden
                        // olduğunu tek satır söyler.
                        if (isIntraday &&
                            _canli.asset.type == AssetType.fon) ...[
                          const SizedBox(height: SandikSpace.xs),
                          Text(
                            context.l10n.fonGunlukTekFiyatNotu,
                            style: context.t.bodySmall
                                ?.copyWith(color: context.c.text58),
                          ),
                        ],
                        const SizedBox(height: 8),
                        // Karşılaştırma gün içinde de açık — seri
                        // `_karsilastirmaSerisi` ile ana varlıkla aynı
                        // 5 dakikalık ızgaradan gelir.
                        _CompareStrip(
                          // Çip etiketi başlıkla aynı kısa etiket: ham sembol
                          // `MEVDUAT:<uuid>` / `THYAO.IS` yazıyordu.
                          primaryTicker: _kimlik.kisaEtiket,
                          compare: _compareAsset,
                          onAddPressed: _openComparePicker,
                          onClearPressed: () {
                            setState(() {
                              _compareAsset = null;
                              _compareHistoryFuture = null;
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        FutureBuilder<Map<int, double>>(
                          future: _compareHistoryFuture,
                          builder: (context, compareSnap) {
                            // Compare barı — snapshot hazır olduğunda
                            // normalize edilip LineChartBarData olur.
                            LineChartBarData? compareBar;
                            if (compareOn &&
                                compareSnap.hasData &&
                                compareSnap.data!.isNotEmpty) {
                              final entries = compareSnap.data!.entries
                                  .toList()
                                ..sort((a, b) => a.key.compareTo(b.key));
                              final firstY = entries.first.value;
                              if (firstY.abs() > 1e-9) {
                                final spots = <FlSpot>[];
                                for (final e in entries) {
                                  final ts = e.key;
                                  final date = DateTime
                                      .fromMillisecondsSinceEpoch(ts);
                                  final x = date
                                          .difference(startDate)
                                          .inMinutes /
                                      (60.0 * 24.0);
                                  if (x < 0) continue;
                                  spots.add(FlSpot(
                                      x, (e.value / firstY) * 100.0));
                                }
                                if (spots.length >= 2) {
                                  compareBar = LineChartBarData(
                                    spots: spots,
                                    isCurved: false,
                                    color: _kCompareColor,
                                    barWidth: 1.6,
                                    isStrokeCapRound: true,
                                    dotData: const FlDotData(show: false),
                                    belowBarData:
                                        BarAreaData(show: false),
                                  );
                                }
                              }
                            }
                            // Bayat seri soluk çizilir — spinner yerine
                            // bağlam sunar, ama "bu henüz yeni periyodun
                            // verisi değil" hissini korur.
                            return AnimatedOpacity(
                              opacity: isStale ? 0.35 : 1.0,
                              duration: SandikMotion.stateOf(context),
                              curve: SandikMotion.enter,
                              child: Container(
                          // Kart Performans'la AYNI (ortak grafik stili).
                          height: GrafikStili.kartYuksekligi,
                          decoration: GrafikStili.kart(context),
                          padding: GrafikStili.kartDolgusu,
                          child: Builder(builder: (_) {
                            // Aktif segment (alış → bugün) tüm dönemin
                            // %25'inden azsa viewport'u aktif segmentin
                            // etrafına daralt — kullanıcı yıllık seçse
                            // bile 2 gün önce aldığı varlık için grafik
                            // dolgun görünsün, dikey çubuk gibi değil.
                            // Sağa daha fazla pay (~%8) → son nokta ve
                            // "ŞİMDİ" etiketi x-tick'lerle çakışmasın.
                            double focusMin = -maxX * 0.03;
                            double focusMax = maxX * 1.08;
                            // GÜNLÜK: eksen 00:00'da başlar, sağ ucu son
                            // noktanın ~%82'sinde biter (`gunIciEksenSonuDk`,
                            // Performans ve Karşılaştır ile AYNI kural).
                            // TestFlight bulgusu 2026-10-12 (Gram Altın,
                            // 15:46): bu ekran hâlâ tam gün (24 sa + %8)
                            // çiziyordu; seans kartın sol %60'ına sıkışıp
                            // sağı boş kalıyordu. Piyasa kapalıyken seri
                            // bugüne uzar; son nokta yine o uç olur.
                            //
                            // Hisse seanstan başlar (yasin 2026-10-30,
                            // `gunIciEksenBasiDk`): sol uç serinin ilk
                            // noktası, yani önceki kapanış. Karşılaştırmada
                            // iki seri var, 00:00 kalır.
                            if (isIntraday) {
                              double sonX = 0;
                              double? ilkX;
                              for (final seg in segments) {
                                if (seg.spots.isEmpty) continue;
                                if (seg.spots.last.x > sonX) {
                                  sonX = seg.spots.last.x;
                                }
                                if (ilkX == null || seg.spots.first.x < ilkX) {
                                  ilkX = seg.spots.first.x;
                                }
                              }
                              final basDk = gunIciEksenBasiDk(
                                  (ilkX ?? 0) * 24 * 60,
                                  seansli: !compareOn &&
                                      gunIciSeansli(widget.asset.type));
                              final bas = basDk / (24 * 60);
                              focusMax = gunIciEksenSonuDk(sonX * 24 * 60,
                                      basDk: basDk) /
                                  (24 * 60);
                              focusMin = bas - (focusMax - bas) * 0.03;
                            }
                            // GÜNLÜK sekmesinde daraltma YOK: gün bir
                            // TAKVİM GÜNÜDÜR. Bugün 14:00'te alınan bir
                            // varlık için ekseni alım anının etrafına
                            // daraltmak, aynı sekmeye her bakışta farklı
                            // bir zaman ölçeği gösterirdi — hareket gün
                            // içindeki YERİYLE birlikte okunmalı.
                            if (!isIntraday &&
                                anchorSpot != null &&
                                lastSpot != null) {
                              final firstX = anchorSpot.x;
                              final lastX = lastSpot.x;
                              final activeSpan = lastX - firstX;
                              if (activeSpan < maxX * 0.25) {
                                final pad = activeSpan < 1.0
                                    ? 1.0
                                    : activeSpan * 0.8;
                                focusMin = (firstX - pad).clamp(-maxX * 0.03, maxX);
                                // Sağa fazladan %25 pay → son nokta
                                // grafiğin sağ kenarında değil, biraz
                                // içeride kalsın ki "şimdi" etiketi ve
                                // dot rahat okunsun.
                                focusMax = (lastX + pad * 1.25)
                                    .clamp(focusMin + 0.5, maxX * 1.08);
                              }
                            }
                            // Seans boşlukları (yasin 2026-10-12): 5 dk ·
                            // 30 dk gibi gün içi çubuklarda borsanın kapalı
                            // olduğu gece ve hafta sonu eksenden çıkar
                            // (`SeansSikistirma`). Takvim varsayımı yok:
                            // yalnız VERİDE olmayan aralık kesilir; hafta
                            // sonu da kotasyonu olan varlık aynen çizilir.
                            // Piyasa kapalı kesikli devamının ucu ("şimdi")
                            // da veri anıdır: Cuma kapanışından Pazar'a
                            // uzanan boşluk da kısalır, kart boşa gitmez.
                            // Gün içi (tek seans) ve karşılaştırma (iki
                            // varlığın seansı farklı) dokunulmaz.
                            final sik = (isIntraday || compareOn)
                                ? null
                                : SeansSikistirma.kur([
                                    if (mumOn && ohlcMumlar.isNotEmpty)
                                      for (final m in ohlcMumlar) m.x
                                    else
                                      for (final seg in segments)
                                        if (!seg.piyasaKapali)
                                          for (final s in seg.spots) s.x,
                                    for (final seg in segments)
                                      if (seg.piyasaKapali)
                                        for (final s in seg.spots) s.x,
                                  ], hizalama: 1 / 24, birGun: 1);
                            _seansSik = sik;
                            double ileri(double x) => sik?.ileri(x) ?? x;
                            double geri(double c) => sik?.geri(c) ?? c;
                            // Sıkışmış eksenin penceresi: gerçek X'teki
                            // payları (sol %3, sağ %8) sıkışmış uzunluktan
                            // yeniden kur — gerçek X'te %8 pay 1 haftada
                            // 13 saatlik boşluk demekti, sıkışmış 40 saatlik
                            // eksenin üçte biri.
                            var tamMin = ileri(focusMin);
                            var tamMax = ileri(focusMax);
                            if (sik != null) {
                              double ilkX = double.infinity, sonX = 0;
                              for (final seg in segments) {
                                if (seg.spots.isEmpty) continue;
                                ilkX = math.min(ilkX, seg.spots.first.x);
                                sonX = math.max(sonX, seg.spots.last.x);
                              }
                              if (ilkX.isFinite) {
                                final cIlk = ileri(ilkX), cSon = ileri(sonX);
                                final boy = cSon - cIlk;
                                tamMin = math.max(tamMin, cIlk - boy * 0.03);
                                tamMax = math.min(tamMax, cSon + boy * 0.08);
                              }
                            }
                            if (tamMax <= tamMin) tamMax = tamMin + 1 / 24;
                            _ozelOdagiBildir(geri(tamMin), geri(tamMax));
                            // Seyreltme adayları viewport'a bağlı DEĞİL —
                            // yalnızca segment'lere ve lot günlerine bağlı.
                            // Builder içinde bırakılırsa her pinch/pan
                            // karesinde expand+map+where zinciri baştan
                            // kurulurdu. Bir kez hesapla.
                            // Adaylar işlem işaretlerinin X'leri (işlem anı).
                            final dotCandidates = [
                              for (final t in islemler) t.x,
                            ];
                            // Dönem başı açıklaması çizim alanının ÜSTÜNDE
                            // (yasin 2026-10-12; bkz. `donemBasiUstte`).
                            // Değer HAM fiyattır (`normBase`): LOG ve
                            // karşılaştırmada çizginin Y'si dönüştürülmüş
                            // olsa da açıklama fiyatı yazar.
                            // Görünen pencerenin Y bandı. Ek noktalar
                            // pencereye bağlı değil: bir kez kurulur (eskiden
                            // her pinch/pan karesinde listeler baştan
                            // yazılıyordu). Ana grafik ve alarm etiketi AYNI
                            // bandı okur (`_alarmUstEtiketi`).
                            // İşaretler de Y aralığına girer. Artık
                            // çizginin üstündeler (2026-09-24), yani
                            // aralığı genişletmezler; güvence olarak
                            // kalır.
                            // Ortalamalar ve kendi göstergen bandı
                            // yalnız DIŞINA taşarlarsa genişletir
                            // (yasin 2026-10-11); bant fiyattan — çizgi
                            // ya da mum fitilleri.
                            // Fiyat alarmı bandı GENİŞLETMEZ (Ar-Ge 29 Eki
                            // 20:45 #2): Y ekseni fiyata göre.
                            final bantEkNoktalari = [
                              ...?compareBar?.spots,
                              ...islemSpots,
                              ..._ohlcUclari(ohlcMumlar, toY),
                            ];
                            final bantGostergeNoktalari = [
                              ...?ma20Spots,
                              for (final e in emaCizgileri) ...e.spots,
                              ..._ozelBantNoktalari(ozelSonuclar, toY),
                            ];
                            ({double minY, double maxY, double interval})
                                gorunurBant(double a, double b) => computeY(
                                      a,
                                      b,
                                      extraSpots: bantEkNoktalari,
                                      gostergeSpots: bantGostergeNoktalari,
                                    );
                            final donemBasiYazisi = anchorSpot == null
                                ? null
                                : GrafikStili.donemBasiEtiketi(
                                    context,
                                    an: startDate.add(Duration(
                                        minutes:
                                            (anchorSpot.x * 1440).round())),
                                    // Birim fiyat kuralı (`fiyatBicimi`):
                                    // sabit 2 hane BES fonunu ₺0,03420 →
                                    // "0,03 ₺" yazıyordu (e2e 2026-10-29).
                                    // Hane başlıktaki fiyattan (Ar-Ge
                                    // 7 Kas 14:00 #2): ₺303,1833 değil
                                    // ₺303,18 (`_birimBicimi`).
                                    deger: _birimBicimi(currentUnitTRY)
                                        .format(normBase),
                                    gunIci: isIntraday,
                                    // Hissede gün başı önceki kapanıştır
                                    // (#262); öteki türlerde gün başı.
                                    oncekiKapanis: _canli.asset.type ==
                                        AssetType.hisse,
                                  );
                            return GrafikStili.donemBasiUstte(
                            context,
                            etiket: donemBasiYazisi,
                            sag: _alarmUstEtiketi(
                              adaylar: alarmAdaylari,
                              maliyet: grafikMaliyeti,
                              tamPencere: (min: geri(tamMin), max: geri(tamMax)),
                              bant: gorunurBant,
                              guncelFiyat: currentUnitTRY,
                            ),
                            grafik: YanCevirinceTamEkran(
                            // Yan çevirince tam ekran grafik (2026-10-23);
                            // çip değil, dönüş (çip kararı 2026-09-17).
                            etkin: TamEkranGrafikEkrani.sunulur(_canli.asset),
                            // İpucu sabit yükseklikli kartın İÇİNE sığmaz;
                            // kartın altında (bkz. `YanCevirIpucu`).
                            ipucu: false,
                            ac: (ctx) => TamEkranGrafikEkrani.ac(ctx,
                                varlik: _canli.asset,
                                ad: _kimlik.kisaEtiket,
                                canliBirim: currentUnitTRY,
                                ilkAralik: mumAr?.aralik),
                            child: ZoomableChart(
                            semanticLabel: context.l10n
                                .chartAssetSemantics(_kimlik.kisaEtiket),
                            // Görünen aralık özeti (Ar-Ge 6 Kas 22:30). Karşılaştırma
                            // açıkken Y 100 tabanlı endeks: tutar okunmaz, oran
                            // doğrudan; kapalıyken log ölçekten `fromY` ile çözülür.
                            semanticValueBuilder: (cMin, cMax) =>
                                grafikOzetMetni(
                                    context.l10n,
                                    gorunenAralikOzeti(
                                        activeSeg.spots, geri(cMin), geri(cMax),
                                        donustur: compareOn ? null : fromY),
                                    tutar: compareOn
                                        ? null
                                        : tryFormatter(digits: 2).format),
                            fullMinX: tamMin,
                            fullMaxX: tamMax,
                            height: GrafikStili.grafikYuksekligi,
                            plotPaddingRight: GrafikStili.yEkseniGenisligi,
                            // Alt paneller GERÇEK pencereyi alır; kendi
                            // eksenlerini aynı eşlemeyle sıkıştırırlar.
                            onViewportChanged: (a, b) =>
                                _ozelGorunumuYaz(geri(a), geri(b)),
                            // Dönem ya da sıklık değişince yakınlaştırma
                            // sıfırlanır (yasin 2026-10-11).
                            sifirlamaAnahtari:
                                '$seciliGun|${ohlcAr?.name}',
                            builder: (cMin, cMax) {
                              // Builder'ın kalanı GERÇEK X'te kurar; sonda
                              // `sik.uygula` sıkışmış eksene taşır.
                              final viewMinX = geri(cMin);
                              final viewMaxX = geri(cMax);
                              final plotGenisligi = (MediaQuery.of(context)
                                          .size
                                          .width -
                                      60 -
                                      40)
                                  .clamp(120.0, 2000.0);
                              final yBounds =
                                  gorunurBant(viewMinX, viewMaxX);
                              final viewMinY = yBounds.minY;
                              final viewMaxY = yBounds.maxY;
                              final yInterval = yBounds.interval;
                              // Kurulu fiyat alarmları: yalnız görünen
                              // Y aralığındakilerin çizgisi (bant
                              // genişletilmez; `grafikAlarmCizgileri`).
                              final alarmCizgileri = grafikAlarmCizgileri(
                                  alarmAdaylari,
                                  minY: viewMinY,
                                  maxY: viewMaxY,
                                  guncelFiyat: currentUnitTRY);
                              // Komşu iki Y etiketinin GERÇEK değer farkı —
                              // log ölçekte en dar aralık en alttadır. Etiket
                              // hanesi buna göre seçilir: `fmtTRYCompact`
                              // "₺1 | ₺1" yazıyordu (2026-09-29 emülatör
                              // testi #7; adım etiketin hassasiyetinden
                              // küçüktü).
                              final yEtiketAdimi =
                                  (fromY(viewMinY + yInterval) - fromY(viewMinY))
                                      .abs();
                              // Lot marker'ları piksel bazlı seyreltmeden
                              // geçer — arka arkaya alım yapılan günlerde
                              // dot'lar üst üste binip yığın gibi
                              // görünüyordu. Zoom'da viewport daralınca
                              // gizlenenler tek tek ortaya çıkar.
                              // Adaylar gerçek spot X'leridir: `spot.x`
                              // kesirli gün (dakika/1440), gün anahtarı ise
                              // `spot.x.toInt()`. Gün anahtarını doğrudan
                              // aday yaparsak hiçbir spot'a eşleşmez.
                              final dotThinner = DotThinner.build(
                                candidates: dotCandidates,
                                viewMinX: viewMinX,
                                viewMaxX: viewMaxX,
                                plotWidthPx: (MediaQuery.of(context)
                                            .size
                                            .width -
                                        60 -
                                        40)
                                    .clamp(120.0, 2000.0),
                                // Nokta çapı küçüldü (r=3 + 1.2 halka) →
                                // ayrım eşiği de düşebilir: daha az nokta
                                // gizlenir, üst üste binme yine olmaz.
                                minSeparationPx: 11,
                                // Uç noktalara (r=5.5) yakın işlemler kalıcı
                                // olarak gizlenmesin — bkz. DotThinner.
                                anchorSeparationPx: 8,
                                alwaysKeep: {
                                  if (anchorSpot != null) anchorSpot.x,
                                  if (lastSpot != null) lastSpot.x,
                                },
                              );
                              // Kendi göstergelerinin dolguları ana listede
                              // kendilerinden önceki çubuk sayısı kadar kayar.
                              final ozelCizim = _ozelCubuklar(
                                ozelSonuclar,
                                toY,
                                ofset: (ma20Spots != null &&
                                            ma20Spots.length >= 2
                                        ? 1
                                        : 0) +
                                    (compareBar != null ? 1 : 0) +
                                    emaCizgileri.length,
                              );
                              final veri = LineChartData(
                          betweenBarsData: ozelCizim.dolgular,
                          minX: viewMinX,
                          maxX: viewMaxX,
                          minY: viewMinY,
                          maxY: viewMaxY,
                          clipData: const FlClipData.all(),
                          // Izgara, eksen ayracı ve eksen yazısı ortak
                          // grafik stilinden (Performans stili, 2026-09-28).
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: yInterval,
                            getDrawingHorizontalLine: (_) =>
                                GrafikStili.izgara(context),
                          ),
                          borderData: GrafikStili.eksenAyraci(context),
                          titlesData: FlTitlesData(
                            show: true,
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            // Y ekseni SAĞDA (TradingView convention).
                            // leftTitles kapalı. rightTitles nice-round
                            // interval ile temiz sayılar (100K/200K/...).
                            leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: GrafikStili.yEkseniGenisligi,
                                interval: yInterval,
                                getTitlesWidget: (value, meta) {
                                  if (value == meta.min ||
                                      value == meta.max) {
                                    return const SizedBox.shrink();
                                  }
                                  final label = compareOn
                                      ? fmtPctIsaretli(value - 100,
                                          digits: eksenOndaligi(yInterval,
                                              enAz: 1, enCok: 3))
                                      : fmtTRYAxis(
                                          fromY(value), yEtiketAdimi);
                                  return GrafikStili.yEtiketi(label,
                                      stil: GrafikStili.eksenYazisi(context));
                                },
                              ),
                            ),
                            // X ekseni: dinamik format (span'a göre yıl/saat
                            // ekle), nice-round interval.
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                interval: (viewMaxX - viewMinX) <= 0
                                    ? 1
                                    : isIntraday
                                        // Yuvarlak saat adımı (06:00 ·
                                        // 12:00); `_niceRound` kesirli
                                        // günde 04:48 üretiyordu.
                                        ? gunIciTickDk((viewMaxX - viewMinX) *
                                                24 *
                                                60) /
                                            (24 * 60)
                                        : _niceRound(
                                            (viewMaxX - viewMinX) / 5),
                                getTitlesWidget: (value, meta) {
                                  final span =
                                      (meta.max - meta.min).abs();
                                  // Etiket tick'in üzerinde ortalanır; kenara
                                  // çok yakın tick'in etiketi plot alanının
                                  // dışına taşar. Zoom'da interval sınırlara
                                  // denk gelmediği için min/max eşitliği
                                  // yetmiyor — %6 kenar payı bırak.
                                  final edge = span * 0.06;
                                  if (value <= meta.min + edge ||
                                      value >= meta.max - edge) {
                                    return const SizedBox.shrink();
                                  }
                                  // Ekran genişliğine sığmayan ara
                                  // etiketler atlanır (`xEtiketiAtlanir`,
                                  // TestFlight bulgusu 2026-10-10).
                                  final xStil =
                                      GrafikStili.eksenYazisi(context);
                                  if (xEtiketiAtlanir(value,
                                      aralik: meta.max - meta.min,
                                      tickAraligi: meta.appliedInterval,
                                      eksenPx: meta.parentAxisSize,
                                      etiketPx: GrafikStili.xEtiketAraligi(
                                        zamanEtiketiOrnegi(
                                            spanGun: span,
                                            gunIci: isIntraday),
                                        stil: xStil,
                                        olcek:
                                            MediaQuery.textScalerOf(context),
                                      ))) {
                                    return const SizedBox.shrink();
                                  }
                                  final date = startDate.add(Duration(
                                      minutes:
                                          (value * 60 * 24).round()));
                                  // Gün içi sekmesinde tek bir gün çizilir;
                                  // her etikette aynı tarihi tekrarlamak
                                  // 74pt'lik etiketi kırpar ve okunması
                                  // gereken SAATİ gölgeler. Diğer dönemler
                                  // ortak `zamanEtiketi`nden: bu ekran aynı
                                  // kuralın kopyasını taşıyordu ve yıl
                                  // düzeltmesini ("Oca '26", 2026-09-29
                                  // emülatör testi #21) kaçırırdı.
                                  // Gün içi de ortak kuraldan: tek gün
                                  // "HH:mm", piyasa kapalıyken seri
                                  // birkaç güne uzarsa tarihli.
                                  final label = zamanEtiketi(date,
                                      spanGun: span, gunIci: isIntraday);
                                  // Sabit genişlik + ortalama: taşan metin
                                  // ellipsis olur, komşu etiketle çakışmaz.
                                  return GrafikStili.xEtiketi(label,
                                      stil: xStil);
                                },
                              ),
                            ),
                          ),
                          // Performans stili (2026-09-28): dönem başı
                          // YATAY kesikli çizgi + etiketi (tarih ve değer
                          // birlikte — eskiden tarih ayrı bir DİKEY
                          // işaretteydi, Performans'ta 2026-09-12'de
                          // kaldırılan desen); "ŞİMDİ" dikey işareti
                          // Performans'taki gibi gün içi DIŞINDA.
                          // Çapa ALIŞ FİYATI DEĞİL, dönemin ilk birim
                          // fiyatıdır (2026-09-23); alış→bugün pozisyon
                          // bölümünde ayrıca durur. Değer HAM fiyattır
                          // (`normBase`): LOG ve karşılaştırmada çizginin
                          // Y'si dönüştürülmüş olsa da etiket fiyatı yazar.
                          extraLinesData: anchorSpot != null
                              ? ExtraLinesData(
                                  horizontalLines: [
                                    GrafikStili.donemBasi(
                                        context, anchorY),
                                    // Kurulu fiyat alarmları (Ar-Ge 29 Eki
                                    // 20:45 #2); açıklaması kartın üstünde.
                                    ..._alarmYatayCizgileri(alarmCizgileri,
                                        sonFiyat: lastSpot?.y),
                                    // Ortalama maliyet (Ar-Ge 1 Kas
                                    // 08:45 #1); açıklaması kartın üstünde.
                                    ..._maliyetYatayCizgisi(grafikMaliyeti,
                                        minY: viewMinY, maxY: viewMaxY),
                                  ],
                                  verticalLines: [
                                    if (lastSpot != null && !isIntraday)
                                      GrafikStili.simdiCizgisi(
                                          context, lastSpot.x),
                                  ],
                                )
                              : const ExtraLinesData(),
                          lineBarsData: <LineChartBarData>[
                            if (ma20Spots != null && ma20Spots.length >= 2)
                              LineChartBarData(
                                spots: ma20Spots,
                                isCurved: false,
                                color: context.c.text58,
                                barWidth: 1.4,
                                isStrokeCapRound: true,
                                dashArray: const [3, 3],
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(show: false),
                              ),
                            if (compareBar != null) compareBar,
                            for (final e in emaCizgileri) _emaCubugu(e),
                            ...ozelCizim.bars,
                            // Mum: aktif (açık piyasa) çizginin yerine;
                            // kapalı piyasa kesikli çizgisi aynen kalır.
                            if (mumOn && ohlcMumlar.isNotEmpty)
                              ..._ohlcCubuklari(
                                mumlar: ohlcMumlar,
                                toY: toY,
                                viewMinX: cMin,
                                viewMaxX: cMax,
                                genislik: (MediaQuery.of(context).size.width -
                                        60 -
                                        40)
                                    .clamp(120.0, 2000.0),
                              )
                            else if (mumOn)
                              ..._mumCubuklari(
                                hamSeri: mumHam,
                                startDate: startDate,
                                toY: toY,
                                viewMinX: cMin,
                                viewMaxX: cMax,
                                genislik: (MediaQuery.of(context).size.width -
                                        60 -
                                        40)
                                    .clamp(120.0, 2000.0),
                              ),
                            ...segments
                              .where((seg) => !mumOn || seg.piyasaKapali)
                              .map((seg) {
                                // Trading estetiği: dönem uzadıkça ince
                                // çizgi, kısa dönemde biraz belirgin.
                                // Merdiven `chart_line_width.dart`'ta —
                                // takip/karşılaştır grafiği de aynı
                                // fonksiyonu çağırır.
                                final periodDays = _periods[_selectedPeriodIdx].days;
                                final baseWidth =
                                    donemCizgiKalinligi(periodDays);
                                final effective = seg.piyasaKapali ? seg.thickness : baseWidth;
                                return LineChartBarData(
                                    spots: seg.spots,
                                    isCurved: false,
                                    color: seg.lineColor,
                                    barWidth: effective,
                                    isStrokeCapRound: true,
                                    dashArray: seg.piyasaKapali ? const [4, 4] : null,
                                    dotData: FlDotData(
                                      show: !seg.piyasaKapali,
                                      checkToShowDot: (spot, barData) {
                                        if (seg.piyasaKapali) return false;
                                        // Yalnızca "şimdi" noktası
                                        // (Performans stili). Dönem başı
                                        // noktası YOK: "orada alım yapılmış"
                                        // gibi okunuyordu (Performans,
                                        // 2026-09-12); tarihi ve değeri
                                        // dönem başı çizgisinin etiketinde.
                                        // İşlem noktaları ayrı katmanda.
                                        return lastSpot != null &&
                                            spot.x == lastSpot.x &&
                                            spot.y == lastSpot.y;
                                      },
                                      getDotPainter: (spot, percent,
                                              barData, index) =>
                                          GrafikStili.simdiNoktasi(context,
                                              piyasaKapali: segments
                                                  .any((s) => s.piyasaKapali)),
                                    ),
                                    belowBarData: seg.piyasaKapali
                                        ? BarAreaData(show: false)
                                        : GrafikStili.dolgu(context),
                                  );
                              }),
                            // İşlem işaretleri — gerçek an × çizgi üstü
                            // (bkz. `islemler`). Çizgisi yok: kalınlık 0 +
                            // tam saydam renk (0 kalınlık tek başına kıl
                            // çizgi çizer).
                            if (islemSpots.isNotEmpty)
                              LineChartBarData(
                                spots: islemSpots,
                                isCurved: false,
                                barWidth: 0,
                                color: context.c.gain.withValues(alpha: 0),
                                belowBarData: BarAreaData(show: false),
                                dotData: FlDotData(
                                  show: true,
                                  checkToShowDot: (spot, _) =>
                                      dotThinner.shows(spot.x),
                                  getDotPainter: (spot, _, __, i) {
                                    // Ortadaki işlem noktaları uçlardan
                                    // (5.5px) belirgin biçimde küçük — yoğun
                                    // işlem yapılan dönemde grafik boncuk
                                    // dizisine dönüşmesin.
                                    final satis = islemler[i].satis;
                                    return FlDotCirclePainter(
                                      radius: 3.5,
                                      color: satis
                                          ? context.c.loss
                                          : context.c.gain,
                                      strokeColor: context.c.text90,
                                      strokeWidth: 1.2,
                                    );
                                  },
                                ),
                              ),
                          ],
                          // Built-in tooltip kapalı — crosshair TEK KAYNAK.
                          // fl_chart tooltip'i ile ZoomableChart crosshair'ı
                          // paralel çalışınca X hesabı farklı olup değerler
                          // uyumsuz görünüyordu.
                          lineTouchData: LineTouchData(
                            enabled: false,
                            handleBuiltInTouches: false,
                            touchTooltipData: LineTouchTooltipData(
                              getTooltipColor: (_) =>
                                  context.c.surface1.withValues(alpha: 0.95),
                              tooltipRoundedRadius: 10,
                              tooltipPadding: const EdgeInsets.symmetric(
                                  horizontal: SandikSpace.smd, vertical: 8),
                              fitInsideHorizontally: true,
                              fitInsideVertically: true,
                              getTooltipItems: (touchedSpots) {
                                // Passive + active segmentler anchor noktasında
                                // aynı (x, y) spot'unu paylaşır → aynı tooltip
                                // iki kere görünür. Yakın olanları filtrele.
                                final seen = <String>{};
                                return touchedSpots.map<LineTooltipItem?>((spot) {
                                  final key =
                                      '${spot.x.toStringAsFixed(2)}|${spot.y.toStringAsFixed(2)}';
                                  if (!seen.add(key)) return null;
                                  // Dakika hassasiyeti — `days: x.toInt()`
                                  // saati atıyordu (crosshair ile aynı kural).
                                  final date = startDate.add(Duration(
                                      minutes: (spot.x * 1440).round()));
                                  final dateLabel = fmtTarihSaat(date);
                                  final tipText = compareOn
                                      ? fmtPctIsaretli(spot.y - 100)
                                      : _birimBicimi(currentUnitTRY)
                                          .format(fromY(spot.y));
                                  return LineTooltipItem(
                                    tipText,
                                    context.t.numSmall.copyWith(
                                      color: context.c.text90,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '\n$dateLabel',
                                        style: context.t.labelMedium?.copyWith(
                                          letterSpacing: 0,
                                          color: context.c.text58,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList();
                              },
                            ),
                          ),
                        );
                              if (sik == null) return veri;
                              return GrafikStili.seansEkseni(
                                context,
                                veri,
                                sik,
                                cMin: cMin,
                                cMax: cMax,
                                // Tick'ler gerçek saatin tam katında.
                                taban: ileri(DateTime(
                                            startDate.year,
                                            startDate.month,
                                            startDate.day,
                                            startDate.hour + 1)
                                        .difference(startDate)
                                        .inSeconds /
                                    86400),
                                birDakika: 1 / 1440,
                                an: (x) => startDate.add(
                                    Duration(minutes: (x * 1440).round())),
                                eksenPx: plotGenisligi,
                              );
                            },
                            // İmleç sıkışmış X verir; kurallar gerçek X'te
                            // (mum kovası, en yakın nokta) çalışır.
                            crosshairSnapX: (c) {
                              final x = geri(c);
                              // Gerçek mumda imleç mumun ORTASINA oturur
                              // (TradingView): başlık o mumun kapanışını,
                              // satır dört fiyatını yazar.
                              if (_imlectekiMum(ohlcMumlar, x) case final m?) {
                                return ileri(m.merkezX);
                              }
                              final spots = activeSeg.spots;
                              if (spots.isEmpty) return c;
                              final clamped =
                                  x.clamp(spots.first.x, spots.last.x);
                              // Sıralı seri → ikili arama. Parmak her
                              // kaydığında çağrılıyor (bkz. nearestSpotIndex).
                              return ileri(spots[nearestSpotIndex(spots, clamped)].x);
                            },
                            imlecEtiketi: imlecAcik ? _imlec : null,
                            // Başlıktaki biçimle (varlığın hane sayısı) —
                            // grafik etiketi iki hanede kalır.
                            imlecEtiketiBuilder: imlecAcik
                                ? (c) {
                                    final x = geri(c);
                                    // Maliyet kesişimi satırı: imlecin
                                    // oturduğu noktanın günü kesişimse.
                                    final ks = activeSeg.spots;
                                    final yon = ks.isEmpty
                                        ? null
                                        : maliyetKesisim[
                                            ks[nearestSpotIndex(ks, x)].x];
                                    _imlecNotu.value = switch (yon) {
                                      MaliyetKesisimi.yukari =>
                                        context.l10n.adCrossedAboveCost,
                                      MaliyetKesisimi.asagi =>
                                        context.l10n.adCrossedBelowCost,
                                      null => null,
                                    };
                                    if (_imlectekiMum(ohlcMumlar, x)
                                        case final m?) {
                                      return (
                                        _birimBicimi(currentUnitTRY)
                                            .format(m.kapanis),
                                        _mumZamani(m, startDate, isIntraday),
                                      );
                                    }
                                    final spots = activeSeg.spots;
                                    if (spots.isEmpty) return null;
                                    final snapped =
                                        spots[nearestSpotIndex(spots, x)];
                                    final date = startDate.add(Duration(
                                        minutes: (snapped.x * 1440).round()));
                                    return (
                                      // Mevduatta değer başlıkla aynı
                                      // biçimde (baz para).
                                      mevduatTutari
                                          ? baz.fmt(fromY(snapped.y))
                                          : _birimBicimi(currentUnitTRY)
                                              .format(fromY(snapped.y)),
                                      isIntraday
                                          ? DateFormat('d MMM · HH:mm', 'tr_TR')
                                              .format(date)
                                          : fmtTarihSaat(date),
                                    );
                                  }
                                : null,
                            // Dönemin zirvesi ve dibinde hafif titreşim (log
                            // ölçek tekdüze: uçlar aynı noktalar). Fiyatın
                            // maliyeti kestiği günler de (2026-11-11,
                            // `maliyetKesisimleri`): kişinin kâra/zarara
                            // geçtiği an.
                            titresimNoktalari: imlecAcik
                                ? {
                                    for (final x
                                        in donemUclariX(activeSeg.spots))
                                      ileri(x),
                                    for (final x in maliyetKesisim.keys)
                                      ileri(x),
                                  }
                                : const {},
                            crosshairLabelBuilder: (c) {
                              final x = geri(c);
                              if (_imlectekiMum(ohlcMumlar, x) case final m?) {
                                return (
                                  tryFormatter(digits: 2).format(m.kapanis),
                                  _mumZamani(m, startDate, isIntraday),
                                );
                              }
                              // x zaten snap edildi — spot'u bul.
                              final spots = activeSeg.spots;
                              if (spots.isEmpty) return null;
                              final snapped =
                                  spots[nearestSpotIndex(spots, x)];
                              final date = startDate.add(Duration(
                                  minutes:
                                      (snapped.x * 1440).round()));
                              final title = compareOn
                                  ? fmtPctIsaretli(snapped.y - 100)
                                  : tryFormatter(digits: 2)
                                      .format(fromY(snapped.y));
                              // Gün içinde okunacak bilgi SAATTİR; tarih
                              // zaten sekmenin kendisinden belli.
                              //
                              // Diğer dönemlerde de SAAT yazılır — saatlik
                              // çubukta (1H) ve "şimdi" noktasında. Kullanıcı
                              // isteği (2026-09-24): "grafik üzerinde
                              // gezinirken hangi saatteyim görmeliyim."
                              // Günlük/haftalık çubuk 00:00'a oturur; orada
                              // `fmtTarihSaat` yalnızca tarih yazar.
                              final subtitle = isIntraday
                                  ? DateFormat('d MMM · HH:mm', 'tr_TR')
                                      .format(date)
                                  : fmtTarihSaat(date);
                              return (title, subtitle);
                            },
                            // Crosshair bir işlemin çubuğuna gelince işlemin
                            // KENDİ zamanı ve fiyatı yazılır — çizginin o
                            // andaki değeri alış fiyatı değildir (bkz.
                            // `islemler`). Eşleşme "en yakın nokta" ile:
                            // işaretin yanına gelen nokta onu gösterir.
                            // Gerçek mumda imlecin altındaki mumun dört fiyatı
                            // da yazılır (TradingView'in A/Y/D/K satırı).
                            crosshairDetailsBuilder: islemler.isEmpty &&
                                    ohlcMumlar.isEmpty
                                ? null
                                : (c) {
                                    final x = geri(c);
                                    final mum =
                                        _imlectekiMum(ohlcMumlar, x);
                                    final spots = activeSeg.spots;
                                    if (spots.isEmpty) {
                                      return [
                                        if (mum != null)
                                          _ohlcSatiri(mum, currentUnitTRY),
                                      ];
                                    }
                                    final i = nearestSpotIndex(spots, x);
                                    // İşlemin birim fiyatı da ekrandaki
                                    // birim fiyatla aynı hassasiyette.
                                    final fiyatFmt =
                                        _birimBicimi(currentUnitTRY);
                                    return [
                                      if (mum != null)
                                        _ohlcSatiri(mum, currentUnitTRY),
                                      for (final t in islemler)
                                        if (nearestSpotIndex(spots, t.x) == i)
                                          (
                                            (t.satis
                                                ? context.l10n.chartTxSell
                                                : context.l10n.chartTxBuy)(
                                              isIntraday
                                                  ? DateFormat('HH:mm', 'tr_TR')
                                                      .format(t.lot.addedDate)
                                                  : fmtTarihSaat(
                                                      t.lot.addedDate),
                                              // Mevduatta pay fiyatı
                                              // (₺1,00) TL çizgide anlamsız:
                                              // işlemin tutarı yazılır.
                                              mevduatTutari
                                                  ? fmtTRY(t.lot.quantity *
                                                      t.birim)
                                                  : fiyatFmt.format(t.birim),
                                            ),
                                            t.satis
                                                ? context.c.loss
                                                : context.c.gain,
                                          ),
                                    ];
                                  },
                          )),
                            );
                          }),
                        ),
                            ); // AnimatedOpacity (bayat seri solukluğu)
                          },
                        ),
                        if (sonGuncelleme != null)
                          SeriSonGuncelleme(zaman: sonGuncelleme),
                        // Yan çevirme ipucu (2026-10-29): grafik kartının
                        // altında, bir kez; kural `YanCevirIpucu`'da.
                        YanCevirIpucu(
                            etkin:
                                TamEkranGrafikEkrani.sunulur(_canli.asset)),
                        // Geçmiş fiyat tablosu (Premium, 2026-11-10):
                        // grafiğin çizdiği seri, büyük fiyatın biçimi. Bayat
                        // seri başka dönemin kırpılmış kopyası — tablo dönem
                        // adıyla çelişmesin diye o arada satır yok. Mevduatta
                        // çizgi birim fiyat değil toplam tutar, "kapanış"
                        // anlamsız.
                        if (!isStale &&
                            widget.asset.type != AssetType.mevduat)
                          GecmisFiyatlarSatiri(
                            seri: historyMap,
                            bicim: _birimBicimi(currentUnitTRY),
                            donemEtiketi: donemEtiketi(context.l10n,
                                _periods[_selectedPeriodIdx].label),
                            gunIci: isIntraday,
                            // Alış/satış günleri tabloda (Ar-Ge 15 Kas #1):
                            // grafiğin işaretlerinin okuduğu aynı defter.
                            lotlar: _canli.lots,
                          ),
                        ..._ozelAltBolum(ozelSonuclar),
                      ],
                    );
                  })(context, snapshot);
                    return SandikIcerikGecisi(
                      anahtar: govde.key == _grafikYokAnahtari,
                      child: govde,
                    );
                  },
                ),
                const SizedBox(height: SandikSpace.lg),
                if (katmanli)
                  ..._katmanliGovde(
                    baz: baz,
                    pnl: pnl,
                    isOwnAsset: isOwnAsset,
                    pState: pState,
                    // Eski kartın satırları, kabuksuz — "Ayrıntı"da açılır.
                    // Argümanlar aşağıdaki eski kartla aynı.
                    ayrinti: _PozisyonKarti(
                      kabuksuz: true,
                      baz: baz,
                      pnl: pnl,
                      miktarMetni: widget.asset.miktarMetni(
                          _canli.asset.quantity,
                          (v, d) => fmtNum(v, digits: d)),
                      birimEtiketi: widget.asset.unitLabel,
                      birimBicim: _birimBicimi(pnl.currentUnitTRY),
                      birimGizli: widget.asset.type == AssetType.mevduat,
                      donemEtiketi: donemEtiketi(
                          context.l10n, _periods[_selectedPeriodIdx].label),
                      donem: _donemDegisimi(period.days, startDate, endDate,
                          pnl.currentUnitTRY),
                      portfoyPayi: _portfoyPayi(pnl, pState, isOwnAsset),
                    ),
                  )
                else ...[
                // ── Pozisyon ── (A tasarımı): grafiğin altında, tek kart.
                //
                // 2026-09-28 (kullanıcı): "kaçtan aldığım, toplam kâr/zarar
                // ve dönem içindeki kâr/zarar KESİNLİKLE olmalı; okunaklı,
                // basit ibarelerle." Aynı sayılar zaten vardı ama üç ayrı
                // kabukta ve sıkışık dilde: "ALIŞ / LOT → BUGÜN / LOT" oku,
                // bir rozette üst üste üç minik sayı, ayrı bir "1H DEĞİŞİM"
                // şeridi. Şimdi tek kart, her satır "etiket · değer"
                // (`_PozisyonKarti`); sayılar yine `_pnlOzeti` ve
                // `_donemDegisimi`'nden — hesap değişmedi, yalnızca dil.
                SandikSectionHeader(title: context.l10n.adPositionUpper),
                const SizedBox(height: SandikSpace.sm),
                _PozisyonKarti(
                  baz: baz,
                  pnl: pnl,
                  miktarMetni: widget.asset.miktarMetni(
                      _canli.asset.quantity, (v, d) => fmtNum(v, digits: d)),
                  birimEtiketi: widget.asset.unitLabel,
                  birimBicim: _birimBicimi(pnl.currentUnitTRY),
                  birimGizli: widget.asset.type == AssetType.mevduat,
                  donemEtiketi: donemEtiketi(
                      context.l10n, _periods[_selectedPeriodIdx].label),
                  // Seçili dönemin serisi gelmeden `null`: satır "—" yazar,
                  // eski dönemin rakamı yeni dönemin etiketiyle yazılmaz.
                  donem: _donemDegisimi(period.days, startDate, endDate,
                      pnl.currentUnitTRY),
                  portfoyPayi: _portfoyPayi(pnl, pState, isOwnAsset),
                  // Premium satırları bayraktan bağımsız (Ar-Ge 15 Kas #1):
                  // katmanlı kartla AYNI grup, kartın içinde, satırların
                  // altında.
                  ekSatirlar: _pozisyonEkSatirlari(
                      baz: baz,
                      pnl: pnl,
                      isOwnAsset: isOwnAsset,
                      pState: pState),
                ),
                _eurobondKarti(),
                const SizedBox(height: SandikSpace.lg),
                ..._istatistikler(pnl.currentUnitTRY),
                _aiYorumu(isOwnAsset: isOwnAsset, pState: pState),
                _fonKarnesi(),
                _fonDagilimi(),
                _paraAkisi(),
                _hacimRadari(),
                _kriptoBaski(),
                _analizNotu(),
                if (isOwnAsset) _sozlesmeKarti(),
                if (isOwnAsset && pState != null) _temettuKarti(pState),
                if (isOwnAsset &&
                    pState != null &&
                    RemoteConfigService.instance.varlikMasraflari)
                  _masrafKarti(pState),
                _kapBaglantisi(),
                if (_sinyalYuzeyleri) ...[
                  const SizedBox(height: 24),
                  TechnicalSignalPanel.forAsset(widget.asset,
                      key: _sinyalPaneliKey,
                      alarmAdayi: _alarmSembolu == null
                          ? null
                          : _alarmAdayi(kendi: isOwnAsset)),
                  // AL/SAT sinyali gösteren her yüzey yasal ibareyi de
                  // taşır (varlık sayfasıyla aynı). Sayfadaki TEK ibare
                  // budur — panel kendi içinde basmaz (#20: üç kez
                  // tekrarlanıyordu). Kısa biçim (2026-11-10): aynı tam
                  // metin beş yerde kutuydu; Performans gibi tek satır +
                  // "Ayrıntı", tam kutu yalnız sinyal ayarında.
                  const SizedBox(height: SandikSpace.sm),
                  const DisclaimerWidget(kisa: true),
                ],
                ], // eski yığın (katmanlı değil)
                    ],
                  ),
                ),
              ],
            ),
          )),
        )),
    ),
      );
      }),
    );
  }
}

// ── PnL özet strip'i (alış → şimdi + değişim) ────────────────────────────────

// ─── Compare mode UI ─────────────────────────────────────────────────────────

