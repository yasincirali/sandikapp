import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/asset.dart';
import '../providers/portfoy_provider.dart';
import '../screens/paywall_screen.dart';
import '../services/analytics_service.dart';
import '../theme/sandik.dart';
import '../utils/tr_format.dart';
import 'sandik_async_button.dart';
import 'sandik_segment.dart';
import '../services/ozellik_olcumu.dart';

/// "Ne kadarı aktarılsın?" — pozisyon taşımanın miktar adımı (0136).
///
/// ## Neden ayrı adım, neden "Tamamı" varsayılan
/// Taşı bugün pozisyonun tamamını geçmişiyle taşıyor ve Premium değil;
/// kısmi aktarım Premium (yasin 2026-10-10). Varsayılan "Tamamı" olunca
/// ücretsiz kullanıcı için akış eskisiyle aynı kalır (bir dokunuş fazlası),
/// Premium kullanıcı "Bir kısmı"na geçip miktar yazar. Kilitliyken
/// "Bir kısmı" paywall'ı açar, seçim değişmez.
///
/// Kısmi aktarım "klon" değildir: aynı varlık iki portföyde birden SAYILMAZ,
/// toplam değişmez (klon toplamı iki kez sayardı — kullanıcıya bu yüzden
/// önerilmedi).
///
/// [aktar] miktarı alır (tamamı = [toplam]); hata yönetimi çağıranda.
/// Düğme `SandikAsyncButton`: istek bitene kadar sayfa açık kalır.
Future<void> showKismiAktarimSayfasi(
  BuildContext context, {
  required Asset gorunum,
  required double toplam,
  required String kaynakAdi,
  required String hedefAdi,
  required Future<bool> Function(double miktar) aktar,
}) {
  OzellikOlcumu.say(Ozellik.kismiAktarim);
  return showSandikSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(SandikRadius.lg)),
      ),
      builder: (_) => KismiAktarimIcerik(
        gorunum: gorunum,
        toplam: toplam,
        kaynakAdi: kaynakAdi,
        hedefAdi: hedefAdi,
        aktar: aktar,
      ),
    );
}

/// Sayfanın gövdesi — açık sınıf: görsel önizleme testi sayfasız çizer.
class KismiAktarimIcerik extends ConsumerStatefulWidget {
  const KismiAktarimIcerik({
    super.key,
    required this.gorunum,
    required this.toplam,
    required this.kaynakAdi,
    required this.hedefAdi,
    required this.aktar,
    this.ilkKismi = false,
  });

  final Asset gorunum;
  final double toplam;
  final String kaynakAdi;
  final String hedefAdi;
  final Future<bool> Function(double miktar) aktar;

  /// Önizleme için "Bir kısmı" açık başlat.
  final bool ilkKismi;

  @override
  ConsumerState<KismiAktarimIcerik> createState() => _KismiAktarimIcerikState();
}

class _KismiAktarimIcerikState extends ConsumerState<KismiAktarimIcerik> {
  late bool _kismi = widget.ilkKismi;
  final _ctrl = TextEditingController();
  String? _hata;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// Önizlemenin miktarı: Tamamı'nda hepsi, Bir kısmı'nda yazılan (geçersizse
  /// 0 — önizleme uydurmaz).
  double get _giden {
    if (!_kismi) return widget.toplam;
    final v = parseTrNumber(_ctrl.text);
    if (v == null || v <= 0 || v > widget.toplam) return 0;
    return v;
  }

  void _oranla(double oran) {
    final v = widget.toplam * oran;
    _ctrl.text = fmtNum(v, digits: v == v.roundToDouble() ? 0 : 2);
    setState(() => _hata = null);
  }

  String _miktar(double v) =>
      widget.gorunum.miktarMetni(v, (d, n) => fmtNum(d, digits: n));

