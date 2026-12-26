import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback, SystemUiOverlayStyle;
import 'package:flutter_svg/flutter_svg.dart';

import '../demo/demo_modu.dart';
import '../l10n/l10n.dart';
import '../widgets/sandik_async_button.dart' show SandikAsyncTap;
import 'yukleme_isareti.dart';

/// Uygulamanın TEK alt sayfa (bottom sheet) açıcısı.
///
/// Neden (tasarım dili, 2026-10-08 hareket denetimi): 38 alt sayfa çıplak
/// `showModalBottomSheet` ile açılıyordu; Flutter'ın varsayılanı (250 ms,
/// `legacyDecelerate`) markanın sheet eğrisini ([SandikMotion.cekmece])
/// hiç kullanmıyor, "Hareketi azalt" açıkken de kayarak geliyordu.
/// Diyaloglar ve tam ekran modal zaten marka hareketindeydi; sheet tek
/// istisnaydı. Parametreler `showModalBottomSheet` ile birebir (yalnız
/// kullanılanlar) — çağıran tarafta davranış değişmez, yalnız hareket.
///
/// Giriş [SandikMotion.surface] + [SandikMotion.cekmece] (çok hızlı başlar,
/// yumuşak oturur), çıkış [SandikMotion.state] + [SandikMotion.exit]
/// (ters yuva). Hareketi azalt → animasyonsuz.
///
/// [useSafeArea] verilmezse [isScrollControlled] ile aynıdır (klavye
/// denetimi, 2026-10-08): yükseklik sınırı kalkan sayfa, klavye açılıp
/// içerik yukarı itilince durum çubuğunun / Dynamic Island'ın ALTINA
/// giriyordu (sembol arama, BES fon seçici, mevduat yenileme). Kısa
/// sayfada SafeArea'nın üst payı hiçbir şey değiştirmez; yalnız tepeye
/// dayanan sayfa durum çubuğunun altında durur. Bilerek tam ekrana
/// uzanacak sayfa `useSafeArea: false` verir.
///
/// **Kabuk standardı (sheet standardı, 2026-11-06; Ar-Ge 2026-11-05 #1 ve
/// 2026-11-06 #2).** 77 sheet beş farklı zeminde (surface2/surface1/
/// colorScheme.surface/background/şeffaf) açılıyordu, tutamaç yalnız 41'inde
/// vardı, başlık iki boyda yazılıyordu: kullanıcı aynı uygulamada farklı
/// aileden alt sayfalar görüyordu. Artık kabuk tek yerden gelir:
/// - **Zemin** varsayılanı `surface2`. Çağıran `backgroundColor:` yalnız
///   bilinçli bir sahne için verir (şeffaf = kendi şeklini çizen sayfa);
///   `sheet_standardi_test` bu sayının yalnız azalmasına izin verir.
/// - **Tutamaç** kabuğun içinde, varsayılan açık (HIG denetimi 2026-10-10:
///   sayfa aşağı kaydırarak kapandığını göstersin; eskiden her sayfa bunu
///   kendi yorumuyla elle yazıyordu). Şeffaf zeminde varsayılan
///   kapalıdır: o sayfalar tutamacı kendi şekillerinin içinde çizer, kabuk
///   çizse şeklin üstünde boşlukta asılı kalırdı. Kabuk tutamaç çizerken
///   içerikte kalmış bir [SandikTutamac] hiçbir şey çizmez (çift tutamaç
///   olamaz).
/// - **Başlık** [baslik] verilirse tek stilde ([SandikSheetBasligi]), altında
///   en fazla bir satır [altMetin]. Başlığı duruma göre değişen sayfa
///   (seçilen varlığın adı) aynı bileşeni kendi içinde kullanır.
/// - **Klavye** payı kabukta (`isScrollControlled` sayfada): içerik `viewInsets.bottom` kadar yukarı itilir
///   ve alttaki ağaçtan klavye payı silinir. Böylece birincil düğme klavyenin
///   üstünde kalır; payı kendisi ekleyen eski sayfalar (builder `ctx`'i dahil,
///   [Builder] kabuğun altında kurulur) sıfır okur, çift pay oluşmaz.
/// - İçerik yatay payı [SandikSpace.screenH]; kabuk başlığı da bununla hizalı.
/// - Material'ın `showDragHandle`'ı parametre olarak yok: 48 pt'lik kendi
///   alanını çiziyor, kabuk tutamacıyla çift tutamaç olurdu (beş sayfa
///   kullanıyordu, kabuğa taşındı).
Future<T?> showSandikSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? baslik,
  String? altMetin,
  bool? tutamac,
  Color? backgroundColor,
  ShapeBorder? shape,
  bool isScrollControlled = false,
  bool? useSafeArea,
  bool isDismissible = true,
  bool enableDrag = true,
  BoxConstraints? constraints,
  bool seritSayfada = false,
}) {
  final azalt = MediaQuery.disableAnimationsOf(context);
  final zemin = backgroundColor ?? context.c.surface2;
  final tutamacli = tutamac ?? zemin.a > 0;
  return showModalBottomSheet<T>(
    context: context,
    builder: (_) => _SandikSheetKabugu(
      baslik: baslik,
      altMetin: altMetin,
      tutamac: tutamacli,
      klavyePayi: isScrollControlled,
      seritSayfada: seritSayfada,
      builder: builder,
    ),
    backgroundColor: zemin,
    shape: shape,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea ?? isScrollControlled,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    constraints: constraints,
    sheetAnimationStyle: azalt
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: SandikMotion.surface,
            reverseDuration: SandikMotion.state,
            curve: SandikMotion.cekmece,
            reverseCurve: SandikMotion.exit,
          ),
  );
}

/// [showSandikSheet]'in kabuğu: tutamaç, başlık ve klavye payı.
class _SandikSheetKabugu extends StatelessWidget {
  const _SandikSheetKabugu({
    required this.baslik,
    required this.altMetin,
    required this.tutamac,
    required this.klavyePayi,
    required this.seritSayfada,
    required this.builder,
  });

  final String? baslik;
  final String? altMetin;
  final bool tutamac;

  /// Yalnız `isScrollControlled` sayfada: yüksekliği 9/16 ile sınırlı sayfa
  /// klavye payını taşıyamaz (içerik taşar). Klavyeli her sayfa zaten
  /// kaydırma denetimli açılıyor; sınırlı sayfada davranış eskisi.
  final bool klavyePayi;

  /// Sayfa açıkken sonucu gösterilen şerit (ör. Premium sayfasında "geri
  /// yüklendi") sayfanın kendi messenger'ına yazılsın mı. Varsayılan kapalı:
  /// çoğu sayfa şeridi kapandıktan sonra ya da kapanırken verir ("Kaydedildi",
  /// "Geri al"); sayfa messenger'ı sayfayla birlikte yok olur ve şerit
  /// kaybolurdu, eylem de dokunulamazdı.
  final bool seritSayfada;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final klavye = klavyePayi ? MediaQuery.viewInsetsOf(context).bottom : 0.0;
    Widget icerik = klavyePayi
        ? MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: Builder(builder: builder),
          )
        : Builder(builder: builder);
    final baslik = this.baslik;
    if (tutamac || baslik != null) {
      if (tutamac) icerik = _KabukTutamaciVar(child: icerik);
      icerik = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tutamac)
            const Padding(
              padding: EdgeInsets.only(top: SandikSpace.smd),
              child: Center(child: SandikTutamac._kabuk()),
            ),
          if (baslik != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                SandikSpace.screenH(context),
                SandikSpace.md,
                SandikSpace.screenH(context),
                0,
              ),
              child: SandikSheetBasligi(baslik, altMetin: altMetin),
            ),
          Flexible(child: icerik),
        ],
      );
    }
    // [seritSayfada] iken sayfa kendi `ScaffoldMessenger`'ını taşır (Ar-Ge 21 Kas tur 6 #5):
    // `sandikSnack` en yakın messenger'a yazar; kök Scaffold'a yazan şerit
    // modal rotanın ve karartmanın ALTINDA çiziliyordu ("geri yüklendi"
    // sonucu görünmüyordu). Scaffold gövdesiz ve şeffaf, `Stack`'te içeriğin
    // üstüne biner: sayfa yüksekliğini içerik belirler (Scaffold doldurup
    // 9/16'ya uzatmaz). `IgnorePointer`: Scaffold'un Material'ı dokunuşu
    // yutar; şeridin kendi eylemi (Geri al) sayfada dokunulamaz, süre dolunca
    // kapanır.
    if (seritSayfada) {
      icerik = ScaffoldMessenger(
        child: Stack(
          children: [
            icerik,
            const Positioned.fill(
              child: IgnorePointer(
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  resizeToAvoidBottomInset: false,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(padding: EdgeInsets.only(bottom: klavye), child: icerik);
  }
}

/// Kabuk tutamaç çizdiğinde içeriğe "tutamaç zaten var" der.
class _KabukTutamaciVar extends InheritedWidget {
  const _KabukTutamaciVar({required super.child});

  @override
  bool updateShouldNotify(_KabukTutamaciVar oldWidget) => false;
}

/// Alt sayfa başlığı — sheet'lerin TEK başlık stili.
///
/// Neden (sheet standardı 2026-11-06): başlık iki boyda (`headlineSmall`
/// w700 / `titleLarge`) ve her sayfanın kendi `_baslik` metodunda yazılıyordu.
/// Cümle düzeni, ağırlık w600 (yasin 5 Kas 2026 tavanı). [altMetin] en fazla
/// bir satır: açıklama uzarsa yeri Sık sorulanlar'dır, başlığın altı değil.
/// Başlık semantikte `header`; ekran okuyucu sayfaya girince önce bunu okur.
class SandikSheetBasligi extends StatelessWidget {
  const SandikSheetBasligi(this.baslik, {super.key, this.altMetin});

  final String baslik;
  final String? altMetin;

  @override
  Widget build(BuildContext context) {
    final alt = altMetin;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            baslik,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.t.titleLarge?.copyWith(
              color: context.c.text90,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (alt != null) ...[
          const SizedBox(height: SandikSpace.xs),
          Text(
            alt,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.t.bodyMedium?.copyWith(color: context.c.text58),
          ),
        ],
      ],
    );
  }
}

/// Platforma uygun sayfa geçişi.
///
/// iOS'ta [CupertinoPageRoute] döner: sağdan-sola kayma animasyonu ve
/// kenardan içeri swipe-to-go-back jesti (HIG'in beklediği davranış).
/// Android'de [MaterialPageRoute]: Flutter 3.44'te platformun kendi geçişi
/// (tahmine dayalı geri + yatay sönüm-kayma). Eski yorum "alttan-yukarı"
/// diyordu; o geçiş (FadeUpwards) Flutter'dan çoktan kalktı.
///
/// `fullscreenDialog: true` (FAB → Varlık Ekle, paywall…) Android'de de
/// ALTTAN gelir ([_AlttanModalRoute]): Material rotası bu bayrakla yalnızca
/// alttaki sayfayı durduruyor, yeni sayfa yine yandan geliyordu — "kapat"
/// düğmeli bir modal ileri gezinti gibi görünüyordu (animasyon denetimi
/// 2026-10-01).
///
/// `MaterialPageRoute(builder: ...)` yerine bunu kullan:
/// ```dart
/// Navigator.push(context, adaptiveRoute(builder: (_) => const FooScreen()));
/// ```
/// Uygulama genelinde TEK tarih seçici.
///
/// `showDatePicker`'ı doğrudan çağırma — her çağrı kendi temasını kurunca
/// ekranlar arasında farklı görünüyordu (biri açık Material teması, biri
/// `ColorScheme.dark`, biri hiç tema vermiyordu). Buradaki tek tanım marka
/// renklerini ve Türkçe etiketleri her yerde aynı yapar.
///
/// [lastDate] varsayılanı bugündür: işlem/ödeme tarihleri geçmişe aittir.
/// Gelecek tarih gereken yerler (mevduat vadesi) kendi değerini verir.
///
/// Düğme ve başlık metinleri arayüz dilinden gelir: önceden sabit
/// 'İptal' / 'Seç' / 'Tarih seç' yazıyordu ve İngilizce modda seçici
/// Türkçe kalıyordu (2026-09-29 emülatör testi #27).
Future<DateTime?> pickSandikDate(
  BuildContext context, {
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  String? helpText,
}) {
  final l10n = context.l10n;
  final last = lastDate ?? DateTime.now();
  // initialDate aralık dışındaysa Flutter assert atar — güvenli tarafa çek.
  var initial = initialDate;
  final first = firstDate ?? DateTime(2000);
  if (initial.isBefore(first)) initial = first;
  if (initial.isAfter(last)) initial = last;

  return showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: first,
    lastDate: last,
    helpText: helpText ?? l10n.datePickerHelp,
    cancelText: l10n.cancel,
    confirmText: l10n.datePickerConfirm,
    builder: (ctx, child) {
      // Palet AKTİF TEMADAN okunur. Eskiden burada sabit `ColorScheme.dark`
      // vardı: light modda uygulama aydınlıkken tarih seçici koyu açılıyor,
      // her tarih girişinde tema kırılıyordu. `copyWith` yalnızca marka
      // renklerini bindiriyor; parlaklık (brightness) temadan gelir, böylece
      // takvimin kendi iç kontrastları (bugünün halkası, devre dışı günler)
      // doğru tarafta kalır.
      final p = ctx.c;
      final base = Theme.of(ctx);
      return Theme(
        data: base.copyWith(
          colorScheme: base.colorScheme.copyWith(
            primary: p.amberFill,
            onPrimary: p.onAmber,
            surface: p.surface2,
            onSurface: p.text90,
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: p.surface2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SandikRadius.md),
            ),
          ),
        ),
        child: child!,
      );
    },
  );
}

