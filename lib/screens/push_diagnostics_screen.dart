import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/live_activity_service.dart';
import '../services/remote_push_service.dart';
import '../services/surface_theme.dart';
import '../theme/sandik.dart';
import '../widgets/sandik_app_bar.dart';
import '../widgets/sandik_async_button.dart';
import '../utils/cron_zamani.dart';
import '../utils/friendly_error.dart';
import '../widgets/custom_loading_indicator.dart';
import '../utils/sandik_snack.dart';

/// Push zinciri teşhis ekranı — **admin'e açık, release dahil**.
///
/// Zincir: pg_cron → `trigger_analyze_signals` → net.http_post →
/// analyze-signals edge function → FCM → cihaz.
///
/// Bu ekran zincirin her halkasını ayrı ayrı sorgular; "push çalışmıyor"
/// şikayetinde hangi halkanın koptuğunu tahmin etmek yerine görmeyi sağlar.
/// Sunucu tarafı `0021_cron_health_diagnostics.sql` içindeki admin-only
/// RPC'lerle okunur; cihaz tarafı doğrudan FirebaseMessaging'den.
///
/// **Neden debug'a kilitli DEĞİL:** zincir ağırlıklı olarak TestFlight'ta
/// kopuyor — APNs ortamı, provisioning profile ve gerçek cihaz izni debug
/// build'de hiç sınanmaz. Kilitliyken araç tam ihtiyaç duyulan yerde
/// "Yalnızca debug build" yazıyordu. Koruma `is_admin()` RPC'lerinde;
/// ekran salt okunurdur ve token'ların kendisini göstermez.
class PushDiagnosticsScreen extends StatefulWidget {
  const PushDiagnosticsScreen({super.key});

  @override
  State<PushDiagnosticsScreen> createState() => _PushDiagnosticsScreenState();
}

class _PushDiagnosticsScreenState extends State<PushDiagnosticsScreen> {
  bool _loading = true;
  String? _error;
  List<dynamic> _jobs = const [];
  List<dynamic> _runs = const [];
  List<dynamic> _responses = const [];
  List<dynamic> _sinyaller = const [];
  List<dynamic> _tercihler = const [];

  /// Kayıtlı token satırları — platformuyla birlikte (bkz. `_load`).
  List<dynamic> _tokenlar = const [];
  int? _myTokenCount;

  /// Bölüm bazlı hatalar — hepsi patlamadıysa sayfada uyarı olarak gösterilir.
  List<String> _kismiHatalar = const [];

  /// Üç yazma/tetikleme düğmesinin (de-dup sıfırla, prova, gerçek push)
  /// ORTAK kilidi: biri sürerken öteki ikisi pasif — sıfırlama ile tetikleme
  /// aynı `signal_state` üstünde yarışmasın. Gösterge ve tıklanan düğmenin
  /// kendi kilidi [SandikAsyncButton]'da (tek yükleniyor davranışı,
  /// 2026-10-08); bu bayrak yalnız düğmeler arası dışlama için kaldı.
  bool _tetikleniyor = false;

  /// CİHAZ tarafı teşhisi — sunucu sorgularının göremediği halka.
  ///
  /// Sunucu yalnızca `user_push_tokens` tablosunu görür; satır YOKSA sebebi
  /// söyleyemez. Oysa iOS'ta zincir üç ayrı noktada sessizce kopabilir:
  /// izin verilmemiştir, APNs kaydı olmamıştır (`registerForRemoteNotifications`
  /// çağrılmazsa `getAPNSToken()` hep null döner), ya da FCM token üretilmemiştir.
  /// Üçü de aynı belirtiyi verir: "push gelmiyor".
  Map<String, String> _cihaz = const {};

  /// Canlı etkinlik (Live Activity) oturum satırları — tema teşhisi.
  ///
  /// **Neden bu ekranda:** kilit ekranı yüzeyi iki ayrı kaynaktan beslenir
  /// ve ikisi ayrıştığında belirti aynıdır ("tema kendiliğinden değişiyor"),
  /// ama sebep farklıdır:
  ///   * uygulama ÖNPLANDA → ActivityKit'e giden yerel `update` (yani
  ///     `SurfaceTheme` kararı),
  ///   * uygulama KAPALI → sunucunun bu satırdan okuyup push'ladığı değer.
  ///
  /// Yerel kararı ve satırdaki değeri yan yana göstermek, hangi ucun
  /// bayat kaldığını tahmin etmeden söyler.
  List<dynamic> _canliOturumlar = const [];

  /// Kararın türetildiği tercihin okunabilir adı.
  ///
  /// "Sistem" seçiliyken yüzeyin cihaz görünümünü izlemesi DOĞRUDUR; bu
  /// satır olmadan kullanıcı bunu hata sanar.
  String _temaTercihiAdi() {
    switch (SurfaceTheme.instance.lastResolvedMode) {
      case ThemeMode.light:
        return 'Açık (cihazdan bağımsız SABİT)';
      case ThemeMode.dark:
        return 'Koyu (cihazdan bağımsız SABİT)';
      case ThemeMode.system:
        return 'Sistem — cihaz görünümünü izler (değişmesi NORMAL)';
      case null:
        return 'henüz çözülmedi';
    }
  }