  /// Kullanıcının yazdığı miktar; geçersizse `null` ve hata yazısı.
  double? _okunan() {
    final v = parseTrNumber(_ctrl.text);
    if (v == null || v <= 0 || v > widget.toplam) {
      setState(() =>
          _hata = context.l10n.portfoyAktarGecersiz(_miktar(widget.toplam)));
      return null;
    }
    return v;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final kilitli = ref.watch(portfoyPremiumKilitliProvider);
    final hp = SandikSpace.screenH(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(hp, SandikSpace.md, hp,
            SandikSpace.lg + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SandikSheetBasligi(l.portfoyAktarBaslik),
            const SizedBox(height: SandikSpace.xs),
            Text(
              // Varlığın kısa adı başta (Ar-Ge 7 Ara 12:05 #1): uzun basıp
              // taşıyan kullanıcı sayfada neyi taşıdığını görsün.
              l.portfoyAktarAciklama(
                  widget.gorunum.showTicker
                      ? widget.gorunum.displayTicker!
                      : widget.gorunum.name,
                  widget.hedefAdi,
                  _miktar(widget.toplam)),
              style: context.t.bodyMedium?.copyWith(color: context.c.text58),
            ),
            const SizedBox(height: SandikSpace.md),
            _AkisOnizleme(
              kaynakAdi: widget.kaynakAdi,
              kalan: _miktar(widget.toplam - _giden),
              hedefAdi: widget.hedefAdi,
              gelen: _miktar(_giden),
              oran: widget.toplam <= 0 ? 0 : _giden / widget.toplam,
            ),
            const SizedBox(height: SandikSpace.md),
            SandikSegment(
              key: const ValueKey('kismi-aktarim-segment'),
              adet: 2,
              secili: _kismi ? 1 : 0,
              onSec: (i) async {
                if (i == 1 && kilitli) {
                  unawaited(AnalyticsService.instance
                      .logPremiumGateShown(feature: 'kismi_aktarim'));
                  // Satın alan kullanıcı "Bir kısmı"na tekrar basmak zorunda
                  // kalmasın (#386 ilkesi): dönünce seçim kendiliğinden geçer.
                  final aldi = await PaywallScreen.show(context,
                      source: 'portfoy_kismi_aktar');
                  if (aldi == true && mounted) {
                    setState(() {
                      _kismi = true;
                      _hata = null;
                    });
                  }
                  return;
                }
                setState(() {
                  _kismi = i == 1;
                  _hata = null;
                });
              },
              semantik: (i) => i == 0
                  ? l.portfoyAktarTamami
                  : kilitli
                      ? '${l.portfoyAktarBirKismi}, ${l.portfoyAktarPremium}'
                      : l.portfoyAktarBirKismi,
              oge: (_, i, __) => i == 0
                  ? Text(l.portfoyAktarTamami)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (kilitli) ...[
                          Icon(Icons.lock_outline_rounded,
                              size: 14, color: context.c.text36),
                          const SizedBox(width: SandikSpace.xs),
                        ],
                        // 3.1× yazıda kilit + metin yarım segmenti aşıyordu.
                        Flexible(
                          child: Text(l.portfoyAktarBirKismi,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: SandikSpace.md),
            if (_kismi) ...[
              TextField(
                key: const ValueKey('kismi-aktarim-miktar'),
                controller: _ctrl,
                autofocus: !widget.ilkKismi,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(color: context.c.text90),
                // Toplamı aşan sayı hemen söylenir (önizleme 0'a düşüyordu,
                // kullanıcı nedenini göremiyordu); boş/0 düğmede denetlenir.
                onChanged: (t) {
                  final v = parseTrNumber(t);
                  setState(() => _hata = v != null && v > widget.toplam
                      ? l.portfoyAktarGecersiz(_miktar(widget.toplam))
                      : null);
                },
                decoration: InputDecoration(
                  labelText: l.portfoyAktarMiktar,
                  hintText: _miktar(widget.toplam / 2),
                  errorText: _hata,
                  // Dolgu/çerçeve temadan (`inputDecorationTheme`).
                ),
              ),
              const SizedBox(height: SandikSpace.sm),
              Row(
                children: [
                  for (final (i, o) in const [0.25, 0.5, 0.75].indexed) ...[
                    if (i > 0) const SizedBox(width: SandikSpace.sm),
                    Expanded(
                      child: SandikTappable(
                        key: ValueKey('kismi-aktarim-oran-$o'),
                        onTap: () => _oranla(o),
                        semanticLabel: fmtPct(o * 100, digits: 0),
                        child: Container(
                          constraints:
                              const BoxConstraints(minHeight: SandikTouch.min),
                          alignment: Alignment.center,
                          decoration: context.chip(
                              selected: (_giden - widget.toplam * o).abs() <
                                  1e-9 *
                                      widget.toplam.clamp(1, double.infinity),
                              radius: SandikRadius.sm),
                          child: Text(fmtPct(o * 100, digits: 0),
                              style: context.t.labelLarge?.copyWith(
                                  color: context.c.text90,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: SandikSpace.sm),
              Text(
                l.portfoyAktarNot,
                style: context.t.bodySmall?.copyWith(color: context.c.text36),
              ),
            ] else if (kilitli) ...[
              // Kilitliyken de değer cümlesi görünür (Ar-Ge 7 Ara 12:05 #6):
              // önce ne kazandırdığı, sonra kısa "Premium ile.".
              Text(
                l.portfoyAktarNot,
                style: context.t.bodySmall?.copyWith(color: context.c.text36),
              ),
              Text(
                l.portfoyAktarPremium,
                style: context.t.bodySmall?.copyWith(color: context.c.text36),
              ),
            ],
            const SizedBox(height: SandikSpace.md),
            SandikAsyncButton(
              key: const ValueKey('kismi-aktarim-dugme'),
              onPressed: () async {
                final miktar = _kismi ? _okunan() : widget.toplam;
                if (miktar == null) return;
                final tamam = await widget.aktar(miktar);
                if (tamam && context.mounted) Navigator.pop(context);
              },
              // Düğme ne yapacağını söyler (Ar-Ge 7 Ara 12:05 #3); önizlemeyle
              // aynı sayı. Geçersiz miktarda düz "Aktar".
              child: Text(!_kismi
                  ? l.portfoyAktarTamaminiDugme
                  : _giden > 0
                      ? l.portfoyAktarMiktarDugme(_miktar(_giden))
                      : l.portfoyAktarDugme),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kaynak → hedef önizlemesi: aktarımın SONUCU iki kutuda, yazdıkça değişir.
/// Hedef kutusu taşınan pay kadar amber dolar; "ne kadar gidiyor" okumadan
/// görünür.
class _AkisOnizleme extends StatelessWidget {
  const _AkisOnizleme({
    required this.kaynakAdi,
    required this.kalan,
    required this.hedefAdi,
    required this.gelen,
    required this.oran,
  });

  final String kaynakAdi;
  final String kalan;
  final String hedefAdi;
  final String gelen;
  final double oran;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // Her kutunun altında payını gösteren ince çubuk: kaynakta kalan,
    // hedefte gelen. Yazdıkça ikisi birlikte kayar (toplam sabit).
    Widget kutu(String ad, String miktar, double pay, {required bool hedef}) =>
        Expanded(
          child: AnimatedContainer(
            duration: SandikMotion.stateOf(context),
            curve: SandikMotion.enter,
            padding: const EdgeInsets.all(SandikSpace.smd),
            decoration: context.chip(
                selected: hedef && pay > 0, radius: SandikRadius.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ad,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.t.labelMedium?.copyWith(
                        color: c.text58, fontWeight: FontWeight.w600)),
                const SizedBox(height: SandikSpace.xxs),
                Text(miktar,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.t.titleMedium?.copyWith(
                        color: hedef && pay > 0 ? c.amberText : c.text90,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: SandikSpace.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(SandikRadius.sm),
                  child: Container(
                    height: 4,
                    color: c.text20,
                    alignment: Alignment.centerLeft,
                    child: AnimatedFractionallySizedBox(
                      duration: SandikMotion.stateOf(context),
                      curve: SandikMotion.enter,
                      widthFactor: pay.clamp(0.0, 1.0),
                      heightFactor: 1,
                      child: ColoredBox(color: hedef ? c.amberFill : c.text58),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    return Semantics(
      label: '$kaynakAdi $kalan, $hedefAdi $gelen',
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            kutu(kaynakAdi, kalan, 1 - oran, hedef: false),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: SandikSpace.xs),
              child:
                  Icon(Icons.arrow_forward_rounded, size: 20, color: c.text36),
            ),
            kutu(hedefAdi, gelen, oran, hedef: true),
          ],
        ),
      ),
    );
  }
}
