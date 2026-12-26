import 'dart:async' show FutureOr, unawaited;
import '../widgets/sandik_yenile.dart';
import '../widgets/degisim_parlamasi.dart';
import '../widgets/bekleyen_fon_alimi_satiri.dart';
import '../widgets/cevrimdisi_seridi.dart';
import '../widgets/fon_fiyat_gunu_etiketi.dart';
import 'dart:math' as math;

import '../widgets/sandik_icerik_sutunu.dart';
import '../widgets/sandik_baglam_menusu.dart';
import '../widgets/sandik_cam.dart';
import '../widgets/sandik_skeleton.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show ValueListenable, listEquals;
import 'package:flutter/material.dart'
    show
        Material,
        MaterialType;
import 'package:flutter/material.dart' show Icons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/base_currency_provider.dart';
import '../providers/sembol_alarmlari_provider.dart';
import '../widgets/alarm_kur_sheet.dart';
import '../widgets/altin_gram_satiri.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../models/altin_gram_ozeti.dart';
import '../models/asset.dart';
import '../models/gorunum_kapsami.dart';
import '../models/asset_type.dart';
import '../models/bes_sozlesme_pozisyonu.dart';
import '../models/portfoy_grubu.dart';
import '../models/varlik_monogrami.dart';
import '../models/sozlesme.dart';
import '../models/position.dart';
import '../providers/auth_provider.dart';
import '../providers/portfolio_provider.dart';
import '../providers/secili_donem_provider.dart';
import '../providers/sozlesme_provider.dart';
import '../services/en_cok_oynayan.dart';
import '../services/sparkline_service.dart';
import '../widgets/sandik_bos_durum.dart';
import '../theme/sandik.dart';
import '../widgets/sekme_basa_don.dart';
import '../widgets/sekme_yigini.dart';
import '../widgets/sandik_acilir.dart';
import '../widgets/delete_asset_dialog.dart';
import '../utils/tr_format.dart';
import '../utils/tr_katla.dart';
import '../widgets/asset_sparkline.dart';
import '../widgets/mevduat_vade_seridi.dart';
import '../widgets/tour_anchor.dart';
import '../widgets/ortak_secici.dart';
import '../widgets/sandik_segment.dart';
import '../widgets/varlik_baslik_hero.dart';
import '../widgets/para_metni.dart';
import '../services/remote_config_service.dart';
import '../widgets/sandik_error_view.dart';
import '../widgets/pozisyon_islemleri.dart';
import 'comparison_screen.dart';
import 'asset_detail_screen.dart';
import 'watchlist_screen.dart';
import '../providers/watchlist_provider.dart';
import '../l10n/l10n.dart';
import '../widgets/gorunum_cipi.dart';
import '../providers/portfoy_provider.dart';
import '../providers/sattiklarin_provider.dart';
import '../services/crash_reporter.dart';
import '../providers/preferences_provider.dart'
    show
        portfoySiralamaProvider,
        premiumKilitliProvider,
        seciliPortfoyProvider,
        portfoyBugunModuProvider;
import '../services/bugun_yukleyici.dart';
import '../services/daily_summary.dart' show IntradaySeriesCache;
import '../services/fiyat_kaynagi.dart';
import '../models/portfoy_siralama.dart';
import '../widgets/sandik_siralama_dugmesi.dart';
import '../widgets/sira_kaydirma.dart';
import '../widgets/portfoy_hedef_satiri.dart';
import '../widgets/portfoy_secici.dart';
import '../widgets/portfoy_secim_sayfasi.dart';
import '../widgets/varlik_guncelle.dart';
import '../services/islem_notu.dart';
import '../widgets/islem_notu_sheet.dart';
import '../widgets/fon_karnesi_karti.dart';
import '../widgets/transaction_row.dart' show hareketTurEtiketi;
import '../services/varlik_eklendi.dart';
import '../providers/veri_kalitesi_provider.dart';
import '../widgets/ozellik_onerisi_karti.dart';
import '../widgets/bes_fon_satiri.dart';
import '../widgets/basa_bas_satiri.dart';
import '../widgets/sattiklarin.dart';

part 'portfolio/bes_sozlesme_satiri.dart';

class PortfolioScreen extends ConsumerStatefulWidget {
  const PortfolioScreen({super.key});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  String? _view = '';

  /// Varlıklarım listesinin denetleyicisi — açık Portföy sekmesine yeniden
  /// dokununca başa döner (bkz. [SekmeBasaDon], animasyon denetimi
  /// 2026-10-01).
  final _kaydirma = ScrollController();

  /// Sıra değişince kartlar yerlerine kayar (FLIP, 2026-11-11; bkz.
  /// [SiraKaydirmaDenetcisi]). Liste sökülüp kurulsa da konumlar anahtarla
  /// eşleşsin diye State'te.
  final _siraKaydirma = SiraKaydirmaDenetcisi();
  late final VoidCallback _basaDonBirak;

  // ── Yeni eklenen varlık (animasyon denetimi 2026-10-01, özgün dokunuş) ──
  //
  // Varlık eklenince uygulama Portföy sekmesine geçiyor ama yeni satır
  // ötekilerin arasında hiçbir işaret vermeden duruyordu; uzun listede
  // kullanıcı "nereye gitti?" diye arıyordu. Şimdi liste o satıra kayar ve
  // satır BİR KEZ amber çerçeveyle parlayıp söner. Ekleme ekranı kimlik
  // döndürmediği için yeni satır, bir önceki kurulumda görülen anahtar
  // kümesinden farkla bulunur: ilk yüklemede, görünüm (Ben/ortak/Birlikte)
  // değişince ve birden çok satır birden gelince (toplu ekleme, ilk senkron)
  // parlatılmaz — yalnız "tek yeni satır" anı.

  /// Önceki kurulumda görülen pozisyon anahtarları; `null` = henüz yok.
  Set<String>? _gorulenAnahtarlar;
  String? _gorulenGorunum;

  /// Son görülen portföy seçimi (0133). Portföy değişimi de bir görünüm
  /// değişimidir: yoksa Ana'dan Emeklilik'e geçişte listede beliren tek
  /// satır "yeni eklendi" diye parlıyordu.
  String _gorulenPortfoy = PortfoySecimi.tumu;

  /// Parlatılacak satır ve onu görünür kılmak için anahtarı.
  String? _vurgulanan;
  final _vurguAnahtari = GlobalKey();

  /// Parlamanın tetik sayacı — aynı satır ikinci kez vurgulanınca (aynı
  /// pozisyona art arda alış) parlama yeniden oynasın.
  int _vurguNo = 0;

  void _yeniSatiriBul(List<Position> positions, String portfoy) {
    final anahtarlar = {for (final p in positions) p.key};
    final onceki = _gorulenAnahtarlar;
    final ayniGorunum =
        _gorulenGorunum == _view && _gorulenPortfoy == portfoy;
    _gorulenAnahtarlar = anahtarlar;
    _gorulenGorunum = _view;
    _gorulenPortfoy = portfoy;
    // Görünüm değişince eski parlama bir daha oynamasın.
    if (!ayniGorunum) _vurgulanan = null;
    if (onceki == null || !ayniGorunum) return;
    final yeni = anahtarlar.difference(onceki);
    if (yeni.length != 1) return;
    if (_vurgulanan == yeni.single) return; // duyuru zaten vurguladı
    _vurgulanan = yeni.single;
    _vurguNo++;
    _vurguyaKaydir();
  }

  /// Vurgulanan satıra kaydırır. Build içinden de çağrılır: kaydırma
  /// kareden sonra. Satır henüz kurulmamışsa (tembel liste) bağlam yoktur,
  /// sessizce geçer.
  void _vurguyaKaydir() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _vurguAnahtari.currentContext;
      if (!mounted || c == null) return;
      Scrollable.ensureVisible(
        c,
        alignment: 0.3,
        duration: SandikMotion.surfaceOf(context),
        curve: SandikMotion.move,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _basaDonBirak = SekmeBasaDon.dinle(
        1, () => SekmeBasaDon.basaKaydir(context, _kaydirma));
    VarlikEklendi.kanal.addListener(_varlikEklendi);
    IntradaySeriesCache.instance.surum.addListener(_seriGeldi);
  }

  /// Ortak gün içi önbelleğine yeni seri yazıldı (Ana sayfa Bugün kartı,
  /// widget ya da bu ekranın kendi isteği). Bugün modu ve "Bugünkü hareket"
  /// sırası o seriden okur; ağa çıkmadan yeniden çizilir.
  void _seriGeldi() {
    if (!mounted) return;
    if (_bugunModu || _sortOrder == PortfoySiralama.todayMoveDesc) {
      setState(() {});
    }
  }

  /// Bugün verisi gerektiğinde önbellek boşsa BİR kez istenir — Ana
  /// sayfanın Bugün kartıyla aynı yükleyici ve aynı yuva
  /// (`BugunYukleyici.seri`, kişisel küme). Çoğu açılışta seri splash'tan
  /// beri hazırdır ve bu dal hiç çalışmaz.
  bool _bugunIstendi = false;
  bool _bugunModu = false;
  void _bugunVerisiniIste(PortfolioState pState) {
    if (_bugunIstendi) return;
    _bugunIstendi = true;
    CrashReporter.arkaPlan(
        BugunYukleyici.seri(pState, kisisel: true).whenComplete(() {
          // Başarısızsa bir sonraki seçimde yeniden denensin.
          if (mounted) _bugunIstendi = false;
        }),
        reason: 'Portfoy.bugunVerisi');
  }

  /// Kayıttan sonra — ekleme NEREDEN yapılırsa yapılsın (`VarlikEklendi`) —
  /// tüm portföy görünür: tür süzgeci "Tümü"ye döner, ortak görünümündeysen
  /// "Ben"e (yeni varlık senin; ortağın listesinde yoktur). "Birlikte" yeni
  /// satırı zaten içerir, ona dokunulmaz.
  ///
  /// Eklenen satır duyurudaki anahtarla DOĞRUDAN vurgulanır. Eski yol
  /// (`_yeniSatiriBul`, anahtar kümesi farkı) iki durumda kaçırıyordu:
  /// var olan pozisyona alışta yeni anahtar çıkmıyor; görünüm "Ben"e
  /// dönünce de "görünüm değişti" deyip parlamayı siliyordu.
  void _varlikEklendi() {
    final olay = VarlikEklendi.kanal.value;
    if (!mounted || olay == null) return;
    final ortakGorunumu = _view != null && _view != '';
    // Portföy seçiliyse (0133) yeni lot başka portföye gitmiş olabilir:
    // "tüm portföy görünür" kuralı portföy seçimini de Tümü'ye çeker.
    // Seçim yalnız özellik görünürken Tümü dışında olabilir; kapalıyken
    // bu dal hiç çalışmaz.
    if (ref.read(portfoyKapsamiProvider).secim != PortfoySecimi.tumu) {
      CrashReporter.arkaPlan(
          ref.read(seciliPortfoyProvider.notifier).set(PortfoySecimi.tumu),
          reason: 'Portfoy.varlikEklendi.tumu');
    }
    setState(() {
      _filteredType = null;
      if (ortakGorunumu) _view = '';
      _gorulenPortfoy = PortfoySecimi.tumu;
      // Görünüm değişimini `_yeniSatiriBul` "kullanıcı geçti" sanıp
      // vurguyu silmesin.
      _gorulenGorunum = _view;
      if (olay.anahtar != null) {
        _vurgulanan = olay.anahtar;
        _vurguNo++;
      }
    });
    if (olay.anahtar != null) _vurguyaKaydir();
  }

  @override
  void dispose() {
    VarlikEklendi.kanal.removeListener(_varlikEklendi);
    IntradaySeriesCache.instance.surum.removeListener(_seriGeldi);
    _basaDonBirak();
    _kaydirma.dispose();
    super.dispose();
  }
  /// Liste süzgeci: halka dilimi / lejant satırı. Tür değil [PortfoyGrubu]:
  /// bayrak `abd_hisse` açıkken BIST ve ABD hissesi ayrı süzülür.
  PortfoyGrubu? _filteredType;
  /// Sıralama seçimi kalıcı ve kişiye özel (`portfoySiralamaProvider`,
  /// 2026-10-25); eskiden burada State alanıydı ve soğuk açılışta
  /// "Değere göre"ye dönüyordu. `build` başında bir kez okunur; liste
  /// iç içe builder'larda sıralanır, orada `ref.watch` çağrılmasın.
  PortfoySiralama _sortOrder = PortfoySiralama.varsayilan;

  /// Gövde sekmesi: 0 = Varlıklarım, 1 = Takip Listesi.
  ///
  /// Takip listesi eskiden bu ekranın EN DİBİNDE, uzun bir listenin altında
  /// 32pt boşluktan sonra duran bir satırdı — kullanıcı bulgusu "daha görünür
  /// bir yerde olmalı" idi. Alt gezinme çubuğu ise dolu
  /// (Ana·Portföy·[+]·Performans·Profil); beşinci bir sekme HIG'in
  /// "Don't overcrowd with too many buttons" kuralına girerdi ve bu kısıt
  /// `test/watchlist_placement_test.dart`'ta ölçülmüş bir karar olarak duruyor.
  ///
  /// Segment gövdenin EN ÜSTÜNDE: bir dokunuşla görünür, üst bar
  /// kalabalıklaşmaz. Ortak seçici "Varlıklarım" dalının İÇİNDE kalır —
  /// iki yatay seçici asla yan yana çizilmez.
  int _bodyTab = 0;

  List<Position> _applyPositionSortOrder(
      List<Position> list, PortfolioState pState,
      {Map<String, PozisyonGunDegisimi>? bugun}) {
    switch (_sortOrder) {
      case PortfoySiralama.todayMoveDesc:
        double deger(Position p) =>
            pState.toTRY(p.totalValue, p.representative.currency);
        // Sayısı olan satır önde, |%| büyükten küçüğe; "işlem var" ve
        // verisi olmayan sona, kendi içinde değere göre. Veri gelmeden
        // (harita null) sıra değere göre kalır, gelince bir kez oturur.
        double? hareket(Position p) {
          final d = bugun?[p.key];
          if (d == null || d.islemVar) return null;
          return d.degisimPct.abs();
        }
        return list
          ..sort((a, b) {
            final ha = hareket(a), hb = hareket(b);
            if (ha != null && hb != null && ha != hb) return hb.compareTo(ha);
            if (ha != null && hb == null) return -1;
            if (ha == null && hb != null) return 1;
            return deger(b).compareTo(deger(a));
          });
      case PortfoySiralama.valueDesc:
        return list
          ..sort((a, b) => pState
              .toTRY(b.totalValue, b.representative.currency)
              .compareTo(
                  pState.toTRY(a.totalValue, a.representative.currency)));
      case PortfoySiralama.valueAsc:
        return list
          ..sort((a, b) => pState
              .toTRY(a.totalValue, a.representative.currency)
              .compareTo(
                  pState.toTRY(b.totalValue, b.representative.currency)));
      case PortfoySiralama.gainDesc:
        return list
          ..sort((a, b) {
            final ga = a.weightedPurchasePrice > 0
                ? pState.toTRY(a.totalValue, a.representative.currency) -
                    a.totalCostTRY
                : double.negativeInfinity;
            final gb = b.weightedPurchasePrice > 0
                ? pState.toTRY(b.totalValue, b.representative.currency) -
                    b.totalCostTRY
                : double.negativeInfinity;
            return gb.compareTo(ga);
          });
      case PortfoySiralama.gainAsc:
        return list
          ..sort((a, b) {
            final ga = a.weightedPurchasePrice > 0
                ? pState.toTRY(a.totalValue, a.representative.currency) -
                    a.totalCostTRY
                : double.infinity;
            final gb = b.weightedPurchasePrice > 0
                ? pState.toTRY(b.totalValue, b.representative.currency) -
                    b.totalCostTRY
                : double.infinity;
            return ga.compareTo(gb);
          });
      case PortfoySiralama.gainPctDesc:
        return list
          ..sort((a, b) {
            final pa = a.weightedPurchasePrice > 0
                ? a.gainLossPercentage
                : double.negativeInfinity;
            final pb = b.weightedPurchasePrice > 0
                ? b.gainLossPercentage
                : double.negativeInfinity;
            return pb.compareTo(pa);
          });
      case PortfoySiralama.gainPctAsc:
        return list
          ..sort((a, b) {
            final pa = a.weightedPurchasePrice > 0
                ? a.gainLossPercentage
                : double.infinity;
            final pb = b.weightedPurchasePrice > 0
                ? b.gainLossPercentage
                : double.infinity;
            return pa.compareTo(pb);
          });
      case PortfoySiralama.nameAsc:
        return list..sort((a, b) => trKarsilastir(
            _satirBasligi(a.representative), _satirBasligi(b.representative)));
    }
  }

