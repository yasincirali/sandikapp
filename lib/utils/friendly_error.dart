import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../l10n/generated/app_localizations_tr.dart';
import '../l10n/l10n.dart';
import '../services/gorunen_hata.dart';
import '../theme/sandik.dart';
import '../widgets/sandik_async_button.dart';
import '../widgets/custom_loading_indicator.dart';

/// Bağlantı hatalarında kullanıcıya gösterilen ortak mesaj.
///
/// **Neden VPN'i ayrıca anıyor (kullanıcı bildirimi, 2026-09-22):** VPN
/// açıkken uygulama çalışmıyor. Sebep tek değil ve hiçbiri istemciden
/// kesin olarak ayırt edilemiyor — VPN sağlayıcısının DNS'i Supabase /
/// Yahoo / TEFAS alan adlarını çözemiyor, çıkış düğümü engelli, ya da
/// TLS araya giren bir sertifikayla kesiliyor. İstemcinin gördüğü şey her
/// üçünde de sıradan bir ağ hatası (`SocketException`, `HandshakeException`,
/// `ClientException`, timeout).
///
/// Bu yüzden VPN TESPİT EDİLMEZ, yalnızca İHTİMAL olarak söylenir. Mesaj
/// iki olasılığı birden taşır: kullanıcı VPN kullanmıyorsa cümlenin ilk
/// yarısı ("internet bağlantını kontrol et") zaten doğru cevaptır, VPN
/// kullanıyorsa ikinci yarısı ona denemesi gereken şeyi söyler. Kesin
/// olmayan bir teşhisi kesinmiş gibi yazmak ("VPN'inizi kapatın"), VPN'i
/// olmayan kullanıcıyı yanlış yere bakmaya gönderirdi.
///
/// Dil (2026-11-08): ekranda gösterilen metin artık `hataBaglanti`
/// anahtarından gelir; bu sabit TÜRKÇE metnin kaydı olarak durur ve
/// `ortak_bilesen_ingilizce_test` iki metnin bayt bayt aynı kaldığını kilitler
/// (eski testler ve destek akışı bu sabite bakıyor).
const String kBaglantiHatasiMesaji =
    'Bağlantı kurulamadı. İnternetini kontrol et; '
    'VPN kullanıyorsan kapatıp tekrar dene.';

/// Mesajı KULLANICIYA YAZILMIŞ istisna — `friendlyError` metni olduğu gibi
/// gösterir.
///
/// 2026-09-23 denetimi U13: boş kayıt formunda "Ad soyad girin." yerine
/// "Bir şeyler ters gitti" çıkıyordu. Uygulamanın kendi `AuthException`'ı
/// `_humanize`'a düşüyordu ve orası yalnızca Türkçe HARF (ğüşıöç…) içeren
/// metni geçiriyordu — "Ad soyad girin.", "Kod girin." gibi düz ASCII
/// Türkçe cümleler ve İngilizce arayüzdeki l10n metinleri eleniyordu.
/// Harf sezgisi "bizim cümlemiz mi" sorusunu yanıtlayamaz; bunu TÜR
/// yanıtlar. Bu arayüzü uygulayan sınıf, mesajına ham sunucu/teknik
/// metin koymamayı üstlenir (ör. `AuthService` ham `AuthApiException.message`
/// yerine `friendlyError(e)` sarar). `utils` → `services` bağımlılığı
/// kurmamak için sözleşme burada, uygulayan sınıf serviste.
abstract interface class KullaniciMesajli implements Exception {
  String get message;
}

/// Hata kullanıcının BAĞLANTISINDAN mı kaynaklanıyor?
///
/// Sınıflandırma `CrashReporter.agHatasiMi` ile AYNI aileyi tanır — orası
/// "bunu çökme sayma" kararını, burası "kullanıcıya ne yazalım" kararını
/// verir. İkisi ayrışırsa Crashlytics'in sessizce geçtiği bir hata
/// ekranda ham `Exception` olarak görünürdü.
///
/// `friendly_error` model/servis katmanına bağımlı olmadığı için liste
/// burada tekrar edilir; `baglanti_hatasi_mesaji_test` iki tarafın da
/// aynı imzaları tanıdığını doğrular.
bool baglantiHatasiMi(Object? error) {
  if (error == null) return false;
  if (error is SocketException ||
      error is TimeoutException ||
      error is HttpException ||
      error is HandshakeException) {
    return true;
  }
  final metin = error.toString();
  for (final iz in const [
    'SocketException',
    'TimeoutException',
    'HttpException',
    'HandshakeException',
    'Failed host lookup',
    'ClientException',
    'Connection closed',
    'Connection reset',
    'Connection refused',
    'Connection timed out',
    'Software caused connection abort',
    'Network is unreachable',
    'No route to host',
    // TLS araya girdiğinde (kurumsal/filtreleyen VPN) görünen imzalar.
    'CERTIFICATE_VERIFY_FAILED',
    'certificate verify failed',
    'Connection closed before full header was received',
    'Connection attempt cancelled',
    'Request has been aborted',
  ]) {
    if (metin.contains(iz)) return true;
  }
  return false;
}

