import 'dart:async';
import 'package:flutter/cupertino.dart'
    show
        CupertinoPageTransitionsBuilder,
        CupertinoTextThemeData,
        CupertinoThemeData;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'l10n/l10n.dart';
import 'l10n/sen_material_localizations.dart';
import 'models/asset.dart';
import 'models/asset_type.dart';
import 'models/user_model.dart';
import 'providers/premium_provider.dart';
import 'providers/premium_kullanim_provider.dart' show premiumSinirUstuProvider;
import 'providers/halka_arz_provider.dart' show halkaArzGorunumuProvider;
import 'widgets/percentile_strip.dart' show yuzdelikDilimProvider;
import 'screens/recap_screen.dart' show yillikOzetAfisiProvider;
import 'providers/app_notification_provider.dart';
import 'providers/price_alert_notification_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cihaz_provider.dart';
import 'screens/otp_verification_screen.dart';
import 'services/acilis_olcumu.dart';
import 'services/bist_hisse_katalogu.dart';
import 'services/ekran_olcumu.dart';
import 'services/hesap_gecisi.dart';
import 'widgets/uygulama_kabugu.dart';
import 'services/cihaz_oturumu_service.dart' show CihazKapisi;
import 'providers/portfolio_provider.dart';
import 'providers/preferences_provider.dart';
import 'screens/paywall_screen.dart';
import 'services/demo_premium_niyeti.dart';
import 'providers/signal_provider.dart';
import 'providers/sozlesme_provider.dart';
import 'providers/portfoy_provider.dart';
import 'providers/watchlist_provider.dart';
import 'screens/disclaimer_acceptance_screen.dart';
import 'screens/karsilama_screen.dart';
import 'screens/kullanici_adi_screen.dart';
import 'screens/yasal_onay_kapisi_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/lock_offer_screen.dart';
import 'services/tazelik_ritmi.dart';
import 'services/biometric_lock_service.dart' show KilitYontemi;
import 'screens/lock_screen.dart';
import 'utils/sandik_snack.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'widgets/premium_abonelik_satiri.dart' show premiumKullanimMetni;
import 'widgets/premium_hediye_sayfasi.dart';
import 'widgets/klavye_kapatici.dart';
import 'widgets/sayi_klavyesi_cubugu.dart';
import 'widgets/gizlilik_perdesi.dart';
import 'widgets/yenilikler_sheet.dart';
import 'services/surum_notu_service.dart';
import 'services/deep_link_service.dart';
import 'services/sunucu_secimi.dart';
import 'services/tefas_service.dart';
import 'widgets/sunucu_kapisi.dart';
import 'services/analytics_service.dart';
import 'services/auth_service.dart';
import 'services/remote_config_service.dart';
import 'services/saydamlik_tercihi.dart';
import 'services/satin_alma_service.dart';
import 'services/daily_summary.dart';
import 'services/bugun_yukleyici.dart';
import 'services/crash_reporter.dart';
import 'config/pref_keys.dart';
import 'services/disclaimer_service.dart';
import 'services/huni_kaydi.dart';
import 'services/yasal_onay_service.dart';
import 'services/ilk_acilis_sirasi.dart';
import 'models/position.dart' show aktifLotlar;
import 'services/secure_session_storage.dart';
import 'services/fx_rate_migration_service.dart';
import 'services/home_widget_service.dart';
import 'services/varlik_widget_service.dart';
import 'services/sistem_eylemleri.dart';
import 'services/history_service.dart';
import 'services/portfoy_seri_depo.dart';
import 'services/seri_disk_depo.dart';
import 'services/yenileme_sikligi.dart';
import 'services/live_activity_service.dart';
import 'services/notification_service.dart';
import 'services/leaderboard_service.dart';
import 'services/partner_invite_listener_service.dart';
import 'services/remote_push_service.dart';
import 'services/bellek_baskisi.dart';
import 'services/birikim_serisi.dart';
import 'services/milestone_repository.dart';
import 'services/milestone_service.dart';
import 'services/donem_ozeti_yukleyici.dart';
import 'services/period_summary_service.dart' show SummaryPeriod;
import 'services/review_prompt_service.dart';
import 'services/retention_tracker.dart';
import 'services/surface_theme.dart';
import 'theme/sandik.dart';
import 'theme/yazi_boyutu.dart';
import 'widgets/sandik_error_view.dart';
import 'widgets/milestone_sheet.dart';
import 'widgets/review_prompt_sheet.dart';
import 'widgets/widget_install_sheet.dart';

final appNavigatorKey = GlobalKey<NavigatorState>();

/// Splash'in ana ekrana geçmesi için veri yeterince hazır mı?
///
/// Saf fonksiyon — `_AuthGateState._veriHazir()` provider'ları `watch` edip
/// sonuçları buraya aktarır. Ayrı durmasının sebebi test edilebilirlik:
/// kullanıcının bildirdiği "ana ekran 2 kez load oluyor" hatasının kökü bu
/// karar tablosuydu ve zamanlamaya bağlı olduğu için elle test kırılgan.
///
/// [partnerListSettled] ortak LİSTESİNİN çözülmüş olması. Kritik: liste
/// yüklenirken `activePartnersProvider` boş döner, yani "ortak yok" ile
/// "ortaklar henüz bilinmiyor" ayırt edilemez. Beklenmezse kapı erken açılır,
/// liste sonradan dolunca HomeScreen ortak varlıkları için kendi loading'ini
/// açar — ikinci loading budur.
///
/// [acilisHazir] açılış fiyat turu + Bugün kartı verisi (2026-09-28,
/// kullanıcı isteği: *"GIF bitince ana sayfa dolu ve taze olsun, shimmer
/// ile ayrı bir loading beklemesin"*). Splash bunları
/// `_AuthGateState._acilisiIsit` ile ısıtır; hazır olmadan kapı açılırsa
/// ana ekran DB'deki bayat fiyatla gelir ve Bugün kartı iskelet çizer.
/// Servis uzarsa GIF uzar; emniyet supabı `_dataWaitTimer`.
///
/// [ustSeritHazir] sekmelerin ÜST şeritlerini besleyen listeler: portföy
/// listesi (Portföy'deki "Tümü / + Yeni portföy" satırı) ve takip listesi
/// (sekmedeki sayı rozeti). yasin 2026-11-14 ("işaretli bölge sayfa ilk
/// açılışında sonradan çiziliyor, kademeli açılış anları olmamalı"):
/// bunları kimse ısıtmıyordu; sekme ilk açıldığında istek O AN başlıyor,
/// satır sayfanın geri kalanından sonra beliriyor ve altındaki her şeyi
/// aşağı itiyordu. Splash zaten portföyü beklediği için iki küçük sorgu
/// paralel gider, ek bekleme pratikte yoktur; ağ koparsa supap aynı.
bool splashVeriHazir({
  required bool portfolioSettled,
  required bool partnerListSettled,
  required bool ortakVar,
  required bool partnerAssetsSettled,
  bool acilisHazir = true,
  bool ustSeritHazir = true,
}) {
  if (!partnerListSettled) return false;
  if (!portfolioSettled) return false;
  if (!acilisHazir) return false;
  if (!ustSeritHazir) return false;
  if (!ortakVar) return true; // Ortak yoksa ortak varlığı da beklenmez.
  return partnerAssetsSettled;
}

/// İlk frame'i beklemesi gerekmeyen Firebase servisleri.
///
/// Arka planda sırayla kurulur; biri patlarsa diğerleri yine denenir ve
/// hata Crashlytics'e düşer — `main` içinde sessizce yutulmaz.
Future<void> _initDeferredServices() async {
  // Tema katmanı Remote Config'i bilmez; bayrak her dokunuşta buradan okunur
  // (RC canlı güncellenince de geçerli). `goz_alici`: gezinme dokunuşu
  // titreşmez (HIG denetimi 2026-10-10, bkz. `SandikTappable.haptic`).
  SandikTappable.sessizVarsayilan = () => RemoteConfigService.instance.gozAlici;
  for (final step in <(String, Future<void> Function())>[
    ('RemotePushService', () => RemotePushService.instance.init()),
    ('AnalyticsService', () async {
      await AnalyticsService.instance.init();
      // Geçişin yayılımı Analytics'ten izlenir: kaç oturum hangi sunucuda.
      final sunucu = await SunucuSecimi.instance.hazir;
      if (sunucu != null) {
        await AnalyticsService.instance
            .setUserProperty(name: 'sunucu', value: sunucu.ad);
      }
    }),
    ('RemoteConfigService', () => RemoteConfigService.instance.init()),
    // 497 KB'lık eski fon kataloğunu tercih dosyasından sil (2026-09-28):
    // katalog artık dosyada; bu anahtar yerinde durdukça her açılış onu
    // okuyordu (~400 ms). Fon aranmasa da bir kez temizlensin.
    ('TefasService.eskiOnbellegiTemizle',
        () => TefasService.instance.eskiOnbellegiTemizle()),
    // AnalyticsService'ten SONRA: kurulum günü yazılırken ve ilk açılış
    // event'i giderken gönderici hazır olmalı, yoksa uygulamanın ömrü
    // boyunca bir kez üretilen bu event sessizce düşerdi.
    ('RetentionTracker', () async {
      await RetentionTracker.instance.init();
      // Kaynak, açılış YAZILMADAN ÖNCE belirlenir: önce 'cold' yazıp sonra
      // widget atfını eklemek aynı açılışı iki kez saydırırdı.
      final widgetten = await HomeWidgetService.instance.launchedFromWidget();
      await RetentionTracker.instance
          .recordLaunch(source: widgetten ? 'widget' : 'cold');
      // Uygulama açıkken widget'a dokunulması ayrı bir akıştan gelir.
      await HomeWidgetService.instance.startClickAttribution();
    }),
  ]) {
    try {
      await step.$2();
    } catch (e, st) {
      // `CrashReporter` üzerinden: ham hata metni PII taşıyabiliyordu
      // (e-posta/UUID/JWT). `report` sanitize eder ve debug'da zaten yazar.
      CrashReporter.report(e, st, reason: '${step.$1} deferred init');
    }
  }
}

void main() async {
  // Crashlytics + tüm async hatalar tek `runZonedGuarded` içinde toplanır
  // Soğuk açılış saati (`AcilisOlcumu`): her `await`ten ÖNCE başlar ki
  // ölçülen süre kullanıcının beklediği sürenin tamamı olsun.
  AcilisOlcumu.instance.basla();
  await runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // DM Sans `assets/fonts/` altında gömülü (bkz. pubspec.yaml `fonts:`);
    // `kSandikFontFamily` ile doğrudan kullanılır. google_fonts kaldırıldı
    // (2026-09-14) — ağ bağımlılığı ve aile adı eşleşme tuzağı da gitti.

    // Birbirini beklemeyen açılış işleri AYNI ANDA (2026-11-07, Ar-Ge 12:30):
    // eskiden beşi ardı ardına bekleniyordu, soğuk açılış toplamlarını
    // ödüyordu. Bağımsızlık tek tek doğrulandı:
    //   - tarih biçimi: yalnız intl verisini yükler, tercih/ağ yok;
    //   - tercih önbelleği, HuniKaydi, SurfaceTheme: üçü de
    //     `SharedPreferences.getInstance()`i KENDİSİ çağırır. O çağrı tek
    //     completer'la paylaşılır (aynı anda gelen çağrılar aynı örneği
    //     bekler), yani biri diğerinin bittiğine güvenmez. HuniKaydi'nin
    //     "RetentionTracker'dan ÖNCE" şartı sürer: RetentionTracker
    //     ertelenen init'te, aşağıdaki `Future.wait` bittikten sonra koşar;
    //   - Firebase.initializeApp: tercih okumaz. Crashlytics ve ertelenen
    //     servisler ONA bağlı, onlar aşağıda sırayla kalır.
    // Firebase'in hatası eskisi gibi aşağıdaki try/catch'e düşsün diye
    // sonuç (hata dahil) burada yakalanıp orada yeniden fırlatılır; aksi
    // halde `Future.wait` onu yukarı, zone'a taşır ve uygulama açılmazdı.
    // Diğer dördünün hatası eskiden de zone'a gidiyordu; `Future.wait`
    // hepsinin bitmesini bekleyip ilk hatayı fırlattığı için o da aynı.
    final firebaseIlk = Firebase.initializeApp().then<(Object, StackTrace)?>(
      (_) => null,
      onError: (Object e, StackTrace st) => (e, st),
    );
    await Future.wait<void>([
      initializeDateFormatting('tr_TR'),
      // SharedPreferences warm-up — _BoolPrefNotifier'lar ilk render'da
      // senkron okuyabilsin, "yarışa katıl" prompt'u flash olmasın.
      initPreferencesCache(),
      // Kayıt hunisi (0097): yeni kurulum mu? RetentionTracker kurulum
      // gününü yazmadan ÖNCE (o deferred init'te) — yazdıktan sonra her
      // cihaz "eski" görünürdü. Yalnızca tercih dosyası; ağ yok.
      HuniKaydi.instance.hazirla(),
      // Uygulama dışı yüzeylerin (kilit ekranı + widget) son tema kararı.
      //
      // Süreç yeniden başladığında servis singleton'ları `false` (koyu)
      // varsayılanıyla doğar; açık temalı kullanıcı, portföy ilk kez
      // yayınlanana kadar koyu palet görüyordu. Karar diskten okunur —
      // yeniden ÇÖZÜLMEZ (bkz. `SurfaceTheme`).
      SurfaceTheme.instance.restore(),
    ]);
    // Grafik serilerinin son iyi kopyası diskte: kaynak geçici olarak
    // yanıt vermezse grafik düz çizgiye dönmesin (bkz. `SeriDiskDepo`).
    HistoryService.kaliciDepo = SeriDiskDepo();
    // Performans sekmesinin son portföy serisi — lot defterinin parmak
    // iziyle; yalnız aynı defterde soluk açılış için (`PortfoySeriDepo`).
    PortfoySeriDepo.kaliciDepo = PortfoySeriDepo.varsayilanDepo();
    // Sistem bellek uyarısında süreli önbellekleri bırak (bkz. sınıf).
    BellekBaskisi.instance.baglan();
    // Arka plan işleyicisi KAYDEDİLMEZ (kaynak kullanımı denetimi,
    // 2026-10-12). İşleyici yalnızca Firebase'i başlatıp çıkıyordu; ama
    // kayıtlıyken firebase_messaging Android'de uygulama arka planda ya da
    // kapalıyken gelen HER push için başsız bir Flutter motoru açar
    // (`FlutterFirebaseMessagingReceiver`). Sunucu yalnız bildirim içerikli
    // push gönderiyor (`_shared/fcm.ts`): bildirimi sistem gösterir,
    // dokunuş `onMessageOpenedApp`/`getInitialMessage` ile gelir — ikisi de
    // bu kayda bağlı değil. Eski sürümün sakladığı kaydı `MainActivity`
    // siler. Veri içerikli (data-only) push eklenirse kayıt geri gelmeli.

    try {
      final firebaseHatasi = await firebaseIlk;
      if (firebaseHatasi != null) {
        Error.throwWithStackTrace(firebaseHatasi.$1, firebaseHatasi.$2);
      }

      // Crashlytics — debug build'de gönderim kapalı (gürültü olmasın)
      await FirebaseCrashlytics.instance
          .setCrashlyticsCollectionEnabled(!kDebugMode);

      // Senkron Flutter framework hataları
      //
      // `fatal` kararı `CrashReporter.fatalMi`'den gelir: timeout/soket
      // hatası kullanıcının BAĞLANTISIDIR, 502/503/504 sunucunun geçici
      // yokluğudur (2026-10-06); ikisi de uygulamanın çökmesi değil. Hepsini
      // `fatal: true` yazmak "çökmesiz kullanıcı" oranını olmayan çökmelerle
      // düşürüyor ve gerçek çökmeleri gürültüde gizliyordu (2026-09-19).
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        CrashReporter.report(
          // Metin `exceptionAsString()` (FlutterError'ın kendi biçimi
          // korunsun), sınıflandırma TİP üzerinden.
          details.exceptionAsString(),
          details.stack,
          reason: details.context?.toDescription() ?? 'FlutterError.onError',
          fatal: CrashReporter.fatalMi(details.exception),
        );
      };

      // Native platform hataları (engine seviyesi)
      PlatformDispatcher.instance.onError = (error, stack) {
        CrashReporter.report(
          error,
          stack,
          reason: 'PlatformDispatcher.onError',
          fatal: CrashReporter.fatalMi(error),
        );
        return true;
      };

      // Bu üçü ilk frame'i BEKLETMEZ — hiçbiri açılış ekranını çizmek için
      // gerekli değil:
      //   - RemotePushService: `start(userId)` zaten kendi içinde init()
      //     çağırıyor (auth gate'te, ilk frame'den sonra).
      //   - AnalyticsService: ekran ölçümü (`EkranOlcumu`) servisi her
      //     olayda o an çağırır; ilk event'e kadar hazır olması yeterli.
      //   - RemoteConfigService: getter'ları init edilmemişken default'lara
      //     düşer, yani erken okuma güvenli.
      // Hataları yutmuyoruz; yalnızca beklemiyoruz.
      CrashReporter.arkaPlan(_initDeferredServices(), reason: 'main._initDeferredServices');
    } catch (e, st) {
      // Firebase config dosyalari yoksa veya init başarısızsa
      // sessizce devam et; uygulama remote push + crashlytics olmadan çalışır.
      if (kDebugMode) {
        debugPrint('Firebase init failed: $e\n$st');
      }
    }

    // Hangi Supabase projesi — köprü sürümü (K1). Remote Config'in DİSKTEKİ
    // son değeriyle, ağ beklemeden; Firebase'den SONRA (RC onu ister),
    // Supabase'den ÖNCE. Adres ve oturum anahtarı buradan gelir; sabitleri
    // doğrudan kullanan başka yer YOK (`sunucu_secimi_test` kilitler).
    // iOS "Saydamlığı azalt" — cam yüzeyler için; beklenmez, ilk karede
    // değer gelmemişse yüzey bir an cam görünür, sonra opaklaşır.
    CrashReporter.arkaPlan(SaydamlikTercihi.instance.baslat(),
        reason: 'main.SaydamlikTercihi.baslat');

    final sunucu = await SunucuSecimi.instance.baslat();
    if (sunucu == null) {
      runApp(_ConfigErrorApp(
        urlEmpty: supabaseUrl.isEmpty,
        keyEmpty: supabaseAnonKey.isEmpty,
      ));
      return;
    }
    await Supabase.initialize(
      url: sunucu.url,
      anonKey: sunucu.anonKey,
      // Oturum token'ı Keychain/Keystore'da (bkz. SecureSessionStorage).
      // Anahtar proje ref'inden türer → sunucu değişince eski projenin
      // oturumu okunmaz, kullanıcı yeni projede bir kez giriş yapar.
      authOptions: FlutterAuthClientOptions(
        localStorage: SecureSessionStorage(
          persistSessionKey: SecureSessionStorage.defaultKeyFor(sunucu.url),
        ),
      ),
    );
    // Önceki açılışlardan kalan huni olayları (ilk açılış dahil) — Supabase
    // ancak burada hazır. Beklenmez.
    CrashReporter.arkaPlan(HuniKaydi.instance.bosalt(), reason: 'main.HuniKaydi.bosalt');
    // TEK çağrı (2026-10-20): #171'in birleştirmesinde bunun üstünde
    // ertelemesiz ikinci bir `init` kalmıştı; `init` ilk çağrıda kilitlendiği
    // için iOS izni yine açılışta soruluyor, bayrak etkisiz kalıyordu.
    // `bildirim_init_tek_cagri_test` kilitler.
    await NotificationService.instance.init(
      navigatorKey: appNavigatorKey,
      // İzin ilk varlıktan sonra sorulur; açılışta değil (sadeleştirme 2).
      iosIzniErtele: RemoteConfigService.instance.pushPromptAfterFirstAsset,
    );
    // Dış kaynaklı sandik:// bağlantıları (3.8). Bildirim servisinden SONRA:
    // hedefe gidiş `openAssetPerformance` üzerinden, o da navigatorKey ister.
    CrashReporter.arkaPlan(DeepLinkService.instance.init(), reason: 'main.DeepLinkService.init');
    // Siri Kestirmeleri + Spotlight (iOS): soğuk açılışı başlatan eylem de
    // burada alınır; hedefe gidiş derin bağlantıyla aynı yoldan.
    CrashReporter.arkaPlan(SistemEylemleri.baslat(), reason: 'main.SistemEylemleri.baslat');
    // Yalnızca zemini şeffaf yap. İkon parlaklığı BURADA sabitlenmez:
    // `Brightness.light` (beyaz ikon) light temada açık zemin üzerinde
    // okunmuyordu. İkon rengi tema ile birlikte değişmeli, bu yüzden
    // `SandikLoadingScreen` ve AppBar'lar `systemOverlayStyle` üzerinden
    // moda göre kendi değerini verir.
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
    ));
    // Çoklu hesap (bayrak `coklu_hesap`): oturum kasasının yenileme
    // dinleyicisi ve hesap listesi. Kapalıyken kasa hiç yazılmaz.
    CrashReporter.arkaPlan(HesapGecisi.instance.baslat(),
        reason: 'main.HesapGecisi.baslat');
    // Kök kapsam `UygulamaKabugu` içinde: hesap değişince BAŞTAN kurulur
    // (önceki hesabın sağlayıcı durumu yeni hesaba ulaşmasın). Bayrak
    // kapalıyken ağaç birebir `ProviderScope(child: SandikApp())`.
    runApp(UygulamaKabugu(
      uygulama: const SandikApp(),
      // Geçiş perdesi `_AuthGate`'in ilk gerçek ekranını bekler (tek yükleme).
      hazirBekle: true,
      tema: (b) => SandikApp.buildTheme(
          b == Brightness.dark ? SandikPalette.dark : SandikPalette.light, b),
    ));
    WidgetsBinding.instance
        .addPostFrameCallback((_) => AcilisOlcumu.instance.ilkKare());
  }, (error, stack) {
    // Zone-level: yakalanmayan async hataları.
    // `CrashReporter` Firebase kurulu değilse sessizce no-op'tur; ağ hatası
    // ve geçici sunucu hatası burada da non-fatal (yukarıdaki gerekçe).
    CrashReporter.report(
      error,
      stack,
      reason: 'runZonedGuarded',
      fatal: CrashReporter.fatalMi(error),
    );
  });
}

