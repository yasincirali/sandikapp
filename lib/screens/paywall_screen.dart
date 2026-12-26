import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart' show Package;

import '../models/asset.dart' show Asset;
import '../models/asset_type.dart';
import '../models/portfoy_grubu.dart';
import '../models/position.dart' show aggregatePositions, aktifLotlar;
import '../models/saatli_bildirim.dart' show SaatliBildirim;
import '../providers/auth_provider.dart' show partnersProvider;
import '../providers/portfolio_provider.dart' show portfolioProvider;
import '../providers/premium_provider.dart' show satinAlmaServisiProvider;
import '../providers/premium_kullanim_provider.dart'
    show SinirKalemi, paywallSinirProvider, premiumSinirSayaciProvider;
import '../providers/preferences_provider.dart'
    show effectivePremiumProvider, kKarsilastirmaEnFazla;
import '../providers/signal_provider.dart' show activeSignalsProvider;
import '../services/analytics_service.dart';
import '../services/crash_reporter.dart';
import '../services/deneme_hatirlatici.dart' show denemeHatirlatmaOnce;
import '../services/remote_config_service.dart';
import '../widgets/paywall_neden_sheet.dart';
import '../demo/demo_kabugu.dart' show demoPremiumOneki;
import '../demo/demo_modu.dart';
import '../widgets/sandik_segment.dart';
import '../services/satin_alma_service.dart';
import '../services/yasal_metin_katalogu.dart' show YasalBelge;
import '../theme/sandik.dart';
import '../utils/sandik_snack.dart';
import '../utils/tr_format.dart' show parseTrNumber;
import '../widgets/kart_destesi.dart';
import '../widgets/premium_acildi_sayfasi.dart'
    show premiumAcildiAkisi, premiumAcildiIsit;
import '../widgets/sandik_async_button.dart';
import '../widgets/sandik_cizimi.dart';
import '../widgets/satin_alim_geri_yukleme.dart';
import '../l10n/l10n.dart';
import 'legal_doc_screen.dart' show belgeyiAc;

part 'paywall/paywall_deste.dart';

/// Premium'a geçiş için paywall (RevenueCat, 2026-10-08).
///
/// Satın alma [SatinAlmaService] üzerinden mağazaya gider; başarıda hak
/// `magazaPremiumProvider` + sunucu (`premium_haklari`, webhook) üzerinden
/// gelir. Eskiden [_satinAl] 600 ms bekleyip cihazdaki geliştirici anahtarını
/// açıyordu: parası alınmadan Premium (2026-10-06 bulgusu).
///
/// Fiyat ve deneme süresi MAĞAZADAN okunur (`priceString`, [denemeGunu]);
/// mağaza yanıt vermezse Remote Config fiyatı gösterilir ama deneme vaat
/// edilmez, düğme "Abone ol" der ve dokununca "kullanılamıyor" söylenir.
///
/// Kullanım:
///   PaywallScreen.show(context, source: 'asset_limit_${e.limit}');
class PaywallScreen extends ConsumerStatefulWidget {
  final String source;

  /// Açılışta seçili plan. Varsayılan yıllık (bugünkü davranış); çağıran
  /// planı açıkça isteyebilir: Profil'deki "Yıllığa geçersen …" satırı
  /// yıllığı ister (Ar-Ge 14 Kas #4), varsayılan değişse de o satır doğru
  /// planı açsın.
  final bool yillikSecili;
  const PaywallScreen(
      {super.key, required this.source, this.yillikSecili = true});

