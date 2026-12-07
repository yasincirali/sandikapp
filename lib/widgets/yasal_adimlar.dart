import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/yasal_adim_plani.dart';
import '../services/yasal_metin_katalogu.dart';
import '../theme/sandik.dart';
import 'sandik_acilir.dart';
import 'sigan_metin.dart';

/// Belgenin ekrandaki adı — sığan yazım adayları (uzundan kısaya). Adım
/// listesi, bağlantılar ve okuyucu başlığı (`ZorunluMetin.belge`) aynı adı
/// buradan okur.
List<String> yasalBelgeAdaylari(AppLocalizations l, YasalBelge b) =>
    switch (b) {
      YasalBelge.kosullar => [l.yasalBelgeKosullar],
      YasalBelge.gizlilik => [l.yasalBelgeGizlilik],
      YasalBelge.kvkk => [l.yasalBelgeKvkk, l.yasalBelgeKvkkKisa],
      YasalBelge.acikRiza => [l.yasalBelgeAcikRiza],
    };

IconData yasalBelgeIkonu(YasalBelge b) => switch (b) {
      YasalBelge.kosullar => Icons.gavel_rounded,
      YasalBelge.gizlilik => Icons.shield_outlined,
      YasalBelge.kvkk => Icons.privacy_tip_outlined,
      YasalBelge.acikRiza => Icons.public_rounded,
    };

/// Adımın adı — başlıkta ve ekran okuyucu etiketinde aynı metin.
String yasalAdimAdi(AppLocalizations l, YasalAdim a) {
  switch (a.tur) {
    case YasalAdimTuru.yatirimUyarisi:
      return l.yasalBelgeYatirimUyarisi;
    case YasalAdimTuru.acikRiza:
      return l.yasalBelgeAcikRiza;
    case YasalAdimTuru.kutu:
      if (a.guncellenenler.isEmpty) return l.yasalAdimKutuBaslik;
      final adlar = [
        for (final b in a.guncellenenler) yasalBelgeAdaylari(l, b).first,
      ];
      final liste = adlar.length == 1
          ? adlar.single
          : l.yasalAdimListeVe(
              adlar.sublist(0, adlar.length - 1).join(', '), adlar.last);
      return l.yasalAdimGuncellendi(liste);
  }
}

/// Kayıt ekranının ve yeniden onay kapısının ORTAK onay listesi. İki ekran
/// aynı bileşeni çizer — iki ayrı görünüş olmasın.
///
/// ## Sade düzen (yasin 2026-12-07: "doküman onaylama adımlarını daha sade
/// ve kolaylaştıralım")
/// GA (30 gün): kayıt formunu açan 336 kişiden 8'i `sign_up`'a ulaştı;
/// "metni oku" ve "onay ver" uyarılarına 47-58 kişi takıldı. Eski düzen
/// (2026-10-05, seçenek "C · Adım adım") numaralı adımlardı: sıradaki
/// adımın kutusu işaretlenmeden sonrakinin kutusu GÖRÜNMÜYORDU, kullanıcı
/// kaç şey istendiğini ancak tek tek işaretledikçe öğreniyordu; her adımda
/// açıklama, "Metni oku" satırı ve kutu ayrı ayrı duruyordu.
/// Şimdi: tek kartta, hepsi baştan görünür, her onay TEK satır — kutu ve
/// belgesinin adını bağlantı olarak taşıyan bir cümle. Sıra kilidi yok.
///
/// ## Değişmeyenler (hukuki)
/// - Üç onay yine AYRI kutu: Açık Rıza başka beyanla paketlenmez
///   (KVKK m.5(1)); "Hepsini onayla" düğmesi bu yüzden YOK.
/// - Kutu cümlesi (`kayit_tek_kutu`, [YasalMetinKatalogu.tekKutuCumlesi])
///   ve onay kaydı aynı (`KayitOnayBaglami`, `kapiOgeleri`); sürüm
///   artmaz, kimse yeniden onay kapısına düşmez.
/// - Metinler bağlantıdan salt okunur açılır (okuma şartı 2026-11-20'de
///   kalktı); açılış `belge_acildi` kanıt notu olarak yazılır.
///
/// ## Erişilebilirlik
/// Her satır tek düğüm: işaretli/işaretsiz durumu + cümle; cümledeki belge
/// adı ayrı bağlantı düğümü ([YasalIsaretSatiri]).
class YasalAdimListesi extends StatefulWidget {
  const YasalAdimListesi({
    super.key,
    required this.plan,
    required this.baslik,
    required this.onaylananlar,
    required this.kutuIsaretli,
    required this.kutu,
    required this.onOku,
    required this.onOnayDegistir,
    required this.onBelgeAc,
    this.acilanlar = const {},
    this.hata,
  });