/// Fail-fast screen shown when Supabase build-time constants are empty.
/// Signals a broken CI configuration (--dart-define / DART_DEFINES not
/// forwarded to the Dart compiler) instead of silently failing every
/// network call at runtime.
class _ConfigErrorApp extends StatelessWidget {
  const _ConfigErrorApp({required this.urlEmpty, required this.keyEmpty});
  final bool urlEmpty;
  final bool keyEmpty;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF1A0000),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Uygulama yapılandırma hatası',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Bu build eksik Supabase kimlik bilgileriyle derlenmiş. '
                  'Sorun geliştirici tarafında; yeni bir sürümü bekle.',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 24),
                Text(
                  'SUPABASE_URL: ${urlEmpty ? "BOŞ" : "OK"}\n'
                  'SUPABASE_ANON_KEY: ${keyEmpty ? "BOŞ" : "OK"}',
                  style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                      fontFamily: 'monospace'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SandikApp extends ConsumerWidget {
  const SandikApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Tema modu kullanıcı tercihinden gelir (SharedPreferences'a yazılır).
    // Tercih yoksa varsayılan `ThemeMode.system` — cihaz/IDE seçimi takip
    // edilir. Marka dark-first'tür ama bu, seçim yapmamış kullanıcıya koyu
    // tema dayatmanın gerekçesi değildi (splash dahil her şey koyu açılıyordu).
    final themeMode = ref.watch(themeModeProvider);
    // Arayüz dili (3.20): varsayılan tr_TR; `null` = sistem (kullanıcı
    // seçtiyse). İngilizce BETA — bkz. `LocaleNotifier`.
    final locale = ref.watch(localeProvider);
    // Ayarlar › Görünüm › Yazı boyutu. "Normal" (varsayılan) cihaz ölçeğini
    // aynen geçirir; bkz. `YaziBoyutuKapsami`.
    final yaziBoyutu = ref.watch(yaziBoyutuProvider);

    return MaterialApp(
      title: 'sandık',
      debugShowCheckedModeBanner: false,
      navigatorKey: appNavigatorKey,
      // Hangi ekran açılıyor (sadeleştirme ölçüsü, bkz. `EkranOlcumu`).
      navigatorObservers: [EkranOlcumu.instance],
      theme: buildTheme(SandikPalette.light, Brightness.light),
      darkTheme: buildTheme(SandikPalette.dark, Brightness.dark),
      themeMode: themeMode,
      // Sürüklemek klavyeyi kapatır — her kaydırılabilir yüzeyde (bkz.
      // `SandikKaydirmaDavranisi`).
      scrollBehavior: const SandikKaydirmaDavranisi(),
      // Türkçe locale — showDatePicker, showTimePicker vb. tüm Material
      // widget'ları için dd/MM/yyyy formatı, Türkçe ay/gün adları, virgüllü
      // ondalık ayırıcı. Kullanıcı İngilizce seçerse en_US.
      locale: locale,
      localizationsDelegates: const [
        // Material'ın Türkçesini "sen" hitabıyla ezer; bir tür için ilk uyan
        // delegate kullanıldığından Global* delegate'lerden ÖNCE durmalı
        // (bkz. `sen_material_localizations.dart`, emülatör testi #19).
        SenMaterialLocalizationsDelegate(),
        ...AppLocalizations.localizationsDelegates,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // tr_TR + en_US (3.20). en_US 2026-09 denetiminde çıkarılmıştı ("arb yok");
      // artık .arb var. Varsayılan dil yine Türkçe (`LocaleNotifier`): İngilizce
      // cihaz, kullanıcı seçmeden İngilizce açılmaz — beta karışıklığı olmasın.
      supportedLocales: AppLocalizations.supportedLocales,
      // Tanıtım turu Navigator'ın ÜSTÜNDE yaşar: her rota açılıp kapansa da
      // karartma ve kart en üstte kalır (bkz. OnboardingTourHost).
      // `KlavyeKapatici` Navigator'ı sarar: hangi ekranda, hangi alt sayfada
      // olursa olsun boşluğa dokununca klavye kapanır (bkz. widget notu).
      // `SayiKlavyesiKatmani` onun içinde: iOS sayı klavyesine "Sonraki /
      // Bitti" çubuğu ekler; Navigator'ın üstünde olduğu için her alt sayfa
      // ve diyalogdaki sayı alanı otomatik kapsanır (bkz. widget notu).
      // `SunucuKapisi` en dışta: zorunlu güncelleme / sunucu değişimi
      // ekranı her rotanın ve turun ÖNÜNE geçer (köprü sürümü, K1).
      // `YaziBoyutuKapsami` hepsinin dışında: kapı, tur ve her rota aynı
      // yazı ölçeğini görür. `GizlilikPerdesi` kapının da üstünde: uygulama
      // değiştirici görüntüsünde hiçbir yüzey açık kalmasın (kilit açıkken).
      builder: (context, child) => YaziBoyutuKapsami(
          boyut: yaziBoyutu,
          child: GizlilikPerdesi(
              child: SunucuKapisi(
                  child: KlavyeKapatici(
                      child: SayiKlavyesiKatmani(
                          child: OnboardingTourHost(child: child!)))))),
      home: const _AuthGate(),
    );
  }

  /// Uygulamanın gerçek teması. Statik ve açık: davranış testleri
  /// (`input_fill_consistency_test`, golden) sahte bir `ThemeData` yerine
  /// bunu pump eder — tema varsayılanı değişirse test onu görür.
  static ThemeData buildTheme(SandikPalette p, Brightness brightness) {
    // ── ColorScheme (Sandık / Toka Spec) ────────────────────────────────────
    final cs = ColorScheme(
      brightness: brightness,
      // Primary — Amber (CTA, aktif, logo ikon)
      primary: p.amberFill,
      onPrimary: p.onAmber,
      primaryContainer: p.surface2,
      onPrimaryContainer: p.gold,
      // Secondary — Altın (display sayılar)
      secondary: p.gold,
      onSecondary: p.onAmber,
      secondaryContainer: p.surface2,
      onSecondaryContainer: p.gold,
      // Tertiary — Kazanç yeşili
      tertiary: p.gain,
      onTertiary: p.onAmber,
      tertiaryContainer: p.gain.withValues(alpha: 0.18),
      onTertiaryContainer: p.gain,
      // Error — Kayıp kırmızısı
      error: p.loss,
      onError: p.onAmber,
      errorContainer: p.loss.withValues(alpha: 0.16),
      onErrorContainer: p.loss,
      // Surfaces
      surface: p.surface1,
      onSurface: p.text90,
      surfaceContainerLowest: p.background,
      surfaceContainerLow: p.background,
      surfaceContainer: p.surface1,
      surfaceContainerHigh: p.surface2,
      surfaceContainerHighest: p.surface2,
      onSurfaceVariant: p.text58,
      // Outline
      outline: Sandik.brown,
      outlineVariant: p.surface1,
      // Inverse
      inverseSurface: p.text90,
      onInverseSurface: p.onAmber,
      inversePrimary: Sandik.brown,
      // Scrim / shadow: tonlu, düz siyah değil (`SandikPalette.golge`).
      scrim: p.golge,
      shadow: p.golge,
    );

    // ── Typography (DM Sans — tek font) ──────────────────────────────────────
    final baseText = ThemeData.dark().textTheme.apply(fontFamily: kSandikFontFamily);

    TextStyle dm(double size, FontWeight weight, double ls) =>
        sandikFont(
            fontSize: size,
            fontWeight: weight,
            letterSpacing: ls,
            color: p.text90);

    // Yedi rol: 34 · 28 · 22 · 17 · 15 · 13 · 11 (Apple HIG iOS tablosu,
    // "Large"; yasin 2026-12-26 tasarım şartnamesi). Önceki tema 9'dan 52'ye
    // on dört boy kullanıyordu; yazıların yaklaşık yarısı 11 ve altındaydı,
    // etiketler HIG alt sınırının (11) altında 9-10'du. Üç kural:
    // - 11'in altı YOK (`yazi_olcegi_rolleri_test` kilitler);
    // - ikincil metin 13, yoğun liste 15, okunan satır adı ve düğme 17;
    // - hiyerarşi boy + ağırlık + renkle kurulur, ara boyla değil.
    // Etiketlerde harf aralığı kalktı: 0.06 em 9 puntoyu okutmak içindi.
    final textTheme = baseText.copyWith(
      // Display — büyük sayılar
      displayLarge:
          dm(34, FontWeight.w700, -0.02 * 34).copyWith(color: p.gold),
      displayMedium:
          dm(34, FontWeight.w700, -0.02 * 34).copyWith(color: p.gold),
      displaySmall:
          dm(34, FontWeight.w700, -0.02 * 34).copyWith(color: p.gold),
      // Headline — başlıklar
      headlineLarge: dm(28, FontWeight.w700, -0.01 * 28),
      headlineMedium: dm(22, FontWeight.w700, -0.01 * 22),
      headlineSmall: dm(17, FontWeight.w600, -0.01 * 17),
      // Title — navigasyon ve kart başlıkları
      titleLarge: sandikFont(
          fontSize: 17, fontWeight: FontWeight.w600, color: p.text90),
      titleMedium: sandikFont(
          fontSize: 15, fontWeight: FontWeight.w500, color: p.text90),
      titleSmall: sandikFont(
          fontSize: 13, fontWeight: FontWeight.w500, color: p.text90),
      // Body — gövde metin
      bodyLarge: sandikFont(
          fontSize: 17, fontWeight: FontWeight.w500, color: p.text90),
      bodyMedium: sandikFont(
          fontSize: 15, fontWeight: FontWeight.w400, color: p.text90),
      bodySmall: sandikFont(
          fontSize: 13, fontWeight: FontWeight.w400, color: p.text58),
      // Label — etiket
      labelLarge: sandikFont(
          fontSize: 13, fontWeight: FontWeight.w600, color: p.text90),
      labelMedium: sandikFont(
          fontSize: 11, fontWeight: FontWeight.w500, color: p.text58),
      labelSmall: sandikFont(
          fontSize: 11, fontWeight: FontWeight.w500, color: p.text36),
    );

    return ThemeData(
      colorScheme: cs,
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: p.background,
      textTheme: textTheme,

      // Android geri jesti önizlemesi (Ar-Ge 5 Kas 21:10 #7, müşteri YAP).
      // Manifestte `enableOnBackInvokedCallback` açıktı ama tema geçiş
      // kurucusu vermiyordu: Android 14+ kullanıcı geri çekerken önceki
      // sayfayı görmüyordu. Yalnız Android; iOS kendi kenar kaydırmasıyla
      // (`CupertinoPageRoute`) aynen kalır. `_AlttanModalRoute` kendi
      // geçişini çizer, etkilenmez.
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),

      // Cupertino köprüsü.
      //
      // `CupertinoAlertDialog` / `showCupertinoModalPopup` Material temasını
      // OKUMAZ; kendi `CupertinoTheme`'ine bakar. Bağlanmazsa bu dialog'lar
      // Flutter'ın varsayılan Cupertino paletiyle çizilir ve uygulama light
      // moddayken koyu (ya da tersi) açılabilir. Uygulamada 3 Cupertino
      // dialog + 1 modal popup var; hepsi buradan beslenir.
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        // `primaryColor` CupertinoButton'ın YAZI rengidir (uygulamada
        // dolgulu Cupertino düğmesi/slider yok) — bu yüzden metin tonu
        // `amberText`. Koyu temada `amberFill` ile aynı; açık temada amber
        // beyaz üstünde 2:1 kalıyordu (açık tema denetimi 2026-10-08).
        primaryColor: p.amberText,
        scaffoldBackgroundColor: p.background,
        barBackgroundColor: p.surface1,
        textTheme: CupertinoTextThemeData(
          primaryColor: p.amberText,
          textStyle: sandikFont(color: p.text90, fontSize: 15),
        ),
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: p.surface1,
        foregroundColor: p.text90,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: sandikFont(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.02 * 22,
          color: p.text90,
        ),
        // Status bar ikonları zeminin TERSİ olmalı: koyu temada açık
        // ikon, açık temada koyu ikon. Sabit bırakılırsa light modda
        // beyaz ikonlar beyaz zeminde kaybolur.
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness:
              brightness == Brightness.light ? Brightness.dark : Brightness.light,
          statusBarBrightness: brightness,
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        elevation: 0,
        color: p.surface1,
        shape: RoundedRectangleBorder(
          borderRadius: SandikRadius.lgAll,
          // Paletten: dark'ta beyaz %7, light'ta siyah %9. Sabit beyaz
          // kenarlık AÇIK TEMADA görünmezdi — kart zeminden hiç ayrılmıyor,
          // arayüz "kutuları kaybolmuş" gibi okunuyordu.
          side: BorderSide(color: p.hairline, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // Input
      //
      // Tanım `sandik.dart` → `sandikGirisTemasi`; `context.inputDecoration`
      // da onu kullanır, iki kopya yok. Kural (2026-09-25): dark'ta dolgu yok
      // + hairline çerçeve, light'ta `surface2` + hairline. Eskiden burada
      // `p.overlay` (beyaz %4.5) vardı; dekorasyon vermeyen her TextField o
      // dolguyu alıyordu — alt sayfada/kutu içinde "alanın içi neden farklı
      // renk?" şikâyeti buradan geliyordu (arama kutusunda Container'ın
      // içinde ikinci bir dolgu dikdörtgeni).
      inputDecorationTheme: sandikGirisTemasi(p, brightness),

      // Filled button — Amber CTA
      //
      // Köşe `SandikRadius.md` (14), 8 DEĞİL (tasarım dili 2026-10-08):
      // `SandikAsyncButton` ve açık stil yazan düğmeler 14'tü; stil
      // yazmayan 17 düğme temadan 8 alıyor, aynı sayfada iki köşe
      // görünüyordu. Tek düğme köşesi.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.amberFill,
          foregroundColor: p.onAmber,
          shape: RoundedRectangleBorder(borderRadius: SandikRadius.mdAll),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          minimumSize: const Size(64, SandikTouch.anaDugme),
          textStyle: sandikFont(
              fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),

      // Outlined button
      //
      // Yazı rengi `amberText`, `amberFill` DEĞİL (açık tema denetimi
      // 2026-10-08): `amberFill` dolgu tonudur; açık temanın beyaz
      // zemininde METİN olarak 1,94:1 kalıyordu (ör. Zirve rıza kartındaki
      // "Şimdi değil"). Koyu temada iki token aynı renktir — orada değişiklik
      // yok. Çerçeve dolgu tonunda kalır (metin değil, marka çizgisi).
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.amberText,
          side: BorderSide(color: p.amberFill, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: SandikRadius.mdAll),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          minimumSize: const Size(64, SandikTouch.anaDugme),
          textStyle:
              sandikFont(fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),

      // Text button — yazı `amberText` (yukarıdaki outlined notu).
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.amberText,
          textStyle:
              sandikFont(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),

      // Anahtar (Material — Android ve web; iOS `Switch.adaptive` ile
      // Cupertino çizer). Web ekran görüntüleri 2026-10-08: aynı Bildirimler
      // listesinde üç ayrı anahtar vardı (amber track + koyu topuz, kahve
      // track + beyaz topuz, kapalıyken YEŞİL çerçeve — `outline` "Orman"
      // yeşili). Açık track her çağıranda `activeTrackColor: amberText`
      // (amberFill beyaz zeminde metin dışı 3:1'i de tutmuyor); topuz ona
      // göre zemin tonunda, kapalı hâl nötr.
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? p.surface2 : p.text36),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? Colors.transparent : p.text20),
      ),

      // FAB — Amber
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.amberFill,
        foregroundColor: p.onAmber,
        elevation: 0,
        shape: const CircleBorder(),
      ),

      // Chip
      chipTheme: ChipThemeData(
        // Kart dolgusuyla aynı token — chip de bir yüzeydir. Sabit beyaz
        // %5 açık temada zeminle aynı görünüyordu.
        backgroundColor: p.overlay,
        selectedColor: p.amberFill,
        labelStyle:
            sandikFont(fontSize: 13, fontWeight: FontWeight.w500),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: SandikRadius.lgAll),
        padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd, vertical: 4),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        // Ayraç = hairline. Sabit beyaz %7 açık temada tamamen
        // görünmezdi; listeler ayraçsız, tek blok hâlinde okunuyordu.
        color: p.hairline,
        thickness: 1,
        space: 1,
      ),

      // ListTile
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: SandikSpace.md, vertical: 4),
        minVerticalPadding: 10,
        tileColor: Colors.transparent,
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface1,
        shape: RoundedRectangleBorder(borderRadius: SandikRadius.lgAll),
        titleTextStyle: sandikFont(
            fontSize: 17, fontWeight: FontWeight.w600, color: p.text90),
        contentTextStyle: sandikFont(fontSize: 15, color: p.text58),
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.surface2,
        contentTextStyle: sandikFont(color: p.text90, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: SandikRadius.mdAll),
        behavior: SnackBarBehavior.floating,
      ),

      // Bottom sheet
      //
      // `showModalBottomSheet` çağıranın zeminini DEVRALMAZ; kendi Material'ını
      // kurar ve tema vermezsek Flutter'ın varsayılan `canvasColor`'ına düşer.
      // 10 modal sheet çağrı yerinin çoğu `backgroundColor` veriyordu ama
      // vermeyen biri light modda yabancı bir yüzeyle açılırdı. Tek tanım
      // hepsini doğru tarafa çeker.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface1,
        modalBackgroundColor: p.surface1,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: SandikRadius.sheetTop,
        ),
      ),

      // Popup menu (üç nokta menüleri)
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface2,
        surfaceTintColor: Colors.transparent,
        textStyle: sandikFont(color: p.text90, fontSize: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SandikRadius.md),
        ),
      ),

      // Moda duyarlı palet — `context.c.*` bunu okur.
      //
      // Aşama 1'de yalnızca dark kayıtlı: görsel hiçbir değişiklik olmaz,
      // sadece migrasyon zemini hazırlanır. Light tema eklendiğinde buraya
      // `SandikPalette.light` verilecek.
      extensions: [p],
    );
  }
}

