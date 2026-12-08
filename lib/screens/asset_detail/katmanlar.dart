part of '../asset_detail_screen.dart';

/// Katmanlı varlık detayı (Sadeleştirme 2, S4; bayrak `varlik_detay_katmanli`,
/// varsayılan KAPALI). `asset_detail_screen.dart`'ın part'ı.
///
/// ## Neden katman
/// Grafiğin altı düz bir yığındı: pozisyonun yedi satırı, istatistikler,
/// sonra varlığa göre altı-yedi analiz kartı, sözleşme, temettü, KAP. Her
/// kart kendi başlığıyla tam boy çiziliyordu; "param ne durumda" sorusunun
/// cevabı ile "hacim radarı ne diyor" aynı ağırlıkta duruyordu. Robinhood
/// düzeni: üstte fiyat + grafik (değişmedi), sonra pozisyonun ÖZETİ (üç
/// sayı, ayrıntısı bir dokunuşta), sonra analiz başlıkları kapalı satır
/// olarak, en altta geçmiş ve belgeler. Hiçbir kart kaldırılmadı —
/// yalnızca katlandı ya da yer değiştirdi (kullanıcı şartı: veri kaybı yok).
///
/// Varlık sayfası (`varlik_sayfasi.dart`) bu düzene GEÇMEZ: kullanıcı kararı
/// 2026-10-08, iki varlık yüzeyi ayrı kalır.
///
/// Bayrak kapalıyken bu dosyadaki hiçbir şey çağrılmaz; eski yığın
/// `build()` içinde birebir duruyor.
extension _DetayKatmanlar on _AssetDetailScreenState {
  /// Grafiğin altındaki katmanlar: Pozisyonun → istatistik → Analiz →
  /// Geçmiş ve belgeler → yasal ibare.
  ///
  /// [ayrinti] eski pozisyon kartının satırları (`kabuksuz`); çağıran kurar
  /// çünkü dönem etiketi ve dönem değişimi `build()`'in yerelleridir.
  List<Widget> _katmanliGovde({
    required BazPara baz,
    required _PnlOzeti pnl,
    required Widget ayrinti,
    required bool isOwnAsset,
    required PortfolioState? pState,
  }) {
    final l = context.l10n;
    final analiz = _analizKatmanlari();
    // İleri seviyede analiz satırları AÇIK başlar: o kullanıcı göstergeleri
    // okumak için gelir, her girişte altı dokunuş istemek ceza olur.
    // Seviye ekran açıkken değişirse açık/kapalı hâl korunur (satırın kendi
    // durumu) — kullanıcının elle açtığı satır kapanmasın.
    final ileri =
        ref.watch(yatirimciSeviyesiProvider) == YatirimciSeviyesi.ileri;
    final birimGizli = widget.asset.type == AssetType.mevduat;

    return [
      // ── 2. Pozisyonun ──
      SandikSectionHeader(title: l.adPositionUpper),
      const SizedBox(height: SandikSpace.sm),
      _KatmanliPozisyonKarti(
        baz: baz,
        pnl: pnl,
        // Mevduatta miktar "250.000 birim" kullanıcıya bir şey söylemez
        // (`_PozisyonKarti.birimGizli` ile aynı karar) — iki sayı kalır.
        miktarMetni: birimGizli
            ? null
            : widget.asset.miktarMetni(
                _canli.asset.quantity, (v, d) => fmtNum(v, digits: d)),
        ayrinti: ayrinti,
        // Mevduatta birim değer (₺1,37) bir şey söylemez: orada toplam
        // kâr/zarar kalır. Maliyet bilinmiyorsa "—" (uydurma yok); sayı
        // grafikteki maliyet çizgisiyle aynı kaynaktan (`alarmMaliyeti`).
        ortalamaMaliyetMetni: birimGizli
            ? null
            : (alarmMaliyeti(_canli.lots) == null || pnl.anchorUnitTRY <= 0
                ? '—'
                : _birimBicimi(pnl.anchorUnitTRY).format(pnl.anchorUnitTRY)),
        // Enflasyon → kur ayrışması → başa baş: iki düzenin ortak grubu
        // (`_pozisyonEkSatirlari`, 2026-11-15); eskiden yalnız burada
        // çiziliyordu.
        ekSatirlar: _pozisyonEkSatirlari(
            baz: baz, pnl: pnl, isOwnAsset: isOwnAsset, pState: pState),
      ),
      // Eski yığındaki yeri: pozisyonun hemen altı. #113 (eurobond) ile #116
      // (bu düzen) aynı gün ayrı dallarda yazıldı; katmanlı gövdeye
      // taşınmamıştı ve iki bayrak birlikte açılınca tahvil kartı
      // kayboluyordu (2026-10-09, bulut denemesi).
      _eurobondKarti(),
      const SizedBox(height: SandikSpace.lg),
      ..._istatistikler(pnl.currentUnitTRY),
      // AI yorumu (0151): istatistiklerin hemen altında, katmana gömülmez —
      // yasin'in istediği "seçili dönemin yorumu" dönem seçicisiyle aynı
      // görünür alanda durmalı.
      _aiYorumu(isOwnAsset: isOwnAsset, pState: pState),

      // ── 3. Analiz ── (başlık yalnız en az bir kart varsa)
      if (analiz.isNotEmpty) ...[
        const SizedBox(height: SandikSpace.lg),
        SandikSectionHeader(title: l.s4AnalysisUpper),
        for (final k in analiz) ...[
          const SizedBox(height: SandikSpace.sm),
          _AnalizKatmani(
            // Anahtar başlıktan: varlığa göre satır sayısı değişince (ör.
            // not geç gelir) açık/kapalı durum yanlış satıra kaymasın.
            key: ValueKey(k.baslik),
            baslik: k.baslik,
            acikBaslar: ileri,
            child: k.kart,
          ),
        ],
      ],

      // Masraflar (bayrak `varlik_masraflari`) kendi başlığıyla gelir;
      // Analiz'den sonra, belgelerden önce — eski yığında da sözleşme ve
      // temettünün yanındaydı. Eurobond kartıyla aynı nedenle eksikti.
      if (isOwnAsset &&
          pState != null &&
          RemoteConfigService.instance.varlikMasraflari)
        _masrafKarti(pState),

      // ── 4. Geçmiş ve belgeler ──
      // Kartların üçü de kendini gizleyebilir ve ikisi (temettü, KAP)
      // veriyi kendi içinde ASENKRON çeker; "çizilecek mi" önceden
      // bilinemez. Başlığı çizilen yüksekliğe bağlamak (`_BosIseGizle`)
      // koşulları burada kopyalamaktan dürüst: kart kuralı değişirse başlık
      // kendiliğinden uyar.
      _BosIseGizle(
        baslik: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: SandikSpace.lg),
            SandikSectionHeader(title: l.s4HistoryDocsUpper),
          ],
        ),
        govde: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isOwnAsset)
              _sozlesmeKarti(dis: const EdgeInsets.only(top: SandikSpace.sm)),
            if (isOwnAsset && pState != null) _temettuKarti(pState),
            _kapBaglantisi(dis: const EdgeInsets.only(top: SandikSpace.sm)),
          ],
        ),
      ),

      // Yasal ibare sayfanın EN ALTINDA, sinyal paneli katlı olsa da:
      // AL/SAT gösteren yüzey (kapalı satır da onun girişidir) ibareyi
      // taşır. Sayfadaki tek ibare budur (#20). Kısa biçim (2026-11-10):
      // aynı tam metin beş yerde kutuydu; Performans gibi tek satır +
      // "Ayrıntı", tam kutu yalnız sinyal ayarında.
      if (_sinyalYuzeyleri) ...[
        const SizedBox(height: SandikSpace.lg),
        const DisclaimerWidget(kisa: true),
      ],
    ];
  }

  /// Pozisyon kartının ek satırları (enflasyon → kur ayrışması → başa baş)
  /// — İKİ düzenin ortak girdisi (Ar-Ge 2026-11-15 #1, #2).
  ///
  /// Neden burada: "Fiyattan · Kurdan" ve enflasyon satırı yalnız katmanlı
  /// kartta (bayrak `varlik_detay_katmanli`, varsayılan kapalı) kuruluyordu;
  /// bayrak açılmadıkça Premium satın alan döviz pozisyonu sahibi satırı
  /// varlık sayfasında hiç görmüyordu. Hesap ve kapılar tek yerde, iki
  /// düzen aynı widget'ı alır; biri değişip öteki kalmaz.
  Widget _pozisyonEkSatirlari({
    required BazPara baz,
    required _PnlOzeti pnl,
    required bool isOwnAsset,
    required PortfolioState? pState,
  }) {
    final maliyetBilinir = alarmMaliyeti(_canli.lots) != null;
    final temettu = totalDividendTRY(_canli.lots);
    // Kur ayrışmasının ortak kapısı: bugünkü kur (portföyün `toTRY`'siyle
    // aynı) ve bilinen maliyet. `null` → ne ayrışma ne "alış kurunu ekle".
    final kurKapisi = pState == null || !maliyetBilinir
        ? null
        : pozisyonKuru(_canli.asset.currency,
            usdTry: pState.usdTry,
            eurTry: pState.eurTry,
            gbpTry: pState.gbpTry);
    return PozisyonEkSatirlari(
      baz: baz,
      // Yalnız kendi varlığında: soru "benim param enflasyonu yendi mi?".
      enflasyon: isOwnAsset ? _enflasyonIsiAl() : null,
      // Kur ayrışması (Ar-Ge 2026-11-07 #1): kartın yazdığı TL kârıyla
      // AYNI görünüm varlığı ve AYNI kur (`_pnlOzeti` → `pState.toTRY`);
      // iki etkinin toplamı o kâra eşit. Hesaplanamıyorsa satır yok;
      // maliyeti bilinmeyen lotta da ("—" yazan ortalama maliyetle aynı
      // kural, `alarmMaliyeti`) fiyat etkisi uydurma olurdu.
      kurAyrismasi: kurKapisi == null
          ? null
          : kurAyrismasi(_canli.asset, guncelKur: kurKapisi),
      // Ayrışma yalnız alış kuru eksik olduğu için çıkmıyorsa (2026-11-13)
      // satır sessizce kaybolmaz; Premium'a nedenini söyleyen tek satır.
      // Aynı kapı (`kurKapisi`): satırın zaten çıkmayacağı yerde söylenmez.
      kurAlisKuruEksik: kurKapisi != null &&
          kurAyrismasiAlisKuruEksik(_canli.asset, guncelKur: kurKapisi),
      // Başa baş (#2): Portföy paneliyle AYNI hesap (2026-12-08): temettü
      // maliyetten düşer (`totalDividendTRY`, tek kaynak). Eskiden bu kart
      // temettüsüz hesaplıyordu; temettü almış zarardaki hissede iki yüzey
      // iki farklı yüzde söylüyordu. Kart "kârdasın" derken satır
      // "yükselmeli" diyemez kuralı sürer: temettü oranı yalnız küçültür,
      // kart kârdayken iki hesap da `null`; temettü zararı karşılıyorsa
      // satır çizilmez. Mevduatta (birim yok) ve maliyeti bilinmeyen
      // kayıtta yok; ortağın varlığında da yok (kendi pozisyonu değil).
      basaBasTemettuDahil: temettu >= 0.005,
      basaBasOrani: !isOwnAsset ||
              !maliyetBilinir ||
              widget.asset.type == AssetType.mevduat
          ? null
          : basaBasIcinGerekenYukselis(pnl.totalCostTRY, pnl.currentValueTRY,
              temettu: temettu),
    );
  }

  /// "Aldığından beri enflasyona göre" hesabı — lot defteri değişmedikçe
  /// AYNI iş döner; `build()` her kurulumda yeniden hesap başlatmaz.
  /// Parmak izi `RealReturnService._hafizaAnahtari` ile aynı alanlar (fiyat
  /// girmez: pencere geçmişte biter, canlı fiyat sonucu değiştirmez).
  Future<RealReturn?> _enflasyonIsiAl() {
    final lotlar = _seriDefteri;
    final anahtar = ([
      for (final a in lotlar)
        '${a.id}:${a.kind.name}:${a.quantity}:'
            '${a.addedDate.millisecondsSinceEpoch}'
    ]..sort())
        .join(',');
    if (anahtar != _enflasyonAnahtari || _enflasyonIsi == null) {
      _enflasyonAnahtari = anahtar;
      _enflasyonIsi = RealReturnService.aldigindanBeri(lotlar)
          .catchError((Object e, StackTrace st) {
        CrashReporter.report(e, st, reason: 'varlik_enflasyon_satiri');
        return null;
      });
    }
    return _enflasyonIsi!;
  }

  /// Bu varlıkta GERÇEKTEN çizilecek analiz kartları, eski sırayla.
  ///
  /// Kapalı satır "burada bir kart var" der; açınca boş çıkması yalan olur.
  /// Bu yüzden her kartın çizilmeme koşulu burada aynen sorulur (aynı
  /// sağlayıcılar, aynı sırada). Kartlar kendi `build`'lerinde aynı koşulu
  /// yine uygular — buradaki yalnızca satırın var olup olmadığını seçer.
  /// Bir kartın koşulu değişirse burası da değişmeli (kart dosyasındaki
  /// `SizedBox.shrink` dönüşleri).
  ///
  /// İzlemek (watch) maliyet eklemez: eski düzende kartlar aynı
  /// sağlayıcıları zaten ekran açılır açılmaz izliyordu.
  List<({String baslik, Widget kart})> _analizKatmanlari() {
    final l = context.l10n;
    final tur = widget.asset.type;
    final ticker = widget.asset.ticker;
    const dis = EdgeInsets.only(top: SandikSpace.sm);
    final radar = ref.watch(balinaRadariAcikProvider);
    final fonKodu = fonKoduOf(tur: tur, ticker: ticker);

    bool fonKarnesiVar() =>
        ref.watch(fonKarnesiAcikProvider) &&
        fonKodu != null &&
        ref.watch(fonKarnesiProvider(fonKodu)).valueOrNull != null;
    bool paraAkisiVar() =>
        radar &&
        fonKodu != null &&
        ref.watch(fonAkisiProvider(fonKodu)).valueOrNull != null;
    bool hacimVar() {
      final s = bistSembolu(tur: tur, ticker: ticker);
      return radar &&
          s != null &&
          ref.watch(hisseHacmiProvider(s)).valueOrNull != null;
    }

    bool kriptoVar() {
      final k = kriptoTickeri(tur: tur, ticker: ticker);
      if (!radar || k == null) return false;
      final ozet = ref.watch(kriptoBaskiProvider(k)).valueOrNull;
      return ozet != null && kriptoOkunusu(ozet) != null;
    }

    bool notVar() {
      final a = notAnahtari(tur: tur, ticker: ticker);
      return radar &&
          a != null &&
          ref.watch(varlikNotOzetiProvider(a)).valueOrNull != null;
    }

    return [
      // Sinyal kartı ve gösterge paneli TEK satır: kart panelin özetidir,
      // dokununca panele kaydırır (`_sinyalPaneline`) — ikisi ayrı katlansa
      // kart kapalı bir panele işaret ederdi. Seviye kapısı eskisi gibi.
      if (_sinyalYuzeyleri)
        (
          baslik: l.s4RowSignals,
          kart: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: SandikSpace.sm),
              AssetSignalCard(asset: widget.asset, onTap: _sinyalPaneline),
              TechnicalSignalPanel.forAsset(widget.asset,
                  key: _sinyalPaneliKey,
                  alarmAdayi: _alarmSembolu == null
                      ? null
                      : _alarmAdayi(
                          kendi: widget.asset.userId ==
                              ref.read(authProvider).valueOrNull?.id)),
            ],
          ),
        ),
      if (fonKarnesiVar())
        (baslik: l.s4RowFundReport, kart: _fonKarnesi(dis: dis)),
      // Fon X-Ray: koşul kartın kendisinden (`FonDagilimiKarti.cizilir`) —
      // kilitliyken de satır var (satış anı), Premium görünmüyorsa yok.
      if (FonDagilimiKarti.cizilir(ref, tur, ticker))
        (baslik: l.xrSatirFonunIci, kart: _fonDagilimi(dis: dis)),
      if (paraAkisiVar()) (baslik: l.s4RowFlow, kart: _paraAkisi(dis: dis)),
      if (hacimVar()) (baslik: l.s4RowVolume, kart: _hacimRadari(dis: dis)),
      if (kriptoVar()) (baslik: l.s4RowCrypto, kart: _kriptoBaski(dis: dis)),
      if (notVar()) (baslik: l.s4RowNote, kart: _analizNotu(dis: dis)),
    ];
  }
}