/// Teknik hatayı kullanıcı dostu mesaja çevirir.
///
/// UI'da `Text('Hata: $e')` yerine `Text(friendlyError(e))` kullan —
/// SocketException, TimeoutException, AuthApiException gibi düşük seviye
/// mesajları kullanıcıya gösterme.
///
/// `verbose: true` debug için orijinal mesajı parantez içinde ekler.
///
/// ## Dil (rapor 2026-11-08 02:30 #3)
/// İngilizce seçen kullanıcı ortak hata metnini Türkçe görüyordu. En sık
/// görünen genel mesajlar (bağlantı, bilinmeyen, genel, veri, yetki, dosya,
/// oturum, çok deneme, işlem tamamlanamadı) artık [l10n]'dan gelir.
/// [l10n] verilmezse TÜRKÇE: `context.l10n`'un delegate'siz geri dönüşüyle
/// aynı kural (`l10n.dart`). Servis katmanı, isolate ve testler gibi
/// bağlamsız çağıranlar bugünkü Türkçe metni bayt bayt aynı alır; bağlamı
/// olan ortak bileşenler (`SandikErrorView`, `sandikSnackError`,
/// `showAppError`) `context.l10n` geçirir. Global bir "şu anki dil" durumu
/// bilerek kurulmadı: hata metninin dili çağıranın ağacından gelsin, test
/// sırası ya da dil değişimi anında eski değer kalmasın.
/// Kalan özel mesajlar (giriş/kayıt ayrıntıları) sonraki turlarda.
String friendlyError(
  Object? error, {
  bool verbose = false,
  AppLocalizations? l10n,
}) {
  final l = l10n ?? AppLocalizationsTr();
  if (error == null) return l.hataBilinmeyen;

  String message;

  // Bağlantı ailesi TEK mesajda birleşti (2026-09-22). Eskiden üç ayrı
  // cümle vardı (host lookup / timeout / http) ve hiçbiri VPN'den söz
  // etmiyordu; VPN açık kullanıcı "İnternet bağlantını kontrol et" okuyup
  // internetinin çalıştığını görünce uygulamanın bozuk olduğunu sanıyordu.
  // Ayrım kullanıcı için anlamlı değildi: üçünde de yapılacak şey aynı.
  if (error is KullaniciMesajli && error.message.trim().isNotEmpty) {
    message = error.message.trim();
  } else if (baglantiHatasiMi(error)) {
    message = l.hataBaglanti;
  } else if (error is FormatException) {
    message = l.hataVeriOkunamadi;
  } else if (error is AuthApiException) {
    message = _authMessage(error.message, l);
  } else if (error is AuthException) {
    message = _authMessage(error.toString(), l);
  } else if (error is PostgrestException) {
    // RLS/permission veya constraint hatası
    if (error.code == '23505') {
      message = l.hataKayitVar;
    } else if (error.code == '42501' || error.message.contains('permission')) {
      message = l.hataYetkiYok;
    } else {
      message = l.hataVeriIslemi;
    }
  } else if (error is StorageException) {
    message = l.hataDosyaIslemi;
  } else {
    message = _humanize(error.toString(), l);
  }

  if (verbose) {
    return '$message  (${error.runtimeType})';
  }
  return message;
}

/// [friendlyError]'in hangi dala düştüğü: kısa, sabit ASCII kod.
///
/// Neden (2026-10-24, hata ekranında "bize yaz"): destek e-postasına hata
/// METNİ değil yalnız SINIFI yazılır. Ham hata metni sunucu yanıtı, sembol,
/// tutar ya da e-posta taşıyabilir; kullanıcı onu kendi adıyla göndermiş
/// olurdu. Sınıf ise "bağlantı mı, yetki mi, bizim hatamız mı" sorusuna
/// yeter. Sıra [friendlyError] ile AYNI; ikisi ayrışırsa e-postadaki sınıf
/// ekranda görülen mesajla çelişir (`destek_maili_test` kilitli).
String hataSinifi(Object? error) {
  if (error == null) return 'bilinmeyen';
  if (error is KullaniciMesajli && error.message.trim().isNotEmpty) {
    return 'uygulama_mesaji';
  }
  if (baglantiHatasiMi(error)) return 'baglanti';
  if (error is FormatException) return 'veri_okuma';
  if (error is AuthException) return 'kimlik';
  if (error is PostgrestException) {
    if (error.code == '23505') return 'kayit_var';
    if (error.code == '42501' || error.message.contains('permission')) {
      return 'yetki';
    }
    return 'veri_islemi';
  }
  if (error is StorageException) return 'dosya';
  return 'diger';
}

