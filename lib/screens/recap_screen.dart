import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/portfolio_provider.dart';
import '../providers/preferences_provider.dart';
import 'paywall_screen.dart';
import '../services/analytics_service.dart';
import '../services/real_return_service.dart';
import '../services/recap_service.dart';
import '../services/remote_config_service.dart';
import '../services/review_prompt_service.dart';
import '../services/supabase_service.dart';
import '../widgets/review_prompt_sheet.dart';
import '../theme/sandik.dart';
import '../utils/tr_format.dart';
import '../widgets/hikaye_akisi.dart';
import '../widgets/share_card.dart';
import '../l10n/l10n.dart';

/// "sandık Özeti" — yıllık geriye bakış.
///
/// **Neden hikâye formatı:** özet okunacak bir rapor değil, bir kimlik
/// anlatısı. Tek ekranda liste hâlinde verilirse kullanıcı tarar ve geçer;
/// sayfa sayfa verildiğinde her rakam kendi anını alır. Wrapped'in işleyen
/// biçimi bu.
///
/// **Neden tutar yok:** paylaşılabilirlik bu özelliğin tek amacı ve tutarlı
/// bir kart paylaşılmaz. Yüzde ve etiket yeter.
///
/// Sayfalar veriye göre kurulur — eksik veri için sayfa üretilmez. Boş bir
/// "veri yok" sayfası kutlamayı bozar.
class RecapScreen extends ConsumerStatefulWidget {
  final RecapData data;
  final int year;

  const RecapScreen({super.key, required this.data, required this.year});

  static Future<void> show(BuildContext context, RecapData d, int year) async {
    unawaited(AnalyticsService.instance.logRecapViewed(period: d.period));
    await Navigator.of(context).push(
      adaptiveRoute<void>(
          settings: const RouteSettings(name: 'recap'),
          builder: (_) => RecapScreen(data: d, year: year)),
    );
    // Özet kapandı. Yıl artıdaysa değerlendirme istemi: kullanıcı az önce
    // kendi iyi yılını izledi. Ekside ("zor bir yıl" sayfası) sorulmaz;
    // değişim bilinmiyorsa da sorulmaz — olumlu olduğunu bilmiyoruz.
    final degisim = d.changePct;
    if (degisim != null && degisim >= 0 && context.mounted) {
      await ReviewPromptSheet.belkiGoster(context, ReviewAni.ozetGoruldu);
    }
  }

  @override
  ConsumerState<RecapScreen> createState() => _RecapScreenState();
}

/// Paywall kaynağı: yıllık özetin son sayfasındaki Premium satırı.
const yilSonuOzetiKaynagi = 'yil_sonu_ozeti';