/// Pozisyonun özet kartı: bugünkü değer, ortalama maliyet (mevduatta
/// toplam kâr/zarar), miktar — ve
/// "Ayrıntı" ile açılan eski yedi satır.
///
/// Dönem kâr/zararı yalnız ayrıntıda: seçili dönemin yüzdesi fiyatın
/// altında zaten yazıyor; ilk bakışta ikinci kez görünmesin (madde 7'nin
/// "aynı sayı iki yerde" kararı). Sayılar `_pnlOzeti`'nden — hesap yok.
class _KatmanliPozisyonKarti extends StatefulWidget {
  const _KatmanliPozisyonKarti({
    required this.baz,
    required this.pnl,
    required this.miktarMetni,
    required this.ayrinti,
    required this.ekSatirlar,
    this.ortalamaMaliyetMetni,
  });

  /// Enflasyon → kur ayrışması → başa baş ([PozisyonEkSatirlari]); eski
  /// kartla aynı widget (`_pozisyonEkSatirlari`).
  final Widget ekSatirlar;

  /// Orta sütun (Ar-Ge 1 Kas 08:45 #3, yasin "yap"): "Toplam kâr/zarar"
  /// fiyatın altındaki "Pozisyonun" satırını tekrarlıyordu; yerine ortalama
  /// maliyet. `null` → eski sütun (mevduat: birim değer anlamsız).
  final String? ortalamaMaliyetMetni;