  final YasalAdimPlani plan;
  final String baslik;

  /// Kutusuyla onaylanan metinler (`YasalTur`: uyarı, Açık Rıza).
  final Set<String> onaylananlar;
  final bool kutuIsaretli;

  /// Kutu satırı — `YasalOnayKutusu`.
  final Widget kutu;

  /// Uyarı / Açık Rıza metnini salt okunur açar.
  final ValueChanged<YasalAdimTuru> onOku;

  /// Satırın kutusu işaretlendi ya da işareti kaldırıldı.
  final ValueChanged<YasalAdimTuru> onOnayDegistir;

  /// Bilgi amaçlı belgeyi salt okunur açar.
  final ValueChanged<YasalBelge> onBelgeAc;

  /// Bağlantıyla açılan metinler (`YasalTur`) — "Açıldı" izi.
  final Set<String> acilanlar;

  /// Verilirse kart kırmızı çerçeve alır, işaretsiz satırların kutusu
  /// kırmızıdır ve metin satırların altında yazar.
  final String? hata;

  @override
  State<YasalAdimListesi> createState() => _YasalAdimListesiState();
}

class _YasalAdimListesiState extends State<YasalAdimListesi> {
  bool _digerAcik = false;

  late final TapGestureRecognizer _uyariBag = TapGestureRecognizer()
    ..onTap = () => widget.onOku(YasalAdimTuru.yatirimUyarisi);
  late final TapGestureRecognizer _rizaBag = TapGestureRecognizer()
    ..onTap = () => widget.onOku(YasalAdimTuru.acikRiza);