class _RecapScreenState extends ConsumerState<RecapScreen> {
  List<_Sayfa> _sayfalar(BuildContext context) {
    final d = widget.data;
    final c = context.c;
    // Kapsam (yasin 2026-11-07, "zaman aralığı belirtilmeli"): başlık
    // takvim yılını söyler; özetin ÖLÇTÜĞÜ günler ilk ve son anlık
    // görüntüdür (yıl ortasında başlayan kullanıcı, süren yıl). Açılış ve
    // portföy sayfası aralığı açık tarihle yazar.
    final kapsam = (d.olcumBaslangic != null && d.olcumBitis != null)
        ? '\n${context.l10n.raporKapsam(fmtTarihAraligi(d.olcumBaslangic!, d.olcumBitis!, dil: context.tarihDili))}'
        : '';
    final out = <_Sayfa>[
      _Sayfa(
        ustBaslik: context.l10n.recapInYear(widget.year),
        baslik: context.l10n.recapTitle,
        altBaslik: context.l10n.recapSubtitle + kapsam,
        ikon: Icons.auto_stories_rounded,
        renk: c.amberText,
      ),
      // Karakter sayfası HER ZAMAN var: paylaşılabilirliğin çekirdeği bu.
      _Sayfa(
        ustBaslik: 'Sen bir',
        baslik: d.character.label,
        altBaslik: d.character.tagline,
        ikon: Icons.fingerprint_rounded,
        renk: c.gold,
      ),
    ];

    if (d.changePct != null) {
      final artis = d.changePct! >= 0;
      out.add(_Sayfa(
        ustBaslik: context.l10n.recapYourPortfolio,
        baslik: '${artis ? '+' : '−'}%${fmtNum(d.changePct!.abs(), digits: 1)}',
        altBaslik: (artis
                ? context.l10n.recapGrewThisYear
                : context.l10n.recapToughYear) +
            kapsam,
        ikon: artis ? Icons.trending_up_rounded : Icons.trending_down_rounded,
        renk: artis ? c.gain : c.loss,
      ));
    }

    if (d.inflationSpread != null) {
      final onde = d.inflationSpread! >= 0;
      // Pencere uçları alt başlığa EKLENİR, üst başlık da "son 12 ay" der.
      //
      // Bu sayfa özetin başlığıyla AYNI aralığı ölçmüyor: başlık takvim
      // yılını söyler, burası son 12 ayın kayan penceresidir ve TÜFE aylık
      // yayımlandığı için son açıklanan ayda biter (gerekçe
      // `RecapData.inflationStart` notunda). Aralık yazılmazsa kullanıcı
      // başlıktaki yılı varsayar ve rakamı TÜİK'in yıl sonu verisiyle
      // karşılaştırıp tutmadığını görür.
      final aralik = (d.inflationStart != null && d.inflationEnd != null)
          ? '\n${context.l10n.recapInflationWindow(
              _ayYil(context, d.inflationStart!),
              _ayYil(context, d.inflationEnd!),
            )}'
          : '';
      out.add(_Sayfa(
        ustBaslik: context.l10n.recapVsInflation,
        // Yön kelimede (F3): "20,6 puan" tek başına jargon, işaret yalnız
        // renkte kalıyordu. Hesap aynı; yalnızca metin.
        baslik: onde
            ? context.l10n
                .recapPointsAhead(fmtNum(d.inflationSpread!, digits: 1))
            : context.l10n
                .recapPointsBehind(fmtNum(d.inflationSpread!.abs(), digits: 1)),
        altBaslik: (onde
                ? context.l10n.recapKeptPower
                : context.l10n.recapInflationWon) +
            aralik,
        ikon: Icons.shield_moon_rounded,
        renk: onde ? c.gain : c.loss,
      ));
    }

    if (d.bestAsset != null) {
      out.add(_Sayfa(
        ustBaslik: context.l10n.recapBestAsset,
        baslik: d.bestAsset!.name,
        // "Yılın en iyisi" DEĞİL: elimizdeki ömürlük getiri, döneme ait
        // değil. Üç yıl önce alınmış bir varlığı "yılın yıldızı" diye
        // sunmak yanlış olurdu.
        altBaslik: context.l10n
            .recapReturnedPct(fmtNum(d.bestAsset!.changePct, digits: 1)),
        ikon: Icons.workspace_premium_rounded,
        renk: c.gain,
      ));
    }

    if (d.mostPatientDays != null && d.mostPatientDays! >= 90) {
      out.add(_Sayfa(
        ustBaslik: context.l10n.recapMostPatient,
        baslik: d.mostPatient!.name,
        altBaslik: context.l10n.recapInPortfolioDays(d.mostPatientDays ?? 0),
        ikon: Icons.hourglass_bottom_rounded,
        renk: c.amberText,
      ));
    }

    if (d.trackedDays >= 5) {
      out.add(_Sayfa(
        ustBaslik: 'Takipteydin',
        baslik: context.l10n.recapDays(d.trackedDays),
        altBaslik: d.typeCount > 1
            ? context.l10n.recapTypeCount(d.typeCount)
            : context.l10n.recapForAYear,
        ikon: Icons.visibility_rounded,
        renk: c.info,
      ));
    }

    return out;
  }

  /// Önizlemeli paylaşım — dönem özetiyle aynı kart (`showShareSheet`).
  Future<void> _paylas() {
    final d = widget.data;
    final metin = RecapService.shareText(d, year: widget.year);
    return showShareSheet(
      context,
      data: ShareCardData(
        baslik: context.l10n.myRecapYear(widget.year),
        // Kartın yüzdesi enflasyon satırıyla AYNI sayı (piyasa getirisi);
        // seri yoksa portföy değişimi ve etiket ona göre.
        degisimPct: d.marketReturnPct ?? d.changePct,
        degisimEtiketi: d.marketReturnPct != null
            ? context.l10n.myMarketReturn
            : context.l10n.portfolioChange,
        karakter: d.character,
        enflasyonPuan: d.inflationSpread,
        // Ömürlük getiri, döneme ait değil (bkz. `RecapData.bestAsset`) —
        // kartta "En iyi" etiketi bu yüzden "yılın" demiyor.
        enIyi: d.bestAsset,
        enZayif: d.worstAsset,
        enSabirli: d.mostPatient?.name,
        enSabirliGun: d.mostPatientDays,
        takipGunu: d.trackedDays,
        dagilim: d.valueByType,
      ),
      metin: metin,
      subject: context.l10n.recapShareTitle(widget.year),
      analyticsPeriod: d.period,
    );
  }

  // Kabuk (ilerleme çubukları, kaydırma, alt düğme) aylık hikâyeyle ORTAK
  // `HikayeAkisi` (2026-10-09). Görünüm ve davranış birebir eski kopyayla
  // aynı: çubuklar parmakla dolar, sayfa değişince seçim titreşimi, geçiş
  // `surfaceOf` (hareketi azalt), son sayfada "Paylaş".
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: HikayeAkisi(
          sayfalar: _sayfalar(context),
          devamMetni: context.l10n.hkyDevam,
          sonEylemMetni: context.l10n.shareWord,
          onBitti: _paylas,
          onSonSayfa: () => unawaited(AnalyticsService.instance
              .logRecapSonSayfa(
                  period: widget.data.period,
                  premiumSatiri: ref.read(premiumKilitliProvider))),
          // Ücretsiz kullanıcıya son sayfada yumuşak bir Premium satırı
          // (görünürlük turu 2026-12-11, yasin "yap"): 26 Ara-10 Oca'nın en
          // çok açılan ekranı, kişi az önce kendi yılını izledi; "gelecek
          // yılı aylık raporla izle" o anın doğal devamı. İndirim yok
          // (yasin 7 Ara), deneme vaadi de yazılmaz: denemeyi daha önce
          // kullanan kişi için yanlış olur, paywall uygunluğu kendisi söyler.
          // Premium'da (ya da paywall kapalıyken) satır yok.
          sonAlt: ref.watch(premiumKilitliProvider)
              ? TextButton(
                  style:
                      TextButton.styleFrom(minimumSize: SandikTouch.minSize),
                  onPressed: () => PaywallScreen.show(context,
                      source: yilSonuOzetiKaynagi),
                  child: Text(
                    context.l10n.recapPremiumSatiri,
                    textAlign: TextAlign.center,
                    style: context.t.labelLarge?.copyWith(color: c.amberText),
                  ),
                )
              : null,
          ustEylem: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close_rounded, color: c.text58),
            tooltip: 'Kapat',
          ),
        ),
      ),
    );
  }
}

