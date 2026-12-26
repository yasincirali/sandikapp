import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/asset.dart' show Asset, birimEtiketi;
import '../providers/bulk_cart_provider.dart';
import '../services/ice_aktarma_satislari.dart';
import '../services/ice_aktarma_kotasi.dart';
import '../services/analytics_service.dart';
import '../widgets/ice_aktarma_kota_sheet.dart';
import '../providers/portfolio_provider.dart';
import '../providers/sozlesme_provider.dart';
import '../models/gorunum_kapsami.dart';
import '../providers/portfoy_provider.dart';
import '../widgets/portfoy_secici.dart';
import '../services/price_service.dart';
import '../services/tefas_service.dart';
import '../services/review_prompt_service.dart';
import '../theme/sandik.dart';
import '../widgets/sandik_app_bar.dart';
import '../utils/friendly_error.dart';
import '../utils/sandik_snack.dart';
import '../utils/tr_format.dart';
import 'add_asset_screen.dart';
import 'csv_import_screen.dart';
import 'paywall_screen.dart';
import '../widgets/custom_loading_indicator.dart';
import '../widgets/review_prompt_sheet.dart';
import '../l10n/l10n.dart';
import '../services/crash_reporter.dart';
import '../services/varlik_eklendi.dart';
import '../widgets/ekran_goruntusu_ekle.dart';
import '../widgets/sandik_async_button.dart';

class BulkAddAssetScreen extends ConsumerStatefulWidget {
  const BulkAddAssetScreen({super.key});

  @override
  ConsumerState<BulkAddAssetScreen> createState() => _BulkAddAssetScreenState();
}

class _BulkAddAssetScreenState extends ConsumerState<BulkAddAssetScreen> {
  bool _saving = false;
  int _saved = 0;
  // İlerleme paydası kayıt başında sabitlenir: başarılı kalemler sepetten
  // anında düştüğü için `items.length` kayıt sürerken küçülür ve
  // "3 / 2" gibi saçma bir oran gösterirdi (2026-09-23 denetimi F13).
  int _toplam = 0;

  /// Sepetin portföyü (çoklu portföy, 0133): sepet düzeyinde TEK seçim.
  /// Seçilmediyse o an seçili portföy, o da yoksa Ana (`null`).
  String? _portfoy;
  bool _portfoySecildi = false;
  String? get _hedefPortfoy =>
      _portfoySecildi ? _portfoy : ref.read(varsayilanYeniPortfoyProvider);

  Future<void> _openAddForm({BulkCartItem? existing}) async {
    await pushGuarded(
      context,
      adaptiveRoute<void>(
        settings: const RouteSettings(name: 'add_asset'),
        builder: (_) => AddAssetScreen(
          cartMode: true,
          cartInitial: existing,
        ),
      ),
    );
  }

  /// Görüntü okunurken kayıt ve ikinci okuma kapalı.
  bool _gorselOkunuyor = false;

  /// Ekran görüntüsünden sepete (2026-10-19; akış
  /// `ekranGoruntusundenSepete`). Okunurken kayıt kapalı: yarım okumayla
  /// sepet kaydedilmesin.
  Future<void> _ekranGoruntusundenEkle() async {
    if (_saving) return;
    setState(() => _gorselOkunuyor = true);
    try {
      await ekranGoruntusundenSepete(context, ref);
    } finally {
      if (mounted) setState(() => _gorselOkunuyor = false);
    }
  }

