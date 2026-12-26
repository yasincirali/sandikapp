import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../providers/premium_provider.dart';
import '../screens/paywall_screen.dart';
import '../services/remote_config_service.dart';
import '../theme/sandik.dart';

/// Erken kullanıcı hediyesi (S13-A, 2026-10-05) — bir kez açılan sayfa.
///
/// Hediye sunucuda verilir (0116 `erken_kullanici_hediyesi_ver`, paywall
/// açılırken bir kez elle çalıştırılır). Kullanıcı bunu SÖYLENMEDEN
/// görürse "neden birden Premium oldum, ne zaman para kesilecek" diye
/// sorar; sayfa üç şeyi tek cümlede cevaplar: kaç gün, ne zaman biter,
/// bitince ne olur (hiçbir veri silinmez) — ve kart istenmediğini.
class PremiumHediyeSayfasi extends StatelessWidget {
  const PremiumHediyeSayfasi(
      {super.key, required this.hak, required this.simdi});

  final PremiumHakki hak;
  final DateTime simdi;

  static Future<void> goster(BuildContext context, PremiumHakki hak) =>
      showSandikSheet<void>(
        context: context,
        isScrollControlled: true,
        shape:
            const RoundedRectangleBorder(borderRadius: SandikRadius.sheetTop),
        builder: (_) => PremiumHediyeSayfasi(hak: hak, simdi: DateTime.now()),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.c;
    final t = context.t;
    final bitis = hak.bitis!.toLocal();
    // Kalan gün yukarı yuvarlanır: bugün biten hediye "0 gün" demesin.
    final gun = (bitis.difference(simdi).inHours / 24).ceil().clamp(1, 9999);
    final tarih =
        DateFormat('d MMMM y', Localizations.localeOf(context).toString())
            .format(bitis);
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context),
            SandikSpace.md, SandikSpace.screenH(context), SandikSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.card_giftcard_rounded,
                color: c.amberText, size: SandikSpace.xxl),
            const SizedBox(height: SandikSpace.md),
            Text(l10n.prmHediyeBaslik,
                textAlign: TextAlign.center,
                style: t.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w600, color: c.text90)),
            const SizedBox(height: SandikSpace.sm),
            Text(l10n.prmHediyeGovde('$gun', tarih),
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: c.text58)),
            const SizedBox(height: SandikSpace.lg),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(SandikTouch.anaDugme),
                backgroundColor: c.amberFill,
                foregroundColor: c.onAmber,
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.prmTesekkurler),
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium bittiğinde BİR kez açılan sayfa (paywall incelemesi, 2026-10-20:
/// hediye; Ar-Ge 14 Kas #1: ücretsiz deneme ve yenilenmeyen abonelik de).
///
/// Sessiz bitiş "bir sabah kilit" hissi. Sayfa üç şeyi söyler: hiçbir veri
/// silinmedi, temel özellikler ücretsiz kalır, Premium'la devam edilebilir.
/// Metin kaynağa göre: hediyede 2026-10-20 metni birebir, deneme/abonelikte
/// bitiş tarihi. Geri sayım, kırmızı, korku dili yok: bilgi, baskı değil.
/// "Premium'u gör" paywall'u kaynağa göre `hediye_bitti` / `premium_bitti`
/// ile açar (huni analitiği); "Şimdi değil" kapatır ve aynı bitiş için bir
/// daha sorulmaz (`premiumBittiSoylenenProvider`).
class PremiumBittiSayfasi extends StatelessWidget {
  const PremiumBittiSayfasi({super.key, required this.bitis, this.kullanim});

  final PremiumBitisi bitis;

  /// "Premium'la kullandıkların: 14 varlık · 3 gösterge alarmı" satırı
  /// (`premiumKullanimMetni`); null → satır yok. Ücretli kişi sayfada
  /// ücretsiz sınırı görüp kendi sayısını göremiyordu (tur 22): neyin
  /// sınırın üstünde kaldığını bilgi olarak söyler, geri sayım/korku yok.
  final String? kullanim;

  static Future<void> goster(BuildContext context, PremiumBitisi bitis,
          {String? kullanim}) =>
      showSandikSheet<void>(
        context: context,
        shape:
            const RoundedRectangleBorder(borderRadius: SandikRadius.sheetTop),
        builder: (_) => PremiumBittiSayfasi(bitis: bitis, kullanim: kullanim),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.c;
    final t = context.t;
    final hediye = bitis.hediye;
    final tarih =
        DateFormat('d MMMM y', context.tarihDili).format(bitis.bitis.toLocal());
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context),
            SandikSpace.md, SandikSpace.screenH(context), SandikSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.hourglass_bottom_rounded,
                color: c.amberText, size: SandikSpace.xxl),
            const SizedBox(height: SandikSpace.md),
            Text(hediye ? l10n.prmBittiHediyeBaslik : l10n.prmBittiBaslik,
                textAlign: TextAlign.center,
                style: t.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w600, color: c.text90)),
            const SizedBox(height: SandikSpace.sm),
            Text(
                hediye
                    ? l10n.prmBittiHediyeGovde(
                        RemoteConfigService.instance.freeAssetLimit)
                    // Ücretli kişiye de sınır sayısı (tur 22): hediye metni
                    // söylüyordu, bu söylemiyordu; "ne kalır" belirsizdi.
                    : l10n.prmBittiGovde(
                        tarih, RemoteConfigService.instance.freeAssetLimit),
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: c.text58)),
            if (kullanim != null) ...[
              const SizedBox(height: SandikSpace.sm),
              Text(kullanim!,
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(color: c.text58)),
            ],
            const SizedBox(height: SandikSpace.lg),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(SandikTouch.anaDugme),
                backgroundColor: c.amberFill,
                foregroundColor: c.onAmber,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                PaywallScreen.show(context,
                    source: hediye ? 'hediye_bitti' : 'premium_bitti');
              },
              child: Text(l10n.prmBittiGor),
            ),
            const SizedBox(height: SandikSpace.xs),
            // İkincil düğme ikincil renkte (tur 22): tema varsayılanı amber,
            // birincil "Premium'u gör" ile yarışıyordu.
            TextButton(
              style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(SandikTouch.min),
                  foregroundColor: c.text58),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.prmBittiSonra),
            ),
          ],
        ),
      ),
    );
  }
}