/// Tek bir hikâye sayfası.
/// Bir tarihi "Ağustos 2026" biçiminde yazar.
///
/// Gün yazılmaz: TÜFE aylık bir ölçüm ve "31 Ağustos" yazmak o gün yapılmış
/// bir ölçüm varmış izlenimi verirdi (`period_summary_view._ayEtiketi` ile
/// aynı gerekçe).
String _ayYil(BuildContext context, DateTime t) =>
    DateFormat('MMMM yyyy', Localizations.localeOf(context).toString())
        .format(t);

class _Sayfa extends StatelessWidget {
  final String ustBaslik;
  final String baslik;
  final String altBaslik;
  final IconData ikon;
  final Color renk;

  const _Sayfa({
    required this.ustBaslik,
    required this.baslik,
    required this.altBaslik,
    required this.ikon,
    required this.renk,
  });

  @override
  Widget build(BuildContext context) => HikayeSayfasi(
        bas: Icon(ikon, size: 40, color: renk),
        ust: ustBaslik,
        baslik: baslik,
        alt: altBaslik,
        renk: renk,
      );
}

// ── Giriş noktası ────────────────────────────────────────────────────────────

/// Profil ekranında özeti açan afiş.
///
/// Kendi kendini kapatır — üç kapı:
///   1. Remote Config bayrağı,
///   2. TAKVİM: yalnızca 26 Aralık–10 Ocak (bkz. [RecapService.isYearlyWindow]),
///   3. Verinin anlamlı olması ([RecapData.isMeaningful]).
///
/// Üçünden biri sağlanmazsa tek piksel yer kaplamaz. Özet, yılın 11 ayı
/// görünmemesi gereken bir özellik; afişin sürekli durması onu sıradanlaştırır.
class RecapBanner extends ConsumerStatefulWidget {
  const RecapBanner({super.key});

