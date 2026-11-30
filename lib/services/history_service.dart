import 'dart:async';
import 'package:flutter/foundation.dart';

import '../models/asset.dart';
import '../models/asset_type.dart';
import '../models/position.dart';
import '../models/tefas_nav_gozlem.dart';
import '../demo/demo_modu.dart';
import 'analytics_service.dart';
import 'crash_reporter.dart';
import 'fiyat_kaynagi.dart';
import 'price_service.dart';
import 'remote_config_service.dart';
import 'seri_disk_depo.dart';
import 'supabase_service.dart';
import '../utils/tr_format.dart';

// Fiyat kaynağı sözleşmesi (`fiyat_kaynagi.dart`) bu kütüphaneden de
// görünür: altın merdiveni ve ölçek kalibrasyonu buradan TAŞINDI, çağıran
// ekranların ve testlerin import'u değişmesin diye yeniden yayımlanıyor.
// Yeni kod doğrudan `fiyat_kaynagi.dart`'ı import etmelidir.
export 'fiyat_kaynagi.dart';

/// Grafik çözünürlük seviyeleri. Zoom yaptıkça daha ince tier'a düşer.
///
/// **Bu enum YALNIZCA ÇİZİM çözünürlüğüdür.** Sinyal üretimi buradan
/// beslenmez ve beslenmemelidir: `TechnicalAnalysisService` bar SAYISI ile
/// çalışır (`RSI(14)` = son 14 bar) ve barın ne kadar sürdüğünü BİLMEZ.
/// Aynı motoru 5 dakikalık seriye verirsen `RSI(14)` "son 70 dakika"
/// anlamına gelir, ama eşikler (`overbought = 70`) GÜNLÜK bar için kalibre
/// edilmiştir; intraday'de RSI uçlara çok daha sık değer ve motor kalibresiz
/// biçimde AL/SAT üretir. Sinyal yolu `getSymbolHistory(periodDays: 180)`
/// ile günlük bara sabittir — `test/sinyal_gunluk_bar_kilidi_test.dart`
/// bunu kilitler.
///
/// Üye listesi sektör standardıyla hizalı (TradingView/Yahoo/Investing ortak
/// çekirdeği): 1dk · 5dk · 15dk · 1sa · 1G · 1H. Adımlar kabaca 3-4×
/// logaritmik ilerler — iki komşu seçenek arasındaki fark kullanıcıya
/// GÖRÜNÜR olmalı. 10dk/20dk bilinçli olarak YOK: 5dk ile 15dk arasına
/// sıkışıyorlar, seçim yükü ekleyip bilgi eklemiyorlar (ayrıca Yahoo bu
/// interval'leri hiç vermiyor; 5dk'dan bucket'lamak gerekirdi).
enum ResolutionTier {
  oneMin, // 1 dakikalık — yalnızca bugün; Yahoo 8 GÜN geriye veriyor
  fiveMin, // 5 dakikalık — sadece bugün için (1d range)
  fifteenMin, // 15 dakikalık — son günler; Yahoo 1mo'ya kadar
  hourly, // 1 saatlik — son 5-7 gün (5d range)
  daily, // günlük close — son 30-180 gün
  weekly, // haftalık close — 1 yıl+ (uzun dönem)
}

extension ResolutionTierMeta on ResolutionTier {
  /// Yahoo API range parametresi.
  ///
  /// **Range'ler ÖLÇÜLDÜ (2026-09-13, THYAO.IS).** Yahoo dakikalık veride
  /// sert duvarlar koyuyor ve aşıldığında `Unprocessable Entity` döner:
  ///   · `1m` + `1mo` → "Only 8 days worth of 1m granularity data allowed"
  ///   · `5m` + `3mo` → reddedildi (`1mo` çalışıyor: 2342 nokta)
  ///   · `15m` + `3mo` → reddedildi (`1mo` çalışıyor: 782 nokta)
  ///   · `1h` + `2y` → çalışıyor (4582 nokta)
  /// `oneMin` için bu yüzden `5d` seçildi: Yahoo'da `8d` range'i yok, `1mo`
  /// ise duvarı aşıyor. Range dönemden GENİŞ olabilir ([clipToPeriod] kırpar),
  /// DAR olması veri kaybıdır — ama duvarı aşmak veriyi TAMAMEN kaybettirir.
  String get yahooRange => switch (this) {
        ResolutionTier.oneMin => '5d',
        ResolutionTier.fiveMin => '1d',
        ResolutionTier.fifteenMin => '1mo',
        // 1H periyot 7 gün ister — Yahoo 5d döner ve sol tarafta boşluk kalır.
        // 1mo döndür (Yahoo 1h intervalinde 1mo'ya kadar destekler).
        ResolutionTier.hourly => '1mo',
        ResolutionTier.daily => '1y',
        ResolutionTier.weekly => '5y',
      };

  /// Yahoo API interval parametresi (PriceService._intervalFor ile uyumlu)
  String get yahooInterval => switch (this) {
        ResolutionTier.oneMin => '1m',
        ResolutionTier.fiveMin => '5m',
        ResolutionTier.fifteenMin => '15m',
        ResolutionTier.hourly => '1h',
        ResolutionTier.daily => '1d',
        ResolutionTier.weekly => '1wk',
      };

  /// Seçicide görünen kısa etiket.
  String get etiket => switch (this) {
        ResolutionTier.oneMin => '1dk',
        ResolutionTier.fiveMin => '5dk',
        ResolutionTier.fifteenMin => '15dk',
        ResolutionTier.hourly => '1sa',
        ResolutionTier.daily => '1G',
        ResolutionTier.weekly => '1H',
      };

  /// Bir barın kapsadığı süre — seri önbelleğinin TTL'i buradan türer.
  ///
  /// **Kural: `ttl == bar süresi`.** Bardan daha sık tazelemek AYNI barı
  /// tekrar çekmektir: ağ harcar, ekranda hiçbir şey değişmez. Bu içgörü
  /// zaten `_intradayCacheTtl` yorumunda keşfedilmişti ("Slot çözünürlüğüyle
  /// aynı: 5 dakika"); burada tüm tier'lara genelleniyor.
  Duration get barSuresi => switch (this) {
        ResolutionTier.oneMin => const Duration(minutes: 1),
        ResolutionTier.fiveMin => const Duration(minutes: 5),
        ResolutionTier.fifteenMin => const Duration(minutes: 15),
        ResolutionTier.hourly => const Duration(hours: 1),
        ResolutionTier.daily => const Duration(days: 1),
        ResolutionTier.weekly => const Duration(days: 7),
      };

  /// Bu tier'da ts'yi hangi ölçekte normalize edelim (aynı bucket'a düşen
  /// noktalar tek değer olur).
  int normalizeTs(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    switch (this) {
      case ResolutionTier.oneMin:
        return DateTime(d.year, d.month, d.day, d.hour, d.minute)
            .millisecondsSinceEpoch;
      case ResolutionTier.fiveMin:
        final snappedMin = (d.minute ~/ 5) * 5;
        return DateTime(d.year, d.month, d.day, d.hour, snappedMin)
            .millisecondsSinceEpoch;
      case ResolutionTier.fifteenMin:
        final snappedMin = (d.minute ~/ 15) * 15;
        return DateTime(d.year, d.month, d.day, d.hour, snappedMin)
            .millisecondsSinceEpoch;
      case ResolutionTier.hourly:
        return DateTime(d.year, d.month, d.day, d.hour).millisecondsSinceEpoch;
      case ResolutionTier.daily:
        return dayKey(d).millisecondsSinceEpoch;
      case ResolutionTier.weekly:
        // Haftanın pazartesi 00:00'ına snap
        final wd = d.weekday; // 1..7
        final monday =
            dayKey(d).subtract(Duration(days: wd - 1));
        return monday.millisecondsSinceEpoch;
    }
  }

  /// Görünen aralığın gün cinsinden genişliğine göre optimal tier seçimi.
  /// Trading uygulamalarındaki gibi ~30-300 nokta hedefler.
  static ResolutionTier pickForSpan(double viewportDays) {
    if (viewportDays < 5) return ResolutionTier.fiveMin;
    if (viewportDays < 30) return ResolutionTier.hourly;
    if (viewportDays < 180) return ResolutionTier.daily;
    return ResolutionTier.weekly;
  }
}

/// Portföy değer serisi + aynı serinin tür ve pozisyon bazında dağılımı.
///
/// **Değişmez (iki seviyeli):** her `ts` için
///   `total[ts] == Σ byType[t]![ts]` ve
///   `byType[t]![ts] == Σ byPosition[k]![ts]` (k, türü `t` olan pozisyonlar).
/// Kayan nokta toplama hatası payı dışında birebir. Üç alan da AYNI döngüde
/// üretilir; bu yüzden tür dökümü portföy toplamını, ürün dökümü de tür
/// toplamını her zaman tutar.
/// Bkz. [HistoryService.getPortfolioHistoryBreakdownAtResolution].
class PortfolioHistoryBreakdown {
  /// ts → toplam portföy değeri (TRY).
  final Map<int, double> total;

  /// tür → (ts → o türün o slot'taki değeri, TRY).
  /// Yalnızca o slot'ta fiilen değeri olan türler bulunur.
  final Map<AssetType, Map<int, double>> byType;

  /// `positionKey` → (ts → o pozisyonun o slot'taki değeri, TRY).
  ///
  /// Anahtar `positionKey`'dir, ticker DEĞİL: altın türleri (Gram/Çeyrek/
  /// Yarım/Reşat) aynı `GC=F` serisinden türetilir ama farklı ağırlık
  /// katsayısı taşır — ticker ile gruplansaydı hepsi tek satırda toplanır ve
  /// "çeyrek mi gram mı kazandırdı" sorusu cevapsız kalırdı.
  final Map<String, Map<int, double>> byPosition;

  /// `positionKey` → o pozisyonun ait olduğu tür. Ürün satırlarını doğru
  /// başlığın altına yerleştirmek için.
  final Map<String, AssetType> positionType;

  /// Gün içi seride ÇİZİLEN günün 00:00'ı. Diğer periyotlarda `null`.
  ///
  /// Neden var: "GÜNLÜK" sekmesi her zaman BUGÜNÜ çizmez. Piyasa kapalıyken
  /// (hafta sonu, tatil, Pazartesi 10:00'dan önce) Yahoo'nun `range=1d`
  /// yanıtı SON SEANSA aittir; ızgara bugüne kurulsaydı o noktalar bugünün
  /// slotlarına yayılır ve grafik 00:00'dan şu ana kadar DÜMDÜZ bir çizgi
  /// olurdu (hafta sonu → tek fiyat, 288 slot).
  /// Bu alan, çizilen günü ekrana bildirir: X ekseni, saat etiketleri ve
  /// "şimdi" işareti o güne göre kurulur.
  final DateTime? seansGunu;

  /// Piyasanın KAPALI olduğu slotların başlangıcı (UNIX millis).
  ///
  /// Gün içi seri son seansın kapanışında bitmiyor; kapanış fiyatı BUGÜNE
  /// kadar sabit bir kuyruk olarak uzatılıyor. Böylece Pazar günü eksende
  /// Cuma–Cumartesi–Pazar görünür ve kullanıcı "grafik dünde kalmış"
  /// demez (kullanıcı isteği 2026-09-12).
  ///
  /// Bu damgadan SONRAKİ noktalar gerçek işlem değildir: son kapanışın
  /// taşınmasıdır. Ekran onları GRİ ve kesikli çizer, "piyasa kapalı"
  /// ibaresi gösterir — yoksa düz çizgi "fiyat hiç oynamadı" diye
  /// okunurdu, oysa borsa kapalıydı.
  ///
  /// `null` ise seri tümüyle canlı seanstır (hafta içi, piyasa açık).
  final int? piyasaKapaliBaslangicTs;

  /// Gün içi seride TEK BİR gerçek fiyat noktası bile alınamayan türler.
  ///
  /// Bu türlerin değeri gün boyu son bilinen fiyatla (seed) sabit çizilir —
  /// yani grafikteki düzlük piyasanın durgunluğu değil, VERİ YOKLUĞUDUR.
  /// Ayrım kullanıcıya gösterilmeden ikisi birbirinden ayırt edilemiyordu:
  /// "altın değeri mi alınamıyor acaba" sorusunun uygulamada cevabı yoktu
  /// (kullanıcı bildirimi 2026-09-07).
  ///
  /// Gün içi fiyatı OLMAYAN türler (fon → TEFAS gün içi NAV yayınlamaz,
  /// vadeli mevduat, diğer) buraya HİÇ girmez: onların sabit çizilmesi
  /// beklenen davranıştır, uyarı üretmek gürültü olurdu.
  final Set<AssetType> gunIciVerisiYokTurler;

  const PortfolioHistoryBreakdown({
    required this.total,
    required this.byType,
    required this.byPosition,
    required this.positionType,
    this.seansGunu,
    this.piyasaKapaliBaslangicTs,
    this.gunIciVerisiYokTurler = const {},
  });

  const PortfolioHistoryBreakdown.empty()
      : total = const {},
        byType = const {},
        byPosition = const {},
        positionType = const {},
        seansGunu = null,
        piyasaKapaliBaslangicTs = null,
        gunIciVerisiYokTurler = const {};
}

class HistoryService {
  /// Grafik veri çekiminin üst sınırı.
  ///
  /// Alt katmanda (`PriceService`) 15 saniyelik bir timeout var ama o
  /// SAYFA AÇILIŞINI değil tek bir HTTP çağrısını koruyor. Kullanıcı
  /// grafiği beklerken 15 saniye çok uzun: bildirim (2026-09-13) "uzun
  /// süre bekleyince geldi, kimse bu kadar uzun beklemez."
  ///
  /// 8 saniye bilinçli bir takas: normal ağda tüm çekimler 1-2 saniyede
  /// biter, yavaş ağda ise grafik boş beklemek yerine elde olanla
  /// (yedek kaynak / `currentPrice` seed'i) çizilir.
  static const _grafikCekimSuresi = Duration(seconds: 8);

  static final HistoryService instance = HistoryService._();
  HistoryService._();

  // ── TEFAS NAV gözlemi kaynağı ─────────────────────────────────────────────
  //
  // Gün içi fon basamağının çapası (bkz. `fonBasamakAni`). Statik ve
  // değiştirilebilir: testler sunucuya gitmeden sahte gözlem verir. Varsayılan
  // `SupabaseService` — tablo yoksa (0063 koşmadıysa) ya da istek düşerse boş
  // harita döner ve basamak sabit saate (`tefasNavYayinSaati`) düşer. Hata
  // yutulmaz, Crashlytics'e non-fatal gider.
  static Future<Map<String, TefasNavGozlem>> Function(
    Set<String> fonKodlari,
    DateTime gun,
  ) tefasNavGozlemKaynagi = _sunucuGozlemleri;

