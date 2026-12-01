import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart'
    show Color, GlobalKey, NavigatorState, RouteSettings, VoidCallback;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/asset.dart';
import '../models/position.dart' show pozisyonGorunumu;
import '../models/technical_signal.dart';
import '../providers/auth_provider.dart';
import '../providers/portfolio_provider.dart';
import '../providers/seviye_alarmi_provider.dart'
    show cizimAlarmlariProvider, yatayAlarmBaglariProvider;
import '../providers/watchlist_provider.dart' show watchlistProvider;
import '../screens/main_navigation_screen.dart' show MainNavigationScreen;
import '../screens/partnership_requests_screen.dart';
import '../screens/portfolio_performance_screen.dart';
import 'portfoy_yorumu_service.dart' show YorumTuru;
import '../screens/asset_detail_screen.dart';
import '../screens/hafta_ozeti_screen.dart';
import '../screens/tam_ekran_grafik_screen.dart' show TamEkranGrafikEkrani;
import 'remote_config_service.dart';
import '../screens/asset_not_found_screen.dart';
import '../screens/varlik_sayfasi.dart' show showVarlikSayfasi;
import '../models/varlik_kimligi.dart';
import 'symbol_search_service.dart' show SymbolHit;
import '../theme/sandik.dart' show adaptiveRoute, Sandik;
import '../config/pref_keys.dart';
// `alarmSembolu`: alarm kurarken kullanılan sembol kuralı. Bildirimi
// varlığa geri eşlemek için AYNI fonksiyon kullanılmalı.
import '../widgets/alarm_kur_sheet.dart' show alarmSembolu;
import '../widgets/dividend_dialog.dart' show showDividendDialog;
import 'analytics_service.dart';
import 'cizim_alarmi.dart' show cizgiGrafigi, yatayAlarmCizimi;
import 'crash_reporter.dart';
import 'fiyat_kaynagi.dart';
import 'temettu_gecmisi.dart';
import 'kilit_kapisi.dart';
import 'remote_push_service.dart';
import 'retention_tracker.dart';
import 'period_summary_service.dart' show SummaryPeriod;

// Anahtarlar preferences_provider ile AYNI kaynaktan (PrefKeys) — ikisi
// ayrışırsa Ayarlar'daki toggle bildirim yolunu etkilemez olurdu.
const _kSignalNotificationsKey = PrefKeys.signalNotifications;
const _kPartnerNotificationsKey = PrefKeys.partnerNotifications;