String _authMessage(String raw, AppLocalizations l) {
  final lower = raw.toLowerCase();
  if (lower.contains('invalid login credentials') ||
      lower.contains('invalid_credentials') ||
      lower.contains('invalid email or password')) {
    return 'E-posta veya şifre hatalı.';
  }
  if (lower.contains('email not confirmed')) {
    return 'E-posta adresini doğrula. Gelen kutunu kontrol et.';
  }
  if (lower.contains('user already registered') ||
      lower.contains('already registered')) {
    return 'Bu e-posta zaten kayıtlı.';
  }
  if (lower.contains('user not found')) {
    return 'Kullanıcı bulunamadı.';
  }
  if (lower.contains('too many requests') || lower.contains('rate limit')) {
    return l.hataCokDeneme;
  }
  if (lower.contains('weak password') || lower.contains('password should')) {
    // AuthService.validatePassword ile aynı kural: 8 karakter + harf + rakam.
    return 'Şifre çok zayıf. En az 8 karakter, bir harf ve bir rakam kullan.';
  }
  if (lower.contains('jwt expired') || lower.contains('token expired')) {
    return l.hataOturumDoldu;
  }
  // Girdi kaynaklı sunucu retleri (2026-09-29): kayıt formu bunları artık
  // basmadan önce gösteriyor, ama istemci kuralı sunucudan geride kalırsa
  // kullanıcı yine NEDENİ okumalı — genel "başarısız" değil.
  if (lower.contains('unable to validate email') ||
      lower.contains('email_address_invalid') ||
      (lower.contains('email address') && lower.contains('invalid'))) {
    return 'E-posta adresi geçersiz. Yazımını kontrol et.';
  }
  if (lower.contains('for security purposes')) {
    return 'Güvenlik için kısa bir süre bekle, sonra tekrar dene.';
  }
  // Eskiden "Giriş işlemi başarısız oldu." — kayıt ve kod doğrulamada da
  // bu metne düşülüyor, kullanıcı "kayıt olurken neden giriş?" diye
  // okuyordu (prod, 2026-09-29: "Kayıt hatası: Giriş işlemi başarısız
  // oldu"). Metin akıştan bağımsız.
  return l.hataIslemTamamlanamadi;
}

/// Marka renkli hata dialogu.
void showAppError(BuildContext context, Object? error) {
  if (!context.mounted) return;
  // Hatayı gören kullanıcıya bu oturumda puan sorulmaz (`GorunenHata`).
  GorunenHata.kaydet();
  showSandikDialog(
    context: context,
    kind: SandikDialogKind.error,
    title: context.l10n.hataBaslik,
    message: friendlyError(error, l10n: context.l10n),
  );
}

/// Marka renkli başarı dialogu.
Future<void> showAppSuccess(
  BuildContext context, {
  required String title,
  required String message,
  String actionLabel = 'Tamam',
}) {
  return showSandikDialog(
    context: context,
    kind: SandikDialogKind.success,
    title: title,
    message: message,
    actionLabel: actionLabel,
  );
}

/// Marka renkli bilgi/uyarı dialogu.
Future<void> showAppInfo(
  BuildContext context, {
  required String title,
  required String message,
  String actionLabel = 'Tamam',
}) {
  return showSandikDialog(
    context: context,
    kind: SandikDialogKind.info,
    title: title,
    message: message,
    actionLabel: actionLabel,
  );
}

enum SandikDialogKind { error, success, info }