PageRoute<T> adaptiveRoute<T>({
  required WidgetBuilder builder,
  RouteSettings? settings,
  bool fullscreenDialog = false,
}) {
  // Platform.isIOS yalnızca mobilde güvenli; web'de bu dosya kullanılmıyor.
  if (Platform.isIOS) {
    return CupertinoPageRoute<T>(
      builder: builder,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }
  if (fullscreenDialog) {
    return _AlttanModalRoute<T>(builder: builder, settings: settings);
  }
  return MaterialPageRoute<T>(
    builder: builder,
    settings: settings,
  );
}

/// Android tam ekran modalı: alttan çekmece gibi gelir, aşağı iner.
///
/// iOS'un modal sunumuyla aynı mekân dili — "bu sayfa ileri bir adım değil,
/// üstüne açılan bir iş; bitince aşağı iner". Süre [SandikMotion.modal],
/// eğri [SandikMotion.cekmece]; kapanışta çekmece eğrisinin tersi (ilk anda
/// hızla iner). Hareketi azalt açıkken yalnız solma.
class _AlttanModalRoute<T> extends MaterialPageRoute<T> {
  _AlttanModalRoute({required super.builder, super.settings})
      : super(fullscreenDialog: true);

  @override
  Duration get transitionDuration => SandikMotion.modal;

  @override
  Duration get reverseTransitionDuration => SandikMotion.modal;

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    final egri = CurvedAnimation(
      parent: animation,
      curve: SandikMotion.cekmece,
      reverseCurve: SandikMotion.cekmece.flipped,
    );
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
          .animate(egri),
      child: child,
    );
  }
}

/// Aynı sayfanın çift açılmasını engelleyen güvenli push.
///
/// Sorun: hızlı iki dokunuş iki route iter; kullanıcı geri dönerken aynı
/// ekranı iki kez kapatmak zorunda kalır. `Navigator.push` bunu kendisi
/// engellemez — geçiş animasyonu sürerken buton hâlâ dokunulabilirdir.
///
/// Çözüm: son push'un zaman damgası tutulur; [window] içinde gelen ikinci
/// çağrı yok sayılır ve `null` döner. Pencere, geçiş animasyonundan
/// (~300ms) biraz uzun tutulmuştur.
///
/// İş mantığını değiştirmez: ilk push aynen çalışır, dönüş değeri aynen
/// iletilir. Yalnızca yinelenen ikinci çağrı düşer.
///
/// Pencere 350 → 500 ms (animasyon denetimi 2026-10-01): gerçek geçişler
/// iOS'ta 500 ms (`CupertinoPageRoute`), Android'de ~450 ms; 350 ms'lik
/// pencere geçişin son yarısındaki ikinci dokunuşu kaçırıyordu.
DateTime? _lastPushAt;

/// Testler arası sızıntıyı keser: pencere gerçek saatle ölçülür, ardışık iki
/// widget testi 500 ms içinde koşunca ikinci testin push'u sessizce düşüyordu
/// (CI'da kapanis_rapor_kilit_test, 23 Kas).
@visibleForTesting
void pushGuardSifirla() => _lastPushAt = null;

Future<T?> pushGuarded<T>(
  BuildContext context,
  Route<T> route, {
  Duration window = const Duration(milliseconds: 500),
}) {
  final now = DateTime.now();
  final last = _lastPushAt;
  if (last != null && now.difference(last) < window) {
    return Future<T?>.value(null);
  }
  _lastPushAt = now;
  return Navigator.of(context).push<T>(route);
}

/// Ekranı KENDİ rotasıyla kapatır; [sonuc] çağırana yine gider.
///
/// Neden düz `Navigator.pop` değil (UI/UX turu 20, 2026-11-26 #2): pop EN
/// ÜSTTEKİ rotayı kapatır. Varlık sınırında Premium alan kullanıcı "Premium
/// açıldı" sayfasından bir hedef (ör. Aylık rapor) seçince hedef açılır;
/// aynı anda form kaydı arka planda yeniden dener ve bitince pop yeni açılan
/// hedefi kapatıyordu, kullanıcı boş forma dönüyordu. Rota üstteyse bugünkü
/// pop (geçiş animasyonuyla); değilse `removeRoute` yalnız bu rotayı
/// animasyonsuz söker, üstteki ekran yerinde kalır. Rota zaten söküldüyse
/// (iki kapanış yarışı) bir şey yapmaz.
void kendiRotasiniKapat(BuildContext context, [Object? sonuc]) {
  final rota = ModalRoute.of(context);
  if (rota == null || rota.isCurrent) {
    Navigator.of(context).pop(sonuc);
  } else if (rota.isActive) {
    Navigator.of(context).removeRoute(rota, sonuc);
  }
}

/// Köşe yarıçapı ölçeği — üç kademe.
///
/// Denetim öncesi projede 17 farklı radius değeri vardı (2,4,5,6,7,8,9,10,
/// 12,14,16,18,20,22,24,28); aynı ekranda dört farklı yuvarlaklık yan yana
/// gelebiliyordu. Göz bunu "özensiz" okur ama sebebini adlandıramaz.
///
/// Kademeler bir hiyerarşi taşır — büyüdükçe eleman "daha üstte" durur:
/// - [sm] rozet, çip, küçük ikon kutusu
/// - [md] liste satırı, input, ikincil kart
/// - [lg] hero kart, bottom sheet, modal
/// Marka yazı tipi — pubspec `fonts:` altında gömülü DM Sans (6 ağırlık).
///
/// 2026-09-14: `google_fonts` kaldırıldı. Paket hiçbir şey indirmiyordu
/// (`allowRuntimeFetching = false`), yalnızca `fontFamily: 'DM Sans'`
/// yazmanın uzun yoluydu ve "aile adı paketin ürettiğiyle birebir aynı
/// olmalı" diye kırılgan bir bağ taşıyordu. Şimdi aile adı tek yerde.
const String kSandikFontFamily = 'DM Sans';

/// `sandikFont(...)`'ın yerine geçen üretici — aynı adlı
/// parametreler, tek fark: aile adı sabit. Yeni kodda tercih
/// `context.t.*`; bu yalnızca tema dışı özel stiller için.
TextStyle sandikFont({
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
  double? letterSpacing,
  double? height,
  TextDecoration? decoration,
  Color? decorationColor,
  Color? backgroundColor,
  FontStyle? fontStyle,
}) =>
    TextStyle(
      fontFamily: kSandikFontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      decoration: decoration,
      decorationColor: decorationColor,
      backgroundColor: backgroundColor,
      fontStyle: fontStyle,
    );

/// Dokunma hedefi ölçeği.
///
/// HIG (Controls) ve Material erişilebilirlik kılavuzu: dokunulabilir her
/// öğe en az 44×44pt. Boşluk ölçeğine ait bir sayı DEĞİL — platform
/// sabiti; bu yüzden [SandikSpace] içinden seçilmez. `CupertinoButton`'da
/// `minimumSize: Size.zero` yazmak bu sınırı iptal eder; onun yerine
/// [SandikTouch.minSize] kullanılır (`touch_target_size_test` kilitler).
abstract final class SandikTouch {
  static const double min = 44;
  static const Size minSize = Size(min, min);

  /// Tam genişlik ana eylem düğmesinin EN AZ boyu (şartname 2026-12-26).
  /// Eskiden 44/46/48/52/54/56 altı ayrı boy vardı. Yazı büyüyünce düğme
  /// de büyür; bu sayı sabit yükseklik olarak yazılmaz.
  static const double anaDugme = 52;
}

abstract final class SandikRadius {
  // Şartname 2026-12-26: köşe öğenin TÜRÜNE bağlıdır. Eskiden 8/14/20.
  /// Etiket, küçük kutu.
  static const double sm = 8;

  /// Düğme, giriş alanı, satır kutusu.
  static const double md = 12;

  /// Kart, diyalog.
  static const double lg = 16;

  /// Alttan açılan sayfa.
  static const double sayfa = 24;

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);

  /// Bottom sheet üst köşeleri.
  static const BorderRadius sheetTop =
      BorderRadius.vertical(top: Radius.circular(sayfa));
}

/// Boşluk ölçeği — TEK ölçek, yedi basamak: 4 · 8 · 12 · 16 · 24 · 32 · 48.
///
/// Tasarım şartnamesi (yasin 2026-12-26: "farklı aralık ölçeklerini bir
/// arada kullanmayın"). Yedisi de Material, Fluent, Carbon ve Atlassian'ın
/// ölçeklerinde ortak; HIG sabit ölçek vermez.
///
/// Geçmiş: 2026-08-10'da ölçek koda uydurulmuş, 2 pt adımla on iki basamağa
/// çıkmıştı (6, 10, 14, 20 dahil). Aynı iş bir ekranda 10, ötekinde 12,
/// üçüncüsünde 14 boşlukla duruyordu. 2026-12-26'da ara basamaklar kalktı:
/// 2→4, 6→8, 10→12 (öğe ARASI büyür), 14→12, 20→16 (kart İÇİ daralır);
/// ekranın toplam boyu yaklaşık aynı kaldı.
///
/// | değer | iş |
/// |---|---|
/// | 4 | simge ile yazısı, ad ile alt satırı |
/// | 8 | aynı grubun satırları |
/// | 12 | komşu düğmeler, küçük kartın içi |
/// | 16 | ekran kenarı, kartın içi, kartlar arası |
/// | 24 / 32 | bölümler arası |
/// | 48 | boş ekran ve karşılama |
///
/// Boşluk OLMAYAN ölçüler (nokta çapı, ikon boyu, çizgi kalınlığı)
/// [SandikOlcu]'dadır. Yeni kod ölçeğin dışına çıkmaz
/// (`spacing_scale_test`: ölçek dışı sayı 0).
abstract final class SandikSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double smd = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Ekran kenar boşluğu — TEK değer, her ekranda aynı: 16.
  ///
  /// Geçmiş: 2026-09-15'te 24/16 → 12 inmişti ("yan dolgu tüm uygulama
  /// genelinde düşürülmeli, her ekranda aynı olmalı"). 2026-12-26 tasarım
  /// şartnamesiyle 16 oldu (yasin "Sandık'tan başla"; HIG hizalama,
  /// Atlassian mobil kenar): üst çubuk başlığı Material'ın 16'sında
  /// başlıyordu, içerik 12'de; her sayfada 4 pt kaymış duruyordu. Başlık
  /// ile içerik artık aynı çizgide.
  ///
  /// "Her ekranda aynı" kuralı sürer: değer genişliğe göre dallanmaz,
  /// ekranlara sabit sayı yazılmaz. Tablette içerik `SandikIcerikSutunu`
  /// ile ortalanır. `context` parametresi API kararlılığı için duruyor.
  static double screenH(BuildContext context) => md;
}

/// Küçük parça ölçüleri — boşluk DEĞİL: çizilen şeyin kendi boyu.
///
/// Eskiden `SandikSpace.lgs` hem kart içi hem ikon boyu için yazılıyordu;
/// boşluk ölçeği değişince ikonlar da küçülürdü. Ayrı durmaları bu yüzden.
abstract final class SandikOlcu {
  /// Kalın çizgi / ince çubuk köşesi.
  static const double cizgi = 2;

  /// Sayfa ve durum noktası, ince ilerleme çubuğu.
  static const double nokta = 6;

  /// Renk karesi, seri noktası.
  static const double rozet = 10;

  /// Metin satırına eşlik eden küçük ikon.
  static const double ikonKucuk = 14;

  /// Satır ve kart ikonu.
  static const double ikon = 20;
}

