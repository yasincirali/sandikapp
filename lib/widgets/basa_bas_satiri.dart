import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../providers/preferences_provider.dart' show premiumKilitliProvider;
import '../providers/premium_provider.dart'
    show premiumOzellikleriGorunurProvider;
import '../theme/sandik.dart';
import '../utils/tr_format.dart';
import '../services/ozellik_olcumu.dart';
import 'para_akisi_karti.dart' show KilitSatiri;

/// Panel bu satırın yuvasını kursun mu: sayı var (pozisyon zararda) VE
/// Premium özellikleri görünür. Paywall kapalıyken canlı kullanıcı satırı
/// hiç görmez (Premium varsayılanı, 2026-11-11).
bool basaBasSatiriCizilir(WidgetRef ref, double? oran) =>
    oran != null && ref.watch(premiumOzellikleriGorunurProvider);

/// "Başa baş için %25 yükselmeli" — Portföy kart panelinde zarardaki
/// pozisyonun satırı (Ar-Ge 2026-11-11 #1 + #4, Premium).
///
/// Hesap [basaBasIcinGerekenYukselis]'te (model katmanı); bu widget yalnız
/// yazar. Çağıran satırı ancak sayı varken (pozisyon zararda) ve Premium
/// özellikleri görünürken kurar — kârdaki pozisyona "Premium'da başa baş
/// hesabın var" demek boş vaat olurdu (kur ayrışması satırıyla aynı desen).
///
/// ## Görünürlük (kur ayrışması / geçmiş fiyatlar deseni)
/// - [basaBasSatiriCizilir] false → çağıran yuvayı hiç kurmaz (paywall
///   kapalı ve admin değil, ya da zararda değil). Karar çağıranda çünkü
///   panel satırın yokluğunda yerleşimi değiştirir (temettü sola kayar,
///   satır aralığı da gider); boş bir `Expanded` 12 pt'lik delik bırakırdı.
/// - `premiumKilitliProvider` → [KilitSatiri] (kaynak `basa_bas` / `varlik_basa_bas` → paywall
///   X-Ray kartı: aynı "param gerçekte ne durumda" sorusu). Metin kısa:
///   "Başa baş için gereken yükseliş Premium'da" (2026-11-22, önceki
///   "Bu pozisyonun ... Premium'da" 12 Kas'tan kısaldı) — satır zaten
///   yalnız zarardaki pozisyonda kurulduğu için kilit yine bu pozisyonun
///   sayısını saklar. Oran sızmaz.
/// - Açıksa panelin öteki satırları gibi etiket + değer.
///
/// ## Anlam renkte değil cümlede (HIG renk körlüğü)
/// Değer zarar kırmızısıyla boyanmaz: "zarardasın" bilgisi kartın başında
/// zaten işaretli tutarla var; bu satır bir hedef söyler, uyarı değil.
/// Etiket ve değer alt alta okununca tek cümledir ("Başa baş için" /
/// "%25 yükselmeli"); ekran okuyucu da tek cümle okur.
class BasaBasSatiri extends ConsumerWidget {
  const BasaBasSatiri({
    super.key,
    required this.oran,
    required this.kaynak,
    this.temettuDahil = false,
    this.satirIci = false,
  });

  /// Oran temettü düşülerek hesaplandıysa etiket bunu söyler (2026-12-08):
  /// iki yüzey aynı pozisyon için aynı sayıyı verir, sayının neden küçük
  /// olduğu da yazılı kalır.
  final bool temettuDahil;

  /// Varlık sayfasındaki grup kipi (2026-12-08): ikon + tek satır labelSmall,
  /// `KurAyrismasiSatiri` ile aynı dil; komşu iki satır tek grup okunur.
  /// Portföy paneli iki katlı `_DetailItem` dilinde kalır (false).
  final bool satirIci;

