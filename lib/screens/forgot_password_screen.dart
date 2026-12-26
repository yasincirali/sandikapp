import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show
        BorderSide,
        Colors,
        FilledButton,
        Form,
        FormState,
        GlobalKey,
        Icons,
        Material,
        RoundedRectangleBorder,
        Scaffold,
        TextFormField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/analytics_service.dart';
import '../services/auth_service.dart';
import '../theme/sandik.dart';
import '../widgets/sandik_app_bar.dart';
import '../utils/friendly_error.dart';
import '../widgets/sandik_async_button.dart';
import '../widgets/eposta_oneri_satiri.dart';
import '../l10n/l10n.dart';

/// Şifremi Unuttum — OTP tabanlı akış.
///
/// Adım 1: kullanıcı email girer → sendPasswordResetOtp
/// Adım 2: kod + yeni şifre girer → verifyPasswordResetOtp
///   → başarılıysa Supabase otomatik login yapar; `authProvider` yenilenir,
///     kök ana ekrana geçer.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _passConfirmCtrl = TextEditingController();

  bool _obscure = true;
  bool _loading = false;
  bool _codeSent = false;

  /// Doğrulamadan geçmiş bir kod isteği yapıldı (sonucu ne olursa olsun).
  /// Yapılmadan kapanırsa `sifre_sifirlama_vazgecti` (GA4 turu, 6 Ara):
  /// hata alan `kod_hatasi`'nda sayılır, ikisi karışmasın.
  bool _kodIstendi = false;

  /// "Yeniden gönder" bekleme süresi. Supabase aynı adrese 60 sn içinde
  /// ikinci kurtarma e-postasını reddediyor ve o yanıt `AuthService`'te
  /// "kod gönderdik" hatasına dönüyor; düğme o pencereyi hiç açmaz.
  /// Kayıt OTP ekranıyla aynı süre/desen (`otp_verification_screen`).
  static const _yenidenGonderSn = 60;
  int _cooldown = 0;
  Timer? _cooldownTimer;
  bool _yenidenGonderiliyor = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null) {
      _emailCtrl.text = widget.initialEmail!;
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    if (!_kodIstendi) {
      unawaited(AnalyticsService.instance.logSifreSifirlamaVazgecti());
    }
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    _passCtrl.dispose();
    _passConfirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_emailFormKey.currentState!.validate()) return;
    _kodIstendi = true;
    setState(() => _loading = true);
    try {
      await AuthService.instance.sendPasswordResetOtp(_emailCtrl.text);
      unawaited(AnalyticsService.instance.logSifreSifirlama('kod_gonderildi'));
      if (!mounted) return;
      setState(() {
        _loading = false;
        _codeSent = true;
      });
      _beklemeyiBaslat();
    } catch (e) {
      unawaited(AnalyticsService.instance.logSifreSifirlama('kod_hatasi'));
      if (!mounted) return;
      setState(() => _loading = false);
      showAppError(context, e);
    }
  }

  void _beklemeyiBaslat() {
    _cooldownTimer?.cancel();
    setState(() => _cooldown = _yenidenGonderSn);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _cooldown = _cooldown - 1;
        if (_cooldown <= 0) _cooldownTimer?.cancel();
      });
    });
  }

  /// Aynı adrese kodu yeniden ister. Eskiden tek yol "Farklı bir e-posta
  /// ile tekrar dene"ydi: kod gelmeyen kişi geri dönüp aynı adresi yeniden
  /// yazıyordu (GA4: 30 günde 5 kod gönderimi, 0 giriş).
  Future<void> _yenidenGonder() async {
    if (_cooldown > 0) return;
    setState(() => _yenidenGonderiliyor = true);
    try {
      await AuthService.instance.sendPasswordResetOtp(_emailCtrl.text);
      unawaited(AnalyticsService.instance.logSifreSifirlama('kod_gonderildi'));
      if (!mounted) return;
      _beklemeyiBaslat();
      unawaited(showAppSuccess(
        context,
        title: context.l10n.otpSentTitle,
        message: context.l10n.otpSentMessage,
      ));
    } catch (e) {
      unawaited(AnalyticsService.instance.logSifreSifirlama('kod_hatasi'));
      if (!mounted) return;
      showAppError(context, e);
    } finally {
      if (mounted) setState(() => _yenidenGonderiliyor = false);
    }
  }

  Future<void> _verifyAndUpdate() async {
    if (!_otpFormKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.verifyPasswordResetOtp(
        email: _emailCtrl.text,
        otp: _otpCtrl.text,
        newPassword: _passCtrl.text,
      );
      unawaited(AnalyticsService.instance.logSifreSifirlama('yenilendi'));
      if (!mounted) return;
      await showAppSuccess(
        context,
        title: context.l10n.passwordUpdatedTitle,
        message:
            context.l10n.passwordUpdatedMessage,
      );
      if (!mounted) return;
      // Supabase verifyOTP başarılıyla session açtı. AuthGate bunu KENDİ
      // görmez: `authProvider` oturum değişimini dinlemiyor, girişte `null`
      // çözülmüş hâliyle kalıyordu; kişi "ana ekrana yönlendirileceksin"
      // dedikten sonra yine giriş ekranına düşüyordu (GA4 6 Ara: kod alan
      // 5 kişiden 0 giriş). Kayıt OTP ekranıyla aynı: provider yenilenir,
      // kök ana ekrana geçer (cihaz kapısı ve kilit kapısı yine işler).
      ref.invalidate(authProvider);
      // `login` olayı yalnız şifreyle/sosyal girişte atılıyordu; sıfırlama
      // ile açılan oturum GA'da "giriş" sayılmıyordu.
      unawaited(
          AnalyticsService.instance.logLogin(method: 'sifre_sifirlama'));
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      unawaited(AnalyticsService.instance.logSifreSifirlama('dogrulama_hatasi'));
      if (!mounted) return;
      setState(() => _loading = false);
      showAppError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Üst çubuk `SandikAppBar` (Ar-Ge 5 Kas 22:40 #7, TASARIM_DILI §6.12):
    // eskiden `CupertinoNavigationBar`dı — başlık 17/w600, geri oku 18pt
    // text58; uygulamanın geri kalanındaki çubuktan farklı görünüyordu.
    // Geri davranışı aynı (`Navigator.pop`); `Scaffold` klavye payını
    // `CupertinoPageScaffold` gibi verir.
    return Scaffold(
      backgroundColor: context.c.background,
      appBar: SandikAppBar(title: context.l10n.forgotTitle),
      body: SafeArea(
        child: Material(
          color: Colors.transparent,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: SandikSpace.md, vertical: 16),
            child: _codeSent ? _buildOtpStep() : _buildEmailStep(),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailStep() {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Text(
            context.l10n.forgotIntro,
            style: context.t.bodyLarge?.copyWith(
              color: context.c.text58,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            // Giriş ekranından adres taşındıysa klavye açılıp düğmeyi
            // örtmesin; boşsa doğrudan yazmaya başlansın.
            autofocus: widget.initialEmail == null,
            autocorrect: false,
            textCapitalization: TextCapitalization.none,
            onFieldSubmitted: (_) => _loading ? null : _sendCode(),
            style: context.t.bodyLarge?.copyWith(color: context.c.text90),
            decoration: context.inputDecoration(
              '',
              labelText: context.l10n.email,
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd),
                child:
                    Icon(Icons.email_outlined, color: context.c.text36, size: 20),
              ),
            ),
            validator: (v) =>
                (v == null || !v.contains('@')) ? context.l10n.emailInvalid : null,
          ),
          EPostaOneriSatiri(controller: _emailCtrl),
          const SizedBox(height: 24),
          _primaryButton(
            label: context.l10n.sendCode,
            onTap: _sendCode,
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep() {
    return Form(
      key: _otpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Text(
            context.l10n.codeSentTo(_emailCtrl.text.trim()),
            style: context.t.titleMedium?.copyWith(
              color: context.c.text58,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          // Kod nereye bakılacağı söylenmeden gelmiyordu: sıfırlama postası
          // sık sık Gereksiz klasörüne düşüyor (kayıt OTP ekranıyla aynı ipucu).
          Text(
            context.l10n.otpSpamIpucu,
            style: context.t.bodyMedium?.copyWith(color: context.c.text58),
          ),
          const SizedBox(height: 24),

          // OTP kodu
          TextFormField(
            controller: _otpCtrl,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            // Klavye üstünde gelen kodu öner — tek alanlı OTP'de bu doğrudan
            // çalışır (çok hücreli OTP ekranından farklı olarak).
            autofillHints: const [AutofillHints.oneTimeCode],
            autocorrect: false,
            maxLength: 8,
            style: context.t.numLarge.copyWith(
              color: context.c.text90,
              fontSize: 22,
              letterSpacing: 6,
              fontWeight: FontWeight.w600,
            ),
            decoration: context.inputDecoration(
              '',
              labelText: context.l10n.code,
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd),
                child: Icon(Icons.pin_outlined,
                    color: context.c.text36, size: 20),
              ),
            ),
            validator: (v) => (v == null || v.trim().length < 6)
                ? context.l10n.codeInvalid
                : null,
          ),
          const SizedBox(height: SandikSpace.smd),

          // Yeni şifre
          TextFormField(
            controller: _passCtrl,
            obscureText: _obscure,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            autocorrect: false,
            enableSuggestions: false,
            style: context.t.bodyLarge?.copyWith(color: context.c.text90),
            decoration: context.inputDecoration(
              '',
              labelText: context.l10n.newPassword,
              errorText: _passCtrl.text.isEmpty
                  ? null
                  : AuthService.validatePassword(_passCtrl.text),
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd),
                child: Icon(Icons.lock_outline_rounded,
                    color: context.c.text36, size: 20),
              ),
              suffixIcon: CupertinoButton(
                minimumSize: SandikTouch.minSize,
                padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd),
                onPressed: () => setState(() => _obscure = !_obscure),
                child: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: context.c.text36,
                  size: 20,
                ),
              ),
            ),
            validator: (v) => v == null
                ? context.l10n.passwordRequired
                : AuthService.validatePassword(v),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: SandikSpace.smd),

          // Yeni şifre tekrar
          TextFormField(
            controller: _passConfirmCtrl,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            autocorrect: false,
            enableSuggestions: false,
            onFieldSubmitted: (_) => _loading ? null : _verifyAndUpdate(),
            style: context.t.bodyLarge?.copyWith(color: context.c.text90),
            decoration: context.inputDecoration(
              '',
              labelText: context.l10n.newPasswordRepeat,
              errorText: (_passConfirmCtrl.text.isNotEmpty &&
                      _passConfirmCtrl.text != _passCtrl.text)
                  ? context.l10n.passwordsMismatch
                  : null,
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd),
                child: Icon(Icons.lock_outline_rounded,
                    color: context.c.text36, size: 20),
              ),
            ),
            validator: (v) =>
                v != _passCtrl.text ? context.l10n.passwordsMismatch : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 24),

          _primaryButton(
            label: context.l10n.updatePassword,
            onTap: _verifyAndUpdate,
          ),
          const SizedBox(height: 12),
          _yenidenGonderSatiri(),
          CupertinoButton(
            onPressed: _loading
                ? null
                : () => setState(() {
                      _codeSent = false;
                      _otpCtrl.clear();
                      _passCtrl.clear();
                      _passConfirmCtrl.clear();
                    }),
            child: Text(
              context.l10n.tryAnotherEmail,
              style: context.t.bodyMedium?.copyWith(color: context.c.amberText),
            ),
          ),
        ],
      ),
    );
  }

  /// "Kodu almadın mı? Yeniden gönder (43s)" — kayıt OTP ekranının
  /// deseni; Wrap dar ekranda büyük yazıyla taşmasın diye.
  Widget _yenidenGonderSatiri() {
    final gonderebilir = !_loading && !_yenidenGonderiliyor && _cooldown <= 0;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          context.l10n.otpNotReceived,
          style: context.t.bodyMedium?.copyWith(color: context.c.text58),
        ),
        SandikAsyncTap(
          onTap: gonderebilir ? _yenidenGonder : null,
          child: Text(
            _yenidenGonderiliyor
                ? context.l10n.sending
                : _cooldown > 0
                    ? context.l10n.resendIn(_cooldown)
                    : context.l10n.resend,
            style: context.t.bodyMedium?.copyWith(
              color: gonderebilir ? context.c.amberText : context.c.text36,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  /// Ana eylem düğmesi — tek yükleniyor davranışı (2026-10-08):
  /// [SandikAsyncButton]; eski cam görünüm (`Container` süslemesi) `style`
  /// + dış gölge ile birebir. Eski not: CupertinoButton iOS release'te jest
  /// yarışını kaydırmaya kaptırıyordu; FilledButton düz dokunma tanıyıcısı
  /// kullanır.
  ///
  /// `_loading` KALIR: klavyedeki "Bitti" de isteği tetikler (düğmeden
  /// geçmez) ve "Başka e-posta dene" istek sürerken kapalıdır. `mesgul:`
  /// ile klavye yolunda da gösterge bileşenden çizilir (tek gösterge).
  Widget _primaryButton(
      {required String label, Future<void> Function()? onTap}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: SandikRadius.mdAll,
        boxShadow: [
          BoxShadow(
            color: context.c.amberFill.withValues(alpha: 0.30),
            blurRadius: 20,
            spreadRadius: -4,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SandikAsyncButton(
        onPressed: onTap,
        mesgul: _loading,
        style: FilledButton.styleFrom(
          backgroundColor: context.c.amberFill.withValues(alpha: 0.92),
          foregroundColor: context.c.onAmber,
          disabledBackgroundColor: context.c.amberFill.withValues(alpha: 0.45),
          disabledForegroundColor: context.c.onAmber,
          textStyle: context.t.bodyLarge,
          side: BorderSide(color: context.c.amberFill.withValues(alpha: 0.60)),
          shape: RoundedRectangleBorder(borderRadius: SandikRadius.mdAll),
        ),
        child: Text(
          label,
          style: context.t.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: context.c.onAmber,
          ),
        ),
      ),
    );
  }
}