  static Future<bool?> show(BuildContext context,
      {required String source, bool yillikSecili = true}) async {
    // Güvenlik ağı: master switch kapalıyken paywall açılmasın. UI trigger'lar
    // zaten gate'leniyor ama merkezi bir noktada da tut.
    if (!RemoteConfigService.instance.paywallEnabled) {
      return null;
    }
    // Örnek portföyde (hesapsız demo) paywall açılmaz (görünürlük turu
    // 2026-12-11): satın alma hesaba bağlanmadan mağazaya gider, kişi
    // aldığı Premium'u hesap açınca bulamazdı. Yerine demonun "hesap
    // oluştur" sayfası açılır; `demo_converted.from` = premium_<kaynak>.
    if (DemoModu.yazmaKapisi('$demoPremiumOneki$source')) return null;
    unawaited(
        AnalyticsService.instance.logPremiumUpgradeStarted(source: source));
    final acildi = DateTime.now();
    final sonuc = await Navigator.of(context).push<bool>(
      adaptiveRoute(
        settings: const RouteSettings(name: 'paywall'),
        fullscreenDialog: true,
        builder: (_) =>
            PaywallScreen(source: source, yillikSecili: yillikSecili),
      ),
    );
    // Okuyup almadan kapatana bir kez "neden" (görünürlük turu 2026-12-10;
    // koşullar `paywallNedenSorulsun`'da).
    if (context.mounted) {
      await paywallNedenSor(context,
          source: source,
          sonuc: sonuc,
          acikKaldi: DateTime.now().difference(acildi));
    }
    return sonuc;
  }

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

enum _Plan { monthly, yearly }

/// Yıllık planın aylığa göre tasarrufu, fiyat metinlerinden hesaplanır.
///
/// **Neden:** rozet eskiden sabit '%40' idi; fiyatlar Remote Config'ten
/// geliyor, fiyat değişince rozet yanlış bir indirim vaat ederdi (49₺ ×
/// 12 = 588₺, 349₺ → %40,6 idi; 399₺ ile %32). Yüzde aşağı
/// yuvarlanır (abartmaz); fiyat okunamazsa ya da tasarruf yoksa rozet
/// hiç çıkmaz: uydurma sayı yazılmaz.
///
/// Saf hesap (test edilir): '49₺/ay', '399₺/yıl' → 32. Okunamaz ya da
/// tasarruf 1 puanın altındaysa null. Mağaza teklifi geldiyse
/// [tasarrufOrani] sayısal fiyatla çağrılır.
int? yillikTasarrufOrani(String aylik, String yillik) {
  double? sayi(String m) {
    final e = RegExp(r'\d[\d.,]*').firstMatch(m);
    return e == null ? null : parseTrNumber(e.group(0)!);
  }

  final a = sayi(aylik), y = sayi(yillik);
  if (a == null || y == null) return null;
  return tasarrufOrani(a, y);
}

/// Saf: sayısal fiyatlardan aynı oran. Mağaza fiyatı metinden değil buradan
/// hesaplanır: `priceString` cihaz diline göre biçimlenir ('TRY 49.99'),
/// metinden okumak İngilizce cihazda 100 kat yanlış oran verirdi.
int? tasarrufOrani(double aylik, double yillik) {
  if (aylik <= 0) return null;
  final oran = ((1 - yillik / (aylik * 12)) * 100).floor();
  return oran >= 1 ? oran : null;
}

/// Saf: Remote Config fiyat metninden birim ekini atar ('49₺/ay' → '49₺').
/// Desteli paywall eki kendisi koyar; mağaza fiyatı zaten eksizdir.
String _birimsiz(String rcFiyat) => rcFiyat.split('/').first.trim();

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  /// Satın alma tamamlandı; `dispose`'daki "kapandı" olayı atılmaz.
  bool _satinAlindi = false;

  /// Açılış anı: kapanış olayının süre kovası için.
  final DateTime _acildi = DateTime.now();

  @override
  void dispose() {
    if (!_satinAlindi) {
      unawaited(AnalyticsService.instance.logPremiumPaywallKapandi(
          source: widget.source,
          sure: paywallSureKovasi(DateTime.now().difference(_acildi))));
    }
    super.dispose();
  }