  /// Küçük halkaya (ya da "+N tür" satırına) dokunuş: büyük halkayı alt
  /// sayfada açar.
  ///
  /// Halkanın dilim dokunuşu sayfanın ARKASINDAKİ listeyi süzer — çiplerle
  /// aynı `_filteredType`. Halka mevcut süzgeçle açılır ki şeritte seçili
  /// tür halkada da seçili görünsün. Sayfa dilim seçilince kapanmaz: ortadaki
  /// tutar/yüzde halkanın asıl bilgisidir, kapanırsa görünmez.
  ///
  /// [altinGram] dokunuş anında hesaplanır (build dışında); Altın dilimi
  /// seçiliyken halkanın altında gram satırı olur.
  void _halkayiAc(List<Asset> varliklar, PortfolioState pState,
      bool pazarAyir, AltinGramOzeti? altinGram) {
    showSandikSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(SandikRadius.lg)),
      ),
      builder: (sayfa) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(SandikSpace.md, SandikSpace.smd,
            SandikSpace.md, SandikSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SandikSectionHeader(title: sayfa.l10n.s3DagilimBaslik),
            const SizedBox(height: SandikSpace.md),
            _AssetTypeDonut(
              assets: varliklar,
              pState: pState,
              baz: ref.read(gosterimBazParaProvider),
              baslangicTuru: _filteredType,
              pazarAyir: pazarAyir,
              altinGram: altinGram,
              onTypeSelected: (type) {
                if (mounted) setState(() => _filteredType = type);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Kaydırma → "Sil": pozisyonun TÜM lot'ları gider.
  ///
  /// Kullanıcının gördüğü satır bir kayıt değil, aynı `positionKey`'e düşen
  /// lot yığınıdır. Eskiden buraya `p.representative` (= en son eklenen alım)
  /// geliyordu ve yalnızca o siliniyordu; parça parça eklenmiş bir varlık
  /// "son eklenen kadarı" eksilmiş halde listede kalıyordu.
  void _confirmDelete(BuildContext ctx, WidgetRef ref, Position position) {
    // BES sözleşme satırı: tek onay, fon başına silme (bkz.
    // `confirmAndDeletePosition` › parcalar).
    if (position is BesSozlesmePozisyonu) {
      final parcalar = [
        for (final f in position.fonlar)
          f.lots.where((l) => !l.isDeleteLog).toList(),
      ];
      confirmAndDeletePosition(ctx, ref,
          name: besSozlesmeBasligi(ctx, ref, position, izle: false),
          lots: [for (final p in parcalar) ...p],
          parcalar: parcalar);
      return;
    }
    final asset = position.representative;
    // Silinecek gerçek kayıt sayısı — deleteLog izleri lot listesinde
    // olabilir ama silinmez.
    final lots = position.lots.where((l) => !l.isDeleteLog).toList();
    confirmAndDeletePosition(ctx, ref, name: asset.name, lots: lots);
  }

  @override
  Widget build(BuildContext context) {
    _sortOrder = PortfoySiralama.kodla(ref.watch(portfoySiralamaProvider));
    final pStateAsync = ref.watch(portfolioProvider);
    final partnerAssetsAsync = ref.watch(allPartnerAssetsProvider);
    final activePartners = ref.watch(activePartnersProvider);
    // Gizlenen/çıkarılan ortak seçili görünümde KALMASIN: toplam ₺0'a düşer
    // (bkz. `GorunumCipi.gecerli`, 2026-09-28).
    ref.listen(activePartnersProvider, (_, next) {
      final v = GorunumCipi.gecerli(next, _view);
      if (v != _view) {
        setState(() {
          _view = v;
          _filteredType = null;
        });
      }
    });

    // Boşta önceden kurulum (Ar-Ge 11 Kas 18:04 #3, `SekmeYigini`): sekme
    // Offstage kuruldu ama kullanıcı henüz görmedi. Bu sürede YENİ ağ
    // isteği başlatan parçalar kurulmaz: takip sayacı (takip listesi),
    // alarm rozeti (yüzde/gösterge/çizim alarm listeleri), sparkline ön
    // yüklemesi, Bugün serisi isteği, portföy listesi (çoklu portföy),
    // özellik önerisi. Portföy defteri ve ortak varlıkları splash'ta
    // (`_warmUpData`) zaten bellekte; geri kalan her şey yerel. Kullanıcı
    // sekmeye geçince işaret düşer ve bu parçalar o an kurulur — ağ
    // isteklerinin zamanı birebir eskisi gibi "ilk ziyaret".
    final onKurulum = SekmeOnKurulumu.bekliyor(context);
    final currentUserId = ref.watch(authProvider).valueOrNull?.id;
    // Önceden kurulumda portföy listesi canlı değilse kapsam "Tümü"
    // (özellik görünmeyen kullanıcıda zaten budur); listeyi bu yüzden
    // çekmeyiz.
    final portfoyKapsami = onKurulum && !ref.exists(portfoylerProvider)
        ? (secim: PortfoySecimi.tumu, bilinen: const <String>{})
        : ref.watch(portfoyKapsamiProvider);
    // Portföyler arası taşıma yalnız özellik görünürken (bayrak + Premium
    // görünürlüğü); kapalıyken kaydırma paneli birebir eski. Ve yalnız
    // taşınacak İKİNCİ bir portföy varken (yasin 2026-10-10: "2. portföyü
    // olmayana Taşı çıkmalı mı?"): yalnız Ana'sı olan kullanıcıya Taşı
    // gidecek yeri olmayan bir düğmeydi; dokununca yeni portföy açma
    // akışına (ücretsizde paywall'a) düşüyordu. Portföy açmanın yeri Portföy
    // Yönetimi; ilk adlandırılmış portföy açılınca Taşı kendiliğinden gelir.
    final tasimaAcik = !onKurulum &&
        ref.watch(cokluPortfoyGorunurProvider) &&
        tasinacakPortfoyVar(ref.watch(portfoylerProvider).valueOrNull);
    final guncelleDurumu = ref.watch(varlikGuncellemeProvider);

    return CupertinoPageScaffold(
      backgroundColor: context.c.background,
      child: Material(
        type: MaterialType.transparency,
        // Cam başlık (bayrak `goz_alici`, cam/HIG incelemesi 2026-10-12):
        // içerik başlığın altından akar; kapalıyken eski SafeArea > Column.
        child: SandikKaydirmaBasligi(
          kimlik: 'portfoy',
          baslik: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header ────────────────────────────────────────────────────
              // Ölçüler Performans ekranının başlık çubuğuyla BİREBİR
              // (2026-09-28): dikey xs, başlık `headlineMedium`. Eskiden
              // 12/`headlineLarge`+22pt idi ve sekmeler arasında üst
              // şerit zıplıyordu.
              Padding(
                padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context),
                    SandikSpace.xs, SandikSpace.screenH(context), SandikSpace.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: SandikKucululenBaslik(
                        child: Text(
                        context.l10n.portfolio,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.fade,
                        style: context.t.headlineMedium
                            ?.copyWith(color: context.c.text90),
                      ),
                      ),
                    ),
                    SandikSiralamaDugmesi<PortfoySiralama>.ikon(
                      secenekler: _siralamaSecenekleri(context.l10n),
                      secili: _sortOrder,
                      varsayilan: PortfoySiralama.varsayilan,
                      semantikEtiket: context.l10n.sortAssetsSemantics,
                      onSec: (o) => ref
                          .read(portfoySiralamaProvider.notifier)
                          .set(o.kod),
                    ),
                    // Düğme aralığı her ekranda `SandikSpace.sm`
                    // (2026-09-28; burada 8 ve 4 karışıktı).
                    const SizedBox(width: SandikSpace.sm),
                    // NOT: Performans ekranına giden düğme KALDIRILDI —
                    // alt gezinme çubuğunda zaten "Performans" sekmesi var ve
                    // aynı ekranı açıyordu. Bu satır dört kontrol taşıyordu.
                    //
                    // Kaybedilen tek şey: düğme `initialView: _view` geçirip
                    // Portföy'deki ortak seçimini taşıyordu; sekme her zaman
                    // varsayılanla ("Ben") açılır. Kullanıcı seçimi performans
                    // ekranında yeniden yapabilir.
                    // Karşılaştırma — portföyde OLMAYAN varlıkları da
                    // kıyaslayan keşif aracı. Performans ekranından ayrı
                    // durur: o "bende ne var", bu "almasaydım ne olurdu".
                    CupertinoButton(
                      minimumSize: SandikTouch.minSize,
                      padding: EdgeInsets.zero,
                      onPressed: () => pushGuarded(
                        context,
                        adaptiveRoute<void>(
                            settings: const RouteSettings(name: 'comparison'),
                            builder: (_) => const ComparisonScreen()),
                      ),
                      child: Container(
                        width: SandikTouch.min,
                        height: SandikTouch.min,
                        decoration: BoxDecoration(
                          color: context.c.overlay,
                          borderRadius: BorderRadius.circular(SandikRadius.md),
                          border: Border.all(color: context.c.overlay),
                        ),
                        child: Center(
                          // Nötr (Ar-Ge 1 Kas 16:45 #2, yasin "yap"):
                          // amber birincil eylem ve durum rengi; bu ikisi de
                          // değil. Sıralama simgesiyle aynı ton.
                          child: Icon(Icons.compare_arrows_rounded,
                              semanticLabel: context.l10n.compare,
                              color: context.c.text58, size: SandikOlcu.ikon),
                        ),
                      ),
                    ),
                    // Çıkış düğmesi KALDIRILDI (sadeleştirme 2026-10-04):
                    // dört sekmenin dördünde de duruyordu; yanlışlıkla
                    // dokunulan, işi bitiren bir eylem. Ana ekran üst barında
                    // (kullanıcı kuralı) ve Profil'de kalır.
                  ],
                ),
              ),
              // ── Gövde sekmesi ─────────────────────────────────────────────
              // Takip listesinin giriş noktası. Gövdenin en üstünde durur;
              // üst bar (sırala · karşılaştır · çıkış) kalabalıklaşmaz.
              SandikIcerikSutunu(child: Padding(
                padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context), 0, SandikSpace.screenH(context), 8),
                child: TourAnchor(
                  target: TourTarget.govdeSekmeleri,
                  child: _BodyTabs(
                    selected: _bodyTab,
                    count: onKurulum ? 0 : ref.watch(watchlistCountProvider),
                    onChanged: (i) => setState(() => _bodyTab = i),
                  ),
                ),
              )),
              // "İnternet yok" satırı (2026-11-07): başlığın altında, liste
              // ve takip listesinin üstünde; çevrimiçiyken boyutsuz.
              SandikIcerikSutunu(child: CevrimdisiSeridi(
                padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context), 0,
                    SandikSpace.screenH(context), SandikSpace.sm),
              )),
            ],
          ),
          // ── Body ──────────────────────────────────────────────────────
          // Takip listesi ayrı bir veri kümesi: bu ekranın hiçbir toplamına
          // girmez. Portföy özeti "Varlıklarım" dalının içinde kaldığı için
          // değişmez korunuyor.
          // Takip listesi okunabilir sütunu kendi sliver'larında kurar
          // (`watchlist_screen.dart`), kenardan kaydırma çalışsın.
          govde: _bodyTab == 1
              ? const WatchlistBody()
              : SandikKaydirmaBasligi.payIle((ustPay) => SandikIcerikGecisi(
                  // Yükleyici → gövde çapraz solar (2026-10-14).
                  tamEkran: true,
                  anahtar: SandikIcerikGecisi.hal([pStateAsync]),
                  child: pStateAsync.when(
                  // Yeniden yüklemede (bağımlılık tazelendi, ör. ortak listesi ya da
                  // oturum belirteci) önceki veri ekranda KALIR. Varsayılan `when`
                  // bu anda tam ekran yükleme çizip geri dönüyordu: ekran bir kare
                  // boşalıp doluyordu (titreme bulgusu 2026-10-02). Ana ekran aynı
                  // şeyi `valueOrNull` ile baştan beri yapıyor.
                  skipLoadingOnReload: true,
                  loading: () => Padding(
                      padding: EdgeInsets.only(
                          top: ustPay),
                      child: const SandikLoadingScreen()),
                  error: (e, _) => Padding(
                    padding: EdgeInsets.only(
                        top: ustPay),
                    child: SandikErrorView(
                        error: e,
                        onRetry: () => ref.invalidate(portfolioProvider)),
                  ),
                  data: (pState) => SandikYenile(
                    color: context.c.amberText,
                    edgeOffset: ustPay,
                    // Kullanıcı yenilemesi — fiyat önbelleği atlanır.
                    onRefresh: () => ref
                        .read(portfolioProvider.notifier)
                        .refreshPrices(force: true),
                    // Kaydırma paneli grubu listenin TAMAMINI sarar: kartlar
                    // artık doğrudan dış listenin çocukları (bkz. [_AssetList]).
                    child: SlidableAutoCloseBehavior(
                    // Parmak listedeyken (kaydırma, Slidable çekme) sıra
                    // kayması başlamaz (bkz. [SiraKaydirmaDenetcisi.dinle]).
                    child: _siraKaydirma.dinle(
                    child: SandikIcerikSutunu.olc(builder: (context, kenar) => ListView(
                      // Varlıklarım ↔ Takip Listesi geçişinde liste sökülüp
                      // yeniden kuruluyor; anahtar konumu PageStorage'da
                      // tutar — geri dönünce kaldığı yerden devam eder
                      // (animasyon denetimi 2026-10-01: her geçişte başa
                      // atıyordu).
                      key: const PageStorageKey('portfoy-varliklarim'),
                      controller: _kaydirma,
                      physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics()),
                      // Cam başlık açıkken ilk satır başlığın altında başlar (kapalıyken 0).
                      // iPad'de okunabilir sütun (Ar-Ge 2026-11-07 #3):
                      // `kenar` dar ekranda 0, liste birebir eskisi.
                      padding: EdgeInsets.fromLTRB(
                          SandikSpace.screenH(context) + kenar,
                          SandikSpace.xs + ustPay,
                          SandikSpace.screenH(context) + kenar,
                          80),
                      children: [
                        if (activePartners.isNotEmpty)
                          OrtakSecici(
                            partners: activePartners,
                            selectedId: _view,
                            onChanged: (v) => setState(() {
                              _view = v;
                              _filteredType = null;
                            }),
                          ),
                        // Çoklu portföy (0133): yalnız "Ben" kapsamında,
                        // kişi seçicinin ALTINDA. Ortağın lotları hiçbir
                        // portföye girmez; Birlikte kullanıcı toplamıdır.
                        // Bayrak kapalıyken sıfır boy (yerleşim birebir).
                        if (_view == '' && !onKurulum)
                          PortfoySecici(
                            bosluk: EdgeInsets.only(
                                top: activePartners.isNotEmpty
                                    ? SandikSpace.sm
                                    : 0),
                            onDegisti: () =>
                                setState(() => _filteredType = null),
                          ),
                        // Seçili portföyün hedefi (Premium, Ar-Ge 15 Kas
                        // 17:03 #2): hedef yokken ya da Tümü'de sıfır boy.
                        if (_view == '' && !onKurulum)
                          const PortfoyHedefSatiri(
                              bosluk: EdgeInsets.only(top: SandikSpace.sm)),
                        // Özellik önerisi (yasin 2026-10-20 "oralara
                        // koyalım"): Ana sayfadaki kartın aynısı, en çok
                        // vakit geçirilen sekmede de. Tek sağlayıcı ve tek
                        // kapatma kaydı: burada kapatılan Ana sayfadan da
                        // kalkar. Ortağın görünümünde öneri yok (kendi
                        // hesabının özellikleri).
                        if (_view == '' && !onKurulum)
                          const OzellikOnerisiKarti(
                              padding: EdgeInsets.only(top: SandikSpace.sm)),
                        // Üstte seçici yokken sekmelerle halka arasında
                        // ~32 pt boş bant kalıyordu (Ar-Ge 1 Kas 16:45).
                        // Tek ölçü (Ar-Ge 5 Kas 20:45 #2): seçici yokken
                        // sekmelerle halka kartı arası 16 pt görünür
                        // (sekmenin 4 pt şeffaf payı + 8 + üst dolgu 4);
                        // seçici varken seçiciden karta `md`.
                        SizedBox(
                            height: activePartners.isNotEmpty ||
                                    (_view == '' &&
                                        ref.watch(cokluPortfoyGorunurProvider))
                                ? SandikSpace.md
                                : 0),

                        // Verileri birleştir. NOT: burada iç Scaffold koymayız —
                        // SandikLoadingScreen bir Scaffold içerir ve ListView
                        // child olarak konulunca layout crash oluyor
                        // ("!_debugDoingThisLayout" assertion). Bunun yerine
                        // inline bir loading göstergesi kullanıyoruz.
                        //
                        // `when` yerine `AsyncValue` üzerinde manuel dallanma:
                        // `when(loading:)` her TAZELEMEDE (ortak sekmesi
                        // değişimi, refreshPrices sonrası reload) listeyi söküp
                        // 300px'lik spinner koyuyordu — oysa elde gösterilebilir
                        // bir önceki liste zaten var. `valueOrNull` yeniden
                        // yükleme boyunca önceki değeri korur, bu yüzden spinner
                        // artık YALNIZCA hiç veri yokken (ilk açılış) çıkar.
                        //
                        // Sonuç bir LİSTE ve dış listeye YAYILIR (`...`):
                        // kartlar dış ListView'in doğrudan çocuğu olunca
                        // yalnızca görünenler kurulur (bkz. [_AssetList]).
                        ...(partnerAssetsAsync.valueOrNull == null
                            ? <Widget>[
                                partnerAssetsAsync.hasError
                                ? SandikErrorView(
                                    error: partnerAssetsAsync.error!,
                                    onRetry: () =>
                                        ref.invalidate(portfolioProvider))
                                : const SizedBox(
                                    height: 300,
                                    child: SandikSkeletonList(
                                        rows: 4, padding: EdgeInsets.zero),
                                  )]
                            : ((Map<String, List<Asset>> partnerMap) {
                                // Sahiplik sınırı KORUNMALI: `positionKey` sahip
                                // bilgisi taşımaz, bu yüzden tüm ortakların lot'ları
                                // tek listede aggregate edilirse aynı hisseye sahip
                                // iki kişi tek pozisyonda birleşir ve kâr/zarar
                                // tekil sekmelerin toplamıyla tutarsız çıkar.
                                // Ayrıntı: aggregatePositionsByOwner dökümantasyonu.
                                // Kapsam tek kaynaktan (`gorunum_kapsami`);
                                // portföy süzgeci yalnız "Ben"de uygulanır,
                                // görünmüyorsa HEP Tümü (bugünkü liste).
                                final ownerLots = kapsamSahipDefterleri(
                                  kisi: _view,
                                  benim: pState.assets,
                                  ortaklar: partnerMap,
                                  portfoy: portfoyKapsami.secim,
                                  bilinenPortfoyler: portfoyKapsami.bilinen,
                                );

                                // Birlikte'de aynı varlık TEK satır: hesap
                                // sahip başına kalır, satır parçaların
                                // toplamını gösterir (bkz. `BirlesikPozisyon`;
                                // "KCHOL iki kez görünüyor", 2026-10-01).
                                final positions = sahiplerArasiBirlestir(
                                    aggregatePositionsByOwner(ownerLots));
                                _yeniSatiriBul(
                                    positions, portfoyKapsami.secim);

                                // "Sattıkların" (Premium, 2026-11-12): liste
                                // SONUNDA, yalnız "Ben"de (ortağın kapattığı
                                // pozisyon kullanıcının satışı değil) ve sekme
                                // görülünce (kapsam sağlayıcısı portföy
                                // listesini çeker). Her şeyi satan kullanıcıda
                                // boş durumun altında da: tam o kullanıcının
                                // geri dönmek istediği yer. Görünürlük ve kilit
                                // satırın içinde (`SattiklarinSatiri`).
                                final sattiklarin = _view == '' && !onKurulum;
                                if (positions.isEmpty) {
                                  return <Widget>[
                                    const _EmptyState(),
                                    if (sattiklarin) const SattiklarinSatiri(),
                                  ];
                                }

                                final displayAssets = positions
                                    .map(
                                        (position) => position.asDisplayAsset())
                                    .toList();
                                // BIST/ABD hisse ayrımı (bayrak `abd_hisse`,
                                // bkz. `PortfoyGrubu`). Ayrım kalkınca (son
                                // ABD hissesi satıldı) pazarlı süzgeç türe
                                // döner ki seçili dilim halkada kaybolmasın.
                                final pazarAyir = PortfoyGrubu.pazarAyrimi(
                                    displayAssets,
                                    bayrak: RemoteConfigService
                                        .instance.abdHisse);
                                // Tek tür (Ar-Ge 7 Kas 14:30 #1): "%100
                                // Hisse" halkası bilgi vermez, süzgeç de bir
                                // şey süzmez; halka çizilmez, liste yukarı
                                // çıkar. Süzgeç de o hâlde yok sayılır:
                                // kalan bir seçim (ör. son fonu satınca
                                // "Fon" süzgeci) halkasız ekranda listeyi
                                // görünmez biçimde boşaltmasın. Seçim
                                // silinmez; ikinci tür gelince halka onu
                                // yine gösterir.
                                final dilimler = turDagilimi(
                                    displayAssets, pState,
                                    pazarAyir: pazarAyir);
                                final halkaVar = dilimler.length >= 2;
                                final filtre = halkaVar ? _filteredType : null;
                                final secili = filtre == null ||
                                        pazarAyir ||
                                        filtre.abd == null
                                    ? filtre
                                    : PortfoyGrubu(filtre.tur);
                                // BES sözleşmesi TEK satır (2026-10-29,
                                // `BesSozlesmePozisyonu`). Yalnız LİSTE
                                // gruplanır: halka, üst özet ve toplamlar
                                // `positions`/`displayAssets`'ten okumaya
                                // devam eder, sayılar değişmez. Gruplama
                                // sıralamadan ÖNCE: sözleşme satırı toplam
                                // değeriyle yarışır.
                                // Toplam | Bugün (Ar-Ge 1 Kas 16:45 #1, yasin
                                // "yap"). Yalnız "Ben": gün içi seri
                                // kullanıcının kendi kümesi için tutulur;
                                // ortak/Birlikte'de sayı yanlış kümeden
                                // gelirdi. Seri Ana sayfa Bugün kartıyla
                                // AYNI önbellek nesnesi, aynı kural
                                // (`pozisyonGunDegisimleri` ↔
                                // `enCokOynayanlar`): iki ekran aynı gün
                                // aynı sayıyı söyler.
                                final benGorunumu = _view == '';
                                _bugunModu = benGorunumu &&
                                    ref.watch(portfoyBugunModuProvider);
                                // Ortak görünümünde bu sıra değere göre
                                // kalır: seri kullanıcının kümesi, ortağın
                                // aynı adlı satırına onun hareketi yazılmaz.
                                final bugunSirasi = benGorunumu &&
                                    _sortOrder ==
                                        PortfoySiralama.todayMoveDesc;
                                Map<String, PozisyonGunDegisimi>? gunDegisimi;
                                if (_bugunModu || bugunSirasi) {
                                  final kume = pState.activeAssets
                                      .where(FiyatKaynagi.seriyeGirer)
                                      .toList();
                                  final bd = IntradaySeriesCache.instance
                                      .onbellekte(kume);
                                  if (bd == null) {
                                    if (!onKurulum) _bugunVerisiniIste(pState);
                                  } else {
                                    gunDegisimi = pozisyonGunDegisimleri(bd,
                                        lotlar: kume, now: DateTime.now());
                                  }
                                }
                                final filteredPositions =
                                    _applyPositionSortOrder(
                                  besSozlesmeleriniGrupla(secili != null
                                      ? positions.where(
                                          (p) => secili.kapsar(p.representative))
                                      : positions),
                                  pState,
                                  bugun: gunDegisimi,
                                );

                                // Sparkline serilerini şimdiden hazırla.
                                // Kart açıldığında ağ beklemesi olmasın —
                                // eskiden grafik boş beliriyor, saniyeler
                                // sonra doluyordu (bkz. `prefetch`). Yalnız
                                // EKRANDAKİ sırayla ilk kartlar (1 Kas):
                                // halka süzgeci ve sıralama dahil.
                                // Önceden kurulumda ertelenir: sekme
                                // görülünce bu builder yeniden koşar.
                                if (!onKurulum) {
                                  SparklineService.instance.prefetch(
                                      filteredPositions
                                          .map((p) => p.asDisplayAsset()));
                                }

                                return <Widget>[
                                    // Sadeleştirme 2: ~390pt'lik halka
                                    // listeyi ekranın altına itiyordu; aynı
                                    // bilgi (tür payı + türe göre süzme)
                                    // küçük halka + lejantla ~150pt'ye sığar.
                                    // Büyük halka kaybolmaz: küçük halkaya
                                    // dokununca alt sayfada açılır. Bayrak
                                    // `portfoy_dagilim_cubugu` 2026-10-20'de
                                    // emekliye ayrıldı, ekrandaki eski büyük
                                    // halka kalktı.
                                    if (halkaVar)
                                      _KucukHalka(
                                        dilimler: dilimler,
                                        secili: secili,
                                        baz: ref.watch(gosterimBazParaProvider),
                                        onTypeSelected: (type) => setState(
                                            () => _filteredType = type),
                                        onHalka: () => _halkayiAc(
                                            displayAssets,
                                            pState,
                                            pazarAyir,
                                            AltinGramOzeti.sahiplerdenHesapla(
                                                ownerLots)),
                                      ),
                                    // Liste başlığı + küçük Toplam | Bugün
                                    // (Ar-Ge 5 Kas 20:45 #1, müşteri YAP).
                                    // Eskiden seçici halkanın altında, üstteki
                                    // "Varlıklarım | Takip listesi" ile aynı
                                    // boy ve görünüşteydi: sayfayı değiştiren
                                    // seçici ile yalnız kart rakamını
                                    // değiştiren seçici eşit duruyor, hangisinin
                                    // ne yaptığı anlaşılmıyordu; liste de
                                    // başlıksızdı. iOS Hisse Senetleri ve
                                    // Midas'ta mod seçici liste başlığında
                                    // küçük durur. Ayrı satır kalktı.
                                    // Aralıklar tek ölçüde (#2): kart →
                                    // başlık `sm`, başlık → liste `xs`;
                                    // segmentin 44 pt dokunma alanı üst/alt
                                    // 8 pt şeffaf pay ekler.
                                    const SizedBox(height: SandikSpace.sm),
                                    _ListeBasligi(
                                      adet: filteredPositions.length,
                                      secici: benGorunumu
                                          ? _ToplamBugunSecici(
                                              bugun: _bugunModu,
                                              onSec: (b) => ref
                                                  .read(portfoyBugunModuProvider
                                                      .notifier)
                                                  .set(b),
                                            )
                                          : null,
                                    ),
                                    // Altın grubu seçiliyken toplam gram
                                    // (Ar-Ge 7 Kas 18:06 #1). Hesap yalnız
                                    // bu süzgeçte yapılır; satır kendi
                                    // içinde gizli bakiyeye ve gramsız
                                    // portföye (yalnız ons) susar.
                                    if (secili?.tur == AssetType.altin)
                                      AltinGramSatiri(
                                        ozet: AltinGramOzeti
                                            .sahiplerdenHesapla(ownerLots),
                                        gizli: ref
                                            .watch(gosterimBazParaProvider)
                                            .gizli,
                                      ),
                                    const SizedBox(height: SandikSpace.xs),
                                    ..._AssetList(
                                      bugun: _bugunModu
                                          ? _BugunVerisi(gunDegisimi)
                                          : null,
                                      vurgulanan: _vurgulanan,
                                      vurguNo: _vurguNo,
                                      vurguAnahtari: _vurguAnahtari,
                                      positions: filteredPositions,
                                      siraKaydirma: _siraKaydirma,
                                      pState: pState,
                                      baz: ref.watch(gosterimBazParaProvider),
                                      currentUserId: currentUserId,
                                      // Ham `CupertinoPageRoute` + korumasız
                                      // push: satıra hızlı iki dokunuş aynı
                                      // detay ekranını iki kez açıyor, Android'de
                                      // de iOS geçişi veriyordu (2026-09-23
                                      // denetimi F21).
                                      heroAcik: RemoteConfigService
                                          .instance.varlikHeroGecisi,
                                      onTap: (p, hero) => pushGuarded(
                                        context,
                                        adaptiveRoute<void>(
                                            settings: const RouteSettings(name: 'asset_detail'),
                                            builder: (_) => AssetDetailScreen(
                                                  asset: p.asDisplayAsset(),
                                                  showBackButton: true,
                                                  lots: p.lots,
                                                  heroEtiketi: hero,
                                                )),
                                      ),
                                      // Basma anında seri ön isteği: geçiş
                                      // animasyonu boyunca ağ boş kalmasın.
                                      onBasildi: (p) =>
                                          AssetDetailScreen.seriyiOnIste(
                                              p.asDisplayAsset(),
                                              ref.read(seciliDonemProvider)),
                                      onDelete: (p) =>
                                          _confirmDelete(context, ref, p),
                                      // Varlık ekranının işlem çubuğuyla
                                      // AYNI kod yolu (`pozisyonIslemiAc`).
                                      onAdd: (p) => pozisyonIslemiAc(
                                          context, ref,
                                          varlik: p.asDisplayAsset(),
                                          islem: PozisyonIslemi.al),
                                      onRemove: (p) => pozisyonIslemiAc(
                                          context, ref,
                                          varlik: p.asDisplayAsset(),
                                          islem: PozisyonIslemi.sat),
                                      onDividend: (p) => pozisyonIslemiAc(
                                          context, ref,
                                          varlik: p.asDisplayAsset(),
                                          islem: PozisyonIslemi.temettu),
                                      onTasi: tasimaAcik
                                          ? (p) => pozisyonuTasiAkisi(
                                              context, ref, p.asDisplayAsset())
                                          : null,
                                      onGuncelle: guncelleDurumu ==
                                              VarlikGuncellemeDurumu.gizli
                                          ? null
                                          : (p) => varligiGuncelleAkisi(
                                              context, ref,
                                              gorunum: p.asDisplayAsset(),
                                              lotlar: p.lots),
                                    ).kartlar(),
                                    if (sattiklarin) const SattiklarinSatiri(),
                                ];
                              })(partnerAssetsAsync.valueOrNull!)),
                      ],
                    ))),
                    ),
                  ),
                ),
                )),
        ),
      ),
    );
  }
}