  static Future<Map<String, TefasNavGozlem>> _sunucuGozlemleri(
    Set<String> fonKodlari,
    DateTime gun,
  ) async {
    // Demo sunucuya dokunmaz: gözlem yoksa basamak sabit saate düşer.
    if (DemoModu.aktif) return const {};
    try {
      return await SupabaseService.instance
          .tefasNavGozlemleri(fonKodlari, gun: gun);
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'HistoryService.tefasNavGozlemleri');
      return const {};
    }
  }

  /// Yurt içi kotasyon kaydı (0101) — testler için değiştirilebilir.
  /// `tefasNavGozlemKaynagi` ile aynı desen.
  @visibleForTesting
  static Future<List<(int, double)>> Function(String sembol, DateTime baslangic)
      yurtIciKaynagi = _sunucuYurtIci;

  /// Yurt içi şekil açık mı (Remote Config `hafta_sonu_yurt_ici_seri`,
  /// varsayılan kapalı) — testler için değiştirilebilir.
  @visibleForTesting
  static bool Function() yurtIciSekilAcik =
      () => RemoteConfigService.instance.haftaSonuYurtIciSeri;

  static Future<List<(int, double)>> _sunucuYurtIci(
      String sembol, DateTime baslangic) async {
    if (DemoModu.aktif) return const [];
    try {
      return await SupabaseService.instance
          .yurtIciKotasyonSerisi(sembol, baslangic: baslangic);
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'HistoryService.yurtIciKotasyon');
      return const [];
    }
  }

  // Kayıt beş dakikada bir büyür; gün içi seri 30 sn'de bir yeniden
  // kuruluyor. Anahtar sembol + gün — gece yarısı kendiliğinden düşer.
  static final Map<String, (DateTime, List<(int, double)>)> _yurtIciCache = {};
  static const _yurtIciCacheTtl = Duration(minutes: 2);

  Future<List<(int, double)>> _yurtIciGetir(String sembol, DateTime gun) async {
    final key = '$sembol|${gun.toIso8601String()}';
    final c = _yurtIciCache[key];
    final eldeki = Zone.current[_eldekiKipi];
    if (eldeki is _SeriTazelikKaydi) return _yurtIciEldeki(key, c, eldeki);
    if (c != null && DateTime.now().difference(c.$1) < _yurtIciCacheTtl) {
      return c.$2;
    }
    final seri = await yurtIciKaynagi(sembol, gun);
    _yurtIciCache.removeWhere((k, _) => !k.endsWith('|${gun.toIso8601String()}'));
    _yurtIciCache[key] = (DateTime.now(), seri);
    // Diskte de dursun: gün içi önce-eski-seri soğuk açılışta bu kaydı
    // okur (2026-10-25). Anahtar GÜNÜ taşır — dünün kaydı bugün okunmaz.
    // Boş kayıt yazılmaz (depo zaten yazmaz): "kayıt yok" ölçüm değildir.
    final depo = kaliciDepo;
    if (depo != null && seri.isNotEmpty && !DemoModu.aktif) {
      CrashReporter.arkaPlan(depo.yaz('$_yurtIciDiskOneki$key', seri),
          reason: 'history_service.yurtIciDiske');
    }
    return seri;
  }

  /// [sembol]'ün bugünkü yurt içi kaydı [esikMs]'den ÖNCE başlamış mı —
  /// yani gün içi serinin açılış slotu bu sembolde KAYITTAN mı geliyor.
  ///
  /// Performans › Bugün tür dökümü buna bakar (`DailySummary
  /// .gunIciAltinUclari`): kayıt açılıştan beri varsa satır seriden okunur,
  /// Ana sayfa, Portföy › Bugün ve varlık ekranıyla aynı gün başı. Yalnız
  /// bellekteki kayda bakar; ağa çıkmaz, bilinmiyorsa `false`.
  static bool yurtIciAcilistanBeri(String sembol, DateTime gun, int esikMs) {
    final c = _yurtIciCache['$sembol|${dayKey(gun).toIso8601String()}'];
    if (c == null || c.$2.isEmpty) return false;
    return c.$2.first.$1 < esikMs;
  }

  static const _yurtIciDiskOneki = 'yurtici|';

  /// Eldeki-kipte yurt içi kayıt (önce-eski-seri GÜNLÜK, 2026-10-25): ağa
  /// çıkmaz. Bellekteki kayıt (TTL'e bakmadan; anahtar zaten günü taşır)
  /// ya da diskteki bugünün kaydı; ikisi de yoksa ya da ölçüldüğü an bugün
  /// değilse bileşen EKSİK — eski seri gösterilmez. Kaydı atlayıp hesabı
  /// sürdürmek altını ya da dövizi BAŞKA bir kaynaktan çizerdi (merdiven
  /// `FiyatKaynagi.yurtIciGunIciSekli`), yani başka bir sayı.
  Future<List<(int, double)>> _yurtIciEldeki(String key,
      (DateTime, List<(int, double)>)? c, _SeriTazelikKaydi kayit) async {
    var at = c?.$1;
    var seri = c?.$2;
    if (seri == null) {
      final depo = kaliciDepo;
      final k = depo == null || DemoModu.aktif
          ? null
          : await depo.okuKayit('$_yurtIciDiskOneki$key');
      at = k?.at;
      seri = k?.noktalar;
    }
    if (seri == null ||
        at == null ||
        !bayatKullanilirMi(range: '1d', olculdu: at)) {
      kayit.eksik = true;
      return const [];
    }
    kayit.bayat(at);
    return seri;
  }

  // Gözlem 5 dk önbellekte: gün içi seri 30 sn'de bir yeniden kuruluyor,
  // gözlem ise günde bir kez değişir. Anahtar kod kümesi — portföye fon
  // eklenince yeniden sorulur.
  Map<String, TefasNavGozlem>? _gozlemCache;
  String _gozlemCacheKey = '';
  DateTime? _gozlemCacheAt;
  static const _gozlemCacheTtl = Duration(minutes: 5);

  Future<Map<String, TefasNavGozlem>> _gozlemleriGetir(
      Set<String> fonKodlari, DateTime gun) async {
    if (fonKodlari.isEmpty) return const {};
    final key = (fonKodlari.toList()..sort()).join(',');
    final at = _gozlemCacheAt;
    // Eldeki-kip (önce-eski-seri GÜNLÜK, 2026-10-25): ağa çıkmaz. Yalnız
    // bellekte bugün alınmış AYNI kümenin gözlemi kullanılır; yoksa bileşen
    // EKSİK. Gözlemsiz hesap basamağı sabit saate çizerdi — başka bir seri.
    // Diske yazılmaz (bkz. TECHNICAL_DEBT "önce-eski-seri"): soğuk açılışta
    // TEFAS fonlu GÜNLÜK bu yüzden taze seriyi bekler.
    final eldeki = Zone.current[_eldekiKipi];
    if (eldeki is _SeriTazelikKaydi) {
      final c = _gozlemCache;
      if (c == null ||
          key != _gozlemCacheKey ||
          at == null ||
          !bayatKullanilirMi(range: '1d', olculdu: at)) {
        eldeki.eksik = true;
        return const {};
      }
      eldeki.bayat(at);
      return c;
    }
    if (_gozlemCache != null &&
        key == _gozlemCacheKey &&
        at != null &&
        DateTime.now().difference(at) < _gozlemCacheTtl) {
      return _gozlemCache!;
    }
    final sonuc = await tefasNavGozlemKaynagi(fonKodlari, gun);
    _gozlemCache = sonuc;
    _gozlemCacheKey = key;
    _gozlemCacheAt = DateTime.now();
    return sonuc;
  }

  /// Ticker başına fiyat serisi önbelleği.
  ///
  /// LRU + TTL: `static` olduğu için süreç ömrü boyunca yaşar. Sınırsız
  /// bırakılırsa her ticker'ın 365 günlük serisi bellekte birikir; periyotlar
  /// arasında gezinen, çok varlıklı bir portföyde onlarca MB'a çıkar.
  /// `LinkedHashMap` ekleme sırasını korur → en eski giriş ilk atılır.
  static final Map<String, List<(int, double)>> _cache = {};
  static final Map<String, DateTime> _cacheAt = {};

  /// Aynı oturumda tekrar tekrar çekmeyi önlemeye yetecek kadar uzun,
  /// gün içi fiyat hareketini kaçırmayacak kadar kısa.
  static const _cacheTtl = Duration(minutes: 15);

  /// GÜN İÇİ (`1d`) serilerin TTL'i — daha kısa.
  ///
  /// Gün içi seri 5 dakikalık slotlardan oluşur ve ekran 30 saniyede bir
  /// tick atıp yeniden istiyor. 15 dakikalık ortak TTL bu isteklerin
  /// üçte ikisini aynı listeye bağlıyor: grafiğin GÖVDESİ çeyrek saat
  /// boyunca hiç hareket etmiyor, yalnızca son nokta canlı toplamla
  /// güncelleniyordu. "Gün içi grafik dümdüz" hissinin bir kısmı
  /// buradandı. Slot çözünürlüğüyle aynı: 5 dakika.
  static const _intradayCacheTtl = Duration(minutes: 5);
  static const _cacheMaxEntries = 50;

  /// [ttl] verilmezse [_cacheTtl] geçerlidir.
  ///
  /// Gün içi çağıranlar [_intradayCacheTtl] geçer. TTL'i anahtarın
  /// biçiminden ÇIKARMAYA çalışma: iki farklı anahtar şeması var
  /// (`SEMBOL_range` ve `SEMBOL_range_interval`) ve `THYAO.IS_1mo_1d` gibi
  /// bir GÜNLÜK anahtarı da `_1d` ile bitiyor — sonek kontrolü onu yanlışlıkla
  /// gün içi sayardı.
  static List<(int, double)>? _cacheGet(String key, {Duration? ttl}) {
    final at = _cacheAt[key];
    if (at == null) return null;
    if (DateTime.now().difference(at) > (ttl ?? _cacheTtl)) {
      _cache.remove(key);
      _cacheAt.remove(key);
      return null;
    }
    return _cache[key];
  }

  static void _cachePut(String key, List<(int, double)> value) {
    // Yeniden ekleme sırayı tazeler (LRU davranışı).
    _cache.remove(key);
    _cacheAt.remove(key);
    _cache[key] = value;
    _cacheAt[key] = DateTime.now();
    while (_cache.length > _cacheMaxEntries) {
      final oldest = _cache.keys.first;
      _cache.remove(oldest);
      _cacheAt.remove(oldest);
    }
  }

  /// Bellek baskısında veya oturum kapanışında çağrılabilir.
  static void clearCache() {
    _cache.clear();
    _cacheAt.clear();
    _bosYanitAt.clear();
    _ucusanIstekler.clear();
    _sonIyi.clear();
    _sonIyiAt.clear();
    _yurtIciCache.clear();
    // Gözlem de bellekte: "soğuk açılış" (oturum kapanışı, test) onu da
    // bırakır; GÜNLÜK eldeki-kip yalnız bellekteki gözlemi kullanır.
    instance._gozlemCache = null;
    instance._gozlemCacheAt = null;
  }

  /// Sistem bellek uyarısında (`didHaveMemoryPressure`) çağrılır.
  ///
  /// Yalnızca süreli önbellek bırakılır; son iyi seri (`_sonIyi`), boş yanıt
  /// kaydı ve uçuştaki istekler KALIR: kaynak yanıt vermezse grafik yine son
  /// ölçülmüş seriyle çizilir, eşzamanlı istekler ikiye bölünmez. Sonraki
  /// okuma aynı kaynaktan yeniden çeker; ekrandaki seriler kendi kopyalarını
  /// tuttuğu için görünen hiçbir rakam değişmez.
  static void bellekBaskisi() {
    _cache.clear();
    _cacheAt.clear();
  }

  /// TTL'in dolmasını taklit eder: taze önbellek ve negatif önbellek
  /// silinir, son iyi seri KALIR. Gerçek saatle 15 dk beklemeden "önbellek
  /// eskidi, ardından çekim düştü" senaryosunu ölçmek için.
  @visibleForTesting
  static void onbellegiEskit() {
    _cache.clear();
    _cacheAt.clear();
    _bosYanitAt.clear();
  }

  // ── SON İYİ SERİ (bayat-ama-ölçülmüş yedek) ───────────────────────────────
  //
  // "Kripto varlık fiyatı her zaman çekilemiyor … düz çizgiye dönüyor, tüm
  // varlıklar için gerekli bu çözüm" (yasin, 2026-10-03). Kök neden TÜRE
  // değil KAPIYA aitti: [_cache] TTL'i (5/15 dk) dolunca giriş SİLİNİYOR,
  // ardından gelen çekim düşerse (kripto-seri soğuk başlangıcı 8 sn'yi
  // aşınca, Yahoo 429, truncgil kesintisi) kapı BOŞ dönüyor ve varlık
  // `currentPrice` tohumuyla dümdüz çiziliyordu — bir dakika önce elde
  // doğru seri varken. Üstelik 8 sn'de vazgeçilen yanıt birkaç saniye sonra
  // gelse bile ATILIYORDU.
  //
  // Şimdi: başarılı her seri TTL'siz bir "son iyi" kopyaya da yazılır
  // (bellek + [kaliciDepo]); çekim boş/hatalı/zaman aşımlı dönerse kapı onu
  // döndürür. Noktalar ölçülmüş veridir (sözleşme madde 3 ihlal edilmez);
  // son nokta zaten canlı toplama sabitlenir. Zaman aşımına uğrayan istek
  // de bırakılmaz: geç gelen yanıt önbelleğe yazılır, sonraki tik onu çizer.

  /// Son başarılı seri — TTL yok, [_cacheMaxEntries] ile LRU sınırlı.
  static final Map<String, List<(int, double)>> _sonIyi = {};

  /// Diskteki son iyi seri. `null` → yalnız bellek (testler, demo).
  /// `main()` gerçek depoyu bağlar.
  static SeriDiskDepo? kaliciDepo;

  /// [_sonIyi] girişinin ÖLÇÜLDÜĞÜ an: ağdan gelince `now`, diskten
  /// okununca dosyanın yazıldığı an. Önce-eski-seri yolu tazelik sınırını
  /// ([bayatKullanilirMi]) ve "son güncelleme" satırını buradan okur.
  static final Map<String, DateTime> _sonIyiAt = {};

  static void _sonIyiYaz(String key, String sym, List<(int, double)> pts) {
    _sonIyi.remove(key);
    _sonIyi[key] = pts;
    _sonIyiAt[key] = DateTime.now();
    while (_sonIyi.length > _cacheMaxEntries) {
      _sonIyiAt.remove(_sonIyi.keys.first);
      _sonIyi.remove(_sonIyi.keys.first);
    }
    // Mevduat serisi ağdan gelmez, sözleşmeden hesaplanır (düşmez) ve
    // kullanıcıya özeldir — diske yazılmaz. Demo verisi de yazılmaz.
    if (sym.toUpperCase().startsWith(mevduatOneki) || DemoModu.aktif) return;
    final depo = kaliciDepo;
    if (depo != null) {
      CrashReporter.arkaPlan(depo.yaz(key, pts),
          reason: 'history_service.sonIyiDiske');
    }
  }

  /// Çekim düştüğünde dönülecek seri: bellekteki son iyi → disk → boş.
  ///
  /// Gün içi (`1d`) seride yalnızca BUGÜNE ait kopya kullanılır: dünün gün
  /// içi serisi bugünün grafiğine ve gün başı referansına karışırsa
  /// "bugün" yüzdesi yanlış güne bağlanır — o durumda düz tohum daha
  /// dürüsttür (ekranda "gün içi veri yok" rozetiyle açıklanır).
  static Future<List<(int, double)>> _sonIyiOku(String key, String range) async {
    var seri = _sonIyi[key];
    if (seri == null) {
      final depo = kaliciDepo;
      if (depo == null || DemoModu.aktif) return const [];
      final kayit = await depo.okuKayit(key);
      if (kayit == null) return const [];
      // Disk okunurken ağdan taze seri gelmiş olabilir: onu ezme.
      seri = _sonIyi[key];
      if (seri == null) {
        seri = kayit.noktalar;
        _sonIyi[key] = seri;
        _sonIyiAt[key] = kayit.at;
      }
    }
    if (range == '1d' && !_bugunIcinde(seri)) return const [];
    return seri;
  }

  static bool _bugunIcinde(List<(int, double)> seri) {
    if (seri.isEmpty) return false;
    final son = DateTime.fromMillisecondsSinceEpoch(
        seri.fold<int>(0, (m, p) => p.$1 > m ? p.$1 : m));
    final simdi = gunIciSaat();
    return son.year == simdi.year &&
        son.month == simdi.month &&
        son.day == simdi.day;
  }

  // ── TEK ÇEKİM KAPISI ──────────────────────────────────────────────────────
  //
  // Dört grafik yolu buraya kadar üç ayrı yerel closure ile çekim yapıyordu
  // (`getHistorySafe`, `getHistorySafeFor`, `_fetchSafe`). Üçü de aynı şeyi
  // yapıyor gibi görünüyordu ama AYRIŞMIŞLARDI:
  //   · timeout YALNIZCA `_fetchSafe`'te vardı — 2026-09-13'te konan 8
  //     saniyelik üst sınır gün içi ve günlük yollarda hiç uygulanmıyordu
  //     (tek koruma alt katmandaki 15 sn'ydi, yani "kimse bu kadar beklemez"
  //     şikâyeti o yollarda hâlâ geçerliydi),
  //   · uçuşan istek tekilleştirmesi hiçbirinde yoktu: takip listesindeki 10
  //     satır aynı anda `USDTRY=X` isterse 10 ayrı HTTP çağrısı gidiyordu,
  //   · boş yanıt hiç hatırlanmıyordu, bu yüzden veri VERMEYEN bir sembol her
  //     tazelemede yeniden isteniyor ve her seferinde timeout'a kadar
  //     bekletiyordu (altın kaynağının "bazen spot, bazen vadeli" savrulmasının
  //     da yakıtı buydu).
  //
  // Tek kapı üçünü birden çözer ve ölçüm (`_cekimSuresiniKaydet`) tek yerden
  // akar.

  /// Aynı anahtar için uçuşan istek — ikinci çağıran AYNI future'a biner.
  static final Map<String, Future<List<(int, double)>>> _ucusanIstekler = {};

  /// Boş dönen anahtarın zaman damgası (negatif önbellek).
  static final Map<String, DateTime> _bosYanitAt = {};

  /// Boş yanıt bu süre boyunca tekrar SORULMAZ.
  ///
  /// Kalıcı önbelleğe almak yanlış olurdu: Yahoo'nun boşluğu çoğu zaman
  /// geçici (429, kısa kesinti) ve 15 dakika boyunca veriyi reddetmek
  /// grafiği gereksiz yere sakat bırakırdı. 60 saniye, bir ekran açılışı
  /// boyunca aynı ölü sembolü defalarca sormayı keser ama toparlanmayı da
  /// geciktirmez.
  static const _bosYanitTtl = Duration(seconds: 60);

  /// Ham seri çekimi — TESTLER için değiştirilebilir.
  ///
  /// `tefasNavGozlemKaynagi` ile aynı desen: servis singleton ve http
  /// istemcisi private olduğu için ağ mock'lanamıyor; enjekte edilebilir tek
  /// kapı, önbellek/tekilleştirme davranışını ağa çıkmadan ölçülebilir yapar.
  @visibleForTesting
  static Future<List<(int, double)>> Function(
    String sym,
    String range,
    String? interval,
  ) seriCekici = _agdanCek;

  /// Testler enjeksiyonu geri almak için bunu kullanır.
  @visibleForTesting
  static Future<List<(int, double)>> Function(String, String, String?)
      get varsayilanSeriCekici => _agdanCek;

  /// Gün içi motorunun "şimdi"si — testler için enjekte edilebilir.
  ///
  /// Tohum slotlarını (veri gelmeden önceki gece saatleri) sınayan test
  /// gün başından birkaç saat sonrasına ihtiyaç duyuyor; duvar saatine
  /// bağlı kalsaydı gece yarısına yakın koşularda atlanır ya da kırmızı
  /// olurdu (`TECHNICAL_DEBT.md`: "İki test cihaz saatine bağlı").
  ///
  /// `@visibleForTesting` DEĞİL (2026-11-10): `IntradaySeriesCache` de
  /// varsayılan saatini buradan okur — seriyi bu motor kuruyor, önbelleğin
  /// gün/tazelik kararı başka saatten okunmamalı. Üretimde yalnız OKUNUR;
  /// değiştiren tek yer testlerdir.
  static DateTime Function() gunIciSaat = DateTime.now;

  /// GÜNLÜK (gün içi) dökümün ağa çıkmayan, eldeki son iyi serilerden
  /// kurulan hâli (önce-eski-seri, 2026-10-25; bkz. [eldekiSeriyle]).
  ///
  /// Üç kaynağın üçü de eldeki-kipte: sembol serileri (`seriCek`, yalnız
  /// bugünün kopyası — [_bugunIcinde] + [bayatKullanilirMi]), yurt içi kayıt
  /// (bellek ya da diskteki BUGÜNÜN kaydı) ve TEFAS yayın gözlemi (yalnız
  /// bellekte bugün alınmışsa). Biri yoksa `null`. Çizilen seans bugün
  /// değilse de `null` (hafta sonu Cuma'yı çizen seri "bugünün" serisi
  /// değil; GÜNLÜK eski seri yalnız bugünden).
  Future<({PortfolioHistoryBreakdown sonuc, DateTime zaman})?>
      getPortfolioHistoryHourlyBreakdownEldeki(List<Asset> assets) async {
    final r = await eldekiSeriyle(
        () => getPortfolioHistoryHourlyBreakdown(assets, 24));
    if (r == null || r.sonuc.total.length < 2) return null;
    final seans = r.sonuc.seansGunu;
    final bugun = dayKey(gunIciSaat());
    if (seans == null || dayKey(seans) != bugun) return null;
    return r;
  }

  /// Dar/geniş pencere kararının "şimdi"si ([darPencereyiKapsar]) — eşitlik
  /// testi sahte sağlayıcının saatini verir.
  @visibleForTesting
  static DateTime Function() pencereSaati = DateTime.now;

  static Future<List<(int, double)>> _agdanCek(
          String sym, String range, String? interval) =>
      interval == null
          ? PriceService.instance.fetchHistory(sym, range)
          : PriceService.instance.fetchHistoryAtInterval(sym, range, interval);

  /// Fiyat serisi çeker: önbellek → negatif önbellek → uçuşan istek → ağ.
  ///
  /// Hata ve zaman aşımı BOŞ LİSTE döner (karar, istisna değil): çağıran
  /// yedek kaynağa ya da `currentPrice` seed'ine düşer.
  ///
  /// İki bölge kipi ([eldekiSeriyle], [tazelikle]) bu kapıda okunur; ikisi
  /// de yoksa davranış birebir eskisi.
  Future<List<(int, double)>> seriCek(String sym, String range,
      {String? interval}) {
    final key = interval == null ? '${sym}_$range' : '${sym}_${range}_$interval';
    final eldeki = Zone.current[_eldekiKipi];
    if (eldeki is _SeriTazelikKaydi) {
      return _eldekiSeri(key, range, interval, eldeki);
    }
    final cekim = _seriCekKapi(sym, range, interval, key);
    final iz = Zone.current[_tazelikIzi];
    if (iz is! _SeriTazelikKaydi) return cekim;
    return cekim.then((pts) {
      // Taze = süreli önbellekte (bu çekimden ya da TTL içindeki öncekinden).
      // Değilse dönen dolu seri son iyi kopyadır: çekim boş, hatalı ya da
      // zaman aşımlı döndü.
      if (pts.isNotEmpty && _cacheGet(key, ttl: _seriTtl(range)) == null) {
        iz.bayat(_sonIyiAt[key]);
      }
      // Hiç seri yok (ağ düştü, son iyi kopya da yok): hesap bu bileşeni
      // `currentPrice` tohumuyla DÜZ çizer. Performans'ın disk kopyası bu
      // sonucu "taze" sayıp yerine koymasın (`ZoomDataController`).
      if (pts.isEmpty) iz.bosBilesen = true;
      return pts;
    });
  }

  /// Gün içi seriler daha çabuk eskir (bkz. `_intradayCacheTtl`).
  static Duration? _seriTtl(String range) =>
      range == '1d' ? _intradayCacheTtl : null;

  Future<List<(int, double)>> _seriCekKapi(
      String sym, String range, String? interval, String key) {
    final cached = _cacheGet(key, ttl: _seriTtl(range));
    if (cached != null) return Future.value(cached);

    final bosAt = _bosYanitAt[key];
    if (bosAt != null && DateTime.now().difference(bosAt) <= _bosYanitTtl) {
      return _sonIyiOku(key, range);
    }

    final ucusan = _ucusanIstekler[key];
    if (ucusan != null) return ucusan;

    final istek = _seriCekHam(sym, range, interval, key);
    _ucusanIstekler[key] = istek;
    return istek.whenComplete(() => _ucusanIstekler.remove(key));
  }

  Future<List<(int, double)>> _seriCekHam(
      String sym, String range, String? interval, String key) async {
    final sure = Stopwatch()..start();
    final ham = seriCekici(sym, range, interval);
    try {
      final pts = await ham.timeout(_grafikCekimSuresi);
      _cekimSuresiniKaydet(sym, sure.elapsedMilliseconds, pts.length,
          timedOut: false);
      if (pts.isNotEmpty) {
        _cachePut(key, pts);
        _sonIyiYaz(key, sym, pts);
        _bosYanitAt.remove(key);
        return pts;
      }
      _bosYanitAt[key] = DateTime.now();
      return await _sonIyiOku(key, range);
    } on TimeoutException {
      // Zaman aşımı HATA DEĞİL, bir karar: grafik bu tikte son iyi seriyle
      // (yoksa yedek kaynak ya da `currentPrice` seed'iyle) çizilir.
      _cekimSuresiniKaydet(sym, sure.elapsedMilliseconds, 0, timedOut: true);
      _bosYanitAt[key] = DateTime.now();
      // Geç gelen yanıt ATILMAZ: kripto-seri'nin soğuk başlangıcı gibi
      // 8 sn'yi az aşan çekimler sonraki tikte önbellekten çizilir.
      CrashReporter.arkaPlan(ham.then<void>((gec) {
        if (gec.isEmpty) return;
        _cachePut(key, gec);
        _sonIyiYaz(key, sym, gec);
        _bosYanitAt.remove(key);
      }), reason: 'history_service.gecYanit');
      return _sonIyiOku(key, range);
    } catch (e) {
      if (kDebugMode) debugPrint('seriCek($sym) failed: $e');
      _bosYanitAt[key] = DateTime.now();
      return _sonIyiOku(key, range);
    }
  }

  // ── ÖNCE ESKİ SERİ, SONRA TAZE (stale-while-revalidate, 2026-10-24) ─────
  //
  // Ar-Ge raporu 2026-10-24 §1 (YAP): soğuk açılışta bellek boş; varlık
  // sayfası ve varlık grafiği ağ yanıtı gelene kadar (en çok 8 sn) iskelet
  // gösteriyordu. Diskteki son iyi seri ise yalnız çekim DÜŞERSE okunuyordu.
  // Şimdi ekran iki işi AYNI ANDA başlatır:
  //   · [eldekiSeriyle]: aynı hesap, ama her `seriCek` ağa ÇIKMADAN yalnız
  //     eldeki (bellek/disk) son iyi seriyi okur → soluk çizilir,
  //   · [tazelikle]: normal çekim; dönen serinin son iyi kopyadan mı geldiğini
  //     (ağ düştü) söyler → ekran "son güncelleme: …" yazar, sonsuza dek
  //     soluk kalmaz.
  //
  // Neden `Zone`: hesap motoru (dönüşüm, altın merdiveni, portföy motoru)
  // tek satır değişmeden iki kipte koşar; yeni bir "eldeki" kopyası
  // yazılsaydı iki merdiven ayrışırdı (bu projede tekrar eden hata sınıfı).
  //
  // Uydurma sayı yok: gösterilen her nokta aynı kaynaktan ÖLÇÜLMÜŞ eski
  // veridir. Bir bileşen eksik ya da çok eskiyse ([bayatKullanilirMi]) hiç
  // gösterilmez — eksik bileşenle hesap başka bir sayı üretirdi (ör. spot
  // altın yokken vadeli merdivene düşmek).
  //
  // Kapsam: tek varlık sayfası ve varlık detay grafiği (GÜNLÜK dahil,
  // 2026-10-25: yurt içi kayıt ve TEFAS gözlemi de eldeki-kipte, bkz.
  // [getPortfolioHistoryHourlyBreakdownEldeki]). Performans sekmesinin
  // portföy serisi bu kipi KULLANMAZ: orada eski seri ile yeni lotlar
  // karışabilirdi (rapor maddesi). O sekme 2026-10-25'ten beri ekranın son
  // çizdiği portföy serisini lot defterinin parmak iziyle saklar ve yalnız
  // aynı defterde soluk açar (`PortfoySeriDepo`) — motor ikinci kipte koşmaz.

  static final Object _eldekiKipi = Object();
  static final Object _tazelikIzi = Object();

  /// Günlük/haftalık eski seri en fazla bu kadar eski olabilir (rapor:
  /// "haftalar önceki bir seri soluk da olsa yanıltır"). Disk zaten 7
  /// günden eskisini okumaz (`SeriDiskDepo.azamiYas`); kural burada da
  /// açıkça durur ki depo sınırı değişirse ekran sessizce bayatlamasın.
  static const bayatAzamiYas = Duration(days: 7);

  /// Saatlik ve daha ince seri (1H dönemi): yedi günlük pencerede yedi
  /// günlük eski seri pencerenin tamamını kaydırır. Bir gün.
  static const bayatSaatlikAzamiYas = Duration(days: 1);

  /// Eski seri gösterilebilir mi? Gün içi (`1d`) yalnız bugünün kopyası
  /// ([_bugunIcinde], `_sonIyiOku` uygular); saatlik bir gün; kalanı yedi gün.
  @visibleForTesting
  static bool bayatKullanilirMi({
    required String range,
    String? interval,
    required DateTime olculdu,
    DateTime? simdi,
  }) {
    if (range == '1d') {
      final s = simdi ?? gunIciSaat();
      return olculdu.year == s.year &&
          olculdu.month == s.month &&
          olculdu.day == s.day;
    }
    final yas = (simdi ?? DateTime.now()).difference(olculdu);
    final saatlik = interval == '1h' ||
        interval == '15m' ||
        interval == '1m' ||
        (interval == null && range == '5d');
    return yas <= (saatlik ? bayatSaatlikAzamiYas : bayatAzamiYas);
  }

  /// Eldeki-kipte `seriCek`: ağ yok, uçuşan istek/negatif önbellek kaydı yok.
  Future<List<(int, double)>> _eldekiSeri(String key, String range,
      String? interval, _SeriTazelikKaydi kayit) async {
    final cached = _cacheGet(key, ttl: _seriTtl(range));
    if (cached != null) return cached;
    final seri = await _sonIyiOku(key, range);
    final at = _sonIyiAt[key];
    if (seri.isEmpty ||
        at == null ||
        !bayatKullanilirMi(range: range, interval: interval, olculdu: at)) {
      kayit.eksik = true;
      return const [];
    }
    kayit.bayat(at);
    return seri;
  }

  static _SeriTazelikKaydi? _ustKayit() {
    final e = Zone.current[_eldekiKipi];
    if (e is _SeriTazelikKaydi) return e;
    final t = Zone.current[_tazelikIzi];
    return t is _SeriTazelikKaydi ? t : null;
  }

  /// [hesap]'ı (varsa) açık kipin AYRI bir kaydıyla koşar; çağıran sonucu
  /// kullanırsa kaydı üstekine [_SeriTazelikKaydi.ekle] ile katar.
  static Future<(T, _SeriTazelikKaydi?)> _altKayitla<T>(
      Future<T> Function() hesap) async {
    final eldeki = Zone.current[_eldekiKipi] is _SeriTazelikKaydi;
    if (!eldeki && _ustKayit() == null) return (await hesap(), null);
    final alt = _SeriTazelikKaydi();
    final r = await runZoned(hesap,
        zoneValues: {eldeki ? _eldekiKipi : _tazelikIzi: alt});
    return (r, alt);
  }

  /// [hesap]'ı ağa çıkmadan, yalnız eldeki son iyi serilerle koşar.
  ///
  /// Dönen `zaman` kullanılan EN ESKİ bileşenin ölçüldüğü an. Bileşenlerden
  /// biri yoksa ya da tazelik sınırını aşıyorsa `null` (ekran iskelette
  /// kalır); hepsi zaten süreli önbellekteyse de `null` (taze yol anında
  /// döner, eski kopyaya gerek yok).
  static Future<({T sonuc, DateTime zaman})?> eldekiSeriyle<T>(
      Future<T> Function() hesap) async {
    final kayit = _SeriTazelikKaydi();
    final sonuc =
        await runZoned(hesap, zoneValues: {_eldekiKipi: kayit});
    final zaman = kayit.enEski;
    if (kayit.eksik || zaman == null) return null;
    return (sonuc: sonuc, zaman: zaman);
  }

  /// [hesap]'ı normal koşar; dönen seri son iyi kopyadan geldiyse (ağ
  /// boş/hatalı/zaman aşımı) `bayatZaman` o kopyanın ölçüldüğü an.
  /// `bosBilesen`: bileşenlerden biri HİÇ gelmedi (son iyi kopyası da yok);
  /// sonuç o bileşeni düz tohumla taşır, tam ölçüm değildir.
  static Future<({T sonuc, DateTime? bayatZaman, bool bosBilesen})>
      tazelikle<T>(Future<T> Function() hesap) async {
    final kayit = _SeriTazelikKaydi();
    final sonuc = await runZoned(hesap, zoneValues: {_tazelikIzi: kayit});
    return (
      sonuc: sonuc,
      bayatZaman: kayit.enEski,
      bosBilesen: kayit.bosBilesen,
    );
  }

  /// Verilen varlıkların ilgili periyot için (örn. 365 gün) geçmiş fiyatlarını
  /// gün-den-güne hesaplar. Dönen map: { UNIX_MILLIS: TOPLAM_PORTFOY_DEGERI_TRY }
  ///
  /// [simulate] true iken: her lot'un `addedDate`'i ve alım/satış geçmişi
  /// yok sayılır — tüm dönem boyunca bugünkü net miktar sabit tutulur.
  /// "Şu anki portföyüm o zaman elimde olsaydı ne olurdu?" senaryosunu
  /// çizer. Bu modda arayan `assets` olarak aggregate edilmiş (net)
  /// display-asset listesini verir; buy/sell ayrımı olmaz.
  ///
  /// DİKKAT — simülasyon "hiç satmasaydım" DEĞİLDİR. Gelen liste zaten net
  /// pozisyondur: 100 alıp 40 sattıysan simülasyon 60 adet üzerinden çizer,
  /// satılan 40 hiç var olmamış sayılır. Senaryo "bu portföyü daha erken
  /// kursaydım"dır. Bu bilinçli bir ürün kararıdır (kullanıcı onayı
  /// 2026-08-10); davranış `test/simulation_semantics_test.dart` içinde
  /// sabitlenmiştir — değiştirmeden önce o testi ve sahibini kontrol et.
  Future<Map<int, double>> getPortfolioHistory(
      List<Asset> assets, int periodDays,
      {bool simulate = false}) async {
    // Haftalık (7 gün) → saatlik veri: `5d` range + `1h` interval.
    // Diğer dönemler günlük veya haftalık.
    final bool hourly = periodDays <= 7;

    // Range dönemi KAPSAMAK zorunda: dar bir range portföy çizgisini sessizce
    // kırpar ve grafik, seçilen dönemin yalnızca sağ dilimini gösterir.
    // Eski merdivende iki delik vardı — 91-180 gün `'3mo'`e (90 gün) düşüyor,
    // 365 günün üstü de `'1y'`de kalıyordu. `getSymbolHistory` ile aynı
    // aileden hata; ikisi de kapatıldı.
    //
    // **Merdiven artık [rangeForPeriod] ile ORTAK.** Burada ayrı bir kopya
    // duruyordu ve `getSymbolHistory`'ninkiyle ayrışmıştı: GÜNLÜK'te sembol
    // `'1d'` çekerken portföy `'5d'`, 1H'de sembol `'1mo'` çekerken portföy
    // yine `'5d'` çekiyordu. Aynı grafikte iki seri iki farklı pencereden
    // geliyordu (ölçüldü: GÜNLÜK'te 96 saatlik kayma). İki kopya tutmak bu
    // projede tekrar eden hata sınıfı; tek kaynağa indirildi.
    final range = rangeForPeriod(periodDays);
    // Testler bu değeri ağa çıkmadan denetler — `range` yerel bir değişken
    // olduğu sürece merdivenin yeniden ayrışması hiçbir testle yakalanamıyordu
    // (sabotaj denendi, tüm testler geçti).
    debugSonKullanilanRange = range;

    // Haftalık'ta saat başına, diğerlerinde gece yarısına normalize.
    int normalizeTs(int ms) {
      final d = DateTime.fromMillisecondsSinceEpoch(ms);
      if (hourly) {
        return DateTime(d.year, d.month, d.day, d.hour).millisecondsSinceEpoch;
      }
      return dayKey(d).millisecondsSinceEpoch;
    }

    final groupedPoints = <int, double>{};
    final now = DateTime.now();

    // Her bir varlık için günlük fiyat eşleşmesi tutalım donmuş/gerçek fiyatlar
    final Map<String, Map<int, double>> tickerNormalizedDaily = {};

    final Map<int, double> usdTryHistory = {};
    final Map<int, double> goldHistory = {};

    final bool needsGold = assets.any((a) => a.type == AssetType.altin);
    final bool needsUsd = assets.any((a) => a.currency == 'USD') || needsGold;

    // Önbellek, tekilleştirme, timeout ve ölçüm TEK KAPIDA (bkz. `seriCek`).
    Future<List<(int, double)>> getHistorySafe(String sym) =>
        seriCek(sym, range);

    // -- Ağ çağrıları --
    //
    // Tüm semboller TEK SEFERDE başlatılır. Eskiden USD → altın → her ticker
    // sırayla `await` ediliyordu: 15 varlıklı bir portföyde 15 gidiş-dönüş
    // ardışık toplanıyor ve grafik ekranı saniyelerce spinner gösteriyordu.
    // İstekler birbirinden bağımsız olduğu için paralel başlatılabilir;
    // toplam süre en yavaş tek isteğe iner. (`getHistorySafe` zaten kendi
    // içinde hata yutar, bu yüzden `Future.wait` bir sembol patlasa da
    // diğerlerini düşürmez.)
    //
    // Not: altın hesabı USD serisine bağımlı — ikisi paralel ÇEKİLİR ama
    // dönüşüm her ikisi de geldikten sonra yapılır (sıra korunur).
    final usdFuture = needsUsd
        ? getHistorySafe(FiyatKaynagi.usdTry)
        : Future.value(const <(int, double)>[]);
    // Altın: spot (`XAUTRY=X`) ÖNCE, vadeli (`GC=F`) yedek — merdiven
    // `altinGramSerisi`'nde. İkisi de burada PARALEL başlar; eskiden bu yol
    // yalnızca `GC=F` çekiyordu, yani gün içi tabı spot ölçeğindeyken 1H/1A/
    // 6A/1Y tabları kalıcı olarak vadeli (primli) ölçekteydi.
    final goldTryFuture = needsGold
        ? getHistorySafe(FiyatKaynagi.xauTry)
        : Future.value(const <(int, double)>[]);
    final goldFuture = needsGold
        ? getHistorySafe(FiyatKaynagi.xauUsd)
        : Future.value(const <(int, double)>[]);

    // Çekilecek benzersiz ticker'ları önce topla — aynı ticker'ın birden çok
    // lot'u varsa tek istek yapılsın.
    final tickerFutures = <String, Future<List<(int, double)>>>{};
    for (final a in assets) {
      if (!a.isBuy) continue;
      if (a.quantity <= 0) continue;
      final fetchable = a.type == AssetType.hisse ||
          a.type == AssetType.emtia ||
          a.type == AssetType.kripto ||
          FiyatKaynagi.eurobondSerili(a) ||
          (a.type == AssetType.doviz && a.ticker.isNotEmpty) ||
          (a.type.fiyatlamaTuru == AssetType.fon && a.ticker.isNotEmpty);
      if (!fetchable) continue;
      tickerFutures.putIfAbsent(a.ticker, () => getHistorySafe(a.ticker));
    }

    if (needsUsd) {
      final usdPoints = await usdFuture;
      for (final p in usdPoints) {
        usdTryHistory[normalizeTs(p.$1)] = p.$2;
      }
      // Kur serisi CANLI kura hizalanır — tek kur gerçeği
      // (bkz. `kurSerisiniHizala`).
      final hizali = kurSerisiniHizala(usdTryHistory, canliKur());
      if (!identical(hizali, usdTryHistory)) {
        usdTryHistory
          ..clear()
          ..addAll(hizali);
      }
    }

    if (needsGold) {
      final xauTryPoints = await goldTryFuture;
      final xauUsdPoints = await goldFuture;
      final sonuc = altinGramSerisi(
        xauTry: {for (final p in xauTryPoints) normalizeTs(p.$1): p.$2},
        xauUsd: {for (final p in xauUsdPoints) normalizeTs(p.$1): p.$2},
        usdTry: usdTryHistory,
        // Burada eskiden `usdRate = 35.0` varsayılanı vardı: kur serisi boş
        // dönünce (Yahoo düşer/429 verir) TÜM altın günleri uydurma bir kurla
        // fiyatlanıyor ve seri sessizce ~%17 aşağı kayıyordu. Artık kuru
        // bulunamayan nokta seriye hiç girmez.
        kurBul: (kur, ts) => _closestOrNull(kur, ts),
      );
      goldHistory.addAll(sonuc.seri);
      debugSonAltinKaynagi = sonuc.kaynak;
    }

    // Altın serisi CANLI ölçeğe kalibre edilir — gerekçe `altinKalibrasyonu`
    // dokümantasyonunda. Bu yolda da son nokta `liveTotal` ile eziliyor,
    // yani kalibrasyon olmadan sağ uçta aynı yapay basamak oluşur.
    final altinKalibre =
        altinKalibrasyonHaritasi(
            assets: assets,
            gramSerisi: goldHistory,
            kaynak: debugSonAltinKaynagi);

    // Hisse, Emtia, Döviz ve TEFAS Fon API Verileri.
    // Fiyat serileri yukarıda zaten paralel başlatıldı (sadece BUY lot'ları,
    // ticker başına tek istek) — burada yalnızca sonuçlar toplanır.
    for (final entry in tickerFutures.entries) {
      final rawPts = await entry.value;
      final map = <int, double>{};
      for (final p in rawPts) {
        map[normalizeTs(p.$1)] = p.$2;
      }
      tickerNormalizedDaily[entry.key] = map;
    }

    // Her lot için "o gün geçerli miktar":
    // - simulate=true: addedDate yok sayılır, quantity tüm dönem boyunca
    //   sabit → "şu anki portföyümü geçmişte tutsaydım" senaryosu.
    // - simulate=false (gerçek):
    //   * Buy lot: addedDate <= dayTs ise +quantity, aksi 0.
    //   * Sell lot: addedDate <= dayTs ise -quantity.
    //   * deleteLog: skip.
    double signedQtyOnDay(Asset a, int dayTs) {
      // Temettü nakit hareketidir, miktara girmez. deleteLog da mezar taşı.
      // Bu satır olmadan aşağıdaki `isSell ? -q : +q` temettüyü alım sayardı.
      if (a.isQuantityNeutral) return 0.0;
      // Yumuşak silinmiş lot grafiğe girmez: silinen varlık "hiç olmamış"
      // sayılır. Kayıt ledger'da durur (hareket geçmişi için) ama miktarı
      // hiçbir günde sayılmaz.
      if (a.isDeleted) return 0.0;
      // Simülasyonda arayan NET (aggregate) liste verir, yani sell lot
      // beklenmez. Yine de işaret korunur: kardeş fonksiyon
      // `getPortfolioHistoryAtResolution.signedQtyOnSlot` bunu zaten
      // yapıyordu ve iki kopyanın ayrışması bu projede yaşanmış bir hata
      // sınıfıdır. Ham lot listesi yanlışlıkla verilirse satılan miktar
      // burada EKLENİR ve portföy olduğundan büyük görünürdü.
      if (simulate) return a.isSell ? -a.quantity : a.quantity;
      final addedTs = normalizeTs(a.addedDate.millisecondsSinceEpoch);
      if (addedTs > dayTs) return 0.0;
      return a.isSell ? -a.quantity : a.quantity;
    }

    // -- Toparlama ve Hizalama --
    // Haftalık'ta saat başına, diğerlerinde gün başına grid oluştur.
    //
    // **Grid `now`'a değil son İŞ GÜNÜNE çapalanır.** Saatlik grid hafta sonu
    // slotlarını atlar (aşağıdaki `weekday` kontrolü); pencere `now`'dan
    // geriye sayınca Pazar günü "GÜNLÜK" seçildiğinde 24 slotun tamamı Cts/Paz
    // oluyor ve portföy çizgisi TAMAMEN kayboluyordu (ölçüldü: Pazar → 0 slot,
    // Cumartesi → 9 slot). Aynı anda takip varlıkları Cuma seansını
    // gösteriyordu, çünkü `clipToPeriod` son VERİ noktasına çapalanır.
    // İki seri aynı grafikte farklı pencerelerden geliyordu.
    //
    // Çapayı son iş gününe almak `clipToPeriod`'un hafta sonu kuralıyla aynı
    // anlamı verir: "son bir günlük hareket" = son seans.
    for (final dayTs in gridSlotlari(
      now: now,
      periodDays: periodDays,
      hourly: hourly,
      yediGun: assets.any(FiyatKaynagi.yediGun),
    )) {
      double dayTotalValue = 0.0;

      for (final a in assets) {
        try {
          final qty = signedQtyOnDay(a, dayTs);
          if (qty == 0) continue;

          double assetDayVal = 0.0;

          if (a.type == AssetType.altin) {
            if (goldHistory.isNotEmpty) {
              // Ağırlık tablosu `PriceService`'te tutulur. Burada duran yerel
              // kopya ALTIN_RESAT'ı ATLIYORDU (tabloda 7.216 ile var ama
              // koşul zincirinde yoktu) ve `?? 1.0` sessizce gram altına
              // düşürüyordu. Kardeş iki yol (`...HourlyBreakdown`,
              // `...BreakdownAtResolution`) aynı hatadan ötürü zaten ortak
              // tabloya taşınmıştı; ÜÇÜNCÜ kopya olan burası geride kalmıştı.
              //
              // Sonucu ölçülmüş iki belirtiydi (kullanıcı bildirimi
              // 2026-09-12, "altının datası grafiği çizilmiyor ancak
              // kar/zararda 0 da farklı"): Reşat için geçmiş seri 7.216 kat
              // küçük çiziliyor (birim ~6.200 ₺), son nokta ise canlı fiyatla
              // (~34.000 ₺) EZİLDİĞİ için grafik dümdüz bir taban + tek dikey
              // sıçrama oluyordu — ölçülen oran 5,17 kat. Kâr/zarar `Asset.
              // currentPrice` üzerinden hesaplandığı için doğru kalıyor;
              // "grafik yok ama kâr/zarar var" ayrışması tam olarak buradan.
              final double factor = PriceService.goldWeightFactor(a.ticker);
              final double price = _getClosestPrice(goldHistory, dayTs, null);
              final double kal = altinKalibre[a.ticker] ?? 1.0;
              assetDayVal = price * factor * kal * qty;
            } else {
              // Ölçülemeyen varlık o günü DÜŞÜRMEZ, yalnızca kendisi
              // toplama girmez (uydurma fiyat üretmekten iyidir).
              final f = _flatFallback(a);
              if (f == null) continue;
              assetDayVal = f * (qty / a.quantity);
            }
          } else if (a.type == AssetType.hisse ||
              a.type == AssetType.emtia ||
              a.type == AssetType.kripto ||
              FiyatKaynagi.eurobondSerili(a) ||
              a.type.fiyatlamaTuru == AssetType.fon ||
              a.type == AssetType.doviz) {
            final map = tickerNormalizedDaily[a.ticker] ?? {};
            if (map.isNotEmpty) {
              // BES de fonun gerçek serisiyle: açılıştan önce düz çizgi
              // kuralı kaldırıldı (kullanıcı kararı 2026-10-04, gerekçe
              // `SozlesmeNotifier.besAc`).
              double price = _getClosestPrice(map, dayTs, null);
              // Kur: serinin kendi kuru → yoksa canlı kur → yoksa ÖLÇÜM YOK.
              // Sabit 35.0 varsayılanı buradaydı ve kur serisi boş döndüğü
              // her turda portföyü sessizce yanlış gösteriyordu.
              double? usdRate;
              if (a.currency == 'USD') {
                usdRate = usdTryHistory.isNotEmpty
                    ? _getClosestPrice(usdTryHistory, dayTs, null)
                    : canliKur();
                if (usdRate == null || usdRate <= 0) continue;
                price *= usdRate;
              }
              assetDayVal = price * qty;
            } else {
              final f = _flatFallback(a);
              if (f == null) continue;
              assetDayVal = f * (qty / a.quantity);
            }
          } else {
            final f = _flatFallback(a);
            if (f == null) continue;
            assetDayVal = f * (qty / a.quantity);
          }

          dayTotalValue += assetDayVal;
        } catch (e) {
          // Bir lot'un günü hesaplanamazsa, sadece o günkü işaretli
          // katkıyı fallback ile ekle — yine de negatif olamaz. Fallback de
          // ölçülemiyorsa (kur yok) o lot bu güne HİÇ girmez: sıfır EKLEMEK
          // "değeri sıfırdı" demek olurdu, oysa doğru ifade "ölçülemedi".
          final f = _flatFallback(a);
          if (f == null) continue;
          dayTotalValue += f;
        }
      }

      // Geçmişte satılan miktarlar buy'lardan büyük olsa (edge case)
      // negatif toplam çıkmasın.
      if (dayTotalValue < 0) dayTotalValue = 0;
      groupedPoints[dayTs] = dayTotalValue;
    }

    // Bugünün noktasını anlık portföy değerine sabitle (Yahoo API'sindeki
    // son gün datası bazen geç güncellenir; ana ekranla tutarlılık için).
    //
    // NOT: Altın için `currentPrice` adet fiyatı (Cumhuriyet ~40k gibi) iken
    // geçmiş serisi gram22k × factor × qty üzerinden hesaplanır.
    //
    // ⚠️ Burada eskiden "ölçekler aynı" yazıyordu; DEĞİLDİ. Geçmiş seri
    // uluslararası spot'tan (`XAUTRY=X` / `GC=F`), canlı fiyat ise yurt içi
    // kotasyondan (truncgil) geliyor ve aralarında kalıcı bir makas var.
    // Bu satırın varsayımı yüzünden altın grafiklerinin SAĞ UCUNDA fiyat
    // hareketi olmayan dik bir basamak oluşuyordu. Seri artık yukarıda
    // `altinKalibre` ile canlı ölçeğe taşınıyor; aşağıdaki hizalama da o
    // sayede süreklilik bozmadan çalışıyor.
    final todayTs = normalizeTs(now.millisecondsSinceEpoch);
    if (groupedPoints.containsKey(todayTs)) {
      double liveTotal = 0.0;
      bool skipOverwrite = false;
      // Sahip + pozisyon kovaları — gerekçe gün içi yoldaki ikiziyle AYNI
      // (2026-09-22): kapanmış pozisyonun negatif kalıntısı toplama
      // girmemeli, yoksa canlı toplam `ownerScopedTotalValue`'dan ayrışır
      // ve serinin ucu sahte bir hareket gösterir. İki kopyanın ayrışması
      // bu projede yaşanmış bir hata sınıfıdır, bu yüzden kural burada da
      // birebir uygulanır.
      final kovaDeger = <String, double>{};
      final kovaMiktar = <String, double>{};
      for (final a in assets) {
        if (a.isDeleteLog) continue;
        final qty = signedQtyOnDay(a, todayTs);
        if (qty == 0) continue;
        final price = a.currentPrice > 0 ? a.currentPrice : 0.0;
        if (price <= 0) {
          skipOverwrite = true;
          break;
        }
        // Canlı toplam, ekrandaki kurla AYNI kurdan hesaplanır; seri kuru
        // yalnızca canlı kur hiç bilinmiyorsa devreye girer. Eskiden burada
        // `40.0` sabiti vardı ve grafiğin son noktası ile kâr/zarar çipi
        // farklı kurlardan iki ayrı sayı üretiyordu.
        double? liveUsd = canliKur();
        if (liveUsd == null && usdTryHistory.isNotEmpty) {
          liveUsd = usdTryHistory.values.last;
        }
        if (a.currency == 'USD' && (liveUsd == null || liveUsd <= 0)) {
          skipOverwrite = true;
          break;
        }
        final tryPrice = a.currency == 'USD' ? price * liveUsd! : price;
        final kova = '${a.userId}|${positionKey(a)}';
        kovaDeger[kova] = (kovaDeger[kova] ?? 0) + tryPrice * qty;
        kovaMiktar[kova] = (kovaMiktar[kova] ?? 0) + qty;
      }
      kovaDeger.forEach((kova, deger) {
        if ((kovaMiktar[kova] ?? 0) <= 0.0000001) return;
        liveTotal += deger;
      });
      if (liveTotal < 0) liveTotal = 0;
      // TradingView tarzı: son bar canlı fiyattır — tarihsel bar'lara asla
      // dokunma, sapma eşiği kullanma. %30 kural, gerçek büyük hareketlerde
      // (yeni alım, döviz sıçraması) canlı toplamı bastırıp grafiği yanıltıyor.
      if (!skipOverwrite && liveTotal > 0) {
        groupedPoints[todayTs] = liveTotal;
      }
    }

    // Outlier smoothing: bir gün önceki ve sonraki noktaya göre >%1.5 sapan ama
    // önceki-sonraki arası fark %1'den az olan tek-gün spike'ları temizle. Bu,
    // Yahoo'nun bazı sembollerdeki tek-gün eksik/geç verisinden gelen V-dip
    // artefaktlarını (gerçek trend olmadan) yumuşatır.
    smoothSpikes(groupedPoints, deviation: 0.015, neighborGap: 0.01);

    // Takip/karşılaştırma serileriyle AYNI kırpma. Grid zaten `periodDays`
    // adım üretiyor, ama kırpma iki şeyi garanti eder:
    //   · pencere sembol serileriyle bire bir aynı kuralla kapanır
    //     (`clipToPeriod` son veri noktasına çapalanır),
    //   · yüzde tabanı dönem içinde kalır. Kırpma yokken GÜNLÜK'te portföy
    //     çizgisi dönem başına göre değil BEŞ GÜN öncesine göre normalize
    //     oluyordu; ölçülen hata %1,00 yerine %10,02 (9 puan) idi ve aynı
    //     yanlış rakam açıklama satırına da yazılıyordu.
    return clipToPeriod(groupedPoints, periodDays);
  }

  double _getClosestPrice(
      Map<int, double> map, int targetTs, double? fallbackValue) {
    final exact = map[targetTs];
    if (exact != null) return exact;
    // Yoksa en yakın geçmiş tarihi (haftasonu durumu vs) bul.
    // Intraday'de slot × varlık başına çağrılır — sıralı indeks + ikili
    // arama şart (bkz. _sortedKeys). Eskiden her çağrıda sort + where
    // yapıyordu.
    if (map.isEmpty) return fallbackValue ?? 0.0;
    final sortedKeys = _sortedKeys(map);
    final idx = _floorIndex(sortedKeys, targetTs);
    if (idx >= 0) return map[sortedKeys[idx]]!;
    // Geçmişte yoksa gelecekteki en yakın ilk günü dön
    return map[sortedKeys.first]!;
  }

  /// [getPortfolioHistory]'nin son çağrıda kullandığı Yahoo range'i.
  ///
  /// Yalnızca test gözlemi içindir; üretimde okunmaz. Var olma sebebi:
  /// `range` yerel bir değişken olduğu için portföy merdiveninin sembol
  /// merdiveninden yeniden ayrışması ağa çıkmayan hiçbir testle
  /// yakalanamıyordu (sabotaj denendi, tüm testler geçti).
  @visibleForTesting
  static String? debugSonKullanilanRange;

  /// Altın serisinin son çağrıda hangi kaynaktan kurulduğu.
  ///
  /// Aynı gerekçe: kaynak seçimi yerel bir karardı ve ARALIKLI bir arızanın
  /// (spot ↔ vadeli geçişi, bkz. [altinGramSerisi]) hangi tarafta olduğu
  /// dışarıdan görülemiyordu. Kullanıcı "bazen oluyor" dediğinde bakılacak
  /// yer burası.
  @visibleForTesting
  static AltinSeriKaynagi? debugSonAltinKaynagi;

  /// Portföy serisinin zaman ızgarası — `{ normalize edilmiş UNIX_MILLIS }`,
  /// eskiden yeniye sıralı.
  ///
  /// Saf fonksiyon ([now] dışarıdan verilir) olmasının SEBEBİ var: hafta sonu
  /// davranışı yalnızca Cumartesi/Pazar günü ortaya çıkıyor. Izgara
  /// `getPortfolioHistory`'nin içinde `DateTime.now()` ile kurulduğu sürece
  /// o dal hafta içi koşan bir testte HİÇ çalışmaz — nitekim ilk yazılan
  /// koruma testi, çapa sabote edildiğinde de geçiyordu (Cuma günü koşuldu).
  /// Izgarayı ayırmak "Pazar günü ne olur" sorusunu doğrudan sorulabilir yapar.
  ///
  /// ## Kurallar
  /// · Saatlik ızgara (dönem ≤ 7 gün) hafta sonu slotlarını ATLAR — Cts/Paz
  ///   platosu trading uygulamalarında gösterilmez.
  /// · Bu yüzden pencere de hafta sonundan BAŞLAYAMAZ: [_sonIsGunu] ile son
  ///   iş gününe çapalanır. Aksi halde Pazar günü "GÜNLÜK" seçildiğinde
  ///   24 slotun tamamı elenir ve seri boş döner (ölçüldü: Pazar → 0 slot).
  /// · Günlük ızgara (dönem > 7 gün) hafta sonunu ELEMEZ; haftada 5 nokta ile
  ///   7 nokta arasındaki fark uzun dönemde önemsiz.
  /// · [yediGun] (çizilen kümede kripto var): hafta sonu hiç elenmez, çapa
  ///   da çekilmez — kriptonun seansı takvimin kendisi.
  @visibleForTesting
  static List<int> gridSlotlari({
    required DateTime now,
    required int periodDays,
    required bool hourly,
    bool yediGun = false,
  }) {
    int normalizeTs(int ms) {
      final d = DateTime.fromMillisecondsSinceEpoch(ms);
      if (hourly) {
        return DateTime(d.year, d.month, d.day, d.hour).millisecondsSinceEpoch;
      }
      return dayKey(d).millisecondsSinceEpoch;
    }

    // ## Hafta sonu YALNIZCA tek günlük pencerede elenir
    //
    // Eleme, 24 saatlik pencerenin hafta sonunda tümüyle boşalmasını
    // önlemek için konmuştu: "son 24 saat" yerine "son 24 SEANS SAATİ"
    // çizilir ve çizgi kaybolmaz.
    //
    // Ama kural ÇOK GÜNLÜ pencerelerde (1H = 7 gün, saatlik) zararlıydı:
    // Cumartesi bakıldığında 12 Eylül ızgarada HİÇ üretilmiyor, grafik
    // 11 Eylül'de bitiyordu. Kullanıcı bildirimi 2026-09-12: "1H'de
    // 12 Eylül datasını göremiyorum."
    //
    // Çok günlü pencerede boşalma riski zaten yok (hafta sonu en fazla
    // iki günü kaplar, geriye beş seans günü kalır). Kapalı günler
    // ızgarada DURUR ve `_getClosestPrice` son kapanışı taşır — yani düz
    // çizgi olarak görünürler, kullanıcının istediği davranış.
    // ## Kripto: hafta sonu ELENMEZ (2026-09-25)
    // Eleme "son 24 SEANS SAATİ" demekti; kripto hiç kapanmadığı için
    // onun seansı takvimin kendisidir. Çizilen kümede kripto varsa
    // Cumartesi/Pazar slotları ızgarada kalır: kriptonun hafta sonu
    // hareketi görünür, borsa varlıkları o slotlarda son kapanışlarını
    // taşır (çok günlü pencerelerdeki düz çizgiyle aynı davranış).
    // Kriptosuz portföyde hiçbir şey değişmez.
    final tekGunlukPencere = periodDays <= 1 && !yediGun;
    final gridNow = (hourly && tekGunlukPencere) ? _sonIsGunu(now) : now;
    final stepMinutes = hourly ? 60 : 24 * 60;
    final totalSteps = hourly ? periodDays * 24 : periodDays;

    final out = <int>[];
    for (var i = totalSteps; i >= 0; i--) {
      final slotDate = gridNow.subtract(Duration(minutes: i * stepMinutes));
      if (hourly && tekGunlukPencere) {
        final wd = slotDate.weekday; // 6=Cts, 7=Paz
        if (wd == DateTime.saturday || wd == DateTime.sunday) continue;
      }
      out.add(normalizeTs(slotDate.millisecondsSinceEpoch));
    }

    // **Hafta sonu elenince pencere KISALIR — geriye doğru tamamlanır.**
    //
    // `_sonIsGunu` yalnızca `now`'un kendisi hafta sonundaysa çapayı çeker;
    // pencerenin hafta sonuna UZANMASINI karşılamaz. Pazartesi 00:10'da
    // ölçüldü: 24 saatlik pencerenin tamamı Pazar'a düşüyor, hepsi eleniyor
    // ve geriye TEK slot kalıyordu — `normalizeSeries` iki noktanın altında
    // null döner, yani portföy çizgisi yine kayboluyordu. Cuma akşamı
    // koşulduğunda görünmeyen, Pazartesi sabahı ortaya çıkan bir hata.
    //
    // Çözüm: hedef slot sayısına ulaşana kadar iş günlerinde geriye yürü.
    // Böylece "son 24 saat" değil "son 24 SEANS SAATİ" çizilir — grafiğin
    // sorusu zaten piyasanın açık olduğu zamanla ilgili.
    // Yalnızca eleme YAPILDIYSA anlamlı: çok günlü pencerede hafta sonu
    // artık elenmiyor, ızgara zaten tam uzunlukta.
    if (hourly && tekGunlukPencere && out.length < totalSteps + 1) {
      var slotDate = gridNow.subtract(Duration(minutes: totalSteps * stepMinutes));
      // Üst sınır: sonsuz döngüye karşı güvenlik ağı (tatil zinciri olsa
      // bile iki haftada hedefe ulaşılır).
      final sinir = totalSteps * 3 + 14;
      var adim = 0;
      while (out.length < totalSteps + 1 && adim < sinir) {
        slotDate = slotDate.subtract(Duration(minutes: stepMinutes));
        adim++;
        final wd = slotDate.weekday;
        if (wd == DateTime.saturday || wd == DateTime.sunday) continue;
        out.add(normalizeTs(slotDate.millisecondsSinceEpoch));
      }
      out.sort();
    }
    return out;
  }

  /// [d] hafta sonuna düşüyorsa bir önceki Cuma'ya (aynı saatte) çeker.
  ///
  /// Saatlik grid hafta sonu slotlarını atladığı için pencerenin kendisi de
  /// hafta sonundan başlamamalı — yoksa pencere boşa düşer ve çizgi kaybolur.
  /// Borsa tatilleri KAPSANMAZ: tatil takvimi yok, ve tatilde pencere bir
  /// seans dar kalır ama boşalmaz (Cuma verisi hâlâ pencerede).
  @visibleForTesting
  static DateTime sonIsGunu(DateTime d) => _sonIsGunu(d);

  /// Gün içi grafiğin ÇİZECEĞİ günün 00:00'ı — HER ZAMAN bugün.
  ///
  /// [enSonVeriTs] çekilen gün içi serilerdeki EN YENİ zaman damgası
  /// (hiç veri yoksa `null`). Artık yalnızca geriye dönük uyumluluk için
  /// duruyor: dönüş değeri ona BAĞLI DEĞİL.
  ///
  /// ## Neden eskiden bugün olmayabiliyordu
  /// Piyasa kapalıyken Yahoo'nun `range=1d` yanıtı SON SEANSA aittir.
  /// Izgara bugüne kurulunca `pastOrNull` o seansın kapanışını bugünün
  /// 288 slotunun tamamına yayıyor ve grafik DÜMDÜZ bir çizgi oluyordu
  /// ("data alınamıyor olabilir mi, dümdüz çizgi sebebi nedir" —
  /// kullanıcı bildirimi 2026-09-07). Çözüm veriyi ait olduğu güne
  /// çizmekti.
  ///
  /// ## Neden DEĞİŞTİ (kullanıcı kararı 2026-09-13)
  /// "Ayın 13'ünde günlük tabında 12 Eylül verisini görmemeliyim."
  ///
  /// O çözüm iki yeni sorun doğurmuştu:
  ///   1. Sekme adı yalan söylüyordu — "GÜNLÜK" başka bir günü gösteriyordu.
  ///   2. Seri son seansın son damgasında (Cuma 20:55) bitiyor, ekran ise
  ///      ucuna CANLI toplamı ekliyordu. Aradaki saatlerde nokta yok:
  ///      grafik düz gidip "şimdi"ye ATLIYORDU.
  ///
  /// Düz çizgi artık kabul edilebilir çünkü ekranda onu AÇIKLAYAN bir
  /// rozet var (`piyasa_kapali_etiketi.dart` — "BORSA KAPALI" / "SON
  /// VERİ"). 2026-09-07'de o rozet YOKTU; düz çizgi sessizdi ve bu yüzden
  /// korkutucuydu. Dürüst ve açıklanmış bir düz çizgi, yanlış güne
  /// çizilmiş bir seriden iyidir.
  ///
  /// ## Neden saf fonksiyon (ve neden imza korunuyor)
  /// Karar `DateTime.now()` ile verilseydi hafta içi koşan hiçbir test
  /// hafta sonu dalını çalıştıramazdı. [enSonVeriTs] parametresi, çağıran
  /// tarafı ve testleri kırmamak için duruyor; kaldırmak bu dosyanın
  /// dışındaki dört çağrı noktasını da değiştirmeyi gerektirirdi ve
  /// kazancı yok.
  @visibleForTesting
  static DateTime seansGunu({
    required DateTime now,
    required int? enSonVeriTs,
  }) =>
      dayKey(now);

  /// Gün içi serinin SAĞ UCU ve kapalı bölgenin başlangıcı.
  ///
  /// ## Neden kapanışta durmuyoruz (kullanıcı isteği 2026-09-12)
  /// Geçmiş bir seans çizilirken seri, o seansın kapanışında kesiliyordu.
  /// Doğru veriydi ama Pazar günü eksende yalnızca Cuma görünüyordu ve
  /// kullanıcı "grafik dünde kalmış" diye okudu.
  ///
  /// Artık kapanış fiyatı BUGÜNE kadar sabit bir kuyruk olarak uzatılıyor:
  /// Pazar günü eksen Cuma–Cumartesi–Pazar'ı kapsar. Kuyruk gerçek işlem
  /// DEĞİLDİR; [piyasaKapali] damgasından sonrası ekranda gri ve kesikli
  /// çizilir.
  ///
  /// ## Neden saf fonksiyon
  /// Hafta sonu dalı yalnızca Cumartesi/Pazar ortaya çıkar. Karar
  /// `DateTime.now()` ile verildiği sürece hafta içi koşan hiçbir test o
  /// dalı çalıştıramaz — `gridSlotlari` ve `seansGunu` da aynı sebeple
  /// ayrılmıştı.
  ///
  /// [seansSonuTs] geçmiş seans çiziliyorsa o seansın son veri damgası,
  /// bugün çiziliyorsa `null`.
  @visibleForTesting
  static ({int sagUc, int? piyasaKapali}) gunIciSagUc({
    required DateTime now,
    required int? seansSonuTs,
    required int Function(int) normalizeSlot,
  }) {
    final simdi = normalizeSlot(now.millisecondsSinceEpoch);
    // Bugünün seansı çiziliyor: kuyruk yok, seri "şimdi"de biter.
    if (seansSonuTs == null) return (sagUc: simdi, piyasaKapali: null);

    final kapanis = normalizeSlot(seansSonuTs);
    // Savunma: veri damgası ileri tarihliyse (saat dilimi kayması)
    // kuyruk NEGATİF uzunlukta olurdu.
    if (kapanis >= simdi) return (sagUc: kapanis, piyasaKapali: null);

    return (sagUc: simdi, piyasaKapali: kapanis);
  }

  static DateTime _sonIsGunu(DateTime d) {
    var out = d;
    while (out.weekday == DateTime.saturday || out.weekday == DateTime.sunday) {
      out = out.subtract(const Duration(days: 1));
    }
    return out;
  }

  /// Gerçek geçmiş veri yoksa currentPrice'ı sabit kullan (simülasyon yok).
  ///
  /// **Ölçülemiyorsa `null`.** Eskiden USD kote varlık için sabit `40.0`
  /// kuru uyduruluyordu; o sayı gerçek kurdan saptıkça portföyü sessizce
  /// yanlış gösteriyordu. Artık sıra: canlı kur (oturumda görülen son
  /// gerçek değer) → yoksa ölçüm YOK ve varlık o noktada toplama girmez.
  double? _flatFallback(Asset asset) {
    final price = asset.currentPrice > 0 ? asset.currentPrice : 0.0;
    if (price <= 0) return null;
    if (asset.currency != 'USD') return price * asset.quantity;
    final kur = canliKur();
    if (kur == null) return null;
    return price * kur * asset.quantity;
  }

  /// Uygulamanın CANLI kur gerçeği — ekrandaki TL karşılığıyla AYNI kaynak.
  ///
  /// `PortfolioState.toTRY` de `fetchQuotes('USDTRY=X')` sonucunu kullanır;
  /// grafik yollarının ayrı bir kur gerçeği olmamalı (bkz.
  /// `fiyat_kaynagi.dart` sözleşmesi).
  @visibleForTesting
  static double? Function() canliKur =
      () => PriceService.instance.sonBilinenFiyat(FiyatKaynagi.usdTry);

  /// Canlı kur şu an biliniyor mu ([canliKur])? Bilinmiyorsa kur serisi
  /// hizasız döner (`kurSerisiniHizala`); bkz. `FiyatKaynagi
  /// .olcekCanliKuraBagli`.
  static bool get canliKurBiliniyor {
    final k = canliKur();
    return k != null && k > 0;
  }

  /// Intraday (gün-içi) çözünürlükte portföy değeri.
  /// Yahoo `1d/5m` interval'i kullanılır → 5 dakikalık noktalar. Bugünün 00:00
  /// ile 23:59 arasındaki her 5 dakikalık slot için toplam TRY değeri döner.
  /// Anahtar: UNIX_MILLIS (5 dakikalık slota normalize).
  ///
  /// [hours] parametresi yalnızca X ekseni birim ölçeği (saat) için tutulur;
  /// gerçek çözünürlük 5 dakikadır (12x saatlik). Veri kaynağı borsa saatleri
  /// dışı slotlar için son bilinen fiyatı yayar (`_getClosestPrice`).
  Future<Map<int, double>> getPortfolioHistoryHourly(
          List<Asset> assets, int hours) async =>
      (await getPortfolioHistoryHourlyBreakdown(assets, hours)).total;

  /// [getPortfolioHistoryHourly] ile AYNI hesap — ek olarak tür/pozisyon
  /// dağılımını da döndürür.
  ///
  /// Gün içi ("GÜNLÜK") sekmesinde tür dökümü kartı bunu kullanır. Kart bu
  /// sekmede eskiden HİÇ görünmüyordu: diğer periyotlar
  /// `getPortfolioHistoryBreakdownAtResolution`'dan dağılım alıyordu, gün içi
  /// yolu ise ayrı olan bu servise gidiyor ve dağılım taşımıyordu.
  ///
  /// Değişmez diğer yolla aynı ve aynı gerekçeyle: toplam ve dağılım TEK
  /// döngüde birikir, ayrı geçişte hesaplanırsa toplamlar ayrışır.
  /// Bkz. [PortfolioHistoryBreakdown].
  Future<PortfolioHistoryBreakdown> getPortfolioHistoryHourlyBreakdown(
      List<Asset> assets, int hours) async {
    const range = '1d';
    const slotMinutes = 5;

    int normalizeSlot(int ms) {
      final d = DateTime.fromMillisecondsSinceEpoch(ms);
      final snappedMinute = (d.minute ~/ slotMinutes) * slotMinutes;
      return DateTime(d.year, d.month, d.day, d.hour, snappedMinute)
          .millisecondsSinceEpoch;
    }

    // Intraday'e özel "geçmişe yakın olan" price lookup. Standart
    // `_getClosestPrice` past yoksa gelecekteki en yakın slotu döndürüyor —
    // bu intraday grafiğinde borsa açılmadan önceki tüm slotlara açılış
    // fiyatını yayıyor ve grafiği düz gösteriyor. Burada past yoksa null
    // döndürüp o slotu atlıyoruz (grafik ilk gerçek veriden başlasın).
    double? pastOrNull(Map<int, double> map, int targetTs) {
      if (map.isEmpty) return null;
      final exact = map[targetTs];
      if (exact != null) return exact;
      // Sıralı indeks + ikili arama (bkz. _sortedKeys) — bu closure her
      // 5dk slot × varlık için çağrılıyor.
      final keys = _sortedKeys(map);
      final idx = _floorIndex(keys, targetTs);
      return idx < 0 ? null : map[keys[idx]];
    }

    // pastOrNull başarısızsa "en yakın nokta" ile fallback yap.
    // 40.0 gibi sabit sayı kullanmak eski/yeni tarihlerde büyük sapma yaratır.
    // Bu helper hiç değilse serinin en yakın gerçek değerini kullanır.
    double? closestOrNull(Map<int, double> map, int targetTs) {
      final past = pastOrNull(map, targetTs);
      if (past != null) return past;
      if (map.isEmpty) return null;
      // Geçmişte yok → ileride en yakın
      return map[_sortedKeys(map).first];
    }

    final now = gunIciSaat();
    final Map<String, Map<int, double>> tickerSlots = {};
    final Map<int, double> usdTrySlots = {};
    final Map<int, double> goldSlots = {}; // TRY / gram22k

    // Önbellek/TTL, tekilleştirme, timeout ve ölçüm TEK KAPIDA (`seriCek`).
    // Gün içi TTL'i kapı `range == '1d'` ölçütünden kendisi seçer.
    Future<List<(int, double)>> getHistorySafeFor(String sym, String r) =>
        seriCek(sym, r);

    Future<List<(int, double)>> getHistorySafe(String sym) =>
        getHistorySafeFor(sym, range);

    final bool needsGold = assets.any((a) => a.type == AssetType.altin);
    final bool needsUsd = assets.any((a) => a.currency == 'USD') || needsGold;

    // Tüm semboller tek seferde başlatılır — gerekçe için `getPortfolioHistory`
    // içindeki aynı bloğun açıklamasına bak.
    final usdFuture = needsUsd
        ? getHistorySafe(FiyatKaynagi.usdTry)
        : Future.value(const <(int, double)>[]);
    // Altının gün içi serisi ÖNCE `XAUTRY=X` ile denenir.
    //
    // Eskiden tek kaynak `GC=F` idi ve bu TEK ARIZA NOKTASIYDI: Yahoo o
    // vadeli sözleşme için 5 dakikalık veriyi vermediğinde altının hiçbir
    // slotu fiyatlanamıyor, her slot `assetSeedTRY` ile son bilinen fiyata
    // düşüyor ve altın ağırlıklı bir portföyün grafiği gün boyu DÜMDÜZ
    // çiziliyordu. Üstelik bu bir hata gibi de görünmüyordu: seed slotu
    // "kapsanmış" sayıyor, eksik kapsam elemesine takılmıyor.
    //
    // `fetchHistoricalClose` bu sıralamayı zaten kullanıyordu (önce
    // XAUTRY=X, olmazsa GC=F × USDTRY); gün içi yolu o dersin dışında
    // kalmıştı. XAUTRY=X doğrudan TRY/ons verir — USD serisine bağımlılık
    // da kalkar, yani iki kaynak birden düşmedikçe altın düz çizgiye
    // inmez.
    final goldTryFuture = needsGold
        ? getHistorySafe(FiyatKaynagi.xauTry)
        : Future.value(const <(int, double)>[]);

    // Yedek altın kaynağı ŞİMDİ başlar — birincinin sonucu beklenmeden.
    //
    // Eskiden `if (goldSlots.isEmpty)` dalında çağrılıyordu, yani ikinci
    // istek ancak birincisi TAMAMLANDIKTAN sonra başlıyordu. Altın böylece
    // tek başına iki isteği SIRALI yapan tür oluyordu: en kötü durumda
    // 15 sn + 15 sn = 30 saniye. Diğer türler tek istekle en kötü 15 sn.
    //
    // Kullanıcı bildirimi (2026-09-13): "uzun süre bekleyince geldi, kimse
    // bu kadar uzun beklemez." Paralel başlatmak en kötü durumu yarıya
    // indiriyor; birincisi doluysa ikincinin sonucu zaten kullanılmıyor
    // (fazladan bir istek, ölçülebilir bir gecikme değil).
    final goldUsdFuture = needsGold
        ? getHistorySafe(FiyatKaynagi.xauUsd)
        : Future.value(const <(int, double)>[]);

    // Kripto bu tür listelerinde YOKTU (2026-10-02 müşteri testi): tür
    // 2026-09-25'te eklendi; `FiyatKaynagi.seriyeGirer` ve `PriceService`
    // kripto-seri yolunu biliyordu ama bu dosyadaki yedi sabit liste
    // güncellenmemişti. Kripto hiç çekilmiyor, `currentPrice` ile DÜZ
    // çiziliyordu: varlık ekranında her dönem %0,0, Bugün kartında günün
    // hareketi kriptosuz (ONDO −%1,94 iken kart onu saymıyordu). Seri sunucuda
    // TL'dir (`_isTryQuoted`); boş dönerse hisse gibi tohumla sabit kalır ve
    // `gunIciVerisiYokTurler`'e düşer — grafik boşalmaz.
    final tickerFutures = <String, Future<List<(int, double)>>>{};
    for (final a in assets) {
      if (!a.isBuy) continue;
      if (a.quantity <= 0) continue;
      if (a.type == AssetType.hisse ||
          a.type == AssetType.emtia ||
          a.type == AssetType.kripto ||
          FiyatKaynagi.eurobondSerili(a) ||
          (a.type == AssetType.doviz && a.ticker.isNotEmpty)) {
        tickerFutures.putIfAbsent(a.ticker, () => getHistorySafe(a.ticker));
      }
    }

    // ── Fon (TEFAS) NAV serisi ──────────────────────────────────────────────
    //
    // TEFAS gün içi NAV yayınlamaz: bir fonun fiyatı günde BİR kez değişir.
    // Fon gün boyu `currentPrice` ile sabit çizildiğinde gün içi seride
    // değişimi SIFIR görünüyordu — oysa iki NAV arasında gerçek bir fark
    // var ve kullanıcı onu görmek istiyor ("günlükte fon seçilince de
    // değişim yok gözüküyor ancak aslında var", 2026-09-10).
    //
    // Çözüm: fonun ÖNCEKİ NAV'ını da çek. Gün, önceki NAV ile açılır;
    // seansın ilk gerçek verisinden sonra güncel NAV'a geçer (aşağıdaki
    // `fonOncekiNav` kullanımına bak). Böylece gün içi seri fonun
    // günlük değişimini bir BASAMAK olarak taşır — ara noktalar
    // uydurulmaz, çünkü fonun gün içinde ara değeri yoktur.
    final fonNavFutures = <String, Future<List<(int, double)>>>{};
    for (final a in assets) {
      if (!a.isBuy || a.quantity <= 0) continue;
      if (a.type.fiyatlamaTuru != AssetType.fon) continue;
      // NAV yalnızca TEFAS kodlu fonlarda var; elle fiyatlanan fonun
      // yayımlanmış bir serisi yok.
      if (!a.ticker.startsWith('TEFAS:')) continue;
      if (a.isManualPrice) continue;
      // `5d` aralığı TEFAS tarafında 1 aylık GÜNLÜK NAV serisine eşlenir
      // (bkz. `PriceService._tefasPeriyodFor`) — son iki nokta yeter.
      //
      // Bilerek `1d` DEĞİL: `1d` anahtarları gün içi TTL'ine (5 dk) tabi
      // ve 30 saniyelik ekran tick'i onları sürekli tazeler. Fon NAV'ı
      // günde bir kez değişir; onu beş dakikada bir yeniden çekmek boşuna
      // TEFAS trafiğidir.
      fonNavFutures.putIfAbsent(
          a.ticker, () => getHistorySafeFor(a.ticker, '5d'));
    }
    // Sunucudaki yayın anı gözlemleri — NAV serileriyle PARALEL başlar.
    // Çizilecek gün (`dayStart`) henüz bilinmiyor; son üç gün istenir,
    // eşleştirme aşağıda `fonBasamakAni` içinde güne göre yapılır.
    final fonGozlemFuture = _gozlemleriGetir(
      fonNavFutures.keys.map(tefasKodu).toSet(),
      dayKey(now).subtract(const Duration(days: 3)),
    );

    if (needsUsd) {
      final usd = await usdFuture;
      for (final p in usd) {
        usdTrySlots[normalizeSlot(p.$1)] = p.$2;
      }
      final hizali = kurSerisiniHizala(usdTrySlots, canliKur());
      if (!identical(hizali, usdTrySlots)) {
        usdTrySlots
          ..clear()
          ..addAll(hizali);
      }
    }

    if (needsGold) {
      // Merdiven (spot → vadeli) `altinGramSerisi`'nde; iki kaynak da
      // yukarıda PARALEL başlatıldı, burada yalnızca sonuçları alıyoruz.
      final xauTryPts = await goldTryFuture;
      final xauUsdPts = await goldUsdFuture;
      final sonuc = altinGramSerisi(
        xauTry: {
          for (final p in xauTryPts) normalizeSlot(p.$1): p.$2,
        },
        xauUsd: {
          for (final p in xauUsdPts) normalizeSlot(p.$1): p.$2,
        },
        usdTry: usdTrySlots,
        kurBul: (kur, ts) => closestOrNull(kur, ts),
      );
      goldSlots.addAll(sonuc.seri);
      debugSonAltinKaynagi = sonuc.kaynak;
    }

    // Fiyat serileri yukarıda paralel başlatıldı — burada sonuçlar toplanır.
    for (final entry in tickerFutures.entries) {
      final raw = await entry.value;
      final map = <int, double>{};
      for (final p in raw) {
        map[normalizeSlot(p.$1)] = p.$2;
      }
      tickerSlots[entry.key] = map;
    }

    // ── Yurt içi şekil: uluslararası seri sustuysa (0101, bayrak arkasında)
    //
    // Hafta sonu altın/dövizin Yahoo serisi Cuma'da bitiyor ve GÜNLÜK dümdüz
    // çiziliyordu (kullanıcı sorusu 2026-10-03). Seri sustuğunda o sembolün
    // şekli sunucunun yurt içi kaydından (`yurt_ici_kotasyon`) alınır —
    // ekranda görünen kotasyonun kendisi; ölçek hizalaması da, ürün bazlı
    // uç taşıması da gerekmez. Karar `FiyatKaynagi.yurtIciGunIciSekli`'nde.
    //
    // Hafta içi seri canlıyken sorgu HİÇ atılmaz; davranış birebir eski.
    //
    // Altın bu bayraktan bağımsız: GÜNLÜK'ü hafta içi de kayıttan kurulur
    // (`FiyatKaynagi.altinYurtIciGunlukMu`, 2026-10-19 — aynı portföy iki
    // açılışta zıt işaret gösteriyordu).
    final yurtIciSlots = <String, Map<int, double>>{};
    // Bayraktan bağımsız kayıtla çizilen altınlar — geçmiş seans çizilirken
    // (kayıt yalnızca bugünü taşır) eski yola bırakılır.
    final altinKaydiZorunlu = <String>{};
    final dovizKaydi = yurtIciSekilAcik();
    final adaylar = <String, ({Map<int, double> seri, bool herZaman})>{};
    for (final a in assets) {
      if (!a.isBuy || a.quantity <= 0) continue;
      if (!FiyatKaynagi.yurtIciKayitli(a.ticker)) continue;
      if (FiyatKaynagi.altinYurtIciGunlukMu(a)) {
        adaylar[a.ticker] = (seri: goldSlots, herZaman: true);
      } else if (dovizKaydi && a.type == AssetType.doviz) {
        final seri = tickerSlots[a.ticker] ?? const <int, double>{};
        if (FiyatKaynagi.uluslararasiSustu(seri, now)) {
          adaylar[a.ticker] = (seri: seri, herZaman: false);
        }
      }
    }
    if (adaylar.isNotEmpty) {
      final gunBasi = dayKey(now);
      final kayitlar = await Future.wait([
        for (final s in adaylar.keys) _yurtIciGetir(s, gunBasi),
      ]);
      var i = 0;
      for (final e in adaylar.entries) {
        final sekil = FiyatKaynagi.yurtIciGunIciSekli(
          uluslararasi: e.value.seri,
          yurtIci: kayitlar[i++],
          simdi: now,
          normalize: normalizeSlot,
          herZaman: e.value.herZaman,
        );
        if (sekil != null) {
          yurtIciSlots[e.key] = sekil;
          if (e.value.herZaman) altinKaydiZorunlu.add(e.key);
        }
      }
    }

    // Fon NAV'ları: sembol → (önceki NAV, güncel NAV).
    //
    // "Önceki" = son yayımlanandan bir ÖNCEKİ gün. İkisi eşitse ya da
    // seri tek noktalıysa fonun günlük değişimi yok demektir; o durumda
    // `oncekiNav` null bırakılır ve fon eskisi gibi sabit çizilir.
    final fonOncekiNav = <String, double>{};
    // Son NAV'ın YAYIN TARİHİ — basamağın çizilip çizilmeyeceğini belirler.
    final fonSonNavGunu = <String, DateTime>{};
    for (final entry in fonNavFutures.entries) {
      final pts = await entry.value; // (ts, nav) — artan sırada
      if (pts.length < 2) continue;
      final onceki = pts[pts.length - 2].$2;
      final son = pts.last.$2;
      if (onceki <= 0 || son <= 0) continue;
      final sonGun = DateTime.fromMillisecondsSinceEpoch(pts.last.$1);
      fonSonNavGunu[entry.key] =
          dayKey(sonGun);
      if ((son - onceki).abs() < 1e-9) continue;
      fonOncekiNav[entry.key] = onceki;
    }

    // ── Çizilecek SEANS günü ────────────────────────────────────────────────
    //
    // "GÜNLÜK" sekmesi her zaman bugünü çizemez. Piyasa kapalıyken (hafta
    // sonu, resmî tatil, ve gün başında açılıştan önce) Yahoo'nun
    // `range=1d` yanıtı SON SEANSA aittir. Izgara bugüne kurulursa
    // `pastOrNull` o son seansın kapanışını bugünün 288 slotunun tamamına
    // yayar → grafik dümdüz bir çizgi olur. Pazartesi 10:00'dan önce de
    // aynı durum geçerlidir: o saatte son seans hâlâ Cuma'dır.
    //
    // Doğrusu: veri hangi güne aitse O GÜNÜ çiz. Böylece hafta sonunda
    // Cuma seansının gerçek gün içi hareketi görünür — trading
    // uygulamalarının standart davranışı.
    final bugun = dayKey(now);
    int? enSonVeriTs;
    void enSonuIzle(Map<int, double> m) {
      if (m.isEmpty) return;
      final k = m.keys.reduce((x, y) => x > y ? x : y);
      if (enSonVeriTs == null || k > enSonVeriTs!) enSonVeriTs = k;
    }

    for (final m in tickerSlots.values) {
      enSonuIzle(m);
    }
    enSonuIzle(goldSlots);
    enSonuIzle(usdTrySlots);

    final dayStart = seansGunu(now: now, enSonVeriTs: enSonVeriTs);
    // Bugün dışında bir seans çiziliyor mu?
    final gecmisSeans = dayStart.isBefore(bugun);
    final seansSonuTs = gecmisSeans ? normalizeSlot(enSonVeriTs!) : null;

    // Slot-bazlı işaretli miktar. Bugünkü zaman dilimlerinde:
    // buy addedDate <= slot ise +qty, sell addedDate <= slot ise -qty.
    double signedQtyOnSlot(Asset a, int slotTs) {
      // Temettü nakit hareketidir, miktara girmez. deleteLog da mezar taşı.
      // Bu satır olmadan aşağıdaki `isSell ? -q : +q` temettüyü alım sayardı.
      if (a.isQuantityNeutral) return 0.0;
      // Yumuşak silinmiş lot grafiğe girmez: silinen varlık "hiç olmamış"
      // sayılır. Kayıt ledger'da durur (hareket geçmişi için) ama miktarı
      // hiçbir günde sayılmaz.
      if (a.isDeleted) return 0.0;
      // GEÇMİŞ seans çizilirken tarih kapısı UYGULANMAZ: elde ŞU ANKİ
      // pozisyon vardır ve soru "elimdeki portföy son seansta ne yaptı".
      // Kapı uygulansaydı hafta sonu yapılan bir alım Cuma seansına hiç
      // girmez, grafiğin son noktası ana ekrandaki toplamla tutmazdı.
      if (!gecmisSeans) {
        final addedTs = normalizeSlot(a.addedDate.millisecondsSinceEpoch);
        if (addedTs > slotTs) return 0.0;
      }
      return a.isSell ? -a.quantity : a.quantity;
    }

    // Altın türü katsayısı (gram22k referansına göre).
    // Ağırlık tablosu `PriceService`'te tutulur; buradaki yerel kopya
    // ALTIN_RESAT'ı ATLIYORDU (tabloda 7.216 ile var ama switch'te yoktu),
    // yani Reşat altını grafikte gram altın gibi çiziliyor ve pozisyon
    // 7.216 kat düşük görünüyordu.
    double goldFactor(String ticker) => PriceService.goldWeightFactor(ticker);

    // Altın serisi CANLI ölçeğe kalibre edilir (bkz. `altinKalibrasyonu`).
    // Yapılmazsa seri uluslararası spot ölçeğinde ilerler, son slot ise
    // aşağıdaki `liveTotal` hizalamasıyla yurt içi kotasyona iner: aradaki
    // kalıcı makas "ŞİMDİ" imlecine yapışık dik bir uçurum olarak görünür
    // (kullanıcı bildirimi 2026-09-17).
    final altinKalibre =
        altinKalibrasyonHaritasi(
            assets: assets, gramSerisi: goldSlots, kaynak: debugSonAltinKaynagi);
    double goldKal(String ticker) => altinKalibre[ticker] ?? 1.0;

    // Ürün bazlı uç hizalamasının ihtiyacı olan ham seri uçları.
    // Boş seride `null` kalır ve eski çarpan yolu kullanılır.
    final goldSiraliTs = goldSlots.keys.toList()..sort();
    final double? goldIlkSlot =
        goldSiraliTs.isEmpty ? null : goldSlots[goldSiraliTs.first];
    final double? goldSonSlot =
        goldSiraliTs.isEmpty ? null : goldSlots[goldSiraliTs.last];
    final int goldIlkTs = goldSiraliTs.isEmpty ? 0 : goldSiraliTs.first;
    final int goldSonTs = goldSiraliTs.isEmpty ? 0 : goldSiraliTs.last;

    // DÖVİZ ÜRÜN UÇLARI — altınla AYNI kural (kullanıcı kararı, 2026-09-24).
    //
    // Dövizin gün başı Yahoo gün içi serisinin İLK noktasıydı, ucu ise yurt
    // içi kotasyon (`liveTotal` hizalaması). Aynı rakamda iki kaynak:
    // ölçüldü, piyasa bandı "Dolar −%0,40" derken Performans › Döviz
    // −%0,05 gösterdi. Karar: gün başı kotasyonun KENDİ referansı
    // (`PriceService.gunlukReferansFiyat` — bantla aynı yüzdenin tabanı),
    // uç canlı kotasyon, ŞEKİL Yahoo'dan (`altinUrunNoktasi`, zamana
    // yayılan çarpan).
    //
    // Yalnızca BUGÜNÜN seansı: kotasyonun yüzdesi bugünü ölçer; geçmiş seans
    // (hafta sonu → Cuma) çizilirken ona bugünün tabanını uygulamak iki
    // günü karıştırırdı. USD kote dövizde (nadir) çevrim kura bağlı, eski
    // yol kalır. Referans yoksa (kaynak yüzde vermedi) eski yol — uydurma yok.
    final dovizSiraliTs = <String, List<int>>{};
    double? dovizUrunBirimi(Asset a, double seriDeger, int ts) {
      if (a.type != AssetType.doviz || a.currency == 'USD' || gecmisSeans) {
        return null;
      }
      final referans = PriceService.instance.gunlukReferansFiyat(a.ticker);
      if (referans == null) return null;
      final uc = altinUrunUclari(
        canliBirimTRY: a.currentPrice,
        gunlukPct: PriceService.instance.gunlukDegisimPct(a.ticker),
        referansTRY: referans,
      );
      final map = tickerSlots[a.ticker];
      if (uc == null || map == null || map.isEmpty) return null;
      final sirali =
          dovizSiraliTs.putIfAbsent(a.ticker, () => map.keys.toList()..sort());
      return altinUrunNoktasi(
        seriDeger: seriDeger,
        ts: ts,
        seriIlk: map[sirali.first]!,
        seriIlkTs: sirali.first,
        seriSon: map[sirali.last]!,
        seriSonTs: sirali.last,
        urunIlk: uc.ilk,
        urunSon: uc.son,
      );
    }

    // **YA HEP YA HİÇ** — tüm altın ayarları AYNI yoldan geçer.
    //
    // ## Neden (kullanıcı bildirimi, 2026-09-23)
    // Ekranda çeyrek −%1,43, 22 ayar gram −%0,48 görünüyordu. Oysa
    // truncgil İKİSİNE DE −%0,72 diyor (ölçüldü, canlı API):
    // tüm ayarlar aynı altından üretildiği için AYNI oranda değişirler.
    // Kullanıcının sorusu haklıydı.
    //
    // Sebep: bir önceki türde eklenen ürün bazlı hizalama sembol başına
    // karar veriyordu. Bir ayarın `gunlukDegisimPct`'i varsa o yeni yoldan,
    // olmayanı eski sabit çarpan yolundan geçiyordu — biri truncgil
    // yüzdesini, diğeri `GC=F` yüzdesini gösteriyor ve ikisi ayrışıyordu.
    //
    // KARIŞIK yol, ayrışmanın TA KENDİSİDİR. Portföydeki altın
    // sembollerinin HEPSİ günlük yüzdeye sahip değilse hiçbiri ürün
    // bazlı yola girmez; böylece tüm ayarlar en azından BİRBİRİYLE
    // tutarlı kalır (hepsi aynı seriden, aynı yüzdeyle).
    // **Karar GLOBAL, çağrıya özgü DEĞİL.**
    //
    // İlk sürümde `assets` üzerinden karar veriliyordu ve bu, ayrışmanın
    // İKİNCİ kaynağıydı: Performans ekranı TÜM altın lot'larını gönderir
    // (gram + çeyrek), varlık ekranı ise TEK varlık. Yani her varlık
    // ekranı KENDİ BAŞINA karar veriyordu — gram ekranı ürün bazlı
    // yoldan, çeyrek ekranı eski çarpan yolundan geçebiliyordu.
    //
    // Ölçüldü (kullanıcı bildirimi 2026-09-23): varlık ekranında
    // çeyrek −%1,43, 22 ayar gram −%0,48 — truncgil İKİSİNE DE −%0,72
    // derken. İki ekran iki farklı formülden geçiyordu.
    //
    // Karar artık `PriceService`'in GÜNLÜK YÜZDE BİLGİSİNİN BÜTÜNLÜĞÜNE
    // bakıyor: uygulama hangi ayarları fiyatladıysa onların HEPSİ yüzde
    // taşıyorsa ürün bazlı yol açılır. Böylece hangi ekrandan
    // bakılırsa bakılsın AYNI yol kullanılır.
    final urunBazliKullan = PriceService.instance.altinGunlukYuzdeTam;
    // TEŞHİS (2026-09-23): kullanıcı ayrışmanın sürdüğünü bildirdi.
    // Hangi sembolün yüzde taşımadığı görünmeden kök neden bulunamıyor.
    // Yalnızca debug: `debugPrint` release'de de konsola yazar ve bu satır
    // her seri hesabında koşuyordu (2026-09-23 denetimi). Teşhis
    // metni `altinYuzdeTeshisi()` de boşuna kuruluyordu.
    if (kDebugMode && assets.any((a) => FiyatKaynagi.altinMi(a.ticker))) {
      debugPrint('altın-yüzde ${PriceService.instance.altinYuzdeTeshisi()}');
    }

    final groupedPoints = <int, double>{};
    // Tür/pozisyon dağılımı — `groupedPoints` ile AYNI döngüde birikir.
    final byType = <AssetType, Map<int, double>>{};
    final byPosition = <String, Map<int, double>>{};
    final positionType = <String, AssetType>{};
    // Gerçek gün içi fiyatın göründüğü İLK slot (seans açılışı).
    //
    // Fonun NAV basamağı buraya göre konumlanır: seansın ilk gerçek
    // noktasına kadar önceki NAV, sonrasında güncel NAV (bkz. fon dalı).
    // Slot döngüsünün SONUNDA yazılır — döngü gövdesinde okunduğunda
    // "önceki slotlarda gerçek veri gördük mü" sorusunu yanıtlar.
    int? ilkGercekTs;
    // Gün içi fiyatı OLMASI GEREKEN türler ve fiilen ALINABİLEN türler.
    // Farkı, kullanıcıya "bu türün düzlüğü veri yokluğundandır" diye
    // gösterilir (bkz. `gunIciVerisiYokTurler`). Fon/mevduat/diğer bu
    // sayıma hiç girmez: onların gün içi fiyatı zaten yok.
    final gunIciBeklenenTurler = <AssetType>{};
    final gunIciGercekTurler = <AssetType>{};

    // Serinin sağ ucu ve "piyasa kapalı" bölgesinin başlangıcı.
    //
    // Geçmiş seans çizilirken seri kapanışta KESİLMİYOR: kapanış fiyatı
    // bugüne kadar sabit kuyruk olarak uzatılıyor ki eksen Pazar günü
    // Cuma–Cmt–Pazar'ı kapsasın. Kuyruk gerçek işlem değildir; ekran onu
    // gri/kesikli çizer (bkz. `gunIciSagUc`).
    // ## Kapalı kuyruk KALDIRILDI (kullanıcı kararı 2026-09-12)
    //
    // Kuyruk, son seansın kapanışını bugüne kadar düz taşıyordu. İki
    // sorun çıktı:
    //
    //   1. "Son seans" güvenilir değil: `enSonVeriTs` TÜM sembollerin en
    //      yenisi ve döviz 7/24'e yakın işliyor. BIST 18:10'da kapanmışken
    //      damga 20:40 çıkabiliyor — kullanıcı bunu fark etti.
    //   2. Kuyruk boyunca hiçbir varlık hesaplanmadığı için mevduat faizi
    //      ve açık spot piyasalar görünmüyordu; "piyasa kapalı" demek de
    //      yanlış bilgiydi.
    //
    // Kullanıcı isteği: "piyasa kapalı ve çizikli alanları iptal edelim
    // önceki gibi, güncel değer ne ise o şekilde göstersin."
    //
    // Seri yine son seansın gününü çiziyor (`seansGunu`) ve serinin ucu
    // CANLI toplama sabitleniyor (ekran tarafı) — yani rakam her zaman
    // güncel.
    final nowTs = seansSonuTs ?? normalizeSlot(now.millisecondsSinceEpoch);
    const int? piyasaKapaliTs = null;

    // Izgara `dayStart`'tan başlar ve SAĞ UCA kadar uzar.
    //
    // Sabit 288 slot (24 saat) yetmiyor: kapalı kuyruk çizilirken seri
    // Cuma 00:00'dan Pazar'a kadar uzanabilir (Pazar günü ~3 gün = 864
    // slot). Sabit sayıyla döngü Cuma gecesinde biter ve kuyruk hiç
    // çizilmezdi — eksende yine tek gün görünürdü.
    const slotMs = slotMinutes * 60 * 1000;
    final hedefSlot =
        ((nowTs - dayStart.millisecondsSinceEpoch) / slotMs).ceil();
    // Alt sınır: istenen pencere (24s → 288). Üst sınır: güvenlik ağı —
    // bozuk/çok eski bir veri damgası ızgarayı sonsuza yaymasın
    // (7 gün = 2016 slot, en uzun tatil zinciri için fazlasıyla yeterli).
    final slotCount = hedefSlot.clamp(
      hours * (60 ~/ slotMinutes),
      7 * 24 * (60 ~/ slotMinutes),
    );

    // ── Fonun NAV basamağının yeri ──────────────────────────────────────────
    //
    // Fonun günlük NAV değişimi gün içinde TEK bir anda olur. O anın nerede
    // çizileceği SABİT olmak zorunda: kayan bir basamak, kullanıcıya "az önce
    // bir şey oldu" der ve her bakışta başka bir yerde durur.
    //
    // Çapa neden `tefasNavYayinSaati`: TEFAS yanıtı NAV'ın TARİHİNİ taşıyor,
    // yayımlandığı ANI değil — elimizde gerçek yayın damgası yok. Piyasa
    // açılışı (10:00) uygulamanın başka yerlerinde de kullandığı, günden güne
    // değişmeyen bir referans. Yaklaşıklığı `TECHNICAL_DEBT.md`'de yazılı.
    //
    // Çizilen gün henüz o saate ULAŞMADIYSA basamak YOKTUR (`null`): fon gün
    // boyu güncel NAV ile çizilir. Bu, son slotu canlı toplamla ezen
    // hizalamanın fon için no-op kalmasını garanti eder — yani imlece yapışan
    // dik uçurum hiçbir saatte oluşamaz.
    final fonBasamakAdayi = dayStart
        .add(const Duration(hours: tefasNavYayinSaati))
        .millisecondsSinceEpoch;
    final int? fonBasamakTs =
        nowTs >= normalizeSlot(fonBasamakAdayi) ? normalizeSlot(fonBasamakAdayi) : null;
    // Gözlem varsa fon bazında bu varsayılanın yerine geçer (`fonBasamakAni`).
    final fonGozlemler = await fonGozlemFuture;

    // Her varlık için "seed" fiyatı — intraday veri henüz gelmediği
    // slotlarda kullanılır (dünkü kapanış proxy'si). Böylece bir varlığın
    // borsa açılışı gecikse bile grafik ilk slot'tan itibaren varlığı sayar
    // ve borsa açıldığında dik sıçrama olmaz, sadece intraday hareket
    // görünür.
    //
    // Seed önceliği:
    //   1. Yahoo intraday map'inin en erken (bugüne ait ilk) noktası —
    //      dünkü kapanışa en yakın değer. Hisse/ETF/endekste bu nokta
    //      artık dünkü kapanışın KENDİSİ (`yahooSeriCoz`, 2026-10-30):
    //      ilk bar gün başı sayılınca açılış sıçraması hiçbir "bugün"
    //      yüzeyine girmiyordu.
    //   2. Yoksa currentPrice (canlı — genelde intraday map ile aynı
    //      mertebede).
    double? assetSeedTRY(Asset a) {
      double? unitTRY;
      if (a.type == AssetType.altin) {
        final firstTs = goldSlots.keys.isEmpty
            ? null
            : goldSlots.keys.reduce((x, y) => x < y ? x : y);
        if (firstTs != null) {
          // Seed, gerçek slotlarla AYNI YOLDAN hesaplanır.
          //
          // ## Neden (emülatörde ölçüldü, 2026-09-23 23:55)
          // Gerçek slotlar ürün bazlı yoldan (`altinUrunUclari`, truncgil
          // günlük yüzdesi) geçerken seed hâlâ spot kalibrasyonundan
          // (`goldKal`) geliyordu. Yahoo'nun gün içi altın verisi 00:00'da
          // değil gece 03:00 civarında başladığı için gecenin ilk slotları
          // seed'di ve GÜN BAŞI spot yüzdesiyle kuruluyordu:
          //
          //   truncgil gram: −%0,72   ·   ekranlar: −%1,39 (spot)
          //
          // Varlık ekranı gramda −%1,39, Performans › Altın −₺5.995
          // gösteriyordu; tutarlı gün başıyla −₺4.515 olmalıydı (20 çeyrek
          // × 10.899,7 yerine 10.825,7). "Ya hep ya hiç" kuralı (bkz.
          // `urunBazliKullan`) seed'e uygulanmamıştı — karışık yolun ta
          // kendisi. Ürün uçları yoksa eski kalibre yol kalır.
          final uc = urunBazliKullan
              ? altinUrunUclari(
                  canliBirimTRY: a.currentPrice,
                  gunlukPct: PriceService.instance.gunlukDegisimPct(a.ticker),
                  referansTRY:
                      PriceService.instance.gunlukReferansFiyat(a.ticker),
                )
              : null;
          if (uc != null && goldIlkSlot != null && goldSonSlot != null) {
            unitTRY = altinUrunNoktasi(
              seriDeger: goldSlots[firstTs]! * goldFactor(a.ticker),
              ts: firstTs,
              seriIlk: goldIlkSlot * goldFactor(a.ticker),
              seriIlkTs: goldIlkTs,
              seriSon: goldSonSlot * goldFactor(a.ticker),
              seriSonTs: goldSonTs,
              urunIlk: uc.ilk,
              urunSon: uc.son,
            );
          } else {
            // Seed de KALİBRE edilir: else dalındaki `currentPrice` canlı
            // ölçektedir, ikisi ayrışırsa seans öncesi plato ile ilk gerçek
            // slot arasında yapay bir basamak kalırdı.
            unitTRY =
                goldSlots[firstTs]! * goldFactor(a.ticker) * goldKal(a.ticker);
          }
        } else if (a.currentPrice > 0) {
          unitTRY = a.currentPrice;
        }
      } else if (a.type == AssetType.hisse ||
          a.type == AssetType.emtia ||
          a.type == AssetType.kripto ||
          FiyatKaynagi.eurobondSerili(a) ||
          a.type == AssetType.doviz) {
        final map = tickerSlots[a.ticker] ?? {};
        double? unitLocal;
        if (map.isNotEmpty) {
          final firstTs = map.keys.reduce((x, y) => x < y ? x : y);
          // Döviz tohumu da gerçek slotlarla AYNI yoldan (altın tohumunun
          // gerekçesiyle aynı: karışık yol basamak bırakır).
          unitLocal =
              dovizUrunBirimi(a, map[firstTs]!, firstTs) ?? map[firstTs];
        } else if (a.currentPrice > 0) {
          unitLocal = a.currentPrice;
        }
        if (unitLocal != null) {
          if (a.currency == 'USD') {
            // Sabit 40.0 yerine: günün ilk kuru → yoksa canlı kur → yoksa
            // seed YOK (varlık ölçülemez sayılır, uydurma fiyat üretilmez).
            final usdSeed = usdTrySlots.isNotEmpty
                ? usdTrySlots[usdTrySlots.keys.reduce((x, y) => x < y ? x : y)]!
                : canliKur();
            unitTRY = usdSeed == null ? null : unitLocal * usdSeed;
          } else {
            unitTRY = unitLocal;
          }
        }
      } else if (a.type.fiyatlamaTuru == AssetType.fon && a.currentPrice > 0) {
        unitTRY = a.currentPrice;
      } else if (a.currentPrice > 0) {
        unitTRY = a.currentPrice;
      }
      return unitTRY;
    }

    // ── HİÇ fiyatlanamayan varlıklar seriden tamamen çıkarılır ─────────────
    //
    // `assetSeedTRY` null döndüren bir varlık (fiyatı hiç çekilemeyen
    // kurucu-only fon, kaldırılmış sembol, `currentPrice = 0` ile
    // kaydedilmiş bir kayıt) hiçbir slotta değer üretemez.
    //
    // Aşağıdaki "eksik kapsam" elemesi böyle bir varlığı gördüğünde
    // `covered < expected` olur ve slot seriye ALINMAZ. Tek bir
    // fiyatlanamayan varlık, bu yüzden HER slotu düşürüyor ve gün içi
    // grafiği bütünüyle boşaltıyordu — kullanıcı sebebini göremeden
    // "grafik yok / düz" görüyordu.
    //
    // Doğrusu, kapsam sayımının "ölçülebilir portföy" üzerinden yapılması:
    // fiyatlanamayan varlık ne toplama ne de `expected`'a girer. Böylece
    // eleme asıl işini yapmaya devam eder (bir ticker kapanışa doğru veri
    // vermeyi kesince o slot düşer) ama ölçülemeyen bir varlık tüm günü
    // götürmez.
    final olculebilir = <Asset>[
      for (final a in assets)
        if (a.isQuantityNeutral || a.isDeleted || assetSeedTRY(a) != null) a,
    ];

    for (int i = 0; i <= slotCount; i++) {
      final hourDate = dayStart.add(Duration(minutes: i * slotMinutes));
      final hourTs = normalizeSlot(hourDate.millisecondsSinceEpoch);
      // Gelecek slotları çizme — grafik "ŞİMDİ" marker'ında bitsin.
      if (hourTs > nowTs) break;

      double total = 0.0;
      // En az bir varlık için fiyat hesaplanabildiyse slot'u çiz. Bir
      // varlığın hiç fiyatı yoksa (kurucu-only fon, silinmiş sembol vs.)
      // O ASSET'İ yok say — tüm portföyü boşaltma.
      bool anyCovered = false;

      // Bu slotta kaç pozisyon fiyatlanabildi / kaç pozisyon bekleniyor.
      //
      // Slotlar ancak AYNI pozisyon kümesini içeriyorsa karşılaştırılabilir.
      // Kapanışa yakın bazı ticker'lar veri vermeyi keserken diğerleri
      // devam ediyor; o slotta toplam daha AZ pozisyondan oluşuyor ve seri
      // aşağı sıçrayıp bir sonraki slotta geri çıkıyordu (grafikte "W").
      // Bu bir fiyat hareketi değil, EKSİK PORTFÖY.
      var covered = 0;
      var expected = 0;

      // Bu slot'un tür/pozisyon kırılımı. `total`a giren her `v` buraya da
      // girer; slot seriye alınmazsa dağılıma da yazılmaz (aşağıdaki
      // `continue` dalları) — böylece toplamlar ayrışamaz.
      final slotByType = <AssetType, double>{};
      final slotByPosition = <String, double>{};

      // Bu slotta EN AZ BİR varlık gerçek gün içi fiyatla değerlendi mi?
      // Seed (dünkü kapanış proxy'si) gerçek veri sayılmaz — seans
      // açılmadan önceki slotların hepsi seed'dir ve aynı değeri taşır.
      var slotGercekVeri = false;

      // O anda defterde kayıt var mıydı — net miktar sıfır olsa bile.
      // Uzun dönem yolundaki `anyLedger` ile aynı gerekçe: aynı gün alınıp
      // satılan bir pozisyonda her varlık `qty == 0` verir, `anyCovered`
      // hiç true olmaz ve GÜNLÜK grafiği tamamen boş kalırdı.
      bool anyLedger = false;

      // Ölçülemeyen varlıklar burada YOK (bkz. `olculebilir`).
      for (final a in olculebilir) {
        try {
          if (!a.isDeleted &&
              !a.isQuantityNeutral &&
              a.addedDate.millisecondsSinceEpoch <= hourTs) {
            anyLedger = true;
          }
          final qty = signedQtyOnSlot(a, hourTs);
          if (qty == 0) continue;
          expected++;
          double? v;

          final yurtIci =
              gecmisSeans && altinKaydiZorunlu.contains(a.ticker)
                  ? null
                  : yurtIciSlots[a.ticker];
          if (yurtIci != null) {
            // Ekrandaki kotasyonun kendi kaydı: birim fiyat doğrudan TL.
            // Kayıttan önceki slot (gece yarısını geçen ilk tur gelmeden)
            // aşağıdaki seed'e düşer — uydurma nokta yok.
            gunIciBeklenenTurler.add(a.type);
            final p = pastOrNull(yurtIci, hourTs);
            if (p != null) {
              v = p * qty;
              slotGercekVeri = true;
              gunIciGercekTurler.add(a.type);
            }
          } else if (a.type == AssetType.altin) {
            gunIciBeklenenTurler.add(a.type);
            final gram = pastOrNull(goldSlots, hourTs);
            if (gram != null) {
              // ÜRÜN BAZLI UÇ HİZALAMASI (kullanıcı kararı, 2026-09-23)
              //
              // *"Veriler grafik performans ekranından da performans
              // sayfasında da tutarlı olmalıdır."*
              //
              // Ölçüldü: aynı gün, varlık ekranı gram için −%0,78,
              // çeyrek için −%1,25 diyordu; Performans ise ikisine de
              // −%1,11 (portföy karışımının ağırlıklı ortalaması).
              //
              // Sebep: canlı fiyat her ayar için AYRI kotasyondan gelir
              // (truncgil `YIA`, `CEYREKALTIN`…) ve işçilik primi gün
              // içinde oynar. Seri ise tek kaynaktan türer; SABİT çarpan
              // yüzdeyi değiştiremez, dolayısıyla tüm ayarlar zorunlu
              // olarak aynı yüzdeyi gösteriyordu.
              //
              // Çözüm: serinin ŞEKLİ korunur, İKİ UCU ürünün kendi
              // rakamlarına oturtulur (bkz. `altinUrunUclari`). Günlük
              // yüzde yoksa eski çarpan yoluna düşülür — uydurma yok.
              final uclar = urunBazliKullan
                  ? altinUrunUclari(
                      canliBirimTRY: a.currentPrice,
                      gunlukPct:
                          PriceService.instance.gunlukDegisimPct(a.ticker),
                      // Gün başı yüzdeyle AYNI kotasyondan — defterdeki
                      // fiyat bir tur geride kalsa bile (bkz. `referansTRY`).
                      referansTRY:
                          PriceService.instance.gunlukReferansFiyat(a.ticker),
                    )
                  : null;
              if (uclar != null && goldIlkSlot != null && goldSonSlot != null) {
                final birim = altinUrunNoktasi(
                  seriDeger: gram * goldFactor(a.ticker),
                  ts: hourTs,
                  seriIlk: goldIlkSlot * goldFactor(a.ticker),
                  seriIlkTs: goldIlkTs,
                  seriSon: goldSonSlot * goldFactor(a.ticker),
                  seriSonTs: goldSonTs,
                  urunIlk: uclar.ilk,
                  urunSon: uclar.son,
                );
                v = birim * qty;
              } else {
                v = gram * goldFactor(a.ticker) * goldKal(a.ticker) * qty;
              }
              slotGercekVeri = true;
              gunIciGercekTurler.add(a.type);
            }
          } else if (a.type == AssetType.hisse ||
              a.type == AssetType.emtia ||
              a.type == AssetType.kripto ||
              FiyatKaynagi.eurobondSerili(a) ||
              a.type == AssetType.doviz) {
            gunIciBeklenenTurler.add(a.type);
            final map = tickerSlots[a.ticker] ?? {};
            final price = pastOrNull(map, hourTs);
            if (price != null) {
              // Döviz: gün başı yurt içi referanstan (bkz. `dovizUrunBirimi`).
              double p = dovizUrunBirimi(a, price, hourTs) ?? price;
              var kurVar = true;
              if (a.currency == 'USD') {
                final usdRate = closestOrNull(usdTrySlots, hourTs) ?? canliKur();
                // Kur yoksa slot ATLANIR — altın dalındaki kuralın aynısı.
                if (usdRate == null || usdRate <= 0) {
                  kurVar = false;
                } else {
                  p *= usdRate;
                }
              }
              v = kurVar ? p * qty : null;
              slotGercekVeri = true;
              gunIciGercekTurler.add(a.type);
            }
          }
          // Fon (TEFAS) intraday NAV yayınlamıyor: fiyat günde bir kez
          // değişir. Gün boyu `currentPrice` ile sabit çizmek, fonun
          // GERÇEK günlük değişimini grafikten ve tür dökümünden siliyordu
          // (kullanıcı bildirimi 2026-09-10).
          //
          // Doğrusu bir BASAMAK: gün önceki NAV ile açılır, yayın anında
          // güncel NAV'a atlar. Ara nokta uydurulmaz — fonun gün içinde ara
          // değeri yoktur, olan tek şey bir yayın anıdır.
          //
          // Basamağın yeri `fonBasamakTs` — SABİT bir saat (bkz. o alanın
          // hesabı). Bir önceki sürümde seansın ilk gerçek verisine
          // (`ilkGercekTs`) çapalıydı ve bu, portföyde fondan başka varlık
          // yoksa HİÇ gerçekleşmiyordu: "Fon" türü filtresinde gün boyu
          // önceki NAV çiziliyor, sonra son slotu canlı toplamla ezen
          // hizalama tek noktalık dik bir uçurum bırakıyordu. Uçurum
          // "ŞİMDİ" imlecine yapışık duruyor ve dakikalar geçtikçe onunla
          // birlikte sağa kayıyordu (kullanıcı ekran görüntüsü, 2026-09-10).
          //
          // ## Basamak YALNIZCA o günün NAV'ı yayınlandıysa
          // TEFAS hafta sonu ve tatilde NAV yayınlamıyor. Basamak yine de
          // çizilirse, elde olan SON değişim (örn. Perşembe→Cuma) bugünün
          // hareketiymiş gibi görünüyordu: Pazar günü grafik ve tür dökümü
          // fonlarda −%2,12 gösteriyordu, oysa o Cuma'nın hareketiydi
          // (kullanıcı bildirimi 2026-09-13; TEFAS'tan ölçüldü — AFT son
          // iki NAV 10 Eyl 1,022627 → 11 Eyl 1,000902 = −%2,12, ekrandaki
          // rakamla birebir).
          //
          // Üstelik aynı ekranda "altın için gün içi veri alınamadı, sabit
          // çizildi" uyarısı duruyordu: iki ifade çelişiyordu.
          //
          // Yayın günü çizilen günle uyuşmuyorsa fon SABİT çizilir ve tür
          // dökümünde "—" görünür — piyasa kapalıyken doğru olan budur.
          //
          // ## İKİNCİ koşul: çizilen seans BUGÜN olmalı
          // Yalnızca yayın gününe bakmak YETMEDİ (kullanıcı bildirimi
          // 2026-09-13, ikinci kez). Sebep: `dayStart` bugün değil, SON
          // SEANS. Pazar günü `seansGunu` Cuma'yı döndürüyor ve TEFAS'ın
          // son NAV'ı da Cuma; iki tarih uyuşuyor, kapı açılıyor ve
          // basamak `dayStart + 10:00` = Cuma 10:00'a düşüyordu. Eksen
          // Cuma'dan Pazar'a uzandığı için bu, grafiğin SOL UCUNDA dik bir
          // uçurum olarak görünüyordu.
          //
          // Cuma'nın NAV hareketi Cuma'ya aittir — yanlış olan hareketin
          // kendisi değil, KAPANMIŞ bir seansın içine bugünün canlı ucunu
          // bağlayan melez seri. Geçmiş seans çizilirken fon sabit çizilir;
          // basamak yalnızca seans bugünse "şu an itibarıyla" diye okunur.
          final navGunu = fonSonNavGunu[a.ticker];
          final navBugunMu = !gecmisSeans &&
              navGunu != null &&
              navGunu.year == dayStart.year &&
              navGunu.month == dayStart.month &&
              navGunu.day == dayStart.day;
          if (v == null && a.type.fiyatlamaTuru == AssetType.fon && a.currentPrice > 0) {
            v = gunIciFonBirimFiyati(
                  guncelNav: a.currentPrice,
                  // NAV bugüne ait değilse basamak YOK: `oncekiNav` null
                  // verilince fonksiyon sabit çiziyor.
                  oncekiNav: navBugunMu ? fonOncekiNav[a.ticker] : null,
                  slotTs: hourTs,
                  basamakTs: fonBasamakAni(
                    dayStart: dayStart,
                    nowTs: nowTs,
                    varsayilanTs: fonBasamakTs,
                    gozlem: fonGozlemler[tefasKodu(a.ticker)],
                    normalizeSlot: normalizeSlot,
                  ),
                ) *
                qty;
          }
          // Intraday verisi henüz gelmemiş varlıklar için seed fiyatı
          // kullan — grafik dik sıçramasın.
          if (v == null) {
            final seed = assetSeedTRY(a);
            if (seed != null) {
              v = seed * qty;
            }
          }

          if (v != null) {
            total += v;
            slotByType[a.type] = (slotByType[a.type] ?? 0) + v;
            final pk = positionKey(a);
            slotByPosition[pk] = (slotByPosition[pk] ?? 0) + v;
            positionType[pk] = a.type;
            anyCovered = true;
            covered++;
          }
        } catch (_) {
          // Bu asset hesaplanamadı, diğerlerine devam et.
        }
      }

      // Sıfır da bir ölçümdür: portföy o an VARDI ve değeri sıfırdı.
      if (!anyCovered && !anyLedger) continue;
      // Negatif toplam kırpılırsa dağılım da düşer — aksi halde
      // `Σ byType != total` olur (aynı kural günlük seride de var).
      if (total < 0) {
        total = 0;
        slotByType.clear();
        slotByPosition.clear();
      }

      // EKSİK KAPSAMLI slot seriye GİRMEZ.
      //
      // Portföyün bir kısmı fiyatlanamadıysa bu slot diğerleriyle aynı
      // şeyi ölçmüyor demektir; grafiğe koymak "portföyüm düştü" yalanını
      // söyler. Slotu atlamak doğru davranıştır: çizgi bir önceki gerçek
      // noktadan bir sonrakine gider ve gün içi hareketi olduğu gibi
      // anlatır.
      //
      // `expected` sıfırsa (o an hiç pozisyon yok) bölme yapılmaz.
      if (expected > 0 && covered < expected) continue;

      if (slotGercekVeri) ilkGercekTs ??= hourTs;

      groupedPoints[hourTs] = total;
      for (final e in slotByType.entries) {
        (byType[e.key] ??= <int, double>{})[hourTs] = e.value;
      }
      for (final e in slotByPosition.entries) {
        (byPosition[e.key] ??= <int, double>{})[hourTs] = e.value;
      }
    }

    // ── Seri GÜNÜN 00:00'ından başlar ───────────────────────────────────────
    //
    // Borsa 10:00'da açılır; 00:00–10:00 arasındaki slotlar seed fiyatıyla
    // (bugünkü ilk gerçek fiyatın proxy'si) doldurulur ve aynı değeri
    // taşır — yani seans öncesi düz bir platodur.
    //
    // Bu plato bir ara SİLİNİYORDU ("gerçek hareket sağa sıkışıyor"
    // gerekçesiyle). Sonuç kullanıcı tarafında daha kötüydü: X ekseni
    // 00:00'da başlıyor ama çizgi grafiğin ortasından, ~%42'sinden
    // başlıyordu; solda kocaman boş bir alan kalıyordu. Kullanıcının
    // isteği açık: "GÜNLÜK seçildiğinde 00:00'dan başlayarak gözükmeli"
    // (2026-09-10).
    //
    // Platonun "her şeyi düz gösterme" riski BAŞKA bir yerde çözüldü:
    // gün içi Y ekseninin asgari bandı %8'den %0,5'e indi
    // (`gunIciAsgariBantOrani`), yani seans hareketi plato yanında da
    // okunaklı kalıyor. Kalan düzlük gerçekten veri yokluğuysa bunu
    // `gunIciVerisiYokTurler` notu söylüyor.
    //
    // `ilkGercekTs` artık yalnızca fonun NAV basamağını konumlandırmak
    // için kullanılıyor (bkz. yukarıdaki fon dalı).

    // Son slotu anlık portföy toplamı ile hizala — grafiğin bitiş noktası
    // her zaman ana ekrandaki toplamla eşleşsin. currentPrice=0 olan
    // varlıklar (kurucu-fon vs.) hesap dışı, diğerleri toplama girer.
    if (groupedPoints.isNotEmpty) {
      // Canlı toplam TÜR VE POZİSYON BAZINDA hesaplanır — tek bir toplam
      // çarpanı YETMEZ.
      //
      // Önce toplam ezilip dağılım `liveTotal / before` oranıyla ölçekleniyordu.
      // Bu, bir türdeki hareketi TÜM türlere yayıyordu: altın %2 düşünce
      // fiyatı hiç değişmemiş fon da ekranda düşmüş görünüyordu
      // (ölçüldü: fon 25.000 → 16.716, oysa fon fiyatı sabitti).
      // Kullanıcının gördüğü "alttaki satırlar üsttekiyle senkron değil"
      // şikâyetinin kaynağı buydu — toplam tutuyordu ama satırlar yalandı.
      //
      // Doğrusu: her varlığın canlı değerini kendi türüne/pozisyonuna yazmak.
      // Toplam yine `Σ tür` olur, ama her tür KENDİ gerçek değerini taşır.
      double liveTotal = 0.0;
      final liveByType = <AssetType, double>{};
      final liveByPosition = <String, double>{};

      // Canlı toplam SAHİP + POZİSYON bazında birikir, sonra toplanır.
      //
      // **Neden ara kova (kullanıcı bildirimi, 2026-09-22):** "ortakların
      // günlük kâr/zarar toplamı Birlikte'deki tutarı vermeli ancak orası
      // doğru çalışmıyor."
      //
      // Eskiden her lot doğrudan `liveTotal`'a ekleniyordu. Bu, kapanmış
      // bir pozisyonun NEGATİF kalıntısını toplama taşıyordu: bir sahip
      // aldığından çok satmış görünüyorsa (kısmi görünürlük, düzeltme
      // kaydı) o pozisyon −₺240 gibi bir değerle toplama giriyordu.
      // `ownerScopedTotalValue` ise aynı pozisyonu 0'a kırpar
      // (`aggregatePositions`: `totalQty <= 0 → return`).
      //
      // İki taraf ayrışınca `DailySummary` serinin ucunu canlı toplama
      // sabitlerken aradaki farkı SAHTE HAREKET olarak kâr/zarara yazıyordu.
      // Ölçüldü: ben +₺50, ortak −₺20 iken Birlikte −₺450 gösteriyordu
      // (parçaların toplamı +₺30 olmalıydı). Fark ne kadar büyükse Birlikte
      // o kadar saçmalıyordu — tekil sekmeler doğru görünürken.
      //
      // Sahip anahtarı `positionKey`'e EKLENİR çünkü `positionKey` sahip
      // taşımaz: iki sahibin aynı hissesi tek kovaya düşse, birinin satışı
      // diğerinin lotunu düşerdi (bkz. `aggregatePositionsByOwner`).
      final kovaDeger = <String, double>{};
      final kovaMiktar = <String, double>{};
      final kovaTur = <String, AssetType>{};
      final kovaPozisyon = <String, String>{};
      for (final a in assets) {
        if (a.isDeleteLog) continue;
        final qty = signedQtyOnSlot(a, nowTs);
        if (qty == 0) continue;
        if (a.currentPrice <= 0) continue;
        // Ekrandaki TL karşılığıyla AYNI kur (bkz. `canliKur`).
        final liveUsd = canliKur() ??
            (usdTrySlots.isNotEmpty ? usdTrySlots.values.last : null);
        if (a.currency == 'USD' && (liveUsd == null || liveUsd <= 0)) continue;
        final tryPrice =
            a.currency == 'USD' ? a.currentPrice * liveUsd! : a.currentPrice;
        final pk = positionKey(a);
        final kova = '${a.userId}|$pk';
        kovaDeger[kova] = (kovaDeger[kova] ?? 0) + tryPrice * qty;
        kovaMiktar[kova] = (kovaMiktar[kova] ?? 0) + qty;
        kovaTur[kova] = a.type;
        kovaPozisyon[kova] = pk;
      }

      // Kapanmış pozisyon toplama GİRMEZ — `aggregatePositions` ile aynı
      // kural. Negatif kalıntıyı taşımak, o sahibin portföyünü olduğundan
      // küçük, Birlikte toplamını da parçaların toplamından farklı yapardı.
      kovaDeger.forEach((kova, deger) {
        if ((kovaMiktar[kova] ?? 0) <= 0.0000001) return;
        final tur = kovaTur[kova]!;
        final pk = kovaPozisyon[kova]!;
        liveTotal += deger;
        liveByType[tur] = (liveByType[tur] ?? 0) + deger;
        liveByPosition[pk] = (liveByPosition[pk] ?? 0) + deger;
        positionType[pk] = tur;
      });
      if (liveTotal > 0) {
        final lastKey = groupedPoints.keys.reduce((a, b) => a > b ? a : b);
        groupedPoints[lastKey] = liveTotal;
        // Son slotta dağılımı canlı değerlerle DEĞİŞTİR (ölçekleme değil).
        // `liveTotal == Σ liveByType` olduğu için değişmez korunur.
        for (final e in liveByType.entries) {
          (byType[e.key] ??= <int, double>{})[lastKey] = e.value;
        }
        for (final e in liveByPosition.entries) {
          (byPosition[e.key] ??= <int, double>{})[lastKey] = e.value;
        }
        // Canlı hesapta yer almayan (currentPrice<=0) tür/pozisyon son
        // slotta ARTIK YOK — eski ham değeri bırakmak toplamı şişirirdi.
        for (final e in byType.entries) {
          if (!liveByType.containsKey(e.key)) e.value.remove(lastKey);
        }
        for (final e in byPosition.entries) {
          if (!liveByPosition.containsKey(e.key)) e.value.remove(lastKey);
        }
      }
    }

    // Outlier smoothing — GÜNLÜK seride olanın gün içi karşılığı
    // (bkz. `getPortfolioHistory` sonundaki aynı blok).
    //
    // Yahoo bazı sembollerde tek bir 5 dakikalık slotu eksik/geç
    // döndürüyor. `pastOrNull` o slot için bir önceki fiyatı taşıyamadığında
    // pozisyon anlık olarak eksik hesaplanıyor ve seri tek noktalık bir
    // "V" çiziyor: aşağı iner, hemen geri çıkar. Gerçek bir fiyat hareketi
    // değil, veri artefaktı.
    //
    // Günlük seri bunu zaten temizliyordu; gün içi seri temizlemiyordu ve
    // artefakt widget grafiğinde dikey bir sıçrama olarak görünüyordu
    // (uygulamanın GÜNLÜK sekmesinde görünmeyen bir sıçrama).
    //
    // Eşikler gün içi ölçeğe göre DARALTILDI: günlük seride %1,5 sapma
    // anlamlıyken 5 dakikalık bir slotta portföyün %0,3'ü bile büyük bir
    // harekettir. Komşular arası fark %0,2'den azsa (yani gerçek bir trend
    // yoksa) ortadaki nokta iki komşunun ortalamasına çekilir.
    final smoothed = <int, double>{};
    smoothSpikes(groupedPoints,
        deviation: 0.003, neighborGap: 0.002, changed: smoothed);
    // Düzeltilen slot'larda dağılımı da aynı oranda ölçekle (bkz. `changed`).
    for (final ts in smoothed.keys) {
      final before = smoothed[ts]!;
      if (before <= 0) continue;
      final factor = groupedPoints[ts]! / before;
      for (final series in byType.values) {
        final v = series[ts];
        if (v != null) series[ts] = v * factor;
      }
      for (final series in byPosition.values) {
        final v = series[ts];
        if (v != null) series[ts] = v * factor;
      }
    }

    return PortfolioHistoryBreakdown(
      total: groupedPoints,
      byType: byType,
      byPosition: byPosition,
      positionType: positionType,
      // Ekran X eksenini bu güne göre kurar; bugün olmak ZORUNDA değil
      // (hafta sonu/tatil → son seans günü).
      seansGunu: dayStart,
      // Kapanıştan sonraki kuyruk: gerçek işlem değil, son fiyatın
      // taşınması. Ekran bu damgadan sonrasını gri/kesikli çizer.
      piyasaKapaliBaslangicTs: piyasaKapaliTs,
      // Gün içi fiyatı beklenen ama HİÇ alınamayan türler. Grafikte bu
      // türler sabit çizilir; kullanıcı "piyasa mı durgun, veri mi yok"
      // sorusunu ancak bu bilgi yüzeye çıkarsa yanıtlayabilir.
      gunIciVerisiYokTurler:
          gunIciBeklenenTurler.difference(gunIciGercekTurler),
    );
  }

  // ── Tier-bazlı çözünürlük (zoom-aware) ────────────────────────────────────
  //
  // Cache: (tier, sembol) → ts→price map. Aynı tier+sembol tekrar istenirse
  // ağa çıkılmaz. Farklı tier'da aynı sembol için ayrı istek (Yahoo interval
  // farklı olduğundan).
  final Map<String, Map<int, double>> _tierCache = {};
  final Map<String, DateTime> _tierCacheAt = {};

  /// Tier önbelleğinde tutulacak azami giriş sayısı.
  ///
  /// Tier sayısı 4'ten 6'ya çıktı (1dk/15dk eklendi) ve her tier aynı sembol
  /// için AYRI bir giriş tutuyor — üst sınır olmadan gezinen kullanıcıda
  /// sembol × 6 seri birikir. `_cache`in (`_cacheMaxEntries = 50`) zaten
  /// uyguladığı disiplinin aynısı.
  static const _tierCacheMaxEntries = 60;

  String _tierCacheKey(ResolutionTier tier, String symbol) =>
      '${tier.name}::$symbol';

  /// Önbellek girişi hâlâ taze mi?
  ///
  /// **TTL = bar süresi.** Bardan daha sık tazelemek AYNI barı yeniden
  /// çekmektir: ağ harcar, ekranda hiçbir şey değişmez. Tersi de bozuk —
  /// 1 dakikalık bar 15 dakika önbellekte tutulursa grafiğin GÖVDESİ donar
  /// ve yalnızca canlı uç kıpırdar ("gün içi grafik dümdüz" hissi,
  /// `_intradayCacheTtl` yorumunda kayıtlı).
  ///
  /// Günlük/haftalık barlarda tavan 15 dakika: kapanış verisi gün içinde
  /// değişmez, bir günlük TTL ise fiyat düzeltmelerini kaçırırdı.
  bool _tierCacheTaze(String key, ResolutionTier tier) {
    final at = _tierCacheAt[key];
    if (at == null) return false;
    final ttl = tier.barSuresi < const Duration(minutes: 15)
        ? tier.barSuresi
        : const Duration(minutes: 15);
    return DateTime.now().difference(at) < ttl;
  }

  Future<Map<int, double>> _fetchTickerAtTier(
      String ticker, ResolutionTier tier) async {
    final key = _tierCacheKey(tier, ticker);
    final cached = _tierCache[key];
    if (cached != null && _tierCacheTaze(key, tier)) return cached;
    try {
      // Ham noktalar TEK KAPIDAN: böylece aynı sembol+range+interval için
      // performans ekranı, karşılaştırma ve takip listesi AYNI isteği
      // paylaşır (uçuşan istek tekilleştirmesi + ortak önbellek).
      final pts = await seriCek(ticker, tier.yahooRange,
          interval: tier.yahooInterval);
      final map = <int, double>{};
      for (final p in pts) {
        map[tier.normalizeTs(p.$1)] = p.$2;
      }
      // Eldeki-kip (`eldekiSeriyle`) eski seriyi TAZE gibi önbelleğe
      // yazmasın: aynı anda koşan taze hesap onu okuyup ağa çıkmazdı.
      if (Zone.current[_eldekiKipi] != null) return map;
      // Yeniden ekle: `Map` ekleme sırasını korur, bu yüzden var olan
      // anahtarı önce SİLMEZSEK LRU sırası güncellenmez ve sık kullanılan
      // bir giriş en eski sayılıp atılabilir.
      _tierCache.remove(key);
      _tierCacheAt.remove(key);
      _tierCache[key] = map;
      _tierCacheAt[key] = DateTime.now();
      while (_tierCache.length > _tierCacheMaxEntries) {
        final enEski = _tierCache.keys.first;
        _tierCache.remove(enEski);
        _tierCacheAt.remove(enEski);
      }
      return map;
    } catch (_) {
      // Bayat da olsa elde bir seri varsa onu döndür: boş grafik, eski
      // grafikten kötüdür (ağ hatası geçicidir).
      return cached ?? {};
    }
  }

  /// Verilen tarih aralığında ve tier'da portföy toplam değeri (TRY) döner.
  /// Zoom yaptıkça viewport daralır → tier ince olur → daha detaylı nokta.
  /// [assets] tüm buy/sell lot'ları içerir (deleteLog hariç filtrelenir).
  Future<Map<int, double>> getPortfolioHistoryAtResolution({
    required List<Asset> assets,
    required DateTime from,
    required DateTime to,
    required ResolutionTier tier,
    bool simulate = false,
  }) async =>
      (await getPortfolioHistoryBreakdownAtResolution(
        assets: assets,
        from: from,
        to: to,
        tier: tier,
        simulate: simulate,
      ))
          .total;

  /// [getPortfolioHistoryAtResolution] ile AYNI hesap — ek olarak her slot'un
  /// tür bazında dağılımını da döndürür.
  ///
  /// ## Neden tek fonksiyon
  /// Tür dökümü eskiden ayrı bir `getPortfolioHistory` çağrısıyla, tür başına
  /// bağımsız hesaplanıyordu. İki hesap farklı pencere, farklı tier ve farklı
  /// "kapsanan slot" kümesi ürettiği için **türlerin toplamı üst kartın
  /// toplamını tutmuyordu** (kullanıcı yakaladı, 2026-09-01).
  ///
  /// Burada dağılım, toplamı üreten döngünün İÇİNDE biriktirilir:
  /// `total[ts] == Σ byType[t]![ts]` her slot için **yapısal olarak** doğrudur
  /// — iki ayrı kod yolunun tesadüfen aynı sonucu vermesine bel bağlanmaz.
  /// Bir slot toplama giriyorsa dağılımına da girer; girmiyorsa ikisinde de
  /// yoktur.
  Future<PortfolioHistoryBreakdown> getPortfolioHistoryBreakdownAtResolution({
    required List<Asset> assets,
    required DateTime from,
    required DateTime to,
    required ResolutionTier tier,
    bool simulate = false,
  }) async {
    if (assets.isEmpty) return const PortfolioHistoryBreakdown.empty();

    final normalizedFrom = tier.normalizeTs(from.millisecondsSinceEpoch);
    final normalizedTo = tier.normalizeTs(to.millisecondsSinceEpoch);
    final nowTs = tier.normalizeTs(DateTime.now().millisecondsSinceEpoch);

    // Gerekli sembolleri tespit et.
    final bool needsGold = assets.any((a) => a.type == AssetType.altin);
    final bool needsUsd = assets.any((a) => a.currency == 'USD') || needsGold;

    final tickerFutures = <String, Future<Map<int, double>>>{};
    for (final a in assets) {
      if (!a.isBuy) continue;
      if (a.quantity <= 0) continue;
      final fetchable = a.type == AssetType.hisse ||
          a.type == AssetType.emtia ||
          a.type == AssetType.kripto ||
          FiyatKaynagi.eurobondSerili(a) ||
          (a.type == AssetType.doviz && a.ticker.isNotEmpty) ||
          (a.type.fiyatlamaTuru == AssetType.fon && a.ticker.isNotEmpty);
      if (!fetchable) continue;
      tickerFutures.putIfAbsent(
          a.ticker, () => _fetchTickerAtTier(a.ticker, tier));
    }
    Future<Map<int, double>>? usdFuture;
    Future<Map<int, double>>? goldFuture;
    Future<Map<int, double>>? goldTryFuture;
    if (needsUsd) usdFuture = _fetchTickerAtTier(FiyatKaynagi.usdTry, tier);
    if (needsGold) goldFuture = _fetchTickerAtTier(FiyatKaynagi.xauUsd, tier);
    // Spot altın ÖNCE denenir (bkz. `altinGramSerisi`); bu yol eskiden
    // yalnızca vadeliyi (`GC=F`) tanıyordu.
    if (needsGold) goldTryFuture = _fetchTickerAtTier(FiyatKaynagi.xauTry, tier);

    // Paralel bekle.
    await Future.wait([
      ...tickerFutures.values,
      if (usdFuture != null) usdFuture,
      if (goldFuture != null) goldFuture,
      if (goldTryFuture != null) goldTryFuture,
    ]);

    final tickerMaps = <String, Map<int, double>>{};
    for (final entry in tickerFutures.entries) {
      tickerMaps[entry.key] = await entry.value;
    }
    final usdMap = kurSerisiniHizala(
        usdFuture != null ? await usdFuture : <int, double>{}, canliKur());
    final xauMap = goldFuture != null ? await goldFuture : <int, double>{};
    final xauTryMap =
        goldTryFuture != null ? await goldTryFuture : <int, double>{};

    // XAU → gram22k TRY seri. Merdiven ve kur kuralı `altinGramSerisi`'nde:
    // burada duran `?? 40.0` varsayılanı, kur serisi boş döndüğünde altını
    // gerçek kurdan sapan uydurma bir fiyata oturtuyordu.
    final altinSonuc = altinGramSerisi(
      xauTry: xauTryMap,
      xauUsd: xauMap,
      usdTry: usdMap,
      kurBul: (kur, ts) => _closestOrNull(kur, ts),
    );
    final goldMap = altinSonuc.seri;
    debugSonAltinKaynagi = altinSonuc.kaynak;

    // Ağırlık tablosu `PriceService`'te tutulur; buradaki yerel kopya
    // ALTIN_RESAT'ı ATLIYORDU (tabloda 7.216 ile var ama switch'te yoktu),
    // yani Reşat altını grafikte gram altın gibi çiziliyor ve pozisyon
    // 7.216 kat düşük görünüyordu.
    double goldFactor(String ticker) => PriceService.goldWeightFactor(ticker);

    // Altın serisi CANLI ölçeğe kalibre edilir — gerekçe `altinKalibrasyonu`
    // dokümantasyonunda. Bu yolun serisini performans ekranı çiziyor ve son
    // noktayı `currentTotalOverride` ile canlı toplama sabitliyor; kalibrasyon
    // olmadan altın ağırlıklı portföyde sağ uçta yapay bir basamak kalırdı.
    final altinKalibre =
        altinKalibrasyonHaritasi(
            assets: assets, gramSerisi: goldMap, kaynak: debugSonAltinKaynagi);
    double goldKal(String ticker) => altinKalibre[ticker] ?? 1.0;

    // Birleştirme girdisi DÜZ VERİDİR (Asset değil): Asset'e, fiyat
    // kaynağına ve kalibrasyona bakan her karar burada, ana iş parçacığında
    // bir kez verilir; döngü yalnız sayı ve harita görür. Böylece aynı saf
    // fonksiyon ayrı isolate'te de koşabilir (bkz. [portfoySerisiniBirlestir]).
    final kur = canliKur();
    final girdi = PortfoyBirlesimGirdisi(
      lotlar: [
        for (final a in assets)
          PortfoyBirlesimLotu(
            tur: a.type,
            ticker: a.ticker,
            pozisyon: positionKey(a),
            isaretliMiktar: a.isSell ? -a.quantity : a.quantity,
            eklenmeMs: a.addedDate.millisecondsSinceEpoch,
            silinmis: a.isDeleted,
            miktarNotr: a.isQuantityNeutral,
            seriliFiyat: a.type == AssetType.hisse ||
                a.type == AssetType.emtia ||
                a.type == AssetType.kripto ||
                FiyatKaynagi.eurobondSerili(a) ||
                a.type == AssetType.doviz ||
                a.type.fiyatlamaTuru == AssetType.fon,
            usd: a.currency == 'USD',
            guncelFiyat: a.currentPrice,
            altinAgirligi:
                a.type == AssetType.altin ? goldFactor(a.ticker) : 1.0,
            altinKalibrasyonu:
                a.type == AssetType.altin ? goldKal(a.ticker) : 1.0,
          ),
      ],
      tickerSerileri: tickerMaps,
      usdSerisi: usdMap,
      altinGramSerisi: goldMap,
      bas: normalizedFrom,
      son: normalizedTo,
      simdi: nowTs,
      adimMs: _tierStepMs(tier),
      haftaSonuAtla: tier == ResolutionTier.hourly,
      simulate: simulate,
      canliKur: kur,
    );
    return portfoySerisiniBirlestirUygun(girdi);
  }

  /// In-place outlier smoothing — tek nokta V-dip / N-tepe artefaktlarını
  /// komşuların ortalamasıyla değiştirir. Gerçek trendleri (komşular arası
  /// da büyük fark) korur.
  /// Değiştirilen slot'ları `ts → ÖNCEKİ değer` olarak döndürür. Çağıran bu
  /// bilgiyle tür dağılımını aynı oranda ölçekler; aksi halde toplam düzeltilip
  /// dağılım ham kalır ve `Σ byType != total` olur.
  static Map<int, double> _smoothOutliers(Map<int, double> points) {
    final changed = <int, double>{};
    if (points.length < 3) return changed;
    final keys = points.keys.toList()..sort();
    for (int i = 1; i < keys.length - 1; i++) {
      final prev = points[keys[i - 1]]!;
      final cur = points[keys[i]]!;
      final next = points[keys[i + 1]]!;
      if (prev <= 0 || next <= 0) continue;
      final devPrev = ((cur - prev) / prev).abs();
      final devNext = ((cur - next) / next).abs();
      final prevNextGap = ((next - prev) / prev).abs();
      if (devPrev > 0.015 && devNext > 0.015 && prevNextGap < 0.01) {
        changed[keys[i]] = cur;
        points[keys[i]] = (prev + next) / 2;
      }
    }
    return changed;
  }

  /// Tier'ın bar adımı (ms).
  ///
  /// [ResolutionTierMeta.barSuresi]'ye DELEGE eder. Eskiden burada ikinci bir
  /// merdiven vardı ve yeni bir tier eklendiğinde sessizce eksik kalırdı —
  /// "iki merdiven tutmak" bu projede tekrar eden hata sınıfı.
  int _tierStepMs(ResolutionTier tier) => tier.barSuresi.inMilliseconds;

  /// Sıralı anahtar indeksi (identity-keyed).
  ///
  /// `_pastOrNull` slot × varlık kombinasyonu başına bir kez çağrılır —
  /// 1 yıllık haftalık grafikte 20 varlıkla binlerce çağrı eder. Eskiden her
  /// çağrı `map.keys.toList()..sort()` yapıyordu: O(n log n) sıralama +
  /// O(n) doğrusal tarama, hep AYNI değişmeyen map üstünde. Grafiğin
  /// "ağ beklemiyorken bile" saniyelerce takılmasının sebebi buydu.
  ///
  /// Fiyat serisi map'leri `_tierCache` içinde immutable tutulur, bu yüzden
  /// sıralı anahtar listesi map nesnesi başına bir kez üretilip
  /// önbelleğe alınabilir. `Expando` kullanıyoruz: map çöp toplandığında
  /// indeks de gider, elle invalidasyon gerekmez.
  static final Expando<List<int>> _sortedKeysCache = Expando<List<int>>();

  static List<int> _sortedKeys(Map<int, double> map) {
    final cached = _sortedKeysCache[map];
    if (cached != null) return cached;
    final keys = map.keys.toList()..sort();
    _sortedKeysCache[map] = keys;
    return keys;
  }

  /// [keys] içinde `<= targetTs` olan EN BÜYÜK indeksi bulur; yoksa -1.
  /// Doğrusal tarama yerine ikili arama — O(log n).
  @visibleForTesting
  static int floorIndexForTest(List<int> keys, int targetTs) =>
      _floorIndex(keys, targetTs);

  static int _floorIndex(List<int> keys, int targetTs) {
    int lo = 0, hi = keys.length - 1, best = -1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (keys[mid] <= targetTs) {
        best = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return best;
  }

  static double? _pastOrNull(Map<int, double> map, int targetTs) {
    if (map.isEmpty) return null;
    final exact = map[targetTs];
    if (exact != null) return exact;
    final keys = _sortedKeys(map);
    final idx = _floorIndex(keys, targetTs);
    return idx < 0 ? null : map[keys[idx]];
  }

  /// pastOrNull null döndüyse "en yakın ileri nokta" ile fallback. Böylece
  /// eski tarihlere sabit 40.0 kur atamak yerine serinin en yakın gerçek
  /// değerini kullanırız → grafik ani sıçrama üretmez.
  static double? _closestOrNull(Map<int, double> map, int targetTs) {
    final past = _pastOrNull(map, targetTs);
    if (past != null) return past;
    if (map.isEmpty) return null;
    return map[_sortedKeys(map).first];
  }

  /// Bir kısmi tier'ın cache'ini temizle (invalidate). Debug için.
  void clearTierCache() {
    _tierCache.clear();
  }

  /// [sym]'nin bütün önbellek girişlerini unutur: seri (`SEMBOL_range…`),
  /// boş yanıt hatırası ve çözünürlük katmanı (`tier::SEMBOL`).
  ///
  /// Neden (2026-10-01 emülatör testi): mevduat serisi ağdan değil
  /// sözleşmenin dönemlerinden üretilir. Yeni dönem eklenince (yenileme,
  /// oran değişikliği) eski seri 15 dk TTL boyunca önbellekte kalıyordu:
  /// grafik eski düz çizgide duruyor, güncel birim değer yeni dönemden
  /// geldiği için geriye dönük faiz 1H/1A/BUGÜN'de "bugünkü kazanç" diye
  /// görünüyordu (+%2,89, vade 7 ay önce dolmuşken).
  void sembolUnut(String sym) {
    bool seri(String k) => k.startsWith('${sym}_');
    for (final k in _cache.keys.where(seri).toList()) {
      _cache.remove(k);
      _cacheAt.remove(k);
    }
    _bosYanitAt.removeWhere((k, _) => seri(k));
    bool katman(String k) => k.endsWith('::$sym');
    _tierCache.removeWhere((k, _) => katman(k));
    _tierCacheAt.removeWhere((k, _) => katman(k));
  }

  // ── Tek varlık geçmişi (karşılaştırma altyapısı) ──────────────────────────
  //
  // Buradan aşağısı PORTFÖYDEN BAĞIMSIZDIR: kullanıcının sahip olmadığı bir
  // varlığın geçmişini de çeker. "THYAO alsaydım ne olurdu?" sorusunu
  // yanıtlayan karşılaştırma ekranının veri katmanı.
  //
  // `getPortfolioHistory` ile arasındaki fark özet olarak:
  //   portföy  → miktar × fiyat, lot geçmişi, TL toplam
  //   buradaki → yalnızca FİYAT serisi, miktar kavramı yok
  //
  // Bu ayrım bilinçli: karşılaştırmada "ne kadarım vardı" sorusu anlamsızdır
  // (kullanıcı o varlığa hiç sahip olmamış olabilir), sorulan şey saf getiri.

  /// Tek bir sembolün TRY cinsinden fiyat serisini döner.
  ///
  /// Dönen map: `{ UNIX_MILLIS: TRY_FIYAT }` — boş map "veri yok" demektir
  /// (ağ hatası ya da tanınmayan sembol); çağıran taraf bunu grafik çizmeme
  /// kararına çevirmelidir.
  ///
  /// **Para birimi:** USD kote semboller (ör. `AAPL`) o günün USD/TRY kuruyla
  /// çevrilir — sabit bugünkü kur değil. Aksi halde geçmiş getiri, kurdaki
  /// hareketi hisseye mal ederdi.
  ///
  /// **Altın:** `ALTIN_*` sembolleri XAU/USD serisinden 22 ayar gram TRY'ye
  /// çevrilir ve ürün ağırlığıyla (çeyrek, yarım...) ölçeklenir.
  ///
  /// **[cozunurluk]** verilirse katman ([tierForPeriod]) yerine o kullanılır;
  /// range dönemden gelmeye devam eder (önbellek anahtarı interval'i de
  /// taşır, iki çekim birbirini ezmez). Tek çağıranı kıyas kartı
  /// (`KiyasYukleyici`, 2026-10-01): 6A ve üstünde varsayılan katman
  /// HAFTALIKTIR ve haftalık kova haftanın KAPANIŞINI pazartesi damgasıyla
  /// taşır — çarşamba günkü bir alım o haftanın cuma fiyatıyla eşlenirdi
  /// (ileriye bakan fiyat). Akış gününe fiyat bağlayan hesap günlük ister.
  Future<Map<int, double>> getSymbolHistory(
    String symbol, {
    required int periodDays,
    ResolutionTier? cozunurluk,
  }) async {
    final sym = symbol.trim().toUpperCase();
    if (sym.isEmpty) return {};

    final tier = cozunurluk ?? tierForPeriod(periodDays);
    final darRange = rangeForPeriod(periodDays);
    // Aynı katmanın geniş penceresinden kırp ([kaynakDonemGunu]); kırpılmış
    // seri dar isteğin kapsadığı pencerenin içindeyse ([darPencereyiKapsar])
    // ikisi birebir aynıdır, dar istek atılmaz. Değilse (hafta sonu, uzun
    // tatil, boş yanıt) dar istek eskisi gibi atılır. Çözünürlük açıkça
    // verildiyse (kıyas kartı, sinyal serisi) yalnız dar yol.
    if (cozunurluk == null) {
      final genisRange = rangeForPeriod(kaynakDonemGunu(sym, periodDays));
      if (genisRange != darRange) {
        // Geniş deneme kendi tazelik kaydıyla: dar isteğe düşülürse onun
        // bayatlığı/eksiği ekrana yansımasın (bkz. [eldekiSeriyle]).
        final (kirpilmis, kayit) = await _altKayitla(
            () => _sembolSerisi(sym, periodDays, tier, genisRange));
        if (!(kayit?.eksik ?? false) &&
            darPencereyiKapsar(kirpilmis,
                darRange: darRange,
                simdi: pencereSaati(),
                haftalik: tier == ResolutionTier.weekly)) {
          if (kayit != null) _ustKayit()?.ekle(kayit);
          return kirpilmis;
        }
      }
    }
    return _sembolSerisi(sym, periodDays, tier, darRange);
  }

  /// [getSymbolHistory]'nin gövdesi: [range] penceresinden çekip çevirir ve
  /// [periodDays]'e kırpar.
  Future<Map<int, double>> _sembolSerisi(
      String sym, int periodDays, ResolutionTier tier, String range) async {
    // Interval'i KATMAN belirler, range değil. Eskiden interval
    // `PriceService._intervalFor(range)`'dan türüyordu ve katmanla
    // çelişebiliyordu: `days<=2` beş dakikalık bucket isterken ağdan saatlik
    // veri geliyordu. Tek karar noktası olsun diye interval açıkça geçilir.
    Future<Map<int, double>> series(String s) async =>
        _normalized(await _fetchSafe(s, range, tier.yahooInterval), tier);

    // Altın: spot (`XAUTRY=X`) → yoksa vadeli (`GC=F` × `USDTRY=X`) →
    // 22 ayar gram → ürün ağırlığı. Merdiven `altinGramSerisi`'nde: bu yol da
    // yalnızca vadeliyi tanıyordu, yani takip listesi ile portföy grafiği
    // aynı altını iki ayrı ölçekte gösterebiliyordu.
    if (sym.startsWith('ALTIN_')) {
      final results = await Future.wait([
        series(FiyatKaynagi.xauTry),
        series(FiyatKaynagi.xauUsd),
        series(FiyatKaynagi.usdTry).then((m) => kurSerisiniHizala(m, canliKur())),
      ]);
      final weight = PriceService.goldWeightFactor(sym);
      final sonuc = altinGramSerisi(
        xauTry: results[0],
        xauUsd: results[1],
        usdTry: results[2],
        kurBul: (kur, ts) => _closestOrNull(kur, ts),
      );
      debugSonAltinKaynagi = sonuc.kaynak;
      // Seri, portföy yollarındaki gibi CANLI kotasyonun ölçeğine oturur.
      // Oturmasaydı takip listesindeki gram altın ile portföydeki gram altın
      // birkaç lira farklı görünürdü — aynı üründe iki fiyat.
      // Ek ağ maliyeti yok: canlı değer bu oturumda zaten ölçülmüş olan
      // kotasyondur (`PriceService.sonBilinenFiyat`).
      final sonGramTs = sonuc.seri.isEmpty
          ? null
          : sonuc.seri.keys.reduce((a, b) => a > b ? a : b);
      final canliBirim = PriceService.instance.sonBilinenFiyat(sym);
      final kal = (sonGramTs == null || canliBirim == null)
          ? 1.0
          : altinKalibrasyonu(
              seriSonBirimTRY: sonuc.seri[sonGramTs]! * weight,
              canliBirimTRY: canliBirim,
            );
      final out = <int, double>{
        for (final e in sonuc.seri.entries) e.key: e.value * weight * kal,
      };
      // Kırpma ÇEVRİMDEN SONRA yapılır: önce kırpsaydık USD/TRY serisinde
      // eşleşecek komşu nokta kalmayabilir ve `_closestOrNull` kenardaki
      // noktaları düşürürdü.
      return clipToPeriod(out, periodDays);
    }

    // TRY kote olanlar (BIST `.IS`, TEFAS fonları, `*TRY=X` pariteleri)
    // doğrudan döner; kalanlar USD kabul edilip çevrilir.
    if (_isTryQuoted(sym)) {
      final raw = await series(sym);
      if (raw.isEmpty) return {};
      return clipToPeriod(raw, periodDays);
    }

    // USD kote sembolün serisi ile kur serisi PARALEL çekilir: kur,
    // sembolün cevabına bağlı değil. Eskiden ardışıktı ve emtia/ons
    // grafiği iki ağ turu bekliyordu. Sembol boş dönerse kur çekimi boşa
    // gider ama ucuzdur — `USDTRY=X` neredeyse her ekranda zaten
    // önbellekte ya da uçuşta (tekilleştirilir).
    final ikili = await Future.wait([
      series(sym),
      series(FiyatKaynagi.usdTry),
    ]);
    final raw = ikili[0];
    if (raw.isEmpty) return {};
    final usd = kurSerisiniHizala(ikili[1], canliKur());
    if (usd.isEmpty) return {};
    final out = <int, double>{};
    for (final e in raw.entries) {
      final rate = _closestOrNull(usd, e.key);
      if (rate == null) continue;
      out[e.key] = e.value * rate;
    }
    return clipToPeriod(out, periodDays);
  }

  /// [getSymbolHistory] eski seri + taze çekim tazeliği (bkz. [tazelikle]).
  /// `bayatZaman` doluysa ağ düştü ve seri son iyi kopyadan geldi.
  Future<({Map<int, double> seri, DateTime? bayatZaman})>
      getSymbolHistoryTazelikli(String symbol, {required int periodDays}) async {
    final r = await tazelikle(
        () => getSymbolHistory(symbol, periodDays: periodDays));
    return (seri: r.sonuc, bayatZaman: r.sonuc.isEmpty ? null : r.bayatZaman);
  }

  /// [getSymbolHistory]'nin ağa çıkmayan, eldeki son iyi serilerden kurulan
  /// hâli (bkz. [eldekiSeriyle]). Yoksa, eskiyse ya da iki noktadan kısaysa
  /// `null`.
  Future<({Map<int, double> seri, DateTime zaman})?> getSymbolHistoryEldeki(
      String symbol, {required int periodDays}) async {
    final r = await eldekiSeriyle(
        () => getSymbolHistory(symbol, periodDays: periodDays));
    if (r == null || r.sonuc.length < 2) return null;
    return (seri: r.sonuc, zaman: r.zaman);
  }

  /// Dönemin serisinin hangi PENCEREDEN kırpılabileceği (gün) — Ar-Ge
  /// 2026-10-24 §3, rapor §2 YAP: "7 dönem için 7 yerine 4 istek".
  ///
  /// Varlık sayfası yedi dönemi aynı anda ister ve aynı katmandaki dönemler
  /// aynı veriyi farklı pencerelerle tekrar çekiyordu: 1A (`1mo|1d`) 3A'nın
  /// (`3mo|1d`) içinde; 6A ve 1Y (`6mo|1wk`, `1y|1wk`) 5Y'nin (`5y|1wk`)
  /// içinde. Katman (interval) DEĞİŞMEZ, yalnız range genişler. Paralel
  /// çağrı kararı (2026-09-28) korunur. Varlık detayı haftalıkta zaten `5y`
  /// kullandığı için önbellek iki ekran arasında paylaşılır.
  ///
  /// ## Nokta eşitliği şartı (`donem_kovasi_esitlik_test`)
  /// Rapor: "kırpılmış seri bugünkü ayrı istekle birebir aynı olmalı (ilk mum
  /// hizası dahil); eşit değilse o dönem ayrı istekte kalsın." Kırpma son
  /// VERİ noktasına çapalanır, dar istek ise `simdi`'den takvimle geri sayar
  /// (Yahoo ilk mumu kısmi verip `period1`'e damgalar — ölçüm 2026-09-03:
  /// `6mo|1wk` 28, `1y|1wk` 54 nokta, yalnız bu modelle tutuyor). İkisi
  /// çoğu gün aynı pencereyi verir, ama son nokta `simdi`'den gerideyse
  /// (hafta sonu, tatil) ya da ay kısaysa (Mart'ta `1mo` = 28 gün) dar
  /// istek pencerenin ilk bir-iki mumunu GETİRMEZ. Bu yüzden geniş seri
  /// koşulsuz kullanılmaz: [darPencereyiKapsar] kırpılmış serinin ilk
  /// noktası dar isteğin başlangıcından sonra mı diye bakar; öyleyse dar
  /// isteğin mumları geniş serinin aynı mumlarıdır (birebir), değilse dar
  /// istek ayrıca atılır. Hafta içi 7 dönem 4 istekle gelir; hafta sonu
  /// 1A ve 1Y çoğunlukla kendi isteğine düşer (5-6 istek).
  ///
  /// ## Hiç birleştirilmeyenler (eşitlik kurulamıyor)
  ///   · Kripto: Binance `startTime`'dan SONRAKİ ilk tam mumu verir, kısmi
  ///     mum yok; sunucu `1y`'yi 366 gün sayar. Dar pencere başı geniş
  ///     serinin kesiminden bağımsız kayar.
  ///   · Altın (`ALTIN_*`): spot/vadeli seçimi pencerenin SÜRESİNE bakar
  ///     ([altinGramSerisi], %80 kapsam); 5 yıllık pencerede spot yetersiz
  ///     kalıp vadeliye düşerse 6A başka bir kaynaktan çizilirdi.
  ///   · Eurobond: sunucu serisinin geniş penceredeki sınırı ölçülmedi.
  ///   · Mevduat: seri sözleşmeden, pencere BAŞINDAN adım adım üretilir;
  ///     haftalık adımın günü pencereyle kayar, değerler eşleşmez.
  /// TEFAS ağ katmanında zaten aynı kovadan (`tefasGecmisKovasi`) aynı ham
  /// yanıtı paylaşıyor; burada da eşit.
  @visibleForTesting
  static int kaynakDonemGunu(String sym, int periodDays) {
    final s = sym.trim().toUpperCase();
    if (s.startsWith('ALTIN_') ||
        FiyatKaynagi.kriptoMu(s) ||
        FiyatKaynagi.eurobondMu(s) ||
        s.startsWith(mevduatOneki)) {
      return periodDays;
    }
    switch (tierForPeriod(periodDays)) {
      case ResolutionTier.daily:
        return rangeForPeriod(periodDays) == '1mo' ? 90 : periodDays;
      case ResolutionTier.weekly:
        return 1825;
      default:
        return periodDays;
    }
  }

  /// Geniş pencereden kırpılmış seri, dar isteğin ([darRange]) vereceği
  /// seriyle birebir aynı mı?
  ///
  /// Sağlayıcı pencereyle ÖRTÜŞEN her barı verir (ölçülen model: dar
  /// pencerenin ilk haftalık mumu kısmi, `period1`'e damgalı). Bu yüzden:
  ///   · günlükte kırpılmış serinin ilk GÜNÜ dar pencerenin başlangıç
  ///     gününden önce değilse kesimdeki her gün dar pencerede de var,
  ///   · haftalıkta ([haftalik]) ilk nokta haftanın PAZARTESİSİDİR; dar
  ///     pencerenin başı o haftanın içine düşse de dar istek o haftayı kısmi
  ///     ilk mum olarak verir, kapanışı haftanın kapanışıdır (aynı sayı).
  ///     Koşul: o haftanın cuması dar pencerenin başlangıç gününden önce
  ///     değil (cumartesi/pazar başlayan dar pencerede o hafta YOKTUR — 1Y
  ///     pazar günü).
  /// İki seri aynı son noktaya çapalı. Koşul sağlanmazsa ya da seri iki
  /// noktadan kısaysa `false` → dar istek.
  @visibleForTesting
  static bool darPencereyiKapsar(Map<int, double> kirpilmis,
      {required String darRange,
      required DateTime simdi,
      bool haftalik = false}) {
    if (kirpilmis.length < 2) return false;
    final bas = darPencereBasi(darRange, simdi);
    if (bas == null) return false;
    final ilk = DateTime.fromMillisecondsSinceEpoch(
        kirpilmis.keys.reduce((a, b) => a < b ? a : b));
    final ilkGun = DateTime(ilk.year, ilk.month, ilk.day + (haftalik ? 4 : 0));
    return !ilkGun.isBefore(dayKey(bas));
  }

  /// Dar isteğin başlangıcı — TEMKİNLİ (en geç olası) tahmin: takvimle
  /// geri sayım ile sabit gün sayımının GEÇ olanı. Sağlayıcı pencereyi
  /// hangisiyle sayarsa saysın gerçek başlangıç bundan geç olamaz; tahmin
  /// yanılırsa sonuç yalnız gereksiz bir dar istektir, yanlış sayı değil.
  @visibleForTesting
  static DateTime? darPencereBasi(String range, DateTime simdi) {
    final (ay, gun) = switch (range) {
      '1mo' => (1, 30),
      '3mo' => (3, 91),
      '6mo' => (6, 181),
      '1y' => (12, 365),
      _ => (0, 0),
    };
    if (ay == 0) return null;
    final hedef = DateTime(simdi.year, simdi.month - ay, 1);
    final sonGun = DateTime(hedef.year, hedef.month + 1, 0).day;
    final takvim = DateTime(hedef.year, hedef.month,
        simdi.day > sonGun ? sonGun : simdi.day, simdi.hour, simdi.minute,
        simdi.second);
    final sabit = simdi.subtract(Duration(days: gun));
    return takvim.isAfter(sabit) ? takvim : sabit;
  }

  /// Sembol TRY cinsinden mi kote?
  ///
  /// BIST sembolleri `.IS` ile biter, TEFAS fonları `TEFAS:` önekli, TRY
  /// pariteleri `TRY=X` ile biter, kripto `KRIPTO:` önekli (sunucu TL
  /// verir). Kalan her şey (ABD hisseleri, emtia) USD kabul edilir —
  /// Yahoo'nun varsayılanı budur.
  static bool _isTryQuoted(String sym) => FiyatKaynagi.cevrimsiz(sym);

  /// Periyoda uygun Yahoo range.
  ///
  /// **Merdiven eksiksiz olmak ZORUNDA.** Eskiden `'1d'` ve `'6mo'` hiç
  /// üretilmiyordu; `days<=7` doğrudan `'5d'`e, `days<=365` doğrudan `'1y'`e
  /// düşüyordu. Sonuç ölçülmüş iki hataydı:
  ///   · "GÜNLÜK" (1 gün) beş günlük değişimi gösteriyordu,
  ///   · "6A" (180 gün) ile "1Y" (365 gün) aynı range'e düştüğü için —
  ///     önbellek anahtarı da `'${sym}_$range'` olduğundan — BİREBİR aynı
  ///     seriyi döndürüyordu. İki sekme arasında hiçbir rakam değişmiyordu.
  ///
  /// Yahoo'da `7d` diye bir range yok; 1 haftalık dönem `'1mo'` çekip
  /// [clipToPeriod] ile kırpılarak elde edilir. Range'in dönemden GENİŞ
  /// olması sorun değil, DAR olması veri kaybıdır.
  @visibleForTesting
  static String rangeForPeriod(int days) {
    if (days <= 1) return '1d';
    if (days <= 5) return '5d';
    if (days <= 30) return '1mo';
    if (days <= 90) return '3mo';
    if (days <= 180) return '6mo';
    if (days <= 365) return '1y';
    return '5y';
  }

  /// Periyoda uygun çözünürlük katmanı.
  ///
  /// Katman, [rangeForPeriod]'un seçtiği range'in Yahoo'dan GERÇEKTE hangi
  /// interval'le geldiğiyle uyumlu olmalı (`PriceService._intervalFor`).
  /// Eskiden `days<=2` beş dakikalık bucket'a çekiyordu ama range `'5d'`
  /// olduğu için gelen veri saatlikti — bucket'lama boşa çalışıyordu.
  ///
  /// **Karar [ResolutionTierMeta.pickForSpan]'e devredildi.** Burada ayrı bir
  /// merdiven duruyordu ve performans ekranının kullandığıyla ayrışmıştı:
  /// 6A ve 1Y'de performans ekranı HAFTALIK çizerken takip listesi GÜNLÜK
  /// çiziyordu. Aynı portföyün aynı dönemi iki ekranda iki farklı sıklıkta
  /// görünüyordu (kullanıcı bulgusu: "tüm zaman aralıklarında performans
  /// ekranındaki sıklıklarda gösterilmeli"). İki merdiven tutmak bu projede
  /// tekrar eden hata sınıfı; tek kaynağa indirildi.
  ///
  /// `pickForSpan` hedefi ~30-300 nokta: 1Y'de günlük 365 nokta fazla
  /// yoğun, haftalık 52 nokta doğru ölçek. 6A haftalıkta 26 noktaya iner —
  /// hedefin biraz altında ama iki ekranın AYNI şeyi göstermesi bundan daha
  /// önemli; ayrıca zoom yapıldığında viewport daralınca `pickForSpan`
  /// otomatik olarak daha ince katmana geçer.
  @visibleForTesting
  static ResolutionTier tierForPeriod(int days) =>
      ResolutionTierMeta.pickForSpan(days.toDouble());

  /// Seriyi seçili döneme kırpar.
  ///
  /// **Neden gerekli:** range her zaman dönemden geniştir (Yahoo yalnızca
  /// belirli range'leri kabul eder). Kırpılmazsa etiket ile veri ayrışır —
  /// "GÜNLÜK" yazıp beş günü, "1H" yazıp bir ayı gösterirdik. Dönem başı
  /// yüzdesi serinin İLK noktasından hesaplandığı için bu, çağıran her
  /// yüzeyde doğrudan yanlış bir rakam demekti.
  ///
  /// **`days == 1` TAKVİM GÜNÜ, diğerleri kayan penceredir.** Ayrım aşağıda
  /// gerekçelendirildi; kısacası "bugün ne oldu" sorusunun tabanı bugünün
  /// açılışıdır, 24 saat öncesi değil.
  ///
  /// **Pencere `now`'a değil SON VERİ NOKTASINA çapalanır.** Borsa hafta
  /// sonu ve tatilde kapalıdır; `now`'dan geriye saymak Pazar günü "GÜNLÜK"
  /// seçildiğinde Cuma seansının tamamını pencerenin dışında bırakır ve
  /// grafik boşalırdı.
  ///
  /// Kırpma yine de iki noktanın altına düşürüyorsa **son iki nokta** döner,
  /// ham serinin tamamı değil: günde tek fiyat açıklayan TEFAS fonlarında
  /// pencereye tek fiyat düşer ve `normalizeSeries` iki noktanın altında
  /// `null` verip varlığı grafikten sessizce siler. Ham seriye dönmek ise
  /// "GÜNLÜK" etiketiyle bir aylık değişim göstermek olurdu — kaçındığımız
  /// hatanın tam kendisi.
  @visibleForTesting
  static Map<int, double> clipToPeriod(Map<int, double> series, int days) {
    if (series.length < 2) return series;

    final keys = series.keys.toList()..sort();

    // **"GÜNLÜK" bir TAKVİM GÜNÜDÜR, kayan 24 saat değil.**
    //
    // Kayan pencere döviz gibi 7/24 işlem gören sembollerde dünün öğleden
    // sonrasını da içine alıyordu: eksen "15:37 · 21:18 · 02:59 · 08:41"
    // okunuyor ve dönem başı %0 referansı DÜNE düşüyordu. Kullanıcının
    // sorduğu soru "bugün ne oldu"; cevabın tabanı da bugünün açılışı olmalı.
    //
    // Bu, uygulamanın geri kalanının zaten kullandığı tanım:
    // `getPortfolioHistoryHourlyBreakdown` gün içi grid'ini bugünün
    // 00:00'ından kurar ve `DailySummary` gece yarısını geçen bir önbelleği
    // koşulsuz düşürür — tam da "bugünkü değişim aslında dünden bugüne farkı
    // gösterir" durumuna düşmemek için. Takip listesi bu konvansiyonun
    // dışında kalmıştı.
    //
    // Çapa `now` değil SON NOKTANIN GÜNÜ: borsa hafta sonu ve tatilde
    // kapalıdır, `now`'dan saymak Pazar günü boş bir grafik verirdi. Son
    // noktanın günü işlem gününde zaten bugündür (00:00 → şimdi); kapalı
    // günlerde son seansın tamamını gösterir.
    final int cutoff;
    if (days <= 1) {
      final sonGun = DateTime.fromMillisecondsSinceEpoch(keys.last);
      cutoff =
          dayKey(sonGun).millisecondsSinceEpoch;
    } else {
      cutoff = keys.last - Duration(days: days).inMilliseconds;
    }

    final out = <int, double>{
      for (final e in series.entries)
        if (e.key >= cutoff) e.key: e.value,
    };
    if (out.length >= 2) return out;

    final son = keys.sublist(keys.length - 2);
    return {for (final k in son) k: series[k]!};
  }

  /// Ham noktaları tier'a göre bucket'lara indirger.
  static Map<int, double> _normalized(
      List<(int, double)> pts, ResolutionTier tier) {
    final out = <int, double>{};
    for (final p in pts) {
      // Aynı bucket'a düşen sonraki nokta öncekini ezer → bucket'ın
      // KAPANIŞ değeri kalır. Grafiklerde beklenen davranış budur.
      out[tier.normalizeTs(p.$1)] = p.$2;
    }
    return out;
  }

  /// Önbellekli, hata yutan tek sembol çekimi.
  ///
  /// Anahtara interval de girer: aynı range farklı çözünürlükle istenebilir
  /// ve iki çekim birbirini ezmemelidir.
  Future<List<(int, double)>> _fetchSafe(
          String sym, String range, String interval) =>
      seriCek(sym, range, interval: interval);

  /// Bu sürenin üstündeki çekimler analytics'e düşer.
  static const _yavasCekimEsigi = Duration(seconds: 3);

  /// Çekim süresi teşhisi.
  ///
  /// Altın grafiğinin gecikmesi 2026-09-13'te yapısal olarak düzeltildi (iki
  /// istek paralel, timeout, boş seri "veri yok") ama gerçek ağda hiç
  /// ölçülmedi — test ortamında ağ yok, emülatörde oturum yok. Bu kayıt o
  /// boşluğu kapatır: debug'da her sembolün süresi konsola yazılır; eşiği
  /// aşanlar ve zaman aşımları Firebase'e `slow_history_fetch` olarak gider.
  ///
  /// Neden hepsi değil: bir grafik açılışı 2-3 sembol çeker; hepsini
  /// loglamak olay hacmini boşuna şişirirdi. Soru "hâlâ yavaş mı, hangi
  /// sembolde" — yalnızca yavaşlar cevaplar.
  void _cekimSuresiniKaydet(String sym, int ms, int nokta,
      {required bool timedOut}) {
    if (kDebugMode) {
      debugPrint('seriCek($sym) ${ms}ms, $nokta nokta'
          '${timedOut ? ' — ZAMAN AŞIMI' : ''}');
    }
    if (!timedOut && ms < _yavasCekimEsigi.inMilliseconds) return;
    unawaited(AnalyticsService.instance.logSlowHistoryFetch(
      symbol: sym,
      ms: ms,
      points: nokta,
      timedOut: timedOut,
    ));
  }
}