  late _Plan _selected = widget.yillikSecili ? _Plan.yearly : _Plan.monthly;
  bool _busy = false;
  MagazaTeklifi? _teklif;

  @override
  void initState() {
    super.initState();
    CrashReporter.arkaPlan(_teklifiYukle(), reason: 'Paywall teklif');
  }

  Future<void> _teklifiYukle() async {
    final t = await ref.read(satinAlmaServisiProvider).teklif();
    if (mounted && t != null) setState(() => _teklif = t);
  }

  /// Hak paywall açıkken başka yoldan geldi (Aile onayı sonradan onaylandı,
  /// başka cihazda alındı): açık paywall kilidi kalkmış özelliğin üstünde
  /// kalmasın, kendini `true` ile kapatsın (Ar-Ge 20 Kas #3). Satın alma ya
  /// da geri yükleme sürerken (`_busy`) kapanışı o akış yapar.
  void _hakGeldiyseKapat(bool? onceki, bool simdi) {
    if (!simdi || onceki == true || _busy || !mounted) return;
    final rota = ModalRoute.of(context);
    if (rota == null || !rota.isActive) return;
    final gezgin = Navigator.of(context);
    // Üstte açık bir belge/sayfa varsa önce o kapanır; `pop` en üsttekini
    // kapatırdı, paywall'u değil.
    gezgin.popUntil((r) => r == rota);
    gezgin.pop(true);
  }

