import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import 'crash_reporter.dart';
import 'huni_kaydi.dart';
import 'ozellik_olcumu.dart' show Ozellik;

/// Merkezi analytics servisi. Tüm event log'ları buradan geçer.
///
/// Firebase init başarısız olursa (debug build veya config eksik) sessizce
/// no-op çalışır — çağıran kodun try/catch ile sarmalanmasına gerek yok.
class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  FirebaseAnalytics? _analytics;
  bool _initialized = false;
  final Completer<void> _hazir = Completer<void>();

  /// [init] bitti (başarılı ya da değil). Ertelenmiş başlatmadan ÖNCE
  /// üretilen tek seferlik olaylar (`AcilisOlcumu`) bunu bekler.
  Future<void> get hazir => _hazir.future;

  Future<void> init() async {
    if (_initialized) return;
    try {
      _analytics = FirebaseAnalytics.instance;
      // Debug build'de analytics collection'ı kapat — gürültü olmasın
      await _analytics!.setAnalyticsCollectionEnabled(!kDebugMode);
      _initialized = true;
    } catch (e) {
      if (kDebugMode) debugPrint('AnalyticsService init failed: $e');
    } finally {
      if (!_hazir.isCompleted) _hazir.complete();
    }
  }

  FirebaseAnalyticsObserver? get navigatorObserver => _analytics == null
      ? null
      : FirebaseAnalyticsObserver(analytics: _analytics!);

  Future<void> setUserId(String? userId) async {
    if (_analytics == null) return;
    try {
      await _analytics!.setUserId(id: userId);
    } catch (_) {}
  }

  Future<void> setUserProperty({required String name, String? value}) async {
    if (_analytics == null) return;
    try {
      await _analytics!.setUserProperty(name: name, value: value);
    } catch (_) {}
  }

  /// Testte atılan olayı görmek için (Firebase'siz). Üretimde hep null.
  @visibleForTesting
  static void Function(String ad, Map<String, Object>? parametreler)?
      testDinleyici;

  Future<void> _log(String name, [Map<String, Object>? params]) async {
    testDinleyici?.call(name, params);
    if (_analytics == null) return;
    try {
      await _analytics!.logEvent(name: name, parameters: params);
    } catch (_) {}
  }

  // ── Ar-Ge ölçümleri (2026-10-21) ────────────────────────────────────────
  /// Hesap silindikten sonra isteğe bağlı seçilen neden; yalnız sabit kod
  /// (`hesap_silme_nedeni_sheet.dart`). Kimlik çağıran tarafta düşürülür.
  Future<void> logHesapSilmeNedeni(String kod) =>
      _log('hesap_silme_nedeni', {'neden': kod});

  /// Bir ayar değişti — yalnız anahtarın GÖVDESİ, değer asla
  /// (`AyarOlcumu`). 19 Kasım "dokunulmayan ayar" kararının verisi.
  Future<void> logAyarDegisti(String anahtar) =>
      _log('ayar_degisti', {'anahtar': anahtar});

  /// Soğuk açılış süreleri (`AcilisOlcumu`, Ar-Ge 23 Eki): ms, platform,
  /// defterin kaynağı. Kişisel veri yok.
  Future<void> logAcilisSuresi(Map<String, Object> parametreler) =>
      _log('acilis_suresi', parametreler);

  /// Ekran-içi özellik kullanıldı (Ar-Ge 25 Eki §3). Yalnız sabit kod
  /// ([Ozellik]); tekilleştirme (TR gününe göre günde bir) `OzellikOlcumu`'da.
  /// Doğrudan çağırma: `OzellikOlcumu.say` kullan.
  Future<void> logOzellikKullanildi(Ozellik ozellik) =>
      _log('ozellik_kullanildi', {'ozellik': ozellik.kod});

  // ── Auth ────────────────────────────────────────────────────────────────
  Future<void> logLogin({required String method}) =>
      _log('login', {'method': method});

  Future<void> logSignup({required String method}) =>
      _log('sign_up', {'method': method});

  Future<void> logLogout() => _log('logout');

  // ── Onboarding ──────────────────────────────────────────────────────────
  Future<void> logOnboardingStep(int step) =>
      _log('onboarding_step', {'step': step});

  Future<void> logOnboardingCompleted() => _log('onboarding_completed');

  Future<void> logOnboardingSkipped(int atStep) =>
      _log('onboarding_skipped', {'at_step': atStep});

  // ── Tam tanıtım turu (Ayarlar › "Tanıtım turunu yeniden izle") ─────────
  //
  // Neden ayrı olaylar (2026-10-20, Ar-Ge 17:15 #2): yukarıdaki üç olay
  // kısa (ilk açılış) ve tam turu AYIRMIYOR. "28 adımlık turu ekran başı
  // ipucuna çevirelim mi" kararı yalnız tam turun kaç kişi tarafından
  // başlatılıp kaçıncı adımda bırakıldığını soruyor. Davranış değişmez;
  // `adim` 0 tabanlı (`onboarding_skipped.at_step` ile aynı), `adim_sayisi`
  // turun o sürümdeki uzunluğu (adımlar eklenip çıktıkça oran okunabilsin).
  Future<void> logTamTurBasladi({required int adimSayisi}) =>
      _log('tam_tur_basladi', {'adim_sayisi': adimSayisi});

  Future<void> logTamTurAtlandi({required int adim, required int adimSayisi}) =>
      _log('tam_tur_atlandi', {'adim': adim, 'adim_sayisi': adimSayisi});

  Future<void> logTamTurBitti({required int adimSayisi}) =>
      _log('tam_tur_bitti', {'adim_sayisi': adimSayisi});

  // ── Portföy ─────────────────────────────────────────────────────────────
  /// [yol]: varlığın hangi ekleme yolundan geldiği (2026-10-20, Ar-Ge
  /// 13:15 #4 "ekleme yollarını say"; 19 Kasım sadeleştirme kararını
  /// besler). Değerler [eklemeYollari]; kişisel veri yok.
  Future<void> logAssetAdded({
    required String type,
    String? subCategory,
    String? yol,
  }) =>
      _log('asset_added', {
        'asset_type': type,
        if (subCategory != null) 'sub_category': subCategory,
        if (yol != null) 'yol': yol,
      });

  /// `asset_added.yol` değer kümesi — sabit ve küçük, Analytics panosunda
  /// kırılım olarak okunur. Sesli giriş ayrı bir yol değildir: klavye
  /// diktesi Hızlı Giriş'e yazar (`hizli_metin`).
  static const eklemeYollari = {
    'form', // Varlık Ekle formu (+ Al/Sat hızlı düzeltme, "Varlığı güncelle")
    'hizli_metin', // "Yazarak ekle" çok satırlı hızlı giriş
    'toplu', // Toplu Ekle'de elle eklenen kalem
    'ekstre', // Ekstre / metin / dosya içe aktarma
    'ekran_goruntusu', // Aracı kurum ekranının görüntüsünden
    'arama', // Arama sonucu / Karşılaştır'dan "Portföyüme ekle"
    'takip', // Takip listesi satırından
    'halka_arz', // Halka arz katılım kaydından
    'otomatik', // BES otomatik katkısı (kullanıcı eylemi değil)
    'bedelli', // Varlık sayfası ⋯ → Bedelli artırım (1 ₺ alış lotu)
  };

  Future<void> logAssetUpdated({required String type}) =>
      _log('asset_updated', {'asset_type': type});

  Future<void> logAssetDeleted({required String type}) =>
      _log('asset_deleted', {'asset_type': type});

  // ── Sinyal / Teknik analiz ──────────────────────────────────────────────
  Future<void> logSignalReceived({
    required String ticker,
    required String action,
    required double confidence,
    required String slot,
  }) =>
      _log('signal_received', {
        'ticker': ticker,
        'action': action,
        'confidence': confidence.round(),
        'slot': slot, // morning | afternoon | manual
      });

  Future<void> logSignalViewed(
          {required String ticker, required String action}) =>
      _log('signal_viewed', {'ticker': ticker, 'action': action});

  Future<void> logSignalDismissed({required String ticker}) =>
      _log('signal_dismissed', {'ticker': ticker});

  // ── Yenilikler (What's New) ─────────────────────────────────────────────
  //
  // Hangi sürümün notunun kaç kişiye ulaştığını ölçer. `adet` birikmiş
  // sürüm sayısı: 1'den büyükse kullanıcı aradaki sürümleri hiç açmamış.
  Future<void> logWhatsNewShown({
    required String surum,
    required int adet,
  }) =>
      _log('whats_new_shown', {'surum': surum, 'adet': adet});

  // ── Premium / Paywall (Faz 1'e hazırlık) ────────────────────────────────
  Future<void> logPremiumGateShown({required String feature}) =>
      _log('premium_gate_shown', {'feature': feature});

  Future<void> logPremiumUpgradeStarted({required String source}) =>
      _log('premium_upgrade_started', {'source': source});

  /// Huni kapı → paywall → satın alma TEK kaynak parametresiyle bağlanır
  /// (paywall incelemesi, 2026-10-20): `premium_gate_shown.feature` =
  /// `premium_upgrade_started.source` = buradaki `source`. Böylece hangi
  /// kilidin para ettiği kaynak başına okunur; `deneme` mağazanın deneme
  /// süresiyle başladığını söyler (deneme → ücretli dönüşüm ayrı sorulur).
  Future<void> logPremiumUpgradeCompleted({
    required String plan,
    String source = '',
    bool deneme = false,
  }) =>
      _log('premium_upgrade_completed', {
        'plan': plan,
        if (source.isNotEmpty) 'source': source,
        'deneme': deneme ? 1 : 0,
      });

  /// Satın al düğmesine basıldı ve mağaza yanıt verdi (Premium dengesi
  /// turu, 29 Kas). `premium_upgrade_started` paywall AÇILINCA atılıyor;
  /// 30 günde 15 açılış / 2 satın alma, kişinin düğmeye hiç basmadığını mı
  /// yoksa mağaza sayfasında mı vazgeçtiğini ayırmıyordu. `sonuc`:
  /// basarili, vazgecti, beklemede, hata, kullanilamaz, teklif_yok.
  Future<void> logPremiumSatinAlmaSonucu({
    required String source,
    required String plan,
    required String sonuc,
  }) =>
      _log('premium_purchase_result',
          {'source': source, 'plan': plan, 'sonuc': sonuc});

  /// Satın al düğmesine basıldı, mağaza çağrısından ÖNCE (GA4 turu,
  /// 6 Ara). `premium_purchase_result` mağaza yanıt verince gider; teklif
  /// okunamazsa ya da mağaza diyaloğu hiç açılmazsa basış görünmüyordu.
  /// `plan`: aylik / yillik.
  Future<void> logPremiumSatinAlBasildi({
    required String source,
    required String plan,
  }) =>
      _log('premium_satin_al_basildi', {'source': source, 'plan': plan});

  /// Paywall satın alınmadan kapandı (huni sızıntısı, kaynak başına).
  /// `sure` (görünürlük turu 2026-12-11): ne kadar açık kaldığının kovası
  /// (`paywallSureKovasi`: kisa/orta/uzun); "neden" sorusunun 30 sn eşiği
  /// tahmindi, veriyle seçilsin. Ham saniye gönderilmez.
  Future<void> logPremiumPaywallKapandi(
          {required String source, String? sure}) =>
      _log('premium_paywall_closed',
          {'source': source, if (sure != null) 'sure': sure});

  /// Paywall'u okuyup (≥30 sn) almadan kapatanın tek dokunuşluk nedeni
  /// (görünürlük turu 2026-12-10). Yalnız sabit kod: fiyat / gerek_yok /
  /// sonra; serbest metin yok (`paywall_neden_sheet.dart`).
  Future<void> logPremiumPaywallNeden(
          {required String source, required String neden}) =>
      _log('premium_paywall_neden', {'source': source, 'neden': neden});

  /// Premium dışa aktarım (2026-10-10): hangi belge, hangi biçim. Tutar ya
  /// da içerik gönderilmez.
  Future<void> logDisaAktarim({required String tur, required String bicim}) =>
      _log('disa_aktarim', {'tur': tur, 'bicim': bicim});

  // ── Sosyal ──────────────────────────────────────────────────────────────
  Future<void> logPartnerInviteSent() => _log('partner_invite_sent');
  Future<void> logPartnerInviteAccepted() => _log('partner_invite_accepted');

  // ── Genel ekran görüntüleme (manuel — observer olmayan yerler için) ────
  Future<void> logScreenView({required String screenName}) => _log(
        'screen_view',
        {'screen_name': screenName, 'screen_class': screenName},
      );

  // ══ Tutunma ölçümü ═══════════════════════════════════════════════════════
  //
  // Durum tutan taraf [RetentionTracker]'dır; buradaki metotlar yalnızca
  // gönderir. Tekrar eleme, kurulum tarihi ve "bir kez" mantığı orada.
  //
  // İSİMLENDİRME UYARISI — Firebase bazı event adlarını kendisi kullanır ve
  // bu adlarla gönderilen özel event'ler ya reddedilir ya da otomatik
  // toplananla karışır. Bu yüzden bilerek şu adlardan KAÇINILDI:
  //   session_start → app_launch
  //   notification_open / notification_receive → push_opened
  //   first_open → activation_milestone (milestone: first_asset)
  // Yeni event eklerken Firebase'in ayrılmış adlar listesini kontrol et.

  // ── Ritim ───────────────────────────────────────────────────────────────
  /// [source]: cold | resume | push | widget | live_activity
  Future<void> logAppLaunch({
    required String source,
    required int daysSinceInstall,
  }) =>
      _log('app_launch', {
        'source': source,
        'days_since_install': daysSinceInstall,
      });

  Future<void> logSessionDepth({
    required int screensViewed,
    required int secondsActive,
  }) =>
      _log('session_depth', {
        'screens_viewed': screensViewed,
        'seconds_active': secondsActive,
      });

  /// [kind]: data_freshness | monthly_contribution | partner
  Future<void> logStreakDay({
    required String kind,
    required int currentStreak,
  }) =>
      _log('streak_day', {'kind': kind, 'current_streak': currentStreak});

  // ── Aktivasyon ──────────────────────────────────────────────────────────
  /// [milestone]: first_asset | three_assets | push_granted | widget_used |
  /// first_week_survived
  Future<void> logActivationMilestone({
    required String milestone,
    required int daysSinceInstall,
  }) =>
      _log('activation_milestone', {
        'milestone': milestone,
        'days_since_install': daysSinceInstall,
      });

  // ── Bildirim yaşam döngüsü ──────────────────────────────────────────────
  /// `granted` int olarak gönderilir: Firebase bool parametreyi saklamaz,
  /// dashboard'da 0/1 ile filtrelemek gerekir.
  Future<void> logPushPermission({
    required bool granted,
    required String promptContext,
  }) =>
      _log('push_permission', {
        'granted': granted ? 1 : 0,
        'prompt_context': promptContext,
      });

  // ── Teşhis ──────────────────────────────────────────────────────────────

  /// Yavaş fiyat geçmişi çekimi (`HistoryService._fetchSafe`).
  ///
  /// Altın grafiğinin gecikmesi yapısal olarak düzeltildi ama gerçek ağda
  /// ölçülmedi; bu olay "hâlâ yavaş mı, hangi sembolde, zaman aşımı mı"
  /// sorusunu Firebase'den cevaplar. Yalnızca eşiği aşan çekimler gelir.
  Future<void> logSlowHistoryFetch({
    required String symbol,
    required int ms,
    required int points,
    required bool timedOut,
  }) =>
      _log('slow_history_fetch', {
        'symbol': symbol,
        'ms': ms,
        'points': points,
        'timed_out': timedOut ? 1 : 0,
      });

  /// TEFAS fon geçmişi çekiminin sonucu (`TefasService`, 2026-10-23).
  ///
  /// #240 fon başına isteği ikiye indirdi; bu sayaç bunun yetip yetmediğini
  /// gösterir. `dolu` dışındaki oran yüksek kalırsa fon geçmişi sunucu
  /// önbelleğine (`fon-seri`) alınır (Ar-Ge 23 Eki 20:45 #2). Fon kodu
  /// YAZILMAZ: soru "ne sıklıkla", "hangi fon" değil.
  /// [sonuc]: dolu | bos | http | hata. [periyod]: istenen kova (3 / 60).
  Future<void> logTefasGecmis({required String sonuc, required int periyod}) =>
      _log('tefas_gecmis', {'sonuc': sonuc, 'periyod': periyod});

  /// [type]: signal_alert | partner_invite | daily_brief | price_alert
  Future<void> logPushOpened({required String type, int? minutesSinceSent}) =>
      _log('push_opened', {
        'type': type,
        if (minutesSinceSent != null) 'minutes_since_sent': minutesSinceSent,
      });

  Future<void> logNotificationPrefChanged({
    required String channel,
    required bool enabled,
  }) =>
      _log('notification_pref_changed', {
        'channel': channel,
        'enabled': enabled ? 1 : 0,
      });

  // ── Widget yüzeyleri ────────────────────────────────────────────────────
  Future<void> logWidgetInstalled({
    required String platform,
    required String size,
  }) =>
      _log('widget_installed', {'platform': platform, 'size': size});

  /// [surface]: home_widget | lock_widget | live_activity | varlik_widget
  /// (iOS tek varlık widget'ı, 2026-10-25; `DeepLinkRouter.widgetYuzeyi`).
  Future<void> logWidgetTapped({required String surface}) =>
      _log('widget_tapped', {'surface': surface});

  // ── Değer anları ────────────────────────────────────────────────────────
  /// [kind]: portfolio_value | gold_count | portfolio_age | diversification
  Future<void> logMilestoneReached({
    required String kind,
    required String value,
  }) =>
      _log('milestone_reached', {'kind': kind, 'value': value});

  /// Mağaza değerlendirme istemi hunisi.
  ///
  /// [action]: `shown` | `later` | `feedback` | `review`.
  /// [moment]: `ReviewAni.name` ya da `settings`. Hangi anın puana
  /// dönüştüğü buradan okunur; dönüşmeyen an listeden çıkarılır.
  Future<void> logReviewPrompt({
    required String action,
    required String moment,
    String? source,
  }) =>
      _log('review_prompt', {
        'action': action,
        'moment': moment,
        if (source != null) 'source': source,
      });

  Future<void> logPercentileViewed({
    required int bucket,
    required int periodDays,
  }) =>
      _log('percentile_viewed', {
        'bucket': bucket,
        'period_days': periodDays,
      });

  /// [period]: monthly | yearly
  Future<void> logRecapViewed({required String period}) =>
      _log('recap_viewed', {'period': period});

  /// Özetin son sayfasına varıldı (paylaş + Premium satırı orada,
  /// 2026-12-12). `premium`: o an Premium satırı gösterildi mi.
  Future<void> logRecapSonSayfa(
          {required String period, required bool premiumSatiri}) =>
      _log('recap_son_sayfa',
          {'period': period, 'premium_satiri': premiumSatiri ? 1 : 0});

  Future<void> logRecapShared({
    required String period,
    required String channel,
  }) =>
      _log('recap_shared', {'period': period, 'channel': channel});

  /// [period]: gunluk | birHafta | birAy | altiAy | birYil
  ///
  /// Hangi dönemin gerçekten okunduğunu ölçer. Faz 2'de haftalık push
  /// kararı buna dayanacak: 1H sekmesi hiç açılmıyorsa o push'un
  /// gönderilecek bir karşılığı yok demektir.
  Future<void> logPeriodSummaryViewed({required String period}) =>
      _log('period_summary_viewed', {'period': period});

  // ── "Bugün" kartı ve hedef (2026-09-20) ─────────────────────────────────
  //
  // Kart "her gün değişen yüzey" olarak kuruldu; hangi satırın gerçekten
  // dokunulduğunu bilmeden hangisinin kalacağına karar verilemez. Gösterim
  // günde bir kez (kart her build'de yeniden kurulur, her build ayrı olay
  // olmamalı — tekrar eleme `BugunKarti`'nda).
  //
  // [kind]: degisim | kapali | yesil | hedef | hedef_yok | olay_tuik |
  //         olay_tatil | olay_aysonu | aylik | tatil_oncesi | arife
  //         (son ikisi 2026-11-10, takvim notu)
  Future<void> logTodayRowShown({required String kind}) =>
      _log('today_row_shown', {'kind': kind});

  Future<void> logTodayRowTapped({required String kind}) =>
      _log('today_row_tapped', {'kind': kind});

  /// Hedef belirlendi / kaldırıldı. Tutar gönderilmez (mahremiyet);
  /// yalnızca büyüklük kovası — "kim ne kadar" değil "kaç kişi kullanıyor".
  // ── Büyüme özellikleri (plan 2026-09-29) ────────────────────────────────
  // Olay adları sabit: Firebase panoları bunlara bağlanır, değiştirme.

  /// Kayıt/ilk açılış hunisinin adımı: form_opened, otp_sent, otp_verified,
  /// disclaimer_accepted, username_set, tour_done, home_first_seen.
  ///
  /// Aynı adım kontrol paneli için sunucuya da yazılır ([HuniKaydi], 0097):
  /// panel Firebase'i okuyamaz. Çağrı yerleri tek kalsın diye ikinci hedef
  /// burada — yeni bir adım eklerken `HuniKaydi.signupStepten`'e de ekle.
  Future<void> logSignupStep(String step) async {
    final adim = HuniKaydi.signupStepten(step);
    if (adim != null) {
      CrashReporter.arkaPlan(HuniKaydi.instance.kaydet(adim),
          reason: 'HuniKaydi.kaydet');
    }
    await _log('signup_step', {'step': step});
  }

  /// Kayıt formunun ince adımları (2026-11-20, ekran ölçümü A).
  ///
  /// Neden ayrı olay ADLARI (`signup_step` parametresi değil): GA'da
  /// parametre kırılımı ancak özel boyut tanımlandıktan SONRA toplanır ve
  /// geriye dönük değildir; olay adı ise "Etkinlikler" raporunda hemen,
  /// boyutsuz okunur. 23 Eki–19 Kas ölçümünde kayıt ekranını 267 kişi
  /// açtı, kod ekranına 8 kişi geldi; aradaki düşüşün hangi adımda olduğu
  /// bu adlarla görünür. Adlar: `kayit_basladi` (ilk harf), `kayit_metin_*`
  /// (zorunlu metin açıldı), `kayit_onay_*` (metnin kutusu işaretlendi;
  /// 2026-11-20 okuma şartı kalktı), `kayit_kutu`,
  /// `kayit_eksik_*` (düğmeye eksikle basıldı, ilk eksik), `kayit_gonderildi`.
  /// Kişisel veri yok: yalnız adım adı.
  Future<void> logKayitAdimi(String adim) => _log('kayit_$adim');

  /// Kayıt/giriş hatasının SINIFI (`HuniKaydi.hataKodu`; mesaj asla).
  /// Sunucu hunisi Remote Config `kayit_hunisi` arkasında; bu olay her
  /// zaman gider ki düşüş nedeni GA'da da görünsün.
  Future<void> logKayitHatasi({required String asama, required String kod}) =>
      _log('kayit_hatasi', {'asama': asama, 'kod': kod});

  /// Şifremi unuttum akışı: `kod_gonderildi`, `kod_hatasi`, `yenilendi`,
  /// `dogrulama_hatasi`. 90 kişi ekranı açtı ama sonucunu bilmiyorduk.
  /// `vazgecti`: ekran kod İSTENMEDEN kapandı (GA4 turu, 6 Ara: 30 günde
  /// 69 açılış / 5 kod; açıp hiç istemeyenle isteyip hata alanı ayırır).
  Future<void> logSifreSifirlama(String adim) => _log('sifre_sifirlama_$adim');

  /// Ekran kod istenmeden kapandı. Ayrı metot: çağıran adım adını yazmasın.
  Future<void> logSifreSifirlamaVazgecti() => logSifreSifirlama('vazgecti');

  Future<void> logDemoOpened() => _log('demo_opened');

  /// Ana ekran özellik önerisi kartı (`ozellik_onerisi.dart`): hangi öneri,
  /// `ac` (dokundu) ya da `kapat`. Gösterim sayılmaz: her açılışta olay
  /// basardı; dönüşüm `ac` / ekran görüntülemeyle okunur.
  Future<void> logOzellikOnerisi(
          {required String oneri, required String eylem}) =>
      _log('ozellik_onerisi', {'oneri': oneri, 'eylem': eylem});

  /// Ana sayfa "seni ilgilendiren günler" satırı: olay türü (`tcmb`, `fomc`,
  /// `temettu`; sembol değil) ve `ac` / `kapat`. Gösterim sayılmaz
  /// (`logOzellikOnerisi` ile aynı gerekçe).
  Future<void> logGunlerSatiri({required String tur, required String eylem}) =>
      _log('gunler_satiri', {'tur': tur, 'eylem': eylem});

  /// Demo'dan hesap oluşturmaya geçti (`from`: hangi eylem tetikledi).
  Future<void> logDemoConverted({required String from}) =>
      _log('demo_converted', {'from': from});

  Future<void> logFundCardViewed({required String category}) =>
      _log('fund_card_viewed', {'category': category});

  /// Temettü önerisi: shown / recorded / dismissed.
  Future<void> logDividendSuggestion({required String action}) =>
      _log('dividend_suggestion', {'action': action});

  Future<void> logIpoViewed({required String surface}) =>
      _log('ipo_viewed', {'surface': surface});

  Future<void> logIpoParticipationRecorded() =>
      _log('ipo_participation_recorded');

  Future<void> logGoalSet({required int amountTRY}) => _log(
        'goal_set',
        {
          'bucket': amountTRY <= 0
              ? 'removed'
              : amountTRY < 500000
                  ? 'lt_500k'
                  : amountTRY < 2000000
                      ? 'lt_2m'
                      : 'gte_2m',
        },
      );
}