// ── Auth Gate + Session Timeout ───────────────────────────────────────────────

class _AuthGate extends ConsumerStatefulWidget {
  const _AuthGate();

  @override
  ConsumerState<_AuthGate> createState() => _AuthGateState();
}

/// Açılışta bayat oturuma ne yapılacağı — ÜÇ ayrı sonuç (2026-09-23).
///
/// Eskiden bu bir `bool`'du ("bayat mı") ve güncelleme `false` dönüyordu,
/// yani güncelleme sonrası HİÇBİR ŞEY sorulmuyordu. O karar, kullanıcı
/// *"güncelleme sonrasında da şifre beklememeli"* dediğinde verildi —
/// ama o sırada KİLİT yoktu, tek alternatif `logout()` idi, dolayısıyla
/// "şifre sorma" ile "hiçbir şey sorma" aynı şeye çıkıyordu.
///
/// Kilit eklendikten sonra ikisi ayrıştı: güncelleme şifre istemeden
/// **Face ID isteyebilir**. Kullanıcı isteği (2026-09-23): *"güncelleme
/// falan geldiğinde de yeniden şifre sormak yerine yine Face ID ile login
/// yaptırılabilir."*
enum BayatlikKarari {
  /// Kısa boşluk — doğrudan içeri. Hiçbir doğrulama istenmez.
  serbest,

  /// Uzun boşluk AMA sürüm değişmiş: kullanıcı cihazın başında,
  /// aradaki süre kurulum süresidir. Oturum korunur, yalnızca
  /// biyometrik kilit istenir. Kilit KAPALIYSA serbesttir — şifre
  /// sormamak asıl istekti.
  kilit,

  /// Uzun boşluk, aynı sürüm — gerçek terk ediş. Kilit açıksa kilitlenir,
  /// değilse hiçbir şey sorulmaz. 2026-10-13'e kadar kilitsiz kullanıcının
  /// oturumu burada KAPATILIYORDU; Android'de "uzun beklemede login
  /// ekranı" hatasının yolu buydu (bkz. `_staleSessionAtLaunch.then`).
  /// Artık `kilit` ile aynı sonucu verir; ayrım teşhis için duruyor.
  bayat,
}