/// Marka hareket dili — süre ve eğri birlikte seçilir, ayrı ayrı değil.
///
/// Neden gerekli: Flutter'da `AnimatedContainer.curve` varsayılanı
/// [Curves.linear]'dır. Doğrusal hareket fiziksel dünyada yoktur; göz bunu
/// "özensiz" okur ama sebebini adlandıramaz. Denetim öncesi projedeki 18
/// `AnimatedContainer`'ın 16'sı eğri vermiyordu — süreler doğru seçilmişti,
/// eksik olan yalnızca eğriydi.
///
/// `duration:` yazdığın her yerde [enter] veya [move] ile eşleştir:
/// ```dart
/// AnimatedContainer(
///   duration: SandikMotion.state,
///   curve: SandikMotion.enter,
///   ...
/// )
/// ```
abstract final class SandikMotion {
  /// Basma geri bildirimi (110ms) — [SandikTappable] kullanır.
  static const Duration press = Duration(milliseconds: 110);

  /// Durum geçişi: çip, sekme, seçim (180ms). En sık kullanılan.
  static const Duration state = Duration(milliseconds: 180);

  /// Giren/çıkan yüzey: sheet, dialog, ekran geçişi (240ms).
  static const Duration surface = Duration(milliseconds: 240);

  /// Giren, çıkan veya durum değiştiren her şey.
  ///
  /// `ease-out` hızlı başlar: kullanıcının en dikkatli baktığı ilk anda
  /// hareket zaten olmuştur. `ease-in` asla kullanılmaz — yavaş başlayıp
  /// tam o anı geciktirir ve arayüzü ağır hissettirir.
  static const Curve enter = Curves.easeOutCubic;

  /// Ekranda yer değiştiren / biçim değiştiren eleman.
  static const Curve move = Curves.easeInOutCubic;

  /// Tam ekran modal (alttan gelen sayfa) süresi. [surface] (240) bir
  /// sheet için yeterli ama ekranın tamamını kat eden hareket için kısa
  /// kalıyor; iOS modal sunumu ~350 ms'ye yakın.
  static const Duration modal = Duration(milliseconds: 320);

  /// Çekmece eğrisi — iOS sheet/modal hissi: çok hızlı başlar, uzun ve
  /// yumuşak oturur (denetim kılavuzu `cubic-bezier(0.32, 0.72, 0, 1)`).
  static const Curve cekmece = Cubic(0.32, 0.72, 0, 1);

  /// TERSTEN oynatılan eğri yuvası: `reverseCurve`, `switchOutCurve`.
  ///
  /// Flutter bu yuvalardaki eğriyi zaman 1→0 akarken okur. Oraya [enter]
  /// (easeOutCubic) koymak çıkışı ease-in yapar: çıkan öğe yarı sürede hâlâ
  /// %87 görünür, son karelerde birden kaybolur — kapanış ağır hissettirir.
  /// Altı `AnimatedSwitcher` ve bütün marka diyalogları tam da bunu
  /// yapıyordu; yorumları "çıkan katman da ease-out" diyordu (animasyon
  /// denetimi 2026-10-01).
  ///
  /// `enter.flipped` (= easeInCubic) tersten oynayınca ease-out olur: çıkış
  /// ilk anda hızla başlar. Adı "ease-in kullan" demek DEĞİLDİR — yalnızca
  /// ters yuvaya girer; ileri yönde asla kullanılmaz.
  /// `const` olsun diye açık yazıldı: easeOutCubic `Cubic(0.215, 0.61,
  /// 0.355, 1)`, ters çevrilmişi `Cubic(1-c, 1-d, 1-a, 1-b)`
  /// (`animasyon_denetimi_test` `enter.flipped` ile eşitliğini doğrular).
  static const Curve exit = Cubic(0.645, 0.0, 0.785, 0.39);

  /// Akış: gözün izlemesi istenen biçim değişimi — kıyas çubukları, akan
  /// şerit dilimleri, sayan rakamlar, kayan imleç (560ms). Zirve ekranı
  /// kararı (2026-09-29, "daha göz alıcı ve akışkan"): [surface] süresi
  /// dilimin nereden nereye aktığını okumaya yetmiyordu.
  static const Duration flow = Duration(milliseconds: 560);

  /// İskelet nabzının TAM döngüsü (soluk → parlak → soluk). Bir geçiş değil,
  /// "bekliyorum" ritmi: yavaş ve dikkat çekmeyen. Tüm bloklar aynı saate
  /// göre aynı fazda atar (`SandikSkeleton`, 2026-10-20).
  static const Duration nabiz = Duration(milliseconds: 2200);

  /// Hafif taşarak yerine oturan varış — seçim imleci ve seçilen işaret.
  /// Yalnız küçük, tek bir öğede; listelerde ve metinde kullanılmaz.
  static const Curve spring = Curves.easeOutBack;

  /// Uzun, yumuşak süzülme — genişlik ve konum akışı ([flow] ile).
  static const Curve glide = Curves.easeOutQuart;

  /// Esneyerek oturan ölçü — bir kuvvetin dengesini gösteren gösterge
  /// (Yarış düello arenasının halat ayrımı, 2026-10-04). [spring]'den
  /// belirgin daha canlı: hedefi birkaç kez sönerek aşar. Prototipteki
  /// `easeOutElastic` ile birebir (periyot 0,3). Yalnız tek bir göstergede
  /// ve [flow]'un katlarıyla; metinde, listede, yüzeyde kullanılmaz.
  static const Curve elastik = ElasticOutCurve(0.3);

  // ── Jest sonrası fizik ────────────────────────────────────────────────────
  //
  // Parmak bırakıldığında sabit süreli bir eğri, parmağın HIZINI atar: kart
  // %90 yol almışken de 240 ms'de biter, bırakma anında hız sıçrar.
  // Yay simülasyonu bırakma hızıyla başlar ve hedefe doğal yavaşlar —
  // hareket kesintisiz devam eder (Apple "fluid interfaces"; animasyon
  // denetimi 2026-10-01). `controller.animateWith(SpringSimulation(yay,
  // bas, son, hiz))` ile kullanılır; hareketi azalt açıkken doğrudan
  // hedefe atlanır.

  /// Yerine oturma — sekme/kart geçişini tamamlama. Taşma YOK (bounce 0):
  /// hedef bir kenarsa (komşu kart pencereye oturuyor) aşmak boşluk gösterir.
  static final SpringDescription yayOtur =
      SpringDescription.withDurationAndBounce(
          duration: const Duration(milliseconds: 380));

  /// Geri yaylanma — iptal edilen sürükleme, bırakılan tutamaç. Çok hafif
  /// taşma (bounce 0,12): "vazgeçtin, yerine döndü" hissi; oyuncak değil.
  static final SpringDescription yayGeri =
      SpringDescription.withDurationAndBounce(
          duration: const Duration(milliseconds: 420), bounce: 0.12);

  // ── Erişilebilirlik ───────────────────────────────────────────────────────

  /// "Hareketi azalt" sistem ayarı açıkken [Duration.zero], değilse [d].
  ///
  /// iOS HIG (Accessibility → Motion) bunu **High severity** sayar: hareket
  /// duyarlılığı olan kullanıcıda animasyon baş dönmesi ve mide bulantısı
  /// tetikleyebilir. Ayar açıkken animasyonu *kaldırmıyoruz* — süreyi sıfıra
  /// çekiyoruz. Sonuç aynı: son kare anında görünür, ama widget ağacı ve
  /// `onEnd` geri çağrıları değişmediği için çağıran tarafta hiçbir dallanma
  /// gerekmez.
  ///
  /// ```dart
  /// AnimatedContainer(
  ///   duration: SandikMotion.stateOf(context),
  ///   curve: SandikMotion.enter,
  ///   ...
  /// )
  /// ```
  ///
  /// Süreyi elle `MediaQuery.disableAnimationsOf` ile dallandırmak yerine bunu
  /// kullan: koruma tek yerde tanımlı kalır, yeni animasyon eklendiğinde
  /// unutulmaz.
  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;

  /// [press] süresinin reduce-motion farkındalıklı hâli.
  static Duration pressOf(BuildContext context) => of(context, press);

  /// [state] süresinin reduce-motion farkındalıklı hâli. En sık kullanılan.
  static Duration stateOf(BuildContext context) => of(context, state);

  /// [surface] süresinin reduce-motion farkındalıklı hâli.
  static Duration surfaceOf(BuildContext context) => of(context, surface);

  /// [flow] süresinin reduce-motion farkındalıklı hâli.
  static Duration flowOf(BuildContext context) => of(context, flow);
}

/// Dokunsal geri bildirim ölçeği.
///
/// Mobilde dokunsal geri bildirim, web'deki `:active` scale'in karşılığıdır —
/// hareketin ulaşamadığı bir kanal. Finansal bir uygulamada "işlem gerçekten
/// kaydedildi" hissi için özellikle değerlidir.
///
/// Ton seçimi sıklığa göre yapılır: günde onlarca kez tekrarlanan bir eylem
/// (sekme değişimi, çip seçimi) en hafif tonu alır; nadir ve kalıcı sonuçlu
/// olan (varlık kaydedildi, silindi) daha belirgin olanı.
enum SandikHaptic {
  /// Geri bildirim yok. Sürükleme sırasında sürekli tetiklenen ya da
  /// zaten kendi geri bildirimi olan hedefler için.
  none,

  /// Seçim değişti — çip, sekme, filtre. Ölçeğin en hafifi.
  selection,

  /// Ana eylem veya kalıcı sonuç — kaydet, ekle, onayla.
  medium,

  /// Yıkıcı işlem veya hata. Kullanıcı ekrana bakmıyorken bile fark edilir.
  heavy,

  /// İş başarıyla bitti — düğmenin ✓ anı ([SandikBasariSinyali]) ve
  /// kalkan "kaydedildi" snack'larının yerine geçen onay (Ar-Ge 11 Kas
  /// 19:04 #3/#6). Basıştaki [medium]'dan sonra gelir; ondan HAFİF olmalı
  /// ki ikinci bir "basış" değil, kapanış tıkırtısı gibi okunsun (iOS
  /// başarı bildirimine Flutter'ın çekirdekte karşılığı yok, en yakını
  /// hafif darbe).
  basari;

  /// Platform çağrısına çevirir. [none] hiçbir şey yapmaz.
  void perform() {
    switch (this) {
      case SandikHaptic.none:
        break;
      case SandikHaptic.selection:
        HapticFeedback.selectionClick();
      case SandikHaptic.medium:
        HapticFeedback.mediumImpact();
      case SandikHaptic.heavy:
        HapticFeedback.heavyImpact();
      case SandikHaptic.basari:
        HapticFeedback.lightImpact();
    }
  }
}