/// Onay dialogu — iki eylem, tek görsel dil.
///
/// 2026-09 denetimi: 13 dosyada `AlertDialog`, 5 dosyada
/// `CupertinoAlertDialog`; aynı "varlığı sil" diyaloğu iki ekranda ayrı
/// yazılmıştı, çıkış onayı `siz` derken sepet onayı `sen` diyordu. Bu
/// fonksiyon markanın tek onay yüzeyi: [destructive] true ise vurgu `loss`
/// ve uyarı ikonu, değilse amber soru ikonu. [detail] mesajın altına
/// açıklayıcı bir kutu koyar (ör. "bu bir satış değil" uyarısı).
///
/// `true` = onaylandı; kapatma/vazgeçme `false`.
///
/// [islem] (isteğe bağlı, 2026-10-08 "tek yükleniyor davranışı"): verilirse
/// onay düğmesi diyalog kapanmadan ÖNCE bu işi bekler — düğmede
/// [SandikAsyncTap] göstergesi, ikinci dokunuş yutulur, vazgeç/bariyer/geri
/// tuşu iş bitene kadar kapalıdır. Eskiden diyalog `true` ile kapanır, istek
/// (ör. pozisyon silme) ardından hiçbir geri bildirim olmadan sürerdi;
/// kullanıcı "oldu mu?" diye tekrar dokunuyordu. İş başarıyla biterse diyalog
/// `true` ile kapanır. Fırlatırsa diyalog AÇIK kalır ve hata [showAppError]
/// ile gösterilir (kullanıcı yeniden deneyebilir ya da vazgeçer). Kendi hata
/// mesajını göstermek isteyen çağıran hatayı [islem] içinde yakalar — o
/// durumda iş "bitti" sayılır ve diyalog kapanır. [islem] verilmeyen eski
/// çağıranlar için davranış birebir aynıdır.
Future<bool> showSandikConfirm({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Onayla',
  String cancelLabel = 'Vazgeç',
  bool destructive = false,
  Widget? detail,
  bool barrierDismissible = true,
  Future<void> Function()? islem,
}) async {
  if (!context.mounted) return false;
  final palette = context.c;
  final accent = destructive ? palette.loss : palette.amberText;
  final icon =
      destructive ? Icons.warning_amber_rounded : Icons.help_outline_rounded;
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Sandık onay',
    barrierColor: _barrierColor(context),
    transitionDuration: SandikMotion.surface,
    pageBuilder: (ctx, _, __) => const SizedBox.shrink(),
    transitionBuilder: (ctx, anim, _, __) => _diyalogGecisi(
      ctx,
      anim,
      _SandikDialogShell(
        accent: accent,
        icon: icon,
        title: title,
        message: message,
        detail: detail,
        actions: islem == null
            ? [
                _DialogButton(
                  label: cancelLabel,
                  color: palette.text58,
                  filled: false,
                  onTap: () => Navigator.of(ctx).pop(false),
                ),
                _DialogButton(
                  label: confirmLabel,
                  color: accent,
                  filled: true,
                  onTap: () => Navigator.of(ctx).pop(true),
                ),
              ]
            : null,
        actionLabels: [cancelLabel, confirmLabel],
        asyncActions: islem == null
            ? null
            : _OnayIslemEylemleri(
                cancelLabel: cancelLabel,
                cancelColor: palette.text58,
                confirmLabel: confirmLabel,
                accent: accent,
                islem: islem,
              ),
      ),
    ),
  );
  return result == true;
}

/// Kendi içeriğini çizen diyaloglar (form, seçim, `AlertDialog`) için
/// markanın geçişi ve perdesi.
///
/// `showDialog` Flutter'ın DialogRoute'unu kullanır: 150 ms saf solma,
/// büyüme yok, kendi perde rengi. Marka diyalogları ise %94'ten büyüyerek
/// 240 ms'de gelir — hızlı ayar ve temettü diyaloğu "bir anda beliriyor",
/// ötekiler "açılıyor"du; iki hareket dili yan yanaydı (animasyon denetimi
/// 2026-10-01). İçerik aynen kalır, yalnız sunuş markanınki olur.
/// `showDialog` yerine bunu kullan.
Future<T?> showSandikGecisli<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: _barrierColor(context),
    transitionDuration: SandikMotion.surface,
    // `showDialog` gibi güvenli alanda: yatayda çentik diyaloğu kesmesin.
    pageBuilder: (ctx, _, __) => SafeArea(child: Builder(builder: builder)),
    transitionBuilder: (ctx, anim, _, child) =>
        _diyalogGecisi(ctx, anim, child),
  );
}