/// Bir serinin dönem başına göre normalize edilmiş getirisi.
///
/// Karşılaştırmanın temel taşı: farklı fiyat ölçeklerindeki varlıklar
/// (₺12 bir hisse ile ₺4.800 bir altın) ancak yüzde cinsinden aynı
/// grafikte anlamlı görünür.
typedef NormalizedSeries = ({
  /// `{ UNIX_MILLIS: YUZDE_DEGISIM }` — dönem başı `0.0`.
  Map<int, double> points,

  /// Dönem boyunca toplam getiri yüzdesi (son nokta).
  double totalReturnPct,

  /// Dönemdeki ilk ve son ham fiyat — "₺X → ₺Y" göstermek için.
  double firstPrice,
  double lastPrice,
});

/// Ham fiyat serisini dönem başı `%0` olacak şekilde normalize eder.
///
/// **Neden yüzde:** kullanıcının sahip OLMADIĞI bir varlık için alım fiyatı
/// yoktur; "ne kadar kazandın" sorusu tanımsızdır. Tanımlı olan tek şey
/// dönem boyunca fiyatın yüzde kaç değiştiğidir. Bu yüzden karşılaştırma
/// her zaman dönem başını sıfır kabul eder.
///
/// İlk fiyat sıfır veya negatifse (bozuk veri) `null` döner — sıfıra bölme
/// sonsuz yüzde üretir ve grafiği okunamaz hale getirirdi.
NormalizedSeries? normalizeSeries(Map<int, double> raw) {
  if (raw.length < 2) return null;
  final keys = raw.keys.toList()..sort();
  final first = raw[keys.first]!;
  if (first <= 0) return null;

  final points = <int, double>{};
  for (final k in keys) {
    points[k] = (raw[k]! - first) / first * 100.0;
  }
  final last = raw[keys.last]!;
  return (
    points: points,
    totalReturnPct: (last - first) / first * 100.0,
    firstPrice: first,
    lastPrice: last,
  );
}