/// Dokunma geri bildirimi — basılınca hafifçe küçülür.
///
/// Neden: iOS'ta Material ripple yabancı durur, ama hiç geri bildirim
/// olmaması da uygulamayı "ölü" hissettirir. Scale-down her iki platformda
/// da doğal karşılanan nötr bir tepkidir.
///
/// [scale] 0.97 ve 110ms bilinçli seçim: daha derin/yavaş bir animasyon
/// listede hızlı gezinirken yorucu oluyor, daha sığı fark edilmiyor.
///
/// ## Tek basma bileşeni (Ar-Ge 5 Kas 22:40 #3)
/// Eskiden yanında ikinci bir basma bileşeni (`SandikBasma`) vardı: aynı
/// ölçekle küçülüyor, ayrıca soluyordu; titreşim ve semantik vermiyordu.
/// Aynı iş iki sınıfta yaşayınca hangi yüzeyin seçili hâl/etiket taşıdığı
/// rastgeleleşti. Şimdi tek sınıf: solma isteyen yüzey [soluk] açar.
/// `SandikBasma`'dan taşınan çağrılar `haptic: SandikHaptic.none` verir ki
/// eskiden titreşmeyen yüzey taşımayla titreşmeye başlamasın
/// (`sandik_basma_ratchet_test` sınıfın geri gelmesini kilitler).
///
/// ```dart
/// SandikTappable(
///   onTap: () => Navigator.push(...),
///   child: Container(...),
/// )
/// ```
class SandikTappable extends StatefulWidget {
  const SandikTappable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.semanticLabel,
    this.selected,
    this.haptic,
    this.soluk = false,
    this.onBasildi,
    this.uzunBasmaHaptic,
  });

  /// Uzun basmada verilecek titreşim. Verilmezse [SandikHaptic.medium]
  /// (eşik geçildi hissi); [haptic] `none` ise sessiz.
  ///
  /// Neden (2026-11-12): Hareketler'de uzun basma bir eylem değil seçim
  /// kipini açar; seçim değişimi HIG'de `selection` titreşimidir. Dokunuşun
  /// titreşimini ([haptic]) değiştirmeden yalnız uzun basmayı ayarlar.
  final SandikHaptic? uzunBasmaHaptic;

  /// Parmak değdiği an (`onTapDown`), dokunuş kesinleşmeden. Yalnız yüzey
  /// etkinken ([onTap]/[onLongPress] dolu) çağrılır.
  ///
  /// Neden (2026-11-11): satır → varlık ekranı geçişinde seri isteği ekran
  /// kurulunca başlıyordu; geçiş animasyonu boyunca ağ boştu. Çağıran burada
  /// ön isteği başlatır (`AssetDetailScreen.seriyiOnIste`). Kaydırmayla iptal
  /// edilen basmada da çağrılmış olur — ucuz, yan etkisiz iş için kullan.
  final VoidCallback? onBasildi;

  /// `true` dönerse [haptic] verilmemiş, seçim kavramı olmayan dokunuş
  /// titreşmez. `main` Remote Config `goz_alici`'ye bağlar; bayrak kapalıyken
  /// eski davranış (her dokunuşta `selection`) birebir sürer.
  static bool Function() sessizVarsayilan = _hayir;
  static bool _hayir() => false;

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Basılıyken ölçek. Büyük yüzeylerde (kart) 0,97–0,98; küçük çiplerde
  /// 0,94'e kadar inilebilir.
  final double scale;
  final String? semanticLabel;

  /// Segment/seçenek grubunda bu seçeneğin seçili olup olmadığı. `null`:
  /// seçim kavramı yok (düz düğme). Verildiğinde ekran okuyucu "seçili"
  /// der — tema/seviye/dil/baz para segmentlerinde seçim yalnızca renkte
  /// kalıyordu, TalkBack hangisinin seçili olduğunu söylemiyordu
  /// (2026-09-29 emülatör testi #28).
  final bool? selected;

  /// Dokunuşta verilecek dokunsal geri bildirim.
  ///
  /// Verilmezse: seçim öğesinde ([selected] dolu) [SandikHaptic.selection];
  /// düz gezinme dokunuşunda da `selection`, ama [sessizVarsayilan] açıkken
  /// (bayrak `goz_alici`) titreşim yok. HIG titreşimi seyrek ve anlamlı
  /// ister: seçim değişimi, başarı, hata. 63 satır/kartın her dokunuşta
  /// titremesi gürültüydü (HIG denetimi 2026-10-10). Ana eylemler
  /// ([SandikHaptic.medium]) ve yıkıcı onaylar açıkça yükseltir.
  ///
  /// [SandikHaptic.none] uzun basmayı da susturur: "bu yüzey titreşmez"
  /// diyen çağıranın uzun basmada sürpriz bir darbe alması tutarsızdı
  /// (`SandikBasma` taşıması, sekme çubuğu Profil uzun basması).
  final SandikHaptic? haptic;

  /// Basılıyken küçülmeye ek olarak solma (saydamlık 0,82).
  ///
  /// ## Neden (animasyon denetimi, 2026-09-30)
  /// Uygulamada 52 dokunma yüzeyi düz `GestureDetector`dı: basışa hiçbir
  /// görsel tepki yoktu, tepki ancak iş bitince (sayfa açılınca, çip
  /// renklenince) geliyordu. Kullanıcı "buton click net olmalı" dedi —
  /// parmak değdiği an bir şey olmalı. Ripple (`InkWell`) bir `Material`
  /// zemin ister ve yuvarlak köşeli, kenarlı kartlarda taşar; ölçek + solma
  /// her şekle uyar ve iOS'taki basma hissine yakındır.
  ///
  /// ## Neden takılmaz
  /// `ScaleTransition` + `FadeTransition`: kare başına `build` yok, `Opacity`
  /// gibi ek çizim katmanı (saveLayer) yok — dönüşüm ve saydamlık bileşik
  /// katmanda uygulanır.
  ///
  /// ## Hızlı dokunuş
  /// Dokunuş basma süresinden kısa sürerse (`onTapDown` ile `onTapUp` aynı
  /// karede) basılı hâl önce tamamlanır, SONRA bırakılır — yoksa geri
  /// bildirim hiç görünmezdi.
  ///
  /// Hareketi azalt açıkken küçülme yok (hareket), yalnız solma (hareket
  /// değil, durum). Süreler `SandikMotion.press` / `state`.
  final bool soluk;

  @override
  State<SandikTappable> createState() => _SandikTappableState();
}

class _SandikTappableState extends State<SandikTappable>
    with SingleTickerProviderStateMixin {
  bool _down = false;

  // Solma yolu ([SandikTappable.soluk]) için; yalnız gerektiğinde kurulur ki
  // 100+ düz yüzey boşuna ticker taşımasın.
  AnimationController? _c;
  Animation<double>? _egri;
  bool _basili = false;

  bool get _etkin => widget.onTap != null || widget.onLongPress != null;

  AnimationController get _kontrol => _c ??= AnimationController(
        vsync: this,
        duration: SandikMotion.press,
        reverseDuration: SandikMotion.state,
      );

  Animation<double> get _egriAnim => _egri ??= CurvedAnimation(
        parent: _kontrol,
        curve: SandikMotion.enter,
        reverseCurve: SandikMotion.move,
      );

  void _set(bool v) {
    if (!_etkin) return;
    if (_down != v && mounted) setState(() => _down = v);
  }

  // ── Düz yol: hızlı dokunuş (arayüz denetimi 2026-11-10) ────────────────
  // Kaydırılan listede dokunuş tanıyıcı `onTapDown`'u ~100 ms bekletir;
  // parmak ondan önce kalkarsa `onTapDown` ile `onTapUp` AYNI karede gelir.
  // Eskiden `_down` aynı karede açılıp kapanıyor, kart hiç kıpırdamıyordu
  // (~116 yüzey; solma yolu bunu `_bas`/`_birak` ile zaten çözüyordu). Şimdi
  // basma tamamlanır, SONRA bırakılır. Zamanlayıcı yok: bitişi örtük
  // animasyonun `onEnd`'i haber verir.
  bool _basmaTamam = false;
  bool _birakBekliyor = false;

  void _duzBas() {
    _basmaTamam = false;
    _birakBekliyor = false;
    _set(true);
  }

  void _duzBirak() {
    if (!_down) return;
    if (_basmaTamam) {
      _set(false);
    } else {
      _birakBekliyor = true;
    }
  }

  // Jest iptali (kaydırma başladı): beklemeden bırak, yoksa kaydırırken
  // satırlar tek tek basılıp kalkardı.
  void _duzIptal() {
    _birakBekliyor = false;
    _set(false);
  }

  void _duzAnimasyonBitti() {
    if (!_down) return;
    _basmaTamam = true;
    if (_birakBekliyor) {
      _birakBekliyor = false;
      _set(false);
    }
  }

  void _bas() {
    if (!_etkin) return;
    _basili = true;
    _kontrol.forward().whenComplete(() {
      // Parmak basma bitmeden kalktıysa şimdi bırak (hızlı dokunuş).
      if (mounted && !_basili) _c?.reverse();
    });
  }

  void _birak() {
    _basili = false;
    final c = _c;
    if (c != null && !c.isAnimating) c.reverse();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _etkin;
    // Erişilebilirlik: "hareketi azalt" açıkken scale uygulanmaz.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget result;
    if (widget.soluk) {
      final egri = _egriAnim;
      result = FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0.82).animate(egri),
        child: reduceMotion
            ? widget.child
            : ScaleTransition(
                scale: Tween<double>(begin: 1, end: widget.scale).animate(egri),
                child: widget.child,
              ),
      );
    } else {
      // Hareketi azalt açıkken küçülme yok; yerine solma (hareket değil,
      // durum) — solma yoluyla aynı kural. Eskiden bu ayarda düz yol HİÇ
      // geri bildirim vermiyordu. Ağaç iki durumda da aynı şekildedir
      // (çocuk yeniden kurulmaz); saydamlık 1 iken ek çizim katmanı açılmaz.
      final basili = _down && enabled;
      result = AnimatedOpacity(
        opacity: (basili && reduceMotion) ? 0.82 : 1.0,
        duration: SandikMotion.press,
        curve: SandikMotion.enter,
        onEnd: reduceMotion ? _duzAnimasyonBitti : null,
        child: AnimatedScale(
          scale: (basili && !reduceMotion) ? widget.scale : 1.0,
          duration: SandikMotion.press,
          curve: SandikMotion.enter,
          onEnd: reduceMotion ? null : _duzAnimasyonBitti,
          child: widget.child,
        ),
      );
    }

    if (widget.semanticLabel != null || widget.selected != null) {
      result = Semantics(
        button: true,
        selected: widget.selected,
        label: widget.semanticLabel,
        child: result,
      );
    }

    final sessiz = widget.haptic == SandikHaptic.none;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Haptic yalnızca eylem gerçekten varken tetiklenir; onTap null ise
      // GestureDetector'a da null gider ve hedef pasif kalır (mevcut davranış).
      onTap: widget.onTap == null
          ? null
          : () {
              (widget.haptic ??
                      (widget.selected == null &&
                              SandikTappable.sessizVarsayilan()
                          ? SandikHaptic.none
                          : SandikHaptic.selection))
                  .perform();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              // Uzun basma her zaman daha belirgin: kullanıcı bir eşiği
              // geçtiğini bilmeli, aksi halde ne zaman bırakacağını kestiremez.
              // İstisna: çağıran açıkça `SandikHaptic.none` dediyse sessiz.
              if (!sessiz) {
                (widget.uzunBasmaHaptic ?? SandikHaptic.medium).perform();
              }
              widget.onLongPress!();
            },
      // Düz yol eski davranışı birebir korur (dinleyici hep bağlı, `_set`
      // pasifken susar); solma yolu `SandikBasma` gibi pasifken dinleyici
      // bağlamaz ki devre dışı yüzey üst öğenin dokunuşunu yutmasın.
      onTapDown: widget.soluk
          ? (enabled
              ? (_) {
                  _bas();
                  widget.onBasildi?.call();
                }
              : null)
          : (_) {
              _duzBas();
              if (_etkin) widget.onBasildi?.call();
            },
      onTapUp: widget.soluk
          ? (enabled ? (_) => _birak() : null)
          : (_) => _duzBirak(),
      onTapCancel: widget.soluk
          ? (enabled ? _birak : null)
          : _duzIptal,
      child: result,
    );
  }
}

/// Tipografi erişimi — `main.dart` içindeki merkezi [TextTheme]'e kısa yol.
///
/// Hardcoded `sandikFont(fontSize: 13, ...)` yerine bunu kullan:
/// ```dart
/// Text('Toplam', style: context.t.bodyMedium)
/// Text('₺1.240', style: context.t.numMedium.copyWith(color: Sandik.gain))
/// ```
///
/// Neden: hardcoded `fontSize` iOS Dynamic Type ölçeklemesini yok sayar ve
/// her çağrıda font çözümlemesi yapar. Merkezi tema her ikisini de çözer.
extension SandikTypography on BuildContext {
  /// Merkezi metin ölçeği. Tanım: `main.dart` → `buildTheme()`.
  ///
  /// Yedi rol (HIG iOS "Large" tablosu; şartname 2026-12-26):
  /// - `displaySmall` 34 — büyük para tutarları (gold)
  /// - `headlineLarge` 28 / `headlineMedium` 22 / `headlineSmall` 17 — başlık
  /// - `titleLarge` 17 / `titleMedium` 15 / `titleSmall` 13 — kart başlığı
  /// - `bodyLarge` 17 / `bodyMedium` 15 / `bodySmall` 13 — gövde
  /// - `labelLarge` 13 / `labelMedium` 11 / `labelSmall` 11 — etiket
  ///
  /// Sistem **"Kalın Metin"** (iOS Settings → Erişilebilirlik → Ekran ve
  /// Metin Boyutu → Kalın Metin) ayarı açıksa tüm ağırlıklar bir kademe
  /// yukarı çıkar. `context.c`'nin `highContrast` için yaptığının aynısı:
  /// tek bir geçiş noktasında çözülür, çağıran hiçbir şey bilmez.
  TextTheme get t {
    final base = Theme.of(this).textTheme;
    return MediaQuery.boldTextOf(this) ? base.boldened : base;
  }
}