  final BazPara baz;
  final _PnlOzeti pnl;

  /// `null` → miktar sütunu yok (mevduat).
  final String? miktarMetni;
  final Widget ayrinti;

  @override
  State<_KatmanliPozisyonKarti> createState() => _KatmanliPozisyonKartiState();
}

class _KatmanliPozisyonKartiState extends State<_KatmanliPozisyonKarti> {
  bool _acik = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.c;
    final tutar = widget.baz.formatter(digits: 0);
    final pnl = widget.pnl;
    final k = kazancSatiri(
        tutar: pnl.totalPnlTRY, yuzde: pnl.pnlPct, tutarMetni: tutar.format);
    final kRenk = switch (k?.yon) {
      1 => c.gain,
      -1 => c.loss,
      _ => c.text36,
    };

    Widget sayi(String etiket, String deger, {Color? renk}) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(etiket,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.t.labelSmall?.copyWith(color: c.text58)),
              const SizedBox(height: SandikSpace.xs),
              // Rakam kırpılmaz, küçülür (`_PozisyonSatiri` ile aynı kural).
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(deger,
                    maxLines: 1,
                    style: context.t.numSmall.copyWith(
                        color: renk ?? c.text90, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );

    return SandikCard(
      padding: const EdgeInsets.fromLTRB(
          SandikSpace.md, SandikSpace.smd, SandikSpace.md, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sayi(l.posCurrentValue, tutar.format(pnl.currentValueTRY)),
              const SizedBox(width: SandikSpace.smd),
              if (widget.ortalamaMaliyetMetni case final m?)
                sayi(l.posAvgCost, m)
              else
                sayi(l.posTotalPnl, k?.metin ?? l.noChange, renk: kRenk),
              if (widget.miktarMetni case final m?) ...[
                const SizedBox(width: SandikSpace.smd),
                sayi(l.posQuantity, m),
              ],
            ],
          ),
          // Ek satırlar (enflasyon → kur ayrışması → başa baş): üç sayının
          // altında, yeni kart/başlık yok (yasin 2026-10-22, seçenek A).
          widget.ekSatirlar,
          _AcKapaSatiri(
            baslik: l.s4Details,
            acik: _acik,
            ikincil: true,
            onTap: () => setState(() => _acik = !_acik),
          ),
          SandikAcilir(
            acik: _acik,
            child: Padding(
              padding: const EdgeInsets.only(bottom: SandikSpace.xs),
              child: widget.ayrinti,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pozisyon kartının ek satırları: enflasyon → "Fiyattan · Kurdan" (ya da
/// alış kuru eksik cümlesi) → başa baş. İki düzenin ortak parçası
/// (Ar-Ge 2026-11-15 #1): eski kart (`_PozisyonKarti.ekSatirlar`) ve
/// katmanlı kart aynı widget'ı aynı girdilerle kurar
/// (`_pozisyonEkSatirlari`); bayrak hangi düzeni seçerse seçsin Premium
/// satırları aynı.
///
/// Widget hesap YAPMAZ: sayılar modelde (`kurAyrismasi`,
/// `basaBasIcinGerekenYukselis`, `RealReturnService`). Görünürlük her
/// satırın kendi deseninde (`premiumOzellikleriGorunur` → yok,
/// `premiumKilitli` → [KilitSatiri], aksi açık). Hiçbir satır yoksa
/// yükseklik sıfır — kart değişmez.
class PozisyonEkSatirlari extends ConsumerWidget {
  const PozisyonEkSatirlari({
    super.key,
    required this.baz,
    this.enflasyon,
    this.kurAyrismasi,
    this.kurAlisKuruEksik = false,
    this.basaBasOrani,
    this.basaBasTemettuDahil = false,
  });

  final BazPara baz;

  /// "Aldığından beri enflasyona göre" — `null` iş yok (ortağın varlığı);
  /// iş `null` dönerse satır hiç açılmaz (uydurma yok).
  final Future<RealReturn?>? enflasyon;

  /// Döviz cinsi pozisyonda "Fiyattan · Kurdan" (Premium); `null` → satır
  /// yok (TL varlık ya da kur/alış kuru bilinmiyor, bkz. [kurAyrismasi]).
  final KurAyrismasi? kurAyrismasi;

  /// Ayrışma yalnız alış kuru kayıtlı olmadığı için yok (bkz.
  /// [kurAyrismasiAlisKuruEksik]); Premium'a nedenini söyleyen satır.
  final bool kurAlisKuruEksik;

  /// Başa baş için gereken yükseliş (%); `null` → pozisyon zararda değil
  /// ya da sayı yok → satır (kilit dahil) hiç yok.
  final double? basaBasOrani;

  /// Oran temettü düşülerek hesaplandı → etiket "(temettü dahil)".
  final bool basaBasTemettuDahil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basaBas = basaBasSatiriCizilir(ref, basaBasOrani);
    // İkisi birden kilitliyse tek kilit (Ar-Ge 2026-11-23 #3): ücretsiz
    // kullanıcı zarardaki döviz pozisyonunda aynı paywall kartına (X-Ray)
    // giden iki amber satırı art arda görüyordu. Aynı çağrı sayfada bir
    // kez (Zirve #5, 2026-11-22 ile aynı ilke). Kaynak `varlik_basa_bas`:
    // birleşik satır grubun sonundaki satırın yerini alır, analitikte o
    // yüzey okunur. Tek kilitliyse, açıkken ve elde tutma satırında
    // değişen yok. `basaBas` zaten `premiumOzellikleriGorunur` içerir.
    final tekKilit = kurAyrismasi != null &&
        basaBas &&
        ref.watch(premiumKilitliProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hesap bitince açılır (`SandikAcilir`: hareketi azalt'ta anında);
        // sonuç yoksa hiç.
        if (enflasyon case final isi?)
          FutureBuilder<RealReturn?>(
            future: isi,
            builder: (context, s) => SandikAcilir(
              acik: s.data != null,
              child: s.data == null
                  ? const SizedBox.shrink()
                  : _EnflasyonSatiri(sonuc: s.data!),
            ),
          ),
        if (tekKilit)
          Padding(
            padding: const EdgeInsets.only(top: SandikSpace.sm),
            child: KilitSatiri(
              metin: context.l10n.kurVeBasaBasKilitli,
              kaynak: 'varlik_basa_bas',
              ozellik: 'basa_bas',
              kilitEtiketi: context.l10n.goalDateLockedLabel,
            ),
          )
        // Enflasyonun hemen altı: ikisi de "kâr gerçekte nereden" sorusu.
        else if (kurAyrismasi case final ka?)
          KurAyrismasiSatiri(ayrisma: ka, baz: baz)
        else if (kurAlisKuruEksik)
          const KurAyrismasiEksikSatiri(),
        // Grubun sonu (#2): aynı "param gerçekte ne durumda" sorusunun
        // zarardaki hâli. Kilit kaynağı ayrı (`varlik_basa_bas`), paywall
        // kartı aynı (X-Ray). Ekran okuyucu cümlesi satırın kendisinde
        // (`basaBasCumle`).
        if (basaBas && !tekKilit)
          Padding(
            padding: const EdgeInsets.only(top: SandikSpace.sm),
            child: BasaBasSatiri(
              oran: basaBasOrani!,
              kaynak: 'varlik_basa_bas',
              temettuDahil: basaBasTemettuDahil,
              satirIci: true,
            ),
          ),
      ],
    );
  }
}

/// "Enflasyonun X puan önünde · Eylül TÜFE'sine kadar".
///
/// Anlam kelimede ("önünde/gerisinde") ve ok ikonunun yönünde; renk tek
/// başına bir şey söylemez (HIG renk körlüğü). Puan = nominal − TÜFE,
/// portföy kartları ve paylaşım kartıyla aynı dil (`aheadOfInflationPts`).
/// Dokunulmaz; ekran okuyucu tek cümle okur.
class _EnflasyonSatiri extends StatelessWidget {
  const _EnflasyonSatiri({required this.sonuc});

  final RealReturn sonuc;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.c;
    final puan = sonuc.puan;
    final onde = puan >= 0;
    final dil = Localizations.localeOf(context).toLanguageTag();
    final ay = DateFormat('MMMM', dil).format(sonuc.pencere.sonAy);
    final hukum = onde
        ? l.aheadOfInflationPts(fmtNum(puan, digits: 1))
        : l.behindInflationPts(fmtNum(puan.abs(), digits: 1));
    final metin = '$hukum · ${l.adInflationThrough(ay)}';
    return Padding(
      padding: const EdgeInsets.only(top: SandikSpace.sm),
      child: Semantics(
        container: true,
        label: metin,
        excludeSemantics: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              onde ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              size: 16,
              color: onde ? c.gain : c.loss,
            ),
            const SizedBox(width: SandikSpace.xs),
            Expanded(
              child: Text(
                metin,
                style: context.t.labelSmall?.copyWith(color: c.text58),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Analiz bölümünün bir satırı: kapalıyken tek satır (başlık + ok),
/// dokununca yerinde eski kartı açar. Hareket ortak [SandikAcilir] —
/// "Hareketi azalt"ta anında.
class _AnalizKatmani extends StatefulWidget {
  const _AnalizKatmani({
    super.key,
    required this.baslik,
    required this.acikBaslar,
    required this.child,
  });

  final String baslik;
  final bool acikBaslar;
  final Widget child;

  @override
  State<_AnalizKatmani> createState() => _AnalizKatmaniState();
}

class _AnalizKatmaniState extends State<_AnalizKatmani> {
  late bool _acik = widget.acikBaslar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SandikCard(
          padding: const EdgeInsets.symmetric(horizontal: SandikSpace.md),
          child: _AcKapaSatiri(
            baslik: widget.baslik,
            acik: _acik,
            onTap: () => setState(() => _acik = !_acik),
          ),
        ),
        SandikAcilir(acik: _acik, child: widget.child),
      ],
    );
  }
}

/// Başlık + dönen ok; tüm satır dokunulur, en az 44 pt.
class _AcKapaSatiri extends StatelessWidget {
  const _AcKapaSatiri({
    required this.baslik,
    required this.acik,
    required this.onTap,
    this.ikincil = false,
  });

  final String baslik;
  final bool acik;
  final VoidCallback onTap;

  /// Kart içindeki "Ayrıntı" bağlantısı: daha silik, küçük yazı.
  final bool ikincil;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final renk = ikincil ? c.text58 : c.text90;
    return Semantics(
      button: true,
      expanded: acik,
      child: SandikTappable(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SandikTouch.min),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  baslik,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (ikincil ? context.t.labelLarge : context.t.titleSmall)
                      ?.copyWith(color: renk, fontWeight: FontWeight.w600),
                ),
              ),
              SandikAcilirOk(
                acik: acik,
                child: Icon(Icons.expand_more_rounded, size: 20, color: renk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [baslik]'ı yalnız [govde] gerçekten bir şey çizdiğinde gösterir.
///
/// Gövdedeki kartlar veriyi kendi içinde asenkron çekip boşken
/// `SizedBox.shrink` döner; "bu bölümde kart var mı" ancak yerleşimde
/// bilinir. Gövde önce ölçülür, yüksekliği sıfırsa başlık çizilmez ve
/// bölüm sıfır yer kaplar — boş başlık kalmaz, kart gelince başlık
/// kendiliğinden belirir.
class _BosIseGizle extends MultiChildRenderObjectWidget {
  _BosIseGizle({required Widget baslik, required Widget govde})
      : super(children: [baslik, govde]);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBosIseGizle();
}

class _BosIseGizleVerisi extends ContainerBoxParentData<RenderBox> {}

class _RenderBosIseGizle extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BosIseGizleVerisi>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BosIseGizleVerisi> {
  bool _bos = true;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BosIseGizleVerisi) {
      child.parentData = _BosIseGizleVerisi();
    }
  }

  @override
  void performLayout() {
    final baslik = firstChild!;
    final govde = childAfter(baslik)!;
    final en = constraints.maxWidth;
    final c = BoxConstraints.tightFor(width: en);
    govde.layout(c, parentUsesSize: true);
    baslik.layout(c, parentUsesSize: true);
    _bos = govde.size.height <= 0;
    final baslikBoyu = _bos ? 0.0 : baslik.size.height;
    (baslik.parentData! as _BosIseGizleVerisi).offset = Offset.zero;
    (govde.parentData! as _BosIseGizleVerisi).offset = Offset(0, baslikBoyu);
    size = constraints.constrain(Size(en, baslikBoyu + govde.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_bos) return;
    defaultPaint(context, offset);
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    // Gizli başlık ekran okuyucuya da okunmasın.
    if (!_bos) super.visitChildrenForSemantics(visitor);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      !_bos && defaultHitTestChildren(result, position: position);
}