/// TEFAS'ın günlük NAV'ının gün içi grafikte çizileceği VARSAYILAN saat
/// (yerel) — sunucu gözlemi yoksa.
///
/// TEFAS yanıtı NAV'ın TARİHİNİ taşır, yayımlandığı ANI değil. 2026-09-14'e
/// kadar tek çapa buydu: piyasa açılışı (10:00), günden güne değişmeyen bir
/// an; yaklaşık ama KARARLI. Kararlılık burada doğruluktan daha çok iş
/// görüyor: kayan bir basamak kullanıcıya olmayan bir olay anlatır.
///
/// Artık asıl çapa sunucunun GÖZLEMİ (`fonBasamakAni`, `tefas_nav_gozlem`,
/// 0063): NAV tarihinin sunucuda ilk görüldüğü an. Bu sabit yalnızca gözlem
/// olmadığında (tablo yok, hafta sonu, TEFAS o tur yanıt vermedi) devreye
/// girer. Geçmişi `TECHNICAL_DEBT.md`'de.
const int tefasNavYayinSaati = 10;

/// `TEFAS:AFT` → `AFT`. Sunucu gözlemi öneksiz kodla anahtarlı.
String tefasKodu(String ticker) {
  final t = ticker.trim().toUpperCase();
  return t.startsWith('TEFAS:') ? t.substring('TEFAS:'.length) : t;
}