// ── Gövde sekmesi ───────────────────────────────────────────────────────────

/// `Varlıklarım | Takip Listesi` seçicisi.
///
/// ## Neden burada (üst barda ikon DEĞİL, alt barda sekme DEĞİL)
/// Takip listesi ilk olarak Ana ekranın üst barına ikon olarak kondu. Orası
/// zaten dört düğme taşıyordu ve satır o hâliyle bile taşıyordu: marka
/// rozetinin `Flexible`+`FittedBox` sarmalayıcısı 17px'lik bir taşmayı
/// kapatmak için eklenmişti. Beşinci düğme HIG'in navigation bar kuralını
/// çiğniyordu ("Don't overcrowd with too many buttons" — Severity: High).
/// Portföy'ün üst barı da üç kontrol taşıyor; oraya taşımak sorunu yalnızca
/// yer değiştirirdi.
///
/// Sonra listenin EN DİBİNE, 32pt boşluktan sonra bir satır olarak kondu.
/// Orada kimse bulamadı — kullanıcı bulgusu bunun üzerine geldi.
///
/// Alt gezinme çubuğuna beşinci sekme de olmaz: bar zaten
/// Ana·Portföy·[+]·Performans·Profil ile dolu ve aynı HIG kuralına girer.
///
/// Geriye kalan doğru yer gövdenin EN ÜSTÜ: bir dokunuşla görünür, hiçbir
/// bar kalabalıklaşmaz, ve ortak seçici "Varlıklarım" dalının içinde kaldığı
/// için iki yatay seçici asla yan yana çizilmez.
///
/// ## Neden sayı rozeti var
/// Sekme, altındaki içerik görünmediğinde ne olduğunu söylemeli. Boş bir
/// takip listesiyle dolu bir liste arasındaki farkı sekmeye dokunmadan
/// görmek, dokunmaya değip değmeyeceğini söyler.
class _BodyTabs extends StatelessWidget {
  const _BodyTabs({
    required this.selected,
    required this.count,
    required this.onChanged,
  });

  final int selected;
  final int count;
  final ValueChanged<int> onChanged;

  // Kabuk ortak [SandikSegment] (tek seçici, 2026-10-08 — yol haritası
  // 2.12). Eskiden amber dolgulu, kendi elle yazılmış bir segmentti; hemen
  // altındaki ortak seçici (`OrtakSecici`) kayan zeminliydi ve aynı ekranda
  // iki farklı "birini seç" görünüşü vardı. Dokunma hedefi (≥ 44 pt,
  // `SandikTouch`), seçili/düğme semantiği ve seçiliye dokunuşun yok
  // sayılması artık bileşenin sözleşmesi; burada tekrar yazılmaz.
  @override
  Widget build(BuildContext context) {
    final etiketler = [context.l10n.myAssets, context.l10n.watchlist];
    final rozetler = <int?>[null, count > 0 ? count : null];
    return SandikSegment(
      adet: 2,
      secili: selected,
      onSec: onChanged,
      // Rozetli sekme sayıyı da okutur ("Takip listesi, 3 varlık").
      semantik: (i) => rozetler[i] == null
          ? etiketler[i]
          : context.l10n.tabSemanticsCount(etiketler[i], rozetler[i]!),
      oge: (context, i, secili) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              etiketler[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
          if (rozetler[i] != null) ...[
            const SizedBox(width: SandikSpace.sm),
            _SayiRozeti(sayi: rozetler[i]!),
          ],
        ],
      ),
    );
  }
}

/// Gövde sekmesindeki sayı rozeti. Seçimden bağımsız tek ton: seçim artık
/// amber dolgu değil kayan nötr zemin olduğu için rozetin seçiliye göre
/// renk tersinmesi (onAmber) gereksizleşti.
class _SayiRozeti extends StatelessWidget {
  const _SayiRozeti({required this.sayi});

  final int sayi;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: SandikSpace.sm, vertical: 1),
        decoration: BoxDecoration(
          color: context.c.amberFill.withValues(alpha: 0.20),
          borderRadius: BorderRadius.circular(SandikRadius.sm),
        ),
        child: Text(
          '$sayi',
          style: context.t.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: context.c.amberText,
          ),
        ),
      );
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends ConsumerWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Kapanmış pozisyonu olan kullanıcı "Henüz varlık eklenmemiş" görmez
    // (2026-11-21): her şeyi sattı, varlık eklemişti; Sattıkların satırı altta.
    final metin = ref.watch(sattiklarinProvider).isNotEmpty
        ? context.l10n.portfoyAcikPozisyonYok
        : context.l10n.noAssetsYet;
    // Sabit 300 değil ALT sınır: büyük yazıda (3,1×) ikon + metin 300'ü
    // aşıp 28 px taşıyordu (büyük yazı taraması 2026-10-12).
    //
    // Bayrak `goz_alici`: ortak boş durum `SandikBosDurum` (Ar-Ge 5 Kas
    // 22:40 #6; tek cümlelik boşluk, düz değiş tokuş). Metin text36'dan
    // ortak bileşenin text58'ine çıkar — anlam taşıyan metin text36'da
    // kalmamalı (HIG kontrast). Kapalıyken eski ikon + metin birebir.
    if (RemoteConfigService.instance.gozAlici) {
      return Container(
        constraints: const BoxConstraints(minHeight: 300),
        alignment: Alignment.center,
        child: SandikBosDurum(metin: metin),
      );
    }
    return Container(
      constraints: const BoxConstraints(minHeight: 300),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_rounded, size: 64, color: context.c.text36),
          const SizedBox(height: 16),
          Text(metin,
              style: context.t.bodyMedium?.copyWith(color: context.c.text36)),
        ],
      ),
    );
  }
}

// ── Küçük halka (sadeleştirme 2; bayrak `portfoy_dagilim_cubugu` emekli) ──────

/// Tür başına pay — küçük halkanın verisi, büyükten küçüğe.
///
/// Hesap halkanınkiyle AYNI (`pState.toTRY(totalValue, currency)` toplamı):
/// küçük halka ile büyük halka sayfası aynı yüzdeleri göstermeli. `build()` dışında,
/// saf fonksiyon olarak durur ki test edilebilsin.
///
/// [pazarAyir] (bayrak `abd_hisse`): hisse BIST ve ABD diye iki dilime
/// bölünür (`PortfoyGrubu`); kapalıyken birebir tür başına.
List<({PortfoyGrubu grup, double tutar, double pay})> turDagilimi(
    List<Asset> varliklar, PortfolioState pState,
    {bool pazarAyir = false}) {
  final toplamlar = <PortfoyGrubu, double>{};
  var toplam = 0.0;
  for (final a in varliklar) {
    final v = pState.toTRY(a.totalValue, a.currency);
    final g = PortfoyGrubu.of(a, pazarAyir: pazarAyir);
    toplamlar[g] = (toplamlar[g] ?? 0) + v;
    toplam += v;
  }
  final sirali = toplamlar.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return [
    for (final e in sirali)
      (grup: e.key, tutar: e.value, pay: toplam > 0 ? e.value / toplam : 0.0),
  ];
}

/// Büyük halkanın yerine geçen kompakt kart: solda küçük halka (ortasında
/// toplam), sağda tür lejantı.
///
/// yasin'in seçimi (2026-10-08, "C"): ince dağılım şeridi listeyi öne
/// alıyordu ama Portföy sekmesinin vitrin hissini kaybettiriyordu; küçük
/// halka ikisini birden tutar. ~390pt'lik halka ~150pt'ye iner, ilk ekranda
/// görünen varlık sayısı bugünkü halkaya göre artar.
///
/// - Halka ilk kurulumda saat yönünde dönerek dolar (hareketi azalt açıkken
///   doğrudan dolu çizilir).
/// - Lejant satırı halka dilimiyle aynı işi yapar (`onTypeSelected`): türe
///   süzer; seçili satıra yeniden dokunmak süzgeci kaldırır. Seçim durumu
///   ebeveynin `_filteredType`'ıdır, böylece büyük halkada yapılan seçim de
///   burada görünür.
/// - Halkaya dokunmak büyük halkayı alt sayfada açar.
///
/// Lejant (2026-10-09, yasin: "çeşit az da çok da olsa eşit büyüklükte alan
/// kaplamalı … müşteri kaydırabileceğini anlamalı"). İlk sürüm en çok 4
/// satır gösterip fazlasını "+N tür" satırına saklıyordu: on türlü portföyde
/// yedi tür tek satırın arkasında kalıyor, üç türlü portföyde sağ sütun boş
/// görünüyordu. Şimdi:
/// - Yükseklik SABİT ([_lejantSatirSayisi] × [SandikTouch.min] + nokta
///   satırı); tür sayısı kartın boyunu değiştirmez, liste hep aynı yerden
///   başlar.
/// - Genişlik elverince iki sütun; hücre iki satır (ad üstte, yüzde altta)
///   ki ad hiç kısalmasın. Dar alanda ya da büyük metin ayarında tek sütun,
///   tek satırlık hücre.
/// - Sığmayan tür SAKLANMAZ: lejant yatay sayfalara bölünür, altında sayfa
///   noktaları (`SayfaNoktalari`) durur — kaydırılabileceğini nokta söyler.
///   Dikey kaydırma bilerek yok: dış liste zaten dikey, iç kaydırma onunla
///   çakışırdı. Büyük halkada (alt sayfa) seçilen tür başka sayfadaysa
///   lejant o sayfaya kayar.
/// - Küçük türler KATLANMAZ (kullanıcı kuralı 2026-10-10: "hâlâ Diğer
///   var"). İlk sürüm %2'nin altındakileri "Diğer (N)" diye tek öğeye
///   topluyordu; adı görünmeyen tür, "+N tür" satırıyla aynı saklamaydı.
///   Her tür kendi hücresinde; sığmayan sonraki sayfaya geçer. Bedeli:
///   14pt halkada %1'lik dilim ince görünür — seçimi lejanttan yapılır.
///   `lejantKatla` eşiği bu yüzden 0.
class _KucukHalka extends StatefulWidget {
  const _KucukHalka({
    required this.dilimler,
    required this.secili,
    required this.baz,
    required this.onTypeSelected,
    required this.onHalka,
  });

  final List<({PortfoyGrubu grup, double tutar, double pay})> dilimler;
  final PortfoyGrubu? secili;
  final BazPara baz;
  final ValueChanged<PortfoyGrubu?> onTypeSelected;
  final VoidCallback onHalka;

  @override
  State<_KucukHalka> createState() => _KucukHalkaState();
}

/// Lejant öğesi. [tur] `null` ise birden çok küçük türün katlandığı
/// "Diğer (N)" öğesidir; [sayi] katlanan tür adedi.
class LejantOgesi {
  const LejantOgesi({
    required this.tur,
    required this.tutar,
    required this.pay,
    this.sayi = 1,
  });

  final PortfoyGrubu? tur;
  final double tutar;
  final double pay;
  final int sayi;

  bool get katlanmis => tur == null;
}

/// Payı [esik]in altındaki dilimleri tek "Diğer" öğesine katlar; sıra
/// korunur (katlanan öğe sonda). Tek küçük dilim olduğu gibi kalır:
/// katlamak hiçbir şey kazandırmaz, adını saklardı. `build()` dışında saf
/// fonksiyon ki test edilebilsin.
///
/// Varsayılan eşik 0 = HİÇBİR tür katlanmaz (kullanıcı kuralı 2026-10-10,
/// bkz. [_KucukHalka]); ilk sürümde 0,02 idi.
List<LejantOgesi> lejantKatla(
  List<({PortfoyGrubu grup, double tutar, double pay})> dilimler, {
  double esik = 0,
}) {
  final kucuk = dilimler.where((d) => d.pay < esik).toList();
  final sonuc = <LejantOgesi>[
    for (final d in dilimler)
      if (d.pay >= esik || kucuk.length == 1)
        LejantOgesi(tur: d.grup, tutar: d.tutar, pay: d.pay),
  ];
  if (kucuk.length > 1) {
    sonuc.add(LejantOgesi(
      tur: null,
      tutar: kucuk.fold(0.0, (s, d) => s + d.tutar),
      pay: kucuk.fold(0.0, (s, d) => s + d.pay),
      sayi: kucuk.length,
    ));
  }
  return sonuc;
}

/// [adet] öğe, sayfada [sayfaBasina] öğeyle kaç sayfa eder (en az 1).
int lejantSayfaSayisi(int adet, int sayfaBasina) =>
    adet <= 0 ? 1 : (adet + sayfaBasina - 1) ~/ sayfaBasina;

/// Lejant sayfasının en çok satır sayısı (4 × 44pt dokunma hedefi). Az
/// türde lejant dolu satır kadar uzar, en az halka boyunda (5 Kas 20:45).
const _lejantSatirSayisi = 4;

/// İki sütun için gereken en az genişlik. Hücre iki satır (ad + yüzde);
/// en uzun tür adı ("Eurobond", 13pt) ~60pt + nokta ve boşluklar ~75pt;
/// iki hücre + ara boşluk 150pt'nin altında sığmaz, tek sütuna düşülür.
const _ikiSutunEnAz = 150.0;

/// Bu ölçeğin üstünde iki satırlı hücre 44pt'ye sığmaz; tek sütun + tek
/// satır (yüzde adın yanında) kullanılır.
const _ikiSutunMetinOlcegi = 1.3;

/// Küçük halkanın kutusu (pt).
const double _halkaCapi = 120;

/// Küçük halkada [konum]un altındaki dilimin türü; ortaya (ya da kutu
/// dışına) düşen dokunuş → `null`.
///
/// Yerleşim `_KucukHalkaRessami`nın dolu hâliyle aynı: tepeden başlar,
/// saat yönünde, [dilimler] sırasıyla. Halka bandı parmak için cömert
/// tutulur (çizgi 14pt, kabul bandı iç kenardan bir çizgi kalınlığı daha
/// içeri): 14pt'lik çizgiye isabet etmek 44pt hedef kuralını karşılamaz.
/// Anahtar türü serbest ([T]): ekran [PortfoyGrubu] verir.
T? kucukHalkaDilimi<T>(
  List<({T tur, double pay})> dilimler,
  Offset? konum,
  Size boyut,
) {
  if (konum == null || dilimler.isEmpty) return null;
  final merkez = boyut.center(Offset.zero);
  final v = konum - merkez;
  final r = v.distance;
  final dis = boyut.shortestSide / 2;
  final ic = dis - _KucukHalkaRessami._seciliKalinlik -
      _KucukHalkaRessami._kalinlik;
  if (r < ic || r > dis) return null;
  // Ekran koordinatında y aşağı: atan2 saat yönünde artar. Tepeye göre aç.
  var aci = math.atan2(v.dy, v.dx) + math.pi / 2;
  if (aci < 0) aci += 2 * math.pi;
  final oran = aci / (2 * math.pi);
  var birikim = 0.0;
  for (final d in dilimler) {
    birikim += d.pay;
    if (oran < birikim) return d.tur;
  }
  return dilimler.last.tur;
}