/// Marka diyalog kartının zemini — onay/bilgi kabuğu ([_SandikDialogShell])
/// ve özel içerikli kabuk ([SandikDiyalogKabugu]) AYNI kartı çizer; yüzey,
/// köşe, vurgu kenarı ve gölge tek yerde.
BoxDecoration _diyalogKarti(BuildContext context, Color accent) =>
    BoxDecoration(
      color: context.isLight ? context.c.surface2 : context.c.surface1,
      borderRadius: BorderRadius.circular(SandikRadius.lg),
      border: Border.all(color: accent.withValues(alpha: 0.30)),
      boxShadow: [
        BoxShadow(
          color:
              context.c.golge.withValues(alpha: context.isLight ? 0.14 : 0.35),
          blurRadius: 30,
          spreadRadius: -6,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: accent.withValues(alpha: 0.18),
          blurRadius: 40,
          spreadRadius: -12,
        ),
      ],
    );

/// Kendi içeriğini çizen diyaloğun marka kabuğu: [showSandikGecisli] ile
/// açılır, içine form/metin/düğme konur.
///
/// ## Neden (Ar-Ge 5 Kas 22:40 #7, TASARIM_DILI §6.6)
/// Geçiş markanınkiydi ama kart Material'ındı: Ayarlar'daki şifre ve yasal
/// uyarı diyaloğu, temettü ve hızlı al/sat `AlertDialog`/`Dialog` kabuğunda
/// açılıyordu — başka köşe, başka yüzey, vurgu kenarı ve gölge yok. Aynı
/// uygulamada iki diyalog görünüşü yan yanaydı. Bu kabuk onay/bilgi
/// diyaloğunun kartını ([_diyalogKarti]) paylaşır; içerik çağıranda kalır.
///
/// - **Klavye:** `AlertDialog`/`Dialog` klavye açılınca yukarı kayıyordu
///   (`viewInsets`); bu kabuk da kayar, yoksa otomatik odaklı alanın
///   altındaki "Kaydet" klavyenin arkasında kalırdı.
/// - **Kaydırma:** [kaydir] açıkken (varsayılan) tüm kart kayar; başlığı ve
///   düğme satırını sabit tutmak isteyen içerik [kaydir] `false` verip
///   gövdesini kendisi `Flexible` + kaydırma içine alır (kart yüksekliği
///   ekranla sınırlıdır).
class SandikDiyalogKabugu extends StatelessWidget {
  const SandikDiyalogKabugu({
    super.key,
    required this.child,
    this.vurgu,
    this.kaydir = true,
    this.padding = const EdgeInsets.fromLTRB(24, 24, 24, 16),
  });

  final Widget child;

  /// Kenar ve hale rengi. Verilmezse marka vurgusu (`amberText`); işlem
  /// diyaloğu kendi anlamını verir (alış yeşil, satış kırmızı).
  final Color? vurgu;
  final bool kaydir;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final kart = Container(
      constraints: const BoxConstraints(maxWidth: 360),
      padding: padding,
      decoration: _diyalogKarti(context, vurgu ?? context.c.amberText),
      child: child,
    );
    return _KlavyePayi(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 32,
            vertical: SandikSpace.md,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: kaydir ? SingleChildScrollView(child: kart) : kart,
          ),
        ),
      ),
    );
  }
}

/// Klavye açıkken diyaloğu klavyenin üstüne iter (`Dialog`'un
/// `viewInsets` davranışı). `showGeneralDialog` sayfası bunu kendisi yapmaz;
/// onay diyaloğuna alan (`detail`) konunca düğmeler klavyenin arkasında
/// kalıyordu. Klavye yokken pay sıfır — görünüş değişmez.
class _KlavyePayi extends StatelessWidget {
  const _KlavyePayi({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedPadding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        duration: SandikMotion.press,
        curve: SandikMotion.enter,
        child: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: child,
        ),
      );
}

/// Perde rengi — aydınlıkta hafif, karanlıkta koyu; iki dialog da bunu kullanır.
/// Ton düz siyah değil, marka yeşiline çalar (`SandikPalette.golge`).
Color _barrierColor(BuildContext context) =>
    context.c.golge.withValues(alpha: context.isLight ? 0.32 : 0.55);

/// Dialog kabuğu — ikon rozeti, başlık, mesaj, isteğe bağlı detay kutusu,
/// eylem satırı. `_SandikDialog` (tek buton, canlı mesaj) ve onay dialogu
/// aynı kabuğu paylaşır.
class _SandikDialogShell extends StatelessWidget {
  const _SandikDialogShell({
    required this.accent,
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
    this.actionLabels,
    this.detail,
    this.asyncActions,
  });

  final Color accent;
  final IconData icon;
  final String title;
  final String message;
  final Widget? detail;
  final List<Widget>? actions;

  /// [actions] etiketleri, aynı sırada — eylem satırı sığma ölçümü.
  final List<String>? actionLabels;

