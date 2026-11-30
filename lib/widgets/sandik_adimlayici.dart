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
  });

  final String etiket;
  final int deger;
  final int? varsayilan;
  final int enAz;
  final int enCok;
  final ValueChanged<int> onDegis;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = context.l10n;
    return Semantics(
      label: etiket,
      value: '$deger',
      increasedValue: deger < enCok ? '${deger + 1}' : null,
      decreasedValue: deger > enAz ? '${deger - 1}' : null,
      onIncrease: deger < enCok ? () => onDegis(deger + 1) : null,
      onDecrease: deger > enAz ? () => onDegis(deger - 1) : null,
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
                onPressed: deger > enAz ? () => onDegis(deger - 1) : null,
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
                onPressed: deger < enCok ? () => onDegis(deger + 1) : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