class _AuthGateState extends ConsumerState<_AuthGate>
    with WidgetsBindingObserver {
  late final ProviderSubscription<AsyncValue<AppUser?>> _authSubscription;
  DateTime? _backgroundedAt;
  /// Uzun boşluk eşiği. 2026-10-13'ten beri oturum KAPATMAZ: kilit açıksa
  /// kilitler, hesap geçişinin cihaz doğrulamasını düşürür.
  static const _sessionTimeout = Duration(minutes: 10);

  /// Süreç arkadayken öldürüldüyse `_backgroundedAt` kaybolur; arkaya
  /// alınma anı diske de yazılır ve açılışta okunur (2026-09 L2). Boşluk
  /// eşiği geçmişse ilk kullanıcı yayınında kilit açıksa kilitlenir.
  late final Future<BayatlikKarari> _staleSessionAtLaunch =
      _readStaleSessionAtLaunch();
  bool _staleSessionHandled = false;

  static Future<BayatlikKarari> _readStaleSessionAtLaunch() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ms = prefs.getInt(PrefKeys.backgroundedAtMs);
      final eskiSurum = prefs.getString(PrefKeys.backgroundedAtVersion);
      if (ms == null) return BayatlikKarari.serbest;
      await prefs.remove(PrefKeys.backgroundedAtMs);
      await prefs.remove(PrefKeys.backgroundedAtVersion);

      // **GÜNCELLEME oturumu DÜŞÜRMEZ (kullanıcı isteği, 2026-09-23).**
      //
      // (Tarihçe: zaman aşımı o gün oturumu düşüren bir GÜVENLİK
      // özelliğiydi; 2026-10-13'ten beri yalnız kilit açıksa kilitler.)
      // Güncelleme de aynı
      // belirtiyi üretiyordu ve KULLANICI CİHAZIN BAŞINDA:
      //
      //   1. Uygulama arkaya alınır → `backgroundedAtMs` yazılır
      //   2. Mağaza güncellemeyi kurar → süreç öldürülür
      //   3. Kullanıcı uygulamayı açar → 10 dk geçmişse ŞİFRE İSTENİR
      //
      // Gece kurulan otomatik güncellemelerde aradaki süre SAATLERDİR,
      // yani her güncelleme sonrası giriş ekranı geliyordu.
      //
      // Ayırt edici: SÜRÜM. Aynı sürümde uzun boşluk gerçek bir terk
      // ediştir; sürüm değiştiyse aradaki süre kurulum süresidir.
      //
      // Güvenlik zayıflamıyor: saldırganın oturumu ele geçirmek için
      // mağazadan yeni bir sürüm kurdurması gerekirdi — ki bu zaten
      // cihaza fiziksel erişim ve mağaza hesabı ister.
      final since = DateTime.now()
          .difference(DateTime.fromMillisecondsSinceEpoch(ms));
      if (since < _sessionTimeout) return BayatlikKarari.serbest;

      // **GÜNCELLEME: ŞİFRE değil, FACE ID.**
      //
      // Önceden burada `return false` vardı — güncelleme sonrası hiçbir
      // doğrulama istenmiyordu. Oysa istenen şey "şifre sorulmasın"dı,
      // "kilit de atlansın" değil: kilidini açık bırakmış kullanıcı
      // güncellemeden sonra kilitsiz açılmayı BEKLEMEZ, çünkü kilit
      // uygulamayı her açışta çalışan bir şey olarak tanınır.
      //
      // `kilit` şifre İSTEMEZ: oturum korunur, yalnızca Face ID sorulur.
      // Kilit kapalıysa çağıran tarafta `serbest` gibi davranır.
      if (eskiSurum != null) {
        final simdikiSurum = await _surumEtiketi();
        if (simdikiSurum != null && simdikiSurum != eskiSurum) {
          return BayatlikKarari.kilit;
        }
      }

      return BayatlikKarari.bayat;
    } catch (_) {
      return BayatlikKarari.serbest;
    }
  }

  /// `1.1.6+7` — sürüm + derleme numarası.
  ///
  /// Derleme numarası DAHİL: fastlane her TestFlight yüklemesinde yalnızca
  /// onu artırıyor, `version` aynı kalabiliyor. Sadece `version`
  /// karşılaştırılsaydı TestFlight güncellemeleri "aynı sürüm" sanılıp
  /// oturum yine düşerdi.
  static Future<String?> _surumEtiketi() async {
    try {
      final bilgi = await PackageInfo.fromPlatform();
      return '${bilgi.version}+${bilgi.buildNumber}';
    } catch (_) {
      // Sürüm okunamazsa karar VERİLEMEZ — çağıran eski davranışa düşer
      // (zaman aşımı uygulanır). Güvenli taraf budur.
      return null;
    }
  }

  static Future<void> _persistBackgroundedAt(DateTime? at) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (at == null) {
        await prefs.remove(PrefKeys.backgroundedAtMs);
        await prefs.remove(PrefKeys.backgroundedAtVersion);
      } else {
        await prefs.setInt(PrefKeys.backgroundedAtMs, at.millisecondsSinceEpoch);
        // Sürüm de yazılır: açılışta "güncelleme mi, terk ediş mi"
        // sorusunu ancak bu aynı damga yanıtlayabilir.
        final surum = await _surumEtiketi();
        if (surum != null) {
          await prefs.setString(PrefKeys.backgroundedAtVersion, surum);
        }
      }
    } catch (_) {
      // Disk yazılamazsa bellekteki değer yine çalışır.
    }
  }

  /// Biyometrik kilit açıkken: soğuk açılışta ve arkada
  /// [_lockAfter]'dan uzun kalınca ana ekran kilit arkasında kalır.
  bool _locked = false;

  /// Girişten sonra kilometre taşı ölçümü henüz yapılmadıysa o kullanıcı.
  /// İlk YERLEŞİK ölçüm sessiz kayıttır, kutlama değil (2026-09-27).
  String? _kilometreTasiSessizKullanici;

  /// Kâr zirvesi denetiminin son zamanı. Portföy her yayında
  /// değerlendirilir ama 3 aylık seri her fiyat tikinde yeniden
  /// hesaplanmamalı; zirve dakikalar içinde değişen bir şey değil.
  DateTime? _karZirvesiSonDenetim;
  static const _karZirvesiDenetimAraligi = Duration(minutes: 30);

  /// Son build'de kilit ekranı mı gösterildi, oturum var mıydı — geçişleri
  /// (kilitlendi / çıkış yapıldı) yakalamak için. Bkz. [_kokeDon].
  bool _kilitGosteriliyor = false;
  bool _oturumVardi = false;

  /// Kilit ve çıkış yalnızca KÖK rotayı (`home:`) değiştirir. Üstte açık
  /// kalan varlık detayı / Ayarlar ekranı kilidin ya da giriş ekranının
  /// ÖNÜNDE görünmeye ve çalışmaya devam ediyordu: arkaya alıp dönen
  /// kullanıcı Face ID sorulmadan portföyünü görüyordu, zaman aşımı çıkışı
  /// önceki kullanıcının ekranını giriş ekranının üstünde bırakıyordu
  /// (2026-09-23 denetimi F2). Geçiş anında kök rotaya dönülür; build
  /// sırasında navigatöre dokunulamayacağı için kare sonunda.
  void _kokeDon() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      appNavigatorKey.currentState?.popUntil((r) => r.isFirst);
    });
  }

  /// Bildirim dokunuşlarının kilit altında ekran açmaması için kilit
  /// durumunu `NotificationService`'e bildirir. Kilitlenme hemen yazılır
  /// (o anda gelen dokunuş ertelensin); açılma kare sonunda, çünkü
  /// ertelenmiş dokunuş o anda `push` eder ve build içinde push edilemez.
  void _kilitDurumu(bool kilitli) {
    if (_kilitGosteriliyor == kilitli) return;
    _kilitGosteriliyor = kilitli;
    if (kilitli) {
      NotificationService.instance.kilitKapisi.kilitli.value = true;
      _kokeDon();
    } else {
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => NotificationService.instance.kilitKapisi.kilitli.value = false);
    }
  }
  static const _lockAfter = Duration(seconds: 30);

  String? _checkedUserId;
  bool? _disclaimerAccepted; // null = kontrol bekleniyor

  /// Yeniden onay kapısı (2026-10-04; bayrak `yasal_kapi_en_yeni`
  /// 2026-10-05'te kaldırıldı, kapı koşulsuz) — null = kontrol bekleniyor.
  YasalKapiDurumu? _yasalKapi;

  /// Yasal kapıların ikisi de geçildi mi (yatırım uyarısı + yeniden onay).
  bool get _yasalKapilarGecildi =>
      _disclaimerAccepted == true && _yasalKapi?.gerekli == false;
  bool? _onboardingDone; // null = kontrol bekleniyor
  bool _splashDone = false;

  /// Splash'in ekranda kalacağı **en az** süre.
  ///
  /// Bu bir veri bekleme süresi DEĞİL, marka karesinin göz tarafından
  /// algılanması için gereken alt sınırdır. Veri hazır olsa bile bu süre
  /// dolmadan geçilmez; süre dolduğunda veri hazırsa **hemen** geçilir.
  ///
  /// Eskiden 1800 ms idi ve `_veriHazir()` ile birlikte değil, ondan BAĞIMSIZ
  /// bir taban olarak çalışıyordu: veri 400 ms'de gelse bile kullanıcı 1.8 sn
  /// splash'e bakıyordu. Veri zaten `_warmUpData()` ile splash sırasında
  /// paralel çekiliyor, dolayısıyla bu sürenin uzunluğu ağın yavaşlığını
  /// telafi etmiyor — yalnızca hızlı durumu yavaşlatıyordu.
  ///
  /// 600 ms, "flash" hissi vermeyen ama beklemeye dönüşmeyen alt sınırdır
  /// (bir logo karesinin algılanması ~400 ms, geçiş animasyonu 200 ms).
  /// Ağ yavaşsa geçişi zaten `_veriHazir()` geciktirir; onun da emniyet supabı
  /// `_dataWaitTimer` (10 sn).
  static const _splashMinimum = Duration(milliseconds: 600);
  // Veri bekleme emniyet supabı — bu süre dolunca splash veriyi beklemeyi
  // bırakır ve ana ekrana geçer (HomeScreen kendi loading/hata durumunu
  // gösterir). Ağ koptuğunda kullanıcı splash'te kilitlenmesin.
  bool _dataWaitExpired = false;
  // Emniyet supabı zamanlayıcısı. `initState`'te DEĞİL, kullanıcı belli olunca
  // (cold start'ta oturum geri yüklendiğinde veya login başarılı olduğunda)
  // başlatılır. Eskiden initState'te kuruluyordu: kullanıcı login ekranında
  // 6 sn'den fazla kaldığında (e-posta/şifre yazmak zaten bundan uzun sürer)
  // supap login'den ÖNCE patlıyor, veri bekleme kapısı ölü doğuyor ve
  // HomeScreen kendi loading'ini açıyordu — login sonrası çift loading buydu.
  Timer? _dataWaitTimer;

  void _startDataWaitTimeout() {
    if (_dataWaitTimer != null || _dataWaitExpired) return;
    // 6 sn → 10 sn (2026-09-28): kapı artık fiyat turunu ve Bugün kartının
    // serilerini de bekliyor (`_acilisiIsit`). Kullanıcı kararı: *"servis
    // yanıtları uzarsa GIF'in süresi uzasın, müşteri ana sayfayı hep dolu
    // görsün."* Bugün kartının kendi bütçesi de 10 sn
    // (`BugunYukleyici.varsayilanButce`); ikisi hizalı — kapı kartın
    // beklemeyeceği bir şeyi beklemez. Ağ koptuğunda hâlâ sonlu.
    _dataWaitTimer = Timer(const Duration(seconds: 10), () {
      if (mounted && !_dataWaitExpired) {
        setState(() => _dataWaitExpired = true);
      }
    });
  }

  // Splash sırasında ısıtılan veri provider'larının abonelikleri. Açık
  // tutulmaları şart: kapatılırsa Riverpod provider'ı autodispose edip
  // HomeScreen mount olunca fetch'i baştan başlatır — düzeltmek istediğimiz
  // çift loading'in ta kendisi.
  ProviderSubscription<AsyncValue<PortfolioState>>? _portfolioWarmUp;
  ProviderSubscription<AsyncValue<Map<String, List<Asset>>>>?
      _partnerAssetsWarmUp;

  /// BES otomatik katkının bu oturumda çalıştığı kullanıcı (0096). Portföy
  /// her yazımda yeniden yayınlanır; iş kullanıcı başına bir kez tetiklenir,
  /// sonrası öne dönüşte.
  String? _besOtomatikKullanici;

  /// Günü gelen BES katkılarını yazar ve bildirir. Sözleşmeli BES lotu yoksa
  /// sözleşmeler hiç çekilmez (BES'siz kullanıcıya ek istek yok).
  void _besOtomatikKatki() {
    final varliklar = ref.read(portfolioProvider).valueOrNull?.assets;
    if (varliklar == null ||
        !varliklar.any((a) => a.sozlesmeId != null && a.type == AssetType.bes)) {
      return;
    }
    final l10n = context.l10n;
    final devletEtiketi = l10n.pensionGovShort;
    CrashReporter.arkaPlan(
      () async {
        final eklenen =
            await ref.read(sozlesmeProvider.notifier).otomatikKatkilariIsle(
                  adUret: (s, kod, {required devlet}) => devlet
                      ? '${s.kurum} · $kod · $devletEtiketi'
                      : '${s.kurum} · $kod',
                  not: l10n.pensionAutoLotNote,
                );
        if (eklenen.isEmpty || !mounted) return;
        sandikSnack(context, l10n.pensionAutoSnack(eklenen.length),
            kind: SandikSnackKind.success);
      }(),
      reason: 'main.besOtomatikKatki',
    );
  }
  // Ortak listesi de ısıtılmalı. `activePartnersProvider` bunun türevidir ve
  // yüklenirken `valueOrNull ?? []` yüzünden "ortak yok" gibi görünür — splash
  // kapısı ortak varlıklarını beklemeden geçer, sonra liste dolunca HomeScreen
  // kendi loading'ini açardı. Çift loading'in kalan ayağı buydu.
  ProviderSubscription<AsyncValue<List<PartnerAccount>>>? _partnersWarmUp;
  // Üst şerit listeleri (bkz. `splashVeriHazir.ustSeritHazir`).
  ProviderSubscription<Object?>? _portfoylerWarmUp;
  ProviderSubscription<Object?>? _takipWarmUp;
  // Profil'in geç gelen satırları (bkz. `profilHazirProvider`). Splash
  // bunları BEKLEMEZ (ilk ekran Ana sayfa); yalnız ısıtır ki Profil'e
  // geçildiğinde veri hazır olsun ve sayfa tek seferde çizilsin.
  final List<ProviderSubscription<Object?>> _profilWarmUp = [];

  /// Açılış turu + Bugün kartı ısıtması bitti mi (başarı/hata fark etmez).
  /// `false` iken splash sürer (bkz. `splashVeriHazir.acilisHazir`).
  bool _acilisHazir = false;
  Future<void>? _acilisIsitma;

  /// Fiyat turunu ve Bugün kartının üç serisini SPLASH SIRASINDA çeker.
  ///
  /// Eskiden tur `MainNavigationScreen.initState`'te, seriler kart mount
  /// olunca başlıyordu: splash biter, ana ekran DB'deki fiyatla gelir, kart
  /// 2–10 sn iskelet çizer, sonra rakamlar değişir. Kullanıcı bunu
  /// "açarken 0 açıp sonradan güncelliyor" ve "shimmer" diye bildirdi
  /// (2026-09-28). Şimdi GIF süresi bu işe harcanır. Hiç fırlatmaz;
  /// portföy hata verdiyse de kapı kilitlenmez (`finally`).
  Future<void> _acilisiIsit() async {
    try {
      final notifier = ref.read(portfolioProvider.notifier);
      // `_fiyatTuru` portföyün `future`'ını kendisi bekler.
      await notifier.acilisTazele();
      final s = ref.read(portfolioProvider).valueOrNull;
      if (s != null) await BugunYukleyici.isit(s);
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'AuthGate._acilisiIsit');
    } finally {
      if (mounted) setState(() => _acilisHazir = true);
    }
  }

  /// Kullanıcıya özel tercih provider'larını tazeler.
  ///
  /// `setPreferencesUser` yalnızca ANAHTAR ön ekini değiştirir; hâlihazırda
  /// okunmuş state'i güncellemez. Invalidate edilmezse ayar ekranı önceki
  /// kullanıcının değerlerini göstermeye devam eder.
  ///
  /// Liste `preferences_provider.dart`'ta tanımların yanında yaşar
  /// (`kullaniciyaOzelTercihler`); burada elle sayılmaz. Elle sayıldığı
  /// dönemde portföy hedefi atlanmıştı ve B kullanıcısı A'nın hedefini
  /// görüyordu (2026-09-21).
  void _invalidateUserPrefs() {
    for (final p in kullaniciyaOzelTercihler) {
      ref.invalidate(p);
    }
  }

  void _warmUpData() {
    // Veri çekimi başlıyor → emniyet supabını da şimdi kur.
    _startDataWaitTimeout();
    _portfolioWarmUp ??= ref.listenManual(
      portfolioProvider,
      (_, __) {},
      fireImmediately: true,
    );
    _partnersWarmUp ??= ref.listenManual(
      partnersProvider,
      (_, __) {},
      fireImmediately: true,
    );
    _partnerAssetsWarmUp ??= ref.listenManual(
      allPartnerAssetsProvider,
      (_, __) {},
      fireImmediately: true,
    );
    _portfoylerWarmUp ??= ref.listenManual(
      portfoylerProvider,
      (_, __) {},
      fireImmediately: true,
    );
    _takipWarmUp ??= ref.listenManual(
      watchlistProvider,
      (_, __) {},
      fireImmediately: true,
    );
    if (_profilWarmUp.isEmpty) {
      for (final p in <ProviderListenable<Object?>>[
        pendingInvitesProvider,
        premiumHaklariProvider,
        halkaArzGorunumuProvider,
        yuzdelikDilimProvider,
        yillikOzetAfisiProvider,
      ]) {
        _profilWarmUp
            .add(ref.listenManual(p, (_, __) {}, fireImmediately: true));
      }
    }
    _acilisIsitma ??= _acilisiIsit();
  }

  @override
  void initState() {
    super.initState();
    // Hesap geçişinden sonra kurulan kapı: avatarlı geçiş perdesi zaten
    // ekranda, marka karesinin "algılanma" alt sınırı burada anlamsız —
    // yalnız veriyi bekleriz (bkz. `UygulamaKabugu`, tek yükleme).
    if (!HesapGecisi.instance.yeniEkranHazir.value) {
      _splashDone = true;
    } else {
      Future.delayed(_splashMinimum, () {
        if (mounted) setState(() => _splashDone = true);
      });
    }
    // Emniyet supabı burada BAŞLATILMAZ — kullanıcı belli olunca
    // `_startDataWaitTimeout()` ile başlar (bkz. _dataWaitTimer).
    WidgetsBinding.instance.addObserver(this);
    // Gün içi seri tazelenince widget ve Live Activity AYNI karede
    // yeniden yazılır (bkz. [_gunIciSeriGeldi]).
    IntradaySeriesCache.instance.surum.addListener(_gunIciSeriGeldi);
    // Diskten okunan tema kararını yüzeylere BİR KEZ hizala (`force`).
    // Servis singleton'ları `false` (koyu) doğar ve karar değişmemiş
    // sayıldığı için normal yolda itilmezdi: açık temalı kullanıcı, ilk
    // portföy yayınına kadar koyu palet görüyordu.
    //
    // **Parlaklığa BURADA güvenilmez.** `initState` uygulamanın önplanda
    // olduğunu GARANTİ ETMEZ: iOS süreci arka planda başlatabilir (sessiz
    // push, arka plan tazeleme) ve o anda `platformBrightness` ters
    // raporlanır — `SurfaceTheme` dokümantasyonundaki 2. madde. Tercih
    // "Sistem" ise (varsayılan tam olarak bu) ters değer okunup diske
    // YAZILIYOR, sunucu satırına gidiyor ve bir sonraki öne dönüşe kadar
    // kilit ekranında kalıyordu: kullanıcının "ara sıra gidip geliyor"
    // dediği salınımın geriye kalan kaynağı buydu.
    //
    // Güvenilmediğinde karar tablosu son kararı KORUR (diskten okunan
    // değer), yani açılışta doğru palet zaten elimizdedir. Cihaz görünümü
    // gerçekten değiştiyse `didChangePlatformBrightness` ya da öne dönüş
    // onu önplanda yakalar.
    _applySurfaceTheme(
      trustDeviceBrightness:
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
      force: true,
    );
    _authSubscription = ref.listenManual(authProvider, (prev, next) {
      final user = next.valueOrNull;

      if (user == null && !next.isLoading) {
        _checkedUserId = null;
        // Çıkış: sıradaki hesap (kilidi açıksa) Face ID'yi yeniden sorar.
        HesapGecisi.instance.cihazDogrulandi = false;
        _onboardingDone = null;
        _yasalKapi = null;
        _kilometreTasiSessizKullanici = null;
        // Yeniden girişte kilit teklifi yeniden değerlendirilir (F2).
        _kilitTeklifiErtelenen = null;
        // Tercih anahtarlarını kullanıcıdan ayır ve provider'ları tazele.
        // Yapılmazsa bir sonraki kullanıcı öncekinin sinyal ayarlarını
        // görür — ayarlar SharedPreferences'ta cihaz genelinde duruyor.
        setPreferencesUser(null);
        _invalidateUserPrefs();
        // Çıkışta ısıtma aboneliklerini bırak — yeni kullanıcı girdiğinde
        // provider'lar temiz şekilde yeniden çekilsin.
        _portfolioWarmUp?.close();
        _portfolioWarmUp = null;
        _partnersWarmUp?.close();
        _partnersWarmUp = null;
        _partnerAssetsWarmUp?.close();
        _partnerAssetsWarmUp = null;
        _portfoylerWarmUp?.close();
        _portfoylerWarmUp = null;
        _takipWarmUp?.close();
        _takipWarmUp = null;
        for (final s in _profilWarmUp) {
          s.close();
        }
        _profilWarmUp.clear();
        // Açılış ısıtması da sıfırlanır: sıradaki kullanıcı kendi turunu
        // ve Bugün serilerini bekler.
        _acilisIsitma = null;
        _acilisHazir = false;
        // Supabı sıfırla: bir sonraki login'de yeniden 6 sn'lik pencere olsun.
        // Aksi halde ilk oturumda patlamış supap ikinci login'de de kapalı
        // kalır ve veri bekleme kapısı hiç çalışmaz.
        _dataWaitTimer?.cancel();
        _dataWaitTimer = null;
        _dataWaitExpired = false;
        AnalyticsService.instance.setUserId(null);
        // Test kitlesi hesapla seçilir (App Store 2.3.1(a), 2026-10-14).
        CrashReporter.arkaPlan(RemoteConfigService.instance.hesabiBildir(null),
            reason: 'main.hesabiBildir.cikis');
        // Mağaza kimliğini de bırak: sıradaki hesap öncekinin aboneliğini
        // görmesin. Bayrak kapalıyken/yapılandırılmamışken no-op.
        CrashReporter.arkaPlan(SatinAlmaService.instance.cikis(),
            reason: 'SatinAlmaService.cikis');
        if (mounted) setState(() {});
      } else if (user != null && user.id != _checkedUserId) {
        // Tercih anahtarlarını BU kullanıcıya bağla — `syncSignalPreferences
        // OnLogin`den ÖNCE olmalı, yoksa senkron önceki kullanıcının
        // anahtarlarını okur ve yeni kullanıcının satırına yazar.
        //
        // **Bayat oturum kontrolünden ÖNCE'ye alındı (2026-09-23):**
        // `biometricLockProvider` KİŞİYE ÖZEL (`perUser: true`) ve
        // anahtarı `..._<userId>` biçiminde. Bağlama yapılmadan okunursa
        // önceki kullanıcının (ya da varsayılanın) değeri gelir ve
        // "biyometrik açık mı" sorusu YANLIŞ yanıtlanır.
        setPreferencesUser(user.id);
        _invalidateUserPrefs();

        // GİRİŞ OLAYI mı (çıkış yapılmış hâlden kullanıcıya), yoksa kayıtlı
        // oturumla soğuk açılış mı? Soğuk açılışta önceki değer yükleniyordur
        // (`hasValue` yok); girişte "kullanıcı yok" diye YERLEŞMİŞ bir değer.
        // Girişten sonraki ilk kilometre taşı ölçümü sessizdir (bkz.
        // `MilestoneService.ayir`).
        if (prev != null && prev.hasValue && prev.valueOrNull == null) {
          _kilometreTasiSessizKullanici = user.id;
        }

        if (!_staleSessionHandled) {
          _staleSessionHandled = true;
          _staleSessionAtLaunch.then((karar) {
            if (karar == BayatlikKarari.serbest || !mounted) return;
            // **GÜNCELLEME dalı: yalnızca kilit, asla çıkış.**
            //
            // Sürüm değiştiyse kullanıcı cihazın başındadır. Kilidi
            // açıksa Face ID sorulur; kapalıysa hiçbir şey sorulmaz —
            // `logout()` bu dalda ASLA çağrılmaz, yoksa "güncelleme
            // sonrası şifre sorma" isteği geri gelirdi.
            if (karar == BayatlikKarari.kilit) {
              if (ref.read(biometricLockProvider)) {
                setState(() => _locked = true);
              }
              return;
            }
            // **Terk ediş dalı: kilit var ya da hiçbir şey (2026-10-13).**
            //
            // Soğuk açılış dalı — süreç arkada öldürülmüşse buraya
            // düşülür. Android kapalı betada bu dal "uzun süre bekleyince
            // login ekranı" hatasının asıl yoluydu: sistem arkadaki süreci
            // öldürür, açılışta damga 10 dk'yı geçmiş bulunur ve kilidi
            // kapalı kullanıcı SESSİZCE çıkarılırdı (mesaj yalnız `resumed`
            // dalındaydı). `resumed` dalıyla AYNI kural: oturum korunur;
            // kilit açıksa Face ID sorulur.
            //
            // Kullanıcı isteği: *"son login olan hesap biyolojik login
            // işaretlediyse Face ID ile login olunmalı."*
            if (ref.read(biometricLockProvider)) {
              setState(() => _locked = true);
            }
          });
        }
        _checkedUserId = user.id;
        // Bu cihazda oturum açıldı: çıkışta tanıtım değil giriş formu gelsin.
        if (!ref.read(karsilamaGorulduProvider)) {
          ref.read(karsilamaGorulduProvider.notifier).set(true);
        }
        // Portföy ve ortak varlıklarını SPLASH sırasında ısıt. Bu provider'lar
        // lazy — eskiden ilk `watch` HomeScreen mount olunca gerçekleşiyordu,
        // yani veri çekimi splash BİTTİKTEN sonra başlıyor ve arka arkaya
        // ikinci bir loading ekranı doğuyordu. `listenManual` ile burada
        // abone olunca fetch splash ile paralel başlar; splash sona erdiğinde
        // veri çoğunlukla hazırdır ve tek loading görünür.
        _warmUpData();
        // Çoklu hesap: kasadaki hesabın bilgisi/oturumu tazelenir, "hesap
        // ekle" bekliyorsa yeni hesap kasaya girer. Bayrak kapalıyken no-op.
        CrashReporter.arkaPlan(HesapGecisi.instance.aktifHesapGirdi(user),
            reason: 'main.HesapGecisi.aktifHesapGirdi');
        AnalyticsService.instance.setUserId(user.id);
        CrashReporter.arkaPlan(
            RemoteConfigService.instance.hesabiBildir(user.id),
            reason: 'main.hesabiBildir.giris');
        // Mağaza aboneliği (RevenueCat): yalnız `paywall_enabled` açıkken ve
        // anahtar build'e girmişken bağlanır; değilse hiçbir şey yapmaz.
        // Hak değişince anlık köprü + sunucu haklarını tazele (webhook
        // `premium_haklari`'na yazınca kalıcı kaynak orası olur).
        SatinAlmaService.instance.hakDegisti = (aktif) {
          if (!mounted) return;
          ref.read(magazaPremiumProvider.notifier).state = aktif;
          ref.invalidate(premiumHaklariProvider);
        };
        CrashReporter.arkaPlan(
            SatinAlmaService.instance.kullaniciyiBagla(user.id),
            reason: 'SatinAlmaService.kullaniciyiBagla');
        final isPremium = ref.read(effectivePremiumProvider);
        AnalyticsService.instance.setUserProperty(
          name: 'user_type',
          value: isPremium ? 'premium' : 'free',
        );
        DisclaimerService.instance.hasAccepted(user.id).then((accepted) {
          if (!mounted) return;
          setState(() => _disclaimerAccepted = accepted);
        });
        // Yeniden onay kapısı: güncel belge sürümlerine ve kayıt kutusu
        // taahhütlerine onay var mı. Onayı tam kullanıcıda cihaz izinden
        // döner (ağ yok); sorgu düşerse kapı yok sayılır (fail-open).
        _yasalKapi = null;
        final kapiKullanici = user.id;
        YasalOnayService.instance.kapiDurumu(kapiKullanici).then((d) {
          if (!mounted || _checkedUserId != kapiKullanici) return;
          setState(() => _yasalKapi = d);
        });
        OnboardingScreen.isCompleted(user.id).then((done) {
          if (!mounted) return;
          setState(() => _onboardingDone = done);
        });
        // Yenilikler ("What's New") — güncelleme sonrası bir kez.
        //
        // Onboarding'den AYRI ve ondan sonra gelir: yeni kullanıcı tanıtım
        // turunu görür, sürüm notunu görmez (`yeniNotlar` ilk kurulumda boş
        // döner). Karar `SurumNotuService`'te; burada yalnızca tetiklenir.
        CrashReporter.arkaPlan(
            _yenilikleriKontrolEt()
                .then((_) => _hediyeyiKontrolEt())
                .then((_) => _premiumBitisiniKontrolEt())
                .then((_) => _demoPremiumNiyetiniKontrolEt()),
            reason: 'main._yenilikleriKontrolEt');
        // Mevcut dövizli varlıklar için tarihsel kur migration'ı arka planda çalıştır
        FxRateMigrationService.instance.runFor(user.id);
        // Leaderboard opt-in server-side hydration: kullanıcı başka bir cihazda
        // katılmışsa (veya uygulamayı yeniden kurmuşsa) bayrağı geri getir.
        // Kaynak `profiles.leaderboard_opt_in` (0081), eski cihazlar için
        // snapshot kanıtı. Yön tek: sunucu → cihaz; cihaz → sunucu yazımı
        // yalnızca kullanıcının Katıl/Ayrıl eylemlerinde (`optInSunucuyaYaz`),
        // tercih sıfırlanması (hesap değişimi) sunucuya "ayrıldı" yazmasın.
        _hydrateLeaderboardOptIn(user.id);
        // BIST hisse kataloğu (0139): borsadaki tüm hisseler, sunucu her
        // sabah tazeler. Önbellek anında, sunucu yarım günde bir; hata
        // gömülü listede bırakır. Açılışı bekletmez.
        CrashReporter.arkaPlan(BistHisseKatalogu.instance.yukle(),
            reason: 'main.BistHisseKatalogu.yukle');
      }

      _syncInviteDelivery(user?.id);
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _authSubscription.close();
    _dataWaitTimer?.cancel();
    _portfolioWarmUp?.close();
    _partnersWarmUp?.close();
    _partnerAssetsWarmUp?.close();
    _portfoylerWarmUp?.close();
    _takipWarmUp?.close();
    for (final s in _profilWarmUp) {
      s.close();
    }
    PartnerInviteListenerService.instance.stop();
    IntradaySeriesCache.instance.surum.removeListener(_gunIciSeriGeldi);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Ortak gün içi önbelleğin Ben yuvasına YENİ seri yazıldı.
  ///
  /// ## Neden (kullanıcı kararı 2026-10-02: "Bugün kartı, günlük kartı,
  /// canlı etkinlik ve widget hepsi senkron olmalı")
  /// Widget ve Live Activity yalnızca portföy yayınında yazılıyordu. Bugün
  /// kartı ya da Performans taze seri çektiğinde (nabız, sekmeye dönüş)
  /// bu iki yüzey bir sonraki fiyat yayınına kadar ESKİ seriyle hesaplanmış
  /// rakamı tutuyordu (ölçüldü: açılıştan sonra widget +₺335, uygulama
  /// +₺148). Yeni seri gelince ikisi de hemen yeniden yazılır; hesap aynı
  /// önbellekten okur, ağa çıkmaz. Yalnız Ben yuvası: widget ve kilit
  /// ekranı kişisel defteri gösterir.
  void _gunIciSeriGeldi() {
    final c = IntradaySeriesCache.instance;
    if (c.sonGuncellenen != c.benAnahtari) return;
    final async = ref.read(portfolioProvider);
    // Yerleşik veri kuralı portföy dinleyicisiyle aynı (kullanıcı
    // değişiminde AsyncLoading önceki kullanıcının defterini taşır).
    if (async.isLoading) return;
    final snapshot = async.valueOrNull;
    if (snapshot == null || snapshot.assets.isEmpty) return;
    final hideBalance = ref.read(balanceHiddenProvider);
    HomeWidgetService.instance.lockScreenAmounts =
        ref.read(lockScreenAmountsProvider);
    CrashReporter.arkaPlan(
        HomeWidgetService.instance
            .updateWithChart(snapshot, hideBalance: hideBalance),
        reason: 'main.gunIciSeri.updateWithChart');
    CrashReporter.arkaPlan(
        LiveActivityService.instance.sync(snapshot, hideBalance: hideBalance),
        reason: 'main.gunIciSeri.LiveActivityService.sync');
  }

  Future<void> _hydrateLeaderboardOptIn(String userId) async {
    try {
      final current = ref.read(leaderboardOptInProvider);
      if (current) return; // Zaten açık, network'e gitme.
      final server = await LeaderboardService.instance.hasServerSideOptIn(userId);
      if (server && mounted) {
        await ref.read(leaderboardOptInProvider.notifier).set(true);
      }
    } catch (_) {}
  }

  Future<void> _syncInviteDelivery(String? userId) async {
    try {
      if (userId == null || userId.isEmpty) {
        await RemotePushService.instance.stop();
        await PartnerInviteListenerService.instance.stop();
        return;
      }

      if (RemotePushService.instance.isAvailable) {
        await PartnerInviteListenerService.instance.stop();
        // Cron tetiklendiğinde portföy analizi başlat.
        RemotePushService.instance.onSignalAnalyzeRequest = (slot) {
          _triggerSignalAnalysis(slot);
        };
        await RemotePushService.instance.start(userId);

        // Sinyal tercihlerini sunucuyla eşitle.
        //
        // Sunucuda kayıt varsa o kazanır (cihaza indirilir); yoksa yerel
        // değerler yukarı taşınır. Yön önemli: her girişte yereli yukarı
        // basmak, yeni cihazda varsayılanların kullanıcının gerçek
        // ayarlarını ezmesine yol açıyordu.
        //
        // Beklenmez (unawaited): push kurulumunu ve açılışı yavaşlatmasın.
        CrashReporter.arkaPlan(syncSignalPreferencesOnLogin(ref), reason: 'main.syncSignalPreferencesOnLogin');
        return;
      }

      await RemotePushService.instance.stop();
      await PartnerInviteListenerService.instance.start(userId);
    } catch (_) {
      // Firebase/push servisi hazır değilse auth akışını engelleme
    }
  }

  /// GA4 user property için varlık sayısını bucket'a çevir (sayı yerine
  /// audience segmentation daha kolay olur).
  /// Yeni geçilen kilometre taşlarını kaydeder ve gerekiyorsa kutlar.
  ///
  /// Ana ekranın kurulmasını beklerken iki yoklama arası.
  ///
  /// Bir HAREKET süresi değil, bu yüzden `SandikMotion` kullanılmıyor:
  /// burada animasyon yok, ekranın hazır olmasını bekleyen bir yoklama var.
  /// `milliseconds` yerine `seconds` yazılması da bilinçli — `design_token_leak`
  /// çıplak milisaniyeleri sayıyor ve bu sabit bir tasarım değeri değil.
  ///
  /// 20 deneme × 1 sn = 20 sn üst sınır; disclaimer + onboarding + kilit
  /// zincirinin tamamı için fazlasıyla yeterli, aşılırsa sheet sessizce
  /// atlanır (bir sonraki açılışta yeniden denenir).
  static const _yenilikYoklamaAraligi = Duration(seconds: 1);

  /// Güncelleme sonrası "Yenilikler" sheet'i — açılışta bir kez.
  ///
  /// **Neden burada, portföy dinleyicisinde değil:** sürüm notu portföyden
  /// bağımsızdır; orada olsaydı varlığı olmayan kullanıcı hiç görmezdi ve
  /// portföy her değiştiğinde yeniden değerlendirilirdi.
  ///
  /// **Neden gecikme var:** oturum açılır açılmaz ana ekran kurulmamış
  /// olabilir (disclaimer, onboarding, biyometrik kilit sırayla önüne
  /// geçebilir). Sheet'i o ekranların üstüne açmak, kullanıcıyı kilidi
  /// açmadan içeriğe bakar hâle getirirdi. Gecikme yerine ekran koşulunu
  /// doğrudan kontrol etmek daha doğru: kilit açık ve onboarding bitmiş
  /// olmalı.
  Future<void> _yenilikleriKontrolEt() async {
    final notlar = await SurumNotuService.instance.gosterilecekler();
    if (notlar.isEmpty || !mounted) return;
    // Bütün maddeler bayrak arkasında ve bayrak bu platformda kapalıysa
    // (1.1.7 Premium notu Android'de) boş sayfa açılmaz; not "görüldü"
    // sayılmaz, maddeler görünür olunca bir sonraki sürümle birlikte gelir.
    final rc = RemoteConfigService.instance;
    final gorunurVar = notlar.any((n) => n.yenilikler
        .any((y) => y.bayrak == null || rc.bayrakAcik(y.bayrak!)));
    if (!gorunurVar) return;

    // Ana ekran gerçekten kurulana kadar bekle. `_locked` ve
    // `_onboardingDone` build'de değerlendiriliyor; sheet yalnızca ikisi de
    // uygun olduğunda açılmalı.
    for (var deneme = 0; deneme < 20; deneme++) {
      if (!mounted) return;
      if (_onboardingDone == true && _yasalKapilarGecildi && !_locked) {
        break;
      }
      await Future<void>.delayed(_yenilikYoklamaAraligi);
    }
    if (!mounted ||
        _locked ||
        _onboardingDone != true ||
        !_yasalKapilarGecildi) {
      return;
    }

    final ctx = appNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    await YeniliklerSheet.goster(ctx, notlar);
  }

  /// Erken kullanıcı hediyesi sayfası (Balina S13-A, 2026-10-05): sunucuda
  /// geçerli bir 'erken_kullanici' hakkı varsa BİR KEZ. Yeniliklerden SONRA
  /// (zincir `_yenilikleriKontrolEt().then`): iki sheet üst üste açılmasın.
  /// Paywall kapalıyken `premiumHaklariProvider` sorgu atmaz, boş döner →
  /// hiçbir şey olmaz.
  Future<void> _hediyeyiKontrolEt() async {
    if (!mounted || !ref.read(paywallVisibleProvider)) return;
    if (ref.read(premiumHediyeGosterildiProvider)) return;
    await ref.read(premiumHaklariProvider.future);
    if (!mounted) return;
    final hak = ref.read(gecerliPremiumHakkiProvider);
    if (hak == null || !hak.hediye || hak.bitis == null) return;
    for (var deneme = 0; deneme < 20; deneme++) {
      if (!mounted) return;
      if (_onboardingDone == true && _yasalKapilarGecildi && !_locked) break;
      await Future<void>.delayed(_yenilikYoklamaAraligi);
    }
    if (!mounted ||
        _locked ||
        _onboardingDone != true ||
        !_yasalKapilarGecildi) {
      return;
    }
    final ctx = appNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    await ref.read(premiumHediyeGosterildiProvider.notifier).set(true);
    if (!ctx.mounted) return;
    await PremiumHediyeSayfasi.goster(ctx, hak);
  }

  /// Premium bittiyse bir kez söyle (paywall incelemesi, 2026-10-20:
  /// hediye; Ar-Ge 14 Kas #1: deneme ve yenilenmeyen abonelik de). Hediye
  /// sayfasıyla aynı bekleme kuralları; aynı bitiş için ikinci kez açılmaz,
  /// yeni hak alınıp yeniden biterse (yeni bitiş) yeniden söylenir.
  Future<void> _premiumBitisiniKontrolEt() async {
    if (!mounted || !ref.read(paywallVisibleProvider)) return;
    await ref.read(premiumHaklariProvider.future);
    if (!mounted) return;
    final bitis = ref.read(premiumBitmisProvider);
    if (bitis == null) return;
    if (ref.read(premiumBittiSoylenenProvider) == bitis.anahtar) return;
    for (var deneme = 0; deneme < 20; deneme++) {
      if (!mounted) return;
      if (_onboardingDone == true && _yasalKapilarGecildi && !_locked) break;
      await Future<void>.delayed(_yenilikYoklamaAraligi);
    }
    if (!mounted ||
        _locked ||
        _onboardingDone != true ||
        !_yasalKapilarGecildi) {
      return;
    }
    final ctx = appNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    await ref.read(premiumBittiSoylenenProvider.notifier).set(bitis.anahtar);
    if (!ctx.mounted) return;
    // Hediyede metin değişmez (2026-10-20 metni birebir); ücretli bitişte
    // sınırın üstünde kalan kendi sayıları (tur 22).
    await PremiumBittiSayfasi.goster(ctx, bitis,
        kullanim: bitis.hediye
            ? null
            : premiumKullanimMetni(
                ctx.l10n, ref.read(premiumSinirUstuProvider)));
  }

  /// Örnek portföyde Premium kilidine dokunup hesap açan kişiye Premium
  /// ekranı BİR KEZ, o kilidin kartıyla (görünürlük turu 2026-12-12; niyet
  /// ve sınırları `DemoPremiumNiyeti`'nde). Zincirin sonunda: yenilikler,
  /// hediye ve bitiş sayfalarıyla üst üste binmez. Yer [_kutlamaYeriUygun]
  /// ile aynı kural (tanıtım turu oynarken, üstte sayfa varken açılmaz).
  /// Yer bu oturumda hiç uygun olmazsa niyet silinmez, süresi içinde bir
  /// sonraki açılışta yeniden denenir.
  Future<void> _demoPremiumNiyetiniKontrolEt() async {
    if (!mounted || !ref.read(paywallVisibleProvider)) return;
    if (!await DemoPremiumNiyeti.varMi()) return;
    if (!mounted) return;
    await ref.read(premiumHaklariProvider.future);
    if (!mounted) return;
    if (ref.read(premiumErisimProvider)) {
      await DemoPremiumNiyeti.al();
      return;
    }
    for (var deneme = 0; deneme < 60; deneme++) {
      if (_kutlamaYeriUygun()) break;
      await Future<void>.delayed(_yenilikYoklamaAraligi);
    }
    if (!_kutlamaYeriUygun()) return;
    final kaynak = await DemoPremiumNiyeti.al();
    if (kaynak == null || !mounted || !_kutlamaYeriUygun()) return;
    final ctx = appNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    await PaywallScreen.show(ctx, source: kaynak);
  }

  /// Kutlama sheet'inin açılabileceği TEK yer: ana ekran, üstünde hiçbir
  /// şey yokken ve uygulama önplandayken. Kilit/onboarding/uyarı metni
  /// henüz aşılmadıysa, tanıtım turu oynuyorsa ya da kök rotanın üstünde bir
  /// sayfa/sheet/diyalog varsa (Yenilikler, izin istemi, varlık ekleme…)
  /// kutlama araya girmez.
  bool _kutlamaYeriUygun() {
    if (!mounted || _locked) return false;
    if (_onboardingDone != true || _disclaimerAccepted != true) return false;
    if (_yasalKapi?.gerekli != false) return false;
    if (tanitimTuruAktif) return false;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return false;
    }
    // Kök rotanın üstünde bir şey varsa (sayfa, bottom sheet, diyalog —
    // hepsi rota) `canPop` true döner.
    return appNavigatorKey.currentState?.canPop() == false;
  }

  /// Ayda en fazla BİR kutlama yapılır: kutlamanın değeri seyrekliğinden
  /// gelir. Eşikler yine de KAYDEDİLİR — kutlanmasa da geçilmiş sayılır,
  /// yoksa aylar sonra aynı eşik yeniden "yeni" görünürdü.
  ///
  /// **Doğru zaman ve yer** (2026-09-27 hatası: çıkış → giriş yapınca "2
  /// yıldır takiptesin" kutlaması + hemen ardından puan istemi geldi):
  /// * Fiyatlar bu oturumda YERLEŞMEDEN ölçülmez — yarım fiyatla düşük
  ///   toplam, fiyatlar gelince sahte bir "eşik geçildi" üretirdi.
  /// * Girişten sonraki ilk ölçüm ve yıl dönümü uzak yaş eşikleri SESSİZ
  ///   kaydedilir (`MilestoneService.ayir`).
  /// * Kutlama yalnız ana ekrandayken: kilit, onboarding, uyarı metni,
  ///   tanıtım turu, açık bir sayfa/sheet üstüne binmez. Yer uygun değilse
  ///   kutlanacaklar KAYDEDİLMEZ — bir sonraki uygun yayında yeniden denenir.
  /// * Her `await`'ten sonra kullanıcı yeniden doğrulanır: çıkış yapılmışsa
  ///   sheet giriş ekranının üstüne açılmaz.
  Future<void> _kilometreTasiKontrol(PortfolioState state) async {
    if (!RemoteConfigService.instance.milestonesEnabled) return;
    if (state.isLoading || state.lastUpdated == null) return;
    final user = ref.read(authProvider).valueOrNull;
    if (user == null) return;
    bool ayniKullanici() =>
        mounted && ref.read(authProvider).valueOrNull?.id == user.id;

    final now = DateTime.now();
    // Birikim serisi (bayrak `birikim_serisi`) yalnız KENDİ lotlarından:
    // Birlikte görünümünde `state.assets` ortağın defterini de taşır ve
    // ortağın alımı benim serimi uzatmamalı.
    final seri = RemoteConfigService.instance.birikimSerisi
        ? BirikimSerisiService.hesapla(
            [for (final a in state.assets) if (a.userId == user.id) a],
            now: now)
        : null;
    final gecilenler = MilestoneService.evaluate(
      assets: state.assets,
      totalTRY: DailySummary.liveTotalTRY(state),
      now: now,
      seri: seri,
    );
    // Kâr zirvesi eşiklerden bağımsız: 10 bin ₺'nin altındaki portföy de
    // kâr rekoru kırabilir. Yarım saatte bir bakılır.
    final sonKar = _karZirvesiSonDenetim;
    final karSirasi =
        sonKar == null || now.difference(sonKar) >= _karZirvesiDenetimAraligi;
    if (gecilenler.isEmpty && !karSirasi) return;

    final repo = MilestoneRepository.instance;
    final onceden = await repo.fetchReached(user.id);
    // Okuma hatasında hiçbir şey kutlanmaz (bkz. fetchReached).
    if (onceden.contains('__hata__') || !ayniKullanici()) return;

    final yeniler = gecilenler
        .where((m) => !onceden.contains('${m.kind}:${m.value}'))
        .toList();

    if (karSirasi) {
      _karZirvesiSonDenetim = now;
      final kar = await _karZirvesiOlc(state, onceden, now);
      if (!ayniKullanici()) return;
      if (kar != null && kar.ilk) {
        // İlk kayıt tabandır, kutlanmaz (`MilestoneService.karZirvesi`).
        await repo.recordReached(user.id, [kar.tas]);
      } else if (kar != null) {
        yeniler.add(kar.tas);
      }
    }
    final girisSonrasi = _kilometreTasiSessizKullanici == user.id;
    if (girisSonrasi) _kilometreTasiSessizKullanici = null;
    if (yeniler.isEmpty) return;

    final ayrim = MilestoneService.ayir(
      yeniler: yeniler,
      assets: state.assets,
      now: now,
      girisSonrasi: girisSonrasi,
      // Sunucuda hiç kaydı yok → mevcut portföyünü giriyor, bir şey geçmedi.
      ilkKez: onceden.isEmpty,
      seri: seri,
    );
    if (ayrim.sessiz.isNotEmpty) await repo.recordReached(user.id, ayrim.sessiz);
    if (ayrim.kutla.isEmpty || !ayniKullanici()) return;

    // Yer: yalnız ana ekran, üstünde hiçbir şey yokken. Değilse KAYDETME.
    final ctx = appNavigatorKey.currentContext;
    if (ctx == null || !_kutlamaYeriUygun()) return;

    await repo.recordReached(user.id, ayrim.kutla);
    if (!await MilestoneRepository.canCelebrate()) return;
    final secilen = MilestoneService.pickOne(ayrim.kutla);
    if (secilen == null || !ayniKullanici() || !_kutlamaYeriUygun()) return;

    await MilestoneRepository.markCelebrated();
    await repo.markShown(user.id, secilen);
    if (ctx.mounted && ayniKullanici()) await MilestoneSheet.show(ctx, secilen);

    // Kutlama KAPANDIKTAN sonra değerlendirme istemi. Kutlamanın üstüne
    // binmez: iki sheet art arda, ikisi de kapatılabilir. Kullanıcı az önce
    // "portföyün büyüdü" diye tebrik edildi — puan istemek için en doğru an
    // budur; karar ve sıklık `ReviewPromptService`'te.
    if (ctx.mounted) {
      await ReviewPromptSheet.belkiGoster(ctx, ReviewAni.kilometreTasi);
    }
  }

  /// Kâr zirvesi ölçümü — Performans › Özet'in 3 aylık kanonik serisiyle
  /// (`DonemOzetiYukleyici.seri`, aynı lotlar ve aynı motor). Haftalık
  /// sınır doluysa ağa çıkmaz. Seri son iyi kopyadan geldiyse ya da bir
  /// bileşeni hiç gelmediyse eksik sayılır: zirve uydurma sayıyla ilan
  /// edilmez.
  Future<({Milestone tas, bool ilk})?> _karZirvesiOlc(
      PortfolioState state, Set<String> onceden, DateTime now) async {
    if (!MilestoneService.karZirvesiBekleyebilir(onceden, now)) return null;
    try {
      final r = await HistoryService.tazelikle(() => DonemOzetiYukleyici.seri(
            SummaryPeriod.ucAy,
            DonemOzetiYukleyici.seriLotlari(state),
            now: now,
          ));
      return MilestoneService.karZirvesi(
        seri: r.sonuc.total,
        lotlar: DonemOzetiYukleyici.hesapLotlari(state),
        kayitli: onceden,
        now: now,
        eksikBilesen: r.bosBilesen || r.bayatZaman != null,
      );
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'main._karZirvesiOlc');
      return null;
    }
  }

  String _bucketAssetCount(int n) {
    if (n == 0) return '0';
    if (n <= 5) return '1-5';
    if (n <= 10) return '6-10';
    if (n <= 20) return '11-20';
    if (n <= 50) return '21-50';
    return '50+';
  }

  /// FCM data-message `signal_analyze_request` alındığında (günlük TR 11:00 &
  /// 15:00 cron), portföyü çeker ve teknik analiz servisiyle sinyalleri üretir.
  /// Yeni sinyaller `signal_notifications` tablosuna yazılır + local push atılır.
  /// [slot] cron'un hangi zaman slot'undan geldiği ('morning' | 'afternoon').
  Future<void> _triggerSignalAnalysis(String slot) async {
    try {
      final portfolio = ref.read(portfolioProvider).valueOrNull;
      if (portfolio == null || portfolio.assets.isEmpty) return;
      await ref
          .read(signalProvider.notifier)
          .analyzePortfolio(portfolio.assets, slot: slot);
    } catch (_) {
      // Sessizce yut — bir sonraki cron çağrısında yeniden denenir.
    }
  }

  /// Çözülmüş tema kararını uygulama DIŞI yüzeylere iter.
  ///
  /// Karar [SurfaceTheme] içinde verilir ve YALNIZCA buradan tetiklenir:
  /// tercih değişimi, öne dönüş ve (önplandayken) cihaz görünümü değişimi.
  /// Portföy dinleyicisi artık kararı yeniden ÇÖZMEZ, yalnızca okur —
  /// kilit ekranı renginin kendiliğinden salınması tam olarak oradaki
  /// yeniden örneklemeden geliyordu (bkz. `SurfaceTheme` dokümantasyonu).
  ///
  /// [force] ilk itiş içindir: süreç yeni doğduğunda karar değişmemiş olsa
  /// bile servis singleton'ları (`false` varsayılanı) ve widget'ın diskteki
  /// bayrağı diskten okunan kararla hizalanmalıdır.
  void _applySurfaceTheme({
    required bool trustDeviceBrightness,
    bool force = false,
  }) {
    final changed = SurfaceTheme.instance.update(
      ref.read(themeModeProvider),
      trustDeviceBrightness: trustDeviceBrightness,
    );
    if (!changed && !force) return;

    // Widget: palet bayrağı yazılır ve hemen yenilenir. Değeri servis
    // `SurfaceTheme`'den kendisi okur — buradan bool GEÇİLMEZ.
    CrashReporter.arkaPlan(HomeWidgetService.instance.applyTheme(), reason: 'main.HomeWidgetService.applyTheme');

    final la = LiveActivityService.instance;
    // Kilit ekranının SUNUCU ucu: tema satıra hemen yazılır.
    //
    // Bu, uygulama kapalıyken tek besleyen yol. Özetin (`summary`)
    // yazılmasını BEKLEMEZ: tema değişimi gösterim penceresi dışında
    // yapıldığında `sync` oturumu bitirip erken döner ve özet hiç
    // yazılmazdı — kullanıcı bulgusu "kill edince tema değişiyor" buydu.
    CrashReporter.arkaPlan(la.pushThemeToServer(), reason: 'main.la.pushThemeToServer');
    // Kilit ekranının YEREL ucu: ActivityKit'e update gitsin ki uygulama
    // önplandayken de anında dönsün.
    //
    // `_checkedUserId` kapısı ZORUNLU: portföy provider'ı lazy ve burada
    // `read` etmek onu ISITMA sırasının dışında kurar (bkz. `_warmUpData`).
    // Kullanıcı belli olmadan okumak, açılışta istenmeyen bir çekim başlatır.
    if (_checkedUserId == null) return;
    final snapshot = ref.read(portfolioProvider).valueOrNull;
    if (snapshot != null && snapshot.assets.isNotEmpty) {
      CrashReporter.arkaPlan(la.sync(
        snapshot,
        hideBalance: ref.read(balanceHiddenProvider),
      ), reason: 'main.la.sync');
    }
  }

  /// Cihazın görünümü değişti (Otomatik görünüm, Denetim Merkezi, ayar).
  ///
  /// **Yalnızca uygulama gerçekten önplandayken kabul edilir.** iOS arkaya
  /// alınan uygulamanın karesini TERS görünümde de yakalar ve bu geri
  /// çağrı o sırada ters parlaklıkla tetiklenir. Kabul edilirse yanlış
  /// palet hem ActivityKit'e hem sunucu satırına yazılır ve bir sonraki
  /// öne dönüşe kadar kilit ekranında kalır.
  @override
  void didChangePlatformBrightness() {
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    _applySurfaceTheme(trustDeviceBrightness: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt = DateTime.now();
      CrashReporter.arkaPlan(_persistBackgroundedAt(_backgroundedAt), reason: 'main._persistBackgroundedAt');
    } else if (state == AppLifecycleState.resumed) {
      CrashReporter.arkaPlan(_persistBackgroundedAt(null), reason: 'main._persistBackgroundedAt');
      // Uygulama günlerce açık kalabilir: katkı günü öne dönüşte de yakalanır.
      if (_besOtomatikKullanici != null) _besOtomatikKatki();
      // Remote Config yedek yolu (köprü sürümü, K1): `refresh()` hiçbir yerden
      // çağrılmıyordu; gerçek zamanlı bildirim kaçarsa açık uygulama sunucu
      // değişimini ancak soğuk açılışta görürdü. Prod'da RC'nin saatlik alt
      // sınırı ağ trafiğini zaten kısıtlar.
      CrashReporter.arkaPlan(RemoteConfigService.instance.refresh(),
          reason: 'main.RemoteConfigService.refresh');
      // Siri eylemi uygulama arkadayken bırakılmış olabilir (kanal
      // `geldi` haberini kaçırmış olabilir); öne dönüşte sorulur.
      CrashReporter.arkaPlan(SistemEylemleri.cek(),
          reason: 'main.SistemEylemleri.cek');
      // Arkadayken olan bir sistem görünümü değişimi burada yakalanır:
      // önplanda olmadığı için `didChangePlatformBrightness` onu bilinçli
      // olarak yutmuştu.
      _applySurfaceTheme(trustDeviceBrightness: true);
      final bg = _backgroundedAt;
      final bosluk = bg == null ? null : DateTime.now().difference(bg);
      _backgroundedAt = null;
      // Paywall ayarı sunucuda (0172): acil kapatma ya da kapı değiştiyse
      // açık uygulama öne dönüşte görsün, soğuk açılışı beklemesin. Yalnız
      // en az 5 dk arkada kalındıysa (2026-11-08): eskiden her öne dönüş
      // (bildirim çekmecesi, uygulamalar arası geçiş) bir istekti. Acil
      // kapatma en geç 5 dk + soğuk açılışta yansır.
      if (premiumAyariTazelenmeli(bosluk)) {
        ref.invalidate(premiumSunucuAyariProvider);
      }
      // **Uzun boşluk oturumu KAPATMAZ (yasin'in hata bildirimi,
      // 2026-10-13):** *"uzun süre bekleyen session kapanıyor ve login
      // ekranına yönlendiriyor"*. Eskiden kilidi kapalı kullanıcı 10 dk
      // arkada kalınca `logout()` ile çıkarılıyordu (2026-09 L2 "güvenlik
      // zaman aşımı"). Bu, kişisel portföy takibi için yanlış ödünleşimdi:
      // her uzun boşlukta şifre/Google/Apple girişi isteniyor, `logout()`
      // push token'ını da sunucudan siliyordu (bildirimler susuyordu).
      // Instagram, Gmail, banka dışı finans uygulamaları da boşlukta çıkış
      // yapmaz. Koruma isteyen kullanıcı için kilit var: token kasada
      // kalır, Face ID / ekran kilidi açar.
      //
      // Uzun boşlukta yalnızca hesap geçişinin cihaz doğrulamasına
      // güvenmesi biter (`HesapGecisi.cihazDogrulandi`): cihazın başındaki
      // kişi değişmiş olabilir.
      if (bosluk != null && bosluk >= _sessionTimeout) {
        HesapGecisi.instance.cihazDogrulandi = false;
      }
      // Kısa arka plan dönüşleri (bildirim çekmecesi, gelen arama)
      // kilit istemez; 30 sn üstü ister. Uzun boşluk da buradan kilitlenir
      // — eskiden ayrı daldı ve o dal aşağıdaki tazelemeleri (alarm,
      // bildirim merkezi, profil) atlıyordu.
      if (bosluk != null &&
          bosluk >= _lockAfter &&
          ref.read(biometricLockProvider) &&
          ref.read(authProvider).valueOrNull != null) {
        HesapGecisi.instance.cihazDogrulandi = false;
        setState(() => _locked = true);
      }
      // Öne dönüş açılış olarak sayılır; servis kısa arka plan
      // dönüşlerini kendi eler (bkz. RetentionTracker.oturumBoslugu).
      CrashReporter.arkaPlan(RetentionTracker.instance.recordLaunch(source: 'resume'), reason: 'main.RetentionTracker.recordLaunch');
      // Fiyat alarmı bildirimleri SUNUCUDA yazılır (0065) ve uygulama
      // arkadayken gelir; tazelenmezse kullanıcı push'u görüp uygulamayı
      // açtığında çan sayfası boş kalırdı. Sinyal listesi kendi akışında
      // zaten güncelleniyor.
      if (ref.read(authProvider).valueOrNull != null) {
        CrashReporter.arkaPlan(
          ref.read(priceAlertNotificationProvider.notifier).refresh(), reason: 'main.ref.read'
        );
        // Genel bildirimler (aylık/haftalık özet, brifing, TÜFE, takip
        // listesi, temettü, ortaklık — `app_notifications`, 0066) de
        // sunucuda yazılır ve uygulama arkadayken gelir. 2026-10-06'ya
        // kadar bu liste YALNIZCA açılışta okunuyordu: süreç arkada canlı
        // kaldıysa sabah gelen aylık özet çan sayfasında hiç görünmüyordu
        // (yasin: "aylık özeti kapattım, bildirim merkezinde göremedim").
        CrashReporter.arkaPlan(
          ref.read(appNotificationProvider.notifier).refresh(),
          reason: 'main.genelBildirimTazele',
        );
      }
      // Oturum ağ yokluğundan çözülememişse öne dönüldüğünde yeniden dene —
      // kullanıcı uçak modunu kapatıp uygulamaya döndüğünde kaldığı yerden
      // devam etsin, elle "Tekrar Dene"ye basmak zorunda kalmasın.
      if (ref.read(authProvider).hasError &&
          AuthService.instance.hasLocalSession) {
        ref.invalidate(authProvider);
      } else {
        // Offline'da minimal profille girildiyse gerçek profili tazele.
        ref.read(authProvider.notifier).refreshProfileIfStale();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final user = auth.valueOrNull;

    // Kullanıcı belli olur olmaz veri çekimini başlat. Burada yapılıyor çünkü
    // `build` auth'un her durumunda çalışır; `initState`'teki auth listener'ı
    // oturum geri yüklenirken kaçırılabiliyordu ve splash sonsuza kadar
    // bekliyordu. `_warmUpData` idempotent (??= ile korunuyor).
    if (user != null) _warmUpData();

    // Tema tercihi değişince uygulama DIŞI yüzeyleri tazele.
    //
    // Dinleyici BURADA, tek yerde: tercih eskiden iki yerden
    // değiştirilebiliyordu (Ayarlar'daki üçlü seçici ve Profil başlığındaki
    // hızlı geçiş) ve itişi ekranlara dağıtmak birini atlamak demekti —
    // Profil'deki geçiş tam olarak bunu yapıyordu, widget ve kilit ekranı
    // bir sonraki portföy yayınına kadar eski temada kalıyordu. Profil
    // geçişi 2026-10-04'te kaldırıldı; dinleyici yine burada kalır ki
    // ileride eklenecek ikinci bir giriş aynı hatayı tekrarlamasın.
    //
    // `_AuthGate` `MaterialApp.home`'dur, yani uygulama yaşadığı sürece
    // mount'tur; üstüne açılan ekranlardan yapılan değişim de buraya düşer.
    ref.listen<ThemeMode>(themeModeProvider, (_, __) {
      _applySurfaceTheme(trustDeviceBrightness: true);
    });

    // Admin hesabı Premium özellikleri paywall kapalıyken de görür
    // (2026-10-09). Provider'ı olmayan yerler (bildirim yönlendirmesi)
    // kararı `RemoteConfigService.yonetici`'den okur; burada yazılır.
    ref.listen<AsyncValue<bool>>(isPushAdminProvider, (_, next) {
      RemoteConfigService.instance.yonetici = next.valueOrNull == true;
    });

    // Deneme bitiş hatırlatması (Ar-Ge 14 Kas #3): dönem her okunduğunda
    // (açılış, satın alma, geri yükleme, hak tazelemesi) yeniden kurulur ya
    // da kaldırılır; karar `DenemeHatirlatici`'de. Dil arayüzünkü: navigator
    // henüz yoksa Türkçe (ana dil).
    ref.listen<AsyncValue<AbonelikDonemi?>>(abonelikDonemiProvider, (_, next) {
      if (next.isLoading || !next.hasValue) return;
      final ctx = appNavigatorKey.currentContext;
      final l10n = ctx != null && ctx.mounted
          ? ctx.l10n
          : lookupAppLocalizations(const Locale('tr'));
      CrashReporter.arkaPlan(
          ref.read(denemeHatirlaticiProvider).guncelle(next.value, l10n: l10n),
          reason: 'main.denemeHatirlatici');
    });

    // Tek aktif cihaz (0098): hesap başka cihazda açıldı → bu cihaz çıkar.
    // Dinleyici burada çünkü `_AuthGate` uygulama boyunca mount'tur; kapı
    // kararı hangi ekran açıkken değişirse değişsin buraya düşer. Çıkış
    // yerel kapsamlıdır (`signOut` varsayılanı) — aktif cihazın oturumuna
    // dokunmaz.
    ref.listen<AsyncValue<CihazKapisi>>(cihazKapisiProvider, (_, next) {
      if (next.valueOrNull != CihazKapisi.atildi) return;
      if (ref.read(authProvider).valueOrNull == null) return;
      _baskaCihazdaBildir();
      ref.read(authProvider.notifier).logout();
    });

    // BES otomatik katkı (0096): portföy kullanıcı için İLK kez yerleşince.
    // `isLoading` karesi atlanır: kullanıcı değişiminde AsyncLoading önceki
    // kullanıcının portföyünü taşır.
    ref.listen<AsyncValue<PortfolioState>>(portfolioProvider, (_, next) {
      final uid = ref.read(authProvider).valueOrNull?.id;
      if (uid == null || next.isLoading || !next.hasValue) return;
      // Açılış kopyası başka cihazda eklenmiş katkıları bilmeyebilir: katkı
      // kararı sunucudan okunmuş defterle verilir (çift katkı yazılmasın).
      if (next.valueOrNull?.onbellekKopyasi ?? false) return;
      if (_besOtomatikKullanici == uid) return;
      _besOtomatikKullanici = uid;
      _besOtomatikKatki();
    });

    // Spotlight dizini (iOS) açık pozisyonları izler. Yükleme karesi atlanır
    // (kullanıcı değişiminde önceki kullanıcının portföyü taşınır, bkz.
    // aşağıdaki "yerleşik veri" notu). Kilit açılıp kapanınca ve oturum
    // kapanınca da yeniden eşitlenir; ayrıntı `SistemEylemleri`.
    ref.listen<AsyncValue<PortfolioState>>(portfolioProvider, (_, next) {
      if (next.isLoading) return;
      _spotlightEsitle();
    });
    ref.listen<bool>(biometricLockProvider, (_, __) => _spotlightEsitle());

    // Tek varlık widget'ı (iOS 2026-10-24, Android 2026-10-25): seçim
    // listesi portföy + takip listesinden kurulur. Portföy her fiyat turunda yayınlandığı için takip
    // listesindeki değişiklik de en geç bir sonraki turda yazılır; takip
    // listesine AYRI dinleyici bağlanmaz — bağlamak onu her açılışta
    // yüklerdi (bkz. `VarlikWidgetService.guncelle`). Yükleme karesi
    // atlanır (önceki kullanıcının defteri taşınabilir).
    ref.listen<AsyncValue<PortfolioState>>(portfolioProvider, (_, next) {
      if (next.isLoading) return;
      _varlikWidgetiniYaz(next.valueOrNull);
    });
    ref.listen(authProvider, (_, next) {
      if (next.valueOrNull == null) _spotlightEsitle();
    });

    // Portföy varlık sayısı değişince analytics user property'sini güncelle.
    // Analytics dashboard'ta cohort analizi için gerekli.
    ref.listen<AsyncValue<PortfolioState>>(portfolioProvider, (prev, next) {
      // `isActive`: silinmiş lot'lar varlık sayısına girmemeli, yoksa
      // kullanıcı varlığını sildikçe sayı yerinde kalır.
      final prevCount = prev?.valueOrNull?.assets
              .where((a) => a.isBuy && a.isActive)
              .length ??
          -1;
      final currCount = next.valueOrNull?.assets
              .where((a) => a.isBuy && a.isActive)
              .length ??
          0;
      if (prevCount != currCount) {
        AnalyticsService.instance.setUserProperty(
          name: 'asset_count',
          value: _bucketAssetCount(currCount),
        );
      }

      // Bildirim iznini İLK VARLIK EKLENDİKTEN SONRA iste (Remote Config).
      //
      // Neden burada: bu dinleyici zaten portföyün her yazımını görüyor ve
      // izin istemek bir servis çağrısı — ekranların hiçbirine yeni bağımlılık
      // eklemiyor.
      //
      // `prev != null` ŞART: soğuk açılışta önceki state yoktur ve sayaç
      // -1'den gelir; bu kontrol olmadan portföyü dolu her kullanıcıya
      // uygulama her açılışta izin sormuş olurdu. Yalnızca oturum İÇİNDE
      // 0'dan 1'e geçiş gerçek bir "ilk varlık" anıdır.
      final ilkVarlikEklendi = prev != null && prevCount == 0 && currCount >= 1;

      if (RemoteConfigService.instance.pushPromptAfterFirstAsset &&
          ilkVarlikEklendi) {
        NotificationService.instance
            .requestPermission(promptContext: 'after_first_asset');
      } else if (RemoteConfigService.instance.pushPromptAfterFirstAsset &&
          !next.isLoading &&
          currCount >= 1) {
        // Açılışta portföyü zaten dolu olan kullanıcı: izin girişte artık
        // sorulmadığı için hiç sorulmamışsa burada BİR KEZ sorulur (cihaz
        // başına işaret; izin zaten belirliyse sistem diyalog göstermez).
        NotificationService.instance.varlikliKullaniciyaBirKezSor();
      }

      // Widget kurulum önerisi — aynı an, ama izin isteminden SONRA.
      //
      // Sıra önemli: ikisi de aynı karede tetiklenirse sistem izin diyaloğu
      // sheet'in üstüne biner ve kullanıcı iki soruyu birden görür. Sheet
      // bir kare geciktirilir; izin diyaloğu o ana kadar ekrana gelmiş olur.
      // Sheet kendi koşullarını (bayrak, tek seferlik işaret) kendi kontrol
      // eder, burada ek koşul yok.
      if (ilkVarlikEklendi) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final ctx = appNavigatorKey.currentContext;
          if (ctx != null) CrashReporter.arkaPlan(WidgetInstallSheet.maybeShow(ctx), reason: 'main.WidgetInstallSheet.maybeShow');
        });
      }

      // **Yalnızca YERLEŞİK veri işlenir** (2026-09-21).
      //
      // `PortfolioNotifier.build` `authProvider`'ı izler; kullanıcı
      // değişince Riverpod yeniden kurulumu `AsyncLoading` olarak yayınlar
      // ama ÖNCEKİ değeri korur: `next.valueOrNull` o karede ÇIKAN
      // kullanıcının portföyüdür, oturumdaki ise YENİ kullanıcı. Aşağıdaki
      // yüzeyler bunu alıp yeni kullanıcı adına işliyordu: Live Activity
      // özeti yeni kullanıcının `live_activity_sessions` satırına
      // yazılıyor, gün içi seri önbelleği eski defterle dolduruluyor ve
      // kilit ekranı bir sonraki tazelemeye kadar öncekinin kâr/zararını
      // gösteriyordu. Kilometre taşı da aynı yanlış veriyle ölçülürdü.
      //
      // Yükleme bitip `AsyncData` gelince aynı dinleyici yeniden çalışır;
      // hiçbir yayın kaçmaz, yalnızca ara kare atlanır.
      final yerlesik = next.isLoading ? null : next.valueOrNull;

      // Kilometre taşları — portföy her değiştiğinde değerlendirilir.
      //
      // Burada dinlemenin sebebi widget güncellemesiyle aynı: portföy
      // 10'dan fazla yerden yazılıyor ve her birine tek tek çağrı koymak
      // kaçınılmaz olarak birini atlar.
      final snapshotMs = yerlesik;
      if (snapshotMs != null && snapshotMs.assets.isNotEmpty) {
        CrashReporter.arkaPlan(_kilometreTasiKontrol(snapshotMs), reason: 'main._kilometreTasiKontrol');
      }

      // Ana ekran widget'ını tazele.
      //
      // Burada dinlemenin sebebi: portföy state'i 10'dan fazla yerden
      // yazılıyor (ekle/sil/sat/temettü/fiyat yenileme). Her birine tek tek
      // çağrı koymak kaçınılmaz olarak birini atlar; tek dinleyici hepsini
      // kapsar. Widget ikincil bir yüzey olduğu için await edilmez.
      //
      // `assets.isNotEmpty` koşulu ZORUNLU: uygulama açılırken portföy bir
      // an boş state ile yayınlanıyor ve widget'a ₺0 yazılıyordu — kullanıcı
      // ana ekranda bakiyesini bir anlığına SIFIR görüyordu. Gerçekten boş
      // portföy ile "henüz yüklenmedi" bu katmandan ayırt edilemediği için
      // güvenli taraf: yazma, son bilinen değer ekranda kalsın.
      final snapshot = yerlesik;
      if (snapshot != null && snapshot.assets.isNotEmpty) {
        // Fiyat turu ağdaysa yazım tur SONUNA ertelenir (2026-10-02 müşteri
        // testi). Bu iki yüzey gün içi seriyi ORTAK önbellekten ister ve
        // önbellek boşsa onu ÇEKER. Soğuk açılışta ilk yayın veritabanındaki
        // fiyatla, tur bitmeden geliyordu: seri altının gün başı referansı
        // yokken kuruluyor ("altın-yüzde altın yok"), "taze" damgasıyla
        // önbelleğe giriyor; splash ısıtması ve Bugün kartı 30 sn boyunca
        // aynı yuvayı taze bulup onu kullanıyordu. Ölçüldü: kart açılışta
        // −₺8.713 / −₺19.183, tur sonrası seriyle +₺6.551 — işaret ters.
        // Bugün kartı ve Performans bu kuralı zaten uyguluyordu
        // (`fiyatTurunuVeKareyiBekle`); önbelleği dolduran bu yol dışarıda
        // kalmıştı. Widget/kilit ekranı birkaç saniye son yazılan değerde
        // kalır — eski fiyattan rakam üretmekten iyidir.
        final notifier = ref.read(portfolioProvider.notifier);
        if (notifier.fiyatTuruSuruyor) {
          _yuzeyYaziminiTurSonunaBirak(notifier);
          return;
        }
        _gunIciYuzeyleriniYaz(snapshot);
      }
    });

    // Splash bittiğinde ana ekran birden belirmesin: iki ekran arasında
    // çapraz sönümleme yapılır. Karar mantığı _resolveScreen'de aynen durur —
    // AnimatedSwitcher yalnızca sonucun nasıl göründüğünü değiştirir.
    return AnimatedSwitcher(
      // 420ms → 240ms: bu geçiş her açılışta görülür ve UI hareketleri 300ms
      // altında kalmalı. Uzun süre burada "cilalı" değil, "yavaş açılıyor"
      // olarak okunuyordu.
      duration: SandikMotion.surfaceOf(context),
      switchInCurve: SandikMotion.enter,
      // Çıkan katman da ease-out: ease-in yavaş başlar ve kullanıcının en
      // dikkatli baktığı ilk anı geciktirir — arayüzü ağır hissettirir.
      switchOutCurve: SandikMotion.exit,
      // Varsayılan layoutBuilder giren/çıkan çocuğu üst üste bindirir; splash
      // sönerken ana ekran altında beliriyor olsun diye aynısı korunur.
      child: _ekranHazirBildir(_resolveScreen(auth, user)),
    );
  }

  /// Hesap geçişi perdesi bekliyorsa ve çizilen ekran splash değilse
  /// perdeye "hazırım" de (kare sonunda; build'de yan etki olmasın).
  Widget _ekranHazirBildir(Widget ekran) {
    // Kök kapı ekranının adı ölçüye (aynı ad arka arkaya sayılmaz).
    WidgetsBinding.instance
        .addPostFrameCallback((_) => EkranOlcumu.instance.kokEkran(ekran.key));
    final hazir = HesapGecisi.instance.yeniEkranHazir;
    if (!hazir.value && ekran.key != const ValueKey('splash')) {
      WidgetsBinding.instance.addPostFrameCallback((_) => hazir.value = true);
    }
    return ekran;
  }

  /// Tur sonuna ertelenmiş yazım için tek bekleyici var mı?
  bool _turSonuYazimBekliyor = false;

  /// Süren fiyat turu bitince (ve yeni defter bir kare sonra yayınlanınca)
  /// widget ve Live Activity'yi EN GÜNCEL defterle yazar. Tur boyunca gelen
  /// yayınlar tek bekleyicide birleşir. Bütçe gün içi seri ömrü: asılı tur
  /// yüzeyleri sonsuza kadar dondurmasın.
  void _yuzeyYaziminiTurSonunaBirak(PortfolioNotifier notifier) {
    if (_turSonuYazimBekliyor) return;
    _turSonuYazimBekliyor = true;
    CrashReporter.arkaPlan(() async {
      try {
        await notifier.fiyatTurunuVeKareyiBekle(
            enFazla: TazelikRitmi.gunIciSeriOmru);
      } finally {
        _turSonuYazimBekliyor = false;
      }
      if (!mounted) return;
      final async = ref.read(portfolioProvider);
      if (async.isLoading) return; // yükleme bitince dinleyici yeniden çalışır
      final son = async.valueOrNull;
      if (son == null || son.assets.isEmpty) return;
      _gunIciYuzeyleriniYaz(son);
    }(), reason: 'main.yuzeyYazimiTurSonu');
  }

  void _spotlightEsitle() {
    final p = ref.read(portfolioProvider);
    CrashReporter.arkaPlan(
        SistemEylemleri.spotlightEsitle(
          assets: p.isLoading ? null : p.valueOrNull?.assets,
          userId: ref.read(authProvider).valueOrNull?.id,
          kilitli: ref.read(biometricLockProvider),
        ),
        reason: 'main.SistemEylemleri.spotlight');
  }

  /// Tek varlık widget'ının (iOS + Android) seçim listesi ve fiyatları.
  ///
  /// Yalnız oturumdaki kullanıcının kendi lot'ları (ortak lot'u değil) ve
  /// takip listesi — o da yalnız zaten yüklenmişse; yüklenmemişse servis
  /// widget kuruluyken [takipYukle] ile ister. Servis iOS/Android dışında
  /// no-op.
  void _varlikWidgetiniYaz(PortfolioState? durum) {
    if (!VarlikWidgetService.etkin) return;
    final uid = ref.read(authProvider).valueOrNull?.id;
    if (uid == null) return;
    final takip = ref.exists(watchlistProvider)
        ? ref.read(watchlistProvider).valueOrNull
        : null;
    CrashReporter.arkaPlan(
        VarlikWidgetService.instance.guncelle(
          lotlar: (durum?.assets ?? const <Asset>[])
              .where((a) => a.userId == uid),
          takip: takip,
          takipYukle: () => ref.read(watchlistProvider.future),
        ),
        reason: 'main.VarlikWidgetService.guncelle');
  }

  /// Ana ekran widget'ı + Live Activity yazımı (portföy dinleyicisinin
  /// yaptığı iş; gerekçeler dinleyicide).
  void _gunIciYuzeyleriniYaz(PortfolioState snapshot) {
    final hideBalance = ref.read(balanceHiddenProvider);
    // **Tema BURADA ne çözülür ne de itilir.**
    //
    // Bu dinleyici her portföy yayınında çalışıyor: fiyat tazeleme,
    // sekme değişimi, varlık ekleme — dakikada birkaç kez. Eskiden
    // burada `resolveThemeIsLightNow` çağrılıyor, yani cihaz görünümü
    // yeniden ÖRNEKLENİYORDU. Tercih "Sistem" iken (varsayılan bu) ve
    // özellikle iOS arkaya alınan kareyi ters görünümde yakalarken
    // yanlış değer hem ActivityKit'e hem `live_activity_sessions`
    // satırına yazılıyor, sunucu onu 5 dakikada bir push'luyordu:
    // kilit ekranı rengi kullanıcı hiçbir şey değiştirmeden salınıyordu.
    //
    // Karar artık [SurfaceTheme] içinde yaşar; iki servis de onu
    // getter üzerinden okur (`themeIsLight`), yani atanacak bir alan
    // kalmadı — itmeyi unutmak mümkün değil.
    // Kilit ekranı widget'ı Canlı Etkinlik'in tutar tercihini okur
    // (karar 4.4). Güncellemeden ÖNCE atanır: sonra atansaydı bu yazım
    // eski değeri taşırdı.
    HomeWidgetService.instance.lockScreenAmounts =
        ref.read(lockScreenAmountsProvider);
    // Kilit widget'ı açık Canlı Etkinlik'in (sunucunun dakikalık) rakamını
    // okusun mu — etkinliğin dakikalık bayrağıyla aynı.
    HomeWidgetService.instance.canliEtkinligiIzle =
        RemoteConfigService.instance.canliEtkinlikDakikalik;
    CrashReporter.arkaPlan(HomeWidgetService.instance.updateWithChart(
      snapshot,
      hideBalance: hideBalance,
    ), reason: 'main.HomeWidgetService.updateWithChart');
    // iOS kilit ekranı / Dynamic Island. Aynı dinleyiciye bağlanır çünkü
    // aynı gerekçe geçerli: portföy 10'dan fazla yerden yazılıyor ve
    // her birine tek tek çağrı koymak kaçınılmaz olarak birini atlar.
    // Servis kendi içinde seans saatini ve tekrar eden içeriği eler;
    // burada koşul yok. Android'de kanal kayıtlı değildir, sessizce geçer.
    // Kilit ekranında tutar tercihi servise BURADA aktarılır: servis
    // provider okuyamaz (Riverpod'a bağlı değil, singleton).
    final la = LiveActivityService.instance;
    la.showAmountsOnLockScreen = ref.read(lockScreenAmountsProvider);
    // Ada'daki "Tutarı gizle" düğmesi Premium (2026-11-15); paywall
    // kapalıyken kimse kilitli değildir, düğme herkese.
    la.gizleDugmesi = !ref.read(premiumKilitliProvider);
    la.startMinute = ref.read(liveActivityStartProvider);
    la.endMinute = ref.read(liveActivityEndProvider);
    la.includeWeekend = ref.read(liveActivityWeekendProvider);
    // Uygulama kapalıyken dakikalık tazeleme (2026-10-03) — bayrak
    // kapalıyken satıra tarif yazılmaz, sunucu eski davranışı sürdürür.
    la.dakikalikGuncelleme =
        RemoteConfigService.instance.canliEtkinlikDakikalik;
    // Kullanıcının seçtiği push sıklığı (27 Kas 2026); bayrak kapanınca
    // "Her dakika" sunulmadığı için etkin değer bayrağa göre çözülür.
    la.yenilemeDk = yenilemeEtkin(
        ref.read(liveActivityYenilemeProvider),
        canliEtkinlikYenilemeSecenekleri(dakikalik: la.dakikalikGuncelleme));
    // Tek varlık widget'ının tazeleme aralığı. Oturum kapanışı depoyu
    // boşaltır; her senkronda yazmak (aynı değer elenir) onu geri getirir.
    CrashReporter.arkaPlan(
        HomeWidgetService.instance
            .widgetYenilemesiniYaz(ref.read(widgetYenilemeProvider)),
        reason: 'main.widgetYenilemesiniYaz');
    CrashReporter.arkaPlan(LiveActivityService.instance.sync(
      snapshot,
      hideBalance: hideBalance,
    ), reason: 'main.LiveActivityService.sync');
  }

  /// Portföy + ortak verisi ana ekranı çizmeye yetecek kadar hazır mı?
  ///
  /// Hata da "hazır" sayılır — HomeScreen kendi hata görünümünü gösterir,
  /// splash'te kilitlenmemeli.
  ///
  /// Saf karar mantığı `splashVeriHazir` içinde (test edilebilir olsun diye);
  /// burada yalnızca provider'lar `watch` edilip oraya aktarılır.
  bool _veriHazir() {
    final portfolio = ref.watch(portfolioProvider);
    // Önce ortak LİSTESİ çözülmeli. `activePartnersProvider` yüklenirken boş
    // liste döndürdüğü için, beklenmezse "ortak yok" sanılıp kapıdan geçilir;
    // liste sonradan dolunca HomeScreen ortak varlıklarını beklemek üzere
    // kendi loading'ini açar — çift loading'in bir ayağı buydu.
    final partnerList = ref.watch(partnersProvider);
    final partnerListSettled = partnerList.hasValue || partnerList.hasError;
    if (!partnerListSettled) return false;

    final partners = ref.watch(activePartnersProvider);
    final partnerAssets =
        partners.isEmpty ? null : ref.watch(allPartnerAssetsProvider);

    final portfoyler = ref.watch(portfoylerProvider);
    final takip = ref.watch(watchlistProvider);
    bool cozuldu(AsyncValue<Object?> v) => v.hasValue || v.hasError;

    return splashVeriHazir(
      portfolioSettled: portfolio.hasValue || portfolio.hasError,
      ustSeritHazir: cozuldu(portfoyler) && cozuldu(takip),
      partnerListSettled: partnerListSettled,
      ortakVar: partners.isNotEmpty,
      acilisHazir: _acilisHazir,
      partnerAssetsSettled:
          partnerAssets != null &&
              (partnerAssets.hasValue || partnerAssets.hasError),
    );
  }

  /// Kilit ekranı (soğuk açılış ve öne dönüş kilidi). Görünüşü açılış
  /// karesinin aynısı (bkz. [LockScreen], [SandikLoadingScreen]).
  Widget _kilitEkrani(AppUser user) {
    _lockAtLaunchFor = user.id;
    _locked = true;
    _kilitDurumu(true);
    return LockScreen(
      key: const ValueKey('lock'),
      onUnlocked: () {
        // Cihazın sahibi doğrulandı: hesap geçişinde yeni kapı kilidi
        // ikinci kez sormaz (bkz. `HesapGecisi.cihazDogrulandi`).
        HesapGecisi.instance.cihazDogrulandi = true;
        setState(() => _locked = false);
      },
      // Cihaz artık kimseyi doğrulayamıyorsa (ekran kilidi kaldırılmış)
      // kilit koruma sağlamıyor, yalnızca sahibini dışarıda tutuyor.
      // Tercihi kapat ve içeri al — bkz. `LockScreen` dokümanı.
      onKilidiKapat: () async {
        await ref.read(biometricLockProvider.notifier).set(false);
        if (mounted) setState(() => _locked = false);
      },
      // Başka hesaba geçiş. Zaman aşımı artık çıkış değil KİLİT
      // uyguladığından (yukarıdaki iki dal) kullanıcı hep kendi
      // oturumuna dönüyor; bu düğme olmadan başka hesaba geçmek için
      // önce Face ID'den geçmek gerekiyordu. Kilidi açmaz — oturumu
      // siler ve giriş ekranına döner.
      onCikisYap: () async {
        await ref.read(authProvider.notifier).logout();
        if (!mounted) return;
        setState(() {
          _locked = false;
          _lockAtLaunchFor = null; // sıradaki kullanıcı için yeniden sorulsun
        });
      },
    );
  }

  /// Hangi ekranın gösterileceğine karar verir. Sıra ve koşullar
  /// değiştirilmemelidir — auth/disclaimer/onboarding kapıları bu sıraya bağlı.
  Widget _resolveScreen(AsyncValue<AppUser?> auth, AppUser? user) {
    // Splash minimum süresi veya auth/disclaimer/onboarding yükleniyorsa loading göster.
    //
    // Kritik: `_veriHazir()` bu kapıda da ÇAĞRILIR (kısa devre olmasın diye
    // `||` zincirinin soluna değil, ayrı değişkene alınarak). Riverpod'da bir
    // provider yalnızca `watch` edildiği sürece canlı kalır; disclaimer/
    // onboarding beklenirken veri watch EDİLMEZSE bu kapı geçilir, HomeScreen
    // mount olur ve veri o an gelmemişse kendi loading'ini açar. Login sonrası
    // görülen ikinci loading tam olarak buydu — cold start'ta ise disclaimer
    // kontrolleri hızlı döndüğü için maskeleniyordu.
    final veriHazir = user == null || _veriHazir();
    if (!_splashDone ||
        (auth.isLoading && !auth.hasValue) ||
        (user != null &&
            (_disclaimerAccepted == null ||
                _yasalKapi == null ||
                _onboardingDone == null))) {
      return const SandikLoadingScreen(key: ValueKey('splash'));
    }

    // Cihaz kapısı (0098) — yasal onaydan, addan, turdan ve veri
    // beklemesinden ÖNCE: kayıtlı olmayan cihaz hesabın hiçbir yüzeyini
    // görmeden e-posta kodunu girer.
    if (user != null) {
      final kapi = _cihazKapisi(user);
      if (kapi != null) return kapi;
    }

    // Ana ekrana geçmeden önce portföy verisi de hazır olmalı. Aksi halde
    // splash biter, HomeScreen mount olur ve KENDİ loading'ini gösterir —
    // kullanıcının gördüğü "arka arkaya iki loading" tam olarak budur.
    // Veri `_warmUpData` ile splash sırasında zaten çekiliyor; burada sadece
    // tamamlanmasını bekliyoruz, yani ek gecikme getirmez.
    // Emniyet supabı: veri gelmezse (ağ yok, hata) splash'te takılı kalma —
    // `_dataWaitExpired` sonrası ana ekrana geç, HomeScreen kendi hata/boş
    // durumunu gösterir.
    // Kilit veri beklemesinden ÖNCE (yasin 2026-11-15, tek tip açılış).
    // Eskiden Face ID'li kullanıcı önce verinin gelmesini açılış karesinde
    // bekliyor, sonra AYRI bir kilit sayfası görüyor, Face ID'den sonra
    // ana sayfaya geçiyordu: iki bekleme, iki ayrı ekran. Şimdi kilit
    // açılış karesinin aynısıdır ve istem verinin yüklenmesiyle paralel
    // çıkar (`_veriHazir()` yukarıda izlenmeye devam eder). Kilit açılınca
    // veri hâlâ gelmediyse aşağıdaki kapı aynı kareyi göstermeyi sürdürür;
    // kilitsiz kullanıcı ile aynı geçişle ana sayfaya girilir. Yasal kapı
    // ve tur bu sıradan etkilenmez (ikisi de geçilmiş olmalı); ad kapısı
    // zaten kilidi bekliyordu.
    if (user != null &&
        _yasalKapilarGecildi &&
        _onboardingDone == true &&
        (_locked ||
            (_lockAtLaunchFor != user.id && _lockAtLaunchNeeded()))) {
      return _kilitEkrani(user);
    }

    if (user != null &&
        _yasalKapilarGecildi &&
        _onboardingDone == true &&
        !_dataWaitExpired &&
        !veriHazir) {
      return const SandikLoadingScreen(key: ValueKey('splash'));
    }

    // Oturum çözülemedi ama bu "oturum yok" demek DEĞİL: Supabase token'ı
    // yerelde duruyorsa kullanıcı hâlâ oturumdadır, yalnızca ağ yok.
    // Eskiden buradan doğrudan LoginScreen'e düşülüyordu — uçak modunda
    // kullanıcı oturumundan atılmış gibi görünüyordu.
    if (auth.hasError && AuthService.instance.hasLocalSession) {
      return SandikErrorView(
        key: const ValueKey('auth-offline'),
        error: auth.error!,
        onRetry: () => ref.invalidate(authProvider),
      );
    }

    if (user == null) {
      // Çıkışta kilit durumu sıfırlanır: bir sonraki hesap kendi tercihine
      // göre değerlendirilir, öncekinin kilidini devralmaz.
      _locked = false;
      _lockAtLaunchFor = null;
      _kilitDurumu(false);
      // Oturum az önce kapandıysa önceki kullanıcının açık ekranları
      // giriş ekranının üstünde kalmasın. YALNIZCA geçişte: girişten
      // açılan Kayıt / Şifremi unuttum ekranları her build'de kapanmasın.
      if (_oturumVardi) {
        _oturumVardi = false;
        _kokeDon();
      }
      // Girişten önce tanıtım (sadeleştirme 1, 2026-10-04; bayrak
      // `karsilama_tanitimi` 2026-10-05'te kaldırıldı, davranış kalıcı):
      // bu cihazda hiç oturum açılmadıysa önce uygulamanın ne yaptığı
      // anlatılır; giriş formu "Giriş yap"/"Atla" ile gelir.
      if (!ref.watch(karsilamaGorulduProvider)) {
        return const KarsilamaScreen(key: ValueKey('karsilama'));
      }
      return const LoginScreen(key: ValueKey('login'));
    }
    _oturumVardi = true;

    // Huni (0097): bu kurulumda ilk oturum. Sunucu bununla kurulumun
    // oturumsuz adımlarını kişiye bağlar. Tekrar eleme `HuniKaydi`'nde;
    // kare sonunda, build'de yan etki olmasın.
    if (!_huniGirisBildirildi) {
      _huniGirisBildirildi = true;
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => HuniKaydi.instance.kaydet(HuniAdimi.ilkGiris));
    }

    // Yeniden onay kapısı (2026-10-04; bayrağı 2026-10-05'te kalktı) —
    // yatırım uyarısı kapısıyla AYNI yerde, kullanıcı adından ve turdan
    // ÖNCE: Apple/Google ile ilk kez gelen kullanıcı Açık Rıza Metni'ni
    // sonuna kadar okuyup rızasını, kutuyla Koşulların kabulünü (+ 18+,
    // bilgilendirildim; 1.4) uygulamaya girmeden verir; zorunlu kullanıcı
    // adı ekranı ondan sonra AYNEN
    // gelir. İki yasal ekran art arda gelmesin diye yatırım uyarısı da
    // eksikse o metin bu ekrana girer ve `disclaimer_acceptances` aynı
    // çağrıyla (`kabulKaydet`) yazılır; yalnız uyarı eksikse aşağıdaki eski
    // ekran birebir gelir.
    final yasalKapi = _yasalKapi;
    if (yasalKapi != null && yasalKapi.gerekli) {
      final uyariDahil = _disclaimerAccepted == false;
      return YasalOnayKapisiScreen(
        key: const ValueKey('yasal-kapi'),
        userId: user.id,
        durum: yasalKapi,
        yatirimUyarisiDahil: uyariDahil,
        onTamam: () {
          if (uyariDahil) {
            AnalyticsService.instance.logSignupStep('disclaimer_accepted');
          }
          setState(() {
            _yasalKapi = YasalKapiDurumu.tamam;
            if (uyariDahil) _disclaimerAccepted = true;
          });
        },
      );
    }

    if (_disclaimerAccepted == false) {
      return DisclaimerAcceptanceScreen(
        key: const ValueKey('disclaimer'),
        userId: user.id,
        onAccepted: () {
          // Huni (F11). E-posta kaydında onay OTP ekranında kaydedilir ve
          // olay orada gider; bu dal sosyal giriş / eski hesap yoludur.
          AnalyticsService.instance.logSignupStep('disclaimer_accepted');
          setState(() => _disclaimerAccepted = true);
        },
      );
    }

    // Kullanıcı adı kapısı (0079, 2026-09-28) — yasal onaydan SONRA,
    // tanıtım turundan ÖNCE: tur gerçek ekranların üstünde çalışır ve adı
    // (ana ekran selamı, ortak kartı) gösterir. Açılış kilidi bekleyen
    // kullanıcıda burada açılmaz: kilidi açmadan hesabında değişiklik
    // yapılamasın; kilit sonrası ikinci kontrol aşağıda.
    final kilitBekliyor =
        _locked || (_lockAtLaunchFor != user.id && _lockAtLaunchNeeded());
    if (user.kullaniciAdiGerekli && !kilitBekliyor) {
      return const KullaniciAdiScreen(
          key: ValueKey('kullanici-adi'), zorunlu: true);
    }

    if (_onboardingDone == false) {
      return OnboardingScreen(
        key: const ValueKey('onboarding'),
        userId: _checkedUserId!,
        onComplete: () => setState(() => _onboardingDone = true),
      );
    }

    // Soğuk açılış: kilit tercihi açıksa ana ekran kurulmadan önce kilit.
    // Kullanıcı değişince (`_checkedUserId`) yeniden değerlendirilir.
    if (_locked || (_lockAtLaunchFor != user.id && _lockAtLaunchNeeded())) {
      return _kilitEkrani(user);
    }

    _kilitDurumu(false);

    // Kilit açıldıktan sonra: yukarıda kilit yüzünden atlanan ad kapısı.
    if (user.kullaniciAdiGerekli) {
      return const KullaniciAdiScreen(
          key: ValueKey('kullanici-adi'), zorunlu: true);
    }

    // Kilit TEKLİFİ — kilit kapısından SONRA, ana ekrandan ÖNCE.
    //
    // Sıra önemli: kilidi zaten açık olan kullanıcı yukarıdaki daldan
    // geçer ve buraya hiç uğramaz (`biometricLockProvider` true ise
    // teklif de gösterilmez). Teklif yalnızca kilidi KAPALI olana,
    // yalnızca BİR kez çıkar.
    //
    // Neden ana ekrandan önce: teklifin anlattığı kayıp (çıkış + push
    // kesintisi) kullanıcı uygulamayı ilk kez arkaya aldığında gerçekleşir.
    // Ana ekranın içine gömülen bir kart o ana kadar görülmeyebilir.
    //
    // Cihazda ekran kilidi YOKSA teklif hiç gösterilmez ve damgalanmaz
    // (`kilitYontemiProvider`): "aç" düğmesi yalnızca "desteklemiyor"
    // uyarısına çıkardı. Yanıt beklenirken splash sürer — anahtar aynı
    // olduğundan geçiş görünmez; sorgu milisaniyeler sürer.
    //
    // İlk varlıktan SONRA (plan F2, bayrak `lock_offer_after_first_asset`):
    // bkz. `_kilitTeklifiErtelendi`. Bayrak kapalıyken o fonksiyon hep
    // `false` döner ve bu blok birebir eski hâlindedir.
    if (!ref.watch(biometricLockProvider) &&
        !ref.watch(biometricLockOfferedProvider)) {
      if (!_kilitTeklifiErtelendi(user.id)) {
        final yontem = ref.watch(kilitYontemiProvider);
        if (yontem.isLoading) {
          return const SandikLoadingScreen(key: ValueKey('splash'));
        }
        final y = yontem.valueOrNull;
        if (y != null) return _kilitTeklifi(user.id, y);
      }
    }

    // Kayıt hunisinin son adımı (F11): ana ekran bu cihazda ilk kez.
    // Build'de yan etki olmasın diye kare sonunda; cihaz bayrağı ve süreç
    // içi tekrar eleme `KayitHunisi`'nde.
    if (!_anaEkranBildirildi) {
      _anaEkranBildirildi = true;
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => KayitHunisi.anaEkranIlkKez());
    }
    return const MainNavigationScreen(key: ValueKey('main'));
  }

  /// Bu süreçte `home_first_seen` denetimi tetiklendi mi — build her
  /// karede çalışır, kare sonu geri çağrısı bir kez kurulsun.
  bool _anaEkranBildirildi = false;

  /// Bu süreçte huni `ilk_giris` adımı tetiklendi mi (bkz. build).
  bool _huniGirisBildirildi = false;

  /// Kilit teklifinin bu OTURUM için ertelendiği kullanıcı.
  ///
  /// **Neden bir mandal, neden portföyü canlı izlemiyoruz (F2, 2026-09-29):**
  /// kapı `home:` rotasının kökünü değiştirir. Portföy canlı izlenseydi
  /// kullanıcı ilk varlığını KAYDETTİĞİ anda kök `MainNavigationScreen`'den
  /// `LockOfferScreen`'e dönerdi: Varlık Ekle rotası hâlâ üstte açıkken
  /// altındaki ana ekran (sekme durumu, tur, kilometre taşı kutlaması)
  /// sökülür, kullanıcı kaydet'e bastıktan sonra geri döndüğünde tanımadığı
  /// bir ekran görürdü — tam da "işlem ortasında bölme".
  ///
  /// Seçilen yol: karar teklifin gösterileceği ilk kapı değerlendirmesinde
  /// BİR KEZ verilir. O anda aktif varlık yoksa teklif bu oturum boyunca
  /// ertelenir; sonraki kapı değerlendirmesinde (soğuk açılış ya da yeniden
  /// giriş — teklifin anlattığı zaman aşımı çıkışı da bir yeniden giriştir)
  /// varlık varsa gösterilir. Böylece teklif her zaman ana ekrandan ÖNCE
  /// ve bir akışın ortasında değil, açılışın başında çıkar. Çıkışta
  /// sıfırlanır (`_authSubscription`), ikinci hesap kendi durumuna göre
  /// değerlendirilir.
  String? _kilitTeklifiErtelenen;

  bool _kilitTeklifiErtelendi(String userId) {
    // Bayrak kapalıyken portföye hiç bakılmaz: kapı eski hâlinde bir
    // provider'a bile fazladan dokunmasın (bozmama güvencesi §2.1).
    final bayrak = RemoteConfigService.instance.lockOfferAfterFirstAsset;
    if (!bayrak) return false;
    if (_kilitTeklifiErtelenen == userId) return true;
    // `read`, `watch` değil: portföy değişimi bu kararı yeniden açmaz
    // (yukarıdaki gerekçe). Kapı zaten portföyü splash'te bekledi.
    // Sahip damgası şart: kullanıcı değişiminde `AsyncLoading` önceki
    // kullanıcının defterini taşır; A'nın varlıkları B'ye teklif açmasın.
    final state = ref.read(portfolioProvider).valueOrNull;
    final bilinen = state != null && state.ownerId == userId;
    final ertele = kilitTeklifiErtelensin(
      bayrak: bayrak,
      aktifVarlikVar: bilinen ? aktifLotlar(state.assets).isNotEmpty : null,
    );
    if (ertele) _kilitTeklifiErtelenen = userId;
    return ertele;
  }

  /// Kilit teklifi ekranı ve iki sonucu — bkz. `LockOfferScreen`.
  Widget _kilitTeklifi(String userId, KilitYontemi yontem) {
    return LockOfferScreen(
      key: const ValueKey('lock-offer'),
      yontem: yontem,
      onKabul: () async {
        // Sıra: önce tercihi aç, sonra "soruldu" damgası. Ters sırada
        // ve arada çökme olursa kullanıcı hem kilitsiz kalır hem de
        // teklifi bir daha görmez.
        await ref.read(biometricLockProvider.notifier).set(true);
        await ref.read(biometricLockOfferedProvider.notifier).set(true);
        if (!mounted) return;
        // Teklifi az önce doğrulayarak geçti; hemen kilit ekranı
        // göstermek aynı doğrulamayı iki kez sormak olurdu.
        _lockAtLaunchFor = userId;
        HesapGecisi.instance.cihazDogrulandi = true;
        setState(() {});
      },
      onRet: () async {
        await ref.read(biometricLockOfferedProvider.notifier).set(true);
        if (mounted) setState(() {});
      },
    );
  }

  /// Tek cihaz çıkışını AÇIKLA: sebepsiz giriş ekranı arıza gibi görünür
  /// (2026-09-23 kararı). `logout()` ÖNCESİ çağrılır.
  void _baskaCihazdaBildir() {
    if (!mounted) return;
    sandikSnack(context, context.l10n.baskaCihazdaAcildi,
        kind: SandikSnackKind.warning);
  }

  /// Cihaz kapısının ekranı; kapı açıksa null.
  ///
  /// Yeniden değerlendirme (kullanıcı değişimi, "Tekrar dene") sırasında
  /// splash: `AsyncLoading` önceki kullanıcının kararını taşır, ona göre
  /// içeri almak yanlış hesaba kapı açmak olurdu.
  Widget? _cihazKapisi(AppUser user) {
    final kapi = ref.watch(cihazKapisiProvider);
    if (kapi.isLoading) {
      return const SandikLoadingScreen(key: ValueKey('splash'));
    }
    if (kapi.hasError) return _cihazKapisiHatasi(kapi.error!);
    switch (kapi.valueOrNull) {
      case CihazKapisi.otpGerekli:
        return OtpVerificationScreen(
          key: const ValueKey('cihaz-otp'),
          email: user.email,
          amac: OtpAmaci.cihaz,
        );
      case CihazKapisi.hata:
        return _cihazKapisiHatasi(context.l10n.cihazKapisiHata);
      case CihazKapisi.atildi:
        // Dinleyici çıkışı başlattı; giriş ekranı gelene kadar splash.
        return const SandikLoadingScreen(key: ValueKey('splash'));
      case CihazKapisi.serbest:
      case null:
        return null;
    }
  }

  Widget _cihazKapisiHatasi(Object hata) => Scaffold(
        key: const ValueKey('cihaz-hata'),
        backgroundColor: context.c.background,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SandikErrorView(
                  error: hata,
                  onRetry: () =>
                      ref.read(cihazKapisiProvider.notifier).yenidenDene(),
                ),
              ),
              TextButton(
                onPressed: () => ref.read(authProvider.notifier).logout(),
                style: TextButton.styleFrom(
                    foregroundColor: context.c.amberText),
                child: Text(context.l10n.cihazOtpVazgec),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );

  /// Soğuk açılışta kilit gerekiyor mu — kullanıcı başına BİR kez sorulur.
  ///
  /// Hesap geçişi kapıyı baştan kurar; cihazın sahibi bu süreçte kilitten
  /// zaten geçtiyse yeni hesap için ikinci kez sorulmaz (yasin, 2026-10-10;
  /// gerekçe `HesapGecisi.cihazDogrulandi`). Bayrak kapalıyken hesap geçişi
  /// yok: koşul birebir eski (`acik` false).
  String? _lockAtLaunchFor;
  bool _lockAtLaunchNeeded() => HesapGecisi.instance
      .acilisKilidiGerekli(kilitAcik: ref.read(biometricLockProvider));
}

