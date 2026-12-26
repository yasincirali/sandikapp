import 'dart:async';
import '../widgets/sandik_yenile.dart';

import 'package:fl_chart/fl_chart.dart' show FlSpot;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../config/magaza.dart';
import '../demo/demo_modu.dart';
import '../models/abd_hisseleri.dart';
import '../models/asset.dart';
import '../models/asset_type.dart';
import '../models/position.dart';
import '../models/varlik_kimligi.dart';
import '../providers/auth_provider.dart';
import '../providers/portfolio_provider.dart';
import '../providers/preferences_provider.dart';
import '../providers/secili_donem_provider.dart';
import '../services/analytics_service.dart';
import '../services/crash_reporter.dart';
import '../services/history_service.dart';
import '../services/inflation_service.dart';
import '../services/kiyas_paylasimi.dart';
import '../services/kiyas_seti.dart';
import '../services/kiyas_siralamasi.dart';
import '../services/period_summary_service.dart' show SummaryPeriod;
import '../services/remote_config_service.dart';
import '../services/symbol_search_service.dart';
import '../theme/sandik.dart';
import '../widgets/sandik_app_bar.dart';
import '../widgets/custom_loading_indicator.dart';
import '../widgets/donem_secici.dart';
import '../widgets/sandik_segment.dart';
import '../widgets/sandik_skeleton.dart';
import '../utils/chart_axis.dart';
import '../utils/tr_format.dart';
import '../models/ohlc.dart';
import '../services/mum_verisi.dart';
import '../services/mum_yukleyici.dart';
import '../services/technical_analysis_service.dart';
import '../utils/hareketli_ortalama.dart';
import '../utils/mum_turetici.dart';
import '../widgets/fiyat_grafigi.dart' show FiyatOrtalamasi;
import '../widgets/grafik_arac_cubugu.dart';
import '../widgets/percent_comparison_chart.dart';
import '../widgets/quick_adjust_dialog.dart';
import '../widgets/para_akisi_karti.dart' show KilitSatiri;
import 'add_asset_screen.dart';
import 'paywall_screen.dart';
import 'varlik_sayfasi.dart';
import '../l10n/l10n.dart';
import '../widgets/sandik_ikon_gecisi.dart';
import '../widgets/sandik_paylas_dugmesi.dart';
import '../widgets/share_card.dart' show KiyasPaylasKarti, kSandikMarka, showShareSheet;

/// Ortak serisinin arama satırı adındaki ayraç: "Ayşe · tüm portföyü".
/// Üretildiği yer ve adın ilk parçasını okuyan iki yer aynı sabiti kullanır;
/// eskiden üçü ayrı ayrı uzun tire yazıyordu (taste-skill, 2026-10-01).
const _ortakAdAyraci = ' · ';

/// Kilitli çipin yarım sonucu bu oturumda gösterildi mi (Ar-Ge 14 Kas 22:03,
/// YAP 4). Ekran ömrü değil UYGULAMA oturumu: Karşılaştır'ı kapatıp açan
/// ücretsiz kullanıcı aynı teşviki ikinci kez görmesin; sonraki kilitli
/// dokunuşlar bugünkü gibi doğrudan paywall'u açar.
bool _kilitliOnizlemeGosterildi = false;

/// Varlık karşılaştırma — "almadığım şey ne yapardı?"
///
/// Uygulamanın geri kalanı *"bende ne var"* sorusunu yanıtlar; bu ekran
/// **keşif** aracıdır: kullanıcı portföyünde OLMAYAN bir varlığı arayıp
/// elindekilerle aynı grafikte kıyaslar.
///
/// ## Neden yüzde, neden tutar değil
/// Sahip olunmayan bir varlık için alım fiyatı yoktur — "ne kadar
/// kazandın" tanımsızdır. Tanımlı tek ölçü dönem başına göre yüzde
/// değişimdir. Bu aynı zamanda ölçek sorununu da çözer: ₺12'lik bir hisse
/// ile ₺4.800'lük altın ancak normalize edilince aynı grafikte anlamlı
/// görünür. (bkz. [normalizeSeries])
class ComparisonScreen extends ConsumerStatefulWidget {
  /// Ekran açılırken seçili gelecek semboller — varlık detayından
  /// "bununla karşılaştır" akışı için.
  final List<String> initialTickers;

  /// Varlık ekranından gelen ön seçim (`tek_kiyas_yuzeyi`, Sadeleştirme 2
  /// madde 8). Varlık ekranının kendi kıyas seçicisi yerine kıyas BURADA
  /// yapılır; ekran bu varlık seçili açılır, kullanıcı kısayol çipleriyle
  /// ya da aramayla ikinci seriyi ekler.
  ///
  /// Sembol değil VARLIK alınır: seri `FiyatKaynagi.birimVarlik` ile, varlık
  /// ekranının çizgisiyle aynı motor ve aynı para birimi kararıyla gelir
  /// (bkz. [_fetch]). `getSymbolHistory` para birimini TICKER'dan tahmin
  /// eder; TL kote bir emtiayı kurla çarpıp yüzdeye kur hareketini katardı.
  /// Yalnız [varligiAcabilir] olan varlıklar için verilir.
  final Asset? baslangicVarligi;

  /// Açılış dönemi — verilmezse eski varsayılan (3A). Varlık ekranı kendi
  /// seçili dönemini taşır ki kullanıcı aynı pencereye bakmaya devam etsin.
  final SummaryPeriod? baslangicDonemi;

  const ComparisonScreen({
    super.key,
    this.initialTickers = const [],
    this.baslangicVarligi,
    this.baslangicDonemi,
  });

  /// Bu varlık Karşılaştır ekranında bir satır olarak doğru çizilir mi?
  ///
  /// Hayır olanlar: sözleşmeli (mevduat, BES — eğri sözleşmenin
  /// tahakkukudur, sembolü `MEVDUAT:<uuid>` gibi kullanıcıya gösterilemez
  /// ve satırın Al/Sat düğmeleri onlara uymaz), elle fiyatlanan ve "diğer"
  /// (piyasa serisi yok). Bunlarda varlık ekranı kendi seçicisini korur.
  /// Test kancası: verilirse seriler ağdan değil buradan gelir (sembol,
  /// gün → normalize seri). Widget testleri getiri cümlesini ve kilitli çip
  /// önizlemesini gerçek sayıyla sınar; üretimde hep null.
  @visibleForTesting
  static Future<NormalizedSeries?> Function(String ticker, int days)?
      testSeriKaynagi;

  /// Test kancası: kilitli çip önizlemesinin oturum işaretini sıfırlar.
  @visibleForTesting
  static void kilitliOnizlemeyiSifirla() => _kilitliOnizlemeGosterildi = false;

  static bool varligiAcabilir(Asset a) =>
      !a.type.sozlesmeli && !a.isManualPrice && a.type != AssetType.diger;