/// Bir fonun gün içi basamağının çizileceği slot.
///
/// Öncelik sunucu gözleminde ([gozlem], bkz. `TefasNavGozlem`): NAV tarihi
/// çizilen gün ([dayStart]) İSE ve ilk görülme de o güne düşüyorsa basamak
/// ilk görülmenin slotuna konur — TEFAS'ın verdiği damga değil, bizim
/// ölçtüğümüz "en geç bu saatte yayımlanmıştı" anı (cron sıklığı kadar,
/// 30 dk, kaba).
///
/// Aksi hâlde [varsayilanTs] (sabit `tefasNavYayinSaati`, gün o saate
/// gelmediyse `null`). Yani gözlem yokken davranış ESKİSİYLE AYNI; gözlem
/// varken yalnızca basamağın yeri değişir, basamağın kendisi (`oncekiNav` /
/// `guncelNav`) aynı kalır.
///
/// İki koruma:
///   * Gözlem [dayStart]'tan önceye düşerse (saat dilimi/bozuk damga)
///     varsayılana dönülür — grafiğin sol ucunda uçurum açılmasın.
///   * Gözlem ŞİMDİDEN ilerideyse (cihaz saati geri) basamak henüz yok
///     (`null`) — hizalama fon için no-op kalır, imlece yapışık uçurum
///     oluşmaz (2026-09-10 dersi).
@visibleForTesting
int? fonBasamakAni({
  required DateTime dayStart,
  required int nowTs,
  required int? varsayilanTs,
  required TefasNavGozlem? gozlem,
  required int Function(int) normalizeSlot,
}) {
  if (gozlem == null) return varsayilanTs;
  bool ayniGun(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  if (!ayniGun(gozlem.navTarihi, dayStart)) return varsayilanTs;
  if (!ayniGun(gozlem.ilkGorulme, dayStart)) return varsayilanTs;
  final slot = normalizeSlot(gozlem.ilkGorulme.millisecondsSinceEpoch);
  if (slot < dayStart.millisecondsSinceEpoch) return varsayilanTs;
  if (nowTs < slot) return null;
  return slot;
}

/// Bir fonun gün içi seride kullanacağı BİRİM fiyat.
///
/// TEFAS gün içi NAV yayınlamaz — bir fonun fiyatı günde bir kez değişir.
/// Fon gün boyu `currentPrice` ile sabit çizildiğinde gün içi seride
/// değişimi SIFIR görünüyordu; oysa iki NAV arasındaki fark gerçek ve
/// kullanıcı onu görmek istiyor ("günlükte fon seçilince de değişim yok
/// gözüküyor ancak aslında var", 2026-09-10).
///
/// Kural bir BASAMAK: gün, önceki NAV ile açılır ve [basamakTs] anında
/// güncel NAV'a atlar. Ara değer UYDURULMAZ (doğrusal rampa çizmek, fonun
/// olmayan bir gün içi hareketini icat etmek olurdu).
///
/// [oncekiNav] bilinmiyorsa (seri tek noktalı, iki NAV eşit, fon elle
/// fiyatlanıyor) davranış eskisi gibi kalır: gün boyu sabit `guncelNav`.
///
/// [basamakTs] `null` ise çizilen gün henüz yayın saatine ulaşmamıştır ve
/// basamak YOKTUR — fon gün boyu `guncelNav` ile çizilir.
///
/// ## Çapa neden SABİT bir saat
/// İlk sürümde basamak, seansın ilk gerçek fiyat verisine çapalıydı. O veri
/// yalnızca hisse/altın/emtia/döviz dallarında üretiliyor; portföyde (ya da
/// tür filtresinde) fondan başka varlık yoksa çapa HİÇ oluşmuyor, fon gün
/// boyu önceki NAV'da kalıyor ve son slotu canlı toplamla ezen hizalama tek
/// noktalık dik bir uçurum bırakıyordu — üstelik "ŞİMDİ" imlecine yapışık,
/// dakikalar geçtikçe sağa kayan bir uçurum.
///
/// Sabit saat hem bu kaymayı bitirir hem de aynı fonun basamağını "Tümü" ve
/// "Fon" görünümlerinde AYNI yere koyar.
@visibleForTesting
double gunIciFonBirimFiyati({
  required double guncelNav,
  required double? oncekiNav,
  required int slotTs,
  required int? basamakTs,
}) {
  if (oncekiNav == null || oncekiNav <= 0) return guncelNav;
  if (basamakTs == null) return guncelNav;
  return slotTs < basamakTs ? oncekiNav : guncelNav;
}

/// Tek noktalık "V" artefaktlarını temizler.
///
/// Yahoo bazı sembollerde tek bir slotu eksik/geç döndürüyor; o slotta
/// pozisyon eksik hesaplanıyor ve seri aşağı inip hemen geri çıkıyor.
/// Gerçek bir fiyat hareketi değil, veri artefaktı.
///
/// Bir nokta ancak ÜÇ koşulu birden sağlarsa düzeltilir:
///   * iki komşusundan da [deviation] oranından fazla sapıyorsa,
///   * komşuları birbirine [neighborGap] oranından yakınsa (yani gerçek
///     bir trend YOKSA — trend varsa ortadaki nokta meşrudur).
///
/// Eşikler ölçeğe göre verilir: günlük seride %1,5 sapma anlamlıyken
/// 5 dakikalık bir slotta portföyün %0,3'ü bile büyük bir haraket sayılır.
///
/// Uçlar (ilk ve son) DOKUNULMAZ: komşusu olmayan bir noktanın artefakt
/// olup olmadığı bilinemez ve son nokta zaten canlı toplama sabitlenir.
@visibleForTesting
Map<int, double> smoothSpikes(
  Map<int, double> points, {
  required double deviation,
  required double neighborGap,

  /// Düzeltilen slot'ların ÖNCEKİ değerleri buraya yazılır (ts → eski değer).
  /// Çağıran bununla tür/pozisyon dağılımını aynı oranda ölçekler; aksi halde
  /// toplam düzeltilip dağılım ham kalır ve `Σ byType != total` olur.
  Map<int, double>? changed,
}) {
  final keys = points.keys.toList()..sort();
  for (int i = 1; i < keys.length - 1; i++) {
    final prev = points[keys[i - 1]]!;
    final cur = points[keys[i]]!;
    final next = points[keys[i + 1]]!;
    if (prev <= 0 || next <= 0) continue;
    final devPrev = ((cur - prev) / prev).abs();
    final devNext = ((cur - next) / next).abs();
    final prevNextGap = ((next - prev) / prev).abs();
    if (devPrev > deviation &&
        devNext > deviation &&
        prevNextGap < neighborGap) {
      changed?[keys[i]] = cur;
      points[keys[i]] = (prev + next) / 2;
    }
  }
  return points;
}

/// Bir hesap boyunca `seriCek` çağrılarının tazelik kaydı (bkz.
/// [HistoryService.eldekiSeriyle], [HistoryService.tazelikle]).
class _SeriTazelikKaydi {
  /// Kullanılan son iyi kopyalardan EN ESKİSİNİN ölçüldüğü an.
  DateTime? enEski;

  /// Eldeki-kipte bir bileşen yoktu ya da çok eskiydi.
  bool eksik = false;

  /// Taze kipte bir bileşenin çekimi boş döndü (son iyi kopya da yok).
  /// [eksik]'ten ayrı: eldeki-kip kararlarına (geniş pencere denemesi)
  /// karışmaz.
  bool bosBilesen = false;

  void bayat(DateTime? at) {
    if (at == null) return;
    final e = enEski;
    if (e == null || at.isBefore(e)) enEski = at;
  }

  void ekle(_SeriTazelikKaydi alt) {
    bayat(alt.enEski);
    eksik = eksik || alt.eksik;
    bosBilesen = bosBilesen || alt.bosBilesen;
  }
}

// ── Portföy serisi birleştirmesi (saf, isolate'e taşınabilir) ──────────────
//
// Neden ayrı (2026-11-11, ölçüldü): Performans'ta dönem değişince
// `getPortfolioHistoryBreakdownAtResolution` serileri paralel çektikten
// sonra her slot × her lot için fiyat arıyor. 40 varlık (120 lot) × 5 yıl
// günlük (1825 slot) girdide yalnız bu adım `flutter test` (JIT) altında
// 45–108 ms sürdü (8 tur, ortanca ~58 ms; çekim önbellekten dönen tam
// çağrı 84–134 ms, ilk çağrı 579 ms). AOT birkaç kat hızlı olsa da 16 ms'lik
// kare bütçesinin üstünde kalır: dönem çipinin animasyonu ve grafik geçişi
// takılıyordu. Büyük
// girdide birleştirme `Isolate.run`'a gider; küçük girdide isolate kurma
// ve harita kopyalama maliyeti kazancı aşar, aynı fonksiyon senkron koşar.
//
// Girdi yalnız düz veri taşır (Asset yok): Asset'e, fiyat kaynağına,
// altın ağırlığına ve kalibrasyona bakan kararlar çağıranda, ana iş
// parçacığında verilir. Sonuç isolate'li ve isolate'siz yolda BİREBİR
// aynıdır (`portfoy_birlestirme_isolate_test`).

/// Birleştirmenin gördüğü tek lot — Asset'in döngünün okuduğu alanları.
@immutable
class PortfoyBirlesimLotu {
  final AssetType tur;
  final String ticker;

  /// `positionKey(asset)` — ürün dökümünün anahtarı.
  final String pozisyon;

  /// Satışta eksi, alışta artı miktar.
  final double isaretliMiktar;
  final int eklenmeMs;
  final bool silinmis;

  /// Temettü / mezar taşı: miktara girmez.
  final bool miktarNotr;

  /// Ticker serisinden fiyatlanan tür mü (hisse, emtia, kripto, serili
  /// eurobond, döviz, fon). Altın ayrı dal: gram serisinden.
  final bool seriliFiyat;
  final bool usd;
  final double guncelFiyat;

  /// Altında `goldWeightFactor` ve canlı ölçek kalibrasyonu; diğerlerinde
  /// kullanılmaz. Ayrı tutulur: çarpım sırası eskisiyle aynı kalsın diye
  /// (`gram × ağırlık × kalibrasyon × miktar`; önceden çarpmak son basamağı
  /// oynatabilirdi).
  final double altinAgirligi;
  final double altinKalibrasyonu;

  const PortfoyBirlesimLotu({
    required this.tur,
    required this.ticker,
    required this.pozisyon,
    required this.isaretliMiktar,
    required this.eklenmeMs,
    required this.silinmis,
    required this.miktarNotr,
    required this.seriliFiyat,
    required this.usd,
    required this.guncelFiyat,
    required this.altinAgirligi,
    required this.altinKalibrasyonu,
  });
}

@immutable
class PortfoyBirlesimGirdisi {
  final List<PortfoyBirlesimLotu> lotlar;
  final Map<String, Map<int, double>> tickerSerileri;
  final Map<int, double> usdSerisi;
  final Map<int, double> altinGramSerisi;

  /// Tier'a normalize edilmiş ızgara başı/sonu ve "şimdi" (ms).
  final int bas;
  final int son;
  final int simdi;
  final int adimMs;

  /// Saatlik tier'da Cts/Paz slotları atlanır.
  final bool haftaSonuAtla;
  final bool simulate;

  /// `HistoryService.canliKur()` — çağıranda bir kez okunur (closure
  /// isolate'e gönderilemez; döngü boyunca değeri zaten değişmez).
  final double? canliKur;

  const PortfoyBirlesimGirdisi({
    required this.lotlar,
    required this.tickerSerileri,
    required this.usdSerisi,
    required this.altinGramSerisi,
    required this.bas,
    required this.son,
    required this.simdi,
    required this.adimMs,
    required this.haftaSonuAtla,
    required this.simulate,
    required this.canliKur,
  });

  /// İş büyüklüğü: döngünün iç adım sayısı (slot × lot).
  int get isBuyuklugu {
    if (adimMs <= 0) return 0;
    final ust = son < simdi ? son : simdi;
    if (ust < bas) return 0;
    return ((ust - bas) ~/ adimMs + 1) * lotlar.length;
  }
}

/// Bu iş büyüklüğünün (slot × lot) altında birleştirme senkron koşar.
///
/// Ölçüm (2026-11-11, `flutter test` JIT, `portfoy_birlestirme_isolate_test`):
///   · 15 varlık × 1 yıl (365 × 45 ≈ 16 bin adım): senkron 2,3–4,1 ms,
///     isolate toplam 3,2–5,3 ms → isolate burada KAYIP (kurma + kopya).
///   · 40 × 5 yıl (1826 × 120 ≈ 219 bin adım): senkron 45–108 ms, isolate
///     toplam 50–96 ms ama ana iş parçacığının senkron payı ~1–10 ms.
/// Adım başına ~0,25–0,5 µs → 30 bin adım JIT'te ~8–15 ms: kare bütçesinin
/// altında kalan girdi senkron koşar, üstü isolate'e gider. AOT'de eşiğin
/// altı daha da hızlıdır.
const int portfoyBirlesimIsolateEsigi = 30000;

/// Büyük girdide [portfoySerisiniBirlestir]'i ayrı isolate'te, küçük
/// girdide ve web'de senkron koşar. Sonuç iki yolda birebir aynıdır.
Future<PortfolioHistoryBreakdown> portfoySerisiniBirlestirUygun(
    PortfoyBirlesimGirdisi girdi) async {
  // Web'de `Isolate.run` yok (dart:isolate desteklenmez): senkron.
  if (kIsWeb || girdi.isBuyuklugu < portfoyBirlesimIsolateEsigi) {
    return portfoySerisiniBirlestir(girdi);
  }
  return portfoySerisiniBirlestirIsolateda(girdi);
}

/// [portfoySerisiniBirlestir]'i ayrı isolate'te koşar. `compute` yerli
/// platformda `Isolate.run`'dır; `dart:isolate` doğrudan içe aktarılmaz ki
/// web derlemesi kırılmasın. Top-level: gönderilen yalnız [girdi]'dir
/// (servis örneği yakalansaydı gönderilemezdi).
@visibleForTesting
Future<PortfolioHistoryBreakdown> portfoySerisiniBirlestirIsolateda(
        PortfoyBirlesimGirdisi girdi) =>
    compute(portfoySerisiniBirlestir, girdi);

/// Slot ızgarasında her lotu fiyatlayıp toplamı, tür ve pozisyon dökümünü
/// AYNI döngüde biriktirir (bkz. `getPortfolioHistoryBreakdownAtResolution`
/// sınıf notu: `total[ts] == Σ byType[t]![ts]` yapısal olarak doğrudur).
/// Saf: yalnız [girdi]'yi okur, yan etkisi yok.
PortfolioHistoryBreakdown portfoySerisiniBirlestir(
    PortfoyBirlesimGirdisi girdi) {
  final goldMap = girdi.altinGramSerisi;
  final usdMap = girdi.usdSerisi;
  final tickerMaps = girdi.tickerSerileri;
  final simulate = girdi.simulate;

  // Signed quantity per slot
  double signedQtyOnSlot(PortfoyBirlesimLotu a, int slotTs) {
    // Temettü nakit hareketidir, miktara girmez. deleteLog da mezar taşı.
    // Bu satır olmadan aşağıdaki `isSell ? -q : +q` temettüyü alım sayardı.
    if (a.miktarNotr) return 0.0;
    // Yumuşak silinmiş lot grafiğe girmez: silinen varlık "hiç olmamış"
    // sayılır. Kayıt ledger'da durur (hareket geçmişi için) ama miktarı
    // hiçbir günde sayılmaz.
    if (a.silinmis) return 0.0;
    if (simulate) return a.isaretliMiktar;
    // slotTs tier bucket başlangıcı. Bir varlığın o slot'ta olabilmesi
    // için addedDate <= slotTs olmalı — böylece slot başlangıcından SONRA
    // alınan varlık (örn. çarşamba alım vs pazartesi slot) o slot'a
    // dahil edilmez, bir sonraki bucket'a girer. Yanlış "erken katılım"
    // grafiği geçmişte yapay yükseltirdi.
    if (a.eklenmeMs > slotTs) return 0.0;
    return a.isaretliMiktar;
  }

  // Grid: from..to arası tier step'inde tüm slot'lar
  final result = <int, double>{};
  // Tür ve pozisyon dağılımı — `result` ile AYNI döngüde birikir
  // (bkz. sınıf notu). Ayrı bir geçişte hesaplanırsa toplamlar ayrışır.
  final byType = <AssetType, Map<int, double>>{};
  final byPosition = <String, Map<int, double>>{};
  final positionType = <String, AssetType>{};
  final stepMs = girdi.adimMs;
  int cursor = girdi.bas;
  while (cursor <= girdi.son) {
    // Gelecek slotları atla
    if (cursor > girdi.simdi) break;
    // Haftalık intraday'de hafta sonu atla (Cts/Paz)
    if (girdi.haftaSonuAtla) {
      final wd = DateTime.fromMillisecondsSinceEpoch(cursor).weekday;
      if (wd == DateTime.saturday || wd == DateTime.sunday) {
        cursor += stepMs;
        continue;
      }
    }

    double total = 0.0;
    bool anyCovered = false;
    // Bu slot'ta portföyde HİÇ kayıt var mıydı? (net miktar sıfır olsa
    // bile). `anyCovered`'dan farkı: o "fiyatlanabilir pozisyon bulundu"
    // der, bu "o tarihte bir portföy vardı" der.
    //
    // **Neden gerekli (kullanıcı bildirimi, 2026-09-16):** portföyün
    // tamamı satıldığında her varlık için `qty == 0` oluyor, hiçbiri
    // `anyCovered`'ı true yapmıyor ve SLOT SERİYE HİÇ GİRMİYORDU. Grafik
    // satış gününden önce bitiyor, son değerde asılı kalıyordu — ölçüldü:
    // seri 14.09'da ₺330.804'te bitmiş, satışın yapıldığı 16.09 slotu
    // yok. Kullanıcı "varlığımın 0'a indiğini görmüyorum" dedi; haklıydı,
    // düşüş çizilmiyordu çünkü o gün seride yoktu.
    bool anyLedger = false;
    // Bu slot'un tür ve pozisyon kırılımı. `total`a giren her `v` ikisine
    // de girer — tek yerden beslendikleri için toplamları ayrışamaz.
    final slotByType = <AssetType, double>{};
    final slotByPosition = <String, double>{};
    for (final a in girdi.lotlar) {
      // Defterde o tarihte kayıt var mı — miktarı sıfırlanmış olsa bile.
      // Silinmiş ve miktar-nötr (temettü/mezar taşı) satırlar sayılmaz:
      // ilki "hiç olmamış", ikincisi zaten miktar taşımıyor.
      if (!a.silinmis && !a.miktarNotr && a.eklenmeMs <= cursor) {
        anyLedger = true;
      }
      final qty = signedQtyOnSlot(a, cursor);
      if (qty == 0) continue;
      double? v;
      if (a.tur == AssetType.altin) {
        // Altın için _pastOrNull yerine _closestOrNull — cursor'dan önce
        // veri yoksa serinin en yakın gelecek noktasına düş. Böylece yeni
        // eklenmiş bir altın için düz plato + dik sıçrama olmaz.
        final gram = HistoryService._closestOrNull(goldMap, cursor);
        if (gram != null) {
          v = gram * a.altinAgirligi * a.altinKalibrasyonu * qty;
        }
      } else if (a.seriliFiyat) {
        final map = tickerMaps[a.ticker] ?? const <int, double>{};
        final price = HistoryService._closestOrNull(map, cursor);
        if (price != null) {
          double p = price;
          var kurVar = true;
          if (a.usd) {
            final usdRate =
                HistoryService._closestOrNull(usdMap, cursor) ?? girdi.canliKur;
            if (usdRate == null || usdRate <= 0) {
              kurVar = false;
            } else {
              p *= usdRate;
            }
          }
          v = kurVar ? p * qty : null;
        }
      }
      // Son çare: canlı fiyat (Yahoo serisi tamamen boşsa). Bunun yerine
      // artık nadiren buraya düşülür çünkü _closestOrNull mevcut serideki
      // herhangi bir noktayı bulur.
      if (v == null && a.guncelFiyat > 0) {
        // Sabit 40.0 kaldırıldı: USD kote varlık ancak gerçek bir kur
        // varken seed'lenir, yoksa o slotta ölçülemez sayılır.
        final kur = a.usd ? girdi.canliKur : null;
        if (!a.usd) {
          v = a.guncelFiyat * qty;
        } else if (kur != null && kur > 0) {
          v = a.guncelFiyat * kur * qty;
        }
      }
      // Bir asset için hiç fiyat yoksa (kurucu-fon YLB(0.00) gibi) O
      // ASSET'İ o slot'ta yok say — diğer varlıklar toplama girmeye devam
      // etsin. Aksi halde tek eksik varlık için tüm grafik boş kalır.
      if (v == null) continue;
      total += v;
      slotByType[a.tur] = (slotByType[a.tur] ?? 0) + v;
      // Aynı ürünün farklı lot'ları tek satırda toplanır (ekrandaki
      // pozisyon kavramıyla aynı), ama SAHİP ayrımı korunur: `positionKey`
      // sahip taşımadığı için burada ortakların aynı hissesi tek satıra
      // düşer — bu kart zaten sekme başına ayrı çizilir, sekme içinde
      // birleşmeleri doğrudur.
      final pk = a.pozisyon;
      slotByPosition[pk] = (slotByPosition[pk] ?? 0) + v;
      positionType[pk] = a.tur;
      anyCovered = true;
    }
    // `anyLedger` tek başına da yeter: o tarihte portföy VARDI ve net
    // değeri sıfırdı. Sıfır bir ölçümdür, ölçüm yokluğu değil — grafik
    // düşüşü çizebilmeli.
    if (anyCovered || anyLedger) {
      // Negatif toplam kırpılırsa dağılım da AYNI ORANDA kırpılmalı;
      // aksi halde `Σ byType != total` olur ve tür dökümü üst kartı
      // tutmaz. Pratikte buraya nadiren düşülür (satış lot'ları alımı
      // aşarsa), ama değişmez koşulsuz korunmalı.
      if (total < 0) {
        total = 0;
        slotByType.clear();
        slotByPosition.clear();
      }
      result[cursor] = total;
      for (final e in slotByType.entries) {
        (byType[e.key] ??= <int, double>{})[cursor] = e.value;
      }
      for (final e in slotByPosition.entries) {
        (byPosition[e.key] ??= <int, double>{})[cursor] = e.value;
      }
    }
    cursor += stepMs;
  }

  // Outlier smoothing: tek nokta V-dip artefaktları (Yahoo veri gecikmesi
  // veya eksik slot) yumuşat. Komşu iki nokta birbirine yakınken ortadaki
  // >%1.5 sapıyorsa yerine ortalama koy.
  //
  // Düzeltilen slot'lar geri bildirilir: smoothing YALNIZCA `result`u
  // değiştirir, dağılıma dokunmazsa `Σ byType != total` olur ve tür dökümü
  // üst kartı tutmaz. Aşağıda dağılım aynı oranda ölçeklenir.
  final smoothed = HistoryService._smoothOutliers(result);
  for (final ts in smoothed.keys) {
    final before = smoothed[ts]!;
    final after = result[ts]!;
    // Sıfırdan ölçeklenemez; o slot'ta dağılım zaten anlamsızdır.
    if (before <= 0) continue;
    final factor = after / before;
    for (final series in byType.values) {
      final v = series[ts];
      if (v != null) series[ts] = v * factor;
    }
    for (final series in byPosition.values) {
      final v = series[ts];
      if (v != null) series[ts] = v * factor;
    }
  }

  return PortfolioHistoryBreakdown(
    total: result,
    byType: byType,
    byPosition: byPosition,
    positionType: positionType,
  );
}