  /// De-dup durumunu sıfırlar — aynı sinyaller yeniden gönderilebilsin.
  ///
  /// **Hangi tablo:** de-dup kaynağı `signal_state`'tir, `signal_notifications`
  /// DEĞİL. Edge function her varlığın son PUSH EDİLEN sinyalini
  /// `signal_state`'te tutar ve yenisi aynıysa atlar (`skipped_by_dedup`).
  ///
  /// Bu buton önce yalnızca `signal_notifications`'ı siliyordu; o tablo
  /// uygulama içi bildirim LİSTESİDİR ve de-dup'a hiç bakmaz. Sonuç:
  /// kullanıcı "geçmişi temizle" diyor, liste boşalıyor, ama
  /// `skipped_by_dedup` aynı kalıyor ve tek bir push bile çıkmıyordu —
  /// ekranın kendi önerisi işe yaramıyordu (2026-08-19'da doğrulandı:
  /// geçmiş 0 satırken bile 9 sinyal atlanıyordu).
  Future<void> _sinyalGecmisiniTemizle() async {
    final onay = await showSandikConfirm(
      context: context,
      title: 'De-dup sıfırlansın mı?',
      message: 'Son gönderilen sinyal durumu (signal_state) silinir; aynı '
          'sinyaller bir sonraki turda YENİDEN gönderilir. Uygulama içi '
          'bildirim listesi (${_sinyaller.length} kayıt) de boşalır. '
          'Bu işlem geri alınamaz.',
      confirmLabel: 'Sil',
      destructive: true,
    );
    if (!onay) return;

    setState(() => _tetikleniyor = true);
    try {
      final db = Supabase.instance.client;
      final uid = db.auth.currentUser?.id;
      if (uid == null) return;
      // ÖNCE `signal_state`: de-dup'ın gerçek kaynağı burasıdır. Yalnızca
      // `signal_notifications` silinirse liste boşalır ama gönderim yine
      // atlanır — asıl şikayet ("push gelmiyor") sürer.
      //
      // `.select()` EKLİ: RLS reddi hata FIRLATMAZ, yalnızca sıfır satır
      // etkiler. Dönen listeyi saymazsak "sıfırlandı" der ve hiçbir şey
      // silmemiş oluruz — `signal_state` politikasız olduğu için tam olarak
      // bu yaşandı (bkz. migration 0035).
      final silinen = await db
          .from('signal_state')
          .delete()
          .eq('user_id', uid)
          .select('user_id') as List<dynamic>;

      await db.from('signal_notifications').delete().eq('user_id', uid);
      if (!mounted) return;

      final vardi = _sinyaller.isNotEmpty || silinen.isNotEmpty;
      sandikSnack(
        context,
        silinen.isEmpty && vardi
            ? 'signal_state SİLİNEMEDİ (RLS?) — de-dup sürüyor'
            : 'De-dup sıfırlandı (${silinen.length} satır) — '
                'sinyaller yeniden gönderilir',
        kind: silinen.isEmpty && vardi
            ? SandikSnackKind.error
            : SandikSnackKind.neutral,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      // Teşhis ekranı: ham hata BİLİNÇLİ — admin RLS/kolon adını görmeli.
      sandikSnack(context, 'Silinemedi: $e', kind: SandikSnackKind.error);
    } finally {
      if (mounted) setState(() => _tetikleniyor = false);
    }
  }

  /// Zinciri elle tetikler — cron'un yaptığı çağrının aynısı.
  ///
  /// [dryRun] true iken edge function hiçbir yan etki bırakmaz (push atmaz,
  /// geçmişe yazmaz), yalnızca ne gönderileceğini raporlar.
  Future<void> _tetikle({required bool dryRun}) async {
    setState(() => _tetikleniyor = true);
    try {
      final sonuc = await Supabase.instance.client.rpc<dynamic>(
        'push_test_trigger',
        params: {'p_slot': 'morning', 'p_dry_run': dryRun},
      );
      if (!mounted) return;
      sandikSnack(context, sonuc?.toString() ?? 'Tetiklendi');
    } catch (e) {
      if (!mounted) return;
      sandikSnack(context, 'Tetikleme başarısız: $e',
          kind: SandikSnackKind.error);
    } finally {
      if (mounted) setState(() => _tetikleniyor = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final db = Supabase.instance.client;

    // Her bölüm AYRI AYRI denenir. Tek try bloğunda toplanırsa ilk RPC
    // patladığında (örn. şema uyuşmazlığı) diğer üç bölümün sonucu da
    // kaybolur ve ekran tamamen boş kalır — teşhis ekranının en çok
    // ihtiyaç duyulduğu anda işe yaramaz hale gelmesi demek bu.
    Future<List<dynamic>> dene(
      String ad,
      Future<dynamic> Function() call,
      List<String> hatalar,
    ) async {
      try {
        return (await call()) as List<dynamic>? ?? const [];
      } catch (e) {
        hatalar.add('$ad: $e');
        return const [];
      }
    }

    final hatalar = <String>[];
    final jobs =
        await dene('push_cron_jobs', () => db.rpc('push_cron_jobs'), hatalar);
    final runs = await dene('push_cron_runs',
        () => db.rpc('push_cron_runs', params: {'p_limit': 20}), hatalar);
    final responses = await dene('push_http_responses',
        () => db.rpc('push_http_responses', params: {'p_limit': 20}), hatalar);

    // Kendi push token'ımız kayıtlı mı — zincirin cihaz ucu.
    //
    // PLATFORM de okunur: yalnızca sayı ("2 token kayıtlı") yanıltıcıdır.
    // Gerçek vaka — kullanıcı "TOKEN: 2" görüp iPhone'unun kayıtlı olduğunu
    // sandı, oysa ikisi de Android'di ve iOS hiç yazılmamıştı. Sorunun ta
    // kendisi sayının içinde gizlenmişti.
    int? tokenCount;
    List<dynamic> tokenlar = const [];
    List<dynamic> sinyaller = const [];
    List<dynamic> tercihler = const [];
    List<dynamic> canliOturumlar = const [];
    final uid = db.auth.currentUser?.id;
    if (uid != null) {
      try {
        final rows = await db
            .from('user_push_tokens')
            .select('platform, updated_at')
            .eq('user_id', uid)
            .order('updated_at', ascending: false);
        tokenlar = rows as List<dynamic>;
        tokenCount = tokenlar.length;
      } catch (e) {
        hatalar.add('user_push_tokens: $e');
      }
      // De-dup kurbanlarını görmek için: edge function bu tablodaki SON
      // kayda bakıp aynı sinyali tekrar göndermiyor. Buradaki eski bir satır
      // "passed_threshold:1, sent:0" tablosunun sebebi olabilir.
      try {
        sinyaller = await db
            .from('signal_notifications')
            .select('asset_name, signal, confidence, sent_at')
            .eq('user_id', uid)
            .order('sent_at', ascending: false)
            .limit(10) as List<dynamic>;
      } catch (e) {
        hatalar.add('signal_notifications: $e');
      }
      // Tercihler GERÇEKTEN sunucuya yazılıyor mu? `_syncSignalPreferenceWith`
      // hataları sessizce yutuyor (catch (_) {}), yani yazma başarısız olsa
      // bile uygulamada hiçbir belirti olmaz. Burası tek doğrulama yolu.
      try {
        tercihler = await db
            .from('signal_preferences')
            .select(
                'asset_type, threshold, frequency, notify_hours, signals_enabled, neutral_push, last_notified_at, updated_at')
            .eq('user_id', uid)
            .order('asset_type') as List<dynamic>;
      } catch (e) {
        hatalar.add('signal_preferences: $e');
      }
      // Canlı etkinlik oturumları — tema hangi değerle push'lanıyor?
      //
      // `select('*')`: `is_light_theme` sütunu 0050 migration'ı ile geldi
      // ve alan listesine yazmak, migration koşmamış bir veritabanında bu
      // bölümü tümden patlatırdı. `*` ile sütun yoksa alan eksik gelir ve
      // aşağıda "sütun YOK" olarak raporlanır — teşhisin kendisi olur.
      try {
        canliOturumlar = await db
            .from('live_activity_sessions')
            .select('*')
            .eq('user_id', uid)
            .order('updated_at', ascending: false) as List<dynamic>;
      } catch (e) {
        hatalar.add('live_activity_sessions: $e');
      }
    }

    // Cihaz teşhisi ASLA sayfayı düşürmemeli.
    //
    // `_cihazTeshisi` fırlatırsa `_load` çöker, `setState` hiç çalışmaz ve
    // ekran eski veride donar — kullanıcı bunu "cihaz bölümü yok" olarak
    // görür ve eski build'de sandık. Ayrıca `getAPNSToken()` iOS'ta uzun
    // süre bloklayabildiği için zaman aşımı şart.
    Map<String, String> cihaz;
    try {
      cihaz = await _cihazTeshisi().timeout(
        const Duration(seconds: 8),
        onTimeout: () => {
          'Cihaz teşhisi': 'ZAMAN AŞIMI (8 sn) — getAPNSToken() yanıt vermedi',
        },
      );
    } catch (e) {
      cihaz = {'Cihaz teşhisi': 'HATA: $e'};
    }

    if (!mounted) return;
    setState(() {
      _jobs = jobs;
      _runs = runs;
      _responses = responses;
      _sinyaller = sinyaller;
      _tercihler = tercihler;
      _tokenlar = tokenlar;
      _canliOturumlar = canliOturumlar;
      _myTokenCount = tokenCount;
      _cihaz = cihaz;
      // Hepsi patladıysa tam hata ekranı; kısmi hata sayfada gösterilir.
      _error = hatalar.length == 4 ? hatalar.join('\n\n') : null;
      _kismiHatalar = hatalar;
      _loading = false;
    });
  }

  /// Cihazdan APNs/FCM token durumunu okur.
  ///
  /// Token'ların KENDİSİ gösterilmez, yalnızca var/yok ve uzunluk: bu ekran
  /// paylaşılabilir bir yüzey ve push token'ı cihaza mesaj göndermeye yarar.
  ///
  /// Her adım ayrı ayrı yakalanır — biri patlarsa diğerleri yine okunur,
  /// çünkü hangisinin patladığı teşhisin ta kendisidir.
  Future<Map<String, String>> _cihazTeshisi() async {
    final sonuc = <String, String>{};

    sonuc['Platform'] = defaultTargetPlatform == TargetPlatform.iOS
        ? 'iOS'
        : defaultTargetPlatform == TargetPlatform.android
            ? 'Android'
            : defaultTargetPlatform.name;

    try {
      final messaging = FirebaseMessaging.instance;

      final settings = await messaging.getNotificationSettings();
      sonuc['Bildirim izni'] = settings.authorizationStatus.name;

      // iOS'a özgü: APNs token'ı olmadan FCM token ÜRETİLEMEZ. Null ise
      // cihaz APNs'e hiç kayıt olmamıştır ve sorun buradadır — daha
      // ilerideki halkalara bakmak zaman kaybı olur.
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        try {
          final apns = await messaging.getAPNSToken();
          sonuc['APNs token'] = (apns == null || apns.isEmpty)
              ? 'YOK (null) ← zincir BURADA kopuyor'
              : 'var (${apns.length} karakter)';
        } catch (e) {
          sonuc['APNs token'] = 'HATA: $e';
        }
      }

      try {
        final fcm = await messaging.getToken();
        sonuc['FCM token'] = (fcm == null || fcm.isEmpty)
            ? 'YOK (null)'
            : 'var (${fcm.length} karakter)';
      } catch (e) {
        sonuc['FCM token'] = 'HATA: $e';
      }

      // Uygulama açılışındaki GERÇEK denemenin hatası. Buradaki çağrı
      // başarılı olsa bile açılıştaki deneme patlamış olabilir (yarış
      // durumu, APNs henüz hazır değilken) — token'ın neden yazılmadığını
      // asıl bu satır açıklar.
      final acilisHatasi = RemotePushService.instance.sonTokenHatasi;
      if (acilisHatasi != null) {
        sonuc['Açılıştaki hata'] = acilisHatasi;
      }
    } catch (e) {
      sonuc['Firebase'] = 'HATA: $e';
    }

    // `Sunucuda kayıtlı` BURADA yazılmaz: sunucu sayısı zaten `_tokenlar`
    // listesiyle birlikte ayrıca basılıyor. İkisi de yazılınca paylaşım
    // metninde satır çiftleniyordu.
    return sonuc;
  }

  /// Toplanan verilerden tek cümlelik teşhis üretir.
  ({String baslik, String detay, Color renk}) _teshis() {
    // Sorgu patladıysa boş liste "yok" anlamına GELMEZ — ayırt edilmezse
    // okunamayan bölüm "cron kurulu değil" gibi yanlış teşhise yol açar.
    if (_kismiHatalar.any((h) => h.startsWith('push_cron_jobs'))) {
      return (
        baslik: 'Teşhis eksik',
        detay: 'Cron job sorgusu okunamadı; aşağıdaki hata detayına bakın.',
        renk: context.c.amberText,
      );
    }
    if (_jobs.isEmpty) {
      return (
        baslik: 'Cron job KURULU DEĞİL',
        detay: 'Hiçbir cron kaydı yok — migrationlar uygulanmamış demektir '
            '(0017 sinyal, 0044 brifing, 0046 alarm…). Push hiçbir zaman '
            'tetiklenmez.',
        renk: context.c.loss,
      );
    }
    final pasif = _jobs.where((j) => j['active'] == false).toList();
    if (pasif.isNotEmpty) {
      return (
        baslik: 'Cron job PASİF',
        detay: 'Job kayıtlı ama active=false. Tetiklenmez.',
        renk: context.c.loss,
      );
    }
    // KURULU ama HİÇ KOŞMAMIŞ job'lar (0064 sonrası görünür).
    //
    // `0054`'ün arızası tam buydu: job aktif, çalışma geçmişi başka
    // job'lardan dolu, ama O job hiç koşmamış. `_runs.isEmpty` bunu
    // yakalayamaz — liste `live-activity` koşularıyla zaten doludur.
    //
    // AYLIK işler ayrı (2026-09-21): ayın 1'i / 3'ü koşanlar ilk slotundan
    // önce kurulduysa bir ay boyunca "hiç çalışmamış" görünür; bu arıza
    // değil. Beş kırmızı satır gerçek 0054 tipi arızayı gölgeliyordu.
    // `cron.job` kurulum zamanı tutmaz; ayırt edici ifadenin gün-ay alanı.
    final hicKosmamisHepsi = _jobs
        .where((j) =>
            j is Map && j.containsKey('son_calisma') && j['son_calisma'] == null)
        .toList();
    final hicKosmamis = hicKosmamisHepsi
        .where((j) => cronAyGunu('${j['schedule']}') == null)
        .map((j) => j['jobname'])
        .toList();
    final aylikBekleyen = hicKosmamisHepsi
        .where((j) => cronAyGunu('${j['schedule']}') != null)
        .map((j) => "${j['jobname']} (ayın ${cronAyGunu('${j['schedule']}')}'i)")
        .toList();
    if (hicKosmamis.isNotEmpty) {
      return (
        baslik: '${hicKosmamis.length} cron job HİÇ ÇALIŞMAMIŞ',
        detay: '${hicKosmamis.join(', ')} — kurulu ve aktif ama tek bir '
            'çalışma kaydı yok. Yeni kurulduysa ilk slotu bekleyin; '
            'değilse migration gövdesi koşmamış olabilir (bkz. 0054).',
        renk: context.c.loss,
      );
    }
    if (aylikBekleyen.isNotEmpty) {
      return (
        baslik: '${aylikBekleyen.length} aylık job ilk slotunu bekliyor',
        detay: '${aylikBekleyen.join(', ')} — aylık iş, henüz ilk koşu günü '
            'gelmedi. O gün geçtiği hâlde kayıt yoksa 0054 tipi arıza.',
        renk: context.c.amberText,
      );
    }
    if (_runs.isEmpty) {
      return (
        baslik: 'Cron HİÇ ÇALIŞMAMIŞ',
        detay: 'Job aktif ama çalışma kaydı yok. Yeni kurulmuşsa bir sonraki '
            'slotu (TR 11:00 / 15:00) bekleyin.',
        renk: context.c.amberText,
      );
    }
    final basarisiz =
        _runs.where((r) => (r['status'] as String?) != 'succeeded').toList();
    if (basarisiz.isNotEmpty) {
      return (
        baslik: 'Cron çalıştı ama HATA verdi',
        detay:
            basarisiz.first['return_message']?.toString() ?? 'Bilinmeyen hata',
        renk: context.c.loss,
      );
    }
    final hataliYanit = _responses
        .where((r) => ((r['status_code'] as num?)?.toInt() ?? 0) >= 400)
        .toList();
    if (hataliYanit.isNotEmpty) {
      final kod = hataliYanit.first['status_code'];
      return (
        baslik: 'Edge function $kod döndü',
        detay: kod == 401
            ? 'Vault secret ile edge function secret uyuşmuyor. '
                'ANALYZE_SIGNALS_CRON_SECRET değerlerini eşitleyin.'
            : (hataliYanit.first['content']?.toString() ?? ''),
        renk: context.c.loss,
      );
    }
    if (_myTokenCount == 0) {
      return (
        baslik: 'Sunucu tarafı SAĞLAM, cihaz token\'ı yok',
        detay: 'Zincir çalışıyor ama bu hesap için kayıtlı push token yok. '
            'Bildirim izni reddedilmiş olabilir.',
        renk: context.c.amberText,
      );
    }

    // 2xx dönmüş olmak bildirim gittiği anlamına GELMEZ. Gövdedeki sayaçlara
    // bakılmazsa "passed_threshold:1, sent:0" tablosu (eşiği geçen sinyal
    // var ama hiç gönderim yok) sağlıklı sanılır — ilk teşhiste tam olarak
    // bu oldu. En yeni yanıtın gövdesini ayrıştırıp gerçeği söylüyoruz.
    // SADECE analyze-signals yanıtlarına bak.
    //
    // `net._http_response` tablosu TÜM cron'ların yanıtlarını taşıyor ve
    // `live-activity-push` sık çalıştığı (0100'den beri dakikada bir) için listeyi domine
    // ediyor. Ayrım yapılmadığında ekran onun `{"sent":2}` çıktısını okuyup
    // "zincir çalışıyor, 2 bildirim gönderildi" diyordu — oysa sinyal
    // push'u hiç gönderilmemişti ve kullanıcının iPhone'u kayıtlı bile
    // değildi. Yanlış teşhis, teşhissizlikten kötüdür.
    //
    // Ayırt edici işaret gövdede: analyze-signals `passed_threshold`
    // döndürür, live-activity-push `skippedStale`.
    final sinyalYanitlari = _responses.where((r) {
      final c = r['content']?.toString() ?? '';
      return c.contains('passed_threshold');
    }).toList();

    final sonYanit = sinyalYanitlari.isEmpty ? null : sinyalYanitlari.first;
    final govde = sonYanit?['content']?.toString() ?? '';

    if (sonYanit == null && _responses.isNotEmpty) {
      return (
        baslik: 'Sinyal turu henüz çalışmamış',
        detay: 'Kayıtlı yanıtların hepsi başka cron\'lara ait (çoğunlukla '
            'sık çalışan live-activity-push). analyze-signals saat başı '
            've yalnızca bildirim penceresi içinde çalışır.',
        renk: context.c.amberText,
      );
    }
    final passed = _sayiOku(govde, 'passed_threshold');
    final sent = _sayiOku(govde, 'sent');
    final failed = _sayiOku(govde, 'failed');

    if (failed != null && failed > 0) {
      return (
        baslik: 'FCM gönderimi başarısız ($failed)',
        detay: 'Edge function push atmayı denedi ama FCM reddetti. '
            'Yanıt gövdesindeki hata sebebine bakın (3. bölüm).',
        renk: context.c.loss,
      );
    }
    if (passed != null && passed > 0 && sent == 0) {
      return (
        baslik: 'Sinyal üretildi ama HİÇ GÖNDERİLMEDİ',
        detay: 'passed_threshold=$passed, sent=0, failed=0 — yani FCM\'e hiç '
            'istek atılmadan atlandı. Sebep de-dup: her varlığın son '
            'GÖNDERİLEN sinyali `signal_state`\'te tutulur ve yenisi aynıysa '
            'atlanır. Aşağıdaki "De-dup sıfırla" düğmesi bunu temizler — '
            'uygulama içi bildirim listesini silmek TEK BAŞINA yetmez, '
            'o tablo de-dup\'a hiç bakmaz.',
        renk: context.c.loss,
      );
    }
    if (sent != null && sent > 0) {
      // Gönderim BAŞKA bir cihaza gitmiş olabilir. "Zincir çalışıyor"
      // demeden önce BU cihazın kayıtlı olduğunu doğrula: aksi halde
      // kullanıcı yeşil bir onay görüp kendi telefonunda neden bildirim
      // olmadığını aramaya devam eder.
      final buCihazKayitli = _tokenlar.isEmpty ||
          _tokenlar.any((t) =>
              t['platform'] ==
              (defaultTargetPlatform == TargetPlatform.iOS
                  ? 'ios'
                  : 'android'));

      if (!buCihazKayitli) {
        return (
          baslik: 'Gönderim var ama BU cihaza değil',
          detay: '$sent bildirim gönderildi — hepsi başka cihazlara. '
              'Bu cihazın platformu (${defaultTargetPlatform.name}) '
              'sunucuda kayıtlı değil; 4. bölüme bakın.',
          renk: context.c.loss,
        );
      }

      return (
        baslik: 'Zincir çalışıyor — $sent bildirim gönderildi',
        detay: 'Cron, edge function ve FCM sağlıklı. Cihaza düşmüyorsa '
            'bildirim izni / kanal ayarlarına bakın.',
        renk: context.c.gain,
      );
    }
    return (
      baslik: 'Zincir ayakta, gönderilecek sinyal yok',
      detay: 'Cron çalışıyor ve edge function 2xx dönüyor, ancak hiçbir '
          'varlık eşiği geçmedi (passed_threshold=0). Bu normal olabilir.',
      renk: context.c.amberText,
    );
  }

  /// JSON gövdesinden `"anahtar":sayı` değerini çeker.
  /// Tam ayrıştırma yerine regex: gövde kırpılmış olabilir (500 karakter).
  int? _sayiOku(String govde, String anahtar) {
    final m = RegExp('"$anahtar"\\s*:\\s*(\\d+)').firstMatch(govde);
    return m == null ? null : int.tryParse(m.group(1)!);
  }

  @override
  Widget build(BuildContext context) {
    // NOT: burada `kDebugMode` kapısı VARDI ve ekranı işlevsiz kılıyordu.
    //
    // Bu ekranın tek amacı push zincirinin neresinin koptuğunu göstermek;
    // zincir ise ağırlıklı olarak TESTFLIGHT'ta kopuyor (APNs ortamı,
    // provisioning profile, gerçek cihaz izni). Bunların hiçbiri debug
    // build'de sınanmadığı için araç tam ihtiyaç duyulan yerde "Yalnızca
    // debug build" yazıyordu.
    //
    // Yerine GERÇEK koruma geçerli: teşhis RPC'leri `is_admin()` ile
    // korunuyor (bkz. 0021_cron_health_diagnostics.sql) ve admin olmayan
    // hesap aşağıda açıkça uyarılıyor. Ekran salt okunurdur ve token'ların
    // kendisini değil yalnızca var/yok bilgisini gösterir.
    return Scaffold(
      backgroundColor: context.c.background,
      appBar: SandikAppBar(
        title: 'Push Teşhisi',
        actions: [
          // `_loading` gövdenin tam ekran göstergesini de sürdüğü için kalır;
          // düğmenin kendisi tek yükleniyor davranışına (2026-10-08)
          // [SandikAsyncTap] ile bağlı — ikinci dokunuş yutulur.
          SandikAsyncTap(
            onTap: _loading ? null : _load,
            child: SizedBox.square(
              dimension: kMinInteractiveDimension,
              child: Center(
                child: Icon(Icons.refresh_rounded, color: context.c.text58),
              ),
            ),
          ),
        ],
        transparent: true,
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CustomLoadingIndicator())
            : _error != null
                ? _hataGorunumu()
                : _icerik(),
      ),
    );
  }

  Widget _hataGorunumu() {
    final yetkisiz = _error!.contains('42501') || _error!.contains('Yetkisiz');
    return Padding(
      padding: const EdgeInsets.all(SandikSpace.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded, color: context.c.loss, size: 40),
          const SizedBox(height: 12),
          Text(
            yetkisiz
                ? 'Bu hesap admin değil.\nTeşhis RPC\'leri yalnızca admin '
                    'e-postasına açıktır.'
                : 'Teşhis okunamadı',
            textAlign: TextAlign.center,
            style: TextStyle(color: context.c.text90, fontSize: 15),
          ),
          const SizedBox(height: SandikSpace.smd),
          SelectableText(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.c.text36, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _icerik() {
    final t = _teshis();
    return ListView(
      padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context), 8, SandikSpace.screenH(context), 32),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.renk.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(SandikRadius.md),
            border: Border.all(color: t.renk.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.baslik,
                  style: TextStyle(
                      color: t.renk,
                      fontWeight: FontWeight.w700,
                      fontSize: 15)),
              const SizedBox(height: SandikSpace.sm),
              Text(t.detay,
                  style: TextStyle(
                      color: context.c.text58, fontSize: 13, height: 1.4)),
            ],
          ),
        ),
        if (_kismiHatalar.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.c.loss.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(SandikRadius.md),
              border: Border.all(color: context.c.loss.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bazı bölümler okunamadı',
                    style: TextStyle(
                        color: context.c.loss,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: SandikSpace.sm),
                SelectableText(_kismiHatalar.join('\n\n'),
                    style: TextStyle(
                        color: context.c.text58, fontSize: 11, height: 1.4)),
              ],
            ),
          ),
        ],
        const SizedBox(height: SandikSpace.md),
        // `son_calisma` / `son_durum` 0064'te eklendi. Alan YOKSA (migration
        // henüz koşmamışsa) satır eski biçimde basılır — ekran, sunucunun
        // geride kalmasından dolayı boş görünmemeli.
        _bolum('1. CRON JOB\'LARI', _jobs.isEmpty ? 'Kayıt yok' : null, [
          for (final j in _jobs)
            '${j['jobname']}  •  ${j['schedule']}  •  '
                '${j['active'] == true ? 'aktif' : 'PASİF'}'
                '${_sonCalismaEki(j)}',
        ]),
        _bolum('2. CRON ÇALIŞMA GEÇMİŞİ',
            _runs.isEmpty ? 'Hiç çalışmamış' : null, [
          for (final r in _runs)
            '${r['start_time']}  •  ${r['status']}'
                '${r['return_message'] != null && (r['return_message'] as String).isNotEmpty ? '\n   ↳ ${r['return_message']}' : ''}',
        ]),
        _bolum('3. EDGE FUNCTION YANITLARI',
            _responses.isEmpty ? 'Yanıt kaydı yok' : null, [
          for (final r in _responses)
            '${r['created']}  •  HTTP ${r['status_code']}'
                '${r['content'] != null && (r['content'] as String).isNotEmpty ? '\n   ↳ ${r['content']}' : ''}',
        ]),
        // Sunucu yalnızca "kaç satır var" der; satır yoksa SEBEBİNİ
        // söyleyemez. Cihaz tarafı okunmadan iOS'ta izin / APNs kaydı /
        // FCM üretimi ayrımı yapılamaz — üçü de aynı belirtiyi verir.
        _bolum('4. CİHAZ TOKEN\'I', null, [
          for (final e in _cihaz.entries) '${e.key}: ${e.value}',
          if (_cihaz.isEmpty && _myTokenCount == null) 'Oturum yok',
          // Sunucudaki satırlar PLATFORMUYLA listelenir. Yalnızca sayı
          // göstermek ("2 token kayıtlı") bu ekranın cevaplaması gereken
          // soruyu — "bu cihaz kayıtlı mı?" — gizliyordu.
          if (_tokenlar.isNotEmpty) ...[
            '',
            'Sunucudaki kayıtlar:',
            for (final t in _tokenlar)
              '  • ${t['platform']}  (${t['updated_at']?.toString().substring(0, 16) ?? '?'})',
            if (!_tokenlar.any((t) => t['platform'] == 'ios') &&
                defaultTargetPlatform == TargetPlatform.iOS)
              '  ⚠ BU cihaz (iOS) kayıtlı DEĞİL — sinyal push\'u ulaşamaz',
          ],
        ]),
        _bolum(
            '5. SUNUCUDAKİ TERCİHLER (ayarlar kaydediliyor mu?)',
            _tercihler.isEmpty
                ? 'Hiç satır yok — ayarlar sunucuya YAZILMAMIŞ'
                : null,
            [
              for (final p in _tercihler)
                '${p['asset_type']}  eşik:${p['threshold']}  '
                    '${p['frequency']} ${p['notify_hours']}\n'
                    '   açık:${p['signals_enabled']} nötr:${p['neutral_push']} '
                    'son:${p['last_notified_at'] ?? "-"}\n'
                    '   güncelleme: ${p['updated_at']}',
            ]),
        // Kilit ekranı teması iki uçtan besleniyor ve ayrıştıklarında
        // belirti aynı ("tema kendiliğinden değişiyor"), sebep farklı.
        // İki ucu yan yana yazmak tahmini ortadan kaldırır.
        _bolum(
            '6. CANLI ETKİNLİK / TEMA',
            _canliOturumlar.isEmpty
                ? 'Aktif oturum satırı yok — kilit ekranı push ALMIYOR'
                : null,
            [
              'Yerel karar (SurfaceTheme): '
                  '${SurfaceTheme.instance.isLight ? "AÇIK" : "KOYU"}',
              'Tercih: ${_temaTercihiAdi()}',
              if (_canliOturumlar.isNotEmpty) '',
              for (final s in _canliOturumlar.cast<Map<String, dynamic>>()) ...[
                'satır • güncelleme: '
                    '${s['updated_at']?.toString().substring(0, 16) ?? "?"}'
                    '  bitiş: ${s['expires_at']?.toString().substring(0, 16) ?? "?"}',
                // Sunucunun push'a koyduğu değer BU: sütun varsa sütun,
                // yoksa özetteki yedek alan.
                '   sütun (is_light_theme): '
                    '${s.containsKey('is_light_theme') ? (s['is_light_theme'] == true ? "AÇIK" : "KOYU") : "SÜTUN YOK ← 0050 migration koşulmamış"}',
                '   özet (summary.isLightTheme): '
                    '${s['summary'] == null ? "özet YOK" : ((s['summary'] as Map)['isLightTheme'] == true ? "AÇIK" : "KOYU")}',
                '   özet şeması: '
                    '${s['summary'] == null ? "-" : (s['summary'] as Map)['schema'] ?? "damgasız"}'
                    ' (beklenen ${LiveActivityService.summarySchemaVersion})',
              ],
            ]),
        _bolum('7. SİNYAL GEÇMİŞİ (de-dup kaynağı)',
            _sinyaller.isEmpty ? 'Kayıt yok' : null, [
          for (final s in _sinyaller)
            '${s['sent_at']}\n   ${s['asset_name']} → ${s['signal']} '
                '(güven: ${s['confidence']})',
        ]),
        if (_sinyaller.isNotEmpty) ...[
          const SizedBox(height: 4),
          Center(
            child: SandikAsyncButton.kompakt(
              tur: SandikAsyncTur.metin,
              icon: const Icon(Icons.delete_outline_rounded, size: 16),
              style: TextButton.styleFrom(foregroundColor: context.c.loss),
              onPressed: _tetikleniyor ? null : _sinyalGecmisiniTemizle,
              child: const Text('De-dup sıfırla (signal_state + geçmiş)'),
            ),
          ),
          Text(
            'Edge function her varlığın son GÖNDERİLEN sinyalini '
            'signal_state\'te tutar ve yenisi aynıysa atlar. De-dup\'ın '
            'kaynağı burasıdır — bildirim listesini silmek tek başına '
            'gönderimi açmaz.',
            textAlign: TextAlign.center,
            style:
                TextStyle(color: context.c.text36, fontSize: 11, height: 1.4),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        Text('ZİNCİRİ ELLE TETİKLE',
            style: TextStyle(
                color: context.c.amberText,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: SandikAsyncButton.kompakt(
                tur: SandikAsyncTur.cerceve,
                onPressed: _tetikleniyor ? null : () => _tetikle(dryRun: true),
                child: const Text('Prova (dry-run)'),
              ),
            ),
            const SizedBox(width: SandikSpace.smd),
            Expanded(
              child: SandikAsyncButton.kompakt(
                style: FilledButton.styleFrom(
                    backgroundColor: context.c.amberFill),
                onPressed: _tetikleniyor ? null : () => _tetikle(dryRun: false),
                child: const Text('Gerçek push'),
              ),
            ),
          ],
        ),
        const SizedBox(height: SandikSpace.sm),
        Text(
          'Prova yan etki bırakmaz. "Gerçek push" bildirimi cihazına '
          'gönderir — birkaç saniye sonra yenileyip 3. bölüme bakın.',
          style: TextStyle(color: context.c.text36, fontSize: 11, height: 1.4),
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Teşhisi kopyala'),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _metinRapor(t)));
              sandikSnack(context, 'Panoya kopyalandı');
            },
          ),
        ),
      ],
    );
  }

  /// Job satırının sonuna "en son ne zaman, nasıl bitti" eki.
  ///
  /// **Neden kurulu olmak yetmiyor:** `0054`'ün dersi — yedi tetikleyici
  /// `cron.job`'da kurulu ve aktif görünüyordu, gövdeleri hiç koşmamıştı.
  /// "Aktif" bir job'un yanında `hiç çalışmamış` yazması, aranan arızanın
  /// ta kendisidir; ikinci bir sorgu gerektirmeden görünür olmalı.
  ///
  /// Alanlar `0064` öncesi sunucuda YOKTUR; o durumda ek basılmaz.
  String _sonCalismaEki(dynamic j) {
    if (j is! Map || !j.containsKey('son_calisma')) return '';
    final son = j['son_calisma'];
    if (son == null) {
      // Aylık iş ilk slotundan önce kurulduysa uyarı değil, bekleme.
      final gun = cronAyGunu('${j['schedule']}');
      if (gun != null) return "  •  ⏳ ilk koşu ayın $gun'i";
      return '  •  ⚠ hiç çalışmamış';
    }
    final durum = j['son_durum'];
    return '\n   ↳ son: $son${durum == null ? '' : ' ($durum)'}';
  }

  String _metinRapor(({String baslik, String detay, Color renk}) t) {
    final b = StringBuffer()
      ..writeln('=== PUSH TEŞHİSİ ===')
      ..writeln('${t.baslik}: ${t.detay}')
      ..writeln()
      ..writeln('CRON JOBS (${_jobs.length}):');
    for (final j in _jobs) {
      b.writeln('  ${j['jobname']} | ${j['schedule']} | active=${j['active']}'
          '${_sonCalismaEki(j).replaceAll('\n   ↳ ', ' | ')}');
    }
    b.writeln('\nCRON RUNS (${_runs.length}):');
    for (final r in _runs) {
      b.writeln('  ${r['start_time']} | ${r['status']} | '
          '${r['return_message'] ?? ''}');
    }
    b.writeln('\nHTTP RESPONSES (${_responses.length}):');
    for (final r in _responses) {
      b.writeln('  ${r['created']} | ${r['status_code']} | '
          '${r['content'] ?? ''}');
    }
    // CİHAZ bölümü — ekranla AYNI bilgi.
    //
    // Burası `TOKEN: 2` yazan tek satırdı ve ekranda gösterilen cihaz
    // teşhisini (platform, izin, APNs/FCM token) HİÇ taşımıyordu. Teşhis
    // çoğunlukla bu metin paylaşılarak okunduğu için, ekrana eklenen
    // bilgi pratikte görünmüyordu: paylaşılan çıktıda cihaz bölümü
    // olmayınca "eski build'desin" sanıldı ve üç tur boşa gitti.
    //
    // Kural: ekrana eklenen her teşhis satırı BURAYA da eklenmeli.
    b.writeln('\n4. CİHAZ TOKEN\'I');
    for (final e in _cihaz.entries) {
      b.writeln('  ${e.key}: ${e.value}');
    }
    if (_cihaz.isEmpty) {
      b.writeln('  (cihaz teşhisi okunamadı)');
    }
    b.writeln('  Sunucuda kayıtlı: ${_myTokenCount ?? "?"} token');
    for (final t in _tokenlar) {
      b.writeln('    • ${t['platform']}  (${t['updated_at']})');
    }
    b.writeln('\nSUNUCUDAKİ TERCİHLER (${_tercihler.length}):');
    for (final p in _tercihler) {
      b.writeln('  ${p['asset_type']} | eşik=${p['threshold']} | '
          '${p['frequency']} ${p['notify_hours']} | '
          'açık=${p['signals_enabled']} | nötr=${p['neutral_push']} | '
          'güncelleme=${p['updated_at']}');
    }
    b.writeln('\nSİNYAL GEÇMİŞİ (${_sinyaller.length}):');
    for (final s in _sinyaller) {
      b.writeln('  ${s['sent_at']} | ${s['asset_name']} | ${s['signal']} | '
          'conf=${s['confidence']}');
    }
    return b.toString();
  }

  Widget _bolum(String baslik, String? bosMesaj, List<String> satirlar) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SandikSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(baslik,
              style: TextStyle(
                  color: context.c.amberText,
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SandikCard(
              padding: const EdgeInsets.all(SandikSpace.smd),
              child: bosMesaj != null
                  ? Text(bosMesaj,
                      style: TextStyle(
                          color: context.c.text36,
                          fontSize: 13,
                          fontStyle: FontStyle.italic))
                  : SelectableText(
                      satirlar.join('\n'),
                      style: TextStyle(
                          color: context.c.text58,
                          fontSize: 13,
                          height: 1.5,
                          fontFamily: 'monospace'),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