  /// [actions] yerine: kendi meşgul durumunu taşıyan eylem satırı
  /// (`showSandikConfirm(islem:)`).
  final Widget? asyncActions;

  @override
  Widget build(BuildContext context) {
    // Güvenli alan + kaydırma: büyük metin ölçeğinde ya da yatay küçük
    // ekranda kart ekran yüksekliğini aşarsa alt kısmı (düğmeler!) kesilip
    // ulaşılamaz oluyordu. Sığdığında kaydırma görünmez, kart ortada kalır.
    return _KlavyePayi(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 32,
              vertical: SandikSpace.md,
            ),
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 360),
                padding: const EdgeInsets.fromLTRB(24, SandikSpace.lg, 24, 16),
                decoration: _diyalogKarti(context, accent),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: accent.withValues(alpha: 0.35)),
                      ),
                      child: Icon(icon, color: accent, size: 30),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: context.t.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.c.text90,
                      ),
                    ),
                    const SizedBox(height: SandikSpace.smd),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: context.t.bodyMedium?.copyWith(
                        height: 1.4,
                        color: context.c.text58,
                      ),
                    ),
                    if (detail != null) ...[
                      const SizedBox(height: SandikSpace.smd),
                      detail!,
                    ],
                    const SizedBox(height: SandikSpace.md),
                    asyncActions ??
                        _EylemSatiri(
                          actions: actions ?? const [],
                          labels: actionLabels ?? const [],
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eylem satırı: düğmeler yan yana sığmıyorsa ALT ALTA dizilir.
///
/// Eskiden her zaman `Row` + `Expanded` idi ve düğme yüksekliği 46 sabitti.
/// Büyük metin ölçeğinde (Dynamic Type) "Oturumu kapat" yarım genişliğe
/// sığmayıp iki satıra kırılıyor, ikinci satır kutunun dışına taşıp
/// kesiliyordu (kilit ekranı, iPhone ekran görüntüsü 2026-10-15). iOS
/// uyarıları da aynı şeyi yapar: etiket sığmazsa düğmeler dikey yığılır.
/// Karar etiketin TEK SATIR genişliğiyle verilir; yığında onay üstte,
/// vazgeç altta (HIG: iptal en altta, başparmağa yakın).
class _EylemSatiri extends StatelessWidget {
  const _EylemSatiri({required this.actions, required this.labels});

  final List<Widget> actions;

  /// [actions] ile aynı sırada etiketler — sığma ölçümü için.
  final List<String> labels;

  static const double _aralik = SandikSpace.smd;

  @override
  Widget build(BuildContext context) {
    if (actions.length < 2) {
      return Row(children: [for (final a in actions) Expanded(child: a)]);
    }
    return LayoutBuilder(builder: (context, constraints) {
      final yarim = (constraints.maxWidth - _aralik * (actions.length - 1)) /
              actions.length -
          _DialogButton.yatayDolgu * 2;
      final stil = _DialogButton.etiketStili(context, null);
      final scaler = MediaQuery.textScalerOf(context);
      final sigmiyor = labels.any((l) {
        final tp = TextPainter(
          text: TextSpan(text: l, style: stil),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        final w = tp.width;
        tp.dispose();
        return w > yarim;
      });
      if (sigmiyor) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = actions.length - 1; i >= 0; i--) ...[
              actions[i],
              if (i > 0) const SizedBox(height: _aralik),
            ],
          ],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(width: _aralik),
              Expanded(child: actions[i]),
            ],
          ],
        ),
      );
    });
  }
}

/// `showSandikConfirm(islem:)` eylem satırı: onay düğmesi işi bekler.
///
/// Meşgulken vazgeç pasif ve [PopScope] geri tuşu/bariyeri tutar — aksi
/// halde kullanıcı diyalogu kapatır, iş arkada biter ve `pop(true)` YANLIŞ
/// rotayı (alttaki ekranı) kapatırdı.
class _OnayIslemEylemleri extends StatefulWidget {
  const _OnayIslemEylemleri({
    required this.cancelLabel,
    required this.cancelColor,
    required this.confirmLabel,
    required this.accent,
    required this.islem,
  });

  final String cancelLabel;
  final Color cancelColor;
  final String confirmLabel;
  final Color accent;
  final Future<void> Function() islem;

  @override
  State<_OnayIslemEylemleri> createState() => _OnayIslemEylemleriState();
}

class _OnayIslemEylemleriState extends State<_OnayIslemEylemleri> {
  bool _mesgul = false;