  @override
  ConsumerState<RecapBanner> createState() => _RecapBannerState();
}

/// Afişin verisi; null = afiş çizilmez. Widget'ın `initState`'inden
/// provider'a taşındı (yasin 2026-11-15, Profil tek seferde çizilsin):
/// açılışta ısıtılır, Profil kapısı bekler. Takvim kapısı EN BAŞTA:
/// pencere dışındaysa hiçbir sorgu yapılmaz (yılın 11 ayı anında null).
final yillikOzetAfisiProvider = FutureProvider<RecapData?>((ref) async {
  if (!RemoteConfigService.instance.recapEnabled) return null;
  final simdi = DateTime.now();
  if (!RecapService.isYearlyWindow(simdi)) return null;
  final me = ref.watch(authProvider).valueOrNull;
  if (me == null) return null;
  // Portföy her fiyat turunda yeniden yayınlanır; özet bir kez hesaplanır
  // (eski `_istendi` tek atışıyla aynı), bu yüzden `watch` değil `future`.
  final state = await ref.read(portfolioProvider.future);
  final d = await yillikOzetVerisi(me: me, state: state, simdi: simdi);
  return (d != null && d.isMeaningful) ? d : null;
});

class _RecapBannerState extends ConsumerState<RecapBanner> {
  RecapData? get _veri => ref.watch(yillikOzetAfisiProvider).valueOrNull;