class _KucukHalkaState extends State<_KucukHalka>
    with SingleTickerProviderStateMixin {
  /// Dolma süresi: bir durum geçişinden uzun, "akış" ölçeğinde — göz
  /// halkanın döndüğünü fark etmeli ama listeyi beklememeli.
  late final AnimationController _dolum = AnimationController(
    vsync: this,
    duration: SandikMotion.flow + SandikMotion.surface,
  );
  bool _kuruldu = false;

  /// Son parmak inişinin halka içindeki yeri (bayrak `goz_alici`): dokunma
  /// `SandikTappable`'dan konumsuz gelir; `Listener` jest yarışına girmeden
  /// konumu saklar.
  Offset? _sonDokunus;

  /// Halkaya dokunuş. Bayrak kapalıyken birebir eski: büyük halka açılır.
  ///
  /// Bayrak `goz_alici` açıkken (göz alıcılık B, 2026-10-09): dilime dokunmak
  /// o türü seçer (lejant satırıyla AYNI iş, `onTypeSelected`) — dilim
  /// kalınlaşıp öne çıkar, ortadaki tutar o dilime geçer. Seçili dilime
  /// ikinci dokunuş seçimi KALDIRIR ("Tümü"ye döner; lejant satırının ve
  /// büyük halkanın ikinci dokunuşuyla aynı). Ortaya dokunuş büyük halkayı
  /// açar. İlk sürümde ikinci dokunuş da büyük halkayı açıyordu; kullanıcı
  /// filtreden çıkmak isterken detay sayfasına düşüyordu (TestFlight
  /// 2026-10-10: "tekrar tıklayınca Tümü default state'e geçmesi lazım ama
  /// detaylı sayfa açıyor"). Neden: halka
  /// dokunulabilir görünüyordu ama hangi dilime basılırsa basılsın aynı alt
  /// sayfayı açıyordu; parmağın altındaki dilim tepki vermiyordu. Ekran
  /// okuyucu için düğüm değişmedi ("halkayı aç"); tür seçimi lejantta.
  void _halkayaDokunuldu() {
    if (!RemoteConfigService.instance.gozAlici) {
      widget.onHalka();
      return;
    }
    // Çizilen dilimlerle aynı küme: katlanmış "Diğer" dilimi `null` döner
    // → büyük halka açılır (orada türler tek tek).
    final d = kucukHalkaDilimi(
      [for (final o in lejantKatla(widget.dilimler)) (tur: o.tur, pay: o.pay)],
      _sonDokunus,
      const Size.square(_halkaCapi),
    );
    if (d == null) {
      widget.onHalka();
      return;
    }
    SandikHaptic.selection.perform();
    widget.onTypeSelected(d == widget.secili ? null : d);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_kuruldu) return;
    _kuruldu = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _dolum.value = 1;
    } else {
      _dolum.forward();
    }
  }

  @override
  void dispose() {
    _dolum.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dilimler = widget.dilimler;
    if (dilimler.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final secili = widget.secili;
    final seciliDilim = secili == null
        ? null
        : dilimler.where((d) => d.grup == secili).firstOrNull;
    final toplam = dilimler.fold<double>(0, (s, d) => s + d.tutar);

    final ogeler = lejantKatla(dilimler);
    // Seçili tür katlanmış gruptaysa (büyük halkada seçildi) halkada ve
    // lejantta "Diğer (N)" vurgulanır — seçim görünmez kalmasın.
    final seciliKatlanmis =
        secili != null && !ogeler.any((o) => o.tur == secili);
    final katlanmisRenk = context.c.text36;
    final halkaDilimleri = [
      for (final o in ogeler)
        (
          renk: o.tur?.color ?? katlanmisRenk,
          pay: o.pay,
          secili: o.katlanmis ? seciliKatlanmis : o.tur == secili,
        ),
    ];

    return SandikCard(
      padding: const EdgeInsets.fromLTRB(
          SandikSpace.md, SandikSpace.smd, SandikSpace.sm, SandikSpace.smd),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l10n.s3HalkayiAc,
            child: SandikTappable(
              soluk: true,
              haptic: SandikHaptic.none,
              onTap: _halkayaDokunuldu,
              child: Listener(
                onPointerDown: (e) => _sonDokunus = e.localPosition,
                child: SizedBox.square(
                  dimension: _halkaCapi,
                  child: ExcludeSemantics(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: AnimatedBuilder(
                              animation: _dolum,
                              builder: (context, _) =>
                                  // Bayrak `goz_alici`: seçilen dilim bir anda
                                  // değil, `state` süresinde kalınlaşır;
                                  // ötekiler aynı sürede söner. Kapalıyken
                                  // `secim` hep 1 → birebir eski çizim.
                                  TweenAnimationBuilder<double>(
                                key: ValueKey(secili),
                                tween: Tween(
                                    begin: RemoteConfigService
                                            .instance.gozAlici
                                        ? 0
                                        : 1,
                                    end: 1),
                                duration: SandikMotion.stateOf(context),
                                curve: SandikMotion.enter,
                                builder: (context, secim, _) => CustomPaint(
                                  painter: _KucukHalkaRessami(
                                    dilimler: halkaDilimleri,
                                    herhangiSecili: secili != null,
                                    ilerleme: SandikMotion.glide
                                        .transform(_dolum.value),
                                    iz: context.c.overlay,
                                    secim: secim,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(SandikSpace.lg),
                          child: AnimatedSwitcher(
                            duration: SandikMotion.stateOf(context),
                            switchInCurve: SandikMotion.enter,
                            switchOutCurve: SandikMotion.exit,
                            child: _merkez(context, seciliDilim, toplam),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: SandikSpace.smd),
          Expanded(
            child: _Lejant(
              key: const ValueKey('kucuk-halka-lejant'),
              ogeler: ogeler,
              secili: secili,
              seciliKatlanmis: seciliKatlanmis,
              katlanmisRenk: katlanmisRenk,
              onTypeSelected: widget.onTypeSelected,
              onHalka: widget.onHalka,
            ),
          ),
        ],
      ),
    );
  }

  /// Halkanın ortası: süzgeç yokken toplam, varken seçili türün payı ve
  /// tutarı (büyük halkanın ortasıyla aynı mantık).
  Widget _merkez(
    BuildContext context,
    ({PortfoyGrubu grup, double tutar, double pay})? d,
    double toplam,
  ) {
    final renk = d?.grup.color ?? context.c.gold;
    return FittedBox(
      key: ValueKey(d?.grup),
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Bayrak `goz_alici`: toplam fiyat turunda değişince haneler
          // döner (gerekçe `para_metni.dart`). Seçili dilimin yüzdesi düz
          // kalır: dilim değişimi "artış" değildir.
          if (d == null && RemoteConfigService.instance.gozAlici)
            ParaMetni(
              widget.baz.fmt(toplam),
              stil: context.t.numMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: renk,
              ),
            )
          else
            Text(
              d == null
                  ? widget.baz.fmt(toplam)
                  : fmtPct(d.pay * 100, digits: 1),
              style: context.t.numMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: renk,
              ),
            ),
          Text(
            d == null ? context.l10n.total : widget.baz.fmt(d.tutar),
            style: context.t.labelSmall?.copyWith(color: context.c.text36),
          ),
        ],
      ),
    );
  }
}

/// Sabit boylu, sayfalı tür lejantı (gerekçe `_KucukHalka`).
class _Lejant extends StatefulWidget {
  const _Lejant({
    super.key,
    required this.ogeler,
    required this.secili,
    required this.seciliKatlanmis,
    required this.katlanmisRenk,
    required this.onTypeSelected,
    required this.onHalka,
  });

  final List<LejantOgesi> ogeler;
  final PortfoyGrubu? secili;
  final bool seciliKatlanmis;
  final Color katlanmisRenk;
  final ValueChanged<PortfoyGrubu?> onTypeSelected;
  final VoidCallback onHalka;

  @override
  State<_Lejant> createState() => _LejantState();
}

class _LejantState extends State<_Lejant> {
  final PageController _sayfa = PageController();
  int _sayfaNo = 0;

  /// Son yerleşimde sayfa başına öğe (sütun × satır). `didUpdateWidget`
  /// `LayoutBuilder` dışında çalıştığı için buradan okur.
  int _sayfaBasina = _lejantSatirSayisi;

  @override
  void didUpdateWidget(_Lejant eski) {
    super.didUpdateWidget(eski);
    final s = widget.secili;
    if (s == null || s == eski.secili) return;
    final i = widget.ogeler.indexWhere((o) => o.tur == s);
    // Seçili grup katlanmışsa (lejantta yok) "Diğer" son öğedir.
    final hedef = (i < 0 ? widget.ogeler.length - 1 : i) ~/ _sayfaBasina;
    if (hedef != _sayfaNo && _sayfa.hasClients) {
      _sayfa.animateToPage(
        hedef,
        duration: SandikMotion.stateOf(context),
        curve: SandikMotion.enter,
      );
    }
  }

  @override
  void dispose() {
    _sayfa.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, k) {
      final buyukMetin =
          MediaQuery.textScalerOf(context).scale(1) > _ikiSutunMetinOlcegi;
      final sutun = !buyukMetin && k.maxWidth >= _ikiSutunEnAz ? 2 : 1;
      // Satır boyu büyük yazıda metinle büyür (Dynamic Type, 320pt × 3.0'da
      // 44pt'lik satıra tek satır metin sığmıyor, lejant alttan taşıyordu).
      // Boy yine tür sayısından bağımsız: yalnız metin ölçeği değiştirir.
      final govde = context.t.bodyMedium;
      final metinSatiri = MediaQuery.textScalerOf(context)
          .scale((govde?.fontSize ?? 14) * (govde?.height ?? 1.4));
      final satirBoyu = metinSatiri + SandikSpace.sm > SandikTouch.min
          ? metinSatiri + SandikSpace.sm
          : SandikTouch.min;
      final sayfaBasina = sutun * _lejantSatirSayisi;
      _sayfaBasina = sayfaBasina;
      final sayfaSayisi = lejantSayfaSayisi(widget.ogeler.length, sayfaBasina);
      final sayfaNo = _sayfaNo.clamp(0, sayfaSayisi - 1);

      Widget sayfaKur(int s) => _LejantSayfasi(
            ogeler: widget.ogeler.skip(s * sayfaBasina).take(sayfaBasina).toList(),
            sutun: sutun,
            secili: widget.secili,
            seciliKatlanmis: widget.seciliKatlanmis,
            katlanmisRenk: widget.katlanmisRenk,
            onTypeSelected: widget.onTypeSelected,
            onHalka: widget.onHalka,
          );

      // Lejant gereken satır kadar uzar, en az halka boyunda (Ar-Ge 5 Kas
      // 20:45 #2, müşteri YAP). Eskiden HEP 4 satır yer tutuyordu: 4 türlü
      // portföyde iki sütun = 2 satır doluyken kart halkanın ~1,7 katıydı,
      // üstte ve altta boş bant kalıyordu. Satır yine 44 pt; birden çok
      // sayfada 4 satır kalır ki sayfa çevirince kart boyu oynamasın.
      final doluSatir = sayfaSayisi > 1
          ? _lejantSatirSayisi
          : ((widget.ogeler.length + sutun - 1) ~/ sutun)
              .clamp(1, _lejantSatirSayisi);
      final lejantBoyu =
          math.max(doluSatir * satirBoyu, _halkaCapi - SandikSpace.sm);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: lejantBoyu,
            child: sayfaSayisi == 1
                ? sayfaKur(0)
                : PageView.builder(
                    controller: _sayfa,
                    itemCount: sayfaSayisi,
                    onPageChanged: (i) => setState(() => _sayfaNo = i),
                    itemBuilder: (_, i) => sayfaKur(i),
                  ),
          ),
          // Nokta satırı tek sayfada da yer tutar: kartın boyu sayfa
          // sayısıyla oynamasın.
          SizedBox(
            height: SandikSpace.sm,
            child: Center(
              child: SayfaNoktalari(sayi: sayfaSayisi, secili: sayfaNo),
            ),
          ),
        ],
      );
    });
  }
}

/// Bir lejant sayfası: [_lejantSatirSayisi] satır, [sutun] sütun; öğeler
/// satır satır dolar, boş yuvalar yer tutar.
class _LejantSayfasi extends StatelessWidget {
  const _LejantSayfasi({
    required this.ogeler,
    required this.sutun,
    required this.secili,
    required this.seciliKatlanmis,
    required this.katlanmisRenk,
    required this.onTypeSelected,
    required this.onHalka,
  });

  final List<LejantOgesi> ogeler;
  final int sutun;
  final PortfoyGrubu? secili;
  final bool seciliKatlanmis;
  final Color katlanmisRenk;
  final ValueChanged<PortfoyGrubu?> onTypeSelected;
  final VoidCallback onHalka;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget hucre(int i) {
      if (i >= ogeler.length) return const Expanded(child: SizedBox.shrink());
      final o = ogeler[i];
      final tur = o.tur;
      final secildi = tur == null ? seciliKatlanmis : tur == secili;
      return Expanded(
        child: _LejantSatiri(
          renk: tur?.color ?? katlanmisRenk,
          etiket:
              tur == null ? l10n.s3DigerKatlanan(o.sayi) : tur.labelOf(l10n),
          deger: fmtPct(o.pay * 100, digits: 1),
          secili: secildi,
          soluk: (secili != null || seciliKatlanmis) && !secildi,
          ikiSatir: sutun > 1,
          onTap: tur == null
              ? onHalka
              : () => onTypeSelected(secili == tur ? null : tur),
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (var r = 0; r < _lejantSatirSayisi; r++)
          if (r * sutun < ogeler.length)
            Row(
              children: [
                for (var c = 0; c < sutun; c++) ...[
                  if (c > 0) const SizedBox(width: SandikSpace.sm),
                  hucre(r * sutun + c),
                ],
              ],
            ),
      ],
    );
  }
}

/// Lejant hücresi: görsel ~28pt, dokunma hedefi 44pt (`SandikTouch.min`).
/// [ikiSatir] iki sütunlu lejantta: yüzde adın altına iner ki dar hücrede
/// ad kısalmasın ("metin tam okunur" kuralı).
class _LejantSatiri extends StatelessWidget {
  const _LejantSatiri({
    required this.renk,
    required this.etiket,
    required this.deger,
    required this.secili,
    required this.soluk,
    required this.onTap,
    this.ikiSatir = false,
  });