  /// Gereken yükseliş, yüzde (25.0 = %25). Pozitif; çağıran `null`da kurmaz.
  final double oran;

  /// Kilit satırının paywall kaynağı. Portföy kart paneli `basa_bas`,
  /// varlık detayı pozisyon kartı `varlik_basa_bas` (2026-11-15): aynı
  /// paywall kartı (X-Ray), analitikte hangi yüzeyin açtığı ayrı okunur.
  /// `ozellik` (kapı olayı) ikisinde de `basa_bas`: aynı Premium özelliği.
  /// Zorunlu (varsayılan yok): kaynak çağıranda literal dursun ki
  /// `paywall_deste_test` her kaynağın bir karta düştüğünü tarayabilsin.
  final String kaynak;

  /// Hane sayısı büyüklüğe göre: %25 ile %143 tam sayı okunur, küçük
  /// zararda ondalık anlam taşır (%0,4 ile %0 aynı şey değil).
  static String oranMetni(double oran) =>
      fmtPct(oran, digits: oran < 1 ? 2 : (oran < 10 ? 1 : 0));

  /// Hedefe yakınlık: %1'in altında fiil "kaldı" (Ar-Ge 2026-12-08 #3).
  static bool yakin(double oran) => oran < 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (!ref.watch(premiumKilitliProvider)) {
      if (kaynak == 'basa_bas') {
        OzellikOlcumu.say(Ozellik.basaBas);
      } else {
        OzellikOlcumu.say(Ozellik.varlikBasaBas);
      }
    }
    if (ref.watch(premiumKilitliProvider)) {
      return KilitSatiri(
        metin: l.basaBasKilitli,
        kaynak: kaynak,
        ozellik: 'basa_bas',
        kilitEtiketi: l.goalDateLockedLabel,
      );
    }
    final c = context.c;
    final metin = oranMetni(oran);
    final etiket = temettuDahil ? l.basaBasIcinTemettuDahil : l.basaBasIcin;
    final yakinMi = yakin(oran);
    final cumle = yakinMi ? l.basaBasYakin(metin) : l.basaBasCumle(metin);
    if (satirIci) {
      final stil = context.t.labelSmall?.copyWith(color: c.text58);
      return Semantics(
        container: true,
        label: cumle,
        excludeSemantics: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.flag_outlined, size: SandikSpace.md, color: c.text58),
            const SizedBox(width: SandikSpace.xs),
            Expanded(
              child: Text.rich(TextSpan(
                style: stil,
                children: yakinMi
                    ? [
                        TextSpan(
                            text: l.basaBasYakin(metin),
                            style: stil?.copyWith(
                                fontWeight: FontWeight.w600, color: c.text90))
                      ]
                    : [
                        TextSpan(text: '$etiket '),
                        TextSpan(
                            text: l.basaBasYukselmeli(metin),
                            style: stil?.copyWith(
                                fontWeight: FontWeight.w600, color: c.text90)),
                      ],
              )),
            ),
          ],
        ),
      );
    }
    return Semantics(
      container: true,
      label: cumle,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Panelin `_DetailItem` diliyle aynı iki kat; ağırlık tavanı w600
          // (unslop, 2026-11-05) — komşu etiketler w700'den bu tavana iner.
          // Yakınken cümle kendi içinde tam ("Başa başa %0,42 kaldı"); üstüne
          // "Başa baş için" koymak aynı şeyi iki kez söylerdi.
          if (!yakinMi) ...[
            Text(
              etiket,
              style: context.t.labelMedium
                  ?.copyWith(fontWeight: FontWeight.w600, color: c.text36),
            ),
            const SizedBox(height: SandikSpace.xs),
          ],
          Text(
            yakinMi ? l.basaBasYakin(metin) : l.basaBasYukselmeli(metin),
            style: context.t.numSmall
                .copyWith(fontWeight: FontWeight.w600, color: c.text90),
          ),
        ],
      ),
    );
  }
}
