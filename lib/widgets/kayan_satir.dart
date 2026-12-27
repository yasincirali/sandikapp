import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/sandik.dart';

/// Yana kayan tek satır (çipler, rozetler) — uygulamadaki TEK yol.
///
/// yasin 2026-12-27 ("pill'lerin en sağında bir gariplik var, bu tarz tüm
/// komponentleri incele"): on iki satır üç ayrı kenar çiziyordu. Eski
/// `HScrollWithFade` sağ uca zemin renginde ok rozeti basıyordu; rozet
/// yalnız ikonu kadar yüksekti ve altındaki amber çip üstten ve alttan
/// taşıyordu. Kimi satır kenarda bıçak gibi kesiliyor, kimi ekranın kenarına
/// akıyordu. Hiçbiri seçili çipi göstermiyordu: "1000 lot" seçiliyken satır
/// baştan açılıyordu.
///
/// Kurallar:
/// 1. **Kenar içeriği soldurur, üstünü örtmez.** Maske içeriğin kendi
///    saydamlığıdır; zemin rengini bilmesi gerekmez, sayfada, kartta ve alt
///    sayfada aynı durur. Sağdaki ok, çipin tamamen solduğu payda durur;
///    altında kutu yok. Ok şart: kenar iki çipin ARASINA denk gelince
///    yarım çip görünmez ve satır bitmiş sanılır (375 pt'de iki süzgeç
///    açıkken "Silinenler" böyle kayboluyordu).
/// 2. **Solma yalnız gizli içerik olan yanda** ve onunla orantılı: satır
///    sona yaklaştıkça açılır, ok söner. Kaydırmayı izlediği için ayrı
///    animasyonu (ve "hareketi azalt" dalı) yok.
/// 3. **Seçili öğe görünür.** Açılışta yerinde, seçim değişince kayarak.
///    Kullanıcı satırı eliyle kaydırdıysa yeni seçime kadar geri çekilmez.
/// 4. Satır, bulunduğu içeriğin kenarında (16) başlar ve biter.
class KayanSatir extends StatefulWidget {
  const KayanSatir({
    super.key,
    required this.children,
    this.secili,
    this.aralik = SandikSpace.sm,
  });

  /// Soldan sağa öğeler; aralarına [aralik] konur (öğe kendi boşluğunu
  /// taşımaz).
  final List<Widget> children;

  /// Seçili öğenin [children] içindeki sırası; yoksa `null` ya da −1
  /// (`indexWhere` sonucu olduğu gibi verilebilir).
  final int? secili;

  final double aralik;

  /// Kenar solmasının eni.
  static const double solma = SandikSpace.lg;

  /// Sağda solmadan sonra oka kalan boş pay (ikonun eni).
  static const double okPayi = SandikSpace.md;

  @override
  State<KayanSatir> createState() => _KayanSatirState();
}

class _KayanSatirState extends State<KayanSatir> {
  final _kaydirma = ScrollController();
  final _satir = GlobalKey();

  /// Sol ve sağ kenarın solma gücü, 0–1.
  final _kenar = ValueNotifier<(double, double)>((0, 0));

  bool _elleKaydirildi = false;

  @override
  void initState() {
    super.initState();
    _sonraGoster(anlik: true);
  }

  @override
  void didUpdateWidget(KayanSatir eski) {
    super.didUpdateWidget(eski);
    if (eski.secili != widget.secili) {
      _elleKaydirildi = false;
      _sonraGoster(anlik: false);
    }
  }

  @override
  void dispose() {
    _kaydirma.dispose();
    _kenar.dispose();
    super.dispose();
  }