  final Color renk;
  final String etiket;
  final String deger;
  final bool secili;
  final bool soluk;
  final bool ikiSatir;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final etiketStili = context.t.bodyMedium?.copyWith(
      fontWeight: secili ? FontWeight.w600 : FontWeight.w500,
      color: secili ? renk : context.c.text58,
    );
    final degerStili = (ikiSatir ? context.t.bodySmall : context.t.bodyMedium)
        ?.copyWith(
      fontWeight: FontWeight.w600,
      color: secili ? renk : context.c.text90,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      button: true,
      selected: secili,
      child: SandikTappable(
        soluk: true,
        haptic: SandikHaptic.none,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SandikTouch.min),
          child: AnimatedOpacity(
            duration: SandikMotion.stateOf(context),
            curve: SandikMotion.enter,
            opacity: soluk ? 0.45 : 1,
            child: LayoutBuilder(
              builder: (context, k) => Row(
                children: [
                  AnimatedContainer(
                    duration: SandikMotion.stateOf(context),
                    curve: SandikMotion.enter,
                    width: secili ? SandikSpace.smd : SandikSpace.sm,
                    height: secili ? SandikSpace.smd : SandikSpace.sm,
                    decoration:
                        BoxDecoration(color: renk, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: SandikSpace.sm),
                  if (ikiSatir)
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(etiket,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: etiketStili),
                          Text(deger, style: degerStili),
                        ],
                      ),
                    )
                  else ...[
                    // Büyük yazıda etiket kısaltılır, yüzde her zaman görünür.
                    Expanded(
                      child: Text(
                        etiket,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: etiketStili,
                      ),
                    ),
                    const SizedBox(width: SandikSpace.sm),
                    // Yüzde dar hücrede (320pt × 3.0) kendisi de sığmayabilir:
                    // taşmak yerine küçülür; etiket sıfıra kadar kısalır.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: math.max(
                            0,
                            k.maxWidth -
                                SandikSpace.smd -
                                SandikSpace.sm -
                                SandikSpace.sm),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(deger, style: degerStili),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Küçük halkayı çizer. [ilerleme] 0→1: halka tepeden saat yönünde dolarken
/// bütünü çeyrek tur geriden döner ("dönerek dolma"); 1'de büyük halkayla
/// aynı yerleşim (tepeden başlar, büyükten küçüğe). Dilimler lejantla
/// birebir (her tür kendi dilimi; katlama yok).
class _KucukHalkaRessami extends CustomPainter {
  _KucukHalkaRessami({
    required this.dilimler,
    required this.herhangiSecili,
    required this.ilerleme,
    required this.iz,
    this.secim = 1,
  });

  final List<({Color renk, double pay, bool secili})> dilimler;
  final bool herhangiSecili;
  final double ilerleme;
  final Color iz;

  /// Seçim geçişinin ilerlemesi 0→1: seçili dilim [_kalinlik]'tan
  /// [_seciliKalinlik]'a kalınlaşır, ötekiler tam renkten 0,3'e söner.
  final double secim;

  static const _kalinlik = 14.0;
  static const _seciliKalinlik = 19.0;

  /// Dilimler arası boşluk (radyan); tek dilimde boşluk yok.
  static const _bosluk = 0.06;

  /// Bu payın altındaki dilimde boşluk bırakılmaz: boşluk (≈%1) dilimi
  /// yutar, dilim hiç çizilmezdi.
  static const _boslukEsigi = 0.015;

  @override
  void paint(Canvas canvas, Size size) {
    final merkez = size.center(Offset.zero);
    final yaricap = size.shortestSide / 2 - _seciliKalinlik / 2;
    final kutu = Rect.fromCircle(center: merkez, radius: yaricap);

    // Boş iz: dolma sırasında halkanın nereye varacağı görünsün.
    canvas.drawCircle(
      merkez,
      yaricap,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _kalinlik
        ..color = iz,
    );

    final tam = 2 * math.pi;
    final dolu = tam * ilerleme;
    var bas = -math.pi / 2 - (math.pi / 2) * (1 - ilerleme);
    var cizilen = 0.0;
    for (final d in dilimler) {
      final aci = tam * d.pay;
      final kalan = dolu - cizilen;
      if (kalan <= 0) break;
      final bosluk =
          dilimler.length > 1 && d.pay >= _boslukEsigi ? _bosluk : 0.0;
      final gorunen = math.min(aci, kalan) - bosluk;
      if (gorunen > 0) {
        canvas.drawArc(
          kutu,
          bas + bosluk / 2,
          gorunen,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = d.secili
                ? _kalinlik + (_seciliKalinlik - _kalinlik) * secim
                : _kalinlik
            ..color = d.renk.withValues(
                alpha: !herhangiSecili || d.secili ? 1 : 1 - 0.7 * secim),
        );
      }
      bas += aci;
      cizilen += aci;
    }
  }

  @override
  bool shouldRepaint(_KucukHalkaRessami eski) =>
      eski.ilerleme != ilerleme ||
      eski.herhangiSecili != herhangiSecili ||
      eski.secim != secim ||
      eski.iz != iz ||
      !listEquals(eski.dilimler, dilimler);
}

// ── Donut Chart ───────────────────────────────────────────────────────────────

class _AssetTypeDonut extends StatefulWidget {
  final List<Asset> assets;
  final PortfolioState pState;
  final BazPara baz;
  final void Function(PortfoyGrubu?) onTypeSelected;

  /// Hisse BIST/ABD diye iki dilim mi (bayrak `abd_hisse`, `PortfoyGrubu`).
  final bool pazarAyir;

  /// Halka açılırken seçili gelecek tür (küçük halkanın büyük halka
  /// sayfası; bkz. `_halkayiAc`). Ekrandaki eski halka ve onun liste
  /// süzgecine uyma (`secili`/`denetimli`, TestFlight 2026-10-10) bayrak
  /// `portfoy_dagilim_cubugu` emekliye ayrılınca 2026-10-20'de kalktı;
  /// halka artık yalnız bu sayfada.
  final PortfoyGrubu? baslangicTuru;

  /// Altın diliminin gram satırı ([AltinGramSatiri]); `null` → satır yok.
  final AltinGramOzeti? altinGram;
  const _AssetTypeDonut(
      {required this.assets,
      required this.pState,
      required this.baz,
      required this.onTypeSelected,
      this.pazarAyir = false,
      this.baslangicTuru,
      this.altinGram});

  @override
  State<_AssetTypeDonut> createState() => _AssetTypeDonutState();
}

class _AssetTypeDonutState extends State<_AssetTypeDonut> {
  int? _touchedIndex;

  /// [_AssetTypeDonut.baslangicTuru] yalnız İLK kurulumda uygulanır; sonra
  /// seçim kullanıcının dokunuşudur.
  bool _baslangicUygulandi = false;

  /// Son çizilen dilimler (tür → pay) ve seçili dilim. Halka YALNIZ
  /// görünür bir değişimde morf eder (animasyon denetimi 2026-10-01,
  /// ölçüm): `PieChartData` dokunma geri çağrısı taşıdığı için fl_chart her
  /// kurulumu "yeni veri" sayıyor, fiyatı değişmeyen her 30 sn tikinde
  /// 12 kare boşuna boyuyordu. Paydaki binde birin altındaki oynama da
  /// gözle görülmez; o da anında uygulanır.
  List<(PortfoyGrubu, double)>? _oncekiPaylar;
  int? _oncekiDokunulan;

  bool _gorunurDegisti(
      List<MapEntry<PortfoyGrubu, double>> dilimler, double toplam) {
    final paylar = [
      for (final d in dilimler) (d.key, toplam > 0 ? d.value / toplam : 0.0),
    ];
    final eski = _oncekiPaylar;
    final eskiDokunulan = _oncekiDokunulan;
    _oncekiPaylar = paylar;
    _oncekiDokunulan = _touchedIndex;
    if (eski == null || eski.length != paylar.length) return true;
    if (eskiDokunulan != _touchedIndex) return true;
    for (var i = 0; i < paylar.length; i++) {
      if (eski[i].$1 != paylar[i].$1) return true;
      if ((eski[i].$2 - paylar[i].$2).abs() > 0.001) return true;
    }
    return false;
  }

  /// Dilim seçimini uygular (halka dokunuşu ve lejant aynı yoldan).
  ///
  /// Haptic burada, seçim GERÇEKTEN değiştiğinde bir kez (2026-11-11):
  /// dilim büyüyor ama parmak hiçbir şey hissetmiyordu. Lejant çipi
  /// `SandikHaptic.none` ile susturulu; titreşim çipte değil seçimde
  /// olduğu için iki yoldan da tek tık gelir, aynı seçime düşen dokunuş
  /// (ör. seçili olmayan alana dokunup zaten boş kalan seçim) susar.
  void _sec(int? newIdx, List<MapEntry<PortfoyGrubu, double>> sorted) {
    if (newIdx == _touchedIndex) return;
    SandikHaptic.selection.perform();
    setState(() => _touchedIndex = newIdx);
    widget.onTypeSelected(newIdx != null ? sorted[newIdx].key : null);
  }

  String _formatTL(double val) {
    // Ana ekran hero'suyla birebir aynı format: ₺1.234.567 (baz birimde)
    return widget.baz.fmt(val);
  }

  @override
  Widget build(BuildContext context) {
    final totals = <PortfoyGrubu, double>{};
    double totalVal = 0;
    for (final a in widget.assets) {
      final val = widget.pState.toTRY(a.totalValue, a.currency);
      final g = PortfoyGrubu.of(a, pazarAyir: widget.pazarAyir);
      totals[g] = (totals[g] ?? 0) + val;
      totalVal += val;
    }
    if (totals.isEmpty) return const SizedBox.shrink();

    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (!_baslangicUygulandi) {
      _baslangicUygulandi = true;
      final i = widget.baslangicTuru == null
          ? -1
          : sorted.indexWhere((e) => e.key == widget.baslangicTuru);
      if (i >= 0) _touchedIndex = i;
    }
    final morf = _gorunurDegisti(sorted, totalVal);
    final touched = _touchedIndex != null && _touchedIndex! < sorted.length
        ? sorted[_touchedIndex!]
        : null;

    // Ortada gösterilecek metin
    final centerLabel =
        touched != null ? touched.key.labelOf(context.l10n) : context.l10n.total;
    final centerValue =
        touched != null ? _formatTL(touched.value) : _formatTL(totalVal);
    final centerPct = touched != null
        ? fmtPct(touched.value / (totalVal > 0 ? totalVal : 1) * 100, digits: 1)
        : null;
    final centerColor = touched != null ? touched.key.color : context.c.gold;

    return Column(
      children: [
        SizedBox(
          width: 260,
          height: 260,
          child: Stack(
            children: [
              // RepaintBoundary: halka morf ederken (dilim seçimi, fiyat
              // tiki) kart listesiyle aynı katmanda boyanıyordu — her karede
              // bütün liste yeniden çiziliyordu. Süre/eğri token'dan: fl_chart
              // varsayılanı 150 ms DOĞRUSAL ve hareketi azalt'ı bilmez
              // (animasyon denetimi 2026-10-01).
              RepaintBoundary(
                child: PieChart(
                swapAnimationDuration:
                    morf ? SandikMotion.stateOf(context) : Duration.zero,
                swapAnimationCurve: SandikMotion.enter,
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      if (event is FlTapUpEvent) {
                        final idx =
                            response?.touchedSection?.touchedSectionIndex;
                        final newIdx =
                            (idx != null && idx >= 0 && idx < sorted.length)
                                ? (_touchedIndex == idx ? null : idx)
                                : null;
                        _sec(newIdx, sorted);
                      }
                    },
                  ),
                  sections: sorted.asMap().entries.map((e) {
                    final isTouched = e.key == _touchedIndex;
                    return PieChartSectionData(
                      color: e.value.key.color,
                      value: e.value.value,
                      radius: isTouched ? 42 : 34,
                      showTitle: false,
                    );
                  }).toList(),
                  sectionsSpace: 3,
                  centerSpaceRadius: 88,
                  startDegreeOffset: -90,
                ),
              ),
              ),
              // Orta blok seçim değişince kısa çapraz solar (2026-11-11):
              // dilim büyürken etiket/tutar/yüzde anında değişiyordu, göz
              // iki ayrı olay görüyordu. Anahtar SEÇİMİN etiketi — fiyat
              // tiki tutarı değiştirse de solma olmaz, yalnız dilim
              // değişince. Süre `stateOf`: hareketi azaltta sıfır, anlık.
              // Boyutlar ölçekten (ham 18/16/22 → headlineSmall 18 /
              // numMedium 16 / headlineMedium 20): Dynamic Type'a uyar;
              // 22 → 20 bilinçli, ölçekte 22 yok ve FittedBox zaten
              // uzun tutarı küçültüyor.
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: AnimatedSwitcher(
                    duration: SandikMotion.stateOf(context),
                    switchInCurve: SandikMotion.enter,
                    switchOutCurve: SandikMotion.enter,
                    child: Column(
                      key: ValueKey<String>(centerLabel),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (centerPct != null) ...[
                          Text(
                            centerPct,
                            style: context.t.numLarge
                                .merge(context.t.headlineSmall)
                                .copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: centerColor,
                                ),
                          ),
                          const SizedBox(height: SandikSpace.xs),
                        ],
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            centerValue,
                            style: (centerPct != null
                                    ? context.t.numMedium
                                    : context.t.numLarge
                                        .merge(context.t.headlineMedium))
                                .copyWith(
                              fontWeight: FontWeight.w600,
                              color: centerColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: SandikSpace.xs),
                        Text(
                          centerLabel,
                          style: context.t.titleSmall?.copyWith(
                            color: context.c.text36,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Altın dilimi seçiliyken toplam gram, tutarın hemen altında.
        if (touched?.key.tur == AssetType.altin) ...[
          const SizedBox(height: SandikSpace.sm),
          AltinGramSatiri(
            ozet: widget.altinGram,
            gizli: widget.baz.gizli,
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: SandikSpace.lg),
        // Kategori legend
        Wrap(
          spacing: SandikSpace.md,
          runSpacing: SandikSpace.smd,
          alignment: WrapAlignment.center,
          children: sorted.asMap().entries.map((e) {
            final isTouched = e.key == _touchedIndex;
            final pct = fmtPct(
                e.value.value / (totalVal > 0 ? totalVal : 1) * 100,
                digits: 1);
            return SandikTappable(
              soluk: true,
              haptic: SandikHaptic.none,
              onTap: () {
                _sec(_touchedIndex == e.key ? null : e.key, sorted);
              },
              child: AnimatedOpacity(
                duration:
                    SandikMotion.stateOf(context),
                // Eksikti: curve verilmeyince Curves.linear devreye girer.
                // Lejant sönümlemesi bir DURUM değişimidir → enter.
                curve: SandikMotion.enter,
                opacity: _touchedIndex == null || isTouched ? 1.0 : 0.45,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: SandikMotion.stateOf(context),
                      curve: SandikMotion.enter,
                      width: isTouched ? 10 : 8,
                      height: isTouched ? 10 : 8,
                      decoration: BoxDecoration(
                        color: e.value.key.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: SandikSpace.sm),
                    // Etiket ESNEK + kısaltılabilir olmalı. `Wrap` çipi
                    // alt satıra indirir ama TEK çip satıra sığmıyorsa
                    // çaresizdir: büyük metin ayarında "Hisse Senedi
                    // %45,2" 320pt'yi tek başına aşıyor ve 2×'te 45px,
                    // 3×'te 199px taşıyordu.
                    Flexible(
                      child: Text(
                        '${e.value.key.labelOf(context.l10n)} $pct',
                        style: context.t.bodyMedium?.copyWith(
                          fontWeight:
                              isTouched ? FontWeight.w600 : FontWeight.w500,
                          color:
                              isTouched ? e.value.key.color : context.c.text58,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ── Asset List ────────────────────────────────────────────────────────────────

/// Varlık kartlarını üretir — WIDGET DEĞİL, dış listeye yayılan bir liste.
///
/// Eskiden `ListView.builder(shrinkWrap: true, NeverScrollable)` idi ve
/// yorumu "yalnızca görünür aralığı kurar" diyordu; doğru değildi:
/// sınırsız yükseklikte `shrinkWrap` görünümü, boyunu bulmak için BÜTÜN
/// kartları kurar ve yerleştirir. Her kartta `Slidable` + `ClipRRect` +
/// `AnimatedSize` var; büyük portföyde her fiyat tikinde hepsi yeniden
/// kuruluyor, bir kart açılınca iç ve dış liste her karede yeniden
/// yerleşiyordu (animasyon denetimi 2026-10-01). Kartlar artık dış
/// `ListView`'in doğrudan çocukları: yalnızca ekrana girenler kurulur.
/// Kaydırma paneli grubu (`SlidableAutoCloseBehavior`) dış listeyi sarar.
class _AssetList {
  final List<Position> positions;

  /// Sıra değişiminde kartların kayması; kartlar [SiraKaydirmaSatiri]
  /// ile sarılır, alt ağaç (`_ImzaliSatir`) yeniden kurulmaz.
  final SiraKaydirmaDenetcisi siraKaydirma;
  final PortfolioState pState;
  final BazPara baz;
  final String? currentUserId;

  /// Bugün modu açıksa pozisyon başına bugünkü değişim (bkz.
  /// [_BugunHucresi]); `null` → Toplam modu.
  final _BugunVerisi? bugun;

  /// İkinci argüman başlık uçuşunun etiketi (bayrak kapalı → `null`).
  final void Function(Position, Object? heroEtiketi) onTap;
  final void Function(Position) onDelete;

  /// Satıra parmak değdiği an — varlık ekranının serisini ön ister
  /// (`AssetDetailScreen.seriyiOnIste`); [onTap] ile AYNI pozisyonu alır.
  final void Function(Position)? onBasildi;

  /// `varlik_hero_gecisi` (yol haritası 2.14).
  final bool heroAcik;
  // Bu üçü dialog açar ve `Future` döndürür; kaydırma paneli dialog
  // KAPANDIKTAN sonra kapanabilsin diye tip `void` değil `FutureOr<void>`.
  // `void` kalsaydı `await` beklemez, panel yine erken kapanırdı.
  final FutureOr<void> Function(Position) onAdd;
  final FutureOr<void> Function(Position) onRemove;
  final FutureOr<void> Function(Position) onDividend;

  /// Portföyler arası taşıma (0133); `null` → eylem yok (bayrak kapalı).
  final FutureOr<void> Function(Position)? onTasi;

  /// "Varlığı güncelle" (`varlik_guncelle.dart`); `null` → eylem yok.
  final FutureOr<void> Function(Position)? onGuncelle;

  /// Bir kez parlayacak yeni satırın anahtarı (bkz. `_yeniSatiriBul`).
  final String? vurgulanan;
  final int vurguNo;
  final GlobalKey vurguAnahtari;

  const _AssetList({
    required this.vurgulanan,
    required this.vurguNo,
    required this.vurguAnahtari,
    required this.positions,
    required this.siraKaydirma,
    required this.pState,
    required this.baz,
    required this.currentUserId,
    this.bugun,
    required this.onTap,
    this.onBasildi,
    required this.onDelete,
    required this.onAdd,
    required this.onRemove,
    required this.onDividend,
    this.onTasi,
    this.onGuncelle,
    this.heroAcik = false,
  });

  /// Kullanıcının bu satırdaki KENDİ pozisyonu — yoksa `null` (satır
  /// tamamen ortağın). Birleşik satırda yalnız kendi parçası: aksiyonlar
  /// ortağın lot'una yazamaz (RLS) ve Sil yalnız kendi lot'larını siler.
  Position? _kendiParcasi(Position p) {
    if (currentUserId == null) return null;
    if (p is BirlesikPozisyon) return p.parcasi(currentUserId);
    return p.representative.userId == currentUserId ? p : null;
  }

  List<Widget> kartlar() {
    // Liste kurulurken (yerleşimden ÖNCE) sıra bildirilir: aynı kartlar
    // yeni dizilişteyse eski konumlar ölçülür, kartlar oradan kayar.
    siraKaydirma.sira([for (final p in positions) p.key]);
    return [
      // Sıralama değişince kartlar yeniden kullanılmasın: aksi halde bir
      // satırın açık/kapalı durumu ve sparkline'ı başka varlığa taşınır.
      // Anahtar en dıştaki sarmalayıcıda: sliver elemanı ona göre eşler.
      for (final position in positions)
        SiraKaydirmaSatiri(
          key: ValueKey(position.key),
          denetci: siraKaydirma,
          anahtar: position.key,
          child: _kart(position, _kendiParcasi(position)),
        ),
    ];
  }

  Widget _kart(Position position, Position? kendi) {
    if (position is BesSozlesmePozisyonu) {
      // Yeni fon/katkı lotu fon anahtarını duyurur; sözleşme satırı da
      // parlasın (fon satırı artık listede tek başına yok).
      final vurgu = position.key == vurgulanan ||
          position.fonlar.any((f) => f.key == vurgulanan);
      return _YeniVarlikParlamasi(
        aktif: vurgu,
        tetik: vurguNo,
        child: _BesSozlesmeSatiri(
          key: vurgu ? vurguAnahtari : null,
          sozlesme: position,
          pState: pState,
          baz: baz,
          canEdit: kendi != null,
          onFonTap: (fon) => onTap(fon, null),
          onDelete: () => onDelete(position),
        ),
      );
    }
    // Etiket GÖSTERİLEN satırın anahtarından: tekil (`ValueKey` ile aynı),
    // açılan pozisyon ortak satırda farklı olsa da.
    final hero = heroAcik ? varlikHeroEtiketi(position.key) : null;
    // Fiyat turu tek varlığın fiyatını değiştirdiğinde tüm satırlar yeniden
    // kuruluyordu (ölçüm 2026-11-11, 20 pozisyon, 390×844: görünen 10 kart,
    // tur başına ~876 eleman). İmza satırın gösterdiği her girdiyi DEĞER
    // olarak taşır; eşitse önceki kart nesnesi aynen döner ve Flutter alt
    // ağaca inmez. Riverpod `select` yerine imza: satırın pozisyonu
    // ortak/portföy kapsamı ve birleştirmeyle `build`'de türetiliyor; satır
    // kendi dilimini sağlayıcıdan okusaydı bu türetmeyi her satırda tekrar
    // etmek gerekirdi. Kapanışlar (`kendi`) imza eşitken eşdeğerdir: lot
    // değerleri imzada, `Asset` nesneleri de turda yerinde güncellenir.
    final imza = _SatirImzasi([
      position.runtimeType,
      position.key,
      position.totalQuantity,
      position.weightedPurchasePrice,
      position.weightedFxRate,
      position.latestAddedDate,
      position.totalCommission,
      position.totalDividend,
      position.representative.degerImzasi,
      for (final l in position.lots) l.degerImzasi,
      // Kart yalnız `pState.toTRY` okur: satırın kendi para birimlerinin
      // kuru. USD kuru oynayınca yalnız USD satırları yeniden kurulur.
      for (final c in {for (final l in position.lots) l.currency})
        (c, pState.toTRY(1, c)),
      baz.birim, baz.kur, baz.gizli,
      kendi != null, currentUserId, hero,
      bugun?.hucre(position.key).bekleniyor,
      bugun?.hucre(position.key).degisim?.degisimPct,
      bugun?.hucre(position.key).degisim?.degisimTRY,
      bugun?.hucre(position.key).degisim?.islemVar,
      onTasi != null, onGuncelle != null,
      position.key == vurgulanan, vurguNo,
    ]);
    return _ImzaliSatir(
      imza: imza,
      kur: () => _YeniVarlikParlamasi(
        aktif: position.key == vurgulanan,
        tetik: vurguNo,
        child: _AssetCard(
          key: position.key == vurgulanan ? vurguAnahtari : null,
          position: position,
          pState: pState,
          baz: baz,
          canEdit: kendi != null,
          heroEtiketi: hero,
          bugun: bugun?.hucre(position.key),
          // Varlık ekranı tek sahipli pozisyon bekler; birleşik satırda
          // önce kendi parçası, yoksa ilk sahibinki.
          onTap: (p) => onTap(
              kendi ?? (p is BirlesikPozisyon ? p.parcalar.first : p), hero),
          onBasildi: onBasildi == null
              ? null
              : (p) => onBasildi!(
                  kendi ?? (p is BirlesikPozisyon ? p.parcalar.first : p)),
          onDelete: (_) => onDelete(kendi!),
          onAdd: (_) => onAdd(kendi!),
          onRemove: (_) => onRemove(kendi!),
          onDividend: (_) => onDividend(kendi!),
          onTasi: onTasi == null ? null : (_) => onTasi!(kendi!),
          // Sözleşmeli ya da portföyleri karışık pozisyonda yok (gerekçe
          // `varlikGuncellenebilir`); karar KENDİ parçasına bakar.
          onGuncelle: onGuncelle == null ||
                  kendi == null ||
                  !varlikGuncellenebilir(kendi.asDisplayAsset(), kendi.lots)
              ? null
              : (_) => onGuncelle!(kendi),
        ),
      ),
    );
  }
}

/// [_ImzaliSatir]'ın değer eşitliği: liste öğe öğe karşılaştırılır.
class _SatirImzasi {
  const _SatirImzasi(this.alanlar);
  final List<Object?> alanlar;

  @override
  bool operator ==(Object other) =>
      other is _SatirImzasi && listEquals(other.alanlar, alanlar);

  @override
  int get hashCode => Object.hashAll(alanlar);
}

/// İmzası değişmeyen satırda önceki alt ağacı AYNI nesneyle döndürür:
/// `Element.updateChild` özdeş widget'ta yeniden kurmaz. Tema/yazı boyutu
/// gibi miras alınan değişiklikler alt ağaca bağımlılık yoluyla yine ulaşır;
/// [kur] bu yüzden `context` okumamalı (bkz. `_AssetList._kart`).
class _ImzaliSatir extends StatefulWidget {
  const _ImzaliSatir({required this.imza, required this.kur});
  final Object imza;
  final Widget Function() kur;

  @override
  State<_ImzaliSatir> createState() => _ImzaliSatirState();
}

class _ImzaliSatirState extends State<_ImzaliSatir> {
  Widget? _cocuk;
  Object? _imza;

  @override
  void reassemble() {
    super.reassemble();
    _cocuk = null; // sıcak yeniden yüklemede kod değişmiş olabilir
  }

  @override
  Widget build(BuildContext context) {
    if (_cocuk == null || _imza != widget.imza) {
      _imza = widget.imza;
      _cocuk = widget.kur();
    }
    return _cocuk!;
  }
}

/// Yeni eklenen satırın tek seferlik parlaması: amber çerçeve belirir ve
/// yavaşça söner (~1,1 sn). Yalnız RENK — konum/ölçek yok; bu yüzden
/// "hareketi azalt" açıkken de gösterilir (bkz. `DegisimVurgusu`).
///
/// Sekme görünür olana ve ekleme ekranı kapanana kadar bekler: Portföy
/// gizli sekmedeyken (`TickerMode` kapalı) saat yine akar ve parlama
/// kimse görmeden biterdi.
class _YeniVarlikParlamasi extends StatefulWidget {
  const _YeniVarlikParlamasi({
    required this.aktif,
    this.tetik = 0,
    required this.child,
  });

  final bool aktif;

  /// Değişince (ve [aktif]se) parlama yeniden oynar — kart zaten listedeyken
  /// vurgulanan satır (var olan pozisyona alış, `VarlikEklendi`).
  final int tetik;
  final Widget child;

  @override
  State<_YeniVarlikParlamasi> createState() => _YeniVarlikParlamasiState();
}

class _YeniVarlikParlamasiState extends State<_YeniVarlikParlamasi>
    with SingleTickerProviderStateMixin {
  // Yalnız parlayacak satırda kurulur: tembel `late` denetleyici hiç
  // parlamayan kartta ilk kez `dispose` içinde kurulup ağaçtan ata
  // arıyordu ("deactivated widget's ancestor", kart listesi testleri).
  AnimationController? _c;
  ValueListenable<TickerModeData>? _gorunurluk;

  @override
  void initState() {
    super.initState();
    if (widget.aktif) {
      _c = AnimationController(
        vsync: this,
        duration: SandikMotion.flow * 2,
        value: 1,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) => _bekleVeYak());
    }
  }

  @override
  void didUpdateWidget(_YeniVarlikParlamasi old) {
    super.didUpdateWidget(old);
    if (!widget.aktif || (old.aktif && old.tetik == widget.tetik)) return;
    _c ??= AnimationController(
      vsync: this,
      duration: SandikMotion.flow * 2,
      value: 1,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _bekleVeYak());
  }

  void _bekleVeYak() {
    if (!mounted) return;
    final g = TickerMode.getValuesNotifier(context);
    if (g.value.enabled) {
      _yak();
      return;
    }
    _gorunurluk?.removeListener(_gorunurlukDegisti); // tekrar tetikte çift olmasın
    _gorunurluk = g..addListener(_gorunurlukDegisti);
  }

  void _gorunurlukDegisti() {
    if (!mounted || !(_gorunurluk?.value.enabled ?? false)) return;
    _gorunurluk?.removeListener(_gorunurlukDegisti);
    _gorunurluk = null;
    _yak();
  }

  void _yak() {
    // Ekleme ekranı alttan iniyor; parlama onun ARDINDAN görünsün. Ticker
    // future'ı hata üretmez (yalnız `orCancel` üretir) — beklenmez.
    Future<void>.delayed(SandikMotion.modal, () {
      final c = _c;
      if (mounted && c != null) c.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _gorunurluk?.removeListener(_gorunurlukDegisti);
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (!widget.aktif || c == null) return widget.child;
    final amber = context.c.amberFill;
    return AnimatedBuilder(
      animation: c,
      child: widget.child,
      builder: (context, child) {
        final t = SandikMotion.glide.transform(c.value);
        if (t >= 1) return child!;
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SandikRadius.md),
            border: Border.all(
              color: amber.withValues(alpha: 0.9 * (1 - t)),
              width: 2,
            ),
          ),
          child: child,
        );
      },
    );
  }
}

// ── Asset Card ────────────────────────────────────────────────────────────────

/// Kaydırma aksiyonu (Ekle / Çıkar / Temettü / Sil).
///
/// `SlidableAction` yerine elle kuruldu: o widget ikon + etiketi sabit
/// padding'li bir `Column`'a koyuyor ve satır yüksekliği kısaldığında alttan
/// KIRPIYOR — kullanıcı ekranında "Ekle"/"Çıkar" yazıları yarım görünüyordu.
///
/// Buradaki çözüm: içerik [FittedBox] ile ölçeklenir ve dikeyde ortalanır;
/// yükseklik ne olursa olsun taşma olmaz, yazı küçülerek sığar.
Widget _rowAction(
  BuildContext context, {
  /// `Future` döndürebilir: dialog açan aksiyonlarda panel, dialog
  /// KAPANDIKTAN sonra kapatılır (bkz. onTap).
  required FutureOr<void> Function() onPressed,
  required Color background,
  required Color foreground,
  required IconData icon,
  required String label,
  /// Ekran okuyucu etiketi; `null` → görünen [label] okunur.
  String? semanticLabel,
}) {
  return Expanded(
    // `Slidable.of` bir InheritedWidget aramasıdır: yalnızca `Slidable`'ın
    // ALTINDAKİ bir context'ten çalışır. Buraya gelen `context`
    // `_AssetCardState.build`'in context'idir ve `Slidable` o build içinde
    // kurulduğu için ONUN ÜSTÜNDE kalır → arama `null` döner, `close()`
    // sessizce hiçbir şey yapmazdı. Panel her aksiyondan sonra açık
    // kalıyordu; "Sil" düzelmiş görünüyordu çünkü onay dialogu listeyi
    // yeniden kurup paneli yan etkiyle sıfırlıyordu.
    //
    // `Builder` aramayı bir seviye aşağı taşır — artık gerçek `Slidable`
    // bulunur.
    child: Builder(
      builder: (innerContext) => SandikTappable(
        soluk: true,
        haptic: SandikHaptic.none,
        onTap: () async {
          // Panel kapanışı bir ANİMASYONDUR. Eskiden `close()` çağrılıp hemen
          // ardından dialog açılıyordu; dialog açılış animasyonu araya girince
          // kapanış yarıda kalıyor ve dialog kapandığında panel hâlâ açık
          // duruyordu.
          //
          // Sıra tersine çevrildi: önce aksiyonun kendisi (dialog) beklenir,
          // sonra panel kapatılır. `Slidable.of` referansı ÖNCEDEN alınır —
          // await sonrası bu context artık geçerli olmayabilir.
          final slidable = Slidable.of(innerContext);
          await onPressed();
          unawaited(slidable?.close());
        },
        child: Container(
          color: background,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: SandikSpace.sm),
          child: Semantics(
            label: semanticLabel,
            excludeSemantics: semanticLabel != null,
            button: true,
            child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: foreground, size: 20),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  style: context.t.bodySmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    ),
  );
}

/// Satır kolonlarının genişlik dağıtımı.
///
/// **Sabit genişlik YOK, cihaz eşiği YOK.** Kolonlar satırın gerçek
/// genişliğinden (LayoutBuilder) pay alır; her ekranda kendiliğinden doğru
/// oranı bulur.
///
/// Dağıtım sırası — önce zorunlu olan:
///   1. İsim bloğu [minNameWidth] alır; asla feda edilmez.
///   2. Tutar kolonu [minValueWidth]–[maxValueWidth] arasında ölçeklenir.
///   3. Kalan her şey isme gider.
///
/// Eskiden tam tersiydi: sparkline (56pt) ve tutar (108pt) sabitti, isme
/// "kalan ne varsa" düşüyordu — iPhone 12 mini'de 45pt, 320pt'lik cihazlarda
/// neredeyse hiç. Sparkline artık satırda değil (bkz. _AssetDetailsPanel):
/// telefon genişliklerinde yuvaya 2–22pt kalıyordu ve o boyutta eğri bilgi
/// taşımıyordu.
abstract final class _AssetCardMetrics {
  /// İsim bloğunun taban genişliği — "THYAO" + alt satır ("10 adet · Hisse").
  /// 320pt'lik cihazlarda bile ulaşılabilir olsun diye ölçülü tutuldu.
  static const double minNameWidth = 112;

  /// Tutar kolonu. FittedBox içeriği zaten küçültür; alt sınır, rakamların
  /// okunamayacak kadar ufalmasını engeller.
  static const double minValueWidth = 88;
  static const double maxValueWidth = 108;

  /// Kolonlar arası boşluk (SandikSpace.sm).
  static const double columnGap = 8;

  /// İkon + ikon boşluğu — satır başındaki sabit blok.
  static const double leadingWidth = 28 + 14;

  /// Satır sonundaki genişletme oku (32pt) + öncesindeki 4pt boşluk.
  static const double trailingChevronWidth = 32 + 4;

  /// [rowWidth] = kart iç genişliği (padding düşülmüş).
  static ({double name, double value}) resolve(double rowWidth) {
    final afterLeading = rowWidth - leadingWidth - trailingChevronWidth;

    // Tutar kolonu: alan bollaştıkça max'a doğru büyür, dar kalınca isim
    // tabanını korumak için minValueWidth'e kadar kısılır.
    double value = maxValueWidth;
    if (afterLeading < minNameWidth + columnGap + value) {
      value = (afterLeading - minNameWidth - columnGap)
          .clamp(minValueWidth, maxValueWidth);
    }

    // Kalan her şey isme.
    double name = afterLeading - columnGap - value;

    // Aşırı dar cihazda (katlanabilir kapak ekranı vb.) negatife düşmesin.
    if (name < 0) name = 0;
    return (name: name, value: value);
  }
}

/// Satır başındaki tür ikonu / döviz sembolü — sabit 28×28.
class _AssetLeadingIcon extends StatelessWidget {
  const _AssetLeadingIcon({required this.asset});

  final Asset asset;

  @override
  Widget build(BuildContext context) {
    // Bayrak `goz_alici`: sembolü olan türde (hisse/fon/kripto) sembolün
    // kendisi döviz sembolüyle AYNI tür renkli kutuya yazılır; kapalıyken
    // birebir eski ikon (gerekçe `varlik_monogrami.dart`).
    final symbol = asset.currencySymbol ??
        (RemoteConfigService.instance.gozAlici
            ? varlikMonogrami(type: asset.type, ticker: asset.ticker)
            : null);
    // Bayrak `abd_hisse`: ABD hissesinin kutusu halkadaki ABD diliminin
    // renginde — satır ile dilim aynı rengi konuşur, BIST hissesinin
    // amberinden ilk bakışta ayrılır. Kapalıyken grup türün kendisi.
    final grup = PortfoyGrubu.of(asset,
        pazarAyir: RemoteConfigService.instance.abdHisse);
    if (symbol == null) {
      // İkonu da 28×28 kutuya oturt: sembollü ve sembolsüz satırlarda
      // başlık bloğu aynı x konumundan başlasın.
      return SizedBox(
        width: 28,
        height: 28,
        child: Center(
          child: Icon(asset.type.icon,
              color: grup.onSurface(context), size: 22),
        ),
      );
    }
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: grup.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(SandikRadius.sm),
      ),
      padding: const EdgeInsets.symmetric(horizontal: SandikSpace.xs),
      child: Center(
        // Üç harfli rozet (ASE, BTC) 28pt'ye ancak sığar; yazı büyütülünce
        // kırpılmasın diye küçülür (bir harfli $ etkilenmez).
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            symbol,
            maxLines: 1,
            style: context.t.bodyMedium!.copyWith(
              fontSize: symbol.length > 1 ? 9 : 13,
              fontWeight: FontWeight.w600,
              color: grup.onSurface(context),
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tutarın altındaki kâr/zarar satırı — ok + tutar · yüzde.
///
/// Sabit genişlikli kolona sığması için [FittedBox] ile küçültülür;
/// kırpmak yerine ölçeklemek tercih edildi çünkü "₺125.4..." okunmaz.
class _GainLossLine extends StatelessWidget {
  const _GainLossLine({
    required this.gainLossTRY,
    required this.totalCostTRY,
    required this.isPositive,
    required this.tryFmt,
    this.olcekle = true,
  });

  final double gainLossTRY;
  final double totalCostTRY;
  final bool isPositive;
  final ParaBicimi tryFmt;

  /// `false`: büyük yazı düzeni (satırın altında, tam genişlik) — küçültme
  /// yok, metin gerekirse alt satıra kayar.
  final bool olcekle;

  @override
  Widget build(BuildContext context) {
    final pct = totalCostTRY > 0 ? (gainLossTRY / totalCostTRY) * 100 : 0.0;
    final isFlat = gainLossTRY.abs().round() == 0 && pct.abs() < 0.005;

    final Color color = isFlat
        ? context.c.text58
        : (isPositive ? context.c.gain : context.c.loss);

    // Yön METİNDE de yazılır (bulgu #6, 2026-09-29): eskiden tutar ve yüzde
    // mutlak değerdi ("ATATP ₺5 · %2,23" zararda), yön yalnız renk ve oktan
    // okunuyordu — renk körü ve ekran okuyucu için kayıp. Tutar U+2212 ile,
    // yüzde `fmtPctIsaretli` ile: Ana'daki Bugün kartıyla aynı dil. Tutarın
    // işareti yüzdenin işaretiyle aynı kaynaktan (`gainLossTRY`) gelir.
    final String label = isFlat
        ? context.l10n.noChange
        : '${isPositive ? '+' : '\u2212'}${tryFmt.format(gainLossTRY.abs())}'
            ' · ${fmtPctIsaretli(pct)}';

    // Ok yok (Ar-Ge 1 Kas 16:45, yasin "yap"): 14 pt `arrow_drop_up`
    // ekranda nokta gibi görünüyordu; yön metindeki +/− ile zaten okunuyor.
    // Ham `fontSize: 12` yerine tipografi ölçeği.
    final stil = context.t.numSmall.copyWith(
      fontWeight: FontWeight.w600,
      color: color,
    );
    if (!olcekle) return Text(_ikiSatir(label), style: stil);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Text(label, maxLines: 1, style: stil),
    );
  }
}

/// Büyük yazıda tutar ve yüzde kendi satırında durur; tek satırda "+" satır
/// sonunda kalıp "%8,47" alta düşüyordu.
String _ikiSatir(String metin) => metin.replaceFirst(' · ', '\n');

/// Kartlar ne söylesin: Toplam (maliyete göre kâr/zarar) | Bugün (günün
/// hareketi). Mod seçimi = kayan segment (tasarım dili §seçiciler); seçim
/// kalıcı (`portfoyBugunModuProvider`). Sırayı DEĞİŞTİRMEZ: o iş sıralama
/// düğmesindeki "Bugünkü hareket" seçeneğinin.
class _ToplamBugunSecici extends StatelessWidget {
  const _ToplamBugunSecici({required this.bugun, required this.onSec});

  final bool bugun;
  final ValueChanged<bool> onSec;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final etiketler = [l10n.pfModeTotal, l10n.pfModeToday];
    // Küçük boy (Ar-Ge 5 Kas 20:45 #1): görünür kabuk 28 pt, dokunma
    // alanı bileşenin kendi kuralıyla 44 pt (`SandikSegment.yukseklik`).
    return SandikSegment(
      adet: 2,
      secili: bugun ? 1 : 0,
      onSec: (i) => onSec(i == 1),
      yukseklik: 28,
      icBosluk: SandikOlcu.cizgi,
      metinStili: context.t.bodySmall,
      semantik: (i) => l10n.pfModeA11y(etiketler[i]),
      oge: (_, i, __) => Text(
        etiketler[i],
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Varlık listesinin başlığı: "6 varlık" ve sağda (yalnız "Ben") küçük
/// Toplam | Bugün seçici. Ortak bileşen `SandikSectionHeader`; seçici
/// [_seciciEnGenis] pt, büyük yazıda metni kısalır, başlık kalan yeri
/// doldurur.
class _ListeBasligi extends StatelessWidget {
  const _ListeBasligi({required this.adet, this.secici});

  final int adet;
  final Widget? secici;

  static const double _seciciEnGenis = 168;

  @override
  Widget build(BuildContext context) {
    final s = secici;
    final baslik = context.l10n.pfAssetsHeader(adet);
    // Büyük yazıda (Dynamic Type > ×1,3) 168 pt'ye "Toplam" sığmıyor,
    // "Topla…" kalıyordu: seçici başlığın altına, tam genişliğe iner.
    if (s != null &&
        MediaQuery.textScalerOf(context).scale(1) > _ikiSutunMetinOlcegi) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [SandikSectionHeader(title: baslik), s],
      );
    }
    return SandikSectionHeader(
      title: baslik,
      // Sabit genişlik: `Flexible` içinde seçici kalan yarıda sağa
      // yaslanmıyor, kart kenarından içeride kalıyordu.
      trailing: s == null
          ? null
          : SizedBox(width: _seciciEnGenis, child: s),
    );
  }
}

/// Bugün modunun verisi: pozisyon başına değişim ve yüklenme durumu.
class _BugunVerisi {
  const _BugunVerisi(this.degisimler);

  /// `null` → gün içi seri henüz önbellekte yok (yükleniyor).
  final Map<String, PozisyonGunDegisimi>? degisimler;

  _BugunHucresi hucre(String key) => _BugunHucresi(
        degisim: degisimler?[key],
        bekleniyor: degisimler == null,
      );
}

/// Tek kartın Bugün hücresi.
class _BugunHucresi {
  const _BugunHucresi({required this.degisim, required this.bekleniyor});
  final PozisyonGunDegisimi? degisim;
  final bool bekleniyor;
}

/// Bugün modunda tutarın altındaki satır: "+₺2.480 · +%2,03".
///
/// Sayı yoksa METİN (uydurma yok): seri yükleniyorsa "Veri bekleniyor",
/// pozisyonun gün içi serisi yoksa (elle fiyat, BES) "Gün içi veri yok",
/// bugün alım/satım yapıldıysa "Bugün işlem var" (miktar değişti, yüzde
/// anlamsız). Fonda fiyatın günü kartta zaten ayrı satırda
/// (`_FonFiyatGunuSatiri`).
class _BugunSatiri extends StatelessWidget {
  const _BugunSatiri({
    required this.hucre,
    required this.tryFmt,
    this.olcekle = true,
  });

  final _BugunHucresi hucre;
  final ParaBicimi tryFmt;
  final bool olcekle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = hucre.degisim;
    final String metin;
    final Color renk;
    if (d == null) {
      metin = hucre.bekleniyor ? l10n.pfTodayWaiting : l10n.pfTodayNoData;
      renk = context.c.text36;
    } else if (d.islemVar) {
      metin = l10n.pfTodayTraded;
      renk = context.c.text58;
    } else if (d.duz) {
      metin = l10n.noChange;
      renk = context.c.text58;
    } else {
      final arti = d.degisimPct > 0;
      metin = '${arti ? '+' : '\u2212'}${tryFmt.format(d.degisimTRY.abs())}'
          ' · ${fmtPctIsaretli(d.degisimPct)}';
      renk = arti ? context.c.gain : context.c.loss;
    }
    final stil =
        context.t.numSmall.copyWith(fontWeight: FontWeight.w600, color: renk);
    if (!olcekle) return Text(_ikiSatir(metin), style: stil);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Text(metin, maxLines: 1, style: stil),
    );
  }
}

class _AssetCard extends StatefulWidget {
  final Position position;
  final PortfolioState pState;
  final BazPara baz;
  final bool canEdit;

  /// Bugün modunda kartın ikinci sayısı (Ar-Ge 1 Kas 16:45 #1). `null` →
  /// Toplam modu: alıştan beri kâr/zarar (eski davranış birebir).
  final _BugunHucresi? bugun;

  /// Başlık uçuşu etiketi (`varlik_baslik_hero.dart`); `null` → uçuş yok.
  final Object? heroEtiketi;
  final void Function(Position) onTap;

  /// Bkz. `_AssetList.onBasildi`.
  final void Function(Position)? onBasildi;
  final void Function(Position) onDelete;
  // Bu üçü dialog açar ve `Future` döndürür; kaydırma paneli dialog
  // KAPANDIKTAN sonra kapanabilsin diye tip `void` değil `FutureOr<void>`.
  // `void` kalsaydı `await` beklemez, panel yine erken kapanırdı.
  final FutureOr<void> Function(Position) onAdd;
  final FutureOr<void> Function(Position) onRemove;
  final FutureOr<void> Function(Position) onDividend;

  /// Portföyler arası taşıma (0133); `null` → eylem yok, panel birebir eski.
  final FutureOr<void> Function(Position)? onTasi;

  /// "Varlığı güncelle"; `null` → eylem yok, panel birebir eski.
  final FutureOr<void> Function(Position)? onGuncelle;

  const _AssetCard({
    super.key,
    required this.position,
    required this.pState,
    required this.baz,
    required this.canEdit,
    this.heroEtiketi,
    this.bugun,
    required this.onTap,
    this.onBasildi,
    required this.onDelete,
    required this.onAdd,
    required this.onRemove,
    required this.onDividend,
    this.onTasi,
    this.onGuncelle,
  });

  @override
  State<_AssetCard> createState() => _AssetCardState();
}

class _AssetCardState extends State<_AssetCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final position = widget.position;
    final pState = widget.pState;
    final canEdit = widget.canEdit;
    final onTap = widget.onTap;
    final onAdd = widget.onAdd;
    final onRemove = widget.onRemove;
    final onDelete = widget.onDelete;
    final onDividend = widget.onDividend;
    final onTasi = widget.onTasi;
    final onGuncelle = widget.onGuncelle;

    final a = position.asDisplayAsset();
    final tryFmt = widget.baz.formatter(digits: 0);
    // Temettü dahil — üstteki özet de dahil ediyor, satır onunla tutarlı olmalı.
    final gainLossTRY = pState.toTRY(position.totalValue, a.currency) -
        position.totalCostTRY +
        totalDividendTRY(position.lots);
    final isPos = gainLossTRY >= 0;

    // Kart iç boşluğu sabit: eşiğe bağlı bir sıçrama, kolon dağıtımının
    // sürekliliğini bozardı. 12pt her cihazda hem nefes payı bırakır hem de
    // eski 16pt'ye göre isme 8pt kazandırır.
    const cardPad = SandikSpace.sm + 4;

    Widget card = Container(
      decoration: BoxDecoration(
        color: context.c.surface1,
        borderRadius: BorderRadius.circular(canEdit ? 0 : SandikRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SandikTappable(
            onTap: () => onTap(position),
            onBasildi: widget.onBasildi == null
                ? null
                : () => widget.onBasildi!(position),
            child: Padding(
              padding: const EdgeInsets.all(cardPad),
              // Kolon genişlikleri satırın GERÇEK genişliğinden hesaplanır —
              // sabit değer veya cihaz eşiği yok. Böylece her telefonda,
              // katlanabilirlerde ve bölünmüş ekranda doğru oran çıkar.
              child: LayoutBuilder(
                builder: (context, rowConstraints) {
                  final m = _AssetCardMetrics.resolve(rowConstraints.maxWidth);
                  final valueW = m.value;
                  // Büyük yazıda (Dynamic Type > ×1,3) tutar sütunu 108pt'ye
                  // sığmak için FittedBox ile küçülüyor, kullanıcının
                  // büyüttüğü rakamlar yine ufak kalıyordu. Tutar ve
                  // kâr/zarar başlığın ALTINA dizilir, küçültülmez —
                  // lejanttaki `_ikiSutunMetinOlcegi` deseninin aynısı (HIG
                  // denetimi 2026-10-10). İlk sürümde `goz_alici` arkasındaydı;
                  // erişilebilirlik düzeltmesi bayrak beklemez (Premium
                  // netleştirme Y10): yalnız yazıyı ×1,3'ün üstüne büyüten
                  // kullanıcıyı etkiler, varsayılan boyutta satır birebir eski.
                  final buyukYazi = MediaQuery.textScalerOf(context).scale(1) >
                      _ikiSutunMetinOlcegi;
                  final tutarTRY = pState.toTRY(a.totalValue, a.currency);
                  final tutarYazisi = tryFmt.format(tutarTRY);
                  final tutarYazi = Text(
                    tutarYazisi,
                    maxLines: 1,
                    style: context.t.numMedium.copyWith(
                        fontWeight: FontWeight.w600, color: context.c.text90),
                  );
                  // Fiyat turu tutarı değiştirince kısa ton + ▲/▼ (Ar-Ge
                  // 11 Kas 18:04 #2). Kimlik adet ve gösterim birimini
                  // taşır: alış/satış ya da ₺→$ kullanıcının eylemi,
                  // fiyat hareketi değil — yakmaz. Gizli tutarda kapalı.
                  final tutarMetni = DegisimParlamasi(
                    deger: tutarTRY,
                    metin: tutarYazisi,
                    kimlik: (position.key, position.totalQuantity,
                        widget.baz.birim),
                    etkin: !widget.baz.gizli,
                    okSonda: buyukYazi,
                    child: tutarYazi,
                  );
                  final bugun = widget.bugun;
                  final karZarar = bugun != null
                      ? _BugunSatiri(
                          hucre: bugun,
                          tryFmt: tryFmt,
                          olcekle: !buyukYazi,
                        )
                      : a.purchasePrice > 0 && a.currentPrice > 0
                      ? _GainLossLine(
                          gainLossTRY: gainLossTRY,
                          totalCostTRY: position.totalCostTRY,
                          isPositive: isPos,
                          tryFmt: tryFmt,
                          olcekle: !buyukYazi,
                        )
                      : null;
                  return
                      // crossAxisAlignment.center: ikon, başlık bloğu, sparkline ve
                      // tutar kolonu ortak bir yatay eksende hizalanır. Satır
                      // yüksekliği içeriğe göre değişse de (tek/çift satır başlık)
                      // öğeler birbirine göre kaymaz.
                      Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _AssetLeadingIcon(asset: a),
                      const SizedBox(width: SandikSpace.smd),

                      // ── Başlık bloğu — esnek, kalan tüm alanı alır ──────────
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Fon/hisse: yalnızca KOD (THYAO). Uzun tam ad
                            // satırı taşırıyordu — tam ad artık detay panelinde
                            // "TAM ADI" alanında, kırpılmadan.
                            Row(
                              children: [
                                Flexible(
                                  child: VarlikBaslikHero(
                                    etiket: widget.heroEtiketi,
                                    child: Text(
                                      _satirBasligi(a),
                                      maxLines: a.showTicker ? 1 : 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.t.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: context.c.text90,
                                        height: 1.25,
                                        letterSpacing:
                                            a.showTicker ? 0.2 : -0.2,
                                      ),
                                    ),
                                  ),
                                ),
                                // Aktif fiyat alarmı olan varlık belli olsun:
                                // kullanıcı "hangisine alarm koymuştum" diye
                                // Ayarlar'a gitmesin (2026-09-14).
                                _AlarmRozeti(
                                  sembol: alarmSembolu(a.ticker, a.subCategory),
                                ),
                              ],
                            ),
                            const SizedBox(height: SandikSpace.xs),
                            Text(
                              _satirAltMetni(context, a, pState,
                                  gizli: widget.baz.gizli),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.t.bodySmall
                                  ?.copyWith(color: context.c.text36),
                            ),
                            // "Alış fiyatı eksik" / "Fiyat 32 gün önce
                            // girildi" (2026-10-20) — eksik yoksa yer
                            // kaplamaz; ana ekrandaki satırla aynı kural.
                            _VeriEksigiEtiketi(position: position),
                            // Fonda fiyat bugünün değilse "dünkü fiyat" /
                            // "Perşembe fiyatı" (müşteri raporu 30 Eki #2).
                            // Kendi satırı: alt metnin sonuna eklenince
                            // 390pt'te "dünkü fi…" diye kırpılıyordu. Elle
                            // fiyatta TEFAS günü anlamsız; tam tarih detayda.
                            if (a.type == AssetType.fon &&
                                !a.isManualPrice) ...[
                              _FonFiyatGunuSatiri(ticker: a.ticker),
                              // Tutarla bugün alınan fon: "Fiyat yarın
                              // kesinleşir", alım gününün fiyatı gelince
                              // tek dokunuşluk öneri (Ar-Ge 7 Kas 14:30 #1).
                              // Kendi satırı: dünkü fiyat satırıyla aynı
                              // kırpılma gerekçesi.
                              BekleyenFonAlimiEtiketi(
                                lotIdleri: [
                                  for (final l in position.lots) l.id
                                ],
                                onEk: '',
                                stil: context.t.bodySmall
                                    ?.copyWith(color: context.c.text36),
                              ),
                              FonAlimOneriSatiri(
                                lotIdleri: [
                                  for (final l in position.lots) l.id
                                ],
                              ),
                            ],
                            if (buyukYazi) ...[
                              const SizedBox(height: SandikSpace.xs),
                              tutarMetni,
                              if (karZarar != null) ...[
                                const SizedBox(height: SandikSpace.xs),
                                karZarar,
                              ],
                            ],
                          ],
                        ),
                      ),

                      // Sparkline SATIRDA YOK — bkz. _AssetCardMetrics.
                      // Telefon genişliklerinde yuvaya 2–22pt kalıyordu; o boyutta
                      // eğri bilgi taşımaz, yalnızca isimden yer yerdi. Grafik
                      // artık satır genişletildiğinde detay panelinde TAM
                      // GENİŞLİKTE çiziliyor.

                      // ── Tutar + kâr/zarar — SABİT genişlik ─────────────────
                      //
                      // Sınırsız bırakılırsa kolon genişliğini en uzun sayı
                      // belirler ve isim alanını yer: büyük portföyde isimler
                      // daha çok kırpılırdı. Sabit genişlik hem bunu önler hem
                      // de tüm satırların sağ kenarını hizalar.
                      if (!buyukYazi) ...[
                        const SizedBox(width: SandikSpace.sm),
                        SizedBox(
                          width: valueW,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: tutarMetni,
                              ),
                              if (karZarar != null) ...[
                                const SizedBox(height: 4),
                                karZarar,
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(width: 4),
                      _ExpandChevron(
                        expanded: _expanded,
                        onTap: () => setState(() => _expanded = !_expanded),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          // Ok ile panel AYNI süre ve eğriyle (animasyon denetimi,
          // 2026-09-30): ok 200, panel 220 ms'de bitiyordu — hareket tek
          // parça hissettirmiyordu. 2026-10-01: ortak [SandikAcilir] —
          // kapanırken panel ilk karede silinmiyor, solarak kapanıyor.
          SandikAcilir(
            acik: _expanded,
            child: _AssetDetailsPanel(
                position: position, pState: pState, baz: widget.baz),
          ),
        ],
      ),
    );

    // Kural varlık ekranının çubuğuyla ortak (`pozisyonIslemleri`).
    final showsDividend =
        pozisyonIslemleri(a).contains(PozisyonIslemi.temettu);

    if (canEdit) {
      card = ClipRRect(
        borderRadius: BorderRadius.circular(SandikRadius.md),
        child: Slidable(
          key: ValueKey('asset-${a.id}'),
          startActionPane: ActionPane(
            motion: const DrawerMotion(),
            // Temettü yalnızca temettü ödeyen türlerde görünür → aksiyon
            // sayısı 2 veya 3 olabilir, pane genişliği de ona göre.
            //
            // 0.72 fazlaydı: 375pt ekranda pane 270pt yer kaplıyor, geriye
            // satır içeriğine 105pt kalıyordu ve varlık adı "AVOD 90 lot · H"
            // gibi ortadan kesiliyordu. Aksiyonlar kaydırma sırasında hangi
            // satırda olduğunu görebilmeyi engellememeli.
            //
            // 0.62'de her buton 78pt (HIG #37 minimumu 44pt), satıra 142pt
            // kalıyor — hem etiketler sığıyor hem satır okunur kalıyor.
            extentRatio: showsDividend ? 0.62 : 0.44,
            children: [
              // "Ekle/Çıkar" envanter dilidir; bu aksiyonlar ise FİYATLI
              // işlem kaydeder (alışta birim fiyat zorunlu, satışta güncel
              // fiyattan `addSellTransaction`). Kullanıcı "listeye satır
              // ekle" sanıp fiyat sorulunca şaşırıyordu. Veri modeli zaten
              // `isSell` ile alım/satım tutuyor — etiket ona hizalandı.
              _rowAction(
                context,
                onPressed: () => onAdd(position),
                background: context.c.gain,
                // `text90` YÜZEY metnidir; renkli dolgu üstünde iki temada
                // da kırılır (light 3.02:1, dark 2.54:1). Dolgu mürekkebi
                // `onStatus` — light'ta beyaz, dark'ta koyu (5.37/5.73:1).
                foreground: context.c.onStatus,
                icon: Icons.trending_up_rounded,
                label: context.l10n.buyAction,
              ),
              _rowAction(
                context,
                onPressed: () => onRemove(position),
                background: context.c.loss.withValues(alpha: 0.85),
                foreground: context.c.onStatus,
                icon: Icons.trending_down_rounded,
                label: context.l10n.sellAction,
              ),
              // Temettü nakit dağıtan varlıklara özgü — altın/döviz/emtia'da
              // anlamsız.
              if (showsDividend)
                _rowAction(
                  context,
                  onPressed: () => onDividend(position),
                  // Dolgu için `amberFill`, üstündeki içerik için `onAmber`.
                  // Eskiden zemin `amberText` (METİN token'ı) + sabit
                  // `black87` idi: light'ta ikisi de koyulaşıp 1.75:1'e
                  // düşüyordu — buton yazısı okunmuyordu.
                  background: context.c.amberFill,
                  foreground: context.c.onAmber,
                  icon: Icons.savings_outlined,
                  label: context.l10n.dividend,
                ),
            ],
          ),
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            // Taşı eylemi (çoklu portföy) yalnız özellik görünürken; yoksa
            // pane eskisi gibi tek düğme, 0.28. Güncelle de eklenince üç
            // düğme 0.66: 375pt'de düğme başına ~82pt (HIG 44pt), satıra
            // ~127pt kalır — başlangıç panelindeki 0.62 ile aynı denge.
            extentRatio: switch ((onTasi != null ? 1 : 0) +
                (onGuncelle != null ? 1 : 0)) {
              0 => 0.28,
              1 => 0.5,
              _ => 0.66,
            },
            children: [
              // Güncelle önde (en sakin eylem, Sil en dışta kalır): Sil'in
              // yeri ve rengi kas hafızasında değişmez.
              if (onGuncelle != null)
                _rowAction(
                  context,
                  onPressed: () => onGuncelle(position),
                  background: context.c.surface2,
                  foreground: context.c.text90,
                  icon: Icons.edit_note_rounded,
                  label: context.l10n.update,
                  semanticLabel: context.l10n.varlikGuncelleIpucu,
                ),
              if (onTasi != null)
                _rowAction(
                  context,
                  onPressed: () => onTasi(position),
                  background: context.c.surface2,
                  foreground: context.c.text90,
                  icon: Icons.drive_file_move_outline,
                  label: context.l10n.portfoyTasi,
                ),
              _rowAction(
                context,
                onPressed: () => onDelete(position),
                background: context.c.danger,
                // `danger` de bir DOLGU; `loss` ile aynı parlaklık ailesinde
                // olduğu için mürekkebi de aynı (`onStatus`).
                foreground: context.c.onStatus,
                icon: Icons.delete_outline_rounded,
                label: context.l10n.deleteAction,
              ),
            ],
          ),
          child: card,
        ),
      );
      // Uzun basma kısayolu (bayrak `goz_alici`, cam/HIG incelemesi
      // 2026-10-12): kaydırma panelindeki eylemlerin aynısı, aynı sırada;
      // panel ve açılır ok yerinde kalır. Kapalıyken `card` olduğu gibi.
      card = SandikBaglamMenusu(
        baslik: a.name,
        eylemler: [
          SandikBaglamEylemi(
            etiket: context.l10n.buyAction,
            ikon: Icons.trending_up_rounded,
            onSec: () => onAdd(position),
          ),
          SandikBaglamEylemi(
            etiket: context.l10n.sellAction,
            ikon: Icons.trending_down_rounded,
            onSec: () => onRemove(position),
          ),
          if (showsDividend)
            SandikBaglamEylemi(
              etiket: context.l10n.dividend,
              ikon: Icons.savings_outlined,
              onSec: () => onDividend(position),
            ),
          if (onGuncelle != null)
            SandikBaglamEylemi(
              etiket: context.l10n.update,
              ikon: Icons.edit_note_rounded,
              onSec: () => onGuncelle(position),
            ),
          if (onTasi != null)
            SandikBaglamEylemi(
              etiket: context.l10n.portfoyTasi,
              ikon: Icons.drive_file_move_outline,
              onSec: () => onTasi(position),
            ),
          SandikBaglamEylemi(
            etiket: context.l10n.deleteAction,
            ikon: Icons.delete_outline_rounded,
            yikici: true,
            onSec: () => onDelete(position),
          ),
        ],
        child: card,
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: card,
    );
  }
}

/// Satır altındaki küçük eksik bilgi etiketi (`veri_kalitesi.dart`).
///
/// Renk anlamın tek taşıyıcısı değil: ikon + cümle. Tek satıra sığmazsa
/// sarar (büyük yazıda kırpılıp "Alış fiy…" kalmasın).
class _VeriEksigiEtiketi extends ConsumerWidget {
  const _VeriEksigiEtiketi({required this.position});

  final Position position;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(authProvider.select((u) => u.valueOrNull?.id));
    // Yalnız bu satırın dilimi, değer olarak: eksik haritası her fiyat
    // turunda yeniden kuruluyor; tüm haritayı izlemek her satırın etiketini
    // her turda yeniden kuruyordu (ölçüm 2026-11-11, bkz. `_ImzaliSatir`).
    final eksikler = ref
        .watch(pozisyonEksikleriProvider.select((m) => _SatirImzasi([
              for (final e in pozisyonunEksikleri(m, position, uid))
                (tur: e.tur, gun: e.gun),
            ])))
        .alanlar
        .cast<({VeriEksigiTuru tur, int? gun})>();
    if (eksikler.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final metin = [
      for (final e in eksikler)
        switch (e.tur) {
          VeriEksigiTuru.alisFiyati => l.vkAlisFiyatiEksik,
          // Ay/yıl (Ar-Ge 5 Kas 20:45 #3): gün sayısı satırı iki satıra
          // taşıyordu. Eşik altı (olmaz ama) gün yazar.
          VeriEksigiTuru.eskiFiyat => (e.gun ?? 0) < eskiFiyatEsikGun
              ? l.vkFiyatGunOnce(e.gun ?? 0)
              : switch (eskiFiyatAySayisi(e.gun ?? 0)) {
                  null => l.vkFiyatYildanEski,
                  final ay => l.vkFiyatAyOnce(ay),
                },
          // Takvim günü: "9 gündür" kullanıcının saydığı gün; eşik iş günü.
          VeriEksigiTuru.fiyatGelmiyor => l.vkFiyatGelmiyor(e.gun ?? 0),
        },
    ].join(' · ');
    final stil = context.t.bodySmall
        ?.copyWith(color: context.c.amberText, fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.only(top: SandikSpace.xs),
      child: Text.rich(
        TextSpan(children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: SandikSpace.xs),
              child: Icon(Icons.info_outline_rounded,
                  size: 14, color: context.c.amberText),
            ),
          ),
          TextSpan(text: metin),
        ]),
        style: stil,
      ),
    );
  }
}

/// Portföy satırında fonun fiyat günü (kısa biçim); bugünün fiyatıysa ya
/// da gün bilinmiyorsa yer kaplamaz.
class _FonFiyatGunuSatiri extends StatelessWidget {
  const _FonFiyatGunuSatiri({required this.ticker});

  final String ticker;

  @override
  Widget build(BuildContext context) {
    final gun = fonFiyatGunuKisa(context, fonFiyatGunu(ticker));
    if (gun == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: SandikSpace.xs),
      child: Text(
        gun,
        key: const ValueKey('portfoyFonFiyatGunu'),
        style: context.t.bodySmall?.copyWith(color: context.c.text36),
      ),
    );
  }
}

// ── Expand Chevron ────────────────────────────────────────────────────────────

/// Sembolde aktif alarm varsa küçük zil; yoksa hiçbir şey.
class _AlarmRozeti extends ConsumerWidget {
  final String? sembol;
  const _AlarmRozeti({required this.sembol});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = sembol;
    // Önceden kurulumda alarm listeleri çekilmesin (bkz. `SekmeOnKurulumu`).
    if (s == null || SekmeOnKurulumu.bekliyor(context)) {
      return const SizedBox.shrink();
    }
    // Dört alarm türü birlikte (Ar-Ge 29 Eki 16:45 #1): rozet yalnız fiyat
    // alarmını sayıyordu; yüzde ya da gösterge alarmı olan kartta zil yoktu.
    final aktif = ref.watch(sembolAlarmlariProvider(s)).aktif;
    if (aktif == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: SandikSpace.xs),
      child: Semantics(
        label: context.l10n.activeAlertsCount(aktif),
        child: Icon(Icons.notifications_active_rounded,
            size: 14, color: context.c.amberText),
      ),
    );
  }
}

class _ExpandChevron extends StatelessWidget {
  final bool expanded;
  final VoidCallback onTap;

  const _ExpandChevron({required this.expanded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Etiket + açık/kapalı durumu (emülatör testi #28): ok yalnızca
    // görseldi, TalkBack etiketsiz bir düğme okuyordu.
    return Semantics(
      container: true,
      button: true,
      expanded: expanded,
      label: expanded
          ? context.l10n.hideDetailsSemantics
          : context.l10n.showDetailsSemantics,
      child: SandikTappable(
      soluk: true,
      haptic: SandikHaptic.none,
      onTap: onTap,
      // Dokunma alanı 44×44 (HIG #37, High severity) — görsel ikon 32'de
      // kalır. `Container` 32 iken parmakla ıskalanabiliyordu; büyütmek
      // yerine ŞEFFAF dolgu ekliyoruz, böylece yerleşim değişmez.
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        child: SandikAcilirOk(
          acik: expanded,
          child: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: context.c.text58,
            size: 22,
          ),
        ),
      ),
    ),
    );
  }
}

// ── Asset Details Panel (expandable) ──────────────────────────────────────────

class _AssetDetailsPanel extends StatelessWidget {
  final Position position;
  final PortfolioState pState;
  final BazPara baz;

  const _AssetDetailsPanel(
      {required this.position, required this.pState, required this.baz});

  @override
  Widget build(BuildContext context) {
    final rep = position.representative;
    // Tutarlar (toplam maliyet, güncel değer, temettü) 2 ondalık — 2026-09-23
    // denetimi U14: 3 ondalık "₺10.000,000" on milyon gibi okunuyordu.
    // Birim fiyat (ortalama maliyet) `numFmt` ile değişken hassasiyette
    // kalır; fon fiyatında 4-6 hane anlamlıdır.
    final tryFmt2 = baz.formatter(digits: 2);
    final numFmt = qtyFormatter(maxDigits: rep.azamiOndalik);
    final costFmt2 = fixedFormatter(2);

    // İlk alış tarihi = en eski buy lot
    final buyLots = position.lots.where((l) => l.isBuy).toList()
      ..sort((a, b) => a.addedDate.compareTo(b.addedDate));
    final firstBuyDate = buyLots.isNotEmpty ? buyLots.first.addedDate : null;

    // `goz_alici` açıkken (2026-10-10) ortalama maliyet bir birim FİYATTIR
    // ve fiyat biçimiyle yazılır: fon "1,2346 TRY" değil "₺1,234567" —
    // miktar biçimi 4 haneye kesiyordu, "TRY" de uygulamanın ₺ diline
    // uymuyordu. Bayrak kapalıyken eski metin birebir.
    final gozAlici = RemoteConfigService.instance.gozAlici;
    final paraSimgesi = kotasyonSembolu('', rep.currency);
    final avgCostStr = position.weightedPurchasePrice <= 0
        ? '—'
        : gozAlici
            ? fmtFiyat(position.weightedPurchasePrice,
                azami: rep.type.fiyatHassasiyeti, symbol: paraSimgesi)
            : '${numFmt.format(position.weightedPurchasePrice)} ${rep.currency}';

    final qty = position.totalQuantity;
    final qtyStr = qty == qty.truncateToDouble()
        ? fixedFormatter(0).format(qty.toInt())
        : numFmt.format(qty);
    final qtyDisplay = rep.unitIsPrefix
        ? '${rep.unitLabel}$qtyStr'
        : '$qtyStr ${rep.unitLabel}';

    final currentValueTRY = pState.toTRY(position.totalValue, rep.currency);

    // Mevduatta miktar (birim) ve ortalama maliyet (1 TRY) iç hesabın
    // paylarıdır, kullanıcıya bir şey söylemez (2026-10-01 emülatör testi);
    // panel ilk alış + toplam maliyet + güncel tutar gösterir.
    final birimsiz = rep.type == AssetType.mevduat;
    final toplamMaliyet = _DetailItem(
      label: context.l10n.totalCost,
      // Alış para biriminde yazılır, `baz`dan geçmez → gizleme
      // elle (bulgu #3). Ortalama maliyet birim FİYATTIR, açık.
      value: position.weightedPurchasePrice <= 0
          ? '—'
          : baz.gizli
              ? baz.gizliTutar
              : gozAlici
                  ? tryFormatter(digits: 2, symbol: paraSimgesi)
                      .format(position.totalCost)
                  : '${costFmt2.format(position.totalCost)} ${rep.currency}',
    );

    // Grafiğin rengi satırdaki yüzdeyle aynı kaynaktan gelmeli (temettü dahil),
    // yoksa eğri yeşilken yazı kırmızı olabilir.
    // Tek kaynak: hem kâr/zarar hem de aşağıdaki temettü satırı bunu kullanır.
    // İki ayrı çağrı yapılsaydı biri değişip diğeri kalınca panel kendi
    // içinde çelişirdi (Şu ana kadar bu projede beş kez yaşanmış sınıf).
    final dividendTRY = totalDividendTRY(position.lots);
    final gainLossTRY =
        currentValueTRY - position.totalCostTRY + dividendTRY;
    // Başa baş satırı da AYNI üç sayıdan (temettü dahil): kâr/zarar artıya
    // döndüğü anda satır da kaybolur, panel kendi içinde çelişmez.
    final basaBasOrani = birimsiz
        ? null
        : basaBasIcinGerekenYukselis(position.totalCostTRY, currentValueTRY,
            temettu: dividendTRY);
    final temettuVar = dividendTRY.abs() >= 0.005;
    // Etiket "(temettü dahil)" der; varlık sayfası aynı eşiği kullanır.
    final basaBasTemettuDahil = dividendTRY >= 0.005;
    final temettuSatiri = _DetailItem(
      label: context.l10n.dividendReceived,
      value: tryFmt2.format(dividendTRY),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, SandikSpace.smd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 1,
            margin: const EdgeInsets.only(bottom: 12),
            color: context.c.overlay,
          ),
          // Son 1 ayın fiyat eğrisi — TAM GENİŞLİKTE.
          //
          // Eskiden satır içinde 56pt'lik bir yuvadaydı; responsive dağıtımda
          // telefonlarda 2–22pt'ye düşüyor ve okunmuyordu. Burada panelin
          // tamamını kullanır, yükseklik de 24→48pt'ye çıkar: eğrinin şekli
          // gerçekten görünür.
          // Mevduat: fiyat eğrisi yerine vade şeridi (2026-10-02). Vadeli
          // mevduatın değeri vade içinde düzdür; eğri boş/düz kalıyordu.
          if (rep.type == AssetType.mevduat) ...[
            MevduatVadeSeridi(
                temsilci: rep, pay: position.totalQuantity, baz: baz),
            const SizedBox(height: SandikSpace.smd),
          ] else if (SparklineService.supports(rep)) ...[
            LayoutBuilder(
              builder: (context, c) => AssetSparkline(
                asset: rep,
                isPositive: gainLossTRY >= 0,
                width: c.maxWidth,
                height: 48,
              ),
            ),
            const SizedBox(height: SandikSpace.sm),
            Text(
              context.l10n.lastMonth,
              style: context.t.bodySmall?.copyWith(color: context.c.text36),
            ),
            const SizedBox(height: SandikSpace.smd),
          ],
          // Tam ad — satırda yalnızca kod (THYAO) gösterilen varlıklar için.
          // Kırpma yok: burada yer var, isim tam okunmalı.
          // Ad koddan farksızsa ("TAM ADI: SAHOL") satır bilgi vermez.
          if (rep.showTicker &&
              rep.name.trim().toUpperCase() !=
                  (rep.displayTicker ?? '').toUpperCase()) ...[
            _DetailItem(
                label: context.l10n.assetFullName, value: rep.name, isText: true),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: _DetailItem(
                  label: context.l10n.firstPurchase,
                  value: firstBuyDate != null
                      ? DateFormat('d MMM yyyy', context.l10n.localeName)
                          .format(firstBuyDate)
                      : '—',
                ),
              ),
              Expanded(
                child: birimsiz
                    ? toplamMaliyet
                    : _DetailItem(
                        label: context.l10n.quantity,
                        value: qtyDisplay,
                      ),
              ),
            ],
          ),
          if (!birimsiz) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DetailItem(
                  label: context.l10n.avgCost,
                  value: avgCostStr,
                ),
              ),
              Expanded(child: toplamMaliyet),
            ],
          ),
          ],
          // "Güncel tutar" satırı yalnız mevduatta kalır (Ar-Ge 2026-11-11
          // #4): öteki varlıklarda kartın başındaki büyük tutarın AYNISIYDI
          // (aynı `currentValueTRY`), göz iki kez aynı sayıyı okuyordu.
          // Yerine zarardaysa "Başa baş için %X yükselmeli" (Premium),
          // kârdaysa hiçbir şey: panel bir satır kısalır. Mevduatta panelin
          // birimsiz düzeni (yukarıda) tutarı ayrı mantıkla taşır; dokunulmadı.
          if (!birimsiz)
            Consumer(builder: (context, ref, _) {
              final basaBas = basaBasSatiriCizilir(ref, basaBasOrani);
              if (!basaBas && !temettuVar) return const SizedBox.shrink();
              // Kilitliyken kilit satırı TAM genişlik, temettü altına (2026-11-21):
              // yarım kolonda uzun kilit cümlesi 3-4 satıra kırılıyordu. Açıkken
              // iki kolonlu düzen aynı kalır.
              if (basaBas && ref.watch(premiumKilitliProvider)) {
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BasaBasSatiri(
                          oran: basaBasOrani!,
                          kaynak: 'basa_bas',
                          temettuDahil: basaBasTemettuDahil),
                      if (temettuVar) ...[
                        const SizedBox(height: SandikSpace.md),
                        temettuSatiri,
                      ],
                    ],
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (basaBas)
                      Expanded(
                          child: BasaBasSatiri(
                              oran: basaBasOrani!,
                              kaynak: 'basa_bas',
                              temettuDahil: basaBasTemettuDahil)),
                    // Temettü gerekçesi aşağıdaki mevduat satırında.
                    if (temettuVar) Expanded(child: temettuSatiri),
                  ],
                ),
              );
            }),
          if (birimsiz) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DetailItem(
                  label: context.l10n.currentValue,
                  value: tryFmt2.format(currentValueTRY),
                  emphasize: true,
                ),
              ),
              // Temettü VARSA ikinci kolona girer — yoksa satır tek kolon
              // kalır (boş bir "₺0" yazmak "temettü almadım" bilgisini
              // gürültüye çevirirdi).
              //
              // ## Neden burada (kullanıcı isteği, 2026-09-23)
              // Üst kart portföy GENELİ temettüyü "Bunun temettüsü" satırıyla
              // açıklıyor ama POZİSYON bazında bu bilgi hiçbir yerde yoktu:
              // "bu hisseden ne temettü aldım" sorusunun cevabı yalnizca
              // hareket geçmişini elle toplayarak bulunabiliyordu.
              //
              // `totalDividendTRY` HAM lot'lardan okur (`position.totalDividend`
              // DEĞİL): ikincisi alım para biriminde ve `aggregatePositions`
              // yoluyla gelir. Buradaki diğer tutarlar TRY olduğu için aynı
              // ölçekte olmalı — yoksa USD bir hissede temettü satırı
              // diğerleriyle kıyaslanamaz.
              //
              // Bu satırın toplamı üst karttaki `state.totalDividend` ile
              // TİKEL olarak tutar: ikisi de aynı fonksiyondan beslenir.
              if (temettuVar) Expanded(child: temettuSatiri),
            ],
          ),
          ],
          if (position.lots.length > 1) ...[
            const SizedBox(height: SandikSpace.smd),
            Text(
              context.l10n.lotSummary(buyLots.length, position.lots.where((l) => l.isSell).length),
              style: context.t.bodySmall?.copyWith(
                  color: context.c.text36, fontWeight: FontWeight.w500),
            ),
          ],
          FonKarnesiSatiri(tur: rep.type, ticker: rep.ticker),
          _NotlarBolumu(lotlar: position.lots),
        ],
      ),
    );
  }
}

