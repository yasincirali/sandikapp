import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/asset.dart';
import '../models/gorunum_kapsami.dart';
import '../models/position.dart';
import '../models/portfoy.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/base_currency_provider.dart';
import '../providers/ortak_paylasimi_provider.dart';
import '../providers/portfolio_provider.dart';
import '../providers/portfoy_provider.dart';
import '../providers/preferences_provider.dart';
import '../services/crash_reporter.dart';
import '../services/hedef_ritmi.dart';
import '../theme/sandik.dart';
import '../utils/sandik_snack.dart';
import '../utils/tr_format.dart';
import '../widgets/gorunum_cipi.dart';
import '../widgets/ortak_paylasim_sayfasi.dart';
import '../widgets/para_akisi_karti.dart';
import '../widgets/portfoy_hedef_satiri.dart';
import '../widgets/portfoy_secici.dart';
import '../widgets/portfoy_secim_sayfasi.dart';
import '../widgets/sandik_app_bar.dart';
import '../widgets/sandik_async_button.dart';

/// Portföy yönetimi (çoklu portföy, 0133): oluştur, yeniden adlandır,
/// sırala, sil.
///
/// "Ana" bir satır değildir (`portfoy_id IS NULL`); listenin başında sabit
/// durur, yeri değişmez, silinemez; adı değişir (`anaPortfoyAdiProvider`,
/// yasin 2026-10-10). Bir portföy İÇİNDEKİ VARLIKLARLA silinir
/// (`PortfoylerNotifier.sil`); onay sayfası silinecek varlıkları listeler.
/// Değerler
/// `portfoyOzetleriProvider`'dan (hesap build'de değil).
class PortfoyYonetimiScreen extends ConsumerWidget {
  const PortfoyYonetimiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final liste = ref.watch(portfoylerProvider).valueOrNull ?? const [];
    final ozet = ref.watch(portfoyOzetleriProvider);
    final baz = ref.watch(gosterimBazParaProvider);
    final hp = SandikSpace.screenH(context);
    final anaAdi = ref.watch(anaPortfoyAdiProvider) ?? l.portfoyAnaUzun;
    // Ortak görünürlüğü (0135). Tek ortakta her satır "Ayşe görüyor /
    // görmüyor" der — kararı portföyün yanında görmek "neyi paylaşıyorum"
    // sorusunun en kısa cevabı. Birden çok ortakta satır sessiz kalır
    // (kimin neyi gördüğü tek satıra sığmaz); alttaki ortak satırları söyler.
    final paylasimVar = ref.watch(ortakPaylasimSecimiVarProvider);
    final ortaklar = paylasimVar
        ? [
            for (final p in ref.watch(partnersProvider).valueOrNull ??
                const <PartnerAccount>[])
              p.user
          ]
        : const <AppUser>[];
    final tekOrtak = ortaklar.length == 1 ? ortaklar.single : null;
    final tekPaylasim = tekOrtak == null
        ? null
        : ref.watch(benimPaylasimimProvider(tekOrtak.id));
    ({String metin, bool gizli})? durum(String? id) {
      if (tekOrtak == null || tekPaylasim == null) return null;
      final ad = GorunumCipi.ilkAd(tekOrtak.displayName);
      final gorur = tekPaylasim.gorur(id);
      return (
        metin: gorur ? l.portfoyOrtakGoruyor(ad) : l.portfoyOrtakGizli(ad),
        gizli: !gorur,
      );
    }

