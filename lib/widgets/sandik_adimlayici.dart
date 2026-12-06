import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/sandik.dart';

/// Tam sayı ayarı: etiket, varsayılan notu, − / + (44 pt) ve ekran okuyucu
/// için artır/azalt eylemi. Sinyal ayarlarından taşındı (2026-11-30) ki
/// koşul alarmının periyot satırı aynı bileşeni kullansın.
class SandikAdimlayici extends StatelessWidget {
  const SandikAdimlayici({
    super.key,
    required this.etiket,
    required this.deger,
    required this.varsayilan,
    required this.enAz,
    required this.enCok,
    required this.onDegis,
    this.ipucu,
  });

  final String etiket;
  final int deger;
  final int? varsayilan;
  final int enAz;
  final int enCok;

  /// `null` = kilitli: − / + soluk ve ekran okuyucu artır/azalt duymaz
  /// (tur 23: koşul alarmında ücretsiz kullanıcı etkin görünen düğmeye
  /// basıp her seferinde paywall görüyordu). Değer yine görünür.
  final ValueChanged<int>? onDegis;

  /// Ekran okuyucuya neden kilitli olduğu (ör. "Premium gerekir").
  final String? ipucu;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = context.l10n;
    final f = onDegis;
    final artir = f != null && deger < enCok ? () => f(deger + 1) : null;
    final azalt = f != null && deger > enAz ? () => f(deger - 1) : null;
    return Semantics(
      label: etiket,
      value: '$deger',
      increasedValue: artir != null ? '${deger + 1}' : null,
      decreasedValue: azalt != null ? '${deger - 1}' : null,
      hint: ipucu,
      onIncrease: artir,
      onDecrease: azalt,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SandikSpace.xs),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(etiket,
                      style: context.t.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600, color: c.text90)),
                  if (varsayilan != null)
                    Text(l.sgnParametreVarsayilanDeger(varsayilan!),
                        style: context.t.bodySmall?.copyWith(color: c.text36)),
                ],
              ),
            ),
            ExcludeSemantics(
              child: IconButton(
                tooltip: l.sgnParametreAzalt,
                constraints: const BoxConstraints(
                    minWidth: SandikTouch.min, minHeight: SandikTouch.min),
                onPressed: azalt,
                icon: const Icon(Icons.remove_rounded),
              ),
            ),
            SizedBox(
              width: SandikSpace.xl,
              child: ExcludeSemantics(
                child: Text('$deger',
                    textAlign: TextAlign.center,
                    style: context.t.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.text90,
                        fontFeatures: const [FontFeature.tabularFigures()])),
              ),
            ),
            ExcludeSemantics(
              child: IconButton(
                tooltip: l.sgnParametreArtir,
                constraints: const BoxConstraints(
                    minWidth: SandikTouch.min, minHeight: SandikTouch.min),
                onPressed: artir,
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