/// Açılır paneldeki "NOTLAR" — pozisyonun işlemlerine yazılmış notlar.
///
/// Kullanıcı isteği (2026-09-29): "not bilgisi Portföy sayfasında da yer
/// almalı; kart açıldığında orada olmalı." Kapalı kartta işaret YOK: satır
/// zaten ad + alarm zili + miktar + tutar + kâr taşıyor; not "göze batmasın
/// ama kaybolmasın" isteğinin kapalı kart karşılığı açılır panelin kendisi.
///
/// Not yoksa bölüm hiç çizilmez (boş bir "Not yok" başlığı her kartta
/// gürültü olurdu). En yeni [_enFazla] not; fazlası Tüm Hareketler'e
/// yönlendirilir — panel bir defter değil, pozisyonun özeti.
///
/// Her not dokununca hareket satırıyla AYNI not sayfasını açar: notu
/// gördüğü yerde düzeltebilsin, hareketlere gitmesin.
class _NotlarBolumu extends ConsumerWidget {
  const _NotlarBolumu({required this.lotlar});

  final List<Asset> lotlar;

  static const _enFazla = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notlar = notluIslemler(lotlar);
    if (notlar.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: SandikSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.notesSection,
            style: context.t.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: context.c.text36,
            ),
          ),
          for (final n in notlar.take(_enFazla))
            SandikTappable(
              semanticLabel: l10n.txOpenNoteWithNote(hareketTurEtiketi(l10n, n.islem)),
              onTap: () =>
                  showIslemNotuSheet(context, ref, asset: n.islem, not: n.not),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: SandikSpace.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hareket satırındaki not işaretiyle aynı ikon.
                    Padding(
                      padding: const EdgeInsets.only(top: SandikSpace.xs),
                      child: Icon(Icons.notes_rounded,
                          size: 14, color: context.c.text36),
                    ),
                    const SizedBox(width: SandikSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.not,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: context.t.bodyMedium?.copyWith(
                                color: context.c.text90, height: 1.35),
                          ),
                          const SizedBox(height: SandikSpace.xs),
                          // Hangi işleme ait: çok lot'lu pozisyonda "hangi
                          // alışın notu" sorusunun cevabı.
                          Text(
                            '${hareketTurEtiketi(l10n, n.islem)} · '
                            '${fmtTarihSaat(n.islem.addedDate)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.t.bodySmall
                                ?.copyWith(color: context.c.text36),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (notlar.length > _enFazla)
            Text(
              l10n.moreNotesCount(notlar.length - _enFazla),
              style: context.t.bodySmall?.copyWith(color: context.c.text36),
            ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;

  /// Değer bir sayı değil, düz metinse (örn. varlığın tam adı).
  ///
  /// Tabular figür hizalaması yalnızca rakamlar için anlamlı; metinde
  /// harf aralıklarını bozar.
  final bool isText;

  const _DetailItem({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.isText = false,
  });

  @override
  Widget build(BuildContext context) {
    final valueStyle =
        isText ? context.t.bodyMedium ?? const TextStyle() : context.t.numSmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          // Cümle düzeninde, olduğu gibi (yasin 5 Kas 2026, unslop): eskiden
          // `ustHarf` ile büyütülüyordu (bulgu #8 noktasız I bunun yüzündendi).
          label,
          style: context.t.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: context.c.text36,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: valueStyle.copyWith(
            fontSize: emphasize ? 15 : 13,
            fontWeight: FontWeight.w600,
            color: emphasize ? context.c.gold : context.c.text90,
            height: isText ? 1.35 : null, // sarma satırları sıkışmasın
          ),
        ),
      ],
    );
  }
}

