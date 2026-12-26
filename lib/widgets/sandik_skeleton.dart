import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/l10n.dart';
import '../theme/sandik.dart';

/// İçerik biçimli yükleme yer tutucusu (iskelet).
///
/// 2026-09 denetimi: uygulamada sıfır skeleton, 23 spinner sitesi vardı.
/// Finans panosunda ortada dönen bir halka "bozuk" okunur; içeriğin
/// geleceği yerde soluk bloklar ise "geliyor" der ve yerleşim zıplamaz.
///
/// Hareket: opaklık 0,6 ↔ 1 arasında yumuşak nabız. Sistem "hareketi
/// azalt" açıksa nabız YOK — sabit blok (`MediaQuery.disableAnimationsOf`).
/// Shimmer (kayan parlama) bilerek seçilmedi: bir paket daha ve koyu yeşil
/// zeminde amber parlama gürültü yapıyordu.
class SandikSkeleton extends StatefulWidget {
  const SandikSkeleton({
    super.key,
    this.width,
    this.height = 14,
    this.radius = SandikRadius.sm,
  });

  /// Tam genişlik için `null`.
  final double? width;
  final double height;
  final double radius;

  @override
  State<SandikSkeleton> createState() => _SandikSkeletonState();
}

class _SandikSkeletonState extends State<SandikSkeleton>
    with SingleTickerProviderStateMixin {
  // Tek yönlü 0→1 döngü + üçgen eğri (2026-10-20 hareket denetimi): her
  // blok kendi saatiyle `repeat(reverse: true)` atınca farklı karelerde
  // kurulan bloklar faz kayıyor, liste "dalgalı gürültü" gibi okunuyordu.
  // Başlangıç değeri duvar saatinden türer → aynı ekrandaki bütün bloklar
  // aynı fazda. Ayrı bir paylaşılan denetleyici gerekmez.
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: SandikMotion.nabiz,
  );
  late final Animation<double> _alpha = _ctrl
      .drive(CurveTween(curve: const _Ucgen()))
      .drive(Tween<double>(begin: _enSonuk, end: 1));

  /// Nabzın alt sınırı. Aralık 0,45 ↔ 0,9'dan daraltıldı (arayüz denetimi
  /// 2026-11-10): iki katlık parlaklık salınımı yükleme ekranını "yanıp
  /// sönüyor" gibi okutuyordu.
  static const double _enSonuk = 0.6;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.stop();
      // Üçgen eğri 0,5'te TEPE yapar: eskiden hareketi azalt açıkken blok en
      // parlak karede sabitleniyordu. 0,25 = aralığın ortası.
      _ctrl.value = 0.25;
    } else if (!_ctrl.isAnimating) {
      final dongu = SandikMotion.nabiz.inMilliseconds;
      _ctrl.value =
          (DateTime.now().millisecondsSinceEpoch % dongu) / dongu;
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.c.hairline;
    // FadeTransition (animasyon denetimi, 2026-09-30): eskiden
    // AnimatedBuilder + Opacity her karede bloğu yeniden kuruyor ve ayrı bir
    // çizim katmanı (saveLayer) açıyordu; yükleme listesinde onlarca blok
    // aynı anda nabız attığı için yükleme sırasında kaydırma takılıyordu.
    // FadeTransition saydamlığı bileşik katmanda uygular, build yok.
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _alpha,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            // hairline zaten yarı saydam; iki kat üst üste bloğu belirginleştirir.
            // Zemin de YARI SAYDAM olmalı (arayüz denetimi 2026-11-10): eskiden
            // `color.withValues(alpha: 1)` üstüne karıştırılıyordu; opak zemine
            // karışan renk opak çıkar, blok koyu temada tam beyaz, açık temada
            // neredeyse siyah oluyordu ("shimmer" şikâyeti).
            color: iskeletRengi(color),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

/// İskelet bloğunun rengi: ince çizgi tonunun iki katı, hâlâ yarı saydam.
/// Testten de okunur (`iskelet_rengi_test`): blok hiçbir temada opak olmaz.
@visibleForTesting
Color iskeletRengi(Color hairline) => Color.alphaBlend(hairline, hairline);

/// Satır listesi iskeleti — sol ikon, iki satır metin, sağda tutar.
class SandikSkeletonList extends StatelessWidget {
  const SandikSkeletonList({
    super.key,
    this.rows = 6,
    this.padding = const EdgeInsets.fromLTRB(SandikSpace.md, SandikSpace.smd, SandikSpace.md, SandikSpace.lg),
  });

  final int rows;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loadingUpper,
      liveRegion: true,
      child: ListView.separated(
        padding: padding,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: rows,
        separatorBuilder: (_, __) => const SizedBox(height: SandikSpace.sm),
        itemBuilder: (_, __) => const _SkeletonRow(),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SandikSpace.md),
      decoration: context.surfaceCard(),
      child: const Row(
        children: [
          SandikSkeleton(width: 40, height: 40, radius: SandikRadius.md),
          SizedBox(width: SandikSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SandikSkeleton(width: 120, height: 14),
                SizedBox(height: SandikSpace.xs),
                SandikSkeleton(width: 72, height: 11),
              ],
            ),
          ),
          SizedBox(width: SandikSpace.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SandikSkeleton(width: 84, height: 14),
              SizedBox(height: SandikSpace.xs),
              SandikSkeleton(width: 48, height: 11),
            ],
          ),
        ],
      ),
    );
  }
}