    // Premium ayrıntı (Ar-Ge 15 Kas 17:03 #2–#3): pay, kâr/zarar ve hedef.
    // Kural hedefe tarihle aynı; ücretsizde satır birebir eski. Premium
    // biterse kayıtlı hedef silinmez, yalnız burada görünmez olur.
    final hedefDurumu = ref.watch(hedefTarihiDurumuProvider);
    final premium = hedefDurumu == OzellikDurumu.acik;
    final gizli = ref.watch(balanceHiddenProvider);
    // Hedefler liste kurulmadan okunur: tembel `itemBuilder` içinde
    // `ref.watch` build dışına düşerdi.
    final hedefler = <String?, KapsamHedefDurumu?>{
      if (premium)
        for (final id in <String?>[null, for (final p in liste) p.id])
          id: ref.watch(portfoyHedefDurumuProvider(id)),
    };
    // Ar-Ge tur 24 #1: Premium bitince kayıtlı hedef iz bırakmadan
    // kayboluyordu. Ücretsizde hedefi KAYITLI portföyde kilit satırı
    // durduğunu söyler (Portföy sekmesindeki `PortfoyHedefSatiri` ile aynı
    // kural: yalnız `kilitli`de; paywall kapalıyken gizli). Değer okunur,
    // hiçbir şey silinmez; satın alınca `hedefDurumu` değişir, satır hedefe
    // döner (ayrı `onAcildi` gerekmez).
    final kayitliHedefler = <String?>{
      if (hedefDurumu == OzellikDurumu.kilitli)
        for (final id in <String?>[null, for (final p in liste) p.id])
          if (ref.watch(kapsamHedefiProvider(portfoyHedefKapsami(id))) > 0) id,
    };
    // Ar-Ge tur 24 #2: düğme ücretsizde de aynı görünüp sessizce paywall
    // açıyordu. Sınır doluyken kilit ikonu ve altında tek satır nedeni
    // önceden söyler; akış (`yeniPortfoyAkisi` → `sinirUyarisi`) aynı.
    final sinirDolu = ref.watch(portfoySiniriDoluProvider);
    // "Tümünde %38 · +₺4.210 (%12,4)": fark işaretli yazılır, anlam
    // yalnız renkle verilmez. Tek portföyde (yalnız Ana) pay hep %100 —
    // söylenecek şey yok, satır çizilmez. Maliyet yoksa (fiyatsız ya da
    // boş portföy) yalnız pay; uydurma yüzde yok.
    String? ayrinti(String? id) {
      if (!premium || liste.isEmpty) return null;
      final o = ozet[id];
      if (o == null) return null;
      final pay = fmtPct(o.pay * 100, digits: 0);
      if (o.maliyet <= 0) return l.portfoyPay(pay);
      final govde = baz.fmt(o.kar.abs());
      final fark = govde == baz.fmt(0) || gizli
          ? govde
          : '${o.kar > 0 ? '+' : '\u2212'}$govde';
      return l.portfoyPayKar(
          pay, fark, fmtPctIsaretli(o.kar / o.maliyet * 100, digits: 1));
    }

    String? hedefMetni(String? id) => switch (hedefler[id]) {
          final d? => portfoyHedefMetni(l, d, gizli: gizli),
          null => premium ? l.todayGoalSetAction : null,
        };