  @override
  void dispose() {
    _uyariBag.dispose();
    _rizaBag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final plan = widget.plan;
    final hata = widget.hata;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: SandikMotion.stateOf(context),
          curve: SandikMotion.enter,
          padding: const EdgeInsets.all(SandikSpace.md),
          decoration: BoxDecoration(
            color: hata != null
                ? context.c.loss.withValues(alpha: 0.08)
                : context.c.surface1,
            borderRadius: SandikRadius.mdAll,
            border: Border.all(
              color: hata != null
                  ? context.c.loss.withValues(alpha: 0.5)
                  : context.c.hairline,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  widget.baslik,
                  style: context.t.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.c.text90,
                  ),
                ),
              ),
              for (final a in plan.adimlar) ...[
                const SizedBox(height: SandikSpace.smd),
                _satir(context, a),
              ],
              if (hata != null) ...[
                const SizedBox(height: SandikSpace.smd),
                Text(
                  hata,
                  style: context.t.bodySmall?.copyWith(color: context.c.loss),
                ),
              ],
            ],
          ),
        ),
        if (plan.digerBelgeler.isNotEmpty) ...[
          const SizedBox(height: SandikSpace.sm),
          _digerBelgeler(context),
        ],
        // Belgeler yalnız Türkçe (çevirisi hukuk işi); İngilizce arayüzde
        // bunu baştan söyle.
        if (l.localeName != 'tr') ...[
          const SizedBox(height: SandikSpace.sm),
          Text(
            l.yasalBelgelerTurkce,
            style: context.t.bodySmall?.copyWith(color: context.c.text36),
          ),
        ],
      ],
    );
  }

  /// Belge adı cümlenin içinde bağlantı: `{belge}` yer tutucusu ayraçla
  /// bölünür (kutu cümlesindeki [YasalKutuBaglantilari] deseni).
  InlineSpan _baglantiliCumle(BuildContext context,
      String Function(String) cumle, String ad, TapGestureRecognizer tanima) {
    const ayrac = '\u0001';
    final ham = cumle(ayrac);
    final i = ham.indexOf(ayrac);
    final baglanti = TextStyle(
      color: context.c.amberText,
      decoration: TextDecoration.underline,
      decorationColor: context.c.amberText,
    );
    return TextSpan(children: [
      if (i > 0) TextSpan(text: ham.substring(0, i)),
      TextSpan(text: ad, style: baglanti, recognizer: tanima),
      if (i + 1 < ham.length) TextSpan(text: ham.substring(i + 1)),
    ]);
  }

  Widget _satir(BuildContext context, YasalAdim a) {
    final l = context.l10n;
    if (a.tur.okunur) {
      final riza = a.tur == YasalAdimTuru.acikRiza;
      final isaretli = widget.onaylananlar.contains(a.tur.anahtar);
      final cumle = riza ? l.yasalSadeRizaCumle : l.yasalSadeUyariCumle;
      final ad = riza ? l.yasalBelgeAcikRiza : l.yasalBelgeYatirimUyarisi;
      return YasalIsaretSatiri(
        key: ValueKey('yasal-satir-${a.tur.name}'),
        isaretli: isaretli,
        metin: cumle(ad),
        span: _baglantiliCumle(
            context, cumle, ad, riza ? _rizaBag : _uyariBag),
        hata: widget.hata != null && !isaretli,
        onToggle: () => widget.onOnayDegistir(a.tur),
      );
    }
    // Kutu. Kapıda güncellenen belge varsa kısa açıklama + bağlantısı
    // kutunun üstünde (okumak zorunlu değil).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (a.guncellenenler.isNotEmpty) ...[
          // "Kullanım Koşulları güncellendi": kapıda neyin değiştiği
          // kutudan önce tek satırda.
          Text(
            yasalAdimAdi(l, a),
            style: context.t.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600, color: context.c.text90),
          ),
          const SizedBox(height: SandikSpace.xxs),
          Text(
            a.guncellenenler.contains(YasalBelge.kosullar)
                ? l.yasalAdimKosulGuncelAciklama
                : l.yasalAdimBilgiGuncelAciklama,
            style: context.t.bodySmall
                ?.copyWith(color: context.c.text58, height: 1.45),
          ),
          for (final b in a.guncellenenler)
            _BelgeBaglantisi(
              belge: b,
              acildi: widget.acilanlar.contains(b.tur),
              onTap: () => widget.onBelgeAc(b),
            ),
          const SizedBox(height: SandikSpace.xs),
        ],
        widget.kutu,
      ],
    );
  }

  Widget _digerBelgeler(BuildContext context) {
    final l = context.l10n;
    final belgeler = widget.plan.digerBelgeler;
    return SandikCard(
      padding: const EdgeInsets.symmetric(horizontal: SandikSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _digerAcik,
            child: SandikTappable(
              soluk: true,
              haptic: SandikHaptic.none,
              scale: 0.99,
              onTap: () => setState(() => _digerAcik = !_digerAcik),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: SandikTouch.min),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: SandikSpace.sm),
                        child: Text(
                          l.yasalAdimDigerBelgeler(belgeler.length),
                          style: context.t.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: context.c.text58,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: SandikSpace.sm),
                    SandikAcilirOk(
                      acik: _digerAcik,
                      child: Icon(Icons.expand_more_rounded,
                          size: 20, color: context.c.text36),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SandikAcilir(
            acik: _digerAcik,
            child: Padding(
              padding: const EdgeInsets.only(bottom: SandikSpace.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final b in belgeler)
                    _BelgeBaglantisi(
                      belge: b,
                      acildi: widget.acilanlar.contains(b.tur),
                      onTap: () => widget.onBelgeAc(b),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bilgi amaçlı belge bağlantısı — salt okunur açılır; açıldıysa hafif
/// "Açıldı" izi (onay değil: `belge_acildi` kanıt notu).
class _BelgeBaglantisi extends StatelessWidget {
  _BelgeBaglantisi({
    required YasalBelge belge,
    required this.acildi,
    required this.onTap,
  })  : ikon = yasalBelgeIkonu(belge),
        belge = belge;

  final YasalBelge belge;
  final IconData ikon;
  final bool acildi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Semantics(
      button: true,
      child: SandikTappable(
        soluk: true,
        haptic: SandikHaptic.none,
        scale: 0.98,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SandikTouch.min),
          child: Row(
            children: [
              Icon(ikon, size: 18, color: context.c.amberText),
              const SizedBox(width: SandikSpace.smd),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: SandikSpace.xs),
                  child: SiganMetin(
                    yasalBelgeAdaylari(l, belge),
                    style: context.t.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.c.amberText,
                    ),
                  ),
                ),
              ),
              if (acildi) ...[
                const SizedBox(width: SandikSpace.sm),
                Text(
                  l.yasalBelgeAcildi,
                  style:
                      context.t.bodySmall?.copyWith(color: context.c.text36),
                ),
              ],
              const SizedBox(width: SandikSpace.xs),
              Icon(Icons.chevron_right_rounded,
                  size: 18, color: context.c.text36),
            ],
          ),
        ),
      ),
    );
  }
}