  @override
  ConsumerState<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends ConsumerState<ComparisonScreen> {
  /// Grafikte çizili semboller. Sıra korunur — renk ataması buna bağlı.
  final List<SymbolHit> _selected = [];

  /// Her sembolün normalize serisi. Sembol eklendiğinde doldurulur.
  final Map<String, NormalizedSeries> _series = {};

  /// Kilitli çipe ilk dokunuşta çekilen serinin dönem getirisi; çizilmez,
  /// çip satırının altında tek satır olur. Dönem değişince düşer.
  ({String ad, double pct})? _kilitliOnizleme;

  /// Odaklanılan serinin anahtarı — `null` ise odak yok.
  ///
  /// Odak bir FİLTRE DEĞİL: diğer seriler soluklaşır ama ekranda KALIR.
  /// Kaldırmak kıyası yok ederdi. Takip listesindeki grafikle aynı sözleşme;
  /// iki ekran aynı jesti aynı sonuçla karşılamalı.
  String? _focused;

  /// Yüklenmekte olan semboller — satırda spinner göstermek için.
  final Set<String> _loading = {};

  /// Veri çekilemeyen semboller — ağ hatası ya da seçilen periyotta iki
  /// noktadan az veri. Kullanıcı boş bir çizgi yerine sebebini görmeli.
  final Set<String> _failed = {};

  /// Açılış dönemi 3A — eski varsayılan korunur (sıra değişse de adla).
  int _periodIdx = SummaryPeriod.ucAy.index;

  /// Grafikte ŞU AN çizili serilerin dönemi. Dönem değişince yeni seriler
  /// hep birlikte gelene kadar eski grafik (eski dönem ekseniyle) soluk
  /// kalır — [_periodIdx] seçicinin, bu grafiğin dönemidir.
  int _cizilenDonemIdx = SummaryPeriod.ucAy.index;

  /// Son dönem değişiminin nesli: art arda iki dokunuşta eski dönemin geç
  /// gelen sonuçları yenisinin üstüne yazılmasın.
  int _donemNesli = 0;

  /// Periyotlar uygulamanın tek dönem kümesinden ([SummaryPeriod]) —
  /// 2026-09-28'e kadar burada GÜNLÜK ve 6A yoktu, 3A yalnızca buradaydı.
  /// Gün değeri `sembolGunu`: GÜNLÜK `getSymbolHistory`'de `1d` aralığıdır.
  /// TÜFE aylık basamaktır; GÜNLÜK'te iki noktası olmaz ve satır "veri yok"
  /// der — uydurma düz çizgi çizilmez.
  ///
  /// YB yok ([SummaryPeriod.sembolDonemleri], gerekçe enum'daki "YB"
  /// notu); ortak dönem YB iken 1Y çizilir ([SummaryPeriod.sembolKarsiligi]).
  static final _periods = <({String label, int days})>[
    for (final p in SummaryPeriod.sembolDonemleri)
      (label: p.label, days: p.sembolGunu),
  ];

  /// Seri renkleri — marka paletinden, birbirinden ayırt edilebilir sırada.
  ///
  /// `gain`/`loss` BİLEREK kullanılmadı: bu grafikte yeşil/kırmızı "kâr/
  /// zarar" anlamına gelmez, yalnızca farklı varlıkları ayırır. Aynı renkleri
  /// kullanmak kullanıcıya yanlış anlam okutur.
  ///
  /// Dördüncü ve beşinci renk eskiden ekrana özgü iki ham değerdi (menekşe
  /// `9B8AFB`, turkuaz `4DD0C7`). Ar-Ge 14 Kas 22:03 #8: `SandikPalette`'te
  /// amber/mavi/altın dışında kâr-zarar anlamı taşımayan ton yok (`danger`
  /// hata kırmızısı, `text*` gri), bu yüzden en yakın iki MARKA tonu
  /// alındı: Yarış ekranının yarışçı paletinden orkide ve nane — o liste de
  /// aynı kuralla seçilmiş ("renk kimlik anlatır, kâr/zarar değil").
  static List<Color> _seriesColors(SandikPalette p) => [
        p.amberFill,
        p.info,
        p.gold,
        Sandik.yarisci[3], // orkide
        Sandik.yarisci[1], // nane
      ];

  /// Odaktaki serinin gerçek mumları (araç çubuğu, 2026-10-10 gece).
  late final _mum = MumYukleyici(
      onDegisti: () {
        if (mounted) setState(() {});
      },
      neden: 'Karsilastir.ohlc');

  @override
  void dispose() {
    _mum.kapat();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final donem = widget.baslangicDonemi;
    if (donem != null) {
      _periodIdx = donem.sembolKarsiligi.index;
      _cizilenDonemIdx = _periodIdx;
      // Tek dönem hafızası: açılışta istenen dönem ortak döneme de yazılır —
      // kullanıcı bu pencereye bakarken öteki yüzeyler de aynısını açar.
      // Sağlayıcı kurulum sırasında değiştirilemez; kareden sonra yazılır.
      Future.microtask(() {
        if (mounted) ref.read(seciliDonemProvider.notifier).state = donem;
      });
    } else {
      // Ortak dönem eski 3A varsayılanının yerine geçer (bayrak
      // `donem_hafizasi` 2026-10-20'de emekliye ayrıldı).
      _periodIdx = ref.read(seciliDonemProvider).sembolKarsiligi.index;
      _cizilenDonemIdx = _periodIdx;
    }
    // Varlık ekranından gelen satır İLK karede seçili olsun: kare sonrasına
    // bırakılsaydı ekran bir kare "kıyaslamak için varlık ekle" boş hâlini
    // gösterirdi. `_add` setState çağırdığı için burada alanlar doğrudan
    // yazılır, yükleme `_load` ile başlar.
    final varlik = widget.baslangicVarligi;
    final baslangicHit = varlik == null
        ? null
        : SymbolHit(
            ticker: varlik.ticker,
            name: varlik.name,
            source: varlik.type.label);
    // Hatırlanan kıyas seti (Ar-Ge 14 Kas 22:03, YAP 2): Premium'da son set
    // aynı sırayla geri gelir; varlık sayfasından gelinmişse o varlık başta,
    // set arkasında, toplam sınıra kırpılır. Ön seçimli açılışta
    // (`initialTickers`) set kurulmaz: çağıran ne istediğini söylemiştir.
    final kayitli = _kiyasSetiHatirlanir && widget.initialTickers.isEmpty
        ? kiyasSetiCoz(ref.read(karsilastirmaSetiProvider),
            ortakIdleri: {
              for (final o in ref.read(activePartnersProvider)) o.id,
            })
        : const <SymbolHit>[];
    _kayitliBaslangicVar =
        baslangicHit != null && kayitli.contains(baslangicHit);
    for (final hit in kiyasSetiAcilisi(
        baslangic: baslangicHit,
        kayitli: kayitli,
        sinir: ref.read(karsilastirmaSeriSiniriProvider))) {
      _selected.add(hit);
      _loading.add(hit.ticker);
      CrashReporter.arkaPlan(_load(hit.ticker),
          reason: hit == baslangicHit
              ? 'comparison_screen.baslangicVarligi'
              : 'comparison_screen.kiyasSeti');
    }
    // Detay ekranından gelen ön seçimler.
    if (widget.initialTickers.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        for (final t in widget.initialTickers) {
          final hits = await SymbolSearchService.instance.search(t);
          final hit = hits.where((h) => h.ticker == t).firstOrNull;
          if (hit != null && mounted) CrashReporter.arkaPlan(_add(hit), reason: 'comparison_screen._add');
        }
      });
    }
  }

  /// Test kancası — arama sayfasını açmadan sembol eklemek için.
  ///
  /// Buton mantığı (Ekle vs Al/Sat) seriden bağımsızdır; testin ağ
  /// çağrısına ya da bottom sheet etkileşimine ihtiyacı yok.
  @visibleForTesting
  Future<void> addForTest(SymbolHit hit) => _add(hit);

  Future<void> _add(SymbolHit hit, {bool satinAlindi = false}) async {
    if (_selected.any((s) => s.ticker == hit.ticker)) return;
    // Beşten fazla seri grafiği okunamaz hale getirir; renk paleti de
    // beş renkte bitiyor. Ücretsizde sınır daha düşük olabilir
    // (`karsilastirmaSeriSiniriProvider`, yalnız paywall açıkken); o zaman
    // dolu grafiğe ekleme isteği paywall'u açar.
    if (!satinAlindi &&
        _selected.length >= ref.read(karsilastirmaSeriSiniriProvider)) {
      if (!_premiumSiniri) return;
      // Satın alma dönüşü okunur (Ar-Ge 22 Kas 1703 #1): kullanıcı seriyi
      // seçip Premium aldıysa aynı seri eklenir, aramayı baştan yapmaz.
      // Sağlayıcı geç güncellenebilir; bu yüzden sınırı yeniden okumak yerine
      // satın alma sonucuna güvenilir, tavan yine `kKarsilastirmaEnFazla`.
      await _satinAlinca(hit);
      return;
    }

    setState(() {
      _selected.add(hit);
      _loading.add(hit.ticker);
      _failed.remove(hit.ticker);
    });
    _kiyasSetiniKaydet();
    await _load(hit.ticker);
  }

  /// Kıyas seti hatırlanır mı: yalnız Premium sınırında (5 seri; paywall
  /// kapalıyken herkes oradadır, 5 seri de herkese açıktır). Ücretsizde set
  /// ne okunur ne yazılır — Premium'dan düşen kullanıcının kayıtlı beşlisi
  /// silinmez, geri dönünce aynen gelir.
  bool get _kiyasSetiHatirlanir =>
      ref.read(karsilastirmaSeriSiniriProvider) >= kKarsilastirmaEnFazla;

  /// Varlık sayfasından gelinen varlık kayıtlı sette de var mıydı. Yoksa o
  /// satır sete YAZILMAZ: varlık sayfasının bağlamıdır (seri de birim varlık
  /// motoruyla çekilir, bkz. [_fetch]); kullanıcının kendi kurduğu kıyas
  /// değildir. Varsa seçimdeki yeriyle yazılır ki açılış onu setten silmesin.
  bool _kayitliBaslangicVar = false;

  void _kiyasSetiniKaydet() {
    if (!_kiyasSetiHatirlanir) return;
    final baslangic = widget.baslangicVarligi?.ticker;
    ref.read(karsilastirmaSetiProvider.notifier).set(kiyasSetiKodla(
        _selected.where((s) => s.ticker != baslangic || _kayitliBaslangicVar)));
  }

  /// Grafik Premium'un sınırında değil, ücretsiz sınırda mı dolu.
  bool get _premiumSiniri =>
      ref.read(karsilastirmaSeriSiniriProvider) < kKarsilastirmaEnFazla;

  /// Ücretsiz sınırda kilitli çipe dokunuş (Ar-Ge 14 Kas 22:03, YAP 4).
  ///
  /// Oturumdaki İLK dokunuşta paywall'dan önce gerçek veri: seri bu dönem
  /// için çekilir ama ÇİZİLMEZ, çip satırının altında "Gram altın bu dönemde
  /// +%9,80…" satırı çıkar (satır paywall'u açar). Seri gelmezse (ağ hatası,
  /// iki noktadan az veri) satır yok, bugünkü gibi doğrudan paywall: uydurma
  /// sayı yerine kilit. Sonraki dokunuşlar doğrudan paywall.
  Future<void> _kilitliCipeDokun(SymbolHit hit) async {
    if (_kilitliOnizlemeGosterildi) {
      await _satinAlinca(hit);
      return;
    }
    _kilitliOnizlemeGosterildi = true;
    final days = _periods[_periodIdx].days;
    NormalizedSeries? norm;
    try {
      norm = await _fetch(hit.ticker, days);
    } catch (_) {
      // `_changePeriod` ile aynı: çekilemeyen seri "veri yok"tur; servis
      // katmanı kendi hatasını zaten bildiriyor.
      norm = null;
    }
    if (!mounted) return;
    final pct = norm?.totalReturnPct;
    if (pct == null || !pct.isFinite || days != _periods[_periodIdx].days) {
      await _satinAlinca(hit);
      return;
    }
    setState(() => _kilitliOnizleme = (ad: hit.name, pct: pct));
  }

  /// Paywall'u açar; `true` yalnız satın alma tamamlandıysa (bulk_add
  /// örneğiyle aynı: `aldi == true` ana sinyal).
  Future<bool> _paywallAc() async {
    CrashReporter.arkaPlan(
        AnalyticsService.instance.logPremiumGateShown(feature: 'compare_series'),
        reason: 'comparison_screen.kapiOlayi');
    final aldi = await PaywallScreen.show(context, source: 'compare_series');
    return aldi == true;
  }

  /// Kilitli çip paywall'u: satın alındıysa önizleme satırı temizlenir ve
  /// dokunulan seri eklenir (sınır sağlayıcıda geç güncellense de `_add`
  /// satın alma sonucuna güvenir).
  Future<void> _satinAlinca(SymbolHit hit) async {
    if (!await _paywallAc() || !mounted) return;
    setState(() => _kilitliOnizleme = null);
    if (_selected.length >= kKarsilastirmaEnFazla) return;
    await _add(hit, satinAlindi: true);
  }

  Future<void> _load(String ticker) async {
    final days = _periods[_periodIdx].days;
    final norm = await _fetch(ticker, days);

    if (!mounted) return;
    // Bu arada dönem değiştiyse sonuç eski döneme ait — `_changePeriod`
    // kendi sonuçlarını toplu yazar.
    if (days != _periods[_periodIdx].days) return;
    setState(() {
      _loading.remove(ticker);
      if (norm == null) {
        _failed.add(ticker);
        _series.remove(ticker);
      } else {
        _failed.remove(ticker);
        _series[ticker] = norm;
      }
    });
  }

  Future<NormalizedSeries?> _fetch(String ticker, int days) async {
    final testKaynagi = ComparisonScreen.testSeriKaynagi;
    if (testKaynagi != null) return testKaynagi(ticker, days);
    // Varlık ekranından gelen varlık BİRİM serisiyle çizilir — bkz.
    // [ComparisonScreen.baslangicVarligi]. Pencere motoru portföy serisiyle
    // aynı (`getPortfolioHistory`), yani grafikteki öteki satırlarla aynı
    // eksene oturur.
    final varlik = widget.baslangicVarligi;
    if (varlik != null && ticker == varlik.ticker) {
      return normalizeSeries(await HistoryService.instance
          .getPortfolioHistory([FiyatKaynagi.birimVarlik(varlik)], days));
    }

    // Portföy serileri piyasada kote DEĞİLDİR — lot'lardan hesaplanır.
    // Bu yüzden sembol geçmişi yerine portföy geçmişi yolundan geçerler.
    // TÜFE de kote değil: TÜİK tablosundan aylık basamak.
    final raw = PortfolioSeries.isPortfolio(ticker)
        ? await _loadPortfolioSeries(ticker, days)
        : TufeSeries.isTufe(ticker)
            ? await _loadTufeSeries(days)
            : await HistoryService.instance
                .getSymbolHistory(ticker, periodDays: days);
    return normalizeSeries(raw);
  }

  /// Portföy serisini lot'lardan hesaplar.
  ///
  /// `getPortfolioHistory` TL cinsinden TOPLAM DEĞER döner; [normalizeSeries]
  /// bunu dönem başına göre yüzdeye çevirir. Böylece portföy, tek bir hisse
  /// ile aynı düzlemde kıyaslanabilir.
  ///
  /// **Sahiplik sınırı korunur.** `PortfolioPerformanceScreen`'deki ile aynı
  /// kural: "Birlikte" görünümünde kendi lot'larım ile ortağınkiler AYNI
  /// listede akar ama `getPortfolioHistory` her lot'un kendi `addedDate` ve
  /// alım/satım geçmişini ayrı yorumlar. Burada ek bir aggregate YAPILMAZ —
  /// aynı ticker'ın iki sahipteki lot'unu tek havuzda toplamak kâr/zarar
  /// hesabını bozar (bkz. aggregatePositionsByOwner).
  Future<Map<int, double>> _loadPortfolioSeries(String ticker, int days) async {
    final pState = ref.read(portfolioProvider).valueOrNull;
    if (pState == null) return const {};

    final partnerMap =
        ref.read(allPartnerAssetsProvider).valueOrNull ?? const {};

    final List<Asset> assets;
    if (ticker == PortfolioSeries.mine) {
      assets = pState.assets;
    } else if (ticker == PortfolioSeries.together) {
      assets = [pState.assets, ...partnerMap.values].expand((l) => l).toList();
    } else {
      final pid = PortfolioSeries.partnerIdOf(ticker);
      assets = pid == null ? const [] : (partnerMap[pid] ?? const []);
    }

    // Mezar taşları ve yumuşak silinmiş lot'lar grafiğe girmez — silinen
    // varlık hiç olmamış sayılır (performans ekranındaki `keep` ile aynı).
    final active = assets.where((a) => a.isActive).toList();
    if (active.isEmpty) return const {};

    return HistoryService.instance.getPortfolioHistory(active, days);
  }

  /// TÜFE endeksini dönem penceresinde BASAMAKLI noktalar olarak döndürür.
  ///
  /// Kural ve gerekçesi `InflationService.pencereSerisi`'nde — saf olduğu
  /// için orada testlenebiliyor; burada yalnızca veri çekilir.
  Future<Map<int, double>> _loadTufeSeries(int days) async {
    final endeks = await InflationService.instance.indexSeries();
    return InflationService.pencereSerisi(endeks, DateTime.now(), days);
  }

  void _remove(String ticker) {
    setState(() {
      _selected.removeWhere((s) => s.ticker == ticker);
      _series.remove(ticker);
      _loading.remove(ticker);
      _failed.remove(ticker);
      // Odak silinen seride kalırsa grafik "bir şeye odaklı" görünür ama
      // hiçbir çizgi tam renkte olmaz — hepsi soluk kalır.
      if (_focused == ticker) _focused = null;
    });
    _kiyasSetiniKaydet();
  }

  /// Periyot değişince TÜM seriler yeniden çekilir — normalize referansı
  /// (dönem başı) değiştiği için eski yüzdeler geçersizdir.
  ///
  /// Eski seriler yenileri gelene kadar SOLUK kalır ve yeniler hep BİRLİKTE
  /// yazılır (animasyon denetimi 2026-10-01): eskiden `_series.clear()`
  /// grafiği iskelete düşürüyor, çizgiler sonra tek tek sıfırdan çiziliyordu
  /// — `LineChart` morfu kayboluyordu. İki dönemin serisi aynı eksende hiç
  /// karışmaz: yazma tek `setState`.
  /// Seçiciden dönem seçimi (tek dönem hafızası). Ortak döneme yazma
  /// `_changePeriod` alanı güncelledikten SONRA yapılır ki
  /// [build]'deki dinleyici değişikliği kendi seçimimiz olarak tanıyıp
  /// ikinci kez çekmesin.
  void _donemSec(int idx) {
    CrashReporter.arkaPlan(_changePeriod(idx),
        reason: 'comparison_screen._donemSec');
    ref.read(seciliDonemProvider.notifier).state =
        SummaryPeriod.sembolDonemleri[idx];
  }

  Future<void> _changePeriod(int idx) async {
    final nesil = ++_donemNesli;
    final days = _periods[idx].days;
    final hedefler = _selected.map((s) => s.ticker).toList();
    setState(() {
      _periodIdx = idx;
      _loading.addAll(hedefler);
      // Önizleme eski dönemin sayısıdır; yeni dönemde yanlış okunurdu.
      _kilitliOnizleme = null;
    });
    final sonuclar = await Future.wait(hedefler.map((t) async {
      try {
        return await _fetch(t, days);
      } catch (_) {
        return null;
      }
    }));
    if (!mounted || nesil != _donemNesli) return;
    setState(() {
      _cizilenDonemIdx = idx;
      _series.clear();
      for (var i = 0; i < hedefler.length; i++) {
        final t = hedefler[i];
        // Bu arada kaldırılan sembol geri gelmesin.
        if (!_selected.any((s) => s.ticker == t)) continue;
        _loading.remove(t);
        final norm = sonuclar[i];
        if (norm == null) {
          _failed.add(t);
        } else {
          _failed.remove(t);
          _series[t] = norm;
        }
      }
    });
  }

  /// Grafik eski dönemin serisini gösterirken yenisi bekleniyor mu.
  bool get _donemBekliyor => _cizilenDonemIdx != _periodIdx;

  @override
  Widget build(BuildContext context) {
    final p = context.c;
    // Tek dönem hafızası: ortak dönem başka yüzeyde (bu ekranın üstünde
    // açılan varlık sayfası gibi) değişirse bu ekran da o döneme geçer.
    ref.listen<SummaryPeriod>(seciliDonemProvider, (_, yeni) {
      final idx = yeni.sembolKarsiligi.index;
      if (idx != _periodIdx) {
        CrashReporter.arkaPlan(_changePeriod(idx),
            reason: 'comparison_screen.ortakDonem');
      }
    });

    return Scaffold(
      backgroundColor: p.background,
      appBar: SandikAppBar(
        title: 'Karşılaştır',
        actions: [_paylasDugmesi()],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _periodSelector(p),
            Expanded(
              child: SandikYenile(
                  color: p.amberText,
                  // Periyot değişimiyle aynı yol: tüm seriler yeniden çekilir.
                  onRefresh: () => _changePeriod(_periodIdx),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context), 8, SandikSpace.screenH(context), 24),
                    children: [
                      _chartCard(p),
                      _siralamaCumlesi(p),
                      const SizedBox(height: 16),
                      _selectionList(p),
                      const SizedBox(height: 12),
                      _addButton(p),
                      const SizedBox(height: 12),
                      _benchmarkChips(p),
                      const SizedBox(height: 16),
                      _disclaimer(p),
                    ],
                  )),
            ),
          ],
        ),
      ),
    );
  }

  // ── Paylaş ────────────────────────────────────────────────────────────────

  /// "Kıyası paylaş" (Ar-Ge 7 Kas 04:03, YAP 1). Premium DEĞİL: paylaşım
  /// uygulamanın kendini tanıttığı yoldur; kıyası kilitlemek o yolu da
  /// kilitlerdi. Ortak paylaş düğmesi (`SandikPaylasDugmesi`: 44 pt, gri
  /// simge, tooltip = erişilebilirlik etiketi) app bar'ın tek eylemi.
  ///
  /// Kıyasta iki serinin verisi yokken ya da dönem değişip yeni seriler
  /// beklenirken düğme KAPALI (gizli değil — app bar'ın yerleşimi oynamaz):
  /// eski dönemin yüzdesini yeni dönemin adıyla paylaşmak yanlış olurdu.
  Widget _paylasDugmesi() {
    final paylasim = _donemBekliyor
        ? null
        : kiyasPaylasimiKur(
            secili: _selected, seriler: _series, etiket: _displayTicker);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: SandikSpace.sm),
      child: SandikPaylasDugmesi(
        tooltip: context.l10n.kiyasPaylasTooltip,
        hiza: Alignment.center,
        onPressed: paylasim == null ? null : () => _paylas(paylasim),
      ),
    );
  }

  Future<void> _paylas(KiyasPaylasimi k) {
    final l = context.l10n;
    final donem = SummaryPeriod.fromIndex(_cizilenDonemIdx);
    final donemAdi = donemEtiketi(l, donem.label);
    // Tarih gün-ay-yıl, dönem özeti kartıyla aynı biçim (`ozet_yan_veri`).
    // Gün içi kıyasta iki uç aynı gündür; "7 Kas – 7 Kas" yerine tek tarih.
    final f = DateFormat('d MMM yyyy', 'tr_TR');
    final bas = f.format(k.baslangic);
    final bit = f.format(k.bitis);
    final aralik = bas == bit ? bit : l.shareCardRange(bas, bit);
    final baslik = l.kiyasPaylasKartBaslik(donemAdi);
    return showShareSheet(
      context,
      kart: KiyasPaylasKarti(
        baslik: baslik,
        tarihAraligi: aralik,
        satirlar: k.satirlar,
      ),
      not: l.kiyasPaylasNot,
      sayfaBasligi: l.kiyasPaylasTooltip,
      metin: l.kiyasPaylasMetni(
        donemAdi,
        k.ozetSatiri,
        Magaza.indirBaglantisi(kaynak: 'share_card', kampanya: 'kiyas'),
      ),
      subject: '$kSandikMarka · $baslik',
      analyticsPeriod: 'kiyas_${donem.name}',
    );
  }

  // ── Periyot seçici ────────────────────────────────────────────────────────

  /// Ortak [DonemSecici] (tek görünüş, 2026-09-28). Eski amber dolgulu
  /// şerit yalnızca bu ekrandaydı ve ham `fontSize` taşıyordu.
  Widget _periodSelector(SandikPalette p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          SandikSpace.md, SandikSpace.sm, SandikSpace.md, 0),
      child: DonemSecici(
        donemler: SummaryPeriod.sembolDonemleri,
        secili: _periodIdx,
        onSec: _donemSec,
      ),
    );
  }

  // ── Grafik ────────────────────────────────────────────────────────────────

  /// İskelet → grafik çapraz solar (2026-10-14).
  Widget _chartCard(SandikPalette p) => SandikYuklemeGecisi(
        yukleniyor: _selected.isNotEmpty && _series.isEmpty,
        iskelet: const SandikSkeletonChart(height: 260),
        icerik: (_) => _chartCardHam(p),
      );

  Widget _chartCardHam(SandikPalette p) {
    if (_selected.isEmpty) return _emptyState(p);

    if (_series.isEmpty) {
      return const SandikSkeletonChart(height: 260);
    }
    final bekliyor = _donemBekliyor;

    final colors = _seriesColors(p);

    // Renk SEÇİM sırasından gelir, çizim sırasından değil: bir sembol
    // yüklenirken diğerleri çizilirse renkler yer değiştirmemeli.
    int seciliIndeks(String ticker) =>
        _selected.indexWhere((s) => s.ticker == ticker);

    final kat = _katman();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (kat != null) ...[
          kat.cubuk,
          if (kat.hedefAdi case final ad?)
            Padding(
              padding: const EdgeInsets.only(
                  top: SandikSpace.xs, bottom: SandikSpace.xs),
              child: Text(
                context.l10n.cmpKatmanHedefi(ad),
                textAlign: TextAlign.end,
                style:
                    context.t.labelSmall?.copyWith(color: context.c.text58),
              ),
            )
          else
            const SizedBox(height: SandikSpace.sm),
        ],
        AnimatedOpacity(
      // Eski dönem soluk: sayılar tazeleniyor (bkz. [_changePeriod]).
      opacity: bekliyor ? 0.5 : 1,
      duration: SandikMotion.stateOf(context),
      curve: SandikMotion.enter,
      child: Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      decoration: context.surfaceCard(),
      child: PercentComparisonChart(
        series: _series,
        periodDays: _periods[_cizilenDonemIdx].days,
        // Seçim sırası korunur — kullanıcının eklediği sıra grafikteki
        // katman sırasıyla aynı olsun.
        order: _selected.map((s) => s.ticker).toList(),
        focused: _focused,
        onFocusChanged: (k) => setState(() => _focused = k),
        height: 260,
        colorOf: (key) {
          final i = seciliIndeks(key);
          return colors[(i < 0 ? 0 : i) % colors.length];
        },
        labelOf: (key) {
          final i = seciliIndeks(key);
          return i < 0 ? key : _displayTicker(_selected[i]);
        },
        steppedKeys: {
          for (final s in _selected)
            if (TufeSeries.isTufe(s.ticker)) s.ticker,
        },
        katman: kat?.katman,
        // Dönem ya da sıklık değişince yakınlaştırma sıfırlanır.
        sifirlamaAnahtari:
            '${_periods[_cizilenDonemIdx].days}|${kat?.aralik?.name}',
      ),
      ),
    ),
      ],
    );
  }

  // ── Araç çubuğu (yasin 2026-10-10 gece: "bu 3 ekran tutarlı olmalı") ──

  /// Katmanların uygulanacağı seri: odaktaki seri; odak yoksa ilk VARLIK
  /// serisi. Portföy ve TÜFE birer varlık değil (mumu, kotasyonu yok).
  SymbolHit? _katmanHedefi() {
    final adaylar = _focused == null
        ? _selected
        : _selected.where((s) => s.ticker == _focused);
    for (final h in adaylar) {
      if (_series[h.ticker] != null &&
          VarlikKimligi.fromSymbolHit(h) != null) {
        return h;
      }
    }
    return null;
  }

  /// Araç çubuğu ve odaktaki serinin katmanları — varlık detayı ve varlık
  /// sayfasıyla aynı çipler ve aynı tercihler ([GrafikAracCubugu]).
  ///
  /// Karşılaştır'a özgü varsayılanlar (artifact'te yazılı):
  ///  · Katmanlar TEK seriye uygulanır — odaktaki, yoksa ilk varlık.
  ///    Beş serinin mumu ve ortalaması aynı eksende okunmaz. Hangi seri
  ///    olduğu çubuğun altında yazar (yalnız renkle anlam yok, HIG).
  ///  · LOG yok: eksen dönem başına göre yüzde, eksi değerin logaritması
  ///    tanımsız.
  ///  · `ƒx` yok: kendi göstergen fiyat ölçeğinde çalışır (ATR, VWAP gibi
  ///    mutlak değerler); yüzde eksenine oturmaz. Varlık sayfasında var.
  ///  · Mumlar ve ortalamalar yüzde uzayında: aynı seri, aynı taban
  ///    (dönemin ilk fiyatı) — çizgiyle birebir hizalı.
  ///
  /// Görünürlük varlık detayıyla aynı: herkese (yasin 2026-10-11, bayraksız),
  /// sade Başlangıç'ta yok; görünmüyorsa ekran BİREBİR eskisi.
  ({Widget cubuk, YuzdeKatmani? katman, String? hedefAdi, MumAraligi? aralik})?
      _katman() {
    final gorunur = ref.watch(seviyeGorunurlukProvider).grafikAraclari;
    if (!gorunur) return null;
    final ma20On = ref.watch(chartMA20Provider);
    final mumOn = ref.watch(chartCandleProvider);
    final ema50On = ref.watch(chartEma50Provider);
    final ema200On = ref.watch(chartEma200Provider);

    final hedef = _katmanHedefi();
    final norm = hedef == null ? null : _series[hedef.ticker];
    final kimlik = hedef == null ? null : VarlikKimligi.fromSymbolHit(hedef);
    MumAraligi? aralik;
    double? pencere;
    var gecerli = const <MumAraligi>[];
    var kapanistan = false;
    YuzdeKatmani? katman;
    if (hedef != null && norm != null && kimlik != null) {
      final keys = norm.points.keys.toList()..sort();
      final spots = [
        for (final k in keys) FlSpot(k.toDouble(), norm.points[k]!),
      ];
      final a = FiyatKaynagi.gozlemVarligi(
        ticker: kimlik.ticker,
        type: kimlik.type,
        currency: kimlik.currency,
        subCategory: kimlik.subCategory,
        name: kimlik.name,
      );
      kapanistan = !FiyatKaynagi.mumKaynagi(a).gercekOhlc;
      final gun = _periods[_cizilenDonemIdx].days;
      final gunIci = gun <= 1;
      final bas = keys.isEmpty
          ? DateTime.now()
          : DateTime.fromMillisecondsSinceEpoch(keys.first);
      final son = DateTime.now();
      final span =
          gunIci ? 1440.0 : son.difference(bas).inMinutes.toDouble();
      pencere = span;
      // Sıklık ve çubuklar — varlık detayı ve varlık sayfasıyla aynı kural
      // (`aralikGerekli`, 2026-10-11): mum ya da bir ortalama açıkken seçili
      // sıklığın gerçek çubukları ısınmayla istenir, ortalamalar onlardan.
      final gerekli = spots.length >= 2 &&
          aralikGerekli(
              mum: mumOn, ma20: ma20On, ema50: ema50On, ema200: ema200On);
      if (gerekli) {
        aralik = etkinAralik(a, span, secilenMumAraligi(ref, span));
        gecerli = gecerliAraliklar(a, span);
      }
      final ar = aralik;
      final tumBarlar = ar == null
          ? null
          : _mum.mumlar(
              a: a,
              aralik: ar,
              bas: bas,
              son: son,
              canliBirim: norm.lastPrice,
              gunIci: gunIci,
              isinma: kEmaUzun,
            );
      final yolda = tumBarlar == null && ar != null && _mum.bekliyor;
      final basMs = bas.millisecondsSinceEpoch;
      // Yüzde uzayı: aynı seri, aynı taban (dönemin ilk fiyatı) — çizgiyle
      // birebir hizalı. Ortalama HAM fiyattan alınır, sonra yüzdeye taşınır
      // (doğrusal dönüşüm, sonuç aynı; ısınma çubukları tabana göre de doğru).
      final taban = norm.firstPrice;
      double yuzde(double v) => (v / taban - 1) * 100;

      List<FlSpot> ortalama(int periyot, OrtalamaTuru tur) {
        if (tumBarlar != null && ar != null && taban > 0) {
          return [
            for (final p in cubukOrtalamasi(tumBarlar,
                aralik: ar, periyot: periyot, tur: tur, gorunurBasMs: basMs))
              FlSpot(p.x, yuzde(p.y)),
          ];
        }
        if (yolda) return const [];
        if (tur == OrtalamaTuru.ustel) {
          return emaNoktalari(spots, periyot: periyot);
        }
        if (spots.length < periyot) return const [];
        final sma = TechnicalAnalysisService.smaSeries(
            [for (final s in spots) s.y], periyot);
        return [
          for (var i = 0; i < sma.length; i++)
            if (!sma[i].isNaN) FlSpot(spots[i].x, sma[i]),
        ];
      }

      final ortalamalar = <FiyatOrtalamasi>[
        if (ma20On)
          FiyatOrtalamasi(
            spots: ortalama(20, OrtalamaTuru.basit),
            cizgiRengi: context.c.text58,
            kesikli: true,
          ),
        for (final (acik, periyot, renk) in [
          (ema50On, kEmaKisa, context.c.gain),
          (ema200On, kEmaUzun, context.c.loss),
        ])
          if (acik)
            FiyatOrtalamasi(
                spots: ortalama(periyot, OrtalamaTuru.ustel),
                cizgiRengi: renk),
      ];
      var mumlar = const <Mum>[];
      if (mumOn && spots.length >= 2) {
        final barlar = (tumBarlar == null || ar == null)
            ? null
            : donemCubuklari(tumBarlar, ar, basMs);
        mumlar = (barlar != null && barlar.length >= 2 && ar != null && taban > 0)
            ? grafikMumlari([
                for (final b in barlar)
                  OhlcBar(
                    t: b.t,
                    acilis: yuzde(b.acilis),
                    enYuksek: yuzde(b.enYuksek),
                    enDusuk: yuzde(b.enDusuk),
                    kapanis: yuzde(b.kapanis),
                    hacim: b.hacim,
                  ),
              ], aralik: ar, baslangicMs: 0, birimMs: 1)
            : mumlariGrafikUzayinda(spots, baslangicMs: 0, birimMs: 1);
      }
      katman = YuzdeKatmani(
          anahtar: hedef.ticker, ortalamalar: ortalamalar, mumlar: mumlar);
    }
    return (
      cubuk: GrafikAracCubugu(
        katmanlar: true,
        ma20Acik: ma20On,
        mumAcik: mumOn,
        ema50Acik: ema50On,
        ema200Acik: ema200On,
        aralik: aralik,
        gecerliAraliklar: gecerli,
        pencereDakika: pencere,
        kapanistan: kapanistan,
      ),
      katman: katman,
      hedefAdi: hedef == null ? null : _displayTicker(hedef),
      aralik: aralik,
    );
  }

  Widget _emptyState(SandikPalette p) {
    return Container(
      height: 280,
      decoration: context.surfaceCard(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.insights_rounded, size: 40, color: p.text36),
          const SizedBox(height: 12),
          Text(context.l10n.addAssetsToCompare,
              style: context.t.titleMedium?.copyWith(color: p.text58)),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              context.l10n.addAssetsToCompareBody,
              textAlign: TextAlign.center,
              style: context.t.titleSmall
                  ?.copyWith(color: p.text36, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  // ── Sıralama cümlesi ──────────────────────────────────────────────────────

  /// "Bu dönemde sıralama" (Ar-Ge 14 Kas 22:03, YAP 3): grafiğin altında tek
  /// cümle, Premium'da ve getirisi olan en az üç seride. Kural ve metin
  /// `kiyas_siralamasi.dart`'ta; burada yalnız rozetlerle AYNI sayılar
  /// (`_series`) verilir. Dönem değişirken eski dönemin sayısı yeni dönemin
  /// seçicisi altında okunmasın diye cümle yeni seriler gelene kadar susar.
  Widget _siralamaCumlesi(SandikPalette p) {
    if (_donemBekliyor ||
        ref.watch(karsilastirmaSeriSiniriProvider) < kKarsilastirmaEnFazla) {
      return const SizedBox.shrink();
    }
    final siralama = kiyasSiralamasiKur([
      for (final h in _selected)
        if (_series[h.ticker] case final norm?)
          (ticker: h.ticker, ad: _cumleAdi(h), pct: norm.totalReturnPct),
    ]);
    if (siralama == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: SandikSpace.md),
      child: Text(
        siralama.cumle(context.l10n),
        style: context.t.bodyMedium?.copyWith(color: p.text58),
      ),
    );
  }

  /// Cümledeki ad: hazır çiplerin okunur adı ("BIST 100", "Gram altın",
  /// "TÜFE"), yoksa satır başlığı. Satırdaki "TÜFE (aylık)" ayracı cümlede
  /// gürültü olurdu.
  String _cumleAdi(SymbolHit hit) =>
      _benchmarks.where((b) => b.ticker == hit.ticker).firstOrNull?.name ??
      _displayTicker(hit);

  // ── Seçili varlık listesi ─────────────────────────────────────────────────

  Widget _selectionList(SandikPalette p) {
    if (_selected.isEmpty) return const SizedBox.shrink();
    final colors = _seriesColors(p);
    final owned = _ownedTickers();

    return Column(
      children: [
        for (var i = 0; i < _selected.length; i++)
          _selectionRow(
            p,
            _selected[i],
            colors[i % colors.length],
            // Portföy serilerine bu rozet takılmaz: "Portföyüm" satırına
            // "Portföyümde" yazmak anlamsız tekrar olurdu.
            !PortfolioSeries.isPortfolio(_selected[i].ticker) &&
                owned.contains(_selected[i].ticker),
          ),
      ],
    );
  }

  Widget _selectionRow(
      SandikPalette p, SymbolHit hit, Color color, bool isOwned) {
    final norm = _series[hit.ticker];
    final isLoading = _loading.contains(hit.ticker);
    final isFailed = _failed.contains(hit.ticker);
    final buOdakta = _focused == hit.ticker;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: SandikSpace.smd),
      decoration: context.surfaceCard().copyWith(
            // Odaktaki satır kenarlığıyla da işaretlenir — grafikteki
            // solukluk tek başına hangi satırın odakta olduğunu söylemez.
            border: buOdakta ? Border.all(color: color, width: 1.5) : null,
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Renk şeridi + varlık adı, seriye ODAKLANMA hedefidir —
              // takip listesindeki lejant çipleriyle aynı sözleşme.
              //
              // Hedef bilinçli olarak GENİŞ: yalnızca 3px'lik renk şeridi
              // dokunulabilir olsaydı nişan almak zorlaşırdı ve HIG'in 44pt
              // kuralı çiğnenirdi (bkz. `touch_target_size_test`). Satırın
              // adı taşıyan bütün sol yarısı hedeftir.
              Expanded(
                child: SandikTappable(
                  semanticLabel: buOdakta
                      ? '${_displayTicker(hit)} odağını kaldır'
                      : '${_displayTicker(hit)} serisine odaklan',
                  onTap: () => setState(() => _focused =
                      yeniOdak(mevcut: _focused, dokunulan: hit.ticker)),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Container(width: 3, height: 30, color: color),
                        const SizedBox(width: SandikSpace.smd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(_displayTicker(hit),
                                        overflow: TextOverflow.ellipsis,
                                        style: context.t.titleMedium?.copyWith(
                                            color: p.text90,
                                            fontWeight: FontWeight.w600)),
                                  ),
                                  if (isOwned) ...[
                                    const SizedBox(width: SandikSpace.sm),
                                    // Kullanıcının sahip olduğu varlıklar işaretlenir:
                                    // grafikte "benim" ile "olsaydı" ayrımı kritik.
                                    // 9 → 11 pt (HIG alt sınırı, 2026-10-20).
                                    // Dar kartta sembolle yeri paylaşır;
                                    // sığmazsa üç noktayla kısalır, taşmaz.
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: SandikSpace.sm, vertical: SandikSpace.xs),
                                        decoration: BoxDecoration(
                                          color: p.amberFill
                                              .withValues(alpha: 0.18),
                                          borderRadius: BorderRadius.circular(
                                              SandikRadius.sm),
                                        ),
                                        child: Text(context.l10n.inMyPortfolio,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: context.t.labelLarge
                                                ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color: p.amberText)),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Text(hit.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.t.bodySmall
                                      ?.copyWith(color: p.text58)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (isLoading)
                const CustomLoadingIndicator(size: 16)
              else if (isFailed)
                Text(context.l10n.noDataShort,
                    style: context.t.bodySmall?.copyWith(color: p.text36))
              else if (norm != null)
                _returnBadge(p, norm.totalReturnPct),
              // Varlık sayfası: bu varlığın kendi fiyat grafiği ve dönem
              // istatistikleri (kullanıcı isteği, 2026-09-28: "karşılaştır
              // menüsünde de varlığın detayını izlemek isteyecekler").
              // Portföy serileri ve TÜFE birer varlık değil; ikon çıkmaz.
              if (VarlikKimligi.fromSymbolHit(hit) case final kimlik?)
                IconButton(
                  tooltip: context.l10n.vsOpenDetailSemantics(_displayTicker(hit)),
                  icon: Icon(Icons.insights_rounded, size: 18, color: p.text58),
                  onPressed: () => showVarlikSayfasi(context, kimlik),
                ),
              // `VisualDensity.compact` kaldırıldı (HIG denetimi 2026-10-10):
              // M3'te dokunma hedefini 48'den 40'a indiriyordu, 44 altı.
              IconButton(
                tooltip: context.l10n.removeWord,
                icon: Icon(Icons.close_rounded, size: 18, color: p.text36),
                onPressed: () => _remove(hit.ticker),
              ),
            ],
          ),
          _actionRow(p, hit),
        ],
      ),
    );
  }

  /// Satır altındaki işlem butonları.
  ///
  /// Portföy serilerinde gösterilmez — "Portföyüm"ü satın almak anlamsız.
  /// Sahip olunan varlıkta **Al / Sat**, olmayanda **Ekle** çıkar.
  Widget _actionRow(SandikPalette p, SymbolHit hit) {
    if (PortfolioSeries.isPortfolio(hit.ticker)) {
      return const SizedBox.shrink();
    }

    // Portföy henüz yüklenmediyse HİÇBİR buton gösterilmez.
    //
    // Düzeltilen hata: `valueOrNull` yükleme sırasında null döner ve
    // `_positionFor` da null verir — yani sahip OLUNAN bir varlıkta bile
    // "Portföyüme ekle" çıkıyordu. Kullanıcı ona basıp zaten sahip olduğu
    // varlık için ikinci bir kayıt açardı. Yükleme bitene kadar beklemek
    // yanlış butonu göstermekten iyidir.
    if (ref.watch(portfolioProvider).valueOrNull == null) {
      return const SizedBox.shrink();
    }

    final pos = _positionFor(hit.ticker);

    if (pos == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _openAdd(hit),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(context.l10n.addToMyPortfolio),
            style: OutlinedButton.styleFrom(
              foregroundColor: p.amberText,
              side: BorderSide(color: p.hairline),
              padding: const EdgeInsets.symmetric(vertical: 8),
              textStyle: context.t.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: _miniAction(
              label: 'Al',
              icon: Icons.trending_up_rounded,
              // Dolgu üstündeki mürekkep `onStatus` — `text90` renkli
              // zeminde iki temada da kırılıyor (bkz. portfolio_screen).
              background: p.gain,
              foreground: p.onStatus,
              onPressed: () => _openAdjust(pos, QuickAdjustMode.add),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _miniAction(
              label: 'Sat',
              icon: Icons.trending_down_rounded,
              background: p.loss.withValues(alpha: 0.85),
              foreground: p.onStatus,
              onPressed: () => _openAdjust(pos, QuickAdjustMode.remove),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniAction({
    required String label,
    required IconData icon,
    required Color background,
    required Color foreground,
    required VoidCallback onPressed,
  }) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 15),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        padding: const EdgeInsets.symmetric(vertical: 8),
        textStyle:
            context.t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  /// Satırda gösterilecek etiket.
  ///
  /// Portföy serilerinin sanal ticker'ı (`PORTFOLIO:MINE`) kullanıcıya
  /// gösterilmez; TEFAS öneki de gereksiz gürültüdür — fon kodu yeter.
  String _displayTicker(SymbolHit hit) {
    if (hit.ticker == PortfolioSeries.mine) return 'Portföyüm';
    if (hit.ticker == PortfolioSeries.together) return 'Birlikte';
    if (PortfolioSeries.partnerIdOf(hit.ticker) != null) {
      return hit.name.split(_ortakAdAyraci).first;
    }
    // "Aylık" etikette DURUR: basamağın neden basamak olduğunu söyler.
    if (TufeSeries.isTufe(hit.ticker)) return 'TÜFE (aylık)';
    return hit.ticker.replaceFirst('TEFAS:', '');
  }

  /// Getiri rozeti — yön renkle BİRLİKTE ok işareti taşır (renk körlüğü).
  Widget _returnBadge(SandikPalette p, double pct) {
    final isPos = pct >= 0;
    final color = isPos ? p.gain : p.loss;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Yön işareti 9 → 11 pt (HIG alt sınırı, 2026-10-20); yön ayrıca
        // işaretle de okunur, yalnız renkle değil.
        Text(isPos ? '▲' : '▼',
            style: context.t.bodySmall?.copyWith(color: color)),
        const SizedBox(width: SandikSpace.xs),
        Text(
          fmtPct(pct.abs(), digits: 2),
          // w700 → w600: unslop ağırlık tavanı (Ar-Ge 14 Kas 22:03 #8).
          style: context.t.bodyMedium
              ?.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  /// Kullanıcının portföyündeki ticker'lar — "Portföyümde" rozeti için.
  Set<String> _ownedTickers() {
    final state = ref.read(portfolioProvider).valueOrNull;
    if (state == null) return const {};
    return state.activeAssets
        .map((a) => a.ticker.toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet();
  }

  /// Sembolden varlık türünü çıkarır — `AddAssetScreen` prefill'i için.
  ///
  /// Ticker formatı türü belli eder: `.IS` BIST hissesi, `TEFAS:` fon,
  /// `ALTIN_` altın ürünü, `TRY=X` döviz. Kalanlar (emtia vadelileri)
  /// emtia sayılır.
  static AssetType _typeOf(String ticker) {
    if (ticker.startsWith('TEFAS:')) return AssetType.fon;
    if (ticker.startsWith(kriptoOneki)) return AssetType.kripto;
    // Eurobond (seri denetimi 2026-10-08): emtiaya düşseydi ekleme formu
    // tahvili "Emtia" olarak, sembolü serbest metin diye açardı. Form
    // eurobond türünde açılır; tahvil katalogdan seçilir.
    if (FiyatKaynagi.eurobondMu(ticker)) return AssetType.eurobond;
    if (ticker.startsWith('ALTIN_')) return AssetType.altin;
    if (ticker.endsWith('TRY=X')) return AssetType.doviz;
    if (ticker.endsWith('.IS')) return AssetType.hisse;
    // ABD kataloğundaki sembol (bayrak `abd_hisse`) hissedir; ekleme formu
    // onu ABD pazarı + USD ile açar. Bayrak kapalıyken arama ABD sonucu
    // getirmez, bu dal hiç işlemez.
    if (RemoteConfigService.instance.abdHisse &&
        abdHisseleri.containsKey(ticker)) {
      return AssetType.hisse;
    }
    return AssetType.emtia;
  }

  /// Portföyde bu ticker'a ait pozisyon (varsa) — Al/Sat için gerekir.
  ///
  /// `aggregatePositions` kullanılır: al/sat lot'ları netlenir, böylece
  /// "Sat" diyaloğu doğru miktarı görür. Ortak lot'ları BURAYA girmez —
  /// kullanıcı yalnızca kendi pozisyonunu satabilir.
  Position? _positionFor(String ticker) {
    final state = ref.read(portfolioProvider).valueOrNull;
    if (state == null) return null;
    final mine = state.activeAssets
        .where((a) => a.ticker.toUpperCase() == ticker.toUpperCase())
        .toList();
    if (mine.isEmpty) return null;
    final positions = aggregatePositions(mine);
    if (positions.isEmpty) return null;
    // Aynı ticker tek pozisyona düşer; yine de net miktarı sıfır olan
    // (tamamı satılmış) pozisyon "sahip" sayılmamalı.
    final pos = positions.first;
    return pos.totalQuantity > 0 ? pos : null;
  }

  /// Portföyde olmayan varlığı ekleme akışı.
  ///
  /// Dönüşte seri YENİDEN ÇEKİLİR: kullanıcı varlığı eklediyse artık
  /// "Portföyümde" rozetini hak eder ve portföy serileri de değişmiştir.
  Future<void> _openAdd(SymbolHit hit) async {
    if (DemoModu.yazmaKapisi('varlik_ekle')) return; // Demo (F1).
    await pushGuarded(
      context,
      adaptiveRoute<void>(
        settings: const RouteSettings(name: 'add_asset'),
        builder: (_) => AddAssetScreen(
          prefillTicker: hit.ticker,
          prefillName: hit.name,
          prefillType: _typeOf(hit.ticker),
          ekleYolu: 'arama',
        ),
      ),
    );
    if (!mounted) return;
    // Portföy değişmiş olabilir → rozetler ve portföy serileri tazelensin.
    setState(() {});
    for (final s in _selected) {
      if (PortfolioSeries.isPortfolio(s.ticker)) {
        CrashReporter.arkaPlan(_load(s.ticker), reason: 'comparison_screen._load');
      }
    }
  }

  /// Sahip olunan varlık için hızlı al/sat.
  Future<void> _openAdjust(Position pos, QuickAdjustMode mode) async {
    await showQuickAdjustDialog(
      context,
      ref,
      asset: pos.asDisplayAsset(),
      mode: mode,
    );
    if (!mounted) return;
    setState(() {});
    for (final s in _selected) {
      if (PortfolioSeries.isPortfolio(s.ticker)) {
        CrashReporter.arkaPlan(_load(s.ticker), reason: 'comparison_screen._load');
      }
    }
  }

  // ── Ekleme ────────────────────────────────────────────────────────────────

  /// Tek dokunuşla kıyas noktaları.
  ///
  /// Değerlendirme (2026-09) §5.3: "portföyüm BIST 100'ü / doları / gram
  /// altını yendi mi?" bu uygulamanın en ucuz ve en değerli sorusuydu ama
  /// cevap arama sayfasının üç dokunuş arkasındaydı. Semboller
  /// `SymbolSearchService`'in zaten tanıdığı referanslar; burada yalnızca
  /// kısayol var, yeni veri yolu yok.
  static const _benchmarks = <SymbolHit>[
    SymbolHit(
        ticker: PortfolioSeries.mine, name: 'Portföyüm', source: 'Portföy'),
    SymbolHit(ticker: 'XU100.IS', name: 'BIST 100', source: 'Endeks'),
    SymbolHit(ticker: 'USDTRY=X', name: 'Dolar', source: 'Döviz'),
    SymbolHit(ticker: 'ALTIN_GRAM', name: 'Gram altın', source: 'Altın'),
    // Enflasyon kıyası: "portföyüm TÜFE'yi yendi mi" sorusunun görsel
    // cevabı. Reel getiri kartı sayıyı verir, bu çizgiyi.
    SymbolHit(ticker: TufeSeries.ticker, name: 'TÜFE', source: 'TÜİK'),
  ];

  Widget _benchmarkChips(SandikPalette p) {
    final sinir = ref.watch(karsilastirmaSeriSiniriProvider);
    final full = _selected.length >= sinir;
    final kilitli = full && sinir < kKarsilastirmaEnFazla;
    final onizleme = kilitli ? _kilitliOnizleme : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cipSatiri(p, full: full, kilitli: kilitli),
        if (onizleme != null) _kilitliOnizlemeSatiri(p, onizleme),
      ],
    );
  }

  /// Kilitli çipin yarım sonucu: tek satır, dokununca paywall. Ortak
  /// [KilitSatiri] (Ar-Ge 20 Kas tur 2 #5): eskiden kendi klonunu çiziyordu
  /// (ham 44, ikon 16/18, w400 bodyMedium). Analitik adı `compare_series`
  /// kalır ki kapı/paywall serileri bölünmesin.
  Widget _kilitliOnizlemeSatiri(
      SandikPalette p, ({String ad, double pct}) o) {
    return Padding(
      padding: const EdgeInsets.only(top: SandikSpace.sm),
      child: KilitSatiri(
        metin: context.l10n.cmpKilitliOnizleme(o.ad, fmtPctIsaretli(o.pct)),
        kaynak: 'compare_series',
        ozellik: 'compare_series',
      ),
    );
  }

  Widget _cipSatiri(SandikPalette p,
      {required bool full, required bool kilitli}) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final b in _benchmarks)
          Builder(builder: (context) {
            final on = _selected.contains(b);
            // Ücretsiz sınırda dolu grafikte çip KİLİTLİDİR, devre dışı
            // değil (Ar-Ge 14 Kas 22:03 #1): eskiden soluk (text36) görünüp
            // dokununca paywall açıyordu, ekran okuyucu da "kıyasa ekle"
            // diyordu. Kilitli çip normal tonda yazar, `+` yerine kilit
            // taşır ve etiketi Premium'u söyler; yalnız renkle anlam kalmaz.
            // Premium'un 5'lik sınırında dolu grafik gerçekten devre dışıdır.
            final cipKilitli = !on && kilitli;
            final disabled = !on && full && !kilitli;
            return SandikTappable(
              semanticLabel: on
                  ? '${b.name} zaten kıyasta'
                  : cipKilitli
                      ? context.l10n.cmpCipKilitliSemantics(b.name)
                      : '${b.name} kıyasa ekle',
              onTap: on
                  ? null
                  : kilitli
                      ? () => CrashReporter.arkaPlan(_kilitliCipeDokun(b),
                          reason: 'comparison_screen.kilitliCip')
                      : full
                          ? null
                          : () => _add(b),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: SandikSpace.md, vertical: SandikSpace.xs + 2),
                decoration: BoxDecoration(
                  color: on ? p.amberFill.withValues(alpha: 0.15) : p.overlay,
                  borderRadius: BorderRadius.circular(SandikRadius.lg),
                  border: Border.all(
                      color:
                          on ? p.amberFill.withValues(alpha: 0.5) : p.hairline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SandikIkonGecisi(
                        on
                            ? Icons.check_rounded
                            : cipKilitli
                                ? Icons.lock_outline_rounded
                                : Icons.add_rounded,
                        boyut: 14,
                        renk: on ? p.amberText : p.text58),
                    const SizedBox(width: SandikSpace.xs),
                    Text(
                      b.name,
                      style: context.t.labelLarge?.copyWith(
                        color: disabled ? p.text36 : p.text90,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _addButton(SandikPalette p) {
    final sinir = ref.watch(karsilastirmaSeriSiniriProvider);
    final full = _selected.length >= sinir;
    final kilitli = full && sinir < kKarsilastirmaEnFazla;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: kilitli
            ? () => CrashReporter.arkaPlan(_paywallAc(),
                reason: 'comparison_screen.paywall')
            : (full ? null : _openSearch),
        icon: Icon(kilitli ? Icons.lock_outline_rounded : Icons.add_rounded,
            size: 18),
        label: Text(kilitli
            ? context.l10n.cmpSinirPremium
            : full
                ? context.l10n.cmpSinirDolu
                : 'Varlık ekle'),
        style: OutlinedButton.styleFrom(
          foregroundColor: p.amberText,
          side: BorderSide(color: p.hairline),
          padding: const EdgeInsets.symmetric(vertical: SandikSpace.smd),
        ),
      ),
    );
  }

  Future<void> _openSearch() async {
    final hit = await showSandikSheet<SymbolHit>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SymbolSearchSheet(portfolioOptions: _portfolioOptions()),
    );
    if (hit != null) await _add(hit);
  }

  /// Karşılaştırmaya eklenebilecek PORTFÖY serileri.
  ///
  /// Bunlar aranabilir semboller değil, hesaplanan serilerdir; bu yüzden
  /// arama sayfasının üstünde sabit bir bölüm olarak sunulurlar.
  /// "Birlikte" yalnızca ortak varsa görünür — tek başına kullanan biri
  /// için kendi portföyüyle aynı şeydir ve kafa karıştırır.
  List<SymbolHit> _portfolioOptions() {
    final out = <SymbolHit>[
      const SymbolHit(
        ticker: PortfolioSeries.mine,
        name: 'Tüm varlıklarımın toplam getirisi',
        source: 'Portföy',
      ),
    ];

    final partners = ref.read(activePartnersProvider);
    for (final p in partners) {
      out.add(SymbolHit(
        ticker: '${PortfolioSeries.partnerPrefix}${p.id}',
        name: '${p.displayName}${_ortakAdAyraci}tüm portföyü',
        source: 'Ortak',
      ));
    }

    if (partners.isNotEmpty) {
      out.add(const SymbolHit(
        ticker: PortfolioSeries.together,
        name: 'Benim + ortaklarımın tümü',
        source: 'Portföy',
      ));
    }
    return out;
  }

  Widget _disclaimer(SandikPalette p) {
    return Text(
      context.l10n.comparisonDisclaimer,
      style: context.t.bodySmall?.copyWith(color: p.text36, height: 1.4),
    );
  }
}

/// Arama sayfasının `Varlıklar | Ortaklar` seçicisi.
///
/// Periyot seçicisiyle AYNI dil — aynı sayfada iki farklı segment biçimi
/// görmek "bunlar farklı türde kontroller mi?" sorusunu doğururdu. Bu
/// yüzden kabuk ortak [SandikSegment] (tek seçici, 2026-10-08 — yol
/// haritası 2.12); eskiden amber dolgulu elle yazılmış bir kopyaydı ve
/// periyot seçici `SandikSegment`'e geçince yeniden ayrışmıştı.
class _SheetTabs extends StatelessWidget {
  const _SheetTabs({required this.selected, required this.onChanged});

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    // Çeviriden (seçici denetimi 2026-10-12): İngilizce'de Türkçe kalıyordu.
    final labels = [context.l10n.searchTabAssets, context.l10n.scopePartners];
    return SandikSegment(
        adet: labels.length,
        secili: selected,
        onSec: onChanged,
        oge: (_, i, __) => Text(
          labels[i],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      );
  }
}

// ── Arama sayfası ───────────────────────────────────────────────────────────

/// Sembol arama alt sayfası — yerleşik listeler + Yahoo serbest arama.
class _SymbolSearchSheet extends StatefulWidget {
  /// Portföy serileri — aranmaz, listenin üstünde sabit durur.
  final List<SymbolHit> portfolioOptions;

  const _SymbolSearchSheet({this.portfolioOptions = const []});

  @override
  State<_SymbolSearchSheet> createState() => _SymbolSearchSheetState();
}

class _SymbolSearchSheetState extends State<_SymbolSearchSheet> {
  final _ctrl = TextEditingController();
  List<SymbolHit> _results = const [];
  bool _busy = false;

  /// Her tuş vuruşunda ağa çıkmamak için sorgu sayacı.
  ///
  /// Debounce yerine sayaç: kullanıcı hızlı yazarken eski isteğin GEÇ gelen
  /// yanıtı yenisinin üstünü ezmemeli (race). Sayaç uyuşmazsa sonuç atılır.
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// Seçili sekme: 0 = Varlıklar, 1 = Ortaklar.
  ///
  /// Ortak portföyleri eskiden arama sonuçlarının üstünde bir bölümdü ve
  /// **yalnızca sorgu boşken** görünüyordu — kullanıcı bir harf yazar yazmaz
  /// kayboluyorlardı. Oysa "ortağımın portföyüyle kıyasla" bir arama değil,
  /// ayrı bir seçim: kendi sekmesini hak ediyor.
  int _tab = 0;

  Future<void> _search(String q) async {
    final mySeq = ++_seq;
    setState(() => _busy = true);
    // `onChanged`/`onSubmitted` bu future'ı beklemez: sahipsiz bir hata zone
    // handler'ına düşer ve `_busy` sonsuza dek açık kalır (iskelet donar).
    // Servis ağ hatasını kendi içinde yutuyor; try/finally yalnızca beklenmeyen
    // (program) hatasında bayrağı toparlar — hata yine raporlanır.
    try {
      final r = await SymbolSearchService.instance.search(q);
      if (!mounted || mySeq != _seq) return;
      setState(() => _results = r);
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'ComparisonScreen.search');
    } finally {
      if (mounted && mySeq == _seq) setState(() => _busy = false);
    }
  }

  Widget _sectionLabel(SandikPalette p, String text) => Padding(
        padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context), 12, SandikSpace.screenH(context), SandikSpace.sm),
        child: Text(
          text,
          style: context.t.labelMedium?.copyWith(
            color: p.text36,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  Widget _tile(SandikPalette p, SymbolHit h, {bool isPortfolio = false}) {
    return ListTile(
      leading: isPortfolio
          ? Icon(Icons.account_balance_wallet_rounded,
              size: 20, color: p.amberText)
          : null,
      title: Text(
        // Portföy serilerinde sanal ticker (PORTFOLIO:MINE) kullanıcıya
        // gösterilmez — anlamsız bir teknik dize olurdu.
        isPortfolio ? _portfolioTitle(h) : h.ticker,
        style: context.t.titleMedium
            ?.copyWith(color: p.text90, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(h.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.t.titleSmall
              ?.copyWith(color: p.text58, fontWeight: FontWeight.w400)),
      trailing: Text(h.source,
          style: context.t.bodySmall?.copyWith(color: p.text36)),
      onTap: () => Navigator.pop(context, h),
    );
  }

  String _portfolioTitle(SymbolHit h) {
    if (h.ticker == PortfolioSeries.mine) return 'Portföyüm';
    if (h.ticker == PortfolioSeries.together) return 'Birlikte';
    // Ortak: adı `name` alanının ilk parçasında ("Ayşe · tüm portföyü").
    return h.name.split(_ortakAdAyraci).first;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.c;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: p.surface1,
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(SandikRadius.lg)),
        ),
        child: Column(
          children: [
            const SizedBox(height: SandikSpace.smd),
            const SandikTutamac(),
            // Sekme yalnızca kıyaslanabilecek bir portföy VARSA çizilir:
            // tek seçenekli bir seçici karar verecek bir şey sunmaz.
            if (widget.portfolioOptions.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context), 12, SandikSpace.screenH(context), 0),
                child: _SheetTabs(
                  selected: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
              ),
            if (_tab == 0) ...[
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _ctrl,
                  autofocus: true,
                  onChanged: _search,
                  style: TextStyle(color: p.text90),
                  decoration: InputDecoration(
                    hintText: context.l10n.searchAssetsHint,
                    hintStyle:
                        context.t.titleMedium?.copyWith(color: p.text36),
                    prefixIcon: Icon(Icons.search_rounded, color: p.text58),
                    // Dolgu ve çerçeve tema varsayılanından
                    // (`inputDecorationTheme` = `inputFill` kuralı).
                  ),
                ),
              ),
              if (_busy)
                LinearProgressIndicator(color: p.amberFill, minHeight: 2),
              Expanded(
                child: _results.isEmpty && !_busy
                    ? Center(
                        child: Text(context.l10n.noResultsFound,
                            style: TextStyle(color: p.text58)),
                      )
                    : ListView(
                        children: [for (final h in _results) _tile(p, h)],
                      ),
              ),
            ] else
              Expanded(
                child: ListView(
                  children: [
                    _sectionLabel(p, 'Portföyler'),
                    for (final h in widget.portfolioOptions)
                      _tile(p, h, isPortfolio: true),
                    Padding(
                      padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context), 12, SandikSpace.screenH(context), 24),
                      child: Text(
                        context.l10n.portfolioSeriesNote,
                        style: context.t.bodySmall
                            ?.copyWith(color: p.text36, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