  Future<void> _onayla() async {
    setState(() => _mesgul = true);
    try {
      await widget.islem();
    } catch (e) {
      // Hata [SandikAsyncTap]'e iletilmez (dokunma işleyicisinde yakalanmamış
      // async hata olurdu); diyalog açık kalır, kullanıcı hatayı görür.
      if (mounted) {
        setState(() => _mesgul = false);
        showAppError(context, e);
      }
      return;
    }
    if (!mounted) return;
    setState(() => _mesgul = false);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_mesgul,
      child: _EylemSatiri(labels: [
        widget.cancelLabel,
        widget.confirmLabel,
      ], actions: [
        Opacity(
          opacity: _mesgul ? 0.5 : 1,
          child: _DialogButton(
            label: widget.cancelLabel,
            color: widget.cancelColor,
            filled: false,
            onTap: _mesgul ? null : () => Navigator.of(context).pop(false),
          ),
        ),
        // Göstergeyi düğme KENDİ kutusunda çizer (`showIndicator: false`):
        // SandikAsyncTap tüm çocuğu gizler; dolgu ve çerçeve de gidince
        // "Yine de sil" meşgulken yok olmuş gibi görünüyordu (web ekran
        // görüntüsü 2026-10-08).
        SandikAsyncTap(
          onTap: _onayla,
          showIndicator: false,
          child: _DialogButton(
            label: widget.confirmLabel,
            color: widget.accent,
            filled: true,
            mesgul: _mesgul,
            // Dokunuşu dıştaki SandikAsyncTap alır.
            onTap: null,
          ),
        ),
      ]),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.color,
    required this.filled,
    required this.onTap,
    this.mesgul = false,
  });

  final String label;
  final Color color;
  final bool filled;

  /// Kutu (dolgu + çerçeve) yerinde kalır, etiketin yerinde gösterge.
  final bool mesgul;

  /// `null` → dokunuşu sarmalayan alır (ör. [SandikAsyncTap]).
  final VoidCallback? onTap;

  /// Etiketin kutu içi yatay boşluğu — [_EylemSatiri] sığma ölçümü de
  /// bunu düşer.
  static const double yatayDolgu = SandikSpace.smd;

  static TextStyle? etiketStili(BuildContext context, Color? color) =>
      context.t.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: color);

  @override
  Widget build(BuildContext context) {
    // Yükseklik sabit DEĞİL, en az 46: büyük metinde etiket kırılırsa kutu
    // büyür, metin kesilmez (eskiden `SizedBox(height: 46)` ikinci satırı
    // kırpıyordu). 46 ≥ 44 pt dokunma alanı korunur.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: SandikTappable(
        soluk: true,
        haptic: SandikHaptic.none,
        onTap: onTap,
        child: Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: yatayDolgu,
              vertical: SandikSpace.sm,
            ),
            decoration: BoxDecoration(
              color: filled ? color.withValues(alpha: 0.14) : null,
              borderRadius: SandikRadius.mdAll,
              border: Border.all(
                color: color.withValues(alpha: filled ? 0.45 : 0.25),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: mesgul ? 0 : 1,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: etiketStili(context, color),
                  ),
                ),
                if (mesgul)
                  const CustomLoadingIndicator(
                      size: CustomLoadingIndicator.small),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sandık marka kimliğine uygun modal dialog.
///
/// - Koyu yüzey (`Sandik.surface1`) + amber/loss/gain kenar highlight
/// - Renkli ikon rozeti + başlık + mesaj + tek buton
/// - Cupertino/Material scaffold ayrımı fark etmeksizin çalışır
/// Her saniye yeniden çağrılarak canlı mesaj üretir. `null` dönerse
/// dialog kendini kapatır (ör. geri sayım bitti).
typedef LiveMessageBuilder = String? Function();