  Future<void> _saveAll() async {
    // Buton `_saving`'e bağlı ama devre dışı hâli bir sonraki karede
    // çizilir; aynı karedeki ikinci dokunuş ikinci bir toplu kayıt
    // başlatmasın.
    if (_saving) return;
    var items = ref.read(bulkCartProvider);
    if (items.isEmpty) return;
    // Portföy kayıt başında sabitlenir: kayıt sürerken seçici kilitli, ama
    // alım ve satışlar aynı portföye yazılmalı.
    final hedef = _hedefPortfoy;

    // ── 0) Kota kayıttan ÖNCE sorulur (paywall incelemesi, 2026-10-20) ────
    // Eskiden kalemler paralel yazılır, kota kalem kalem kapıda durur ve
    // 15 kalemlik ekstrenin ilk 10'u yazılıp gerisi sepette kalırdı; kullanıcı
    // bunu ancak hata özetinden öğrenirdi. Şimdi "N kalem var, M'si sığıyor"
    // denir ve kullanıcı seçer; kalem kalem kapı yarış ağı olarak kalır.
    final kota = ref.read(varlikKotasiProvider);
    final kayitli = ref.read(kotaAnahtarlariProvider);
    if (kota != null && kayitli != null) {
      final plan = iceAktarmaKotaPlani(
          kalemler: items, kayitli: kayitli, sinir: kota.sinir);
      if (plan.asiyor) {
        unawaited(AnalyticsService.instance
            .logPremiumGateShown(feature: 'bulk_add_quota_plan'));
        // Paywall satın almadan kapanınca sheet BİR kez daha açılır (UI/UX
        // turu 20, 2026-11-26 #3): eskiden her şey sessizce dururdu, sheet de
        // gitmişti; kullanıcı Kaydet'e yeniden basıp aynı soruyu baştan
        // görüyordu. İkinci sorunda "sığanları kaydet" ya da vazgeç seçebilir.
        // Döngü yok: ikinci kez Premium seçip yine kapatırsa durur.
        for (var tur = 0;; tur++) {
          final secim = await IceAktarmaKotaSheet.sor(context,
              bulunan: items.length,
              sigan: plan.sigan.length,
              sinir: kota.sinir);
          if (!mounted) return;
          if (secim == IceAktarmaKotaSecimi.vazgec) return;
          if (secim == IceAktarmaKotaSecimi.siganlar) {
            items = plan.sigan;
            break;
          }
          final upgraded = await PaywallScreen.show(context,
              source: 'bulk_add_asset_limit');
          if (!mounted) return;
          // Premium'a geçti: sınır kalktı, hepsi yazılır.
          if (upgraded == true) break;
          if (tur >= 1) return;
        }
        if (items.isEmpty) return;
      }
    }

    setState(() {
      _saving = true;
      _saved = 0;
      _toplam = items.length;
    });

    final failures = <String>[];
    final portfolio = ref.read(portfolioProvider.notifier);
    // ## Neden kaydedilen kalem sepetten ANINDA düşüyor (2026-09-23 denetimi F13)
    // Kısmi hatada sepet olduğu gibi kalıyordu; kullanıcı "tekrar dene"
    // dediğinde (ya da premium'a geçip otomatik yeniden deneme çalıştığında)
    // zaten kaydedilmiş kalemler İKİNCİ kez ekleniyordu. Artık her başarılı
    // insert kendi kalemini sepetten siler; sepette yalnızca eklenemeyenler
    // kalır ve yeniden deneme yalnızca onları dener. Notifier baştan alınır:
    // sağlayıcı global (autoDispose değil), ekran kapansa bile yazılabilir.
    final sepet = ref.read(bulkCartProvider.notifier);
    // Sözlük fiyat çekiminden ÖNCE çözülür: `context` async boşluğun ardında
    // kullanılamaz (`use_build_context_synchronously`).
    final l = context.l10n;

    // ── 1) Eksik fiyatları çek ─────────────────────────────────────────────
    // Bugün seçilmiş item'lar için toplu spot fetch (tek batch).
    // Geçmiş tarihli item'lar için per-item tarihsel kapanış fetch et —
    // aksi halde 6 ay önce alınmış varlık bugünkü fiyatla eklenir ve
    // portföy PnL'i yanlış görünür.
    final now = DateTime.now();
    bool isToday(DateTime d) =>
        d.year == now.year && d.month == now.month && d.day == now.day;

    final tefasCodes = <String>{};
    final yahooSymbols = <String>{};
    for (final item in items) {
      if (item.price > 0 || item.ticker.isEmpty) continue;
      if (!isToday(item.addedDate)) continue; // tarihsel için per-item fetch
      if (item.ticker.startsWith('TEFAS:')) {
        tefasCodes.add(item.ticker.replaceFirst('TEFAS:', ''));
      } else {
        yahooSymbols.add(item.ticker);
      }
    }

    final priceFetches = await Future.wait([
      if (tefasCodes.isNotEmpty)
        TefasService.instance
            .fetchPrices(tefasCodes.toList())
            .catchError((_) => <String, double>{})
      else
        Future.value(<String, double>{}),
      if (yahooSymbols.isNotEmpty)
        PriceService.instance
            .fetchQuotes(yahooSymbols.toList())
            .catchError((_) => <String, YahooQuote>{})
      else
        Future.value(<String, YahooQuote>{}),
    ]);
    final tefasPrices = priceFetches[0] as Map<String, double>;
    final yahooQuotes = priceFetches[1] as Map<String, YahooQuote>;

    // Geçmiş tarihli item'lar için tarihsel kapanış — paralel fetch.
    final historicalPrices = <String, double>{}; // key: itemId
    await Future.wait(items.where((it) {
      return it.price <= 0 && it.ticker.isNotEmpty && !isToday(it.addedDate);
    }).map((it) async {
      try {
        final hist = await PriceService.instance
            .fetchHistoricalClose(it.ticker, it.addedDate);
        if (hist != null && hist > 0) {
          historicalPrices[it.id] = hist;
        }
      } catch (_) {
        // Sessiz — resolvePrice fallback olarak spot deneyecek.
      }
    }));

    double resolvePrice(BulkCartItem item) {
      if (item.price > 0 || item.ticker.isEmpty) return item.price;
      // Tarihsel varsa onu kullan.
      final hist = historicalPrices[item.id];
      if (hist != null && hist > 0) return hist;
      // Bugün ya da tarihsel fetch başarısız → spot fallback.
      if (item.ticker.startsWith('TEFAS:')) {
        final code = item.ticker.replaceFirst('TEFAS:', '');
        return tefasPrices[code] ?? 0.0;
      }
      final q = yahooQuotes[item.ticker.toUpperCase()];
      if (q?.regularMarketPrice != null && q!.regularMarketPrice! > 0) {
        return q.regularMarketPrice!;
      }
      return 0.0;
    }

    // ── 2) Alım insert'lerini paralel çalıştır ─────────────────────────────
    // Satışlar burada YAZILMAZ (karar 5.4): alımlar defterde olmadan
    // "o gün elde kaç lot vardı" sorusu cevaplanamaz. Onlar 3. adımda.
    bool limitHit = false;
    await Future.wait(
        items.where((i) => !i.satis && i.mevduat == null).map((item) async {
      try {
        await portfolio.addAsset(
          name: item.name,
          ticker: item.ticker,
          type: item.type,
          quantity: item.quantity,
          purchasePrice: resolvePrice(item),
          currency: item.currency,
          notes: '',
          isManualPrice: item.isManualPrice,
          subCategory: item.subCategory,
          unitType: item.unitType,
          addedDate: item.addedDate,
          portfoyId: hedef,
          yol: item.yol,
          // Ekran görüntüsünden maliyeti okunamayan kalem: lot o günün
          // fiyatıyla yazılır ama işaretli kalır (0162) — ana ekrandaki
          // "bilgi eksik" satırı maliyeti girmeyi hatırlatır.
          maliyetBilinmiyor: item.maliyetSonra && item.price <= 0,
        );
        sepet.remove(item.id);
        if (mounted) setState(() => _saved++);
      } on AssetLimitExceededException {
        limitHit = true;
        failures.add(l.assetLimitReachedFor(item.name));
      } catch (e) {
        failures.add('${item.name}: ${friendlyError(e)}');
      }
    }));

    // ── 2b) Vadeli mevduat (ekstreden): sözleşme + dönem + anapara lotu ──
    // Lot tek başına anlamsız (birim değer faiz ve vadeden); `addAsset`
    // değil, mevduat formunun kullandığı `mevduatAc`. Sıralı: her biri üç
    // tablo yazar ve hatada kendi sözleşmesini geri alır.
    final sozlesme = ref.read(sozlesmeProvider.notifier);
    for (final item in items.where((i) => i.mevduat != null)) {
      final m = item.mevduat!;
      try {
        await sozlesme.mevduatAc(
          kurum: m.kurum,
          ad: item.name,
          anapara: item.quantity,
          yillikFaiz: m.yillikFaiz,
          stopaj: m.stopaj,
          baslangic: item.addedDate,
          vadeGun: m.vadeGun,
          portfoyId: hedef,
          yol: item.yol,
        );
        sepet.remove(item.id);
        if (mounted) setState(() => _saved++);
      } on AssetLimitExceededException {
        limitHit = true;
        failures.add(l.assetLimitReachedFor(item.name));
      } catch (e) {
        failures.add('${item.name}: ${friendlyError(e)}');
      }
    }

    // ── 3) Satışlar: güncel defterle planla, tarih sırasıyla yaz ──────────
    // Elde olandan fazla satış ve fiyatı bulunamayan satış YAZILMAZ; sepette
    // kalır, nedeni hata özetinde söylenir. Sıralı: her satış bir öncekinin
    // düştüğü miktarı görmeli (plan bunu zaten hesaplıyor, yazım da sırayla).
    final satislar = items.where((i) => i.satis).toList();
    if (satislar.isNotEmpty) {
      final tumDefter =
          ref.read(portfolioProvider).valueOrNull?.assets ?? const <Asset>[];
      // Satış hedef portföyün DEFTERİYLE planlanır (0133): "o gün elde kaç
      // lot vardı" ve ağırlıklı maliyet o portföyün lotlarından; başka
      // portföydeki lotlar satışı karşılamaz. Özellik görünmüyorsa bütün
      // defter (bugünkü davranış).
      final pk = ref.read(portfoyKapsamiProvider);
      final defter = ref.read(cokluPortfoyGorunurProvider)
          ? portfoyLotlari(tumDefter, hedef ?? PortfoySecimi.ana, pk.bilinen)
          : tumDefter;
      final plan =
          IceAktarmaSatislari.planla(defter: defter, satislar: satislar);
      for (final r in plan.reddedilen) {
        failures.add(l.importSellExceedsHolding(r.name));
      }
      for (final p in plan.yazilacak) {
        final fiyat = resolvePrice(p.kalem);
        if (fiyat <= 0) {
          failures.add(l.importSellNoPrice(p.kalem.name));
          continue;
        }
        try {
          await portfolio.addSellTransaction(
            asset: IceAktarmaSatislari.pozisyonGorunumu(p, fiyat)
                .copyWithPortfoy(hedef),
            quantity: p.kalem.quantity,
            sellPrice: fiyat,
            addedDate: p.kalem.addedDate,
          );
          sepet.remove(p.kalem.id);
          if (mounted) setState(() => _saved++);
        } catch (e) {
          failures.add('${p.kalem.name}: ${friendlyError(e)}');
        }
      }
    }

    if (!mounted) return;
    setState(() => _saving = false);

    if (limitHit) {
      final upgraded = await PaywallScreen.show(
        context,
        source: 'bulk_add_asset_limit',
      );
      if (upgraded == true && mounted) {
        // Kullanıcı premium'a geçti — sepette yalnızca eklenemeyenler
        // kaldığı için yeniden deneme kaydedilenleri tekrar eklemez.
        CrashReporter.arkaPlan(_saveAll(), reason: 'bulk_add_asset_screen._saveAll');
        return;
      }
      // Premium'a geçmediyse sessizce dönme: kaçının eklendiğini ve
      // kalanların sepette beklediğini aşağıdaki özet söyler.
      if (!mounted) return;
    }

    if (failures.isEmpty) {
      // `clear()` YOK (UI/UX turu 20, 2026-11-26 #1): kaydedilen kalem zaten
      // anında sepetten düşüyor (F13). Eskiden burada sepet toptan
      // temizlenirdi; kota sheet'inde "sığanları kaydet, kalanı sepette
      // bırak" seçilince sığmayan kalemler (çoğu ekstreden okunup elle
      // düzeltilmiş satırlar) sözün tersine siliniyordu. Kalan varsa ekran
      // kapanırken tek satırla söylenir.
      final bekleyen = ref.read(bulkCartProvider).length;
      // Başarı dialog'u YOK — tekli ekleme de göstermiyor. Başarılı bir
      // kayıt kendini portföyde görünen yeni satırlarla zaten anlatır;
      // araya onay penceresi koymak kullanıcıya fazladan bir dokunuş
      // yaptırır ve iki akışın hissini ayırıyordu.
      //
      // `true` döndür: bu ekran `AddAssetScreen`'in ÜSTÜNDE açılıyor
      // (MainNav → AddAssetScreen → BulkAddAssetScreen). Sadece kendini
      // kapatmak kullanıcıyı boş varlık ekleme formunda bırakıyordu.
      // Sonuç `AddAssetScreen`'e gider, o da kendini kapatır.
      //
      // Değerlendirme istemi bu ekran KAPANDIKTAN sonra, kök navigator
      // bağlamında sorulur: kullanıcı portföyünde yeni satırları görürken.
      // Varlık sayısı eşiği YOK (2026-10-04'e kadar ≥3'tü): tekli ekleme de
      // artık bir an (`ReviewAni.varlikEklendi`), iki kalemlik sepeti
      // dışarıda bırakmak tutarsız olurdu. Sıklığı servis kapıları sınırlar.
      if (mounted) {
        final rootCtx = Navigator.of(context, rootNavigator: true).context;
        // İKİ pop art arda (bu ekran → AddAssetScreen → sekmeler) bitsin,
        // ana ekran yerleşsin; hemen sormak kapanan ekranın üstüne sheet
        // açardı. Süre yüzey geçişinin iki katı: iki geçiş var. Pop'tan
        // ÖNCE okunur; sonrasında bu State'in bağlamı geçersiz.
        final bekle = SandikMotion.surfaceOf(context) * 2;
        // Portföy "Tümü"de açılır (`VarlikEklendi`). Tek kalemse o satır
        // parlar; birden çok satırda hangisinin parlayacağı belirsiz.
        VarlikEklendi.duyur(
            pozisyonAnahtari: _saved == 1
                ? ref.read(portfolioProvider.notifier).sonEklenenPozisyon
                : null);
        // Kendi rotası: satın alma sonrası seçilen hedef üstte açıksa onu
        // kapatmasın (`kendiRotasiniKapat`, UI/UX turu 20 #2).
        kendiRotasiniKapat(context, true);
        if (bekleyen > 0 && rootCtx.mounted) {
          sandikSnack(rootCtx, l.iktSepetteBekliyor(bekleyen));
        }
        await Future<void>.delayed(bekle);
        if (rootCtx.mounted) {
          await ReviewPromptSheet.belkiGoster(rootCtx, ReviewAni.topluEkleme);
        }
      }
    } else {
      // Kaç kalemin kaydedildiği ve eklenemeyenlerin sepette beklediği açıkça
      // söylenir: kullanıcı yeniden denemenin kopya üretmeyeceğini bilmeli.
      final ilkUc = failures.take(3).join('\n');
      await showSandikDialog(
        context: context,
        kind: SandikDialogKind.error,
        title: l.someAssetsNotAdded,
        message: '${l.bulkAddPartialResult(items.length - failures.length, failures.length)}'
            '\n\n$ilkUc${failures.length > 3 ? '\n…' : ''}',
      );
    }
  }