// ── Sort Button ───────────────────────────────────────────────────────────────

/// Sıralama seçenekleri — `static const` DEĞİL: etiketler dile bağlı (3.20),
/// sözlük ise `context` ister. Düğme ve sayfa ortak bileşenden
/// (`SandikSiralamaDugmesi`, 2026-10-25); burada yalnız Portföy'ün seçenekleri.
List<SandikSiralamaSecenegi<PortfoySiralama>> _siralamaSecenekleri(
        AppLocalizations l) =>
    [
      for (final (deger, baslik, alt, ikon) in [
        (PortfoySiralama.valueDesc, l.sortMarketValue, l.sortHighToLow,
            Icons.arrow_downward_rounded),
        (PortfoySiralama.valueAsc, l.sortMarketValue, l.sortLowToHigh,
            Icons.arrow_upward_rounded),
        (PortfoySiralama.gainDesc, l.sortGainTry, l.sortHighestFirst,
            Icons.trending_up_rounded),
        (PortfoySiralama.gainAsc, l.sortGainTry, l.sortLowestFirst,
            Icons.trending_down_rounded),
        (PortfoySiralama.gainPctDesc, l.sortGainPct, l.sortHighestFirst,
            Icons.percent_rounded),
        (PortfoySiralama.gainPctAsc, l.sortGainPct, l.sortLowestFirst,
            Icons.percent_rounded),
        (PortfoySiralama.todayMoveDesc, l.sortTodayMove, l.sortTodayMoveSub,
            Icons.bolt_rounded),
        (PortfoySiralama.nameAsc, l.sortName, l.sortNameSub,
            Icons.sort_by_alpha_rounded),
      ])
        SandikSiralamaSecenegi(
            deger: deger, baslik: baslik, altBaslik: alt, ikon: ikon),
    ];