Future<void> showSandikDialog({
  required BuildContext context,
  required SandikDialogKind kind,
  required String title,
  required String message,
  String actionLabel = 'Tamam',

  /// Verilirse [message] yerine kullanılır ve saniyede bir tazelenir —
  /// geri sayım gibi değişen içerikler için. `null` döndüğü an dialog
  /// otomatik kapanır.
  LiveMessageBuilder? liveMessage,
}) {
  if (!context.mounted) return Future.value();
  // Renkler `context`ten okunur: bu dialog light modda da açılıyor ve
  // sabit koyu yüzey + koyu metin okunmaz hale geliyordu.
  final palette = context.c;
  final Color accent;
  final IconData icon;
  switch (kind) {
    case SandikDialogKind.error:
      accent = palette.loss;
      icon = Icons.error_outline_rounded;
      break;
    case SandikDialogKind.success:
      accent = palette.gain;
      icon = Icons.check_circle_outline_rounded;
      break;
    case SandikDialogKind.info:
      accent = palette.amberText;
      icon = Icons.info_outline_rounded;
      break;
  }
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Sandık dialog',
    barrierColor: _barrierColor(context),
    transitionDuration: SandikMotion.surface,
    pageBuilder: (ctx, _, __) => const SizedBox.shrink(),
    transitionBuilder: (ctx, anim, _, __) => _diyalogGecisi(
      ctx,
      anim,
      _SandikDialog(
        accent: accent,
        icon: icon,
        title: title,
        message: message,
        actionLabel: actionLabel,
        liveMessage: liveMessage,
      ),
    ),
  );
}

class _SandikDialog extends StatefulWidget {
  const _SandikDialog({
    required this.accent,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    this.liveMessage,
  });

  final Color accent;
  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final LiveMessageBuilder? liveMessage;

  @override
  State<_SandikDialog> createState() => _SandikDialogState();
}

class _SandikDialogState extends State<_SandikDialog> {
  Timer? _ticker;
  late String _message;

  @override
  void initState() {
    super.initState();
    _message = widget.liveMessage?.call() ?? widget.message;
    if (widget.liveMessage != null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        final next = widget.liveMessage!();
        if (!mounted) return;
        if (next == null) {
          // Geri sayım bitti — dialogu açık tutmanın anlamı yok.
          _ticker?.cancel();
          Navigator.of(context).maybePop();
          return;
        }
        if (next != _message) setState(() => _message = next);
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Color get accent => widget.accent;
  IconData get icon => widget.icon;
  String get title => widget.title;
  String get message => _message;
  String get actionLabel => widget.actionLabel;

  @override
  Widget build(BuildContext context) {
    // Kabuk onay dialoguyla ORTAK (_SandikDialogShell); burada yalnızca
    // tek eylem ve canlı mesaj var.
    return _SandikDialogShell(
      accent: accent,
      icon: icon,
      title: title,
      message: message,
      actionLabels: [actionLabel],
      actions: [
        _DialogButton(
          label: actionLabel,
          color: accent,
          filled: true,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

String _humanize(String raw, AppLocalizations l) {
  final stripped =
      raw.replaceFirst(RegExp(r'^(Exception|Error|_TypeError):\s*'), '').trim();
  if (stripped.isEmpty || stripped.length > 120) {
    return l.hataGenel;
  }
  // Türkçe harf içeren mesajı geçir — kendi `Exception('…')`larımız için
  // eski sezgi. Uygulamanın AuthException'ı artık [KullaniciMesajli] ile
  // tür üzerinden geçer (U13); bu satır ona güvenmez.
  if (RegExp(r'[ğüşıöçĞÜŞİÖÇ]').hasMatch(stripped)) return stripped;
  return l.hataGenel;
}

/// Sandık diyaloglarının giriş/çıkışı — iki diyalog (onay, bilgi) AYNI geçiş.
///
/// %94'ten büyüyerek + solarak gelir (hiçlikten değil; modal ortada kalır).
/// "Hareketi azalt" açıkken büyüme KALKAR, solma kalır: azaltılmış hareket
/// sıfır hareket değil, konum/ölçek değişimi olmayan hareket (hareket
/// denetimi 2026-09-29 — eskiden azaltılmış harekette de büyüyordu).
/// `FadeTransition`/`ScaleTransition`: her karede `Opacity` yeniden
/// kurulmaz, katmanın opaklığı doğrudan değişir.
///
/// Kapanışta `reverseCurve` [SandikMotion.exit]: tanımsızken kapanış da
/// easeOutCubic'i TERSTEN oynuyordu — diyalog neredeyse tam görünür kalıp
/// son ~80 ms'de birden kayboluyordu; "kapat"a basınca ağır hissettiriyordu
/// (animasyon denetimi 2026-10-01).
Widget _diyalogGecisi(BuildContext ctx, Animation<double> anim, Widget child) {
  final egri = CurvedAnimation(
    parent: anim,
    curve: SandikMotion.enter,
    reverseCurve: SandikMotion.exit,
  );
  if (MediaQuery.disableAnimationsOf(ctx)) {
    return FadeTransition(opacity: egri, child: child);
  }
  return FadeTransition(
    opacity: egri,
    child: ScaleTransition(
      scale: Tween<double>(begin: 0.94, end: 1).animate(egri),
      child: child,
    ),
  );
}