    final yeniBlok = Padding(
      padding: EdgeInsets.fromLTRB(hp, 0, hp, SandikSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            key: const ValueKey('portfoy-yeni-dugmesi'),
            onPressed: () => CrashReporter.arkaPlan(
                yeniPortfoyAkisi(context, ref, sec: false),
                reason: 'portfoyYonetimi.yeni'),
            // Premium kilidi tek biçim (tur 22) ama renk düğmenin ön planı:
            // `amberText` amber dolgunun üstünde okunmuyordu.
            icon: sinirDolu
                ? Icon(Icons.lock_outline_rounded,
                    size: SandikSpace.md, semanticLabel: l.kilitli)
                : const Icon(Icons.add_rounded),
            label: Text(l.portfoyYeni),
          ),
          if (sinirDolu) ...[
            const SizedBox(height: SandikSpace.xs),
            Text(
              l.portfoyTekUcretsizNot,
              key: const ValueKey('portfoy-tek-ucretsiz-notu'),
              style: context.t.bodySmall?.copyWith(color: context.c.text58),
            ),
          ],
        ],
      ),
    );

    return Scaffold(
      backgroundColor: context.c.background,
      appBar: SandikAppBar(title: l.portfoyYonetimiBaslik),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(hp, SandikSpace.sm, hp, 0),
              child: Text(
                l.portfoyYonetimiAciklama,
                style: context.t.bodyMedium?.copyWith(color: context.c.text58),
              ),
            ),
            const SizedBox(height: SandikSpace.md),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hp),
              // Ana silinemez (silinen portföylerin lotları oraya döner)
              // ama adı değişir (yasin 2026-10-10).
              child: _Satir(
                key: const ValueKey('portfoy-satir-ana'),
                ad: anaAdi,
                alt: l.portfoyAnaAciklama,
                deger: baz.fmt(ozet[null]?.deger ?? 0),
                ayrinti: ayrinti(null),
                hedefMetni: hedefMetni(null),
                hedefOran: hedefler[null]?.oran,
                onHedef: premium
                    ? () => portfoyHedefSayfasiniAc(context, ref,
                        id: null, ad: anaAdi)
                    : null,
                hedefKilitli: kayitliHedefler.contains(null),
                ortakDurumu: durum(null),
                onYenidenAdlandir: () => showPortfoyAdiSayfasi(
                  context,
                  baslik: l.portfoyYenidenAdlandir,
                  dugme: l.save,
                  baslangic: anaAdi,
                  kaydet: (ad) => ref
                      .read(anaPortfoyAdiProvider.notifier)
                      .yenidenAdlandir(ad),
                ),
              ),
            ),
            const SizedBox(height: SandikSpace.sm),
            if (liste.length > 1)
              Padding(
                padding: EdgeInsets.fromLTRB(hp, 0, hp, SandikSpace.xs),
                child: Text(
                  l.portfoySiralaIpucu,
                  style: context.t.bodySmall?.copyWith(color: context.c.text36),
                ),
              ),
            // Ar-Ge tur 24 #3: boş listede `Expanded` yüksekliği doldurup
            // düğmeyi en alta itiyor, Ana kartıyla arasında ölü boşluk
            // kalıyordu. Liste boşken düğme Ana'nın hemen altına gelir;
            // dolu listede yerleşim birebir eski.
            if (liste.isEmpty) yeniBlok,
            if (liste.isNotEmpty)
              Expanded(
                child: ReorderableListView.builder(
                  padding: EdgeInsets.fromLTRB(hp, 0, hp, SandikSpace.lg),
                  itemCount: liste.length,
                  // Sürükleme tutamacı satırın kendisi (uzun basış): ayrı bir
                  // tutamaç ikonu dar ekranda adı kısaltırdı.
                  buildDefaultDragHandles: true,
                  onReorderItem: (eski, yeni) {
                    final ids = [for (final p in liste) p.id];
                    ids.insert(yeni, ids.removeAt(eski));
                    CrashReporter.arkaPlan(
                      ref
                          .read(portfoylerProvider.notifier)
                          .sirala(ids)
                          .catchError((Object e) {
                        if (context.mounted) {
                          sandikSnackError(context, e,
                              prefix: l.portfoyKaydedilemedi);
                        }
                      }),
                      reason: 'portfoyYonetimi.sirala',
                    );
                  },
                  itemBuilder: (context, i) {
                    final p = liste[i];
                    return Padding(
                      key: ValueKey('portfoy-satir-${p.id}'),
                      padding: const EdgeInsets.only(bottom: SandikSpace.sm),
                      child: _Satir(
                        ad: p.ad,
                        deger: baz.fmt(ozet[p.id]?.deger ?? 0),
                        ayrinti: ayrinti(p.id),
                        hedefMetni: hedefMetni(p.id),
                        hedefOran: hedefler[p.id]?.oran,
                        onHedef: premium
                            ? () => portfoyHedefSayfasiniAc(context, ref,
                                id: p.id, ad: p.ad)
                            : null,
                        hedefKilitli: kayitliHedefler.contains(p.id),
                        ortakDurumu: durum(p.id),
                        onYenidenAdlandir: () => showPortfoyAdiSayfasi(
                          context,
                          baslik: l.portfoyYenidenAdlandir,
                          dugme: l.save,
                          baslangic: p.ad,
                          kaydet: (ad) => ref
                              .read(portfoylerProvider.notifier)
                              .yenidenAdlandir(p.id, ad),
                        ),
                        onSil: () => _silOnayi(context, ref, p),
                      ),
                    );
                  },
                ),
              ),
            if (ortaklar.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(hp, 0, hp, SandikSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SandikSectionHeader(title: l.portfoyOrtakBolum),
                    for (final o in ortaklar)
                      Padding(
                        padding: const EdgeInsets.only(bottom: SandikSpace.sm),
                        child: SandikCard(
                          padding: const EdgeInsets.fromLTRB(SandikSpace.md,
                              SandikSpace.sm, SandikSpace.sm, SandikSpace.xs),
                          child: Row(
                            children: [
                              GorunumCipi.avatar(context, o, boy: 32),
                              const SizedBox(width: SandikSpace.smd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(GorunumCipi.ilkAd(o.displayName),
                                        style: context.t.titleSmall?.copyWith(
                                            color: context.c.text90,
                                            fontWeight: FontWeight.w600)),
                                    OrtakPaylasimSatiri(
                                        ortak: o, ustBosluk: false),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            if (liste.isNotEmpty) yeniBlok,
          ],
        ),
      ),
    );
  }

  /// Silme onayı alt sayfada (`showSandikSheet`).
  ///
  /// yasin 2026-10-10: içinde varlık olan portföyde varlıklar LİSTELENİR ve
  /// onay öyle alınır (kullanıcı neyin silineceğini görerek karar verir);
  /// boş portföyde yalnız kısa "emin misin". Varlıklar portföyle birlikte
  /// silinir, Ana'ya taşınmaz ("taşıma yapmamalıyız"); listede görünmeyen
  /// kapanmış pozisyon geçmişi de silindiği için sayısı ayrıca söylenir.
  /// Silme düğmenin İÇİNDE koşar; hata sayfanın üstünde söylenir ve sayfa
  /// açık kalır.
  Future<void> _silOnayi(
    BuildContext context,
    WidgetRef ref,
    Portfoy p,
  ) async {
    final l = context.l10n;
    final pozisyonlar = ref.read(portfoyPozisyonlariProvider(p.id));
    final baz = ref.read(gosterimBazParaProvider);
    // Kapanmış pozisyonların geçmişi de silinir; listede görünmediği için
    // sayısı ayrıca söylenir.
    final acik = {for (final v in pozisyonlar) v.pozisyon.key};
    final gecmis = [
      for (final g in portfoyunSilinecekGruplari(
          ref.read(portfolioProvider).valueOrNull?.assets ?? const [],
          p.id,
          {
            for (final x in ref.read(portfoylerProvider).valueOrNull ??
                const <Portfoy>[])
              x.id
          },
          ref.read(authProvider).valueOrNull?.id))
        if (!acik.contains(positionKey(g.first))) ...g,
    ].length;
    final secim = await showSandikSheet<_SilmeSecimi>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(SandikRadius.lg)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(SandikSpace.screenH(ctx), SandikSpace.md,
              SandikSpace.screenH(ctx), SandikSpace.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.portfoySilBaslik(p.ad),
                style: ctx.t.titleLarge?.copyWith(
                    color: ctx.c.text90, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: SandikSpace.sm),
              Text(
                [
                  if (pozisyonlar.isNotEmpty)
                    l.portfoySilAciklama
                  else
                    l.portfoySilBosAciklama,
                  if (gecmis > 0) l.portfoySilGecmisAciklama(gecmis),
                ].join(' '),
                style: ctx.t.bodyMedium?.copyWith(color: ctx.c.text58),
              ),
              if (pozisyonlar.isNotEmpty) ...[
                const SizedBox(height: SandikSpace.md),
                Text(
                  l.portfoySilVarliklar(pozisyonlar.length),
                  style: ctx.t.labelLarge?.copyWith(color: ctx.c.text58),
                ),
                const SizedBox(height: SandikSpace.sm),
                SandikCard(
                  key: const ValueKey('portfoy-sil-varliklar'),
                  padding: const EdgeInsets.symmetric(
                      horizontal: SandikSpace.md, vertical: SandikSpace.xs),
                  child: Column(
                    children: [
                      for (final (i, v) in pozisyonlar.indexed) ...[
                        if (i > 0) Divider(height: 1, color: ctx.c.hairline),
                        _SilinecekVarlik(
                          gorunum: v.pozisyon.asDisplayAsset(),
                          miktar: v.pozisyon.totalQuantity,
                          deger: baz.fmt(v.deger),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: SandikSpace.lg),
              // HIG: yıkıcı eylem varsayılan olmaz. Varlık varken birincil
              // düğme "Aktar ve sil" (geçmiş korunur), "Varlıklarla sil"
              // altta çerçeveli kırmızı metin; birikimci geçmişini yanlışlıkla
              // silmesin. İkisi de tek dokunuş (onay sayfası zaten bu).
              if (pozisyonlar.isNotEmpty) ...[
                FilledButton(
                  key: const ValueKey('portfoy-aktar-sil'),
                  onPressed: () => Navigator.pop(ctx, _SilmeSecimi.aktar),
                  child: Text(l.portfoyAktarVeSil,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: SandikSpace.sm),
              ],
              SandikAsyncButton.kompakt(
                key: const ValueKey('portfoy-sil-onay'),
                tur: pozisyonlar.isNotEmpty
                    ? SandikAsyncTur.cerceve
                    : SandikAsyncTur.dolu,
                style: pozisyonlar.isNotEmpty
                    ? OutlinedButton.styleFrom(
                        foregroundColor: ctx.c.danger,
                        side: BorderSide(color: ctx.c.danger),
                      )
                    : FilledButton.styleFrom(
                        backgroundColor: ctx.c.danger,
                        foregroundColor: ctx.c.onStatus,
                      ),
                onPressed: () async {
                  try {
                    await ref.read(portfoylerProvider.notifier).sil(p.id);
                  } catch (e, st) {
                    CrashReporter.report(e, st, reason: 'portfoyYonetimi.sil');
                    if (ctx.mounted) {
                      sandikSnackError(ctx, e, prefix: l.portfoySilinemedi);
                    }
                    return;
                  }
                  if (ctx.mounted) Navigator.pop(ctx, _SilmeSecimi.silindi);
                },
                child: Text(
                    pozisyonlar.isNotEmpty
                        ? l.portfoyVarliklarlaSil
                        : l.portfoySil,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l.cancel),
              ),
            ],
          ),
        ),
      ),
    );
    if (secim == _SilmeSecimi.aktar && context.mounted) {
      await _aktarVeSil(context, ref, p);
      return;
    }
    if (secim == _SilmeSecimi.silindi && context.mounted) {
      sandikSnack(
          context,
          pozisyonlar.isNotEmpty
              ? l.portfoySilindi(p.ad)
              : l.portfoySilindiBos(p.ad),
          kind: SandikSnackKind.success);
    }
  }

  /// "Varlıkları aktarıp sil": hedef sorulur, varlıklar oraya geçer, portföy
  /// silinir. Hata snack'le söylenir; aktarım yarım kaldıysa defter
  /// sunucudan tazelenir (`pozisyonuTasiAkisi` ile aynı kural).
  Future<void> _aktarVeSil(
      BuildContext context, WidgetRef ref, Portfoy p) async {
    final l = context.l10n;
    final s = await aktarimHedefiSor(context, ref, p);
    if (s == null || !context.mounted) return;
    final hedef = s == PortfoySecimi.ana ? null : s;
    final hedefAdi = hedef == null
        ? (ref.read(anaPortfoyAdiProvider) ?? l.portfoyAnaUzun)
        : (ref.read(portfoylerProvider).valueOrNull ?? const <Portfoy>[])
            .firstWhere((x) => x.id == hedef)
            .ad;
    try {
      await ref.read(portfoylerProvider.notifier).aktarVeSil(p.id, hedef);
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'portfoyYonetimi.aktarVeSil');
      ref.invalidate(portfolioProvider);
      if (context.mounted) {
        sandikSnackError(context, e, prefix: l.portfoySilinemedi);
      }
      return;
    }
    if (context.mounted) {
      sandikSnack(context, l.portfoyAktarilipSilindi(p.ad, hedefAdi),
          kind: SandikSnackKind.success);
    }
  }
}

/// Silme sayfasının sonucu: silindi ya da "önce aktar" seçildi
/// (vazgeçilirse `null`).
enum _SilmeSecimi { silindi, aktar }

/// Silme onayındaki tek varlık satırı: ad, miktar, güncel değer. Metin
/// tam okunur (çok satıra kayar, kesilmez); ekran okuyucu tek cümle duyar.
class _SilinecekVarlik extends StatelessWidget {
  const _SilinecekVarlik({
    required this.gorunum,
    required this.miktar,
    required this.deger,
  });

  final Asset gorunum;
  final double miktar;
  final String deger;

  @override
  Widget build(BuildContext context) {
    final miktarMetni =
        gorunum.miktarMetni(miktar, (v, d) => fmtNum(v, digits: d));
    // Ad önde (Portföy satırıyla aynı); kod yalnız fon/hissede, miktarın
    // yanında — ham `TEFAS:AFT` / `ALTIN_GRAM` gösterilmez.
    final ad = gorunum.name.trim().isNotEmpty ? gorunum.name : gorunum.ticker;
    final alt = gorunum.showTicker
        ? '${gorunum.displayTicker} · $miktarMetni'
        : miktarMetni;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SandikSpace.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ad,
                      style: context.t.titleSmall?.copyWith(
                          color: context.c.text90,
                          fontWeight: FontWeight.w600)),
                  Text(alt,
                      style: context.t.bodySmall
                          ?.copyWith(color: context.c.text58)),
                ],
              ),
            ),
            const SizedBox(width: SandikSpace.sm),
            Text(deger,
                style: context.t.bodyMedium?.copyWith(
                    color: context.c.text90, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _Satir extends StatelessWidget {
  const _Satir({
    super.key,
    required this.ad,
    required this.deger,
    this.alt,
    this.ayrinti,
    this.hedefMetni,
    this.hedefOran,
    this.onHedef,
    this.hedefKilitli = false,
    this.ortakDurumu,
    this.onYenidenAdlandir,
    this.onSil,
  });

  final String ad;
  final String deger;
  final String? alt;

  /// Premium: Tümü'ndeki pay ve kâr/zarar; ücretsizde `null` (satır yok).
  final String? ayrinti;

  /// Premium: hedef cümlesi ya da "Hedef belirle"; [hedefOran] hedef
  /// varken ince çizgi. [onHedef] hedef sayfasını açar.
  final String? hedefMetni;
  final double? hedefOran;
  final VoidCallback? onHedef;

  /// Ücretsiz: hedef kayıtlı ama Premium kapalı; hedef satırının yerine
  /// kilit satırı (tur 24 #1). Tutar/yüzde sızmaz.
  final bool hedefKilitli;

  /// Tek ortakta "Ayşe görüyor / görmüyor" (0135); yoksa satır yok.
  final ({String metin, bool gizli})? ortakDurumu;
  final VoidCallback? onYenidenAdlandir;
  final VoidCallback? onSil;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SandikCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ad,
                  style: context.t.titleSmall?.copyWith(
                      color: context.c.text90, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: SandikSpace.xxs),
                Text(
                  deger,
                  style:
                      context.t.bodyMedium?.copyWith(color: context.c.text58),
                ),
                // Tur 24 #4: açıklama değerin hemen altında, dokunulan hedef
                // satırı en sonda; ekran okuyucu açıklamayı eylemden önce okur.
                if (alt != null) ...[
                  const SizedBox(height: SandikSpace.xxs),
                  Text(
                    alt!,
                    style:
                        context.t.bodySmall?.copyWith(color: context.c.text36),
                  ),
                ],
                if (ayrinti != null) ...[
                  const SizedBox(height: SandikSpace.xxs),
                  Text(
                    ayrinti!,
                    style:
                        context.t.bodySmall?.copyWith(color: context.c.text58),
                  ),
                ],
                if (ortakDurumu case final d?) ...[
                  const SizedBox(height: SandikSpace.sm),
                  // Hap: gördüğü portföy sakin, gizlenen amber — liste
                  // taranınca "neyi gizliyorum" tek bakışta okunur.
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: SandikSpace.sm, vertical: SandikSpace.xxs),
                    decoration: context.chip(
                        selected: d.gizli, radius: SandikRadius.sm),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          d.gizli
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 14,
                          color:
                              d.gizli ? context.c.amberText : context.c.text58,
                        ),
                        const SizedBox(width: SandikSpace.xs),
                        Text(
                          d.metin,
                          style: context.t.labelMedium?.copyWith(
                              color: d.gizli
                                  ? context.c.amberText
                                  : context.c.text58,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
                if (hedefMetni != null)
                  SandikTappable(
                    onTap: onHedef,
                    semanticLabel: hedefMetni,
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(minHeight: SandikTouch.min),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ExcludeSemantics(
                            child: Row(
                              children: [
                                Icon(Icons.flag_outlined,
                                    size: 14, color: context.c.text58),
                                const SizedBox(width: SandikSpace.xs),
                                Expanded(
                                  child: Text(
                                    hedefMetni!,
                                    style: context.t.bodySmall
                                        ?.copyWith(color: context.c.text58),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (hedefOran case final o?) ...[
                            const SizedBox(height: SandikSpace.xs),
                            PortfoyHedefCizgisi(oran: o),
                          ],
                        ],
                      ),
                    ),
                  ),
                if (hedefKilitli && hedefMetni == null)
                  KilitSatiri(
                    metin: l.portfoyHedefKayitliPremium,
                    kaynak: 'portfoy_hedef',
                    ozellik: 'hedef_tarihi',
                    kilitEtiketi: l.goalDateLockedLabel,
                  ),
              ],
            ),
          ),
          if (onYenidenAdlandir != null)
            IconButton(
              tooltip: l.portfoyYenidenAdlandir,
              constraints: const BoxConstraints(
                  minWidth: SandikTouch.min, minHeight: SandikTouch.min),
              onPressed: onYenidenAdlandir,
              icon: Icon(Icons.edit_outlined, color: context.c.text58),
            ),
          if (onSil != null)
            IconButton(
              tooltip: l.portfoySil,
              constraints: const BoxConstraints(
                  minWidth: SandikTouch.min, minHeight: SandikTouch.min),
              onPressed: onSil,
              icon: Icon(Icons.delete_outline_rounded, color: context.c.danger),
            ),
        ],
      ),
    );
  }
}