  /// Seçilen çipin yeni eni ancak yerleşimden sonra bilinir.
  void _sonraGoster({required bool anlik}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _seciliyiGoster(anlik: anlik);
    });
  }

  void _seciliyiGoster({required bool anlik}) {
    final oge = _seciliKutu();
    if (oge == null || !_kaydirma.hasClients) return;
    final p = _kaydirma.position;
    if (!p.hasContentDimensions) return;

    // `Scrollable.ensureVisible` DEĞİL: o, satırı taşıyan sayfayı da
    // kaydırır; form açılırken sayfa kendi kendine aşağı inerdi.
    final gorunum = RenderAbstractViewport.of(oge);
    // Öğenin solu solma payının hemen sağında / sağı payın hemen solunda.
    final solda = gorunum.getOffsetToReveal(oge, 0).offset - KayanSatir.solma;
    final sagda = gorunum.getOffsetToReveal(oge, 1).offset +
        KayanSatir.solma +
        KayanSatir.okPayi;
    final simdi = p.pixels;
    final double hedef;
    if (sagda > solda) {
      // Çip görünen alana payıyla sığmıyor (dar satır, büyük yazı): başı
      // görünsün, ad baştan okunur.
      hedef = solda;
    } else {
      hedef = simdi.clamp(sagda, solda);
    }
    final son = hedef.clamp(p.minScrollExtent, p.maxScrollExtent);
    if ((son - simdi).abs() < 0.5) return;

    final sure = SandikMotion.stateOf(context);
    if (anlik || sure == Duration.zero) {
      p.jumpTo(son);
    } else {
      p.animateTo(son, duration: sure, curve: SandikMotion.move);
    }
  }

  RenderBox? _seciliKutu() {
    final sira = widget.secili;
    if (sira == null || sira < 0 || sira >= widget.children.length) return null;
    final satir = _satir.currentContext?.findRenderObject();
    if (satir is! RenderFlex) return null;
    var kutu = satir.firstChild;
    for (var i = 0; i < sira && kutu != null; i++) {
      kutu = satir.childAfter(kutu);
    }
    return kutu;
  }

  void _kenariGuncelle(ScrollMetrics m) {
    double guc(double gizli) => (gizli / KayanSatir.solma).clamp(0.0, 1.0);
    _kenar.value = (guc(m.extentBefore), guc(m.extentAfter));
  }

  bool _bildirim(Notification n) {
    switch (n) {
      // Ölçü değişti (ilk yerleşim, büyük yazı, ekran dönüşü, yeni çip):
      // solma bayat kalmaz, seçili çip yeni düzende de görünür kalır.
      case ScrollMetricsNotification(:final metrics):
        _kenariGuncelle(metrics);
        if (!_elleKaydirildi && !_kaydirma.position.isScrollingNotifier.value) {
          _seciliyiGoster(anlik: true);
        }
      case ScrollUpdateNotification(:final metrics, :final dragDetails):
        _kenariGuncelle(metrics);
        if (dragDetails != null) _elleKaydirildi = true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final dolu = context.c.background.withValues(alpha: 1);
    final satir = NotificationListener<Notification>(
      onNotification: _bildirim,
      child: ValueListenableBuilder(
        valueListenable: _kenar,
        builder: (context, kenar, child) => ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (alan) {
            // Yalnız alfa okunur (`dstIn`); rengin kendisi görünmez.
            final (sol, sag) = kenar;
            double oran(double en) => math.min(en / alan.width, 0.5);
            final sagRenk = dolu.withValues(alpha: 1 - sag);
            return LinearGradient(
              colors: [
                dolu.withValues(alpha: 1 - sol),
                dolu,
                dolu,
                sagRenk,
                sagRenk,
              ],
              stops: [
                0,
                oran(KayanSatir.solma),
                1 - oran(KayanSatir.solma + KayanSatir.okPayi),
                1 - oran(KayanSatir.okPayi),
                1,
              ],
            ).createShader(alan);
          },
          child: child,
        ),
        child: SingleChildScrollView(
          controller: _kaydirma,
          scrollDirection: Axis.horizontal,
          child: Row(
            key: _satir,
            spacing: widget.aralik,
            children: widget.children,
          ),
        ),
      ),
    );
    return Stack(
      fit: StackFit.passthrough,
      children: [
        satir,
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: IgnorePointer(
            child: ValueListenableBuilder(
              valueListenable: _kenar,
              builder: (context, kenar, ok) =>
                  Opacity(opacity: kenar.$2, child: ok),
              child: Icon(
                Icons.chevron_right_rounded,
                size: KayanSatir.okPayi,
                color: context.c.text58,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