  @override
  Widget build(BuildContext context) {
    final d = _veri;
    if (d == null) return const SizedBox.shrink();
    final c = context.c;
    final yil = RecapService.yearFor(DateTime.now());

    return Padding(
      padding: const EdgeInsets.only(bottom: SandikSpace.md),
      child: Material(
        color: Colors.transparent,
        child: SandikTappable(
          onTap: () => RecapScreen.show(context, d, yil),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.surface2,
              borderRadius: BorderRadius.circular(SandikRadius.lg),
              border: Border.all(color: c.amberFill.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_stories_rounded, color: c.gold, size: 26),
                const SizedBox(width: SandikSpace.smd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.recapReady(yil),
                          style:
                              context.t.titleLarge?.copyWith(color: c.text90)),
                      const SizedBox(height: SandikSpace.xs),
                      Text(
                        context.l10n.recapCardSubtitle(d.character.label),
                        style: context.t.bodyMedium?.copyWith(color: c.text58),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.text36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Yıl özetinin verisi — Profil afişi ([RecapBanner]) ile Performans'taki
/// Raporlar kapısının (bayrak `raporlar_kapisi`, S6; [yilOzetiProvider])
/// ORTAK hesabı. Kapılar (bayrak, takvim) çağıranda; burası yalnız ölçer.
/// `null`: oturum ya da portföy henüz yok.
///
/// Gövde 2026-10-08'e kadar `_RecapBannerState._yukle` içindeydi, birebir
/// taşındı: iki giriş noktası aynı yılı iki farklı hesapla anlatmasın.
Future<RecapData?> yillikOzetVerisi({
  required AppUser? me,
  required PortfolioState? state,
  required DateTime simdi,
}) async {
  if (me == null || state == null) return null;

  // Yılbaşından bu yana. Ocak'ta açılan özet bir önceki yıla ait olduğu
  // için pencere de o yıldan başlar.
  final yil = RecapService.yearFor(simdi);
  final baslangic = DateTime(yil, 1, 1).millisecondsSinceEpoch;

  List<({int ts, Map<String, double> values})> snapshots = const [];
  try {
    snapshots =
        await SupabaseService.instance.fetchSnapshots(baslangic, userId: me.id);
  } catch (_) {
    // Snapshot çekilemezse özet yine kurulur; yalnızca değişim sayfası
    // eksilir. Boş dönmek, özeti tamamen kaçırmaktan iyidir.
  }

  // TÜFE ve nominal TEK pencereden okunur.
  //
  // İki ayrı çağrı (biri `inflationForPeriod`, diğeri kendi penceresini
  // kuran getiri hesabı) iki FARKLI aralık demekti ve çıkarma ölçülmemiş
  // bir dönemi içeriyordu — gerekçe `RealReturnService.piyasaGetirisi`
  // notunda. `yillik` ikisini de aynı pencereden verir.
  //
  // Seri kurulamazsa yalnızca enflasyon sayfası eksilir.
  RealReturn? rr;
  try {
    rr = await RealReturnService.yillik(state.assets);
  } catch (_) {}
  final enflasyon = rr?.inflation;
  final piyasa = rr?.nominal;

  return RecapService.compute(
    period: 'yearly',
    assets: state.assets,
    snapshots: snapshots,
    toTRY: state.toTRY,
    now: simdi,
    inflationPct: enflasyon,
    marketReturnPct: piyasa,
    // Pencere uçları da geçer: sayfa hangi aralığı ölçtüğünü YAZMAK
    // zorunda. Başlık takvim yılını söylüyor ama bu sayfa son 12 ayın
    // kayan penceresi (bkz. `RecapData.inflationStart`).
    inflationStart: rr?.pencere.seriBaslangici,
    inflationEnd: rr?.pencere.seriBitisi,
  );
}

/// Raporlar kapısının yıl özeti satırı: veri ya da `null` (bayrak kapalı,
/// oturum yok, veri anlamsız).
///
/// **Takvim penceresi YOK** (afişten farkı): afiş özeti yılın 11 ayı
/// görünmesin diye 26 Ara–10 Oca arasında çıkar; kapı ise kullanıcının
/// BİLEREK açtığı bir liste — yıl içinde "bu yılım nasıl gidiyor" sorusunun
/// cevabını saklamak için sebep yok (S6 kararı). Yıl `RecapService.yearFor`.
///
/// Portföy `read` ile okunur: her fiyat turunda anlık görüntüler yeniden
/// çekilmesin; değer ekran açıkken bir kez ölçülür (autoDispose).
final yilOzetiProvider = FutureProvider.autoDispose<RecapData?>((ref) async {
  if (!RemoteConfigService.instance.recapEnabled) return null;
  final me = await ref.read(authProvider.future);
  final state = await ref.read(portfolioProvider.future);
  final d = await yillikOzetVerisi(me: me, state: state, simdi: DateTime.now());
  return (d != null && d.isMeaningful) ? d : null;
});