  Future<void> _confirmClear() async {
    final ok = await showSandikConfirm(
      context: context,
      title: 'Sepeti temizle',
      message: context.l10n.clearCartConfirm,
      confirmLabel: 'Temizle',
      destructive: true,
    );
    if (ok) ref.read(bulkCartProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(bulkCartProvider);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        backgroundColor: context.c.background,
        appBar: SandikAppBar(
          titleWidget:
              Text('Toplu Ekle${items.isEmpty ? '' : ' (${items.length})'}'),
          actions: [
            // Sepet doluyken de ekran görüntüsü eklenebilir (boş hâlde
            // düğme gövdede). Okunurken simge göstergeye döner.
            if (!_saving && items.isNotEmpty)
              SandikAsyncTap(
                onTap: _ekranGoruntusundenEkle,
                semanticLabel: context.l10n.importScreenshotAdd,
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.add_photo_alternate_outlined),
                ),
              ),
            if (!_saving)
              IconButton(
                tooltip: context.l10n.pasteCsv,
                icon: const Icon(Icons.content_paste_go_rounded),
                onPressed: () => pushGuarded(
                  context,
                  adaptiveRoute<bool>(settings: const RouteSettings(name: 'csv_import'), builder: (_) => const CsvImportScreen()),
                ),
              ),
            if (items.isNotEmpty && !_saving)
              IconButton(
                tooltip: 'Sepeti temizle',
                icon: const Icon(Icons.delete_sweep_outlined),
                onPressed: _confirmClear,
              ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: items.isEmpty ? _emptyState() : _list(items),
            ),
            _bottomBar(items),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    // Kaydırılabilir: büyük yazıda (Dynamic Type ×2) üç öğe ve açıklama
    // ekrana sığmıyor, taşma şeridi çıkıyordu (2026-10-19 önizlemesi).
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: SandikSpace.xxl, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: context.c.amberFill.withValues(alpha: 0.10),
                shape: BoxShape.circle,
                border: Border.all(
                    color: context.c.amberFill.withValues(alpha: 0.30),
                    width: 1),
              ),
              child: Icon(Icons.playlist_add_rounded,
                  color: context.c.amberText, size: 34),
            ),
            const SizedBox(height: 16),
            Text(context.l10n.cartEmpty,
                style: context.t.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700, color: context.c.text90)),
            const SizedBox(height: SandikSpace.sm),
            Text(
              context.l10n.cartEmptyBody,
              textAlign: TextAlign.center,
              style: context.t.bodyMedium
                  ?.copyWith(color: context.c.text58, height: 1.4),
            ),
            const SizedBox(height: 16),
            // Ekran görüntüsünden ekle (2026-10-19): elle girişin en
            // kısa alternatifi, bu yüzden ilk sırada.
            // Boy asgari (sabit değil): büyük yazıda etiket satır kırar,
            // kırpılmaz.
            SandikAsyncButton(
              tur: SandikAsyncTur.cerceve,
              height: null,
              icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
              onPressed: _ekranGoruntusundenEkle,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(SandikTouch.anaDugme),
              ),
              child: Text(context.l10n.importScreenshotAdd),
            ),
            const SizedBox(height: SandikSpace.xs),
            Text(
              context.l10n.importScreenshotHint,
              textAlign: TextAlign.center,
              style: context.t.bodySmall?.copyWith(color: context.c.text58),
            ),
            const SizedBox(height: SandikSpace.md),
            OutlinedButton.icon(
              onPressed: () => pushGuarded(
                context,
                adaptiveRoute<bool>(settings: const RouteSettings(name: 'csv_import'), builder: (_) => const CsvImportScreen()),
              ),
              icon: const Icon(Icons.content_paste_go_rounded, size: 18),
              label: Text(context.l10n.pasteFromStatement),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.c.amberText,
                side: BorderSide(color: context.c.hairline),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<BulkCartItem> items) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context), 12, SandikSpace.screenH(context), 12),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final it = items[i];
        return _BulkItemTile(
          item: it,
          // Mevduat kalemi formda düzenlenmez: ekleme formu sözleşme
          // alanlarını (faiz, vade) taşımıyor; silinip yeniden içe aktarılır.
          onEdit: _saving || it.mevduat != null
              ? null
              : () => _openAddForm(existing: it),
          onDelete: _saving
              ? null
              : () => ref.read(bulkCartProvider.notifier).remove(it.id),
        );
      },
    );
  }

  Widget _bottomBar(List<BulkCartItem> items) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: context.c.surface1,
          border: Border(top: BorderSide(color: context.c.overlay, width: 1)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Sepetin portföyü (0133) — özellik görünmüyorsa sıfır boy.
            if (items.isNotEmpty && !_saving)
              PortfoyFormSecici(
                secili: _portfoySecildi
                    ? _portfoy
                    : ref.watch(varsayilanYeniPortfoyProvider),
                onSec: (v) => setState(() {
                  _portfoy = v;
                  _portfoySecildi = true;
                }),
                bosluk: const EdgeInsets.only(bottom: SandikSpace.smd),
              ),
            // Asgari boy (sabit değil): büyük yazıda etiket kırpılmasın
            // (HIG Dynamic Type, 2026-10-19 önizlemesi ×2'de taşıyordu).
            ConstrainedBox(
              constraints: const BoxConstraints(
                  minWidth: double.infinity, minHeight: 48),
              child: OutlinedButton.icon(
                onPressed: _saving ? null : () => _openAddForm(),
                icon: Icon(Icons.add_rounded, color: context.c.amberText),
                label: Text(
                  'Varlık Ekle',
                  style: context.t.bodyLarge?.copyWith(
                      color: context.c.amberText, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                      color: context.c.amberFill.withValues(alpha: 0.45),
                      width: 1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SandikRadius.md)),
                ),
              ),
            ),
            const SizedBox(height: SandikSpace.smd),
            ConstrainedBox(
              constraints: const BoxConstraints(
                  minWidth: double.infinity, minHeight: 52),
              // BİLİNÇLİ İSTİSNA (tek yükleniyor davranışı, 2026-10-08):
              // SandikAsyncButton DEĞİL. Meşgul düğme yalnız gösterge değil
              // "3/10 kaydediliyor" ilerlemesini de taşır; standart bileşen
              // etiketi gizleyip yalnız gösterge koyar. `_saving` zaten
              // ekranın tamamını kilitler (geri tuşu, satır düzenle/sil,
              // Varlık Ekle) — çift dokunuş koruması oradan gelir.
              child: FilledButton(
                onPressed: _saving || _gorselOkunuyor || items.isEmpty
                    ? null
                    : _saveAll,
                style: FilledButton.styleFrom(
                  backgroundColor: context.c.amberFill,
                  foregroundColor: context.c.onAmber,
                  disabledBackgroundColor:
                      context.c.amberFill.withValues(alpha: 0.25),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SandikRadius.md)),
                ),
                child: _saving
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CustomLoadingIndicator(size: 18),
                          const SizedBox(width: 12),
                          Text(
                            context.l10n.bulkAddSavingProgress(_saved, _toplam),
                            style: context.t.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      )
                    : Text(
                        items.isEmpty
                            ? 'Kaydet'
                            : context.l10n.saveAllCount(items.length),
                        // Renk açıkça `onAmber` (açık tema denetimi
                        // 2026-10-08): `bodyLarge` kendi rengini (`text90`)
                        // taşır ve düğmenin `foregroundColor`'ını ezer —
                        // koyu temada amber üstüne beyaz 1,87:1 kalıyordu.
                        // Pasifken (boş sepet) eski ton: soluk dolguda koyu
                        // yazı okunmazdı.
                        style: context.t.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: items.isEmpty ? null : context.c.onAmber),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Liste kartı