/// Grafik alanı iskeleti — başlık satırı + gövde + eksen etiketleri.
class SandikSkeletonChart extends StatelessWidget {
  const SandikSkeletonChart({super.key, this.height = 260});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.grafikYukleniyor,
      liveRegion: true,
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SandikSkeleton(width: 140, height: 16),
            const SizedBox(height: SandikSpace.sm),
            const Expanded(
              child: SandikSkeleton(height: double.infinity, radius: SandikRadius.md),
            ),
            const SizedBox(height: SandikSpace.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                5,
                (_) => const SandikSkeleton(width: 36, height: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// İskeletten içeriğe (ya da boştan doluya) geçiş: çapraz solma + yükseklik
/// akışı.
///
/// ## Neden (yasin, 2026-10-14: "keskin oldu")
/// Frankfurt'a geçişle istekler kısaldı; eskiden yavaş yanıtın arkasında
/// kalan sert geçişler göründü. İskelet TEK KAREDE gidip içerik birden
/// geliyordu; içerik iskeletten uzunsa altındaki her şey aynı karede
/// aşağı zıplıyordu. Burada iskelet [SandikMotion.exit] ile hızla söner,
/// içerik [SandikMotion.enter] ile belirir, aradaki boy farkı
/// [SandikMotion.move] ile akar. Süre [SandikMotion.surface]: bir yüzeyin
/// gelişi; hızlı ağda bile göz geçişi okuyabilsin ama beklemesin.
///
/// Anahtar yalnızca [yukleniyor]: içerik geldikten sonraki yeniden
/// kurulumlar (fiyat tiki, 30 sn'lik tazeleme) solmayı OYNATMAZ — aynı
/// anahtar, Flutter çocuğu yerinde günceller. Canlı fiyat doğruluğuna
/// dokunmaz: yeni rakam ilk karede yazılır, yalnız yüzey değişimi akar.
///
/// Bayraksız (yasin 2026-10-14: "bayrakla çıkmana gerek yok, direkt
/// düzeltme"): hata düzeltmesi sayıldı, herkese açık. Hareketi azalt
/// açıkken HİÇBİR animasyon katmanı kurulmaz: tek kare ve sıfır süreli
/// `AnimatedSize` assert'i doğmaz (`_BoyGecisi` notu, #96).
class SandikYuklemeGecisi extends StatelessWidget {
  const SandikYuklemeGecisi({
    super.key,
    required this.yukleniyor,
    required this.iskelet,
    required this.icerik,
    this.hizalama = Alignment.topCenter,
  });

  final bool yukleniyor;
  final Widget iskelet;

  /// Yalnız [yukleniyor] false iken kurulur.
  final WidgetBuilder icerik;

  /// Boy akışının sabit kenarı; liste/kartta üst kenar sabit kalır.
  final AlignmentGeometry hizalama;

  @override
  Widget build(BuildContext context) => SandikIcerikGecisi(
        anahtar: yukleniyor,
        hizalama: hizalama,
        child: yukleniyor ? iskelet : icerik(context),
      );
}

/// [anahtar] değişince eski içerik söner, yenisi belirir, boy farkı akar
/// [SandikYuklemeGecisi]'nin genel hâli: aynı yüzeyin
/// başka bir sürümüne geçiş — Performans Özet'te dönem/kapsam değişimi.
///
/// Anahtar aynı kaldıkça çocuk yerinde güncellenir (fiyat tiki solma
/// oynatmaz). Hareketi azalt açıkken çocuk
/// doğrudan döner; sıfır süreli `AnimatedSize` kurulmaz (#96).
class SandikIcerikGecisi extends StatelessWidget {
  const SandikIcerikGecisi({
    super.key,
    required this.anahtar,
    required this.child,
    this.hizalama = Alignment.topCenter,
    this.tamEkran = false,
  });

  final Object anahtar;
  final Widget child;
  final AlignmentGeometry hizalama;

  /// `AsyncValue.when(skipLoadingOnReload: true)`'un seçeceği dalın adı —
  /// [anahtar] olarak verilir: yalnız dal değişince solar. Birden çok
  /// değer verilirse ilk "içerik olmayan" kazanır (iç içe `when`).
  static String hal(Iterable<AsyncValue<Object?>> degerler) {
    for (final d in degerler) {
      if (d.hasError) return 'hata';
      if (!d.hasValue) return 'yukleniyor';
    }
    return 'icerik';
  }

  /// Tüm gövdeyi kaplayan geçiş (logo yükleyicisi → sekme gövdesi): boy
  /// akışı yok, iki katman da aynı sıkı kutuyu doldurur. Kaydırılan liste
  /// içinde KULLANILMAZ (sınırsız yükseklikte genişletilemez).
  final bool tamEkran;

  @override
  Widget build(BuildContext context) {
    final sure = SandikMotion.surfaceOf(context);
    if (sure == Duration.zero) return child;
    if (tamEkran) {
      return AnimatedSwitcher(
        duration: sure,
        switchInCurve: SandikMotion.enter,
        switchOutCurve: SandikMotion.exit,
        layoutBuilder: (gelen, gidenler) => Stack(
          fit: StackFit.expand,
          children: [...gidenler, if (gelen != null) gelen],
        ),
        child: KeyedSubtree(key: ValueKey<Object>(anahtar), child: child),
      );
    }
    return AnimatedSize(
      duration: sure,
      curve: SandikMotion.move,
      alignment: hizalama,
      child: AnimatedSwitcher(
        duration: sure,
        switchInCurve: SandikMotion.enter,
        switchOutCurve: SandikMotion.exit,
        // Çıkan katman boyu belirlemez (Positioned): kutu gelenin boyunu
        // alır, fark AnimatedSize'da akar. Varsayılan `Stack` en büyüğünü
        // alıp geçiş bitince tek karede küçülürdü — sertliğin kendisi.
        layoutBuilder: (gelen, gidenler) => Stack(
          alignment: hizalama,
          children: [
            for (final g in gidenler)
              Positioned(left: 0, right: 0, top: 0, child: g),
            if (gelen != null) gelen,
          ],
        ),
        child: KeyedSubtree(key: ValueKey<Object>(anahtar), child: child),
      ),
    );
  }
}

/// Veri gelince beliren kart/şerit: `const SizedBox.shrink()` "henüz yok"
/// demektir, gerçek içerik gelince yükseklik sıfırdan akar ve kart solarak
/// belirir (2026-10-14). Eskiden fon karnesi, para
/// akışı, hacim radarı, alarm şeridi gibi kartlar sağlayıcı yanıtlayınca
/// tek karede araya giriyor, altındaki her şeyi aşağı itiyordu.
///
/// Ayrım `identical(child, const SizedBox.shrink())` ile: sabit örnek
/// tektir, kartların "çizilmez" dalları zaten tam bunu döndürüyor.
class SandikBelirme extends StatelessWidget {
  const SandikBelirme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SandikIcerikGecisi(
        anahtar: identical(child, const SizedBox.shrink()),
        child: child,
      );
}

/// 0→1→0 üçgen, iki yarısı da yumuşak (eski `repeat(reverse: true)` +
/// `easeInOut` ile aynı görünüm, tek yönlü denetleyicide).
class _Ucgen extends Curve {
  const _Ucgen();

  @override
  double transformInternal(double t) =>
      Curves.easeInOut.transform(1 - (2 * t - 1).abs());
}
