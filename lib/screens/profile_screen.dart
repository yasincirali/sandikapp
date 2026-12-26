import 'dart:async';
import '../widgets/sandik_yenile.dart';
import '../widgets/hedef_sheet.dart' show HedefProfilSatiri;
import '../widgets/kilometre_tasi_seridi.dart';
import '../widgets/sandik_cam.dart';
import '../widgets/hesap_secici.dart';
import '../widgets/sandik_skeleton.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import '../config/magaza.dart';
import '../models/user_model.dart';
import '../providers/hesap_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/portfolio_provider.dart';
import '../providers/preferences_provider.dart';
import '../providers/premium_provider.dart';
import '../providers/premium_kullanim_provider.dart'
    show SinirKalemi, premiumSinirSayaciProvider;
import 'main_navigation_screen.dart';
import '../widgets/premium_abonelik_satiri.dart';
import '../widgets/sinir_uyarisi.dart' show ortakEklenebilirMi;
import 'paywall_screen.dart';
import '../widgets/sandik_error_view.dart';
import '../theme/sandik.dart';
import '../utils/polling.dart';
import 'recap_screen.dart';
import 'halka_arz_screen.dart' show HalkaArzProfilSatiri;
import '../providers/halka_arz_provider.dart'
    show halkaArzEtkinProvider, halkaArzGorunumuProvider;
import '../services/crash_reporter.dart';
import '../services/share_card_service.dart';
import '../services/analytics_service.dart';
import '../services/auth_service.dart';
import '../services/supabase_service.dart';
import '../utils/friendly_error.dart';
import '../utils/partner_code_formatter.dart';
import 'settings_screen.dart';
import '../widgets/leaderboard_hero_card.dart';
import '../widgets/ortak_paylasim_sayfasi.dart';
import '../widgets/percentile_strip.dart';
import '../models/yatirimci_seviyesi.dart' show seviyeGorunurlugu;
import '../widgets/custom_loading_indicator.dart';
import '../widgets/sandik_async_button.dart';
import '../widgets/tour_anchor.dart';
import '../l10n/l10n.dart';
import '../widgets/zekat_sheet.dart';
import '../widgets/sandik_paylas_dugmesi.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

/// Ortaklık akışına özel markaya uygun mesaj gösterimi.
/// Sunucudan gelen kod-bazlı Türkçe mesajları tanır ve bağlama göre
/// bilgi/hata rozeti seçer (raw exception göstermez).
Future<void> _showPartnerMsg(
  BuildContext context,
  String rawMessage, {
  required bool isError,
}) async {
  if (!context.mounted) return;
  final msg = rawMessage.replaceFirst(RegExp(r'^Exception:\s*'), '');

  if (!isError) {
    await showAppSuccess(context, title: context.l10n.doneTitle, message: msg);
    return;
  }

  // Belirli senaryolar için bilgi rozeti (hata değil bilgilendirme):
  if (msg.contains('zaten ortağın')) {
    await showAppInfo(context, title: context.l10n.alreadyPartners, message: msg);
    return;
  }
  if (msg.contains('Kendi ürettiğin')) {
    await showAppInfo(context, title: context.l10n.ownCode, message: msg);
    return;
  }
  if (msg.contains('süresi dolmuş')) {
    await showAppInfo(context, title: context.l10n.expiredTitle, message: msg);
    return;
  }
  // Rate limit bir arıza değil, geçici bekleme — mesaj kalan süreyi
  // taşır ("... 4 dakika sonra tekrar deneyin"), bu yüzden genel
  // "Bir sorun oluştu" başlığı yerine kendi başlığıyla gösterilir.
  if (msg.contains('Çok fazla başarısız deneme')) {
    await showAppInfo(context, title: context.l10n.waitABit, message: msg);
    return;
  }
  await showSandikDialog(
    context: context,
    kind: SandikDialogKind.error,
    title: context.l10n.somethingWentWrong,
    message: msg,
  );
}