/// Sistem "Kalın Metin" ayarı için ağırlık yükseltmesi.
extension SandikBoldText on TextTheme {
  /// Her stilin ağırlığını bir kademe artırır.
  ///
  /// Neden `FontWeight.bold` sabiti değil: marka tipografisi w500–w900
  /// arasında **beş** farklı ağırlık kullanıyor. Hepsini `bold`a (w700)
  /// eşitlemek hiyerarşiyi düzleştirir — w800 başlık ile w500 gövde aynı
  /// görünür. Kademeli artış hiyerarşiyi korur.
  ///
  /// w900 zaten en üstteki ağırlıktır; daha yukarısı yok, olduğu gibi kalır.
  TextTheme get boldened {
    TextStyle? up(TextStyle? s) {
      if (s == null) return null;
      // `FontWeight` `==`'i ezdiği için const map anahtarı olamaz;
      // sayısal ağırlık (`value`: 100–900) üzerinden ilerlenir.
      final w = s.fontWeight ?? FontWeight.w400;
      // w400 → w600 (iki kademe): normal gövde metninde tek kademe (w500)
      // gözle fark edilmiyor. Üstteki ağırlıklarda tek adım yeterli.
      final step = w.value <= FontWeight.w400.value ? 200 : 100;
      final next = (w.value + step).clamp(100, 900);
      return s.copyWith(
        fontWeight: FontWeight.values.firstWhere((f) => f.value == next),
      );
    }

    return TextTheme(
      displayLarge: up(displayLarge),
      displayMedium: up(displayMedium),
      displaySmall: up(displaySmall),
      headlineLarge: up(headlineLarge),
      headlineMedium: up(headlineMedium),
      headlineSmall: up(headlineSmall),
      titleLarge: up(titleLarge),
      titleMedium: up(titleMedium),
      titleSmall: up(titleSmall),
      bodyLarge: up(bodyLarge),
      bodyMedium: up(bodyMedium),
      bodySmall: up(bodySmall),
      labelLarge: up(labelLarge),
      labelMedium: up(labelMedium),
      labelSmall: up(labelSmall),
    );
  }
}

