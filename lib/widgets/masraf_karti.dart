import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/ozellik_olcumu.dart';
import '../services/varlik_masraflari.dart';
import '../theme/sandik.dart';
import '../utils/money_format.dart';
import '../utils/tr_format.dart';
import 'para_akisi_karti.dart' show KilitSatiri;
import 'radar_ortak.dart' show RozetCipi;

/// Varlık ekranının "Masraflar" kartı (bayrak `varlik_masraflari`,
/// 2026-10-08).
///
/// Sayı HESAPLAMAZ: kalemler ve toplamlar `varlikMasraflari`'ndan hazır
/// gelir (tutar yalnız kayıtlı komisyondan ya da resmî orandan; gerekçe
/// orada). Kart yalnız çizer.
///
/// ## Düzen
/// Üstte iki toplam (ödenen · satarken tahmini) — kullanıcının ilk sorusu
/// "ne ödedim, satınca ne öderim". Altında kalemler: başlık + nitelik
/// rozeti, kısa açıklama, sağda tutar / oran / "—". Kalem sayısı ABD
/// hissesinde altıya çıkar; kart varsayılan KAPALI açılır, ilk üç kalem
/// görünür (önce tutarlı olanlar — servis sırası öyle), gerisi "Tümünü
/// gör" ile. Rozet ortak [RozetCipi]: radar kartlarıyla aynı görünüş.
///
/// ## Premium (yasin, 2026-10-10)
/// [kilitli] iken (paywall açık, Premium değil) iki toplam görünür, kalem
/// kalem döküm yerine tek kilit satırı çizilir: "ne ödedim" sorusunun
/// cevabı ücretsiz, "nereye ödedim" Premium. Yıllık toplam Yıllık rapor'da.
/// Hiç tutar yokken (sütun hep "—") kilit yok, kalemler ücretsizde de
/// görünür: gizlenecek sayı yok, açıklamalar "nasıl eklenir"in cevabı
/// (Ar-Ge 23 Kas 17:05 #1).
class MasrafKarti extends StatefulWidget {
  const MasrafKarti(
      {super.key, required this.ozet, required this.baz, this.kilitli = false});

  final MasrafOzeti ozet;

  /// Tutar biçimleyicisi (çağıran `gosterimBazParaProvider`'dan verir).
  /// Zorunlu (Ar-Ge 7 Ara 17:08 #1): çıplak `fmtTRY` "Bakiyeyi gizle"yi ve
  /// baz para birimini yok sayıyordu; varsayılan değer bir sonraki çağıranın
  /// aynı sızıntıyı sessizce tekrarlaması olurdu. Oranlar bundan geçmez,
  /// görünür kalır (büyüklük ele vermez).
  final BazPara baz;

  /// Döküm Premium'da mı (çağıran `premiumKilitliProvider`'dan verir).
  final bool kilitli;

  /// Kapalıyken görünen kalem sayısı.
  static const kapaliKalem = 3;

  @override
  State<MasrafKarti> createState() => _MasrafKartiState();
}

class _MasrafKartiState extends State<MasrafKarti> {
  bool _acik = false;