// ─────────────────────────────────────────────────────────────────────────────

class _BulkItemTile extends StatelessWidget {
  const _BulkItemTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final BulkCartItem item;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  // Türkçe biçim (`1.234,75`, `0,125`) — 2026-09-23 yeniden testi: eskiden
  // `double.toString()` sepette "1234.75 TRY" yazıyordu; aynı sayı Ekle
  // formunda "1.234,75" görünüyordu. 6 hane: fon/kripto adedi kırpılmasın.
  String _fmt(double v) => fmtNumFlex(v, maxDigits: 6);

  /// ⚠️ `Asset.unitLabel`'ın KOPYASI ve ondan AYRIŞMIŞ durumda: burada
  /// hisse/fon "adet" derken model "lot" diyor. Bu ekran `Asset` değil
  /// `BulkCartItem` tuttuğu için ortak getter doğrudan çağrılamıyor.
  /// Birleştirme TECHNICAL_DEBT.md'ye yazıldı (2026-09-10).
  /// Ortak kaynak (`models/asset.dart`).
  ///
  /// Buradaki eski kopya `type`'a hiç bakmıyordu: hisse ve fon `default`
  /// dalına düşüp **"adet"** yazıyordu, aynı varlık kaydedildikten sonra
  /// **"lot"** görünüyordu. Kopya silindi; ayrışma böyle başlamıştı.
  String _unitLabel() => birimEtiketi(
        type: item.type,
        unitType: item.unitType,
        currency: item.currency,
        ticker: item.ticker,
      );

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = item.addedDate.year == now.year &&
        item.addedDate.month == now.month &&
        item.addedDate.day == now.day;
    final dateLabel = isToday
        ? null
        : DateFormat('d MMM yyyy', 'tr_TR').format(item.addedDate);