/// Finansal sayı stilleri — tabular figür hizalaması gerektiren yerler için.
///
/// Para tutarları ve yüzdeler listede alt alta geldiğinde rakamlar aynı
/// genişlikte olmalı; aksi halde kolonlar oynak görünür.
extension SandikNumericText on TextTheme {
  /// Liste satırı tutarı (15pt, w600) — [FontFeature.tabularFigures] ile.
  /// 2026-11-11: w700 → w600 (ağırlık tavanı, yasin 2026-11-05; unslop).
  /// Yarış/Zirve sahneleri istisna olduğu için orada açık w700 yazılı; ana
  /// sayfa toplam kartı (`PortfolioSummaryWidget`) ağırlığı zaten açık verir.
  TextStyle get numSmall => (bodyMedium ?? const TextStyle()).copyWith(
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Kart içi tutar (17pt, w600; unslop 5 Kas 2026: ağırlık tavanı w600,
  /// hiyerarşi boyuttan gelir).
  TextStyle get numMedium => (titleLarge ?? const TextStyle()).copyWith(
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Hero/özet tutarı (28pt, w600).
  TextStyle get numLarge => (headlineLarge ?? const TextStyle()).copyWith(
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

/// Moda duyarlı renk paleti — light/dark ayrımının tek kaynağı.
///
/// **Neden gerekli:** [Sandik] içindeki renkler `static const`'tur, yani
/// derleme zamanında sabittir ve `Theme.of(context).brightness`'a bakamaz.
/// Light mode, rengin çağrıldığı yerde context'e göre çözülmesini gerektirir.
///
/// [Sandik] sabitleri **kaldırılmadı** — 500'den fazla çağrı noktası onlara
/// bağlı. Bu sınıf onların yanına gelir; migrasyon ekran ekran ilerler:
///
/// ```dart
/// // eski (dark'a sabitli):
/// color: Sandik.surface1
/// // yeni (moda duyarlı):
/// color: context.c.surface1
/// ```
///
/// `ThemeExtension` seçilmesinin sebebi [lerp]: tema değişiminde renkler
/// zıplamaz, `MaterialApp` geçişi boyunca yumuşakça interpole olur.
@immutable
class SandikPalette extends ThemeExtension<SandikPalette> {
  const SandikPalette({
    required this.background,
    required this.surface1,
    required this.surface2,
    required this.text90,
    required this.text58,
    required this.text36,
    required this.text20,
    required this.gain,
    required this.loss,
    required this.danger,
    required this.info,
    required this.amberFill,
    required this.amberText,
    required this.gold,
    required this.onAmber,
    required this.onStatus,
    required this.hairline,
    required this.overlay,
    required this.cardShadow,
  });

  // ── Yüzeyler ──────────────────────────────────────────────────────────
  /// Seviye 0 — ekran zemini.
  final Color background;

  /// Seviye 1 — kart, liste satırı.
  final Color surface1;

  /// Seviye 2 — hero kart, elevated yüzey.
  final Color surface2;

  // ── Metin ─────────────────────────────────────────────────────────────
  final Color text90;
  final Color text58;
  final Color text36;
  final Color text20;

  // ── Anlamsal ──────────────────────────────────────────────────────────
  final Color gain;
  final Color loss;
  final Color danger;
  final Color info;

  // ── Marka ─────────────────────────────────────────────────────────────
  /// CTA butonu zemini. **Her iki modda da aynı** — amber marka kimliğidir
  /// ve üstüne koyu metin gelir (kontrast 7.99:1).
  final Color amberFill;

  /// Amber'in metin/ikon olarak kullanımı. Light modda koyulaşır: dark amber
  /// (#F5A623) beyaz zeminde yalnızca **1.94:1** verir, okunmaz.
  final Color amberText;

  /// Display sayılar ve wordmark.
  final Color gold;

  /// [amberFill] üzerine gelen metin/ikon rengi.
  ///
  /// Amber her iki modda da açık bir zemindir, bu yüzden üstüne **koyu**
  /// metin gelir — `text90` DEĞİL. Dark modda `text90` beyazdır ve amber
  /// üzerinde yalnızca 1.87:1 verir (okunmaz); doğru eşleşme koyu marka
  /// yeşilidir.
  final Color onAmber;

  /// [gain] / [loss] **dolgu olarak** kullanıldığında üstüne gelen metin/ikon.
  ///
  /// [onAmber] ile aynı tuzağı kapatır ama yönü temaya göre TERSİNİR, çünkü
  /// amber'in aksine `gain`/`loss` iki temada farklı parlaklıktadır:
  ///
  /// | | zemin | `text90` ile | doğrusu |
  /// |---|---|---|---|
  /// | light | `#0F7A4E` koyu yeşil | 3.02:1 ✗ | beyaz → 5.37:1 |
  /// | dark  | `#3DB77F` parlak yeşil | 2.54:1 ✗ | koyu → 5.73:1 |
  ///
  /// Yani sabit bir renk İKİ temada birden çalışamaz. Renkli zeminli
  /// SnackBar/rozet yaparken `text90` bırakma — o metin rengi *yüzey* için
  /// ayarlanmıştır, dolgu için değil.
  final Color onStatus;

  /// Marka rozeti / seçili pill için amber gradient. Üstüne [onAmber] gelir.
  ///
  /// Bu getter bir tuzağı kapatmak için var: rozet gradient'leri elle
  /// `[gold, amberText]` diye yazılıyordu. O ikisi METİN token'ıdır ve light
  /// palette'te ikisi de aynı koyu kahvedir (#4A3618) — gradient tek koyu
  /// bloğa çöküp üstündeki koyu yazıyı 1.41:1'e düşürüyordu (AA 4.5:1).
  /// Dolgu gerektiğinde daima bunu kullan; her iki temada amber kalır ve
  /// [onAmber] ile 7.99:1 verir.
  LinearGradient get amberGradient => LinearGradient(
        colors: [amberFill, amberFill.withValues(alpha: 0.88)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  // ── Yüzey dekorasyonu ─────────────────────────────────────────────────
  /// İnce ayırıcı / kenarlık. Dark'ta beyaz %7, light'ta siyah %9.
  final Color hairline;

  /// Kart dolgusu. **Yön değiştirir:** dark'ta zeminin üstüne beyaz overlay
  /// eklenerek yükseklik kurulur; light'ta yüzey zaten açık olduğu için
  /// overlay görünmez — orada yükseklik [cardShadow] ile kurulur.
  final Color overlay;

  /// Kart gölgesi. Dark'ta boş liste (gölge koyu zeminde görünmez),
  /// light'ta yüksekliğin tek taşıyıcısı.
  final List<BoxShadow> cardShadow;

  /// Tonlu gölge ve perde rengi (2026-10-01, taste-skill denetimi).
  ///
  /// Düz siyah gölge yeşil zeminde gri, krem zeminde kirli görünüyordu;
  /// gölge zeminin tonunu taşımalı. Taban `onAmber`: iki temada da koyu
  /// marka yeşili (#112E28 / #12241E), %45 siyaha çekilir. Alfa çağıranda
  /// (`golge.withValues(alpha: …)`), ton tek yerde.
  Color get golge => Color.lerp(onAmber, const Color(0xFF000000), 0.45)!;

  /// Mevcut dark palet.
  ///
  /// [gain] ve [loss] denetimde düzeltildi: eski değerler (#2D9E6C / #E8503A)
  /// `surface1` üzerinde 4.30:1 ve 3.90:1 veriyordu — WCAG AA eşiği 4.5:1.
  /// Kâr/zarar rakamları uygulamanın en kritik verisi olduğu için bu ton
  /// parlatıldı; karakter aynı kaldı.
  static const dark = SandikPalette(
    background: Color(0xFF0A1E15),
    surface1: Color(0xFF112E28),
    surface2: Color(0xFF1A3D2E),
    text90: Color(0xE1FFFFFF),
    // 0xB0 (7.65:1). Eskiden 0x8C (5.43:1) idi ve text36'nın AA
    // düzeltmesinden (0x94, 5.86:1) SONRA ondan soluk kalmıştı: koyu temada
    // "ikincil" etiket "üçüncül" tarihten/dipnottan sönük görünüyordu —
    // hiyerarşi ters (hareket/UX denetimi 2026-09-29). Sıra artık
    // 90 (11.57) > 58 (7.65) > 36 (5.86); açık temanın 6.90'ına yakın.
    // `metin_hiyerarsisi_test` iki temada sırayı kilitler.
    text58: Color(0xB0FFFFFF),
    // 0x59 (0.35 opak) surface1 üzerinde yalnızca 2.91:1 veriyordu — AA'nın
    // büyük-metin eşiğinin (3:1) bile altında. Bu ton gerçek metinde
    // kullanıldığı için opaklık yükseltildi.
    text36: Color(0x94FFFFFF), // 5.17:1
    text20: Color(0x6BFFFFFF),
    gain: Color(0xFF3DB77F), // 5.73:1 (eski #2D9E6C → 4.30:1)
    loss: Color(0xFFFF6B52), // 5.17:1 (eski #E8503A → 3.90:1)
    // Eski #EF4444 METİN olarak surface1 üzerinde yalnızca 3.86:1 veriyordu
    // (AA 4.5). `gain`/`loss` denetimde düzeltilmişti ama `danger` atlanmıştı —
    // bu ton "Sil" gibi geri alınamaz aksiyonları anlatıyor, en okunur olması
    // gereken renk. #FF6B52 ile aynı aileden, 5.17:1.
    danger: Color(0xFFFF6B52), // 5.17:1 (eski #EF4444 → 3.86:1)
    info: Color(0xFF4EA8DE),
    amberFill: Color(0xFFF5A623),
    amberText: Color(0xFFF5A623),
    gold: Color(0xFFF5C842),
    onAmber: Color(0xFF112E28), // koyu marka yeşili — 7.66:1
    // Dark palette'te gain/loss PARLAK tonlardır; üstlerine koyu yazılır.
    // Beyaz 2.54:1 / 2.81:1 verirdi. Koyu: 5.73:1 / 5.17:1.
    onStatus: Color(0xFF112E28),
    hairline: Color(0x12FFFFFF), // beyaz %7
    overlay: Color(0x0BFFFFFF), // beyaz %4.5
    cardShadow: [],
  );

  /// Light palet.
  ///
  /// Zemin nötr gri değil sıcak kağıt: sandık'ın nötrleri yeşile çalar, saf
  /// gri markayı yabancılaştırırdı. Metin de saf siyah değil koyu marka
  /// yeşilidir. Tüm oranlar WCAG 2.1 ile doğrulandı (bkz.
  /// `test/light_mode_contrast_test.dart`).
  static const light = SandikPalette(
    background: Color(0xFFF4F1EA),
    surface1: Color(0xFFFBFAF6),
    surface2: Color(0xFFFFFFFF),
    text90: Color(0xFF12241E), // 15.50:1 / surface1
    text58: Color(0xFF4A5B54), // 6.90:1
    // 3.79:1'den yükseltildi: bu ton 103 yerde GERÇEK metinde kullanılıyor
    // (boş durum açıklamaları, "Tümünü Temizle" gibi eylem bağlantıları) ve
    // çoğu 10–13pt. O boyutta 3.79 okunmuyordu — kullanıcı geri bildirimi.
    text36: Color(0xFF566761), // 5.31:1
    text20: Color(0xFF7E8C86),
    gain: Color(0xFF0F7A4E), // 5.14:1
    loss: Color(0xFFC0341F), // 5.36:1
    danger: Color(0xFFC42B22), // 5.41:1
    info: Color(0xFF1B6FA8), // 5.17:1
    amberFill: Color(0xFFF5A623), // marka — değişmez
    // Sarı ailesini koyulaştırmak hue'yu çamurlu kahveye kaydırır: 5.67:1
    // AA'yı geçiyordu ama gözde "soluk sarı" olarak okunuyordu (kullanıcı
    // geri bildirimi 2026-08-09). Çözüm daha da koyulaştırıp kahve-nötre
    // taşımak — artık metin gibi okunuyor, renk gibi değil.
    amberText: Color(0xFF4A3618), // 10.98:1
    gold: Color(0xFF4A3618), // 10.98:1 — display sayılar da aynı tonda
    onAmber: Color(0xFF12241E), // 7.99:1
    // Light palette'te gain/loss KOYU tonlardır (kendileri beyaz zeminde
    // okunsun diye). Üstlerine beyaz gelir: 5.37:1 / 5.60:1.
    // `text90` (#12241E) 3.02:1 / 2.89:1 verirdi.
    onStatus: Color(0xFFFFFFFF),
    hairline: Color(0x17122419), // siyah %9
    overlay: Color(0xFFFFFFFF), // light'ta yükseklik = beyaz + gölge
    cardShadow: [
      BoxShadow(
        color: Color(0x12122419),
        blurRadius: 3,
        offset: Offset(0, 1),
      ),
      BoxShadow(
        color: Color(0x1F122419),
        blurRadius: 14,
        spreadRadius: -6,
        offset: Offset(0, 4),
      ),
    ],
  );

  /// Yüksek kontrast varyantı — sistem erişilebilirlik ayarı açıkken.
  ///
  /// Yalnızca **yardımcı metin** tonları güçlendirilir; yüzeyler ve marka
  /// renkleri değişmez (kimlik korunur). `text36` 3.79:1 → 6.95:1,
  /// `text20` 2.19:1 → 4.94:1 olur; ikisi de artık normal metin eşiğini
  /// geçer.
  ///
  /// Hangi tarafa gidileceği zemine bağlıdır: açık temada metin koyulaşır,
  /// koyu temada açılır. Ayrım [text90]'ın parlaklığından yapılır.
  SandikPalette highContrast() {
    // text90 koyuysa açık temadayız.
    final onLightGround = text90.computeLuminance() < 0.5;
    return copyWith(
      text58: onLightGround ? const Color(0xFF2F3D37) : const Color(0xFFC4CCC9),
      text36: onLightGround ? const Color(0xFF47554F) : const Color(0xFFA3ADA9),
      text20: onLightGround ? const Color(0xFF5E6B65) : const Color(0xFF8A9490),
    );
  }

  @override
  SandikPalette copyWith({
    Color? background,
    Color? surface1,
    Color? surface2,
    Color? text90,
    Color? text58,
    Color? text36,
    Color? text20,
    Color? gain,
    Color? loss,
    Color? danger,
    Color? info,
    Color? amberFill,
    Color? amberText,
    Color? gold,
    Color? onAmber,
    Color? onStatus,
    Color? hairline,
    Color? overlay,
    List<BoxShadow>? cardShadow,
  }) {
    return SandikPalette(
      background: background ?? this.background,
      surface1: surface1 ?? this.surface1,
      surface2: surface2 ?? this.surface2,
      text90: text90 ?? this.text90,
      text58: text58 ?? this.text58,
      text36: text36 ?? this.text36,
      text20: text20 ?? this.text20,
      gain: gain ?? this.gain,
      loss: loss ?? this.loss,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      amberFill: amberFill ?? this.amberFill,
      amberText: amberText ?? this.amberText,
      gold: gold ?? this.gold,
      onAmber: onAmber ?? this.onAmber,
      onStatus: onStatus ?? this.onStatus,
      hairline: hairline ?? this.hairline,
      overlay: overlay ?? this.overlay,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  SandikPalette lerp(covariant SandikPalette? other, double t) {
    if (other == null) return this;
    return SandikPalette(
      background: Color.lerp(background, other.background, t)!,
      surface1: Color.lerp(surface1, other.surface1, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      text90: Color.lerp(text90, other.text90, t)!,
      text58: Color.lerp(text58, other.text58, t)!,
      text36: Color.lerp(text36, other.text36, t)!,
      text20: Color.lerp(text20, other.text20, t)!,
      gain: Color.lerp(gain, other.gain, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
      amberFill: Color.lerp(amberFill, other.amberFill, t)!,
      amberText: Color.lerp(amberText, other.amberText, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      onAmber: Color.lerp(onAmber, other.onAmber, t)!,
      onStatus: Color.lerp(onStatus, other.onStatus, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
      cardShadow:
          BoxShadow.lerpList(cardShadow, other.cardShadow, t) ?? cardShadow,
    );
  }
}

/// Moda duyarlı palete kısa yol.
///
/// ```dart
/// Container(color: context.c.surface1)
/// Text('...', style: TextStyle(color: context.c.text90))
/// ```
///
/// Tema uzantısı kayıtlı değilse (test ortamında çıplak `ThemeData`)
/// [SandikPalette.dark] döner — uygulama dark-first olduğu için güvenli
/// varsayılan budur.
extension SandikPaletteAccess on BuildContext {
  SandikPalette get c {
    final base =
        Theme.of(this).extension<SandikPalette>() ?? SandikPalette.dark;
    // Sistem "yüksek kontrast" erişilebilirlik ayarı açıksa yardımcı metin
    // tonları koyulaşır/açılır. `text36` normalde 3.79:1'dir (yardımcı
    // metin eşiği); bu ayarı açan kullanıcı zaten okumakta zorlandığını
    // söylüyordur — orada 4.5'in de üstüne çıkarız.
    return MediaQuery.highContrastOf(this) ? base.highContrast() : base;
  }

  /// Aydınlık modda mıyız? Yüzey mantığı yön değiştirdiği için gerekir.
  bool get isLight => Theme.of(this).brightness == Brightness.light;

  /// Kazanç/kayıp rengi: sıfır ve üstü `gain`, altı `loss`.
  ///
  /// Sıfırın yeşil sayılması BİLİNÇLİ ve tek yerde: "değişmedi" durumu
  /// kırmızı okunmasın. Beş ekranda satır içi yazılan üçlü ifade buraya
  /// toplandı ki bir gün "sıfır nötr olsun" denirse tek satır değişsin.
  Color signColor(num value) => value >= 0 ? c.gain : c.loss;
}

/// Bir rengi, verilen zeminde METİN olarak okunur kılar (WCAG 2.1 oranı).
///
/// Neden var (açık tema denetimi 2026-10-08): seri renkleri (karşılaştırma
/// grafiğinin `amberFill`'i, `0xFF4DD0C7` turkuazı…) koyu zemin için
/// seçildi ve çizgi olarak iki temada da doğru. Ama aynı renk crosshair
/// hapında / tooltip'te METİN olarak da yazılıyor; açık temanın beyaz
/// yüzeyinde amber 2,0:1, turkuaz 1,8:1 kalıyordu. Rengi çağıranda iki
/// kopya tutmak yerine burada yalnızca açıklık (HSL lightness) zeminden
/// uzağa kaydırılır: ton korunur — "amber çizgi = amber yazı" eşleşmesi
/// gözde kalır. Eşiği zaten geçen renk AYNEN döner; koyu temadaki çizim
/// bu yüzden değişmez. `AssetType.onLightSurface` aynı fikrin sabit
/// eşikli, kategoriye özgü hâlidir.
extension SandikOkunurRenk on Color {
  /// Koyu zemin için seçilmiş bir vurgu renginin (kategori rengi) açık
  /// zeminde METİN/ikon olarak okunan tonu: ton aynı, açıklık en çok 0,28.
  /// `AssetType.onLightSurface`'in kategoriden bağımsız hâli — Varlık Ekle
  /// seçicileri rengi `Color` olarak taşıyor, türü bilmiyor (açık tema
  /// denetimi 2026-10-08: seçili tür çipinin ikonu 1,3–2,6:1 kalıyordu).
  Color get acikZemindeMetin {
    final hsl = HSLColor.fromColor(this);
    return hsl.lightness > 0.28 ? hsl.withLightness(0.28).toColor() : this;
  }

  /// [acikZemindeMetin] yalnızca açık temada; koyu temada renk AYNEN döner.
  Color metinTonu(BuildContext context) =>
      context.isLight ? acikZemindeMetin : this;

  Color okunurUstunde(Color zemin, {double hedef = 4.5}) {
    double oran(Color a) {
      final la = Color.alphaBlend(a, zemin).computeLuminance();
      final lb = zemin.computeLuminance();
      return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
    }

    if (oran(this) >= hedef) return this;
    final acikZemin = zemin.computeLuminance() > 0.18;
    var hsl = HSLColor.fromColor(withValues(alpha: 1));
    for (var i = 0; i < 50; i++) {
      final l = (hsl.lightness + (acikZemin ? -0.02 : 0.02)).clamp(0.0, 1.0);
      hsl = hsl.withLightness(l);
      final aday = hsl.toColor();
      if (oran(aday) >= hedef || l == 0.0 || l == 1.0) return aday;
    }
    return hsl.toColor();
  }
}

/// Moda duyarlı yüzey dekorasyonları.
///
/// [Sandik.surfaceCard] ve kardeşleri `static` olduğu için context göremez;
/// bu uzantı onların moda duyarlı karşılığıdır. Migrasyonda
/// `Sandik.surfaceCard()` → `context.surfaceCard()` şeklinde değişir.
///
/// **Yükseklik yön değiştirir.** Dark'ta kart, zeminin üstüne beyaz overlay
/// eklenerek yükselir. Light'ta yüzey zaten açıktır — orada aynı overlay
/// görünmez; yükseklik gölgeyle kurulur. Bu yüzden iki mod aynı kodu
/// paylaşamaz, `if` ile ayrılır.
extension SandikSurfaces on BuildContext {
  /// Liste satırı / ikincil kart.
  BoxDecoration surfaceCard({double radius = SandikRadius.md}) {
    final p = c;
    return BoxDecoration(
      color: p.overlay,
      borderRadius: BorderRadius.circular(radius),
      // Light'ta düz beyaz kart, zeminden yalnızca gölgeyle ayrılır;
      // ek olarak çok ince bir kenarlık kenarı netleştirir.
      border: isLight ? Border.all(color: p.hairline, width: 1) : null,
      boxShadow: p.cardShadow.isEmpty ? null : p.cardShadow,
    );
  }

  /// Hero / elevated kart — bir kademe daha yüksek.
  BoxDecoration elevatedCard({double radius = SandikRadius.lg}) {
    final p = c;
    return BoxDecoration(
      color: isLight ? p.surface2 : p.surface2.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: p.hairline, width: 1),
      boxShadow: p.cardShadow.isEmpty ? null : p.cardShadow,
    );
  }

  /// Dokunulabilir çip — seçili durumda [accent]'e döner.
  ///
  /// [accent] verilmezse moda duyarlı amber kullanılır.
  BoxDecoration chip({
    required bool selected,
    Color? accent,
    double radius = SandikRadius.md,
  }) {
    final p = c;
    final a = accent ?? p.amberText;
    return BoxDecoration(
      color: selected
          ? a.withValues(alpha: isLight ? 0.12 : 0.16)
          : p.overlay,
      borderRadius: BorderRadius.circular(radius),
      border: selected
          ? Border.all(color: a.withValues(alpha: 0.42), width: 1)
          : (isLight ? Border.all(color: p.hairline, width: 1) : null),
    );
  }

  /// Giriş alanı dolgusu — kural ve gerekçesi [girisDolgusu]'nda.
  Color get inputFill => girisDolgusu(c, Theme.of(this).brightness);

  /// Form alanı dekorasyonu — moda duyarlı.
  ///
  /// Yalnız metin/ikon/stil verir; dolgu ve çerçeveler [sandikGirisTemasi]'ndan
  /// `applyDefaults` ile gelir. Önceden her çerçeve burada ve temada ayrı ayrı
  /// yazılıydı; `disabledBorder` eklenirken iki yere yazmak gerekti — kopyalar
  /// sessizce ayrışırdı.
  InputDecoration inputDecoration(
    String hint, {
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? labelText,
    String? errorText,
  }) {
    final p = c;
    return InputDecoration(
      hintText: hint,
      labelText: labelText,
      errorText: errorText,
      hintStyle: TextStyle(color: p.text36, fontSize: 17),
      labelStyle: TextStyle(color: p.text36, fontSize: 17),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
    ).applyDefaults(sandikGirisTemasi(p, Theme.of(this).brightness));
  }
}

/// Giriş alanı dolgusu — TEK kaynak (2026-09-25).
///
/// **Dark'ta dolgu YOK, yalnız hairline çerçeve.** Üç deneme yapıldı:
/// `background` (alt sayfada koyu çukur), siyah %18 (aynı), `overlay`
/// (alt sayfa zaten `surface2` iken üstüne bir kat daha beyaz → gri kutu).
/// Üçünde de kullanıcı aynı şeyi söyledi: "alanın içi neden farklı renk?"
/// Sorun tonun yönü değil, alanın ZEMİNİNİN sayfadan sayfaya değişmesi
/// (sayfa `background`, alt sayfa `surface2`, diyalog `surface1`); zemine
/// göre seçilmemiş her sabit dolgu birinde yabancı kalır. Şeffaf dolgu her
/// zeminde o zeminin rengidir; alanı çerçeve ve ikon tanımlar.
/// Light'ta `surface2` (beyaz): sayfa kremdir, beyaz alan öne çıkar; beyaz
/// alt sayfada ise görünmez, yine çerçeve kalır — aynı sonuç.
///
/// `BuildContext` almaz: tema (`main.dart` → `buildTheme`) context'siz
/// kurulur ve aynı kuralı buradan okur.
Color girisDolgusu(SandikPalette p, Brightness b) =>
    b == Brightness.light ? p.surface2 : Colors.transparent;

/// Giriş alanı teması — dolgu ve çerçevelerin TEK kaynağı (2026-09-25).
///
/// `ThemeData.inputDecorationTheme` (`main.dart` → `buildTheme`) ve
/// `context.inputDecoration` ikisi de bunu kullanır. Ekranlar `fillColor`
/// yazmaz; kendi kutusundaki alan `filled: false` der
/// (`input_fill_consistency_test`).
InputDecorationTheme sandikGirisTemasi(SandikPalette p, Brightness b) {
  OutlineInputBorder cerceve(Color renk, [double kalinlik = 1.0]) =>
      OutlineInputBorder(
        borderRadius: SandikRadius.mdAll,
        borderSide: BorderSide(color: renk, width: kalinlik),
      );
  return InputDecorationTheme(
    filled: true,
    fillColor: girisDolgusu(p, b),
    // Dolgu kaldırıldığı için (dark) alanı çerçeve tanımlar — `none` değil.
    border: cerceve(p.hairline),
    enabledBorder: cerceve(p.hairline),
    // Verilmezse Material kendi varsayılanını çizer (onSurface %12) —
    // hairline'dan farklı bir gri. Yarım hairline denendi (2026-09-25):
    // dark'ta beyaz %3.5, dolgusuz alanda kilitli OTP hücreleri ve ortaklık
    // kodu alanı tamamen kayboluyordu (golden'da görüldü). Kilitli olduğu
    // metnin sönükleşmesinden okunur; çerçeve alanın yerini korur.
    disabledBorder: cerceve(p.hairline),
    focusedBorder: cerceve(p.amberFill, 1.5),
    errorBorder: cerceve(p.loss, 1.2),
    focusedErrorBorder: cerceve(p.loss, 1.5),
    contentPadding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd, vertical: SandikSpace.smd),
    labelStyle: sandikFont(color: p.text58, fontSize: 17),
    hintStyle: sandikFont(color: p.text36, fontSize: 17),
  );
}

/// Sandık (ex-Toka) marka renk paleti ve logo painter
class Sandik {
  // ── Core palette ────────────────────────────────────────────────────────────
  static const Color dark      = Color(0xFF112E28); // Seviye 1 — Kart yüzeyi
  static const Color background = Color(0xFF0A1E15); // Seviye 0 — Ana arka plan
  static const Color surface1  = Color(0xFF112E28); // Seviye 1
  static const Color surface2  = Color(0xFF1A3D2E); // Seviye 2 — Hero kart / elevated
  static const Color brown     = Color(0xFF2D7A60); // "Orman" — yardımcı yeşil
  
  static const Color amber     = Color(0xFFF5A623); // CTA, aktif durum, logo ikon
  static const Color gold      = Color(0xFFF5C842); // Display sayılar, logo wordmark
  static const Color bronze    = Color(0xFFF5A623); // (Legacy mapping to amber)
  static const Color adacayi   = Color(0xFFE8EDE5); // Açık zemin (light mode)

  // ── Finansal anlamsal ───────────────────────────────────────────────────────
  //
  // 2026-08-09 erişilebilirlik denetimi: eski tonlar (#2D9E6C / #E8503A)
  // `surface1` üzerinde 4.30:1 ve 3.90:1 veriyordu — WCAG AA eşiği 4.5:1.
  // Kâr/zarar rakamları uygulamanın en kritik verisidir; ton parlatıldı,
  // karakter korundu. Doğrulama: test/light_mode_contrast_test.dart
  static const Color gain      = Color(0xFF3DB77F); // 5.73:1 (eski 4.30:1)
  static const Color loss      = Color(0xFFFF6B52); // 5.17:1 (eski 3.90:1)

  // ── Durum renkleri ─────────────────────────────────────────────────────────
  //
  // [loss] finansal bir anlam taşır (portföy değeri düştü); [danger] ise
  // arayüz durumudur (silme, hata, doğrulama). İkisi görsel olarak yakın ama
  // anlamları ayrı — aynı tokeni paylaşırlarsa "kayıptayım" ile "hata var"
  // ayırt edilemez hale gelir.
  static const Color danger    = Color(0xFFEF4444); // Yıkıcı eylem / hata
  static const Color info      = Color(0xFF4EA8DE); // Bilgilendirme / nötr vurgu

  // ── Sözleşmeli varlık kategorileri (2026-09-30) ────────────────────────────
  //
  // Mevduat ve BES tür renkleri tema dosyasında: kategori paleti dolu
  // (amber, gök mavisi, nane, altın, bakır, orkide, menekşe) ve yeni tonun
  // gain/loss'la ve komşularıyla çakışmaması gerekiyor. Mevduat soğuk,
  // nötr bir çelik mavisi (banka, durağan getiri); BES yeşile kaçmayan
  // zeytin sarısı (uzun vadede büyüyen birikim). Light zemin tonu
  // `AssetType.onLightSurface` üretir (`asset_type_light_contrast_test`).
  static const Color mevduat   = Color(0xFF8FA3B8); // Çelik mavisi
  static const Color bes       = Color(0xFFB5C25A); // Zeytin sarısı

  // ABD hissesi (2026-10-09, bayrak `abd_hisse`): Portföy dağılımında BIST
  // hissesinden ayrı dilim/süzgeç. Ayrı bir tür DEĞİL (bkz.
  // `Asset.abdHissesi`), yalnız görünüm grubu (`PortfoyGrubu`). Gül tonu:
  // hisse amberinden, kripto orkidesinden ve loss mercanından ayrık; light
  // zemin tonu `acikZemindeMetin`den gelir.
  static const Color abdHisse  = Color(0xFFE8799A); // Gül

  // ── Madalya (leaderboard) ──────────────────────────────────────────────────
  //
  // Madalya rozetleri gradient'tir ve üzerlerinde sıra numarası yazar. Metin
  // gradient'in HER İKİ ucunda da okunabilmeli — kontrast en kötü uca göre
  // değerlendirilir. Bu yüzden tonlar bilinçli olarak AÇIK tutulur ve rakam
  // koyu ([SandikPalette.onAmber]) yazılır: hem madalya kimliği (altın/gümüş/
  // bronz ayrımı) korunur hem AA sağlanır.
  //
  // Eski değerlerde rakam açık tondaydı ve bronzun koyu ucunda 2.12:1'e
  // düşüyordu — rozetin içindeki sayı okunmuyordu.
  static const Color medalGold   = Color(0xFFF5C842); // 1. — gold ile aynı ton
  static const Color medalGoldDark   = Color(0xFFD9A520); // gradient koyu uç
  static const Color medalSilver = Color(0xFFE8E8EA); // 2.
  static const Color medalSilverDark = Color(0xFFBFC0C4);
  static const Color medalBronze = Color(0xFFE0A574); // 3.
  static const Color medalBronzeDark = Color(0xFFC07E3F);

  // ── Yarışçı renkleri (Yarış ekranı, 2026-09-29) ───────────────────────────
  //
  // Ortakların avatar/çizgi rengi. "Sen" her zaman marka amberidir; ortaklar
  // bu listeden SIRAYLA alır (ortak listesindeki yerine göre, sıralamaya göre
  // değil — sıra değişince kişinin rengi değişmesin). Tonlar amber'den,
  // kazanç yeşilinden ve kayıp kırmızısından uzak: renk kimlik anlatır,
  // kâr/zarar değil.
  static const List<Color> yarisci = [
    info, // gök mavisi
    Color(0xFF7EC8A9), // nane
    Color(0xFFC97B4F), // bakır
    Color(0xFFB98AE0), // orkide
  ];

  // ── Sabit opaklıklar (dark zemin üzeri metin) ──────────────────────────────
  static const Color text90    = Color(0xE1FFFFFF); // 0.88 opak (Ana başlık)
  static const Color text58    = Color(0xB0FFFFFF); // 7.65:1 (İkincil etiket; text36'dan parlak — bkz. SandikPalette.dark)
  // 0x59 surface1 üzerinde 2.91:1 veriyordu (AA büyük-metin eşiği 3:1'in
  // bile altında) ve bu ton gerçek metinde kullanılıyor. Yükseltildi.
  static const Color text36    = Color(0x94FFFFFF); // 5.17:1
  static const Color text20    = Color(0x6BFFFFFF); // devre dışı

  // ── Yüzey dekorasyonları (Yön A) ───────────────────────────────────────────
  //
  // Cam efekti (BackdropFilter) bir vurgu aracıdır — her yerde kullanılınca
  // vurgu olmaktan çıkar, geriye yalnızca katman kompozisyon maliyeti kalır.
  // Ana sayfada 7 ayrı blur vardı; 2026-09-30'da hepsi kalktı (arkalarında
  // akan içerik yoktu, hero kart dahil). Cam yalnız İÇERİĞİN ALTINDAN AKTIĞI
  // çubuklarda geri döndü (2026-10-12, bayrak `goz_alici`): sekme başlığı ve
  // varlık sayfasındaki yüzen kapsül — `lib/widgets/sandik_cam.dart`. Kart ve
  // sayı arkasına blur konmaz; diğer yüzeyler aşağıdaki opak dekorasyonları
  // kullanır.

  /// Liste satırı / ikincil kart — düz yüzey, kenarlıksız.
  ///
  /// Kenarlık yerine zeminden hafif açık bir dolgu kullanılır: 23 ayrı
  /// çerçeve "kart içinde kart" hissi veriyordu.
  static BoxDecoration surfaceCard({double radius = SandikRadius.md}) {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: 0.045),
      borderRadius: BorderRadius.circular(radius),
    );
  }

  /// Dokunulabilir ikon kutusu / çip — seçili durumda amber'e döner.
  static BoxDecoration chip({
    required bool selected,
    Color accent = amber,
    double radius = SandikRadius.md,
  }) {
    return BoxDecoration(
      color: selected
          ? accent.withValues(alpha: 0.16)
          : Colors.white.withValues(alpha: 0.055),
      borderRadius: BorderRadius.circular(radius),
      border: selected
          ? Border.all(color: accent.withValues(alpha: 0.42), width: 1)
          : null,
    );
  }
}

/// Sandık logo widget'ı — SVG tabanlı, kare aspect ratio (launcher icon uyumlu)
/// [withBackground] ve [color] parametreleri API uyumluluğu için korunmuştur;
/// SVG kendi gradient/renk tanımlarını içerdiğinden [color] uygulanmaz.
class SandikLogo extends StatelessWidget {
  final double size;
  final Color? color;
  final bool withBackground;

  const SandikLogo({
    super.key,
    this.size = 32,
    this.color,
    this.withBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final svg = SvgPicture.asset(
      'assets/images/sandik_logo.svg',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    if (!withBackground) return svg;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Sandik.surface2,
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: svg,
    );
  }
}

/// Tüm ekranlarda kullanılan standart logout butonu.
/// Tasarım dili: kırmızı/loss tonu, 36×36 rounded icon box — ProfileScreen'deki
/// _ActionIcon ile aynı görsel dil.
///
/// [onPressed] Future döner (onay + oturum kapatma isteği): tek yükleniyor
/// davranışı (2026-10-08) gereği düğme [SandikAsyncTap] ile iş bitene kadar
/// kilitli kalır ve ikonun yerinde gösterge döner — çıkış isteği yavaşken
/// ikinci dokunuş ikinci onay diyaloğunu açmasın.
class SandikLogoutButton extends StatelessWidget {
  final Future<void> Function() onPressed;
  final bool disabled;

  /// Metinli tam genişlik satır ("Çıkış yap"): Profil listesinin sonunda
  /// (Ar-Ge 1 Kas 20:45 #3). Yıkıcı eylem başlıkta, dişlinin yanında
  /// yanlış dokunuşa açıktı; iOS kalıbı listenin sonu, metinle.
  final bool satir;

  const SandikLogoutButton({
    super.key,
    required this.onPressed,
    this.disabled = false,
    this.satir = false,
  });

  @override
  Widget build(BuildContext context) {
    // Demoda çizilmez: örnek portföy bir oturum değil, çıkılacak hesap yok.
    // Eskiden basınca "çıkmak istediğine emin misin?" sorup ardından
    // "hesap oluştur" sayfası açıyordu (2026-09-29 emülatör testi 2, #2).
    // Demodan çıkış şeridin X'i ve geri tuşu.
    if (DemoModu.aktif) return const SizedBox.shrink();
    final color = disabled
        ? Sandik.loss.withValues(alpha: 0.35)
        : Sandik.loss;
    return SandikAsyncTap(
      onTap: disabled ? null : onPressed,
      // Kutu `zemin`de: çıkış sürerken çerçeve yerinde, ikonun yerinde
      // gösterge.
      zemin: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: SandikRadius.mdAll,
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Semantics(
        button: true,
        label: context.l10n.signOutAction,
        child: satir
            ? ExcludeSemantics(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(minHeight: SandikTouch.min),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: SandikSpace.md, vertical: SandikSpace.sm),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded,
                            color: color, size: SandikOlcu.ikon),
                        const SizedBox(width: SandikSpace.sm),
                        Flexible(
                          child: Text(
                            context.l10n.signOutAction,
                            style: context.t.bodyLarge?.copyWith(
                                color: color, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : SizedBox(
                width: SandikTouch.min,
                height: SandikTouch.min,
                child: Center(
                  child: Icon(Icons.logout_rounded, color: color, size: 20),
                ),
              ),
      ),
    );
  }
}

/// Standart kart kabuğu — yüzey + köşe + saç teli kenar.
///
/// **Neden gerekli:** denetimde (2026-08-10) 64 kart kabuğunun elle
/// kurulduğu, 13 farklı varyasyona dağıldığı görüldü. Ama dağılım rastgele
/// değildi — 24+13 kullanım (%58) tek bir şekle aitti ve kenar tanımlarının
/// 18'i birebir `context.c.hairline` idi.
///
/// Elle kurmanın bedeli soyut değil: "başlık + sayaç rozeti" taşma hatası
/// `asset_detail_screen`'de düzeltildikten sonra `portfolio_performance_screen`'de
/// **yeniden yazıldı**, çünkü paylaşılan bir kabuk yoktu.
///
/// Bu widget yalnızca **düz** kartı kapsar. Seçim/hata/vurgu gibi durum
/// bildiren kenarlar (11 kullanım) bilinçli varyasyondur; onlar `Container`
/// ile kurulmaya devam eder — hepsini tek API'ye sıkıştırmak parametre
/// çorbası üretirdi.
class SandikCard extends StatelessWidget {
  const SandikCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(SandikSpace.md),
    this.elevated = false,
    this.bordered = true,
    this.radius,
    this.shadowed = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Seviye 2 yüzey (`surface2`) — hero kart için.
  final bool elevated;

  /// Saç teli kenar. Kartlar üst üste bindiğinde ayrım için gerekir;
  /// zemine gömülü bloklarda kapatılabilir.
  final bool bordered;

  /// Varsayılan [SandikRadius.lg]: kartın köşesi (şartname 2026-12-26).
  final double? radius;

  /// Tema gölgesi (`context.c.cardShadow`). Dark'ta liste boştur (yükseklik
  /// orada `surface2` tonuyla kurulur), light'ta beyaz kartı zeminden ayırır.
  ///
  /// Neden parametre (SandikCard ikinci tur, 2026-10-08): gölgeli kartlar
  /// (ilk varlık vitrini kutuları) kabuğun geri kalanıyla birebir aynıydı;
  /// tek fark bu satır için `Container`'a dönmek, "kart nasıl görünür"
  /// kararını yine iki yere bölerdi. Varsayılan kapalı — mevcut çağıranlar
  /// değişmez.
  final bool shadowed;

  /// Verilirse kart dokunulabilir olur. Dokunma hedefi HIG #37 gereği
  /// en az 44pt olmalı; kart zaten bundan büyüktür.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: elevated ? context.c.surface2 : context.c.surface1,
        borderRadius: BorderRadius.circular(radius ?? SandikRadius.lg),
        border: bordered ? Border.all(color: context.c.hairline) : null,
        boxShadow: shadowed ? context.c.cardShadow : null,
      ),
      child: child,
    );
    if (onTap == null) return box;
    return SandikTappable(
        onTap: onTap, soluk: true, haptic: SandikHaptic.none, child: box);
  }
}

/// Alt sayfa tutamacı — uygulamanın TEK tutamacı.
///
/// On beş sheet kendi tutamacını elle çiziyordu: üç genişlik (36/38/40),
/// dört renk (text20, text36, overlay, hairline), üç köşe değeri. Aynı jest
/// (aşağı çek, kapat) her sayfada biraz farklı görünüyordu (animasyon
/// denetimi 2026-10-01). 36×4, `text36`: iki temada da okunur ama baskın
/// değil.
///
/// Sheet standardından (2026-11-06) beri tutamacı [showSandikSheet]'in kabuğu
/// çizer; bu sınıf yalnız şeffaf zeminli, kendi şeklini çizen sayfalar için
/// doğrudan kullanılır (`sheet_standardi_test` kullanım sayısını kilitler).
/// Kabuk tutamaç çizerken içerikte kalan bir kopya boş döner: çift tutamaç
/// olamaz.
class SandikTutamac extends StatelessWidget {
  const SandikTutamac({super.key}) : _kabuktan = false;
  const SandikTutamac._kabuk() : _kabuktan = true;

  final bool _kabuktan;

  @override
  Widget build(BuildContext context) {
    if (!_kabuktan &&
        context.getInheritedWidgetOfExactType<_KabukTutamaciVar>() != null) {
      return const SizedBox.shrink();
    }
    return Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: context.c.text36,
        borderRadius: BorderRadius.circular(SandikOlcu.cizgi),
      ),
    );
  }
}

/// Liste satırının 36 pt ikon kutusu: Ayarlar karoları ve Profil'in tek
/// satırları (Zekât, ortak portföy, hedef, halka arz) aynı kutuyu kullanır.
///
/// Neden ortak: aynı sayfada iki satır dili vardı (çıplak 22 pt amber ikon
/// ile 36 pt kutu); satırlar birbirinden kopuk okunuyordu (Ar-Ge 23 Kas
/// 0203 #5, unslop "same icon box width in every row"). Zemin ikon renginin
/// %10'u: `overlay` açık temada görünmüyordu (beyaz kutu), bu yüzden renk
/// metin renginden türer. [renk] verilmezse `text90`; yıkıcı karo `loss`.
class SandikIkonKutusu extends StatelessWidget {
  const SandikIkonKutusu(this.icon, {super.key, this.renk});

  final IconData icon;
  final Color? renk;

  @override
  Widget build(BuildContext context) {
    final r = renk ?? context.c.text90;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: r.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(SandikRadius.md),
      ),
      child: Icon(icon, color: r, size: SandikOlcu.ikon),
    );
  }
}

/// Bölüm başlığı + isteğe bağlı sayaç rozeti.
///
/// **Neden gerekli:** bu desen elle yazıldığında taşıyor. Aynı hata iki
/// ekranda ayrı ayrı ortaya çıktı:
/// - `asset_detail_screen` "TEKNİK ANALİZ" (TECHNICAL_DEBT.md'de kayıtlı)
/// - `portfolio_performance_screen` "TEKNİK SİNYALLER" (1.5×'te 61px,
///   3×'te 415px taşıyordu)
///
/// Sebep her ikisinde de aynı: başlık `Flexible` değil, büyük metin
/// ayarında genişleyip rozeti dışarı itiyor. Burada başlık daima esnek ve
/// kısaltılabilir; rozet sabit kalır.
class SandikSectionHeader extends StatelessWidget {
  const SandikSectionHeader({
    super.key,
    required this.title,
    this.count,
    this.trailing,
    this.minHeight,
  });

  final String title;

  /// Verilirse başlık satırı en az bu boyda (ör. `SandikTouch.min`).
  ///
  /// Neden (2026-11-11): arama, takibe alma ve banka seçicide üç ayrı
  /// `_Baslik` klonu vardı; ikisi bu başlığı 44pt'lik kutuya sarıyordu
  /// ("Tümü (n)" eylemli grupla eylemsiz grup arasında satır aralığı
  /// zıplamasın), üçüncüsü kendi küçük/w700 metnini yazıyordu. Boy burada
  /// parametre; klon yeniden doğmasın diye `tasarim_dili_test` sayar.
  final double? minHeight;

  /// Verilirse başlığın yanında amber rozet gösterilir.
  final int? count;

  /// Sağa yaslanan aksiyon (ör. "Ayarla" bağlantısı).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final satir = Row(
      children: [
        // Sağda eylem varsa başlık kalan yeri DOLDURUR: eskiden `Flexible`
        // + `Spacer` alanı ikiye bölüyor, eylem satırın ortasında kalıyordu
        // (arama ekranı "Tümü (n)", 2026-09-28).
        Flexible(
          fit: trailing != null ? FlexFit.tight : FlexFit.loose,
          // Cümle düzeni, w600, harf aralığı yok (yasin 5 Kas 2026, unslop
          // raporu madde 1; iOS Ayarlar/Cüzdan bölüm başlığı). Eskiden
          // BÜYÜK HARF + w800 + 1.2 harf aralığıydı: her başlık bağırıyor,
          // "AI şablonu" okunuyordu. Metinler .arb'da cümle düzeninde.
          child: Text(
            title,
            style: context.t.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: context.c.text58,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: SandikSpace.sm),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: SandikSpace.sm, vertical: SandikSpace.xs),
            decoration: BoxDecoration(
              color: context.c.amberFill.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(SandikRadius.sm),
            ),
            child: Text(
              '$count',
              style: context.t.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: context.c.amberText,
              ),
            ),
          ),
        ],
        if (trailing != null) trailing!,
      ],
    );
    final h = minHeight;
    return h == null
        ? satir
        : ConstrainedBox(
            constraints: BoxConstraints(minHeight: h), child: satir);
  }
}