Future<bool> _prefEnabled(String key) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? true; // default açık
  } catch (_) {
    return true;
  }
}

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  static const partnerInviteType = 'partner_invite';
  static const signalAnalyzeRequestType = 'signal_analyze_request';

  /// Sunucudan gelen hazır sinyal bildirimi (analyze-signals edge function
  /// → FCM `data.type`). Uygulama ÖN PLANDAYKEN Android `notification`
  /// payload'ını sistem göstermez; bu tipi görünce bildirimi biz basarız.
  static const signalAlertType = 'signal_alert';
  static const dailyBriefType = 'daily_brief';
  static const weeklySummaryType = 'weekly_summary';
  static const monthlySummaryType = 'monthly_summary';
  static const watchlistMoveType = 'watchlist_move';
  static const inflationDayType = 'inflation_day';
  static const priceAlertType = 'price_alert';

  /// Temettü önerisi (0086, `temettu-yakala`): ön dolu temettü diyaloğu.
  static const temettuType = 'temettu';

  /// Takvim anı (`calendar-nudge`); hangi an olduğu `data.occasion`'da.
  static const calendarNudgeType = 'calendar_nudge';

  /// Yıl sonu özeti anı (0087) — Profil sekmesindeki özet afişine gider.
  static const yilSonuOccasion = 'year_end_recap';

  /// Mevduat vadesi doldu anı (0174) — Portföy sekmesine gider: "Vadesi
  /// doldu" şeridi mevduat kartının panelinde. Sunucu tek mevduat dolduysa
  /// `sozlesme_id` de yollar; bugün kullanılmaz (kartı açık getirmek ayrı
  /// iş), anahtar eklemedir.
  static const mevduatVadeOccasion = 'deposit_matured';
  static const _partnerInvitePayloadPrefix = 'partner_invite:';
  static const _signalPayloadPrefix = 'signal_alert:';

  /// Ön planda yeniden basılan genel push'un yükü: FCM `data` JSON olarak.
  /// Dokunuş [handleRemoteMessageData]'ya gider — push'a dokunmakla AYNI
  /// varış yeri (2026-10-29).
  static const _pushDataPayloadPrefix = 'push_data:';

  /// Kanal kimliği → kullanıcıya görünen ad; `_createAndroidChannels` ile
  /// aynı adlar (bildirim ayrıntısı kanalı ilk kez yaratırsa da aynı ad
  /// görünsün).
  static const _kanalAdlari = <String, String>{
    'alert_channel': 'Fiyat alarmları',
    'brief_channel': 'Günlük brifing',
    'summary_channel': 'Dönem özeti',
    'signal_channel': 'Teknik sinyal bildirimleri',
    'partner_invite_channel': 'Ortaklık bildirimleri',
    aboneliKanali: 'Abonelik hatırlatmaları',
  };

  /// Abonelik hatırlatmalarının kanalı (deneme bitişi, Ar-Ge 14 Kas #3).
  /// Kullanıcının kendi aboneliği hakkında, sunucudan gelmez; ayrı kanal ki
  /// kapatılırsa brifing ya da alarm susmasın.
  static const aboneliKanali = 'subscription_channel';

  /// Deneme hatırlatmasının payload'ı: dokununca Profil sekmesi (abonelik
  /// satırı orada).
  static const denemeHatirlatmaPayload = 'deneme_hatirlatma';

  /// Navigator/portföy hazır değilken yeniden deneme aralığı.
  ///
  /// Bildirime uygulama KAPALIYKEN dokunulduğunda hedef ekran hemen
  /// açılamaz: navigator henüz kurulmamış, portföy henüz yüklenmemiş olur.
  /// Bu bir animasyon süresi değildir — kısa tutulur ki soğuk açılışta
  /// yönlendirme gecikmiş hissettirmesin.
  static const _yenidenDenemeAraligi = Duration(milliseconds: 300);

  /// Yeniden deneme üst sınırı — 20 × 300ms ≈ 6 sn. Sonsuz döngü olmaz;
  /// bu süre içinde açılamazsa kullanıcı zaten uygulamanın açıldığını görür.
  static const _yenidenDenemeSiniri = 20;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _varlikliSoruBakildi = false;
  GlobalKey<NavigatorState>? _navigatorKey;

  /// Biyometrik kilit altında bildirim dokunuşunu bekleten kapı —
  /// `_AuthGate` durumunu yazar. Gerekçe [KilitKapisi]'nda.
  final kilitKapisi = KilitKapisi();

  /// [iosIzniErtele]: iOS bildirim izni açılışta SORULMAZ; ilk varlık
  /// eklendikten sonra [requestPermission] ister (2026-10-04, sadeleştirme
  /// madde 2). Eskiden `DarwinInitializationSettings` izni uygulama ilk
  /// açıldığında, giriş ekranından bile önce soruyordu: iOS izni tek sefer
  /// sorduğu için değer görmeden "İzin verme" diyen kullanıcıya hiçbir
  /// bildirim ulaşmıyordu. `push_prompt_after_first_asset` kapatılırsa eski
  /// davranış (açılışta sor) birebir geri gelir.
  Future<void> init({
    GlobalKey<NavigatorState>? navigatorKey,
    bool iosIzniErtele = false,
  }) async {
    if (navigatorKey != null) {
      _navigatorKey = navigatorKey;
    }
    if (_initialized) return;

    // Durum çubuğu ikonu beyaz siluet + şeffaf zemin olmalı; Android yalnızca
    // alfa kanalını kullanır. `@mipmap/ic_launcher` renkli olduğu için düz
    // beyaz kare olarak görünüyordu.
    const android = AndroidInitializationSettings('ic_stat_sandik');
    final darwin = DarwinInitializationSettings(
      requestAlertPermission: !iosIzniErtele,
      requestBadgePermission: !iosIzniErtele,
      requestSoundPermission: !iosIzniErtele,
    );
    final settings = InitializationSettings(android: android, iOS: darwin);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        _handleNotificationPayload(response.payload);
      },
    );

    // Android 8+ (API 26): bildirim kanalı ÖNCEDEN oluşturulmalı.
    //
    // Sunucudan gelen push `channel_id: signal_channel` taşıyor. Kanal
    // yoksa Android mesajı sessizce düşürür — FCM "başarılı" der, cihaz
    // mesajı alır, ama kullanıcı hiçbir şey görmez. Tam olarak bu yaşandı:
    // `sent: 1, failed: 0` dönerken bildirim gölgesi boş kaldı.
    //
    // Local bildirimler kanalı ilk gösterimde kendiliğinden yaratır; uzak
    // (FCM) bildirimler yaratmaz. Bu yüzden burada açıkça kuruyoruz.
    await _createAndroidChannels();

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();

    _initialized = true;

    // Açılışı bloklamaz: izin durumu sonucu beklenmeden okunur.
    CrashReporter.arkaPlan(_iosIzinDurumunuOlc(), reason: 'notification_service._iosIzinDurumunuOlc');

    final launchPayload = launchDetails?.notificationResponse?.payload;
    if (launchPayload != null) {
      CrashReporter.arkaPlan(Future<void>.microtask(
          () => _handleNotificationPayload(launchPayload)), reason: 'notification_service.launchPayload');
    }
  }

  /// Android bildirim kanallarını oluşturur (API 26+).
  ///
  /// Kanal id'leri sunucu tarafıyla eşleşmek ZORUNDA:
  /// `supabase/functions/analyze-signals/index.ts` → `channel_id`.
  /// Biri değişirse diğeri de değişmeli, aksi halde uzak bildirimler
  /// sessizce düşer.
  ///
  /// Kanal adları Android Ayarlar > Bildirimler'de görünür. 2026-10-01'e
  /// kadar Türkçe karaktersizdi ("Fiyat Alarmlari"); aynı kimlikle yeniden
  /// `createNotificationChannel` adı ve açıklamayı günceller, kullanıcının
  /// kanal ayarına (kapalı/sessiz) dokunmaz. Kimlikler DEĞİŞMEZ — sunucu
  /// `channel_id` ile eşleşir.
  Future<void> _createAndroidChannels() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return; // iOS/diğer platform — kanal kavramı yok

    // Kanallar sırayla değil birlikte kuruluyor (2026-11-10): her biri
    // ayrı bir platform kanalı çağrısı ve `main.dart` bu init'i runApp'ten
    // önce bekliyor; sıralı beş `await` açılışa beş gidiş-dönüş ekliyordu.
    // Güvenli çünkü kanallar birbirinden bağımsız ve `createNotificationChannel`
    // idempotent (aynı kimlik adı/açıklamayı günceller, kullanıcı ayarına
    // dokunmaz); sıranın Android tarafında anlamı yok. Kazancı bulutta
    // ölçemedik (cihaz/emülatör yok); ölçüm gerçek cihazda yapılmalı.
    // initialize ve getNotificationAppLaunchDetails yine sırayla bekleniyor:
    // bildirimden açılış yönlendirmesi değişmedi.
    await Future.wait(<Future<void>>[
      // Teknik sinyal bildirimleri (sunucudan FCM ile gelir).
      android.createNotificationChannel(
        const AndroidNotificationChannel(
          'signal_channel',
          'Teknik sinyal bildirimleri',
          description: 'Portföyündeki varlıklar için trend bildirimleri',
          importance: Importance.high,
        ),
      ),

      // Ortaklık davetleri.
      android.createNotificationChannel(
        const AndroidNotificationChannel(
          'partner_invite_channel',
          'Ortaklık bildirimleri',
          description: 'Yeni ortaklık onay istekleri',
          importance: Importance.max,
        ),
      ),

      // Fiyat alarmları (sunucudan FCM ile gelir).
      //
      // AYRI kanal ve YÜKSEK önem: bu, kullanıcının KENDİSİNİN kurduğu tek
      // bildirim. Brifingi kapatan biri alarmlarını açık tutabilmeli, ve
      // istediği bir bildirimin sessizce bildirim gölgesine düşmesi
      // beklentiyi bozar.
      android.createNotificationChannel(
        const AndroidNotificationChannel(
          'alert_channel',
          'Fiyat alarmları',
          description: 'Kurduğun fiyat hedefine ulaşıldığında',
          importance: Importance.high,
        ),
      ),

      // Sabah brifingi (sunucudan FCM ile gelir).
      //
      // AYRI kanal olması kasıtlı: kullanıcı brifingi kapatıp sinyalleri açık
      // tutabilmeli. Tek kanal, tek "kapat" düğmesi demek olurdu ve
      // rahatsız olan kullanıcı bütün bildirimleri birden kaybederdi.
      //
      // `defaultImportance`: brifing bilgilendirir, uyarmaz — ses ve
      // kesme (heads-up) hak etmiyor.
      android.createNotificationChannel(
        const AndroidNotificationChannel(
          'brief_channel',
          'Günlük brifing',
          description: 'Portföyündeki günlük hareket özeti',
          importance: Importance.defaultImportance,
        ),
      ),
      // Haftalık/aylık özet (`weekly-summary` fonksiyonu `summary_channel`
      // gönderiyor). Kanal istemcide KAYITLI DEĞİLDİ (2026-09-20'ye kadar):
      // Android bilinmeyen kanalı varsayılana düşürüyor, kullanıcı özeti
      // ayrı kapatamıyordu. Brifingle aynı önem: kesme hak etmez.
      android.createNotificationChannel(
        const AndroidNotificationChannel(
          'summary_channel',
          'Dönem özeti',
          description: 'Haftalık ve aylık portföy özeti',
          importance: Importance.defaultImportance,
        ),
      ),
    ]);
  }

  /// Bildirim iznini kullanıcıya sor. Onboarding tamamlandıktan sonra çağır.
  ///
  /// [promptContext] iznin NEREDE istendiği — aynı prompt'un farklı
  /// yerlerdeki kabul oranını karşılaştırabilmek için ölçülür. İzin oranı
  /// tutunmanın en büyük tek kaldıracı olduğu için sonucu kaydedilir.
  ///
  /// **iOS:** izin açılışta ertelendiyse (`init(iosIzniErtele: true)`)
  /// burada `requestPermissions` ile istenir. Açılışta zaten istendiyse bu
  /// çağrı diyalog göstermez, mevcut durumu döndürür. Ölçüm iOS'ta yine
  /// [_iosIzinDurumunuOlc] ile sistem ayarından okunarak yapılır (çift
  /// kayıt olmasın).
  ///
  /// İzin verilince uzak push yeniden başlatılır: ertelenen kullanıcının
  /// FCM token'ı girişte yazılmamıştı (`RemotePushService.start`).
  Future<void> requestPermission({String promptContext = 'unknown'}) async {
    if (!_initialized) await init();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios == null) return;
      final granted =
          await ios.requestPermissions(alert: true, badge: true, sound: true);
      if (granted == true) {
        await RemotePushService.instance.izinSonrasiYenidenBaslat();
      }
      CrashReporter.arkaPlan(_iosIzinDurumunuOlc(),
          reason: 'notification_service.iosIzinOlc');
      return;
    }
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return;
    final granted = await androidPlugin.requestNotificationsPermission();
    if (granted == null) return; // platform yanıt vermedi — tahmin yürütme
    await RetentionTracker.instance.recordPushPermission(
      granted: granted,
      promptContext: promptContext,
    );
    if (granted) await RemotePushService.instance.izinSonrasiYenidenBaslat();
  }

  /// Portföyü DOLU olup izni hiç sorulmamış kullanıcıya bir kez sor.
  ///
  /// İlk-varlık tetiği yalnızca oturum içindeki 0→1 geçişini görür. Erteleme
  /// gelmeden önce varlık eklemiş, ama girişteki eski istemi görmemiş
  /// (ör. Android 13'te diyaloğu kapatmış) kullanıcı bir daha hiç
  /// sorulmazdı. İzin zaten verilmiş/reddedilmişse işletim sistemi diyalog
  /// göstermez; işaret cihaz başına bir kez yazılır.
  Future<void> varlikliKullaniciyaBirKezSor() async {
    // Portföy dinleyicisi her yazımda çağırır; oturum içinde tek bakış.
    if (_varlikliSoruBakildi) return;
    _varlikliSoruBakildi = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(PrefKeys.pushIzniVarlikliSoruldu) ?? false) return;
      await prefs.setBool(PrefKeys.pushIzniVarlikliSoruldu, true);
      await requestPermission(promptContext: 'mevcut_varlikli');
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'push_izni_varlikli');
    }
  }

  /// iOS'ta izin durumunu sistem ayarından okur ve tutunma ölçümüne yazar.
  ///
  /// iOS izni `init()` içindeki `requestAlertPermission` ile isteniyor ve o
  /// yol sonucu döndürmüyor; [requestPermission] ise Android'e özgü. Bu
  /// yüzden push opt-in oranı yalnızca Android için biliniyordu
  /// (TECHNICAL_DEBT "iOS bildirim izni ölçülemiyor"). `checkPermissions()`
  /// bir istem değil, okumadır: kullanıcı Ayarlar'dan kapatırsa da görünür.
  ///
  /// Durum yalnızca DEĞİŞİNCE kaydedilir (ilk okuma dahil). Her açılışta
  /// yazmak "izin verdi" sayısını açılış sayısına çevirirdi.
  Future<void> _iosIzinDurumunuOlc() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios == null) return;
    try {
      final durum = await ios.checkPermissions();
      if (durum == null) return; // platform yanıt vermedi — tahmin yürütme
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(PrefKeys.iosPushPermissionLast) == durum.isEnabled) {
        return;
      }
      // Damga ÖNCE yazılırsa ve kayıt düşerse olay kalıcı olarak kaybolur:
      // bir sonraki açılışta damga zaten yeni değerde olduğu için yukarıdaki
      // kapı erken döner. Önce kaydet, sonra damgala.
      await RetentionTracker.instance.recordPushPermission(
        granted: durum.isEnabled,
        promptContext: 'ios_check',
      );
      await prefs.setBool(PrefKeys.iosPushPermissionLast, durum.isEnabled);
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'ios_push_permission_check');
    }
  }

  Future<void> sendSignalNotification({
    required String assetName,
    required String ticker,
    required SignalType signal,
    required int buyCount,
    required int sellCount,
  }) async {
    if (!await _prefEnabled(_kSignalNotificationsKey)) return;
    if (!_initialized) await init();

    final m = buildSignalMessage(
      assetName: assetName,
      ticker: ticker,
      signal: signal,
      buyCount: buyCount,
      sellCount: sellCount,
    );
    final title = m.title;
    final body = m.body;

    final androidDetails = AndroidNotificationDetails(
      'signal_channel',
      'Teknik Sinyal Bildirimleri',
      channelDescription: 'AL/SAT teknik analiz sinyalleri',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_stat_sandik',
      // Vurgu rengi: ikonu ve uygulama adını tonlar. `colorized` KULLANMA —
      // o bildirimin tüm arka planını boyar (medya bildirimi görünümü).
      //
      // ÜÇ durum ayrı: nötr'de eskiden `danger` (kırmızı) basılıyordu ve
      // "yön belirsiz" bildirimi düşüş uyarısı gibi görünüyordu. Renk tek
      // başına anlam taşımaz — yön ayrıca ▲▼◆ ile de veriliyor.
      color: switch (signal) {
        SignalType.buy => const Color(0xFF3DB77F),
        SignalType.sell => const Color(0xFFFF6B52),
        _ => Sandik.amber,
      },
      ticker: ticker,
      styleInformation: BigTextStyleInformation(body),
    );

    await _plugin.show(
      assetName.hashCode,
      title,
      body,
      NotificationDetails(android: androidDetails),
    );
  }

  /// Sinyal bildiriminin başlık + gövdesi — İSTEMCİ ve SUNUCU aynı dili
  /// konuşmalı.
  ///
  /// Sunucudaki eşi: `analyze-signals/index.ts` → `buildMessage`. İkisi
  /// ayrışırsa kullanıcı, push'un nereden geldiğine göre farklı biçimde
  /// bildirim alır (cron → sunucu metni, uygulama içi analiz → bu metin).
  ///
  /// **Tasarım kararları:**
  ///   * Yön OKU başlıkta en solda (▲ ▼ ◆) — kilit ekranında bildirimler
  ///     yığılır ve kullanıcı önce sol kenarı tarar. Emoji yerine geometrik
  ///     şekil: finansal ciddiyeti korur, her yazı tipinde aynı görünür.
  ///   * Kısa ETİKET (ticker) kullanılır; fon adları başlığa sığmaz ve
  ///     işletim sistemi ortadan keserek ayırt edici kısmı yok eder.
  ///   * Sayım gövdede AÇIKÇA verilir ("4/6 gösterge yukarı") — "çoğunluğu
  ///     yukarı yönlü" ifadesi 4/6 ile 6/6 arasındaki farkı gizliyordu.
  ///     Yanındaki "güven %X" 2026-12-01'de kalktı: sunucu 2026-11-30'da
  ///     kaldırmıştı (oy oranı olasılık/başarı iddiası gibi okunuyordu, SPK
  ///     dili), istemci metni ve Ayarlar'daki örnek bildirim hâlâ yazıyordu.
  ///   * Yasal ibare her durumda korunur.
  ///   * Sayımın paydası oylamaya giren TÜM göstergeler ([toplam]); verilmezse
  ///     eski tanım (yukarı + aşağı). Bkz. sunucu `buildMessage` (bulgu 7).
  ///   * [adlar] (2026-12-01): yöne oy veren göstergeler parantez içinde
  ///     ([sinyalAdListesi], sunucu `adListesi`).
  ///   * [donus]: oyların çoğu aşırılık göstergelerinden geliyorsa yön değil
  ///     bölge yazılır ("aşırı satım bölgesinde"); sert düşüşte "▲ yukarı
  ///     yönlü" yazmamak için (denetim 2026-10-11, bulgu 1).
  static ({String title, String body}) buildSignalMessage({
    required String assetName,
    required String ticker,
    required SignalType signal,
    required int buyCount,
    required int sellCount,
    int? toplam,
    bool donus = false,
    List<String> adlar = const [],
  }) {
    const disclaimer = 'Yatırım tavsiyesi değildir.';
    final etiket = shortAssetLabel(assetName, ticker);
    final total = toplam ?? buyCount + sellCount;

    if (signal == SignalType.neutral) {
      return (
        title: '◆ $etiket · yön belirsiz',
        body: 'Göstergeler bölünmüş: $buyCount yukarı, $sellCount aşağı. '
            '$disclaimer',
      );
    }

    final isBuy = signal == SignalType.buy;
    final lehte = isBuy ? buyCount : sellCount;
    final adMetni = sinyalAdListesi(adlar);

    if (donus) {
      final bolge = isBuy ? 'aşırı satım' : 'aşırı alım';
      return (
        title: isBuy
            ? '▼ $etiket · aşırı satım bölgesinde'
            : '▲ $etiket · aşırı alım bölgesinde',
        body: '$lehte/$total gösterge $bolge gösteriyor$adMetni. $disclaimer',
      );
    }

    return (
      title: isBuy ? '▲ $etiket · yukarı yönlü' : '▼ $etiket · aşağı yönlü',
      body: '$lehte/$total gösterge ${isBuy ? 'yukarı' : 'aşağı'}$adMetni. '
          '$disclaimer',
    );
  }

  /// " (RSI, MACD, Bollinger)" ya da boş: parametresiz adlar, en fazla dört
  /// + kalan sayısı. Sunucu eşi `analyze-signals` → `adListesi`.
  static String sinyalAdListesi(List<String> adlar) {
    final kisa = [
      for (final a in adlar)
        if (a.replaceAll(RegExp(r'\s*\(.*\)\s*$'), '').trim()
            case final k when k.isNotEmpty)
          k,
    ];
    if (kisa.isEmpty) return '';
    final ilk = kisa.take(4).join(', ');
    return kisa.length > 4 ? ' ($ilk +${kisa.length - 4})' : ' ($ilk)';
  }

  /// Başlıkta kullanılacak kısa varlık etiketi.
  ///
  /// Sunucudaki eşi: `analyze-signals/index.ts` → `shortLabel`.
  ///   `TEFAS:AFO` → `AFO`      (fon kodu)
  ///   `AGHOL.IS`  → `AGHOL`    (BIST kodu)
  ///   `EURTRY=X`  → adına düş  (kur çifti; "Euro" kullanıcıya daha anlamlı)
  static String shortAssetLabel(String assetName, String ticker) {
    final t = ticker.trim();
    if (t.isEmpty || t.endsWith('=X')) return assetName;

    final sade = t.contains(':')
        ? t.split(':').last
        : t.replaceAll(RegExp(r'\.IS$', caseSensitive: false), '');

    return sade.length >= 2 ? sade : assetName;
  }

  Future<void> showPartnerInviteNotification({
    required String inviteId,
    required String requesterName,
  }) async {
    if (!await _prefEnabled(_kPartnerNotificationsKey)) return;
    if (!_initialized) await init();

    final body = '$requesterName ortaklik kodunuzu girdi.';
    final androidDetails = AndroidNotificationDetails(
      'partner_invite_channel',
      'Ortaklik Bildirimleri',
      channelDescription: 'Yeni ortaklik onay istekleri',
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_stat_sandik',
      color: Sandik.amber, // marka amber
      // Genişletilince tam metin (2026-10-29): uzun adda tek satır kesiliyordu.
      styleInformation: BigTextStyleInformation(body),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _plugin.show(
      inviteId.hashCode,
      'Yeni ortaklik istegi',
      body,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: '$_partnerInvitePayloadPrefix$inviteId',
    );
  }

  /// Sunucudan gelen teknik sinyal bildirimini gösterir.
  ///
  /// Yalnızca uygulama ÖN PLANDAYKEN çağrılır. Arka planda/kapalıyken FCM
  /// `notification` payload'ını Android'in kendisi gösterir; oraya ikinci
  /// bir bildirim basmak çift gösterime yol açar.
  ///
  /// Kanal `signal_channel` — sunucudaki `channel_id` ile aynı olmak
  /// zorunda (bkz. `_createAndroidChannels`).
  Future<void> showSignalNotification({
    required String title,
    required String body,
    required String assetId,
  }) async {
    if (!_initialized) await init();

    final androidDetails = AndroidNotificationDetails(
      'signal_channel',
      'Teknik Sinyal Bildirimleri',
      channelDescription: 'Portföyünüzdeki varlıklar için trend bildirimleri',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_stat_sandik',
      color: Sandik.amber, // marka amber
      // Genişletilince tam gövde (2026-10-29, "tüm bildirimler push içinde
      // okunabilir olmalı"): varsayılan stil gövdeyi tek satırda kesiyordu.
      styleInformation: BigTextStyleInformation(body),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _plugin.show(
      assetId.hashCode,
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      // PAYLOAD ŞART: bu alan boş bırakılmıştı, bu yüzden ön planda basılan
      // bildirime dokunmak hiçbir şey yapmıyordu. Tıklama bilgisiz kalıyordu
      // — hangi varlığa ait olduğu kayboluyordu.
      payload: assetId.isEmpty ? null : '$_signalPayloadPrefix$assetId',
    );
  }

  /// Sinyal Ayarları'ndaki "Örnek bildirimi gönder" satırının metni
  /// (2026-11-13).
  ///
  /// Neden: kullanıcı sinyal bildiriminin neye benzediğini ancak gerçek bir
  /// sinyal düşünce görüyordu; izin/kanal sorununu da o gün fark ediyordu.
  /// Metin GERÇEK bildirimin metnidir ([buildSignalMessage]), yalnız başına
  /// "Örnek: " eklenir ki kilit ekranında gerçek sinyal sanılmasın. Varlık
  /// "ABC": gerçek bir hisse adı yatırım önerisi gibi okunurdu.
  static ({String title, String body}) ornekSinyalMesaji() {
    final m = buildSignalMessage(
      assetName: 'ABC',
      ticker: 'ABC',
      signal: SignalType.buy,
      buyCount: 2,
      sellCount: 1,
      toplam: 3,
      // Ücretsiz üçlüden: örnek kilitli göstergeyi önermesin.
      adlar: const ['RSI', 'MACD'],
    );
    return (title: 'Örnek: ${m.title}', body: m.body);
  }

  /// Örnek sinyal bildirimini gerçek sinyalle AYNI yoldan basar
  /// ([showSignalNotification]: aynı kanal, ikon, iOS ön plan sunumu).
  /// Varlık kimliği boş: dokununca bir ekrana gitmez (payload yok).
  Future<void> ornekSinyalBildirimiGoster() {
    final m = ornekSinyalMesaji();
    return showSignalNotification(title: m.title, body: m.body, assetId: '');
  }

  /// Ön planda gelen genel push'u (alarm, takip listesi, brifing, özet…)
  /// yerel bildirim olarak basar — yalnız Android (iOS sunumu değişmedi).
  ///
  /// Neden (2026-10-29): Android ön planda `notification` yükünü kendisi
  /// göstermez; bu türler için dal yoktu ve uygulama açıkken gelen alarm
  /// hiç görünmüyordu. Kanal sunucunun gönderdiği kanaldır: kullanıcının o
  /// kanalı kapatması ön planda da geçerli kalır. Gövde `BigTextStyle`:
  /// takip listesinin çoklu özeti ve brifing tek satıra sığmıyordu.
  Future<void> showGenelBildirim({
    required String title,
    required String body,
    required String channelId,
    required Map<String, String> data,
  }) async {
    if (!_initialized) await init();
    final androidDetails = AndroidNotificationDetails(
      channelId,
      _kanalAdlari[channelId] ?? 'sandık',
      importance: channelId == 'alert_channel'
          ? Importance.high
          : Importance.defaultImportance,
      priority: channelId == 'alert_channel'
          ? Priority.high
          : Priority.defaultPriority,
      icon: 'ic_stat_sandik',
      color: Sandik.amber,
      styleInformation: BigTextStyleInformation(body),
    );
    await _plugin.show(
      // Aynı tür + başlık ikinci kez gelirse üstüne yazar (çift satır yok).
      Object.hash(data['type'], title),
      title,
      body,
      NotificationDetails(android: androidDetails),
      payload: '$_pushDataPayloadPrefix${jsonEncode(data)}',
    );
  }

  /// Bildirim izni şu an açık mı (diyalog göstermez). Okunamazsa false:
  /// izinsiz kullanıcıya planlı bildirim kurulmaz, sessiz kalınır.
  Future<bool> bildirimIzniVar() async {
    if (!_initialized) return false;
    try {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) return (await ios.checkPermissions())?.isEnabled ?? false;
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) return await android.areNotificationsEnabled() ?? false;
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'notification.bildirimIzniVar');
    }
    return false;
  }

  /// [zaman]'da tek seferlik yerel bildirim. Aynı [id] öncekinin yerine
  /// geçer (yeniden kurmak idempotent). Zaman UTC'de verilir: cihaz saat
  /// dilimi veritabanı gerekmez, an aynı andır. Android'de kesin alarm izni
  /// istenmez (`inexactAllowWhileIdle`): birkaç dakikalık kayma hatırlatmada
  /// önemsiz, SCHEDULE_EXACT_ALARM izni ise gereksiz bir sistem sorusu.
  Future<void> planliBildirimKur({
    required int id,
    required DateTime zaman,
    required String baslik,
    required String govde,
    required String payload,
  }) async {
    if (!_initialized) return;
    await _plugin.zonedSchedule(
      id,
      baslik,
      govde,
      tz.TZDateTime.from(zaman.toUtc(), tz.UTC),
      NotificationDetails(
        android: AndroidNotificationDetails(
          aboneliKanali,
          _kanalAdlari[aboneliKanali]!,
          icon: 'ic_stat_sandik',
          color: Sandik.amber,
          styleInformation: BigTextStyleInformation(govde),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Planlı bildirimi kaldırır (yoksa bir şey yapmaz).
  Future<void> planliBildirimIptal(int id) async {
    if (!_initialized) return;
    await _plugin.cancel(id);
  }

  /// Uzak bildirime dokunulduğunda çalışır.
  ///
  /// [fromColdStart] uygulamanın bu bildirimle SIFIRDAN açıldığını söyler
  /// (`getInitialMessage`). O durumda açılış kaydı YAPILMAZ: soğuk açılış
  /// zaten `_initDeferredServices` içinde bir kez yazılıyor ve buradan
  /// ikinci bir kayıt aynı açılışı çift saydırırdı. Sıcak açılışta
  /// (`onMessageOpenedApp`) böyle bir çakışma yok, kaynak `push` yazılır.
  void handleRemoteMessageData(
    Map<String, dynamic> data, {
    bool fromColdStart = false,
  }) {
    final type = data['type']?.toString();

    // Hangi bildirim tipinin gerçekten açıldığını ölçmek, hangisinin
    // kapatılmayı hak ettiğini söyler (bkz. RETENTION_STRATEJISI.md §7:
    // dört hafta boyunca açılma oranı %3'ün altında kalan tip kapatılır).
    //
    // Sessiz tetikleyiciler ölçüme girmez: kullanıcı onlara dokunmuyor.
    if (type != null && type != signalAnalyzeRequestType) {
      AnalyticsService.instance.logPushOpened(type: type);
      if (!fromColdStart) {
        CrashReporter.arkaPlan(RetentionTracker.instance.recordLaunch(source: 'push'), reason: 'notification_service.RetentionTracker.recordLaunch');
      }
    }

    // Brifing → [openDailyBrief] (çan sayfasıyla AYNI fonksiyon).
    //
    // ÖNCEKİ KARAR ve neden değişti (emülatör testi #16, 2026-09-29):
    // "brifingin varış yeri ana ekrandır, bildirim portföyün geneline dair"
    // deniyordu; oysa hisse brifingi TEK bir hisseyi anlatır ("ARDYZ son
    // kapanışta %5,8 yükseldi") ve ana ekranda o hisse yoktu. Üstelik çan
    // aynı bildirimi Özet'e götürüyordu: iki yol, iki davranış.
    if (type == dailyBriefType) {
      openDailyBrief(data);
      return;
    }

    // Haftalık/aylık özet → Performans › Özet: bildirimin anlattığı rakam
    // orada. Aylıkta 1A dönemi. Çan sayfasındaki dokunuşla aynı hedef
    // (`home_screen._genelBildirimeGit`). 2026-09-20'ye kadar haftalık
    // push ana ekranda kalıyordu — kullanıcı özeti aramak zorundaydı.
    // Akış cümlesi taşıyan haftalık özet → "Haftanın özeti": bildirimin
    // anlattığı fon hareketi orada. Bayrak kapalıysa (kart da görünmez)
    // eski hedef.
    if (type == weeklySummaryType && haftaOzetineGider(data)) {
      openHaftaOzeti();
      return;
    }
    if (type == weeklySummaryType || type == monthlySummaryType) {
      final aylik = type == monthlySummaryType;
      _openOzet(
          periodIdx: aylik ? SummaryPeriod.birAy.index : null,
          // AI kartı bildirimin anlattığı kapanmış dönemde açılır.
          yorumTuru: aylik ? YorumTuru.aylik : YorumTuru.haftalik);
      return;
    }
    // TÜFE günü → Özet (reel getiri kartı). Takip listesi hareketi →
    // Portföy sekmesi (takip listesi gövdesinde); sekme isteği ana ekran
    // kurulduğunda işlenir, soğuk açılışta da güvenli.
    if (type == inflationDayType) {
      _openOzet();
      return;
    }
    if (type == watchlistMoveType) {
      MainNavigationScreen.sekmeIstegi.value = 1;
      return;
    }

    // Temettü önerisi → ön dolu temettü diyaloğu (kayıt yine kullanıcı
    // onayıyla, `addDividend` yolundan). Bozuk veri → hiçbir şey açılmaz.
    if (type == temettuType) {
      final oneri = TemettuOnerisi.fromPush(data);
      if (oneri != null) openTemettuOnerisi(oneri);
      return;
    }

    // Yıl sonu özeti anı → Profil sekmesi: özet afişi orada ve kendi
    // takvim kapısıyla açılır (`RecapBanner`). TÜFE günü anı ana ekranda
    // kalır (eski davranış).
    if (type == calendarNudgeType &&
        data['occasion']?.toString() == yilSonuOccasion) {
      MainNavigationScreen.sekmeIstegi.value =
          MainNavigationScreen.profilSekmesi;
      return;
    }
    // Mevduat vadesi doldu → Portföy. Tanınmayan başka bir an (gelecekteki
    // sunucu, eski build) aşağıdaki dallara uymaz ve uygulama yalnız açılır.
    if (type == calendarNudgeType &&
        data['occasion']?.toString() == mevduatVadeOccasion) {
      MainNavigationScreen.sekmeIstegi.value =
          MainNavigationScreen.portfoySekmesi;
      return;
    }

    // Fiyat alarmı: alarmın kurulduğu varlığın ekranı, GÜNLÜK sekmesinde.
    //
    // ÖNCEKİ KARAR ve neden değişti (2026-09-15, kullanıcı isteği): bildirim
    // ana ekranda bırakılıyordu — gerekçe "kullanıcı fiyatı öğrenmek için
    // geliyor, alarm listesini yönetmek için değil"di. Gerekçenin ilk yarısı
    // DOĞRU, çıkarımı yanlıştı: doğru varış yeri alarm listesi değil ama ana
    // ekran da değil, alarmın konusu olan VARLIK. Ana ekran kullanıcıya
    // "hangi varlık?" sorusunu tekrar sordurtuyordu.
    //
    // Hedef sembolle taşınır (`asset_id` yok — bkz. [openPriceAlertAsset]).
    //
    // 2026-10-29 (yasin: "bildirime tıkladığımızda çizgiyi izleyebilelim"):
    // çizgi alarmı (`cizim_id` / `cizim_alarm_id`) ya da yatay çizgiye bağlı
    // fiyat alarmı (`alert_id`, bağ cihazda) çizgiyi yatay grafikte açar;
    // çizgi bulunamazsa [openCizgi] eskisi gibi varlığa düşer. Anahtarlar
    // eklemedir: eski build onları okumaz, varlığı açar.
    if (type == priceAlertType) {
      final symbol = data['symbol']?.toString();
      if (symbol == null || symbol.isEmpty) return;
      final cizim = data['cizim_id']?.toString();
      final cizimAlarmi = data['cizim_alarm_id']?.toString();
      final alarm = data['alert_id']?.toString();
      if ((cizim ?? '').isNotEmpty ||
          (cizimAlarmi ?? '').isNotEmpty ||
          (alarm ?? '').isNotEmpty) {
        CrashReporter.arkaPlan(
            openCizgi(symbol,
                cizimId: cizim, cizimAlarmId: cizimAlarmi, alertId: alarm),
            reason: 'notification.cizgiAc');
        return;
      }
      // Saatli fiyat bildirimi (0188) portföyde olmayan varlığa da kurulur:
      // eşleşme yoksa varlık sayfası. `saatli` anahtarı eklemedir; eski
      // build onu okumaz, eskisi gibi yalnız portföydeki varlığı açar.
      if (data['saatli']?.toString() == '1') {
        openSaatliVarlik(symbol, data['label']?.toString());
        return;
      }
      openPriceAlertAsset(symbol);
      return;
    }

    // Sinyal bildirimine dokunulduğunda o varlığın performans ekranı açılır
    // (grafiğin altında teknik sinyal paneli var — kullanıcının bildirimden
    // sonra görmek istediği yer orasıdır).
    //
    // Bu dal EKSİKTİ: yalnızca `partnerInviteType` ele alınıyordu, sinyal
    // bildirimine dokunmak uygulamayı açıp ana ekranda bırakıyordu.
    if (type == signalAlertType) {
      final assetId = data['asset_id']?.toString();
      if (assetId == null || assetId.isEmpty) return;
      openAssetPerformance(assetId);
      return;
    }

    if (type != partnerInviteType) return;

    final inviteId = data['invite_id']?.toString();
    if (inviteId == null || inviteId.isEmpty) return;
    _openPartnerInvite(inviteId);
  }

  void _handleNotificationPayload(String? payload) {
    if (payload == null) return;

    // Ön planda yeniden basılmış genel push: push'a dokunulmuş gibi
    // (ölçüm dahil `handleRemoteMessageData` yapar).
    if (payload.startsWith(_pushDataPayloadPrefix)) {
      try {
        final ham = jsonDecode(payload.substring(_pushDataPayloadPrefix.length));
        if (ham is Map) {
          handleRemoteMessageData(
              ham.map((k, v) => MapEntry(k.toString(), v)));
        }
      } catch (e, st) {
        CrashReporter.report(e, st, reason: 'notification.pushDataPayload');
      }
      return;
    }

    // Deneme hatırlatması → Profil'de Premium sayfası (ilk ödeme günü ve
    // iptal yolu orada; satırı aratmadan doğrudan açılır).
    if (payload == denemeHatirlatmaPayload) {
      AnalyticsService.instance.logPushOpened(type: denemeHatirlatmaPayload);
      MainNavigationScreen.premiumSayfasiIstegi.value = true;
      MainNavigationScreen.sekmeIstegi.value =
          MainNavigationScreen.profilSekmesi;
      return;
    }

    // Dokunulan bildirimin tipi — hangi bildirim tipinin gerçekten
    // açıldığını ölçmek, hangisinin kapatılmayı hak ettiğini söyler.
    AnalyticsService.instance.logPushOpened(
      type: payload.startsWith(_signalPayloadPrefix)
          ? signalAlertType
          : payload.startsWith(_partnerInvitePayloadPrefix)
              ? partnerInviteType
              : 'other',
    );

    if (payload.startsWith(_signalPayloadPrefix)) {
      final assetId = payload.substring(_signalPayloadPrefix.length);
      // Satılmış varlığın sinyali: sessiz kalmak yerine "bulunamadı"
      // (zil satırıyla aynı, 2026-12-01).
      if (assetId.isNotEmpty) {
        openAssetPerformance(assetId, onNotFound: showAssetNotFound);
      }
      return;
    }

    if (!payload.startsWith(_partnerInvitePayloadPrefix)) return;

    final inviteId = payload.substring(_partnerInvitePayloadPrefix.length);
    _openPartnerInvite(inviteId);
  }

  /// Çan sayfasındaki ortaklık bildirimine dokunuş — push'a dokunulmuş
  /// gibi aynı davet akışı (0066).
  void openPartnerInvite(String inviteId) => _openPartnerInvite(inviteId);

  /// Günlük brifingin varış yeri — push ve çan AYNI fonksiyonu çağırır.
  ///
  /// Hisse brifingi (`variant: 'mover'`, sunucu `ticker` ekler — bkz.
  /// `daily-brief/index.ts` `briefVerisi`) → anlatılan hissenin ekranı,
  /// GÜNLÜK'te (bildirim son kapanıştaki GÜNLÜK hareketi anlatır). Eşleme
  /// fiyat alarmıyla aynı yoldan ([openPriceAlertAsset]): brifing yalnız
  /// BIST hissesini anlatır, hissede alarm sembolü ticker'ın kendisidir.
  /// Hisse o arada satıldıysa hata ekranı değil Özet açılır — bildirim
  /// portföy hakkında konuşuyordu, boş ekran yanıltıcı olur.
  ///
  /// Ortak brifingi, ticker'sız eski kayıtlar (çan geçmişi) ve bilinmeyen
  /// varyant → Performans › Özet.
  void openDailyBrief(Map<String, dynamic> data) {
    final ticker = data['ticker']?.toString().trim() ?? '';
    if (data['variant']?.toString() == 'mover' && ticker.isNotEmpty) {
      openPriceAlertAsset(ticker, onNotFound: () => _openOzet());
      return;
    }
    _openOzet();
  }

  /// Dönem özeti push'undan Performans › Özet'e.
  ///
  /// [periodIdx] null → ekranın varsayılan dönemi (haftalık için 1H'yi
  /// zorlamıyoruz; Özet sekmesi en son bakılan dönemi hatırlar).
  /// Navigator hazır değilse [_openPartnerInvite] ile aynı yeniden deneme.
  /// Haftalık özet bildirimi "Haftanın özeti" ekranına mı gitmeli?
  /// Sunucu akış cümlesi eklediyse `akis: '1'` yazar (weekly-summary).
  static bool haftaOzetineGider(Map<String, dynamic> data) =>
      data['akis']?.toString() == '1' &&
      RemoteConfigService.instance.balinaRadariAcik;

  /// Push ve çan sayfası AYNI hedefi açsın diye tek fonksiyon.
  void openHaftaOzeti({int deneme = 0}) {
    if (kilitKapisi.ertele(() => openHaftaOzeti())) return;
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      if (deneme >= _yenidenDenemeSiniri) return;
      Future<void>.delayed(
        _yenidenDenemeAraligi,
        () => openHaftaOzeti(deneme: deneme + 1),
      );
      return;
    }
    navigator.push(
        adaptiveRoute<void>(settings: const RouteSettings(name: 'hafta_ozeti'), builder: (_) => const HaftaOzetiScreen()));
  }

  void _openOzet({int? periodIdx, YorumTuru? yorumTuru, int deneme = 0}) {
    if (kilitKapisi.ertele(
        () => _openOzet(periodIdx: periodIdx, yorumTuru: yorumTuru))) {
      return;
    }
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      if (deneme >= _yenidenDenemeSiniri) return;
      Future<void>.delayed(
        _yenidenDenemeAraligi,
        () => _openOzet(
            periodIdx: periodIdx, yorumTuru: yorumTuru, deneme: deneme + 1),
      );
      return;
    }
    navigator.push(
      adaptiveRoute<void>(
        settings: const RouteSettings(name: 'portfolio_performance'),
        builder: (_) => PortfolioPerformanceScreen(
          showBackButton: true,
          initialOzet: true,
          initialPeriodIdx: periodIdx,
          initialYorumTuru: yorumTuru,
        ),
      ),
    );
  }

  void _openPartnerInvite(String inviteId) {
    if (kilitKapisi.ertele(() => _openPartnerInvite(inviteId))) return;
    final navigator = _navigatorKey?.currentState;
    final context = navigator?.overlay?.context;
    if (navigator == null || context == null) {
      Future<void>.delayed(
        _yenidenDenemeAraligi,
        () => _openPartnerInvite(inviteId),
      );
      return;
    }

    navigator.push(
      adaptiveRoute<void>(
        settings: const RouteSettings(name: 'partnership_requests'),
        builder: (_) => PartnershipRequestsScreen(
          highlightInviteId: inviteId,
        ),
      ),
    );
  }

  /// Sinyal bildiriminden varlığın performans ekranına gider.
  ///
  /// [AssetDetailScreen] grafiğin ALTINDA teknik sinyal panelini gösterir —
  /// bildirimdeki "4/6 gösterge yukarı" özetinin dayanağı orada açılır.
  ///
  /// Varlık `id` üzerinden provider'dan çözülür; bildirim yalnızca `asset_id`
  /// taşır (ad ve fiyat push anında eskimiş olabilir, taşımanın anlamı yok).
  ///
  /// [deneme] yeniden deneme sayacıdır: bildirime uygulama KAPALIYKEN
  /// dokunulduğunda portföy henüz yüklenmemiş olur ve varlık bulunamaz.
  /// Sonsuz döngü olmaması için sınırlıdır — bulunamazsa sessizce vazgeçilir
  /// (kullanıcı uygulamanın açıldığını zaten görür).
  /// Dışarıdan da çağrılır (derin bağlantı `sandik://asset/<id>`,
  /// bkz. `DeepLinkRouter.hedefVarlikId`).
  ///
  /// [onNotFound]: hedef bu hesabın portföyünde yoksa (ya da portföy
  /// beklenen sürede gelmediyse) çağrılır. Push bildirimi yolu vermez —
  /// silinmiş varlığın eski bildirimi için hata göstermek yanıltıcı olur.
  /// Dış derin bağlantı (`DeepLinkService`) verir — kullanıcı bir bağlantıya
  /// dokundu, hiçbir şey olmaması "uygulama bozuk" hissi verir.
  void openAssetPerformance(
    String assetId, {
    int deneme = 0,
    VoidCallback? onNotFound,
    int? initialPeriodDays,
    String? gelenAlarmId,
  }) {
    if (kilitKapisi.ertele(() => openAssetPerformance(assetId, onNotFound: onNotFound, initialPeriodDays: initialPeriodDays, gelenAlarmId: gelenAlarmId))) return;
    final navigator = _navigatorKey?.currentState;
    final context = navigator?.overlay?.context;

    if (navigator == null || context == null) {
      if (deneme >= _yenidenDenemeSiniri) return;
      Future<void>.delayed(
        _yenidenDenemeAraligi,
        () => openAssetPerformance(
          assetId,
          deneme: deneme + 1,
          onNotFound: onNotFound,
          initialPeriodDays: initialPeriodDays,
          gelenAlarmId: gelenAlarmId,
        ),
      );
      return;
    }

    final container = ProviderScope.containerOf(context, listen: false);
    final assets = container.read(portfolioProvider).valueOrNull?.assets;

    // Portföy henüz gelmediyse bekle — uygulama soğuk açılışta bildirimden
    // geliyorsa veri birkaç saniye sonra düşer.
    if (assets == null || assets.isEmpty) {
      if (deneme >= _yenidenDenemeSiniri) {
        // Oturum yoksa portföy hiç gelmez; giriş ekranının üstüne "varlık
        // bulunamadı" açmak yanıltıcı olur — bağlantı sessizce düşer.
        // Oturum varsa portföy gerçekten boş / hedef yok → tepki ver.
        final user = container.read(authProvider).valueOrNull;
        if (user != null) onNotFound?.call();
        return;
      }
      Future<void>.delayed(
        _yenidenDenemeAraligi,
        () => openAssetPerformance(
          assetId,
          deneme: deneme + 1,
          onNotFound: onNotFound,
          initialPeriodDays: initialPeriodDays,
          gelenAlarmId: gelenAlarmId,
        ),
      );
      return;
    }

    Asset? asset;
    for (final a in assets) {
      if (a.id == assetId) {
        asset = a;
        break;
      }
    }

    // Varlık silinmiş olabilir (bildirim gönderildikten sonra). Bildirim
    // yolunda sessiz geçmek doğru: olmayan bir varlık için boş ekran açmak
    // yanıltıcı olur. Dış bağlantı yolu [onNotFound] ile kendi tepkisini verir.
    if (asset == null) {
      onNotFound?.call();
      return;
    }

    // Ekrana PORTFÖY LİSTESİYLE AYNI nesne gider: pozisyonun net miktarlı
    // görüntü varlığı + aktif lot'ları (marker'lar için). Eskiden ham lot
    // veriliyordu; eşleşen lot bir satış ya da silinmiş kayıtsa
    // `HistoryService` onu fiyatlamıyor ve grafik "veri çekilemedi"
    // diyordu — aynı altın portföyden açılınca çiziliyordu (kullanıcı
    // bildirimi 2026-09-17). Pozisyon kapalıysa (tamamı satılmış) ham
    // lot'a düşülür: kullanıcı yine de kendi kaydını görebilmeli.
    final gorunum = pozisyonGorunumu(assets, asset);

    navigator.push(
      adaptiveRoute<void>(
        settings: const RouteSettings(name: 'asset_detail'),
        builder: (_) => AssetDetailScreen(
          asset: gorunum?.asset ?? asset!,
          showBackButton: true,
          lots: gorunum?.lots ?? [asset!],
          initialPeriodDays: initialPeriodDays,
          gelenAlarmId: gelenAlarmId,
        ),
      ),
    );
  }

  /// Fiyat alarmı bildiriminden varlık ekranını açar — GÜNLÜK sekmesinde.
  ///
  /// **Neden ayrı bir yol:** alarm payload'ı `asset_id` TAŞIMAZ, `symbol`
  /// taşır (`ALTIN_GRAM`, `THYAO.IS`…). Sunucu tarafı alarmı sembol üstünden
  /// kurar ve kullanıcının hangi lot'undan geldiğini bilmez; zaten aynı
  /// sembolde birden çok lot olabilir. Eşleştirme burada, istemcide yapılır:
  /// `alarmSembolu` alarm kurarken hangi kuralı uyguladıysa aynısı tersine
  /// çevrilir — iki yönün AYNI fonksiyonu kullanması şart, aksi halde alarm
  /// kurulabilen ama bildirimi açılamayan bir varlık ortaya çıkar.
  ///
  /// **Neden GÜNLÜK:** kullanıcı "hedefi geçti" bildirimine dokunduğunda tek
  /// bir seansı sorar, trendi değil. Varsayılan sekme (1H) o soruyu
  /// cevaplamıyordu.
  ///
  /// Aynı sembolde birden çok lot varsa ilki açılır: `openAssetPerformance`
  /// zaten `positionKey` ile tüm lot'ları toplayıp grafiğe marker basar,
  /// yani hangi lot'la girildiği ekranda fark yaratmaz.
  ///
  /// [alertId] (2026-11-11): bildirimin `alert_id`'si varlık ekranına
  /// `gelenAlarmId` olarak geçer; ekran başında "Alarmın çaldı" bandı
  /// durur. Yoksa (eski payload, yüzde/gösterge alarmı) ekran eskisi gibi.
  void openPriceAlertAsset(
    String symbol, {
    int deneme = 0,
    VoidCallback? onNotFound,
    String? alertId,
  }) {
    if (kilitKapisi.ertele(() => openPriceAlertAsset(symbol, onNotFound: onNotFound, alertId: alertId))) return;
    final navigator = _navigatorKey?.currentState;
    final context = navigator?.overlay?.context;

    if (navigator == null || context == null) {
      if (deneme >= _yenidenDenemeSiniri) return;
      Future<void>.delayed(
        _yenidenDenemeAraligi,
        () => openPriceAlertAsset(
          symbol,
          deneme: deneme + 1,
          onNotFound: onNotFound,
          alertId: alertId,
        ),
      );
      return;
    }

    final container = ProviderScope.containerOf(context, listen: false);
    final assets = container.read(portfolioProvider).valueOrNull?.assets;

    // Soğuk açılış: portföy birkaç saniye sonra düşer (bkz.
    // [openAssetPerformance] — aynı bekleme kuralı).
    if (assets == null || assets.isEmpty) {
      if (deneme >= _yenidenDenemeSiniri) {
        final user = container.read(authProvider).valueOrNull;
        if (user != null) onNotFound?.call();
        return;
      }
      Future<void>.delayed(
        _yenidenDenemeAraligi,
        () => openPriceAlertAsset(
          symbol,
          deneme: deneme + 1,
          onNotFound: onNotFound,
          alertId: alertId,
        ),
      );
      return;
    }

    final hedef = symbol.trim().toUpperCase();
    Asset? eslesen;
    for (final a in assets) {
      final sembol = alarmSembolu(a.ticker, a.subCategory);
      if (sembol != null && sembol.toUpperCase() == hedef) {
        eslesen = a;
        break;
      }
    }

    // Varlık satılmış/silinmiş olabilir — alarm sunucuda kalmış olsa bile.
    // Sessiz geçmek doğru: olmayan varlık için boş ekran açmak yanıltıcı.
    if (eslesen == null) {
      onNotFound?.call();
      return;
    }

    openAssetPerformance(
      eslesen.id,
      onNotFound: onNotFound,
      // days: 0 → GÜNLÜK. Desteklenmiyorsa (elle fiyatlanan varlık) ekran
      // sessizce varsayılana düşer.
      initialPeriodDays: 0,
      gelenAlarmId: alertId,
    );
  }

  /// Saatli fiyat bildiriminin varışı (0188): portföydeki varlıksa varlık
  /// ekranı ([openPriceAlertAsset]), değilse varlık sayfası
  /// ([showVarlikSayfasi]; kimlik aramayla aynı kuraldan,
  /// [VarlikKimligi.fromSymbolHit]). Kimlik kurulamazsa sessiz.
  void openSaatliVarlik(String symbol, String? label) {
    openPriceAlertAsset(symbol, onNotFound: () {
      final context = _navigatorKey?.currentState?.overlay?.context;
      if (context == null) return;
      final kimlik = VarlikKimligi.fromSymbolHit(SymbolHit(
          ticker: symbol,
          name: (label ?? '').trim().isEmpty ? symbol : label!.trim(),
          source: ''));
      if (kimlik == null) return;
      CrashReporter.arkaPlan(showVarlikSayfasi(context, kimlik),
          reason: 'notification.saatliVarlik');
    });
  }

  /// Çizgi alarmının çizgisini yatay grafikte açar (yasin 2026-10-29:
  /// *"bildirime ve alarma tıkladığımızda çizgiyi izleyebilelim"*). Push,
  /// çan satırı ve Alarmlarım aynı fonksiyondan geçer (tek varış yeri).
  ///
  /// Çizim kimliği sırayla: [cizimId] (yeni push / çan verisi) →
  /// [cizimAlarmId] ile cihazdaki çizgi alarmı listesi (eski çan kaydı) →
  /// [alertId] ile yatay çizgi bağı ([yatayAlarmCizimi]; bağ cihazda).
  /// Hiçbiri yoksa ya da grafik açılamıyorsa (varlık yok, fiyat bilinmiyor,
  /// mum kaynağı yok) [openPriceAlertAsset]: eski davranış birebir.
  ///
  /// Grafik doğrudan yatay açılır ([TamEkranGrafikEkrani.yatayaZorla]):
  /// kullanıcı telefonu dik tutarken bildirime dokunur; kapatınca geldiği
  /// ekrana döner.
  Future<void> openCizgi(
    String symbol, {
    String? cizimId,
    String? cizimAlarmId,
    String? alertId,
    VoidCallback? onNotFound,
    int deneme = 0,
  }) async {
    void tekrar() => openCizgi(symbol,
        cizimId: cizimId,
        cizimAlarmId: cizimAlarmId,
        alertId: alertId,
        onNotFound: onNotFound,
        deneme: deneme + 1);
    if (kilitKapisi.ertele(() => openCizgi(symbol,
        cizimId: cizimId,
        cizimAlarmId: cizimAlarmId,
        alertId: alertId,
        onNotFound: onNotFound))) {
      return;
    }
    final navigator = _navigatorKey?.currentState;
    final context = navigator?.overlay?.context;
    if (navigator == null || context == null) {
      if (deneme >= _yenidenDenemeSiniri) return;
      Future<void>.delayed(_yenidenDenemeAraligi, tekrar);
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    // Varlığa düşüşte alarm kimliği taşınır: sayfa "Alarmın çaldı" der.
    void varligaDus() =>
        openPriceAlertAsset(symbol, onNotFound: onNotFound, alertId: alertId);

    var id = (cizimId ?? '').isEmpty ? null : cizimId;
    if (id == null && (cizimAlarmId ?? '').isNotEmpty) {
      id = (container.read(cizimAlarmlariProvider).valueOrNull ?? const [])
          .where((a) => a.id == cizimAlarmId)
          .firstOrNull
          ?.cizimId;
    }
    if (id == null && (alertId ?? '').isNotEmpty) {
      final baglar = container.read(yatayAlarmBaglariProvider.notifier);
      await baglar.yuklendi;
      id = yatayAlarmCizimi(baglar.baglar, alertId);
    }
    if (id == null || id.isEmpty) {
      varligaDus();
      return;
    }

    // Soğuk açılış: portföy birkaç saniye sonra düşer ([openPriceAlertAsset]
    // ile aynı bekleme). Boş portföy (yalnız takip listesi) beklenmez.
    final assets = container.read(portfolioProvider).valueOrNull?.assets;
    if (assets == null) {
      if (deneme >= _yenidenDenemeSiniri) {
        varligaDus();
        return;
      }
      Future<void>.delayed(_yenidenDenemeAraligi, tekrar);
      return;
    }
    final g = cizgiGrafigi(symbol,
        varliklar: assets,
        takip: container.read(watchlistProvider).valueOrNull ?? const []);
    final ctx = _navigatorKey?.currentState?.overlay?.context;
    if (g == null ||
        ctx == null ||
        !ctx.mounted ||
        !TamEkranGrafikEkrani.sunulur(g.varlik)) {
      varligaDus();
      return;
    }
    await TamEkranGrafikEkrani.ac(ctx,
        varlik: g.varlik,
        ad: g.ad,
        canliBirim: g.canliBirim,
        odakCizim: id,
        yatayaZorla: true);
  }

  /// Temettü önerisinden (push ya da çan) ön dolu temettü diyaloğunu açar.
  ///
  /// Öneri `ticker` taşır, `asset_id` değil (sunucu pozisyonu sembolden
  /// tanır). Varlık, `FiyatKaynagi.temettuSembolu` ile — kartın ve sunucunun
  /// kullandığı AYNI kuralla — oturum sahibinin defterinden bulunur.
  /// Pozisyon bugün kapalıysa (öneriden sonra satıldı) ham lot kullanılır:
  /// temettü hak tarihinde tutulan lota aittir, bugünkü mülkiyete değil.
  /// Bulunamazsa sessiz (silinmiş varlığın eski önerisi için hata ekranı
  /// yanıltıcı olur — [openAssetPerformance] ile aynı karar).
  void openTemettuOnerisi(TemettuOnerisi oneri, {int deneme = 0}) {
    if (kilitKapisi.ertele(() => openTemettuOnerisi(oneri))) return;
    final navigator = _navigatorKey?.currentState;
    final context = navigator?.overlay?.context;
    if (navigator == null || context == null) {
      if (deneme >= _yenidenDenemeSiniri) return;
      Future<void>.delayed(_yenidenDenemeAraligi,
          () => openTemettuOnerisi(oneri, deneme: deneme + 1));
      return;
    }

    final container = ProviderScope.containerOf(context, listen: false);
    final assets = container.read(portfolioProvider).valueOrNull?.assets;
    final me = container.read(authProvider).valueOrNull?.id;
    if (assets == null || assets.isEmpty || me == null) {
      if (deneme >= _yenidenDenemeSiniri) return;
      Future<void>.delayed(_yenidenDenemeAraligi,
          () => openTemettuOnerisi(oneri, deneme: deneme + 1));
      return;
    }

    Asset? lot;
    for (final a in assets) {
      if (a.userId == me &&
          a.isActive &&
          a.isBuy &&
          FiyatKaynagi.temettuSembolu(a) == oneri.ticker) {
        lot = a;
        break;
      }
    }
    if (lot == null) return;
    final gorunum = pozisyonGorunumu(assets, lot);

    unawaited(AnalyticsService.instance.logDividendSuggestion(action: 'shown'));
    showDividendDialog(context, asset: gorunum?.asset ?? lot, oneri: oneri);
  }

  /// Performans › Özet, 1Y — reel getiri kartı (`sandik://enflasyon`,
  /// App Store "Enflasyon günü" etkinliği; karar 6.1). Bugün kartındaki
  /// "Enflasyona göre" satırıyla AYNI hedef (`_ozeteGit`). Soğuk açılışta
  /// navigator hazır olana kadar diğer açıcılar gibi bekler; kilit ekranı
  /// açıkken kilit kapısına ertelenir.
  void openReelGetiri({int deneme = 0}) {
    if (kilitKapisi.ertele(() => openReelGetiri())) return;
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      if (deneme >= _yenidenDenemeSiniri) return;
      Future<void>.delayed(
          _yenidenDenemeAraligi, () => openReelGetiri(deneme: deneme + 1));
      return;
    }
    navigator.push(adaptiveRoute<void>(
      settings: const RouteSettings(name: 'portfolio_performance'),
      builder: (_) => PortfolioPerformanceScreen(
        showBackButton: true,
        initialOzet: true,
        initialPeriodIdx: SummaryPeriod.birYil.index,
      ),
    ));
  }

  /// `sandik://hedef` (Ocak In-App Event): portföy hedefi sayfası.
  ///
  /// Sayfa `WidgetRef` ister (hedef tercihleri provider'da); bu servis
  /// Riverpod kapsamı dışında. Bu yüzden istek kabuğa bırakılır:
  /// Ana sayfa sekmesi + [MainNavigationScreen.hedefIstegi]. Kabuk henüz
  /// kurulmadıysa (giriş, açılış) istek bekler ve kurulunca uygulanır;
  /// kilitliyse kilit açılınca (diğer derin bağlantılarla aynı kapı).
  void openHedef() {
    if (kilitKapisi.ertele(openHedef)) return;
    MainNavigationScreen.sekmeIstegi.value = 0;
    MainNavigationScreen.hedefIstegi.value = true;
  }

  /// Dış bağlantının hedefi bulunamadığında hata ekranı. Navigator hazır
  /// değilse çağrılmaz — [openAssetPerformance] bunu zaten garanti eder.
  void showAssetNotFound() {
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) return;
    navigator.push(
      adaptiveRoute<void>(settings: const RouteSettings(name: 'asset_not_found'), builder: (_) => const AssetNotFoundScreen()),
    );
  }
}