/// Profil'in geç gelen yüzeylerinin hepsi çözüldü mü (hata da çözülmüş
/// sayılır; o yüzey kendi boş/hata hâlini çizer).
///
/// yasin 2026-11-15: "Profil ekranında açıldığında kademeli açılıp sonradan
/// çizilen komponentler var; sayfada gösterilecek alanlar varsa hepsi aynı
/// anda tekte çizilmeli." Kimlik kartının altındaki satırların her biri kendi
/// isteğini bekleyip sırayla beliriyordu (bekleyen istekler, Premium satırı,
/// halka arz, yüzdelik şeridi, yıllık özet afişi, ortak listesi). Hepsi
/// açılışta ısıtılır (`_AuthGate._warmUpData`), bu yüzden Profil çoğu zaman
/// bu kapıyı anında geçer; geçemezse gövde tek yükleyici gösterir ve sayfa
/// tamamıyla tek seferde gelir. Emniyet supabı [_ProfileScreenState._supap].
final profilHazirProvider = Provider<bool>((ref) {
  bool cozuldu(AsyncValue<Object?> v) => v.hasValue || v.hasError;
  // Hepsi ÖNCE izlenir, sonra karar verilir: kısa devreyle sırayla izlemek
  // sonrakilerin isteğini öncekinin dönüşüne kadar başlatmıyordu (ısıtma
  // yoksa bekleme toplanırdı).
  final kaynaklar = <AsyncValue<Object?>>[
    ref.watch(partnersProvider),
    ref.watch(pendingInvitesProvider),
    if (ref.watch(paywallVisibleProvider)) ref.watch(premiumHaklariProvider),
    if (ref.watch(halkaArzEtkinProvider)) ref.watch(halkaArzGorunumuProvider),
    ref.watch(yuzdelikDilimProvider),
    ref.watch(yillikOzetAfisiProvider),
  ];
  return kaynaklar.every(cozuldu);
});

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  /// Profil kapısının emniyet supabı: ağ koptuğunda gövde yükleyicide
  /// takılı kalmasın. Dolunca gelen satırlar eskisi gibi sonradan girer;
  /// bu yalnız bozuk bağlantıda görülür.
  static const _supap = Duration(seconds: 2);
  Timer? _supapZamanlayici;
  bool _supapDoldu = false;

  final _codeCtrl = TextEditingController();
  final _codeFocus = FocusNode();
  String? _generatedCode;

  /// Ortağı olmayan kullanıcıda ortaklık bölümü tek karta iner (yasin
  /// 2026-10-27, Ar-Ge 27 Eki #2): iki başlık + üç kart ("Davet kodu üret",
  /// "Ortak kodu gir", "Henüz ortağın yok") boş Profil'in çoğunu kaplıyordu,
  /// oysa ortak portföyü kullanıcıların çoğu kullanmıyor. Kartın düğmesine
  /// basınca bu bayrak açılır ve bugünkü bölüm AYNI yerde açılır — alt
  /// sayfa yerine yerinde açılma bilinçli: kod üretme/girme durumu
  /// (`_generatedCode`, `_pendingInviteId`, hız sınırı) bu State'te yaşıyor,
  /// sayfaya taşımak o durumu ikiye bölerdi.
  bool _ortaklikAcik = false;

  /// Gönderim sürüyor mu. Tek yükleniyor davranışı (2026-10-08) düğmenin
  /// kendi kilidini [SandikAsyncButton]'a verdi; bu bayrak KALIR çünkü klavyenin
  /// "Bitti" tuşu (`onSubmitted`) düğmeyi atlayarak aynı isteği gönderir —
  /// iki yol birbirini görsün, düğme klavyeyle başlayan gönderimde de sönük
  /// kalsın. Eskiden bunu tam ekran `_busy` perdesi de yapıyordu; perde
  /// kalktı (tek düğmelik istekte bütün ekranı kilitlemek gereksizdi).
  bool _submitting = false;

  /// Rate limit bitiş anı ve saniyede bir tetiklenen geri sayım.
  /// Kalan süre yalnızca hata diyaloğunda gösterilirse kullanıcı
  /// diyaloğu kapattığı anda ne kadar bekleyeceğini unutur; bu yüzden
  /// alanın altında canlı olarak da gösterilir.
  DateTime? _rateLimitedUntil;
  Timer? _rateLimitTicker;

  String? _pendingInviteId;
  String? _pendingPartnerName;
  BackoffPoller? _poll;

  @override
  void initState() {
    super.initState();
    _restoreRateLimitCountdown();
    _supapZamanlayici = Timer(_supap, () {
      if (mounted) setState(() => _supapDoldu = true);
    });
  }

  /// Kilit önceki oturumda oluşmuş olabilir; ekran açılır açılmaz
  /// kalan süreyi göster (kullanıcı bir şey denemeden de görsün).
  Future<void> _restoreRateLimitCountdown() async {
    final user = ref.read(authProvider).valueOrNull;
    if (user == null) return;
    final remaining =
        await AuthService.instance.partnerCodeLockRemainingSeconds(user.id);
    if (!mounted || remaining <= 0) return;
    _startRateLimitCountdown(remaining);
  }

  @override
  void dispose() {
    _supapZamanlayici?.cancel();
    _rateLimitTicker?.cancel();
    _codeCtrl.dispose();
    _codeFocus.dispose();
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _showMsg(String msg, {bool isError = false}) =>
      _showPartnerMsg(context, msg, isError: isError);

  /// Davet kartlarındaki hafif dolgulu düğmenin stili (%10 zemin, pasif/meşgul
  /// %5). Eskiden `CupertinoButton` + elle `Container` idi; tek yükleniyor
  /// davranışı için [SandikAsyncButton]'a taşınırken görünüş birebir korundu.
  ButtonStyle _hafifDolguStili(Color renk) => FilledButton.styleFrom(
        backgroundColor: renk.withValues(alpha: 0.1),
        disabledBackgroundColor: renk.withValues(alpha: 0.05),
        foregroundColor: renk,
        disabledForegroundColor: renk,
        elevation: 0,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: SandikRadius.mdAll),
      );

  /// Ortak davetini sistem paylaşım sayfasına verir.
  ///
  /// Eskiden bu çağrı düğmenin `onPressed`'inde çıplaktı: dikdörtgen YOK,
  /// `catch` YOK. iPad'de share_plus fırlatıyor, hatayı kimse yakalamıyor ve
  /// `runZonedGuarded` onu ÇÖKME olarak kaydediyordu — Crashlytics'teki
  /// `MethodChannelShare.share` raporunun aynısı, yalnızca başka düğmeden.
  /// Kullanıcı tarafında ise hiçbir şey olmuyordu: davet paylaşılmıyor,
  /// ekranda tek kelime yok.
  Future<void> _davetiPaylas(BuildContext dugmeContext) async {
    final kod = _generatedCode;
    if (kod == null) return;
    final shortCode = kod.split(':')[0];
    // Davet metni indirme bağlantısı taşır (2026-09-20): eşi uygulamayı
    // henüz kurmamış olan kullanıcı "Uygulamayı aç" cümlesiyle mağazada
    // "sandık" arıyor ve bulamıyordu (ı→i katlaması, ASO_2026_09.md).
    // Bağlantı kodu da taşır; `/indir/` sayfası kodu görünür yazar.
    final l10n = context.l10n;
    final msg = l10n.partnerInviteMessage(
      shortCode,
      Magaza.indirBaglantisi(kaynak: 'invite', kampanya: 'ortak', kod: shortCode),
    );
    final origin = ShareCardService.originOf(dugmeContext);
    try {
      await ShareCardService.shareText(
        msg,
        subject: l10n.partnerInviteSubject,
        origin: origin,
      );
      unawaited(AnalyticsService.instance.logPartnerInviteSent());
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'ProfileScreen.shareInviteCode');
      if (mounted) await _showMsg(friendlyError(e), isError: true);
    }
  }

  Future<void> _generateCode() async {
    final user = ref.read(authProvider).valueOrNull;
    if (user == null) return;
    // Kilit ve gösterge düğmede ([SandikAsyncButton]); eski `_generating` /
    // `_busy` bayrakları ve "Kod üretiliyor..." perdesi kalktı (2026-10-08).
    if (!await ortakEklenebilirMi(context, ref)) return;
    if (!mounted) return;
    // Sözlük await'lerden ÖNCE çözülür: `context` async boşluğun ardında
    // kullanılamaz (`use_build_context_synchronously`).
    final kopyalandi = context.l10n.codeCopied;
    try {
      final code = await AuthService.instance.generatePartnerCode(user.id);
      // Kod üretimi sürerken ekrandan çıkılabilir; dispose sonrası
      // `setState` fırlatır (2026-09-23 denetimi F18). `finally` yine koşar
      // ve kendi `mounted` denetimini yapar.
      if (!mounted) return;
      setState(() => _generatedCode = code);
      await Clipboard.setData(ClipboardData(text: code));
      await _showMsg(kopyalandi);
    } catch (e) {
      await _showMsg(friendlyError(e), isError: true);
    }
  }

  Future<void> _submitCode() async {
    // Formatter alanı zaten normalize eder; burada tekrar geçirmek
    // programatik doldurma (yapıştırma, otomatik doldurma, test) gibi
    // formatter'ı atlayan yolları da kapsar.
    final code = PartnerCodeInputFormatter.format(_codeCtrl.text);
    if (code.isEmpty || _submitting) return;
    if (!await ortakEklenebilirMi(context, ref)) return;
    if (!mounted) return;
    setState(() => _submitting = true);
    try {
      final result = await ref.read(partnersProvider.notifier).submitCode(code);
      // Ekran kapandıysa denetleyici de dispose edildi: `clear()` ve
      // `setState` ikisi de fırlatırdı (2026-09-23 denetimi F18). Yoklama da
      // başlatılmaz — sonucu gösterecek ekran yok; kabul bildirimi
      // `PartnerInviteListenerService` üzerinden yine gelir.
      if (!mounted) return;
      _codeCtrl.clear();
      setState(() {
        _pendingInviteId = result.inviteId;
        _pendingPartnerName = result.partnerName;
      });
      _startPolling(result.inviteId);
    } on RateLimitedException catch (e) {
      _startRateLimitCountdown(e.retryAfterSeconds);
      if (mounted) {
        // Dialog geri sayımı CANLI göstersin: sabit metin, kullanıcı
        // dialogu okurken bile eskiyordu. Süre dolunca kendini kapatır.
        await showSandikDialog(
          context: context,
          kind: SandikDialogKind.info,
          title: context.l10n.waitABit,
          message: friendlyError(e),
          liveMessage: () {
            final kalan = _rateLimitRemaining;
            if (kalan <= 0) return null; // dialog kapanır
            return context.l10n.tooManyFailedAttempts(_rateLimitLabel);
          },
        );
      }
    } catch (e) {
      await _showMsg(friendlyError(e), isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// Rate limit geri sayımını başlatır. Süre dolunca alan kendiliğinden
  /// açılır — kullanıcının ekrandan çıkıp girmesi gerekmez.
  void _startRateLimitCountdown(int seconds) {
    _rateLimitTicker?.cancel();
    if (!mounted || seconds <= 0) return;
    setState(() {
      _rateLimitedUntil = DateTime.now().add(Duration(seconds: seconds));
    });
    _rateLimitTicker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_rateLimitRemaining <= 0) {
        t.cancel();
        setState(() => _rateLimitedUntil = null);
      } else {
        setState(() {}); // kalan süreyi tazele
      }
    });
  }

  /// Kalan saniye; kilit yoksa 0.
  int get _rateLimitRemaining {
    final until = _rateLimitedUntil;
    if (until == null) return 0;
    final remaining = until.difference(DateTime.now()).inSeconds;
    return remaining > 0 ? remaining : 0;
  }

  /// "4:05" / "45 saniye" biçiminde kalan süre etiketi.
  String get _rateLimitLabel {
    final s = _rateLimitRemaining;
    if (s <= 60) return '$s saniye';
    final dk = s ~/ 60;
    final sn = s % 60;
    return '$dk:${sn.toString().padLeft(2, '0')} dakika';
  }

  void _startPolling(String inviteId) {
    _poll?.cancel();
    // Sabit 3 sn yerine geri çekilmeli yoklama (3→15 sn, en çok 10 dk).
    // Gerçek zamanlı bildirim ayrıca `PartnerInviteListenerService`'ten
    // geliyor; bu yoklama yalnızca push/realtime kaçarsa yedek.
    _poll = BackoffPoller(
      check: () async {
        if (!mounted) return true;
        // `check` zamanlayıcıdan sahipsiz çağrılır: hata zone handler'ına
        // düşüp ÇÖKME sayılırdı (bkz. `PartnersNotifier._tick`). Tur düşerse
        // yoklama sürer, bir sonraki aralıkta yeniden sorulur.
        final String? status;
        try {
          status = await SupabaseService.instance.getInviteStatus(inviteId);
        } catch (e, st) {
          CrashReporter.report(e, st, reason: 'ProfileScreen.inviteStatusPoll');
          return false;
        }
        if (status == 'accepted') {
          await ref.read(partnersProvider.notifier).refresh();
          CrashReporter.arkaPlan(
              ref.read(allPartnerAssetsProvider.notifier).reload(),
              reason: 'ProfileScreen.reloadPartnerAssets');
          if (mounted) {
            final name = _pendingPartnerName;
            setState(() {
              _pendingInviteId = null;
              _pendingPartnerName = null;
            });
            await _showMsg(context.l10n.partnershipCreated(name ?? ''));
          }
          return true;
        }
        if (status == 'rejected') {
          if (mounted) {
            setState(() {
              _pendingInviteId = null;
              _pendingPartnerName = null;
            });
            await _showMsg(context.l10n.requestRejected, isError: true);
          }
          return true;
        }
        return false;
      },
    )..start();
  }

  Future<void> _cancelPending() async {
    final inviteId = _pendingInviteId;
    if (inviteId == null) return;

    final confirm = await showSandikConfirm(
      context: context,
      title: context.l10n.cancelInviteTitle,
      message: context.l10n.cancelInviteBody,
      confirmLabel: context.l10n.yesCancel,
      destructive: true,
    );
    if (!confirm) return;

    _poll?.cancel();
    // Gösterge "Vazgeç" düğmesinde ([SandikAsyncTap] bu Future'ı bekler).
    try {
      await ref.read(partnersProvider.notifier).rejectInvite(inviteId);
      if (mounted) {
        setState(() {
          _pendingInviteId = null;
          _pendingPartnerName = null;
        });
        await _showMsg(context.l10n.requestCancelled);
      }
    } catch (e) {
      if (mounted) {
        _startPolling(inviteId);
        await _showMsg(friendlyError(e), isError: true);
      }
    }
  }

  Future<void> _logout() => confirmAndLogout(context, ref);

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).valueOrNull;
    final partnersAsync = ref.watch(partnersProvider);
    // `build`'in kendisinde izlenir (iç builder'da değil): payIle
    // kapanışı başka bir widget'ın build'inde koşar, izleme orada
    // ProfileScreen'i yeniden kurmuyordu.
    final hazir = ref.watch(profilHazirProvider) || _supapDoldu;

    // Tam ekran `_busy` perdesi (ModalBarrier + "İşleniyor..." kutusu),
    // `PopScope` ve gövdeyi kilitleyen `AbsorbPointer` 2026-10-08'de kalktı:
    // hepsi TEK düğmenin isteği için bütün ekranı donduruyordu. Artık her
    // istek kendi düğmesinde döner ([SandikAsyncButton]/[SandikAsyncTap],
    // tek yükleniyor davranışı); diğer düğmeler ve geri hareketi serbest.
    return CupertinoPageScaffold(
          backgroundColor: context.c.background,
          // Cam başlık (bayrak `goz_alici`, 2026-10-12); kapalıyken eski
          // SafeArea > Column birebir.
          child: SandikKaydirmaBasligi(
            kimlik: 'profil',
            baslik: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header — ölçüler Performans ekranıyla BİREBİR
                // (2026-09-28): dikey xs, `headlineMedium`.
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: SandikSpace.screenH(context),
                      vertical: SandikSpace.xs),
                  child: Row(
                    children: [
                      // Başlık hep "Profil" (Ar-Ge 5 Kas 21:00 tasarım 3):
                      // çoklu hesapta aktif hesabın adıydı, kimlik kartı adı
                      // ikinci kez yazıyordu. Hesap değiştirme kartta
                      // (`HesapBasligi`, "Hesap ⌄").
                      Expanded(
                        child: SandikKucululenBaslik(
                          child: Text(
                            'Profil',
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.fade,
                            style: context.t.headlineMedium
                                ?.copyWith(color: context.c.text90),
                          ),
                        ),
                      ),
                      // Tema hızlı geçişi buradaydı; 2026-10-04 sadeleştirmede
                      // kaldırıldı — tema YALNIZ Ayarlar'daki üçlü seçicide.
                      //
                      // Ayarlar dişlisi ve çıkış simgesi de buradaydı; 1 Kas
                      // (Ar-Ge 20:45 #2-#3, müşteri "yap") ikisi de listeye
                      // indi: ayar grupları sayfanın altında (bir dokunuş
                      // eksi), çıkış en sonda metinle (yıkıcı eylem dişlinin
                      // yanında yanlış dokunuşa açıktı).
                      //
                      // Başlık satırı yine 44 pt: öteki sekmelerin başlığı
                      // düğmeli; yükseklik düşerse "dört sekmede aynı çizgi"
                      // (2026-09-28) bozulur.
                      const SizedBox(height: SandikTouch.min),
                    ],
                  ),
                ),
              ],
            ),
                // Body
            govde: SandikKaydirmaBasligi.payIle((ustPay) {
              // Yükleyici → tam sayfa çapraz solar (2026-10-14 geçişi);
              // satırlar tek tek değil, hep birlikte gelir.
              return SandikIcerikGecisi(
                tamEkran: true,
                anahtar: hazir,
                child: !hazir
                    ? Padding(
                        padding: EdgeInsets.only(top: ustPay),
                        child: const SandikLoadingScreen())
                    : SandikYenile(
      color: context.c.amberText,
      edgeOffset: ustPay,
      onRefresh: () async {
        await ref.read(partnersProvider.notifier).refresh();
        CrashReporter.arkaPlan(
            ref.read(allPartnerAssetsProvider.notifier).reload(),
            reason: 'ProfileScreen.reloadPartnerAssets');
      },
      child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      // Liste kısa ama tur hedefi `ayarlar` en altta: tembel kurulumda
      // ekran dışındaysa çapası hiç takılmaz, tur onu bulamazdı.
      scrollCacheExtent: const ScrollCacheExtent.pixels(4000),
                      // Üst dolgu 0: ilk kart başlık bloğunun hemen altında,
                      // dört sekmede aynı çizgi (2026-09-28).
                      padding: EdgeInsets.fromLTRB(
                          SandikSpace.screenH(context),
                          ustPay,
                          SandikSpace.screenH(context), SandikSpace.xs),
                      children: [
                        // Oturum çözülmeden bu ekran kurulmaz; null yalnızca
                        // çıkış anındaki son karede görülebilir.
                        if (user != null) _buildUserHeader(user),
                        // Premium durumu ayrı afişti; 7 Kas'ta kimlik
                        // kartına tek satır olarak indi (_PremiumDurumSatiri).
                        const SizedBox(height: SandikSpace.lg),
                        // Kilometre taşları (Ar-Ge 1 Kas 20:45 #1, ücretsiz):
                        // kimliğin hemen altında, tek satır. Boşken sıfır
                        // yükseklik; alt boşluğunu kendisi taşır.
                        const KilometreTasiSeridi(),
                        // Yıllık özet afişi. Kendi kendini kapatır: bayrak,
                        // takvim penceresi (26 Aralık–10 Ocak) ve verinin
                        // anlamlı olması. Yılın 11 ayı hiç görünmez.
                        const RecapBanner(),
                        // Halka arz takvimi (F6). Bayrak kapalıyken sıfır
                        // yükseklik — Profil yerleşimi değişmez.
                        const HalkaArzProfilSatiri(),
                        // Hedef sayfasının ikinci girişi: yalnız Bugün
                        // kartındaki öneri sönmüşken (Ar-Ge 5 Kas 19:00 #2).
                        const HedefProfilSatiri(),
                        // Zekât hesabı (2026-11-12, ücretsiz): hep görünür;
                        // neden Raporlar değil, `ZekatProfilSatiri` notunda.
                        const ZekatProfilSatiri(),
                        const _PendingRequestsSection(),
                        // Tek satırın üstünde ek boşluk yok: üstteki satır
                        // (halka arz, hedef) alt boşluğunu kendisi taşır.
                        if (!_ortaklikKisa(partnersAsync))
                          const SizedBox(height: 8),
                        if (_ortaklikKisa(partnersAsync))
                          _buildOrtaklikKarti()
                        else ...[
                        SandikSectionHeader(title: context.l10n.partnerActionsUpper),
                        const SizedBox(height: 16),
                        _buildInviteSection(),
                        // Ortak yokken "ORTAKLARIM" + "Henüz ortağın yok"
                        // kartı tekrar oluyordu (yukarıda zaten davet var);
                        // yalnız ortak varken ya da yüklenirken çizilir.
                        if (partnersAsync.valueOrNull?.isEmpty != true) ...[
                        const SizedBox(height: 32),
                        SandikSectionHeader(title: context.l10n.myPartnersUpper),
                        const SizedBox(height: 16),
                        SandikIcerikGecisi(
                          // Yükleme → içerik çapraz solar (2026-10-14).
                          anahtar: SandikIcerikGecisi.hal([partnersAsync]),
                          child: partnersAsync.when(
                          loading: () => const SizedBox(
                            height: 140,
                            child: SandikSkeletonList(
                                rows: 2, padding: EdgeInsets.zero),
                          ),
                          error: (e, _) => SandikErrorView(error: e),
                          // Boş liste buraya gelmez (yukarıdaki koşul).
                          data: (partners) => partners.isEmpty
                              ? const SizedBox.shrink()
                              : Column(
                                  children: [
                                    ...partners
                                        .map((p) => _buildPartnerTile(p)),
                                    const SizedBox(height: SandikSpace.md),
                                    const LeaderboardHeroCard(),
                                  ],
                                ),
                        ),
                        ),
                        ],
                        ],
                        // Yüzdelik dilim şeridi 2026-09-21'de ana ekrandan
                        // buraya: sosyal karşılaştırma Yarış'ın yanında.
                        // Kapıları (bayrak, opt-in, k-anonimlik, yatırımcı
                        // seviyesi) değişmedi; boşken hiç çizilmez.
                        if (seviyeGorunurlugu(ref.watch(yatirimciSeviyesiProvider))
                            .percentile)
                          Builder(builder: (context) {
                            final ps = ref.watch(portfolioProvider).valueOrNull;
                            if (ps == null) return const SizedBox.shrink();
                            return PercentileStrip(
                              myAssets: ps.assets,
                              toTRY: ps.toTRY,
                              padding: const EdgeInsets.only(top: 12),
                            );
                          }),
                        const SizedBox(height: SandikSpace.xl),
                        // Ayarlar: hub'ın dört grubu burada (`AyarGrupSatirlari`,
                        // TEK yer). Tur hedefi `ayarlar` dişliden bu başlığa
                        // taşındı.
                        TourAnchor(
                          target: TourTarget.ayarlar,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SandikSectionHeader(
                                  title: context.l10n.settingsTitle),
                              const SizedBox(height: SandikSpace.md),
                              // Tek hesapta "Hesap ekle" burada (Ar-Ge 7 Kas):
                              // adın yanında ok yok, ikinci hesabın yolu bu
                              // satır. İki ve daha fazla hesapta menüde.
                              AyarGrupSatirlari(
                                hesapEkle: _tekHesapEklenebilir(user)
                                    ? () => hesapEklemeyiBaslat(context, user)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: SandikSpace.lg),
                        SandikCard(
                          padding: EdgeInsets.zero,
                          child: SandikLogoutButton(
                              onPressed: _logout, satir: true),
                        ),
                        const SizedBox(height: SandikSpace.xxl),
                      ],
                    ),
    ));
            }),
            ),
        );
  }

  /// Çoklu hesap açık ve bu cihazda başka hesap yok: Ayarlar'da
  /// "Hesap ekle" satırı görünür.
  bool _tekHesapEklenebilir(AppUser? user) =>
      user != null &&
      ref.watch(cokluHesapGorunurProvider) &&
      !ref.watch(kayitliHesaplarProvider).any((h) => h.uid != user.id);

  /// Kimlik kartı: avatar, "ad ⌄", e-posta ve tek satır Premium durumu
  /// (Profil yeniden tasarımı, yasin 7 Kas).
  ///
  /// Hesap değiştirme ayrı "Hesap ⌄" düğmesiydi; artık adın kendisi
  /// ([HesapBasligi], ok yalnız iki ve daha fazla hesapta). Ayrı Premium
  /// kartı da kalktı: durum adın altında tek satır ([_PremiumDurumSatiri]),
  /// ekranın üstü bir kart kısaldı.
  Widget _buildUserHeader(AppUser user) {
    final adStili = context.t.headlineMedium?.copyWith(color: context.c.text90);
    return SandikCard(
      padding: const EdgeInsets.all(SandikSpace.md),
      radius: SandikRadius.lg,
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: context.c.amberFill.withValues(alpha: 0.1),
            child: Text(
              user.displayName.isNotEmpty
                  ? user.displayName[0].toUpperCase()
                  : '?',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: context.c.amberText),
            ),
          ),
          const SizedBox(width: SandikSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Çoklu hesap (bayrak `coklu_hesap`): ad hesap menüsünü
                // açar. Kapalıyken ad birebir eski düz metin.
                if (ref.watch(cokluHesapGorunurProvider))
                  TourAnchor(
                    target: TourTarget.hesapBasligi,
                    child: HesapBasligi(ad: user.displayName, stil: adStili),
                  )
                else
                  Text(user.displayName, style: adStili),
                const SizedBox(height: 4),
                Text(user.email,
                    style:
                        context.t.titleMedium?.copyWith(color: context.c.text36)),
                const _PremiumDurumSatiri(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInviteSection() {
    return Column(
      children: [
        // Kod üretme
        TourAnchor(
          target: TourTarget.davetKodu,
          child: SandikCard(
          padding: const EdgeInsets.all(SandikSpace.md),
          bordered: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.generateInviteCode,
                  style: context.t.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.c.text90)),
              const SizedBox(height: 8),
              Text(
                context.l10n.generateInviteCodeBody,
                style: context.t.bodyMedium?.copyWith(color: context.c.text36),
              ),
              const SizedBox(height: SandikSpace.md),
              if (_generatedCode != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.c.golge.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(SandikRadius.md),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _generatedCode!.split(':')[0],
                          style: context.t.numLarge.copyWith(
                            fontWeight: FontWeight.w700,
                            color: context.c.amberText,
                            letterSpacing: 4,
                          ),
                        ),
                      ),
                      // `Builder`: `sharePositionOrigin` dokunulan DÜĞMENİN
                      // dikdörtgeninden üretilir, ekranın tamamından değil —
                      // iPad popover'ının oku düğmeyi göstersin.
                      // Simge uygulamanın tek paylaş düğmesi (yasin
                      // 2026-10-30, "her yerde aynı standart"): eskiden
                      // amber Android `share_rounded`'dı ve etiketsizdi;
                      // şimdi gri `ios_share` + erişilebilirlik etiketi.
                      Builder(
                        builder: (dugmeContext) => SandikPaylasDugmesi(
                          onPressed: () => _davetiPaylas(dugmeContext),
                          tooltip: context.l10n.shareInviteCode,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              // Tek yükleniyor davranışı (2026-10-08): kilit + gösterge
              // [SandikAsyncButton]'da; "Üretiliyor..." metni ve tam ekran
              // perde yerine etiketin üstünde küçük gösterge döner. Görünüş
              // eski kutunun aynısı (46 yükseklik, %10 amber zemin, meşgulken
              // %5) — `style` ile taşındı.
              SandikAsyncButton(
                onPressed: _generateCode,
                height: SandikTouch.min,
                style: _hafifDolguStili(context.c.amberFill),
                child: Text(
                  context.l10n.generateCode,
                  style: context.t.titleMedium?.copyWith(
                      color: context.c.amberText, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        ),
        const SizedBox(height: 16),
        // Kod girme
        SandikCard(
          padding: const EdgeInsets.all(SandikSpace.md),
          bordered: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.enterPartnerCode,
                  style: context.t.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.c.text90)),
              const SizedBox(height: 8),
              Text(
                // Örnek kod gerçek alfabeden seçilmeli: 0/1/I/O üretimde
                // kullanılmıyor, "ABCDE-12345" hiç üretilemeyecek bir
                // koddu ve kullanıcıyı yanıltıyordu.
                context.l10n.enterPartnerCodeBody,
                style: context.t.bodyMedium?.copyWith(color: context.c.text36),
              ),
              const SizedBox(height: 16),
              if (_pendingInviteId != null) ...[
                _buildWaitingCard(),
              ] else ...[
                TextField(
                  controller: _codeCtrl,
                  focusNode: _codeFocus,
                  // Kilitliyken alan kapalı: kullanıcı boşuna yazıp
                  // yeni bir ret almasın.
                  enabled: _rateLimitRemaining == 0,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.characters,
                  // Ortaklık kodu sözlükte olmayan bir dizidir; otomatik
                  // düzeltme ve öneri girilen kodu bozar.
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  // Tireyi kullanıcıdan beklemek "geçersiz format"
                  // hatasının başlıca sebebiydi; artık otomatik eklenir
                  // ve alfabe dışı karakterler süzülür.
                  inputFormatters: [PartnerCodeInputFormatter()],
                  onSubmitted: (_) {
                    if (!_submitting) _submitCode();
                  },
                  // Kilitliyken metin söner: çerçeve kilitli alanda da aynı
                  // hairline (`sandikGirisTemasi`), kilidi metin anlatır.
                  style: TextStyle(
                      color: _rateLimitRemaining == 0
                          ? context.c.text90
                          : context.c.text36),
                  decoration: context.inputDecoration('XXXXX-XXXXX'),
                ),
                // Kilitliyken kalan süre canlı gösterilir; diyalog
                // kapandıktan sonra da ne kadar bekleneceği görünür.
                if (_rateLimitRemaining > 0) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // Material ikon fontu paketleniyor; CupertinoIcons
                      // burada tofu (boş kutu) olarak render ediliyordu.
                      Icon(Icons.schedule_rounded,
                          size: 15, color: context.c.text36),
                      const SizedBox(width: SandikSpace.sm),
                      Expanded(
                        child: Text(
                          context.l10n.tooManyAttempts(_rateLimitLabel),
                          style: context.t.bodySmall
                              ?.copyWith(color: context.c.text36),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                // Tek yükleniyor davranışı (2026-10-08): düğmeden başlayan
                // gönderimde gösterge etiketin üstünde döner. Klavyeden
                // (`onSubmitted`) başlayan gönderimde düğme `_submitting` ile
                // sönük + "Gönderiliyor..." metni — o yolda düğmenin kendi
                // kilidi devrede değil.
                SandikAsyncButton(
                  onPressed: (_submitting || _rateLimitRemaining > 0)
                      ? null
                      : _submitCode,
                  height: SandikTouch.min,
                  // Nötr (Ar-Ge 1 Kas 20:45 tasarım 4): yeşil bu uygulamada
                  // kâr demek; ikincil düğme nötr, "Davet et" amber.
                  style: _hafifDolguStili(context.c.text90),
                  child: Text(
                    _submitting
                        ? context.l10n.sendingEllipsis
                        : (_rateLimitRemaining > 0
                            ? context.l10n.waitFor(_rateLimitLabel)
                            : context.l10n.requestPartnership),
                    style: context.t.titleMedium?.copyWith(
                        color: _rateLimitRemaining > 0
                            ? context.c.text36
                            : context.c.text90,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWaitingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.c.amberFill.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(SandikRadius.md),
        border:
            Border.all(color: context.c.amberFill.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CustomLoadingIndicator(size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.awaitingApproval(_pendingPartnerName ?? ''),
                  style: context.t.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.c.text90),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Onay diyaloğu + iptal isteği tek Future: gösterge istek bitene
          // kadar düğmede döner, ikinci dokunuş yutulur (2026-10-08).
          SandikAsyncTap(
            onTap: _cancelPending,
            // HIG 44pt — 13pt metin sıfır padding'de ~17pt hedef veriyordu.
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  widthFactor: 1,
                  child: Text(context.l10n.cancel,
                      style: context.t.bodyMedium
                          ?.copyWith(color: context.c.text36)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Ortaklık bölümü tek karta insin mi? Yalnız ortak listesi YÜKLENMİŞ
  /// ve boşken, kullanıcı bölümü açmamışken ve yarım kalmış bir akış yokken
  /// (üretilmiş kod ya da yanıt bekleyen istek görünür kalmalı). Yüklenirken
  /// eski yerleşim: ortağı olan kullanıcıda kart bir an görünüp kaybolmasın.
  bool _ortaklikKisa(AsyncValue<List<PartnerAccount>> partnersAsync) =>
      !_ortaklikAcik &&
      _generatedCode == null &&
      _pendingInviteId == null &&
      partnersAsync.valueOrNull?.isEmpty == true;

  /// Ortağı olmayana TEK SATIR (Ar-Ge 5 Kas 21:00 #2, müşteri YAP).
  ///
  /// Eskiden iki düğmeli kart (~140 pt) her açılışta Ayarlar'dan önce
  /// duruyordu: özelliği bir kez öğrenen için kalıcı tanıtım. iOS Ayarlar
  /// "Aile Paylaşımı" da tek satırdır, eylemler içeride. Satır "Halka
  /// arzlar" kalıbında; dokununca bölüm açılır, "Kod üret" ve "Kod gir"
  /// orada. Tur adımı `davetKodu` kısa hâlde bu satıra bağlanır.
  Widget _buildOrtaklikKarti() {
    final c = context.c;
    return TourAnchor(
      target: TourTarget.davetKodu,
      child: SandikCard(
        padding: const EdgeInsets.symmetric(
            horizontal: SandikSpace.md, vertical: SandikSpace.smd),
        onTap: () => setState(() => _ortaklikAcik = true),
        child: Semantics(
          button: true,
          child: Row(
            children: [
              // Ayarlar'ın ikon kutusu ve ok rengi (Ar-Ge 23 Kas 0203 #5).
              const ExcludeSemantics(
                child: SandikIkonKutusu(Icons.people_outline_rounded),
              ),
              const SizedBox(width: SandikSpace.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.ortakPortfoyKartBaslik,
                      style: context.t.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600, color: c.text90),
                    ),
                    Text(
                      context.l10n.ortakPortfoySatirAlt,
                      style: context.t.bodySmall?.copyWith(color: c.text58),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: c.text58, size: SandikOlcu.ikon),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPartnerTile(PartnerAccount p) {
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: SandikCard(
      padding: const EdgeInsets.all(16),
      bordered: false,
      // Kartın altında "Görebildiği portföyler" satırı (0135, çoklu portföy
      // görünür ve adlandırılmış portföy varken; yoksa sıfır boy — kart
      // birebir eski). Gizle/göster BENİM ekranımı, bu satır ONUN ekranını
      // yönetir; ikisi ayrı sorular, bu yüzden ayrı satır.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
      Row(
        children: [
          CircleAvatar(
            backgroundColor: p.isActive
                ? context.c.gain.withValues(alpha: 0.1)
                : context.c.text36.withValues(alpha: 0.1),
            child: Text(
              p.user.displayName.isNotEmpty
                  ? p.user.displayName[0].toUpperCase()
                  : '?',
              style: TextStyle(
                  color: p.isActive ? context.c.gain : context.c.text36,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.user.displayName,
                    style: context.t.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.c.text90)),
                Text(
                  p.isActive ? 'Görünür' : 'Gizlendi',
                  style: context.t.titleSmall?.copyWith(
                      color: p.isActive ? context.c.gain : context.c.text36),
                ),
              ],
            ),
          ),
          // Tek yükleniyor davranışı (2026-10-08): her ikon kendi isteğinde
          // kilitlenir ve göstergeyi kendi kutusunda gösterir. Eski ekran
          // geneli `_busy` + perde kalktı.
          SandikAsyncTap(
            onTap: () async {
              // Ağ hatası eskiden `_busy`'yi sonsuza dek açık bırakıyor (tüm
              // ortak eylemleri kilitliyor) ve yakalanmayan hata
              // Crashlytics'e çökme olarak düşüyordu (2026-09-23
              // denetimi F18 ile aynı tur). Kilit artık [SandikAsyncTap]'in
              // `finally`'sinde; hata yine burada yakalanır.
              try {
                await ref
                    .read(partnersProvider.notifier)
                    .toggleHidden(p.user.id, p.isActive);
              } catch (e, st) {
                CrashReporter.report(e, st,
                    reason: 'ProfileScreen.toggleHidden');
                if (mounted) {
                  await _showMsg(friendlyError(e), isError: true);
                }
              }
            },
            zemin: _ActionIcon.kutu(
                p.isActive ? context.c.text58 : context.c.gain),
            child: _ActionIcon(
              kutusuz: true,
              icon: p.isActive
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              color: p.isActive ? context.c.text58 : context.c.gain,
              semanticLabel: p.isActive ? 'Ortağı gizle' : 'Ortağı göster',
            ),
          ),
          const SizedBox(width: 8),
          SandikAsyncTap(
            onTap: () => _confirmRemove(p.user.id, p.user.displayName),
            zemin: _ActionIcon.kutu(context.c.loss),
            child: _ActionIcon(
              kutusuz: true,
              icon: Icons.delete_outline_rounded,
              color: context.c.loss,
              semanticLabel: context.l10n.removePartnerSemantics,
            ),
          ),
        ],
      ),
      OrtakPaylasimSatiri(ortak: p.user),
        ],
      ),
    ));
  }

  Future<void> _confirmRemove(String partnerId, String name) async {
    final confirm = await showSandikConfirm(
      context: context,
      title: context.l10n.removePartnerTitle,
      message: context.l10n.removePartnerBody(name),
      confirmLabel: context.l10n.removeWord,
      destructive: true,
    );
    if (confirm && mounted) {
      // Gizle/göster ile aynı gerekçe: hata yakalanır, kilit (çağıran
      // [SandikAsyncTap]) `finally`'de açılır.
      try {
        await ref.read(partnersProvider.notifier).removePartner(partnerId);
      } catch (e, st) {
        CrashReporter.report(e, st, reason: 'ProfileScreen.removePartner');
        if (mounted) await _showMsg(friendlyError(e), isError: true);
      }
    }
  }
}

// ── Bekleyen onay istekleri (kod sahibine gösterilir) ─────────────────────────

class _PendingRequestsSection extends ConsumerStatefulWidget {
  // `userId` parametresi KALDIRILDI: liste artık `pendingInvitesProvider`'dan
  // geliyor ve o kullanıcıyı `authProvider`'dan okuyor. Parametre kalsaydı
  // iki kaynak oluşur, çıkış/giriş sonrası biri eskiyebilirdi.
  const _PendingRequestsSection();

  @override
  ConsumerState<_PendingRequestsSection> createState() =>
      _PendingRequestsSectionState();
}

class _PendingRequestsSectionState
    extends ConsumerState<_PendingRequestsSection> {
  // Liste `pendingInvitesProvider`'da — bu bölümün KENDİ kopyası YOK.
  //
  // **Ölçülen arıza (kullanıcı bildirimi, 2026-09-16):** kullanıcı bildirimden
  // gelen isteği onaylıyor, geri dönünce istek BURADA duruyordu; ikinci kez
  // basınca "Bu davet zaten yanıtlanmış" hatası alıyordu. Bildirim yolu
  // `PartnershipRequestsScreen`'i bu ekranın ÜSTÜNE push ediyor; orada onay
  // verilince burası haberdar olmuyordu (`initState` geri dönüşte yeniden
  // çalışmaz, `ForegroundPoller` yalnızca uygulama arka plandan dönünce
  // tetikleniyor). Gerekçenin tamamı `pendingInvitesProvider`'da.
  //
  // Poller güvenlik ağı olarak kalıyor: aynı anda karşı taraf yeni bir istek
  // gönderirse ekranı açık tutan kullanıcı 20 sn içinde görür.
  late final ForegroundPoller _poller =
      ForegroundPoller(interval: const Duration(seconds: 20), onTick: _load);

  @override
  void initState() {
    super.initState();
    _poller.start();
  }

  @override
  void dispose() {
    _poller.dispose();
    super.dispose();
  }

  Future<void> _load() => ref.read(pendingInvitesProvider.notifier).refresh();

  Future<void> _showMsg(String msg, {bool isError = false}) =>
      _showPartnerMsg(context, msg, isError: isError);

  Future<void> _accept(Map<String, dynamic> invite) async {
    if (!await ortakEklenebilirMi(context, ref)) return;
    if (!mounted) return;
    final kabulEdildi = context.l10n.partnershipAccepted;
    final inviteId = invite['id'] as String;
    try {
      await ref.read(partnersProvider.notifier).acceptInvite(inviteId);
      // Sunucu turunu beklemeden düşür — o aralıkta kart basılabilir kalıyordu.
      ref.read(pendingInvitesProvider.notifier).kaldir(inviteId);
      CrashReporter.arkaPlan(
          ref.read(allPartnerAssetsProvider.notifier).reload(),
          reason: 'ProfileScreen.reloadPartnerAssets');
      await _load();
      await _showMsg(kabulEdildi);
    } catch (e) {
      await _showMsg(friendlyError(e), isError: true);
    }
  }

  Future<void> _reject(Map<String, dynamic> invite) async {
    final inviteId = invite['id'] as String;
    try {
      await ref.read(partnersProvider.notifier).rejectInvite(inviteId);
      ref.read(pendingInvitesProvider.notifier).kaldir(inviteId);
      await _load();
    } catch (e) {
      await _showMsg(friendlyError(e), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingInvites =
        ref.watch(pendingInvitesProvider).valueOrNull ?? const [];
    if (pendingInvites.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SandikSectionHeader(title: context.l10n.pendingRequestsUpper),
        const SizedBox(height: 12),
        ...pendingInvites.map((invite) => _PendingInviteTile(
              invite: invite,
              onAccept: () => _accept(invite),
              onReject: () => _reject(invite),
            )),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _PendingInviteTile extends StatefulWidget {
  final Map<String, dynamic> invite;
  final Future<void> Function() onAccept;
  final Future<void> Function() onReject;
  const _PendingInviteTile(
      {required this.invite, required this.onAccept, required this.onReject});

  @override
  State<_PendingInviteTile> createState() => _PendingInviteTileState();
}

class _PendingInviteTileState extends State<_PendingInviteTile> {
  String _requesterName = '...';

  @override
  void initState() {
    super.initState();
    final requesterName =
        ((widget.invite['requester_name'] as String?) ?? '').trim();
    if (requesterName.isNotEmpty) {
      _requesterName = requesterName;
      return;
    }
    _loadRequesterName();
  }

  Future<void> _loadRequesterName() async {
    final toUserId = widget.invite['to_user_id'] as String?;
    if (toUserId == null) return;
    AppUser? profile;
    try {
      profile = await SupabaseService.instance.getProfile(toUserId);
    } catch (_) {
      profile = null;
    }
    if (mounted) {
      setState(() => _requesterName = profile?.displayName ?? 'Kullanıcı');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.c.amberFill.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(SandikRadius.md),
        border:
            Border.all(color: context.c.amberFill.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: context.c.amberFill.withValues(alpha: 0.15),
            child: Text(
              _requesterName.isNotEmpty ? _requesterName[0].toUpperCase() : '?',
              style: TextStyle(
                  color: context.c.amberText, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_requesterName,
                    style: context.t.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.c.text90)),
                Text(context.l10n.wantsToPartner,
                    style:
                        context.t.titleSmall?.copyWith(color: context.c.text36)),
              ],
            ),
          ),
          // HIG: dokunma hedefi min 44×44pt. İkon 22pt kalır, tıklanabilir
          // alan görünmez şekilde 44pt'ye genişletilir. Kabul/ret istek atar:
          // tek yükleniyor davranışı (2026-10-08) — [SandikAsyncTap] ikonun
          // yerinde gösterge döndürür, ikinci dokunuşu yutar.
          SandikAsyncTap(
            onTap: widget.onReject,
            child: SizedBox.square(
              dimension: 44,
              child: Semantics(
                button: true,
                label: context.l10n.rejectRequest,
                child: Center(
                  child: Icon(Icons.close_rounded,
                      color: context.c.loss, size: 22),
                ),
              ),
            ),
          ),
          SandikAsyncTap(
            onTap: widget.onAccept,
            child: SizedBox.square(
              dimension: 44,
              child: Semantics(
                button: true,
                label: context.l10n.acceptRequest,
                child: Center(
                  child: Icon(Icons.check_rounded,
                      color: context.c.gain, size: 22),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String semanticLabel;

  // `disabled` parametresi 2026-10-08'de kalktı: tek kullanıcısı ekran geneli
  // `_busy` kilidiydi; artık her ikon kendi isteğinde [SandikAsyncTap] ile
  // kilitlenip gösterge gösteriyor, sönük çizilecek durum kalmadı.
  const _ActionIcon({
    required this.icon,
    required this.color,
    required this.semanticLabel,
    this.kutusuz = false,
  });

  /// `true` → kutu [SandikAsyncTap.zemin]'de çizilir: istek sürerken kutu
  /// yerinde kalır, yalnız ikon göstergeye yer açar.
  final bool kutusuz;

  static BoxDecoration kutu(Color renk) => BoxDecoration(
        color: renk.withValues(alpha: 0.10),
        borderRadius: SandikRadius.mdAll,
        border: Border.all(color: renk.withValues(alpha: 0.18)),
      );

  @override
  Widget build(BuildContext context) {
    final iconColor = color;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Container(
        width: 44,
        height: 44,
        decoration: kutusuz ? null : kutu(iconColor),
        child: Center(child: Icon(icon, color: iconColor, size: 20)),
      ),
    );
  }
}

// ── Premium durumu ───────────────────────────────────────────────────────────

/// Kimlik kartında tek satır Premium durumu (Profil yeniden tasarımı,
/// yasin 7 Kas; önce ayrı "Premium aktif" kartı ya da "Premium'a geç" afişi).
///
/// - **Premium (yasin 10 Kas):** amber ikon + amber "Premium", yanında soluk
///   ayrıntı: "Premium · Yıllık, 5 Kasım 2027 tarihinde yenilenir"; hak
///   bilgisi yoksa yalnız "Premium". (7 Kas'ta vurgusuzdu; yasin düz gri
///   satırı Premium'a yakışmaz bulup işaretledi.)
/// - **Satır her zaman dokunulabilir** ve bugünkü
///   [PremiumAbonelikSatiri]'nı alt sayfada açar ("Yönet", "Satın alımları
///   geri yükle", hediyenin son günlerinde "devam et"). Bunlar Profil'den
///   kalkarsa aboneliği yönetmenin uygulamadaki tek yolu kaybolurdu
///   (iptali zorlaştırmak; Apple 3.1.2). Görünüşte düğme yok, yalnız soluk ok.
/// - **Ücretsiz:** "Premium'a geç ›" (paywall); kapılar birebir eski:
///   paywall anahtarı kapalıyken ya da kilitler askıdayken satır yok,
///   hediyesi bitmişin analitik kaynağı ayrı. Sınırın %80'ine gelen kalem
///   satıra soluk eklenir ("Premium'a geç · 9/10 varlık"); Premium'u
///   bitmiş kullanıcıda metin "Premium'u yeniden başlat" (Ar-Ge 23 Kas
///   0203 #1-2).
class _PremiumDurumSatiri extends ConsumerStatefulWidget {
  const _PremiumDurumSatiri();

  @override
  ConsumerState<_PremiumDurumSatiri> createState() =>
      _PremiumDurumSatiriState();
}

class _PremiumDurumSatiriState extends ConsumerState<_PremiumDurumSatiri> {
  @override
  void initState() {
    super.initState();
    // Deneme hatırlatma bildirimi (Ar-Ge 21 Kas tur 6 #1): Profil'e geçip
    // Premium sayfasını doğrudan açar. `sekmeIstegi` deseni: soğuk açılışta
    // satır kurulmadan yazılan istek ilk karede okunur; tüketilince false.
    MainNavigationScreen.premiumSayfasiIstegi.addListener(_istekGeldi);
    WidgetsBinding.instance.addPostFrameCallback((_) => _istekGeldi());
  }

  @override
  void dispose() {
    MainNavigationScreen.premiumSayfasiIstegi.removeListener(_istekGeldi);
    super.dispose();
  }

  void _istekGeldi() {
    if (!mounted || !MainNavigationScreen.premiumSayfasiIstegi.value) return;
    // Satır premium dışı durumda "Premium'a geç" olur; sayfa yalnız hakkı
    // olana açılır, istek tüketilmeden kalır (ilk geçerli satırda açılır).
    if (!ref.read(paywallVisibleProvider) ||
        !ref.read(effectivePremiumProvider)) {
      return;
    }
    MainNavigationScreen.premiumSayfasiIstegi.value = false;
    premiumSayfasiniAc(context);
  }

  @override
  Widget build(BuildContext context) {
    // Paywall master switch kapalıysa satır hiç gösterilmez.
    if (!ref.watch(paywallVisibleProvider)) return const SizedBox.shrink();
    final l10n = context.l10n;
    final c = context.c;
    if (ref.watch(effectivePremiumProvider)) {
      // Premium satırı Premium gibi görünür ve her zaman dokunulabilir
      // (yasin 10 Kas, ekran görüntüsünde düz gri "Premium"u işaretledi:
      // "bu kısmı premiuma göre yapmalıyız", "premiumu iptal nasıl
      // ediyor?"). 7 Kas'taki "vurgu yok" kararı bununla değişti: amber
      // ikon ve "Premium" w600 amber, ayrıntı soluk. Sunucu hakkı yokken de
      // (mağaza alımı webhook'tan önce, yönetici) sheet açılır, "Yönet"
      // oradadır; önceden bu durumda satır dokunulmazdı ve iptalin
      // uygulamadaki yolu yoktu.
      final hak = ref.watch(gecerliPremiumHakkiProvider);
      final deneme = ref.watch(abonelikDonemiProvider).valueOrNull?.deneme ==
          true;
      final metin =
          premiumDurumMetni(context, hak, DateTime.now(), deneme: deneme);
      // Metin "Premium · yıllık, ..." biçiminde; baştaki "Premium" amber,
      // geri kalanı soluk yazılır. Çeviride önek yoksa metin bütün soluk.
      final onek = l10n.premiumDurum;
      final vurgulu = metin.startsWith(onek);
      final ek = vurgulu ? metin.substring(onek.length) : ' · $metin';
      return _satir(
        context,
        etiket: l10n.premiumDurumAyrintiEtiket(metin),
        onTap: () => premiumSayfasiniAc(context),
        child: Row(
          children: [
            Icon(Icons.workspace_premium_rounded,
                size: SandikSpace.md, color: c.amberText),
            const SizedBox(width: SandikSpace.xs),
            Flexible(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                    text: onek,
                    style: context.t.labelLarge?.copyWith(
                        color: c.amberText, fontWeight: FontWeight.w600),
                  ),
                  if (ek.isNotEmpty)
                    TextSpan(
                      text: ek,
                      style: context.t.bodySmall?.copyWith(color: c.text58),
                    ),
                ]),
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: SandikOlcu.ikonKucuk, color: c.amberText),
          ],
        ),
      );
    }
    // Kilitler askıdaysa (acil kapatma `premium_ayar.acil_kapali`,
    // `kilitlerAskidaProvider`) kullanıcı her şeyi zaten kullanıyor:
    // "Premium'a geç" satın alınan şeyin ne olduğunu söyleyemez. Satır
    // yalnız kilit gerçekten varken çıkar.
    if (!ref.watch(premiumKilitliProvider)) return const SizedBox.shrink();
    // Premium'u bitmiş kullanıcının kaynağı ayrı ki huni analitiğinde
    // bitiş sonrası dönüşüm görünsün; hediye kaynağı 2026-10-20'den beri
    // `hediye_bitti`, deneme/abonelik bitişi `premium_bitti` (Ar-Ge 14 Kas).
    final bitis = ref.watch(premiumBitmisProvider);
    // Sınırın %80'ine gelen kalem (Ar-Ge 23 Kas 0203 #1); seçim
    // sağlayıcıda. Sayaçlı satırın kaynağı ayrı (`profile_banner_sinir`) ki
    // sayacın dönüşüme etkisi görünsün. Bitmiş Premium'da bitiş kaynağı
    // kazanır: huni "bitişten dönüş"ü ölçüyor, sayaç orada yalnız metin.
    final sayac = ref.watch(premiumSinirSayaciProvider);
    final kaynak = bitis == null
        ? sayac == null
            ? 'profile_banner'
            : 'profile_banner_sinir'
        : bitis.hediye
            ? 'hediye_bitti'
            : 'premium_bitti';
    // Premium'u yaşamış kullanıcıya "geç" ilk kez gelenin dili (#2):
    // "yeniden başlat". Sayaç ikisine de aynı biçimde eklenir.
    final durum =
        bitis == null ? l10n.premiumDurumGec : l10n.premiumDurumYeniden;
    final sayacMetni = sayac == null
        ? null
        : switch (sayac.kalem) {
            SinirKalemi.varlik =>
              l10n.premiumSayacVarlik(sayac.sayi, sayac.sinir),
            SinirKalemi.takip =>
              l10n.premiumSayacTakip(sayac.sayi, sayac.sinir),
            SinirKalemi.alarm =>
              l10n.premiumSayacAlarm(sayac.sayi, sayac.sinir),
          };
    final metin = sayacMetni == null
        ? durum
        : l10n.premiumDurumGecSayac(durum, sayacMetni);
    // Premium satırıyla aynı bölme: baştaki durum amber, sayaç soluk;
    // çeviride önek yoksa metin bütün amber kalır (eski görünüş).
    final ek = metin.startsWith(durum) ? metin.substring(durum.length) : '';
    return _satir(
      context,
      etiket: metin,
      onTap: () {
        AnalyticsService.instance.logPremiumGateShown(feature: kaynak);
        PaywallScreen.show(context, source: kaynak);
      },
      child: Row(
        children: [
          Icon(Icons.workspace_premium_rounded,
              size: SandikSpace.md, color: c.amberText),
          const SizedBox(width: SandikSpace.xs),
          Flexible(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(
                  text: ek.isEmpty ? metin : durum,
                  style: context.t.labelLarge?.copyWith(
                      color: c.amberText, fontWeight: FontWeight.w600),
                ),
                if (ek.isNotEmpty)
                  TextSpan(
                    text: ek,
                    style: context.t.bodySmall?.copyWith(color: c.text58),
                  ),
              ]),
            ),
          ),
          Icon(Icons.chevron_right_rounded,
              size: SandikOlcu.ikonKucuk, color: c.amberText),
        ],
      ),
    );
  }

  /// Dokunulabilir satır: en az 44 pt yükseklik, tek semantik düğüm.
  Widget _satir(BuildContext context,
      {required String etiket,
      required VoidCallback onTap,
      required Widget child}) {
    return Semantics(
      container: true,
      button: true,
      label: etiket,
      excludeSemantics: true,
      child: SandikTappable(
        soluk: true,
        haptic: SandikHaptic.none,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SandikTouch.min),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Premium abonelik sayfası. `hak` açılış anında değil sayfanın içinde
/// izlenir: geri yükleme ya da mağazadan dönüşte hak yenilenince açık sayfa
/// bayat tarih/plan göstermesin (Ar-Ge 21 Kas tur 6 #4).
@visibleForTesting
void premiumSayfasiniAc(BuildContext context) {
  showSandikSheet<void>(
    context: context,
    baslik: context.l10n.sandikPremium,
    // Geri yükle/Yönet sonucu sayfa açıkken görünsün (tur 6 #5).
    seritSayfada: true,
    builder: (_) => Consumer(
      builder: (ctx, ref, _) => Padding(
        padding: EdgeInsets.fromLTRB(SandikSpace.screenH(ctx), 0,
            SandikSpace.screenH(ctx), SandikSpace.lg),
        child: PremiumAbonelikSatiri(
            hak: ref.watch(gecerliPremiumHakkiProvider)),
      ),
    ),
  );
}

/// Premium satırının metni (saf; test doğrudan çağırır). Hak yoksa
/// "Premium"; varsa tür ve tarih: mağaza aboneliği "yenilenir", hediye
/// "biter, n gün kaldı", diğerleri "biter"; [deneme] ise "ilk ödeme".
@visibleForTesting
String premiumDurumMetni(BuildContext context, PremiumHakki? hak, DateTime simdi,
    {bool deneme = false}) {
  final l10n = context.l10n;
  if (hak == null) return l10n.premiumDurum;
  final plan = hak.hediye
      ? l10n.prmAbonelikHediye
      : hak.yillik
          ? l10n.prmAbonelikYillik
          : l10n.prmAbonelikAylik;
  final b = hak.bitis;
  if (b == null) return plan;
  final tarih = DateFormat('d MMMM y', Localizations.localeOf(context).toString())
      .format(b.toLocal());
  final kalan = hak.hediye ? hak.kalanGun(simdi) : null;
  // Denemede "yenilenir" ilk ödemeyi saklıyordu; sayfa "ilk ödeme" der, satır
  // da aynı şeyi söyler (Ar-Ge 21 Kas tur 6 #2).
  final detay = hak.kaynak == 'revenuecat' && !hak.iptalEdildi
      ? (deneme
          ? l10n.premiumDurumDenemeIlkOdeme(tarih)
          : l10n.premiumDurumYenilenir(tarih))
      : kalan != null
          ? l10n.premiumDurumHediyeKalan(tarih, kalan)
          : l10n.premiumDurumBiter(tarih);
  return l10n.premiumDurumDetay(plan, detay);
}