/// Tam ekran açılış/yükleme karesi — ekranın tam ortasında tek işaret.
///
/// Zemin moda duyarlıdır ([SandikPalette.background]). İşaret vektördür
/// ([YuklemeIsareti], 2026-09-24): eski GIF 2,8 kat büyütülünce kenarı
/// bulanık bant + köşeleri basamak oluyordu (gerekçe `yukleme_isareti.dart`).
///
/// **Tek tip açılış (yasin 2026-11-15).** Sistemin açılış görseli, bu kare
/// ve kilit ekranı ([LockScreen]) aynı işareti aynı boyda, aynı noktada
/// çizer ([YuklemeIsareti.acilis]); Face ID'li ve Face ID'siz kullanıcı
/// aynı açılışı görür. Önceden işaretin altında "sandık" yazısı vardı ve
/// sütun ortalandığı için işaret yukarı kayıktı; sistem görseli (ortada
/// uygulama simgesi) ile ilk Flutter karesi arasında görsel zıplıyordu.
/// Yazı kalktı: kare sade, marka işaretin kendisi.
///
/// [alt] işareti KAYDIRMADAN altta durur (kilit ekranının düğmeleri):
/// işaret her zaman ekranın ortasında kalır.
class SandikLoadingScreen extends StatelessWidget {
  const SandikLoadingScreen({super.key, this.alt, this.isaretEtiketi});