/// Yasal onay kutusunun işaret satırı — kayıttaki tek kutu
/// (`YasalOnayKutusu`) ve uyarı / Açık Rıza adımlarının kutusu aynı çizimi
/// kullanır (2026-11-20). Satırın tamamı dokunma alanıdır, en az
/// [SandikTouch.min] yüksek.
///
/// Erişilebilirlik (2026-10-05): kutu kendi çizimimiz; durumunu ekran
/// okuyucuya bildirmezse TalkBack/VoiceOver onu kutu olarak okumaz ve yasal
/// onay sesle verilemez. Cümledeki belge bağlantıları ([span]) ayrı düğüm
/// olarak kalır (container).
class YasalIsaretSatiri extends StatelessWidget {
  const YasalIsaretSatiri({
    super.key,
    required this.isaretli,
    required this.metin,
    required this.onToggle,
    this.span,
    this.hata = false,
  });

  final bool isaretli;
  final String metin;

  /// Bağlantılı cümle; verilirse [metin] yerine çizilir.
  final InlineSpan? span;
  final bool hata;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final stil = context.t.titleSmall?.copyWith(
      color: hata ? context.c.loss : context.c.text58,
    );
    return Semantics(
      container: true,
      checked: isaretli,
      onTap: onToggle,
      child: GestureDetector(
        onTap: onToggle,
        behavior: HitTestBehavior.opaque,
        // Kare 26 px, çerçevesi amber (eskiden 22 px, `text36` gri çerçeve:
        // koyu temada zemine karışıyordu — kullanıcı geri bildirimi
        // 2026-10-05).
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SandikTouch.min),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: SandikMotion.stateOf(context),
                curve: SandikMotion.enter,
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: isaretli
                      ? context.c.amberText
                      : context.c.amberText.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(SandikRadius.sm),
                  border: Border.all(
                    color: hata && !isaretli
                        ? context.c.loss
                        : context.c.amberText,
                    width: 2,
                  ),
                ),
                child: isaretli
                    ? Icon(Icons.check_rounded,
                        size: 18, color: context.c.onAmber)
                    : null,
              ),
              const SizedBox(width: SandikSpace.smd),
              Expanded(
                child: span != null
                    ? Text.rich(span!, style: stil)
                    : Text(metin, style: stil),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