  Package? get _seciliPaket =>
      _selected == _Plan.yearly ? _teklif?.yillik : _teklif?.aylik;

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(effectivePremiumProvider, _hakGeldiyseKapat);
    final rc = RemoteConfigService.instance;
    final aylikUrun = _teklif?.aylik?.storeProduct;
    final yillikUrun = _teklif?.yillik?.storeProduct;
    final oran = aylikUrun != null && yillikUrun != null
        ? tasarrufOrani(aylikUrun.price, yillikUrun.price)
        : yillikTasarrufOrani(rc.premiumPriceMonthly, rc.premiumPriceYearly);
    final yillikDeneme = yillikUrun == null ? null : denemeGunu(yillikUrun);
    final aylikDeneme = aylikUrun == null ? null : denemeGunu(aylikUrun);
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    // Tek tasarım: kart destesi (yasin 10 Kas, "Deste her yerde"). Önce
    // `paywall_deste` bayrağına bağlıydı; Remote Config değerleri açılışta
    // arka planda geldiği için aynı cihazda ilk açılış eski listeyi, sonraki
    // desteyi gösteriyordu, mağaza ve inceleme ise yalnız listeyi görecekti.
    // Bayrak artık okunmaz; eski liste görünümü silindi. Satın alma, geri
    // yükleme ve fiyat/deneme okuması bu State'te kalır; ham fiyat metni
    // verilir, birim eki (/ay, /yıl) gövdede.
    // Tetikleyicisiz girişte deste kullanıcının işine göre açılır
    // ([paywallPersona]); sayım bugünkü mülkiyet (`aktifLotlar`).
    final lotlar = aktifLotlar(
        ref.watch(portfolioProvider).valueOrNull?.assets ?? const <Asset>[]);
    final persona = paywallPersona(
      fonSayisi: lotlar.where((a) => a.type == AssetType.fon).length,
      hisseSayisi: lotlar.where((a) => a.type == AssetType.hisse).length,
      sinyalVar: ref.watch(activeSignalsProvider).isNotEmpty,
      ortakVar:
          (ref.watch(partnersProvider).valueOrNull ?? const []).isNotEmpty,
    );
    return _DesteGovdesi(
      source: widget.source,
      persona: persona,
      yillik: _selected == _Plan.yearly,
      onPlan: (y) =>
          setState(() => _selected = y ? _Plan.yearly : _Plan.monthly),
      fiyatYillik: yillikUrun?.priceString ?? _birimsiz(rc.premiumPriceYearly),
      fiyatAylik: aylikUrun?.priceString ?? _birimsiz(rc.premiumPriceMonthly),
      aylikKarsiligi: yillikUrun?.pricePerMonthString,
      oran: oran,
      yillikDeneme: yillikDeneme,
      aylikDeneme: aylikDeneme,
      android: android,
      busy: _busy,
      onSatinAl: _satinAl,
      onGeriYukle: _geriYukle,
      portfoySayilari: widget.source == 'portfoy_limit'
          ? portfoyTesvikSayilari(lotlar)
          : null,
      sinir: ref.watch(paywallSinirProvider(widget.source)),
      sinirYakin: ref.watch(premiumSinirSayaciProvider) != null,
    );
  }

  Future<void> _satinAl() async {
    if (_busy) return;
    // Basış, teklif/mağaza ne derse desin sayılır (GA4 turu, 6 Ara):
    // `premium_purchase_result` yalnız sonuç gelince gider.
    unawaited(AnalyticsService.instance.logPremiumSatinAlBasildi(
      source: widget.source,
      plan: _selected == _Plan.yearly ? 'yillik' : 'aylik',
    ));
    var paket = _seciliPaket;
    if (paket == null) {
      // Açılıştaki teklif okuması düşmüş olabilir (ağ, mağaza geç yanıt):
      // düğme etkin göründüğü için bir kez daha sor, ancak yine yoksa
      // "kullanılamıyor" de (Ar-Ge 20 Kas #1). Başarı uydurulmaz.
      setState(() => _busy = true);
      try {
        await _teklifiYukle();
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      if (!mounted) return;
      paket = _seciliPaket;
      if (paket == null) {
        _sonucuSay('teklif_yok');
        sandikSnack(context, context.l10n.pwKullanilamaz);
        return;
      }
    }
    setState(() => _busy = true);
    // Mağaza diyaloğu sürerken başarı sayfasının sayıları hazırlansın
    // (sayfa açılınca beklemesin); sonuç ne olursa olsun bırakılır.
    final isitmayiBirak = premiumAcildiIsit(ref);
    try {
      final sonuc = await ref.read(satinAlmaServisiProvider).satinAl(paket);
      _sonucuSay(sonuc.name);
      if (!mounted) return;
      switch (sonuc) {
        case SatinAlmaSonucu.basarili:
          unawaited(AnalyticsService.instance.logPremiumUpgradeCompleted(
            plan: _selected == _Plan.yearly ? 'yearly' : 'monthly',
            source: widget.source,
            deneme: denemeGunu(paket.storeProduct) != null,
          ));
          _satinAlindi = true;
          // Sayfa kapanınca paywall HER yolda `pop(true)` der (kilit
          // satırları bu sonuca bakıyor); satır seçildiyse hedef ondan
          // sonra açılır (`premiumAcildiAkisi`).
          await premiumAcildiAkisi(context, kaynak: widget.source);
        case SatinAlmaSonucu.vazgecti:
          break;
        case SatinAlmaSonucu.beklemede:
          // Aile onayı (Ask to Buy): onay dakikalar/saatler sonra gelir.
          // Snack kök ScaffoldMessenger'da kalır; paywall `false` ile kapanır
          // ki kullanıcı beklemede asılı kalmasın (Ar-Ge 20 Kas #3). Onay
          // gelince kilitler hakkı izlediği için kendiliğinden kalkar.
          sandikSnack(context, context.l10n.pwBeklemede);
          Navigator.of(context).pop(false);
        case SatinAlmaSonucu.hata:
          sandikSnack(context, context.l10n.pwHata);
        case SatinAlmaSonucu.kullanilamaz:
          sandikSnack(context, context.l10n.pwKullanilamaz);
      }
    } finally {
      isitmayiBirak();
      if (mounted) setState(() => _busy = false);
    }
  }

  void _sonucuSay(String sonuc) =>
      unawaited(AnalyticsService.instance.logPremiumSatinAlmaSonucu(
        source: widget.source,
        plan: _selected == _Plan.yearly ? 'yearly' : 'monthly',
        sonuc: sonuc,
      ));

  Future<void> _geriYukle() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      // Ortak akış (Profil › Premium da aynısını kullanır): mağazaya sor,
      // sonucu söyle, sunucu haklarını tazele.
      final bulundu =
          await satinAlimlariGeriYukle(context, ref, basariSnack: false);
      if (!mounted) return;
      // Satın almayla aynı yol (Ar-Ge 20 Kas #2): "Premium açıldı" sayfası
      // kısa görünür, paywall `pop(true)` ile kapanır. Eskiden yalnız snack
      // + pop vardı; iki yol farklı davranıyordu.
      if (bulundu == true) {
        await premiumAcildiAkisi(context, kaynak: widget.source);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

// ── Alt bar (sticky CTA) ──────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  final bool busy;
  final String etiket;
  final Future<void> Function() onSubscribe;
  final Future<void> Function() onRestore;

  /// Desteli paywall geri yüklemeyi başlıkta gösterir; altta tekrar etmez.
  final bool geriYukleGoster;

  /// Düğmenin altındaki tutar satırı; null ise satır yok.
  final String? fiyatSatiri;

  const _BottomBar({
    required this.busy,
    required this.etiket,
    required this.onSubscribe,
    required this.onRestore,
    this.geriYukleGoster = true,
    this.fiyatSatiri,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(SandikSpace.md, SandikSpace.md, SandikSpace.md, SandikSpace.md),
      decoration: BoxDecoration(
        color: context.c.background,
        border: Border(
          top: BorderSide(color: context.c.hairline),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tek yükleniyor davranışı (2026-10-08): kilit ve gösterge
            // [SandikAsyncButton]'da. `busy` (ekranın `_busy`'si) yalnız
            // satın alma sürerken "Geri yükle"yi kapatmak için kalır.
            // Meşgulken etiket görünmez; ekran okuyucu düğmenin beklediğini
            // değerden duyar (Ar-Ge 20 Kas #6).
            MergeSemantics(
                child: Semantics(
              value: busy ? context.l10n.loadingUpper : null,
              child: SandikAsyncButton(
                onPressed: onSubscribe,
                mesgul: busy,
                style: FilledButton.styleFrom(
                  backgroundColor: context.c.amberFill,
                  foregroundColor: context.c.onAmber,
                  disabledBackgroundColor:
                      context.c.amberFill.withValues(alpha: 0.35),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SandikRadius.md)),
                ),
                // Büyük yazıda (3.1×) etiket taşmaz, sığacak kadar küçülür;
                // düğme boyu sabit (Ar-Ge 20 Kas #5).
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    etiket,
                    maxLines: 1,
                    // Renk açıkça `onAmber` — `text90` düğme rengini
                    // ezerdi (açık tema denetimi 2026-10-08).
                    style: context.t.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600, color: context.c.onAmber),
                  ),
                ),
              ),
            )),
            if (fiyatSatiri != null) ...[
              const SizedBox(height: SandikSpace.sm),
              Text(fiyatSatiri!,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      context.t.bodySmall?.copyWith(color: context.c.text58)),
            ],
            if (geriYukleGoster) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: busy ? null : onRestore,
                child: Text(context.l10n.restorePurchase,
                    style: context.t.titleSmall?.copyWith(
                        color: context.c.text58, fontWeight: FontWeight.w600)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Koşullar / Gizlilik bağlantısı ───────────────────────────────────────

class _BelgeBaglantisi extends StatelessWidget {
  const _BelgeBaglantisi({required this.metin, required this.belge});

  final String metin;
  final YasalBelge belge;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => belgeyiAc(context, belge),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 44),
      ),
      child: Text(
        metin,
        style: context.t.bodySmall?.copyWith(
          color: context.c.text58,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
