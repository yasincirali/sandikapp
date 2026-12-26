import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show
        Colors,
        FilledButton,
        Form,
        FormState,
        GestureDetector,
        GlobalKey,
        Icons,
        Material,
        OutlinedButton,
        RoundedRectangleBorder,
        BorderSide,
        ButtonStyle,
        Size,
        TextFormField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../demo/demo_kabugu.dart' show demoyuAc;
import '../demo/demo_modu.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../services/huni_kaydi.dart';
import '../theme/sandik.dart';
import '../utils/friendly_error.dart';
import 'forgot_password_screen.dart';
import 'otp_verification_screen.dart';
import 'register_screen.dart';
import '../services/hesap_gecisi.dart';
import '../widgets/hesap_secici.dart' show CihazdakiHesaplar;
import '../widgets/sandik_async_button.dart';
import '../widgets/eposta_oneri_satiri.dart';
import '../widgets/social_sign_in_buttons.dart';
import '../l10n/l10n.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _passFocus = FocusNode();
  bool _obscure = true;
  bool _loading = false;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    // Huni (0097): "kayıt ekranına gelen". Oturumsuz kullanıcının ilk
    // gördüğü ekran bu — sosyal kayıt da buradan, form da buradan açılır.
    HuniKaydi.instance.kaydet(HuniAdimi.kayitEkrani);
    _loadSavedEmail();
  }

  /// Oturumu düşmüş saklı hesap: e-postası forma yazılır, şifreye geçilir.
  void _epostayiYaz(String eposta) {
    _emailCtrl.text = eposta;
    _passFocus.requestFocus();
  }

  Future<void> _loadSavedEmail() async {
    final onerilen = HesapGecisi.instance.onerilenEposta;
    if (onerilen != null) {
      HesapGecisi.instance.onerilenEposta = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _epostayiYaz(onerilen);
      });
      return;
    }
    // Hesap eklerken önceki hesabın hatırlanan e-postası forma gelmesin.
    if (HesapGecisi.instance.eklemedenDonulecek.value != null) return;
    final saved = await AuthService.instance.getSavedEmail();
    if (saved != null && mounted) {
      _emailCtrl.text = saved;
      setState(() => _rememberMe = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _passFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final valid = _formKey.currentState!.validate();
    if (!valid) return;
    setState(() => _loading = true);
    final emailForOtp = _emailCtrl.text.trim().toLowerCase();
    try {
      await ref.read(authProvider.notifier).login(
            email: _emailCtrl.text,
            password: _passCtrl.text,
            rememberMe: _rememberMe,
          );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      // Confirm-email açık ve doğrulanmamış kullanıcı → OTP ekranına yönlendir.
      // AuthService.login "EMAIL_NOT_CONFIRMED" sentinel exception atar.
      final msg = e.toString();
      if (msg.contains('EMAIL_NOT_CONFIRMED')) {
        // Yeni bir OTP gönderilsin ki kullanıcı elinde taze kod olsun.
        try {
          await AuthService.instance.resendRegistrationOtp(emailForOtp);
        } catch (_) {
          // Rate-limit vb — sessizce yut, kullanıcı OTP ekranında "yeniden
          // gönder" cooldown'ını görecek.
        }
        if (!mounted) return;
        await pushGuarded(
          context,
          adaptiveRoute<void>(
            settings: const RouteSettings(name: 'otp_verification'),
            builder: (_) => OtpVerificationScreen(email: emailForOtp),
          ),
        );
        return;
      }
      showAppError(context, e);
      return;
    }
    if (!mounted) return;
    final authState = ref.read(authProvider);
    if (authState.hasError) {
      setState(() => _loading = false);
      showAppError(context, authState.error);
      return;
    }
    // UA1 fix: Manuel yönlendirmeyi sildik. AuthGate (`lib/main.dart`)
    // authProvider değişimini dinleyip disclaimer/onboarding/main
    // akışını kendi başına yönetir. Burada elle pushAndRemoveUntil
    // yapmak onboarding kontrolünü atlatıyordu.
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(authProvider);

    return CupertinoPageScaffold(
      backgroundColor: context.c.background,
      // Boş alana dokununca klavye KAPANIR (kullanıcı isteği, 2026-09-23).
      //
      // iOS'ta form dışına dokunmak klavyeyi kapatır ve kullanıcı bunu
      // bekler; burada kapanmıyordu. Klavye açıkken "Giriş yap" düğmesi
      // ekranın altında kalıyor, kullanıcı önce kaydırmak zorunda kalıyordu.
      //
      // `HitTestBehavior.opaque`: ŞART. Varsayılan (`deferToChild`) yalnızca
      // ÇOCUĞUN kapladığı piksellerde dokunuş alır; boş alan tam da
      // çocuğun OLMADIĞI yerdir ve dokunuş düşerdi.
      //
      // `TextFormField`'lar ve düğmeler kendi jestlerini ÖNCE alır (jest
      // arenası en içteki kazananı seçer), yani alana dokunmak klavyeyi
      // kapatmaz — yalnızca BOŞ alan kapatır.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: SandikSpace.md),
              // AutofillGroup ŞART: `autofillHints` tek başına doldurmayı
              // açar ama iOS'un "şifreyi kaydet?" istemini tetiklemez.
              // Grup, alanların tek bir kimlik formu olduğunu sisteme söyler.
              child: AutofillGroup(
                child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: SandikSpace.xxl),

                    // Logo + wordmark
                    Center(
                      child: Column(
                        children: [
                          const SandikLogo(size: 110),
                          const SizedBox(height: 16),
                          Text(
                            context.l10n.appName,
                            style: context.t.displaySmall?.copyWith(
                              color: context.c.gold,
                            ),
                          ),
                          const SizedBox(height: SandikSpace.sm),
                          Text(
                            context.l10n.loginTagline,
                            style: context.t.bodyMedium?.copyWith(color: context.c.text58),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Çoklu hesap (bayrak `coklu_hesap`): cihazdaki hesaplar
                    // ve "hesap eklerken geri dön". Kapalıyken çizilmez.
                    CihazdakiHesaplar(epostaSec: _epostayiYaz),

                    // Sadeleştirme 2 (2026-10-04; bayrak `karsilama_tanitimi`
                    // 2026-10-05'te kalktı): Apple / Google en üstte. E-posta
                    // yolu kod doğrulaması ister; sosyal giriş istemez, ilk
                    // gün için en kısa yol.
                    const SocialSignInButtons(ustte: true),

                    // E-posta
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      // iCloud Keychain / Google şifre yöneticisi bu ipuçlarına
                      // bakar; olmadan otomatik doldurma HİÇ çalışmaz.
                      autofillHints: const [AutofillHints.username],
                      // E-posta'da otomatik düzeltme ve ilk harf büyütme
                      // zararlıdır: "Ali@" → "Ali@" beklenirken sistem
                      // adresi bozabiliyor.
                      autocorrect: false,
                      textCapitalization: TextCapitalization.none,
                      style: context.t.bodyLarge?.copyWith(color: context.c.text90),
                      decoration: context.inputDecoration(
                        '',
                        labelText: context.l10n.email,
                        prefixIcon: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd),
                          child: Icon(Icons.email_outlined, color: context.c.text36, size: 20),
                        ),
                      ),
                      // Kayıt formuyla AYNI kural (servis); eskiden yalnız '@'
                      // aranıyordu, "a@" geçip sunucuda reddediliyordu
                      // (2026-09-29 emülatör testi 2, #11).
                      validator: (v) => (v == null ||
                              !AuthService.eMailGecerliMi(v.trim()))
                          ? context.l10n.emailInvalid
                          : null,
                    ),
                    EPostaOneriSatiri(controller: _emailCtrl),
                    const SizedBox(height: SandikSpace.smd),

                    // Şifre
                    TextFormField(
                      controller: _passCtrl,
                      focusNode: _passFocus,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      autocorrect: false,
                      enableSuggestions: false,
                      onFieldSubmitted: (_) => _loading ? null : _login(),
                      style: context.t.bodyLarge?.copyWith(color: context.c.text90),
                      decoration: context.inputDecoration(
                        '',
                        labelText: context.l10n.password,
                        prefixIcon: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd),
                          child: Icon(Icons.lock_outline_rounded, color: context.c.text36, size: 20),
                        ),
                        suffixIcon: SandikTappable(
                          semanticLabel:
                              _obscure ? context.l10n.passwordShow : context.l10n.passwordHide,
                          onTap: () => setState(() => _obscure = !_obscure),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd),
                            child: Icon(
                              _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              color: context.c.text36,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.length < 6) ? context.l10n.passwordMin6 : null,
                    ),
                    const SizedBox(height: 12),

                    // Beni hatırla
                    Row(
                      children: [
                        CustomAnimatedToggleSwitch<bool>(
                          current: _rememberMe,
                          values: const [false, true],
                          onChanged: (v) {
                            SandikHaptic.selection.perform();
                            setState(() => _rememberMe = v);
                          },
                          // 400ms → 180ms: toggle bir buton geri bildirimidir,
                          // 400ms anahtarı ağır hissettiriyordu.
                          animationDuration: SandikMotion.state,
                          // Sürgü ekranda yer değiştiriyor → move.
                          animationCurve: SandikMotion.move,
                          height: 28,
                          spacing: 4,
                          indicatorSize: const Size(22, double.infinity),
                          wrapperBuilder: (context, global, child) {
                            final t = global.position.clamp(0.0, 1.0);
                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(SandikRadius.lg),
                                color: Color.lerp(
                                  context.c.overlay,
                                  context.c.amberFill.withValues(alpha: 0.88),
                                  t,
                                ),
                                border: Border.all(
                                  color: Color.lerp(
                                    context.c.overlay,
                                    context.c.amberText,
                                    t,
                                  )!,
                                  width: 1.2,
                                ),
                                boxShadow: t > 0.05
                                    ? [
                                        BoxShadow(
                                          color: context.c.amberFill.withValues(alpha: t * 0.4),
                                          blurRadius: 10,
                                          spreadRadius: -2,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: child,
                            );
                          },
                          foregroundIndicatorBuilder: (context, global) {
                            final t = global.position.clamp(0.0, 1.0);
                            return Container(
                              margin: const EdgeInsets.all(SandikSpace.xs),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color.lerp(
                                  context.c.text58,
                                  context.c.onAmber,
                                  t,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: context.c.golge.withValues(alpha: 0.28),
                                    blurRadius: 5,
                                    offset: const Offset(0, 1.5),
                                  ),
                                ],
                              ),
                            );
                          },
                          iconBuilder: (context, local, global) => const SizedBox.shrink(),
                        ),
                        const SizedBox(width: SandikSpace.smd),
                        Text(
                          context.l10n.rememberMe,
                          style: context.t.titleMedium?.copyWith(
                            color: context.c.text58,
                          ),
                        ),
                        const Spacer(),
                        SandikTappable(
                          soluk: true,
                          haptic: SandikHaptic.none,
                          onTap: () => pushGuarded(
                            context,
                            adaptiveRoute<void>(
                              settings: const RouteSettings(name: 'forgot_password'),
                              builder: (_) => ForgotPasswordScreen(
                                initialEmail: _emailCtrl.text.trim().isEmpty
                                    ? null
                                    : _emailCtrl.text.trim(),
                              ),
                            ),
                          ),
                          child: Text(
                            context.l10n.forgotPassword,
                            style: context.t.bodyMedium?.copyWith(
                              color: context.c.amberText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SandikSpace.md),

                    // Giriş butonu — amber glass.
                    //
                    // Tek yükleniyor davranışı (2026-10-08): düğme
                    // [SandikAsyncButton]; cam görünüm `style` + dış gölge
                    // ile birebir korunur (meşgul/pasif = 0.45 dolgu, eski
                    // `_loading` rengiyle aynı). Eski not: CupertinoButton
                    // iOS release'te jest yarışını kaydırmaya kaptırıyordu;
                    // FilledButton düz dokunma tanıyıcısı kullanır, sorun yok.
                    //
                    // `_loading` KALIR: klavyedeki "Bitti" de girişi
                    // tetikler (düğmeden geçmez); `mesgul:` ile o yolda da
                    // aynı gösterge bileşenden çizilir.
                    _AmberCamGolge(
                      child: SandikAsyncButton(
                        onPressed: _login,
                        mesgul: _loading,
                        style: _amberCamStili(context),
                        child: Text(
                          context.l10n.signIn,
                          style: context.t.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: context.c.onAmber,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: SandikSpace.smd),

                    // Apple / Google formun ÜSTÜNDE (yukarıda); 2026-10-05'e
                    // kadar bayrak kapalıyken burada, "Kayıt ol"un üstündeydi.

                    // Kayıt ol
                    CupertinoButton(
                      onPressed: () => pushGuarded(
                        context,
                        adaptiveRoute<void>(settings: const RouteSettings(name: 'register'), builder: (_) => const RegisterScreen()),
                      ),
                      child: Text(
                        context.l10n.noAccountRegister,
                        style: context.t.bodyLarge?.copyWith(color: context.c.amberText),
                      ),
                    ),
                    // Örnek portföyle dene (F1) — hesap açmadan önce değeri
                    // görmek için. İkincil: kayıt bağlantısının altında,
                    // sönük renkte; birincil yol hâlâ giriş/kayıt. Bayrak
                    // `demo_mode_enabled` kapalıyken hiç çizilmez.
                    //
                    // Sadeleştirme (2026-10-04; bayrak `karsilama_tanitimi`
                    // 2026-10-05'te kalktı): demo hesap açmadan değeri
                    // görmenin tek yolu; sönük metin bağlantısı yerine
                    // çerçeveli tam genişlik düğme.
                    if (DemoModu.girisDugmesiAcik())
                      Padding(
                        padding: const EdgeInsets.only(top: SandikSpace.xs),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.c.amberText,
                            side: BorderSide(color: context.c.hairline),
                            minimumSize: const Size.fromHeight(SandikTouch.anaDugme),
                            shape: RoundedRectangleBorder(
                                borderRadius: SandikRadius.mdAll),
                          ),
                          onPressed: () => demoyuAc(context),
                          child: Text(
                            context.l10n.welcomeTryDemo,
                            style: context.t.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: context.c.amberText),
                          ),
                        ),
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}

/// Giriş/kayıt "amber cam" düğmesinin görünümü — eski `Container`
/// süslemesinin `ButtonStyle` karşılığı (dolgu 0.92, pasif/meşgul 0.45,
/// 0.60 kenar). Gölge `ButtonStyle`'da yok; [_AmberCamGolge] çizer.
ButtonStyle _amberCamStili(BuildContext context) => FilledButton.styleFrom(
      backgroundColor: context.c.amberFill.withValues(alpha: 0.92),
      foregroundColor: context.c.onAmber,
      disabledBackgroundColor: context.c.amberFill.withValues(alpha: 0.45),
      disabledForegroundColor: context.c.onAmber,
      textStyle: context.t.bodyLarge,
      side: BorderSide(color: context.c.amberFill.withValues(alpha: 0.60)),
      shape: RoundedRectangleBorder(borderRadius: SandikRadius.mdAll),
    );

/// Eski `Container`'ın `BoxShadow`'u, düğmenin ARKASINDA aynen.
class _AmberCamGolge extends StatelessWidget {
  const _AmberCamGolge({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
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
        child: child,
      );
}