/// Portföy satırının başlığı: fon/hissede kod, diğerlerinde ad. "Ada göre"
/// sıralama da bunu kullanır — kullanıcı satırda ne okuyorsa ona göre
/// dizilir (THYAO "Türk Hava Yolları" diye değil, T'de durur).
String _satirBasligi(Asset a) => a.showTicker ? a.displayTicker! : a.name;

/// Portföy satırının alt metni: miktar · birim fiyat.
///
/// Tür yerine FİYAT (Ar-Ge 1 Kas 16:45, yasin "yap"): tür halkada, lejantta
/// ve süzgeçte zaten yazıyor; kartın ikinci bilgisi "kaçtan" sorusu.
/// Fiyat varlık detayının başlığıyla aynı sayı: TL birim değer
/// (`toTRY(toplam) / miktar`, döviz ve altında da doğru ölçek). ABD hissesi
/// kendi kotasyonuyla ($): "· ABD" ayrımı para biriminden okunur. Fiyat
/// bilinmiyorsa (0, elle fiyatsız) eski metin: tür — uydurma sayı yok.
///
/// Sözleşmeli türlerde miktar anlam taşımaz (2026-10-01 emülatör testi):
/// mevduatın "250.000 birim"i iç hesabın payıdır, BES'in "318.850,44 pay"ı
/// da üç ayrı fon satırının hangi sözleşmeye ait olduğunu söylemez. Mevduat
/// yalnız türünü, BES kurumunu ve katkı tipini yazar
/// ("Anadolu Hayat · Devlet katkısı"). Eurobond fiyatı nominal başına
/// yüzdedir, birim fiyat gibi okunmaz: tür kalır.
///
/// Bakiye gizliyken fiyat yazılmaz (miktar × fiyat toplamı ele verir);
/// eski metin, tür, kalır.
String _satirAltMetni(BuildContext context, Asset a, PortfolioState pState,
    {bool gizli = false}) {
  final l10n = context.l10n;
  // ABD hissesi (bayrak `abd_hisse`): satırda yalnız sembol (AAPL) var;
  // pazar yazılmazsa BIST hissesinden ayırt edilmez. Yalnız `'abd'` alt
  // kategorili lot'ta — o lot ancak bayrak açıkken doğar.
  final tur = a.abdHissesi
      ? '${a.type.labelOf(l10n)} · ${l10n.stockMarketUs}'
      : a.type.labelOf(l10n);
  if (a.type == AssetType.mevduat) return tur;
  if (a.type == AssetType.bes) {
    final kurum = a.besKurumu;
    final tip = a.subCategory == BesAltKategori.devletKatkisi
        ? l10n.pensionGov
        : tur;
    return kurum == null ? tip : '$kurum · $tip';
  }
  final miktar = fmtNum(a.quantity,
      digits: a.quantity == a.quantity.truncateToDouble() ? 0 : 2);
  final sag = (gizli ? null : _satirFiyati(a, pState)) ?? tur;
  return a.unitIsPrefix
      ? '${a.unitLabel}$miktar · $sag'
      : '$miktar ${a.unitLabel} · $sag';
}

/// Kart alt metnindeki birim fiyat; bilinmiyorsa `null` (bkz.
/// [_satirAltMetni]).
String? _satirFiyati(Asset a, PortfolioState pState) {
  if (a.type == AssetType.eurobond) return null;
  if (a.currentPrice <= 0 || a.quantity <= 0) return null;
  final azami = a.type.fiyatHassasiyeti;
  if (a.abdHissesi) {
    return fmtFiyat(a.currentPrice,
        azami: azami, symbol: kotasyonSembolu(a.ticker, a.currency));
  }
  // TL varlıkta kaynağın kendi fiyatı (basamak kaybı yok); dövizli ve
  // altında TL birim değer.
  final birim = a.currency == 'TRY'
      ? a.currentPrice
      : pState.toTRY(a.totalValue, a.currency) / a.quantity;
  if (!birim.isFinite || birim <= 0) return null;
  return fmtFiyat(birim, azami: azami);
}