  /// Hiç kayıt yokken kart tek satır başlar (Ar-Ge 1 Kas 08:45 #4, yasin
  /// "yap"): komisyon kaydetmeyen çoğunluk için üç "—" satırı "bir şey
  /// eksik yaptım" diye okunuyordu. Dokununca tam kart açılır; kalemlerin
  /// açıklaması "nasıl eklenir"in cevabıdır.
  bool _bosAcik = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ozet = widget.ozet;
    if (ozet.kalemler.isEmpty) return const SizedBox.shrink();
    final fazla = ozet.kalemler.length > MasrafKarti.kapaliKalem;
    final gorunen = _acik || !fazla
        ? ozet.kalemler
        : ozet.kalemler.take(MasrafKarti.kapaliKalem).toList();
    final odenenVar = ozet.odenenToplamTry > 0;
    // Kilit yalnız gizlenecek kişisel tutar varken (Ar-Ge 23 Kas 17:05 #1):
    // tutarsız kartta sütun hep "—", kalem açıklamaları ise "nasıl
    // eklenir"in tek cevabı. "Nasıl eklenir"e dokunana paywall satırı
    // göstermek ölü uçtu ve Premium'u değersiz bir kilitle ucuzlatıyordu.
    final kilitli = widget.kilitli && (odenenVar || ozet.tahminiVar);
    // Ölçüm burada, ekranda değil (Ar-Ge 7 Ara 17:08 iç): ekran kart
    // çizilmeden, kalemsiz ve tutarsız varlıkta da sayıyordu; 19 Ara
    // "gereksiz özellik" kararı şişkin sayıya bakardı. Yalnız döküm
    // satırları gerçekten Premium/kilitsiz çizilince sayılır; `say` günde
    // bir tekilleştirir, build'de çağrılması tekrar göndermez.
    if (!widget.kilitli && (odenenVar || ozet.tahminiVar)) {
      OzellikOlcumu.say(Ozellik.masrafDokumu);
    }

    if (!odenenVar && !ozet.tahminiVar && !_bosAcik) {
      return Padding(
        padding: const EdgeInsets.only(top: SandikSpace.lg),
        child: Semantics(
          button: true,
          expanded: false,
          label: l.costsEmptyA11y,
          excludeSemantics: true,
          child: SandikCard(
              onTap: () => setState(() => _bosAcik = true),
              padding: const EdgeInsets.symmetric(
                  horizontal: SandikSpace.md, vertical: SandikSpace.xs),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: SandikTouch.min),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(l.costsEmptyRow,
                          style: context.t.bodyMedium
                              ?.copyWith(color: context.c.text58)),
                    ),
                    const SizedBox(width: SandikSpace.sm),
                    Text(l.costsHowToAdd,
                        style: context.t.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.c.amberText,
                        )),
                    Icon(Icons.chevron_right_rounded,
                        color: context.c.amberText),
                  ],
                ),
              ),
            ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: SandikSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SandikSectionHeader(title: l.costsUpper),
          const SizedBox(height: SandikSpace.sm),
          SandikCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (odenenVar || ozet.tahminiVar) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _Toplam(
                          etiket: l.costsPaid,
                          tutar: odenenVar ? ozet.odenenToplamTry : null,
                          baz: widget.baz,
                        ),
                      ),
                      if (ozet.tahminiVar) ...[
                        const SizedBox(width: SandikSpace.smd),
                        Expanded(
                          child: _Toplam(
                            etiket: l.costsEstimatedOnSale,
                            tutar: ozet.tahminiToplamTry,
                            baz: widget.baz,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: SandikSpace.smd),
                  Divider(height: 1, color: context.c.hairline),
                ],
                if (kilitli)
                  Padding(
                    padding: const EdgeInsets.only(top: SandikSpace.xs),
                    // `ozellik` diğer kilitlerle aynı: verilmeyince
                    // `premium_gate_shown` Masraflar için hiç düşmüyordu
                    // (Ar-Ge 23 Kas 17:05 #5).
                    //
                    // Sayı yalnız tutarı ya da oranı olan kalemler (#2): "—"
                    // kalemi saymak Premium alana olmayan rakam vaat ediyordu.
                    // `onAcildi` (#3): satırdan Premium alan kişi dökümün
                    // tamamını görür, "Tümünü gör" ikinci dokunuşu istemez.
                    child: KilitSatiri(
                        metin: l.costsBreakdownLocked(ozet.kalemler
                            .where((k) => k.tutarTry != null || k.oran != null)
                            .length),
                        kaynak: 'masraf_dokumu',
                        ozellik: 'masraf_dokumu',
                        onAcildi: () {
                          if (mounted) setState(() => _acik = true);
                        }),
                  )
                else
                  for (var i = 0; i < gorunen.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: context.c.hairline),
                    _Satir(kalem: gorunen[i], baz: widget.baz),
                  ],
                if (fazla && !kilitli)
                  Semantics(
                    button: true,
                    expanded: _acik,
                    child: SandikTappable(
                      soluk: true,
                      haptic: SandikHaptic.none,
                      onTap: () => setState(() => _acik = !_acik),
                      child: ConstrainedBox(
                        // 48 pt dokunma hedefi (HIG 44'ün üstü; satırın
                        // tamamı dokunulabilir).
                        constraints:
                            const BoxConstraints(minHeight: SandikSpace.xxl),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _acik
                                    ? l.costsShowLess
                                    : l.costsShowAll(ozet.kalemler.length),
                                style: context.t.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: context.c.amberText,
                                ),
                              ),
                            ),
                            Icon(
                              _acik
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              color: context.c.amberText,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Küçük TL tutarı kuruşuyla (SEC ücreti çoğu pozisyonda birkaç lira),
/// büyüğü tam sayıyla. Eşik TL üzerinden: baz USD'de $2,50 gibi kuruşlu
/// küçük tutar zaten bu banda düşer.
String _tl(BazPara baz, double v) => baz.fmt(v, digits: v.abs() < 100 ? 2 : 0);

/// Oran (kesir) → yüzde. SEC oranı (%0,00206) iki haneyle "%0,00" olurdu.
String _oran(double kesir) {
  final yuzde = kesir * 100;
  if (yuzde == yuzde.roundToDouble()) return fmtPct(yuzde, digits: 0);
  return fmtPct(yuzde, digits: yuzde < 0.01 ? 5 : 2);
}

class _Toplam extends StatelessWidget {
  const _Toplam({required this.etiket, required this.tutar, required this.baz});

  final String etiket;
  final BazPara baz;

  /// `null` → "—" (kayıtlı komisyon yok; sıfır yazmak "ödemedin" demek olur).
  final double? tutar;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiket,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.t.bodySmall?.copyWith(color: context.c.text58)),
          const SizedBox(height: SandikSpace.xxs),
          Text(
            tutar == null ? '—' : _tl(baz, tutar!),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.t.numMedium
                .copyWith(fontWeight: FontWeight.w600, color: context.c.text90),
          ),
        ],
      );
}