    // Satış satırı (karar 5.4) ilk kelimede ve renkte ayrışır: aynı sembolün
    // alışı ve satışı sepette alt alta durur, yön yalnız renkle anlatılmaz.
    final m = item.mevduat;
    final subtitle = m != null
        ? [
            context.l10n.cartDepositSubtitle(fmtPct(m.yillikFaiz), m.vadeGun),
            fmtTRY(item.quantity, digits: 2),
            if (dateLabel != null) dateLabel,
          ].join(' · ')
        : <String>[
      if (item.satis) context.l10n.cartSellTag,
      '${_fmt(item.quantity)} ${_unitLabel()}',
      if (item.price > 0) '${_fmt(item.price)} ${item.currency}',
      // "Maliyet sonra girilecek" alt satırda kendi başına (kırpılmasın).
      if (item.price <= 0 && !item.maliyetSonra) 'Fiyat otomatik',
      if (dateLabel != null) dateLabel,
      if (item.subCategory != null && item.subCategory!.isNotEmpty)
        item.subCategory!,
    ].join(' · ');

    return SandikTappable(
      soluk: true,
      haptic: SandikHaptic.none,
      onTap: onEdit,
      child: SandikCard(
        padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: item.type.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(SandikRadius.md),
              ),
              child: Icon(item.type.icon,
                  color: item.type.onSurface(context), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name.isEmpty ? item.type.labelOf(context.l10n) : item.name,
                    style: context.t.bodyLarge?.copyWith(
                        color: context.c.text90, fontWeight: FontWeight.w600),
                    // Büyük yazıda ad kesilmez, alt satıra iner: benzer
                    // adlı iki fon "Marmara …" diye ayırt edilemiyordu.
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: SandikSpace.xs),
                  Text(subtitle,
                      style: context.t.titleSmall?.copyWith(
                          color:
                              item.satis ? context.c.loss : context.c.text58),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  // Ekran görüntüsünden gelen, maliyeti okunamayan satır
                  // (2026-10-19). Ayrı satır: büyük yazıda ilk satır
                  // kırpılınca bu uyarı kaybolmasın. Anlam metinde, renk
                  // yalnız vurgu.
                  if (item.maliyetSonra) ...[
                    const SizedBox(height: SandikSpace.xs),
                    Text(
                      context.l10n.cartCostLater,
                      style: context.t.titleSmall
                          ?.copyWith(color: context.c.amberText),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Düzenle',
              onPressed: onEdit,
              icon:
                  Icon(Icons.edit_outlined, color: context.c.text58, size: 20),
            ),
            IconButton(
              tooltip: 'Sil',
              onPressed: onDelete,
              icon:
                  Icon(Icons.close_rounded, color: context.c.text58, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