  /// Ekranın altında, güvenli alan içinde duran içerik; null = yok.
  final Widget? alt;

  /// İşaretin erişilebilirlik etiketi (kilit ekranı "sandık kilitli" der).
  final String? isaretEtiketi;

  @override
  Widget build(BuildContext context) {
    final isaret = Center(
      child: Semantics(
        label: isaretEtiketi,
        image: isaretEtiketi != null,
        excludeSemantics: true,
        child: const YuklemeIsareti.acilis(),
      ),
    );
    final scaffold = Scaffold(
      backgroundColor: context.c.background,
      body: alt == null
          ? isaret
          : Stack(
              children: [
                Positioned.fill(child: isaret),
                Positioned.fill(
                  child: SafeArea(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: alt,
                    ),
                  ),
                ),
              ],
            ),
    );

    // Durum çubuğu ikonları splash zemininin TERSİ olmalı. Bu, AppBar'ı
    // olmayan tek tam ekran — Material'ın kendi `systemOverlayStyle`
    // mekanizması burada devreye girmediği için elle bildiriyoruz.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.isLight
          ? SystemUiOverlayStyle.dark // açık zemin → koyu ikon
          : SystemUiOverlayStyle.light, // koyu zemin → açık ikon
      child: scaffold,
    );
  }
}