class _Satir extends StatelessWidget {
  const _Satir({required this.kalem, required this.baz});

  final MasrafKalemi kalem;
  final BazPara baz;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (rozet, renk) = switch (kalem.nitelik) {
      MasrafNiteligi.odendi => (l.costTagPaid, context.c.amberText),
      MasrafNiteligi.tahmini => (l.costTagEstimated, context.c.gold),
      MasrafNiteligi.bilgi => (l.costTagInfo, null),
    };
    final tutar = kalem.tutarTry;
    final oran = kalem.oran;
    final deger = tutar != null
        ? _tl(baz, tutar)
        : oran != null
            ? _oran(oran)
            : '—';

    // Tek odak (#4): başlık, rozet, açıklama ve değer ekran okuyucuda ayrı
    // ayrı okunuyordu; "—" sesli okumada boş ya da "tire"ydi.
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SandikSpace.smd),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: SandikSpace.sm,
                    runSpacing: SandikSpace.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        kalem.baslik,
                        style: context.t.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: context.c.text90),
                      ),
                      RozetCipi(metin: rozet, renk: renk),
                    ],
                  ),
                  const SizedBox(height: SandikSpace.xs),
                  Text(
                    kalem.aciklama,
                    style:
                        context.t.bodySmall?.copyWith(color: context.c.text58),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SandikSpace.smd),
            Semantics(
              label: deger == '—' ? l.costsNoAmountA11y : null,
              excludeSemantics: deger == '—',
              child: Text(
                deger,
                style: context.t.numSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: tutar != null ? context.c.text90 : context.c.text58,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
