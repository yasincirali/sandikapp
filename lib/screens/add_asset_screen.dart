import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/abd_hisseleri.dart';
import '../models/asset.dart';
import '../models/asset_type.dart';
import '../models/asset_categories.dart';
import '../models/emtia_katalogu.dart';
import '../models/hizli_hesap.dart';
import '../models/eurobond.dart';
import '../models/ilk_varlik_secimi.dart';
import '../models/secici_arama.dart';
import '../models/altin_kisayollari.dart';
import '../models/kripto_fiyat.dart';
import '../models/varlik_kimligi.dart';
import '../models/position.dart' show positionKey;
import '../providers/preferences_provider.dart' show balanceHiddenProvider;
import '../widgets/quick_adjust_dialog.dart' show yeniOrtalamaMaliyet;
import '../providers/add_asset_form_provider.dart';
import '../providers/bekleyen_fon_alimi_provider.dart';
import '../providers/bulk_cart_provider.dart';
import '../providers/eurobond_provider.dart';
import '../providers/kripto_provider.dart';
import '../providers/portfolio_provider.dart';
import '../providers/portfoy_provider.dart';
import '../providers/tekrar_al_provider.dart';
import '../widgets/portfoy_secici.dart';
import '../services/bist_hisse_katalogu.dart';
import '../services/fiyat_kaynagi.dart' show kuyumcuFarkiYuzde;
import '../services/tefas_service.dart';
import '../theme/sandik.dart';
import '../widgets/sandik_app_bar.dart';
import '../widgets/sandik_acilir.dart';
import '../services/ozellik_olcumu.dart';
import '../services/crash_reporter.dart';
import '../utils/friendly_error.dart';
import '../utils/sandik_snack.dart';
import '../utils/tr_format.dart';
import '../widgets/h_scroll_with_fade.dart';
import '../widgets/sandik_segment.dart';
import '../widgets/tarih_cipleri.dart';
import '../widgets/tur_filtre_cipleri.dart' show SandikFiltreCipi;
import 'paywall_screen.dart';
import '../widgets/para_akisi_karti.dart' show KilitSatiri;
import 'bulk_add_asset_screen.dart';
import 'csv_import_screen.dart';
import 'varlik_sayfasi.dart';
import '../widgets/arama_onerileri.dart';
import '../widgets/alarm_kur_sheet.dart' show AlarmAdayi, alarmSembolu;
import '../widgets/custom_loading_indicator.dart';
import '../widgets/sandik_async_button.dart';
import '../widgets/ekran_goruntusu_ekle.dart';
import '../widgets/tour_anchor.dart';
import '../widgets/varlik_guncelle.dart' show VarlikGuncelleUyarisi;
import '../l10n/l10n.dart';
import 'add_asset/bes_formu.dart';
import 'add_asset/mevduat_formu.dart';
import 'add_asset/tur_secici_izgara.dart';
import '../models/tur_secici_duzeni.dart';
import '../widgets/sozlesme_formu_ortak.dart';
import '../services/varlik_eklendi.dart';

part 'add_asset/kimlik_alanlari.dart';
part 'add_asset/tutar_alanlari.dart';
part 'add_asset/secici_alanlari.dart';
part 'add_asset/kayit.dart';
part 'add_asset/secici_sayfalari.dart';

const _addAssetUuid = Uuid();

// Klavye kuralı (kullanıcı, 2026-09-25): "klavye otomatik açılmamalı,
// textbox'a tıklayınca açmalı, dışarı tıklandığında kapatılabilmeli."
// Bu yüzden ekranda ve seçici/hızlı giriş sayfalarında `autofocus` yok;
// her alan `onTapOutside` ile odağı bırakır (Flutter'ın varsayılanı
// dokunmatikte dışarı dokunuşu yok sayar, yalnızca fareyle kapatır).
// Alt sayfa açılmadan önce de odak bırakılır: kapanan sayfa odağı önceki
// alana geri verdiğinde klavye kendiliğinden yeniden açılmasın.
void _klavyeyiKapat([PointerDownEvent? _]) =>
    FocusManager.instance.primaryFocus?.unfocus();

// Döviz sabitleri, hızlı giriş modeli ve durum makinesi
// `providers/add_asset_form_provider.dart`'ta (Faz 3.10).

// ─── Decimal formatter ────────────────────────────────────────────────────────

class _DecimalFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue old, TextEditingValue next) {
    // Allow digits, comma, dot. Only one decimal separator.
    final filtered = next.text.replaceAll(RegExp(r'[^\d.,]'), '');
    if (filtered == next.text) return next;
    return next.copyWith(
      text: filtered,
      selection: TextSelection.collapsed(offset: filtered.length),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────────────────────────────────────

class AddAssetScreen extends ConsumerStatefulWidget {
  final Asset? editingAsset;

  /// Sepete ekleme modu: kaydetmek yerine bulkCartProvider'a push edilir.
  final bool cartMode;

  /// Sepetten düzenleme: mevcut sepet öğesinin değerlerini prefill için.
  final BulkCartItem? cartInitial;

  /// Karşılaştırma ekranından gelen ön seçim — henüz sahip OLUNMAYAN bir
  /// varlık için tür/ticker/ad hazır gelir, kullanıcı yalnızca miktar,
  /// fiyat ve tarih girer.
  ///
  /// [editingAsset] ve [cartInitial]'dan farkı: onlar var olan bir kaydı
  /// düzenler, bu ise YENİ kayıt için yalnızca kimlik alanlarını doldurur.
  final String? prefillTicker;
  final String? prefillName;
  final AssetType? prefillType;

  /// Halka arz katılım kaydından (F6) gelen alış fiyatı ve tarihi. İkisi de
  /// İSTEĞE BAĞLI: `null` iken form eskisi gibi açılır (fiyat boş, tarih
  /// bugün). Doluyken fiyat alanı yazılı gelir; kullanıcı fiyatı kendisi
  /// girmiş sayıldığından önizleme ağa çıkmaz — işlem görmeye henüz
  /// başlamamış hissenin kotasyonu zaten yoktur. Düzenleme/sepet değerleri
  /// her zaman kazanır.
  final double? prefillPrice;
  final DateTime? prefillDate;

  /// Boş ana ekrandaki "Ne biriktiriyorsun?" seçimi (2026-10-04, ilk
  /// varlık kolaylığı). Tür her zaman, gram altın / dolar / euro'da varlık
  /// da seçili açılır; kullanıcıya yalnız miktar kalır. Düzenleme ve sepet
  /// değerleri yine kazanır (prefill kuralı).
  final IlkVarlikSecimi? hizliSecim;

  /// Genel aramadaki "5 çeyrek ≈ ₺X" satırı (2026-10-24): [hizliSecim] gibi
  /// tür + varlık seçili açılır, ayrıca MİKTAR da yazılı gelir. Ayrı bir
  /// parametre, çünkü vitrin yalnız dört varlık bilir; arama her altın
  /// türünü ve GBP'yi tanır. Seçim aynı geçişlerle uygulanır
  /// ([_hizliSecimiUygula]); düzenleme ve sepet değerleri yine kazanır.
  final HizliHesap? hizliHesap;

  /// "Varlığı güncelle" kipi (`varlik_guncelle.dart`, bayrak `goz_alici`):
  /// [editingAsset] pozisyonun görünümüdür (net miktar, ağırlıklı maliyet,
  /// ilk alış tarihi), bunlar ise yerine geçilecek lotlar. Kayıt bir
  /// DÜZENLEME değildir: onaydan sonra lotlar Sil gibi gider, form tek alım
  /// olarak eklenir (`PortfolioNotifier.pozisyonuYenidenKur`). `null` iken
  /// form birebir eskisi.
  final List<Asset>? yerineGecenLotlar;

  /// Formun hangi yüzeyden açıldığı — yalnız ölçüm (`asset_added.yol`,
  /// bkz. `AnalyticsService.eklemeYollari`). `null` → `form`. Davranışı
  /// değiştirmez.
  final String? ekleYolu;

  const AddAssetScreen({
    super.key,
    this.editingAsset,
    this.yerineGecenLotlar,
    this.cartMode = false,
    this.cartInitial,
    this.prefillTicker,
    this.prefillName,
    this.prefillType,
    this.prefillPrice,
    this.prefillDate,
    this.hizliSecim,
    this.hizliHesap,
    this.ekleYolu,
  });

  @override
  ConsumerState<AddAssetScreen> createState() => _AddAssetScreenState();
}

class _AddAssetScreenState extends ConsumerState<AddAssetScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _ticker;
  late final TextEditingController _quantity;
  late final TextEditingController _price;
  late final TextEditingController _notes;
  late final TextEditingController _commission;

  /// "Tutar (₺)" kipinin alanı (2026-10-24). Kayda girmez: adet bundan
  /// hesaplanır ([_etkinAdet]), kayıt yine adet + fiyattır.
  final _tutar = TextEditingController();

  // Durum makinesi `addAssetFormProvider`'da (Faz 3.10). Aşağıdaki getter'lar
  // eski alan adlarını korur ki 2000 satırlık widget ağacı dokunulmadan
  // okumaya devam etsin; YAZMA yalnızca `_n` (notifier) üzerinden yapılır.
  late final AddAssetFormArgs _args = AddAssetFormArgs(
    editingAsset: widget.editingAsset,
    cartInitial: widget.cartInitial,
    prefillTicker: widget.prefillTicker,
    prefillType: widget.prefillType ??
        widget.hizliSecim?.tur ??
        widget.hizliHesap?.tur,
    prefillDate: widget.prefillDate,
    // Boş fiyatlı altın/döviz maliyeti satıştan yalnız YENİ kayıtta
    // (güncelleme kipi de `editingAsset` taşır, dışarıda kalır).
    satisMaliyeti: widget.editingAsset == null && !widget.cartMode,
  );
  AddAssetFormState get _s => ref.read(addAssetFormProvider(_args));
  AddAssetFormNotifier get _n =>
      ref.read(addAssetFormProvider(_args).notifier);

  AssetType get _type => _s.type;
  String? get _subCategory => _s.subCategory;
  String get _unitType => _s.unitType;
  String get _currency => _s.currency;
  DateTime get _addedDate => _s.addedDate;
  bool get _saving => _s.saving;
  double? get _previewPrice => _s.previewPrice;
  bool get _previewLoading => _s.previewLoading;
  bool get _previewIsHistorical => _s.previewIsHistorical;
  String? get _bist100SelectedTicker => _s.bist100Ticker;
  TefasFund? get _selectedFund => _s.selectedFund;
  bool get _notesExpanded => _s.notesExpanded;

  static const _currencies = ['TRY', 'USD', 'EUR', 'GBP'];
  bool get _isEditing => widget.editingAsset != null;

  /// Güncelleme kipi — düzenleme gibi görünür (dolu form, portföy seçici
  /// yok), ama kayıt sil + ekle'dir.
  bool get _yenidenKur => widget.yerineGecenLotlar != null;

  /// Güncelleme onayı açık mı (görünüm durumu değil; `setState` gerekmez).
  bool _onaySoruluyor = false;

  /// Kaydet düğmesinin ✓ anı (Ar-Ge 11 Kas 19:04 #3).
  final _basari = SandikBasariSinyali();

  /// Kayıt başarıyla bitti: düğme önce ✓ gösterir (başarı titreşimi,
  /// `SandikMotion.modal` kadar), ekleme ise duyurulur (Portföy "Tümü"de
  /// açılır, yeni satır parlar — `VarlikEklendi`), sonra form [sonuc] ile
  /// kapanır. Düzenleme ve sepet modu yeni varlık eklemez, duyurmaz.
  /// ✓ evresinde `saving` bayrağı açık kalır: form salt okunur, düğme kilitli.
  Future<void> _kayitBitti(Object sonuc) async {
    await _basari.goster();
    if (!mounted) return;
    if (!_isEditing && !widget.cartMode) {
      VarlikEklendi.duyur(
          pozisyonAnahtari:
              ref.read(portfolioProvider.notifier).sonEklenenPozisyon);
    }
    // Kendi rotası: satın alma sonrası seçilen hedef üstte açıksa onu
    // kapatmasın (`kendiRotasiniKapat`, UI/UX turu 20 #2).
    kendiRotasiniKapat(context, sonuc);
  }

  // Sözleşmeli türler (mevduat, BES) kendi formlarıyla girilir; bkz.
  // `add_asset/sozlesme_formu_ortak.dart`. Genel formun durumu onlara hiç
  // dokunmaz — tür çipi yalnızca gövdeyi değiştirir.
  final _mevduatFormu = GlobalKey<MevduatFormuState>();
  final _besFormu = GlobalKey<BesFormuState>();

  /// Bu ekranda sözleşme formu mu açık (yeni kayıt, sepet değil)?
  bool get _sozlesmeFormuAcik =>
      _type.sozlesmeli && !_isEditing && !widget.cartMode;

  /// Kayıt bayrağı genel formunkiyle aynı (`addAssetFormProvider.saving`):
  /// ekran durum alanı taşımaz (Faz 3.10 ratchet).
  /// Formda seçilen portföy (0133, `formPortfoyuProvider`); seçilmediyse o
  /// an seçili portföy, o da yoksa Ana (`null`). Bayrak kapalıyken notifier
  /// zaten yok sayar.
  String? get _hedefPortfoy {
    final secim = ref.read(formPortfoyuProvider);
    return secim != null ? secim.id : ref.read(varsayilanYeniPortfoyProvider);
  }

  Future<void> _sozlesmeKaydet() async {
    if (_saving) return;
    final SozlesmeFormu? form = _type == AssetType.mevduat
        ? _mevduatFormu.currentState as SozlesmeFormu?
        : _besFormu.currentState;
    if (form == null) return;
    _n.setSaving(true);
    final tamam = await form.kaydet(portfoyId: _hedefPortfoy);
    if (!mounted) return;
    if (tamam) {
      // Bayrak açık kalır: kapanış animasyonunda buton yeniden basılmasın
      // (genel `_save` ile aynı gerekçe).
      await _kayitBitti(true);
      return;
    }
    _n.setSaving(false);
  }
  bool get _isBist100 => _s.isBist100;
  bool get _isFon => _s.isFon;
  bool get _isDoviz => _s.isDoviz;

  @override
  void initState() {
    super.initState();
    final a = widget.editingAsset;
    final c = widget.cartInitial;

    // Prefill (karşılaştırma ekranından) en SONDA gelir: var olan bir kayıt
    // düzenleniyorsa onun değerleri her zaman kazanır.
    final initName = a?.name ?? c?.name ?? widget.prefillName ?? '';
    final initTicker = a?.ticker ?? c?.ticker ?? widget.prefillTicker ?? '';
    final initQty =
        a?.quantity ?? c?.quantity ?? widget.hizliHesap?.adetOnDolgu ?? 0;
    // Eurobondda kayıtlı fiyat birim değerdir (kirli/100); alan TEMİZ %
    // gösterir. Sözleşme yüklenince `_eurobondYukle` çevirip yazar — o
    // zamana kadar boş (0,9873'ü "temiz fiyat" diye göstermek yanlış olurdu).
    final eurobondKaydi = (a?.type ?? c?.type) == AssetType.eurobond;
    // Alış fiyatı okunamadan kaydedilmiş lotta (0162) kayıtlı değer o günün
    // fiyatıdır, kullanıcının maliyeti değil: alan BOŞ açılır ki "bilgi
    // eksik" akışından gelen kullanıcı tahmini kendi girdisi sanıp onaylamasın.
    final hamFiyat = eurobondKaydi || a?.maliyetBilinmiyor == true
        ? 0.0
        : a?.purchasePrice ?? c?.price ?? widget.prefillPrice ?? 0;
    // Güncellemede gelen fiyat lotların AĞIRLIKLI ortalamasıdır — kaynağın
    // gönderdiği bir sayı değil, uygulamanın hesabı. Uygulama hesabı 4
    // haneye kırpılır (#158 kuralı); 275,66181818 gibi bir ön değer
    // kullanıcıya "bunu ben mi girdim?" dedirtirdi.
    final initPrice = widget.yerineGecenLotlar != null
        ? (hamFiyat * 10000).roundToDouble() / 10000
        : hamFiyat;

    _name = TextEditingController(text: initName);
    _ticker = TextEditingController(text: initTicker);
    _quantity = TextEditingController(text: initQty > 0 ? _fmt(initQty) : '');
    _price = TextEditingController(text: initPrice > 0 ? _fmt(initPrice) : '');
    _notes = TextEditingController(text: a?.notes ?? '');
    _commission = TextEditingController(
        text: (a?.commission ?? 0) > 0 ? _fmt(a!.commission) : '');
    // Form açılışında preview'ı bir kere tetikle. Hızlı seçim AYNI karede ve
    // önce: seçim geçişleri (`selectGold`, `selectDoviz`) sağlayıcıya yazar,
    // `initState` içinde yazmak kurulum sırasında değişiklik hatası verir.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _hizliSecimiUygula();
      _refreshPricePreview();
      _eurobondYukle();
      // Fon listesini arka planda ısıt (Ar-Ge 0200 madde 5, 2026-11-07):
      // günün ilk açılışında 24 saatlik disk önbelleği eskiyse üç fon tipi
      // ağdan çekilirken kullanıcı fon seçicide bekliyordu. Seçici açılınca
      // aynı istek paylaşılır (`fetchAllFunds` uçuştaki isteği birleştirir).
      // Hata çökme değil non-fatal kayıt: servis yedeğe düşer, seçici
      // açılınca yeniden dener.
      CrashReporter.arkaPlan(TefasService.instance.fetchAllFunds(),
          reason: 'fon listesi ön yükleme');
      // Vazgeç onayının ölçütü: açılıştaki (hızlı seçim uygulanmış) hâl.
      _ilkMetinler = _kullaniciMetinleri();
      _metinler.addListener(_kirliliginiGuncelle);
    });
  }

  // ── Vazgeç onayı (2026-10-20 incelemesi, HIG §6 "gerçek risk") ───────────
  //
  // Tam ekran modal; yarım girilmiş miktar/komisyon/not kaydırınca ya da
  // geri basınca sessizce kayboluyordu (toplu eklemede koruma vardı, burada
  // yoktu). Fiyat ÖLÇÜT DEĞİL: önizleme onu kendisi doldurur, kullanıcının
  // emeği sayılmaz. Bayrak yalnız temiz↔kirli dönüşünde yeniden kurar;
  // her tuşta ekranı yeniden kurmamak için `PopScope` bir
  // `ValueListenableBuilder` ile sarılır, Scaffold `child` olarak geçer.
  List<String>? _ilkMetinler;
  final _kirli = ValueNotifier<bool>(false);

  List<String> _kullaniciMetinleri() =>
      [
        _quantity.text.trim(),
        _commission.text.trim(),
        _notes.text.trim(),
        _tutar.text.trim(),
      ];

  void _kirliliginiGuncelle() {
    final ilk = _ilkMetinler;
    if (ilk == null) return;
    final simdi = _kullaniciMetinleri();
    var farkli = false;
    for (var i = 0; i < ilk.length; i++) {
      if (ilk[i] != simdi[i]) farkli = true;
    }
    _kirli.value = farkli;
  }

  Future<void> _vazgecmeyiSor() async {
    final l = context.l10n;
    final sil = await showSandikConfirm(
      context: context,
      title: l.addAssetVazgecBaslik,
      message: l.addAssetVazgecMetin,
      confirmLabel: l.addAssetVazgecSil,
      cancelLabel: l.addAssetVazgecKal,
      destructive: true,
    );
    if (sil && mounted) Navigator.of(context).pop();
  }

  /// Düzenlenen / sepetteki eurobond lotunun sözleşmesini katalogdan yükler
  /// ve kayıtlı birim değeri temiz %'ye çevirip fiyat alanına yazar.
  /// Yüklenemezse kimlik uyarısı kaydı durdurur (gerekçe
  /// `AddAssetFormState.kimlikEksigi`); kullanıcı seçiciden yeniden seçer.
  Future<void> _eurobondYukle() async {
    if (_type != AssetType.eurobond) return;
    final isin = eurobondIsin(_ticker.text);
    if (isin == null) return;
    final birim =
        widget.editingAsset?.purchasePrice ?? widget.cartInitial?.price;
    try {
      final r = await ref.read(eurobondProvider(isin).future);
      if (!mounted || r == null || _type != AssetType.eurobond) return;
      _yaz(_n.selectEurobond(r.$1, r.$2,
          priceEmpty: _price.text.isEmpty, duzenlemeBirimDegeri: birim));
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'add_asset.eurobond_yukle');
    }
  }

  /// [AddAssetScreen.hizliSecim]'i formun KENDİ seçim geçişleriyle uygular:
  /// çipe dokunmuş gibi. Ayrı bir ön doldurma yolu yazılmadı; altın birimi
  /// (gram), döviz para birimi (TRY karşılığı) ve elle fiyat bayrağı o
  /// geçişlerin kuralı.
  void _hizliSecimiUygula() {
    final s = widget.hizliSecim;
    final h = widget.hizliHesap;
    if ((s == null && h == null) ||
        _isEditing ||
        widget.cartInitial != null) {
      return;
    }
    if (s?.altinAltTuru ?? h?.altin case final g?) {
      _yaz(_n.selectGold(g));
    } else if (s?.dovizEtiketi ?? h?.doviz case final etiket?) {
      _yaz(_n.selectDoviz(dovizOptFor(etiket)));
    }
    // Ters hızlı hesap ("10.000 tl çeyrek", 2026-10-25): kullanıcı TL
    // tutarını yazdı; form Tutar kipinde o tutarla açılır, adedi formun
    // kendi kuralı (`tutardanAdet`, satış önizlemesi) hesaplar. Arama
    // satırıyla aynı satış fiyatı: ikinci bir adet hesabı yazılmadı.
    if (h != null && h.ters && _tutarKipiVar) {
      _n.setTutarModu(true);
      _tutar.text = fmtInputTr(h.miktar);
    }
  }

  /// "Ekstreden aktar": içe aktarma sepeti doldurur, onay Toplu Ekle'de.
  /// Toplu ekleme bitince bu form da kapanır (uygulama çubuğundaki Toplu
  /// Ekle ile aynı kural: arkada boş formda mahsur kalınmasın).
  Future<void> _ekstredenAktar() async {
    final aktarildi = await pushGuarded<bool>(
      context,
      adaptiveRoute(settings: const RouteSettings(name: 'csv_import'), builder: (_) => const CsvImportScreen()),
    );
    if (aktarildi != true || !mounted) return;
    final eklendi = await pushGuarded<bool>(
      context,
      adaptiveRoute(settings: const RouteSettings(name: 'bulk_add_asset'), builder: (_) => const BulkAddAssetScreen()),
    );
    if (eklendi == true && mounted) kendiRotasiniKapat(context, true);
  }

  /// Sadeleştirme 2 (2026-10-04; bayrak `ilk_varlik_kolay` 2026-10-05'te
  /// kalktı, davranış kalıcı): yeni kayıtta iki hızlı yol
  /// görünür düğme, komisyon + not "Ayrıntı ekle" altında. Düzenleme ve
  /// sepet modunda form eskisi gibi: orada kullanıcı zaten bir kaydın
  /// ayrıntısındadır.
  /// Tur hedefi `topluEkle` TEK yerde kurulur: yeni kayıtta formdaki
  /// "Ekstreden aktar" düğmesinde, düzenleme/sepette uygulama çubuğundaki
  /// Toplu Ekle ikonunda.
  Widget _topluCapa(Widget w) =>
      _kolay ? w : TourAnchor(target: TourTarget.topluEkle, child: w);

  bool get _kolay => !_isEditing && !widget.cartMode;

  @override
  void dispose() {
    _metinler.removeListener(_kirliliginiGuncelle);
    _kirli.dispose();
    for (final c in [
      _name,
      _ticker,
      _quantity,
      _price,
      _notes,
      _commission,
      _tutar,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Bir geçişin döndürdüğü metin alanı yazımlarını controller'lara uygular.
  void _yaz(AlanYazimi y) {
    if (y.name != null) _name.text = y.name!;
    if (y.ticker != null) _ticker.text = y.ticker!;
    if (y.quantity != null) _quantity.text = y.quantity!;
    if (y.price != null) _price.text = y.price!;
  }

  // ── Preview: seçili varlık + tarih için tahmini birim fiyat ──────────────
  String? _resolveTickerForPreview() => _s.resolveTicker(_ticker.text);

  void _schedulePricePreview() => _n.schedulePreview(
        userPrice: _parse(_price.text),
        tickerText: _ticker.text,
      );

  Future<void> _refreshPricePreview() {
    if (!mounted) return Future.value();
    return _n.refreshPreview(
      userPrice: _parse(_price.text),
      tickerText: _ticker.text,
    );
  }

  String _fmt(double v) => AddAssetFormNotifier.fmtInput(v);

  double? _parse(String text) {
    // Türkçede `.` BİNLİK ayracıdır. Eski hâli `replaceAll(',', '.')` idi ve
    // "1.000" girdisini 1.0 olarak okuyordu; kullanıcı 1000 adet yazıp
    // portföyüne 1 adet kaydediyordu.
    final val = parseTrNumber(text);
    if (val == null) return null;
    // Aşırı büyük değerleri engelle (Simetrik UI için limit)
    if (val > 1000000000000) return 999999999999;
    return val;
  }

  // Kripto biriminin adı coin kodudur ("0,05 BTC"), `unitType` değil.
  String get _quantitySuffix => switch (_type) {
        AssetType.kripto => kriptoKodu(_ticker.text) ?? '',
        AssetType.emtia when !_s.emtiaElle =>
          switch (emtiaSecenegi(_ticker.text)) {
            final e? => _emtiaBirimi(e.birim),
            null => _s.quantitySuffix,
          },
        _ => _s.quantitySuffix,
      };
  List<String> get _quantityPresets => _s.quantityPresets;

  // ── Build ──────────────────────────────────────────────────────────────────

  // `ustHarf`, düz `toUpperCase` değil: Dart Türkçe bilmez, "Hisse" →
  // "HISSE", "Kripto para" → "KRIPTO PARA" (noktasız) basıyordu
  // (2026-09-27 emülatör turu). Bkz. l10n.dart.
  /// Ücretsiz varlık kotası satırı (`varlikKotasiProvider`). Yalnız sona
  /// yaklaşınca (son üç hak) ya da dolunca çıkar: her açılışta sayaç
  /// göstermek ücretsiz kullanıcıyı sürekli sınırla karşılardı. Dolunca
  /// satır paywall'u açar; var olan varlığa alım yine serbest (kota yeni
  /// varlığı sayar).
  Widget _kotaSatiri() {
    final kota = ref.watch(varlikKotasiProvider);
    if (kota == null) return const SizedBox.shrink();
    final kalan = kota.sinir - kota.kullanilan;
    if (kalan > 3) return const SizedBox.shrink();
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: SandikSpace.md),
      child: kalan <= 0
          ? KilitSatiri(
              metin: l.varlikKotasiDolu(kota.sinir),
              kaynak: 'asset_limit_form',
            )
          // Son üç hak satırı dokunulur (UI/UX turu 20, 2026-11-26 #6):
          // kullanıcının sınırı en çok düşündüğü an ama yolu yoktu; dolu hâli
          // `KilitSatiri` ile paywall'a gidiyordu. Aynı kaynak
          // (`asset_limit_form`), sağda chevron, ≥44 pt. Baskı yok: satır yine
          // yalnız son üç hakta çıkar. Satın alınca sürdürülecek iş yok
          // (form doldurulmadı), dönüş beklenmez.
          : MergeSemantics(
              child: Semantics(
                button: true,
                label: l.varlikKotasiPremiumuGor,
                child: SandikTappable(
                  onTap: () => PaywallScreen.show(context,
                      source: 'asset_limit_form'),
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(minHeight: SandikTouch.min),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: SandikSpace.md, color: context.c.text58),
                        const SizedBox(width: SandikSpace.sm),
                        Expanded(
                          child: Text(
                            l.varlikKotasiKalan(kalan, kota.sinir),
                            style: context.t.bodySmall
                                ?.copyWith(color: context.c.text58),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: SandikOlcu.ikon, color: context.c.text58),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  /// Formun TEK etiket stili (Ar-Ge 2026-11-12 tasarım bölümü, apple-design
  /// "Craft"): "Varlık türü" küçük gri kalın, "Miktar"/"İşlem tarihi" büyük
  /// beyaz w600 idi; iki hiyerarşi aynı düzeyi anlatıyordu. Hepsi ikincil
  /// etiket: küçük, gri, w600 (ağırlık tavanı 2026-11-05).
  TextStyle? get _etiketStili => context.t.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: context.c.text58,
      );

  Widget _sectionLabel(String text) => Text(text, style: _etiketStili);

  /// Alan etiketi. Tek satır + kısaltma **varsayılan**: bu etiketler dar
  /// kolonlarda (Miktar/Fiyat yan yana) ve büyük metin ayarında taşıyordu.
  /// Çağıran ayrıca `Flexible` ile sarmalı — `overflow` yalnızca kısıt
  /// verilmişse iş görür.
  Widget _fieldLabel(String text) => Text(
        text,
        style: _etiketStili,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );

  /// Metin alanlarının toplu dinleyicisi: vazgeç onayının kirlilik ölçütü
  /// ve alt çubuktaki toplam satırı.
  ///
  /// Dar dinleyici (Ar-Ge 2026-11-12 #4): bu birleşik dinleyici 6bb875b'ye
  /// kadar BÜTÜN gövdeyi (GestureDetector → Form → sütun) saran tek bir
  /// `ListenableBuilder`'daydı; yorum "eskiden tüm ekranı kuruyordu" diyordu
  /// ama sarmalayıcı hâlâ her şeyi sarıyordu. Ölçüm
  /// (`varlik_ekle_yeniden_kurulum_test`): miktar alanındaki tek tuş tür
  /// ızgarasını, kimlik alanını ve portföy seçiciyi birer kez yeniden
  /// kuruyordu. Artık metni okuyan her parça kendi dar dinleyicisinde
  /// ([_metinle]): önayar çipleri, önizleme kartı, tutardan adet satırı,
  /// eurobond faiz satırı, fiyat ipucu, ortalama maliyet satırı, not rozeti
  /// ve alt çubuk toplamı. Ölçüm 1/1/1 → 0/0/0, testte kilitli. Yeni bir
  /// parça metin okuyacaksa onu da [_metinle] ile sar; yoksa yazarken eski
  /// değeri gösterir.
  late final Listenable _metinler =
      Listenable.merge([_quantity, _price, _commission, _notes, _tutar]);

  /// [dinle] değiştikçe yalnız [kur]'un döndürdüğü parçayı yeniden kurar.
  Widget _metinle(Listenable dinle, WidgetBuilder kur) =>
      ListenableBuilder(listenable: dinle, builder: (context, _) => kur(context));

  /// Kimlik alanının bu kurulumdaki önbelleği. Kimlik bir `FormField`; Flutter
  /// `Form`'u herhangi bir alan değişince bütün alanlarını yeniden kurar
  /// (`_FormScope` nesli). Builder aynı widget örneğini döndürünce altındaki
  /// seçici ağacı güncellenmez. Ekran her kurulduğunda sıfırlanır: seçim
  /// değişimi sağlayıcıdan geçer ve ekranı zaten yeniden kurar.
  Widget? _kimlikOnbellek;
  bool? _kimlikOnbellekHata;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Durum değişimi bu ekranı yeniden kurar; getter'lar `ref.read` ile aynı
    // değeri okur.
    ref.watch(addAssetFormProvider(_args));
    _kimlikOnbellek = null;

    final saveLabel = widget.cartMode
        ? (widget.cartInitial != null ? context.l10n.save : 'Sepete Ekle')
        : (_isEditing ? context.l10n.update : context.l10n.add);
    final title = widget.cartMode
        ? (widget.cartInitial != null ? 'Sepette Düzenle' : 'Sepete Ekle')
        : _yenidenKur
            ? context.l10n.varlikGuncelleBaslik
            : (_isEditing ? context.l10n.editAsset : context.l10n.addAssetTitle);

    // Ortalama maliyet satırının tabanı ve gizlilik: sağlayıcı okumaları
    // burada (ekran kurulumu), satırın kendisi metin dinleyicisinde.
    final eldeki = _eldekiPozisyon();
    final gizli = ref.watch(balanceHiddenProvider);

    final ekran = Scaffold(
      backgroundColor: context.c.background,
      appBar: SandikAppBar(
        titleWidget: Text(
          title,
          style: context.t.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w600, color: context.c.text90),
        ),
        actions: [
          if (!_isEditing && !widget.cartMode) ...[
            _topluCapa(
              IconButton(
              tooltip: context.l10n.bulkAdd,
              icon: Icon(Icons.playlist_add_rounded, color: context.c.text58),
              // Toplu ekleme başarıyla bittiğinde `true` döner; o zaman bu
              // ekran da kapanır ve kullanıcı portföye ulaşır. Aksi halde
              // arkada boş kalan bu formda mahsur kalıyordu.
              onPressed: () async {
                final added = await pushGuarded<bool>(
                  context,
                  adaptiveRoute(settings: const RouteSettings(name: 'bulk_add_asset'), builder: (_) => const BulkAddAssetScreen()),
                );
                if (added == true && context.mounted) {
                  kendiRotasiniKapat(context, true);
                }
              },
              ),
            ),
            // Mikrofon 2026-10-31'de kalktı (müşteri raporu 31 Eki 13:15,
            // yasin "yap"): "Yazarak ekle" ile AYNI sayfayı açıyordu, etiketsiz
            // iki simge kullanıcıya iki farklı iş gibi görünüyordu. Hızlı
            // Giriş klavyenin dikte tuşuyla zaten sesli çalışır; tek giriş
            // formun altındaki "Başka yoldan ekle" kartında.
          ],
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _klavyeyiKapat,
        child: Form(
          key: _formKey,
          // Gerekçe `AddAssetFormState.denendi`'de.
          autovalidateMode: _s.denendi
              ? AutovalidateMode.always
              : AutovalidateMode.disabled,
          child: Column(
            children: [
              Expanded(
                // `SingleChildScrollView` + `Column`, tembel `ListView` DEĞİL
                // (2026-09-30). Tembel liste ekran dışına kayan form alanını
                // ATAR; `FormField.didChangeDependencies`'in planladığı kare
                // sonrası geri çağrı atılmış alana dokununca "RestorableStringN
                // was used after being disposed" düşüyordu (tür seçici iki
                // çiple bir satır uzayınca 844pt ekranda doğrulama → yazma
                // akışında ölçüldü; `varlik_kimlik_dogrulama_test`). Form bir
                // düzine blok: hepsini kurulu tutmak ucuz, alan durumu da
                // kaydırmada kaybolmaz.
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context), 4, SandikSpace.screenH(context), 24),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Üç hızlı yol (Yazarak, Ekstre, Ekran görüntüsü) eskiden
                    // burada, ilk ~160 pt'yi kaplıyordu: kullanıcının asıl işi
                    // olan arama ve tür seçimi ondan sonra başlıyordu.
                    // 2026-10-31 (müşteri raporu 31 Eki 13:15, yasin "yap"):
                    // arama başa çıktı, yollar sayfanın sonunda tek kartta
                    // (`_baskaYollarKarti`).
                    if (_yenidenKur) ...[
                      const SizedBox(height: SandikSpace.sm),
                      VarlikGuncelleUyarisi(
                          hareketSayisi: widget.yerineGecenLotlar!.length),
                      const SizedBox(height: SandikSpace.md),
                    ],
                    if (!_isEditing && !_yenidenKur && !widget.cartMode)
                      _kotaSatiri(),
                    _sectionLabel(context.l10n.assetType),
                    const SizedBox(height: SandikSpace.smd),
                    _turIzgarasi(),
                    const SizedBox(height: SandikSpace.lg),

                    // Izgara açıkken form gövdesi yok: önce "ne ekliyorsun"
                    // (gerekçe `AddAssetFormState.turIzgarasiAcik`).
                    if (_s.turIzgarasiAcik)
                      const SizedBox.shrink()
                    else if (_type.sozlesmeli) ...[
                      if (_sozlesmeFormuAcik)
                        _type == AssetType.mevduat
                            ? MevduatFormu(key: _mevduatFormu)
                            : BesFormu(key: _besFormu)
                      else
                        // Düzenleme: sözleşmeli lot genel formdan (miktar ×
                        // fiyat) değiştirilmez; birim değer ve pay adedi
                        // sözleşmeden gelir.
                        SandikCard(
                          child: Text(
                            context.l10n.contractManagedNotice,
                            style: context.t.bodyMedium
                                ?.copyWith(color: context.c.text58),
                          ),
                        ),
                    ] else ...[
                    // ── Kimlik: Bağlama göre TEK giriş alanı ──────────────
                    _sectionLabel(_identityLabel()),
                    const SizedBox(height: SandikSpace.smd),
                    _identitySection(cs),
                    const SizedBox(height: SandikSpace.lg),

                    // ── Adet / Tutar kipi (2026-10-24) ────────────────────
                    if (_tutarKipiVar) ...[
                      _miktarKipiSegmenti(),
                      const SizedBox(height: SandikSpace.smd),
                    ],

                    // ── Miktar + Fiyat yan yana ───────────────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child: _tutarModu
                                ? _tutarBlock(cs)
                                : _quantityBlock(cs)),
                        const SizedBox(width: 12),
                        Expanded(child: _priceBlock(cs)),
                      ],
                    ),
                    _metinle(Listenable.merge([_quantity, _price]),
                        (_) => _eurobondFaizSatiri()),
                    if (_tutarModu)
                      _metinle(Listenable.merge([_tutar, _price]),
                          (_) => _tutardanAdetSatiri())
                    else ...[
                      const SizedBox(height: SandikSpace.smd),
                      _metinle(_quantity, (_) => _quantityPresetsRow(cs)),
                    ],
                    // ── Bu alımla ortalama maliyet (Ar-Ge 2026-11-12 #5) ──
                    _metinle(Listenable.merge([_quantity, _price, _tutar]),
                        (_) => _Beliren(child: _ortalamaSatiri(eldeki, gizli))),
                    // Toplam maliyet 2026-11-12'de alt çubuğa indi
                    // (`_toplamSatiri`, kaydet düğmesinin üstünde).
                    const SizedBox(height: SandikSpace.md),

                    // ── Tahmini birim fiyat preview ──────────────────────
                    _metinle(Listenable.merge([_price, _quantity, _tutar]),
                        (_) => _pricePreviewCard(cs)),

                    // ── İşlem tarihi (chip) ──────────────────────────────
                    _dateChip(cs),
                    const SizedBox(height: 16),

                    // ── Komisyon / masraf ────────────────────────────────
                    // Bayrakta "Ayrıntı ekle" katlanmasının içinde: ilk
                    // varlığı giren kişi komisyonu çoğu zaman bilmez, boş
                    // bırakılan alan 0 sayılır (değişmedi).
                    if (!_kolay) ...[
                      _commissionBlock(cs),
                      const SizedBox(height: 16),
                    ],

                    // ── Notlar (collapsible) ─────────────────────────────
                    _notesCollapsible(cs, komisyonDahil: _kolay),
                    ],
                    // ── Portföy (çoklu portföy, 0133) ─────────────────────
                    // Yeni kayıt (genel form ya da yeni sözleşme) hangi
                    // portföye: varsayılan o an seçili portföy, yoksa Ana.
                    // Düzenlemede yok (portföy değiştirmek bütün pozisyonu
                    // taşımaktır, Portföy'deki "Taşı"). Özellik görünmüyorsa
                    // ya da adlandırılmış portföy yoksa sıfır boy.
                    // Sepet modunda da yok: toplu eklemede portföy sepet
                    // düzeyinde TEK seçimdir (`BulkAddAssetScreen`).
                    if (!_isEditing &&
                        !widget.cartMode &&
                        !_s.turIzgarasiAcik &&
                        (!_type.sozlesmeli || _sozlesmeFormuAcik))
                      PortfoyFormSecici(
                        secili: switch (ref.watch(formPortfoyuProvider)) {
                          final s? => s.id,
                          null => ref.watch(varsayilanYeniPortfoyProvider),
                        },
                        onSec: (v) => ref
                            .read(formPortfoyuProvider.notifier)
                            .state = (id: v),
                        bosluk: const EdgeInsets.only(top: SandikSpace.md),
                      ),
                    if (_kolay) ...[
                      SizedBox(
                          height: _s.turIzgarasiAcik
                              ? SandikSpace.sm
                              : SandikSpace.xl),
                      _baskaYollarKarti(),
                    ],
                  ],
                  ),
                ),
              ),
              // Izgara açıkken "Ekle" de yok: görünmeyen alanların uyarısını
              // gösteremeyen bir kaydet düğmesi kafa karıştırırdı.
              if ((!_type.sozlesmeli || _sozlesmeFormuAcik) &&
                  !_s.turIzgarasiAcik)
                _stickyBottomBar(saveLabel, tlKuru: _tlKuru()),
            ],
          ),
        ),
      ),
    );
    return ValueListenableBuilder<bool>(
      valueListenable: _kirli,
      child: ekran,
      builder: (context, kirli, child) => PopScope(
        // Kayıt sürerken kapanmaz; kirliyken önce sorulur. Başarılı kayıt
        // `Navigator.pop` ile kapatır — PopScope onu engellemez.
        canPop: !kirli && !_saving,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop || _saving) return;
          _vazgecmeyiSor();
        },
        child: child!,
      ),
    );
  }


  // ── Başka yoldan ekle (2026-10-31) ──────────────────────────────────────────
  // Hızlı Giriş, ekstre ve ekran görüntüsü 2026-10-04'ten beri formun EN
  // ÜSTÜNDEYDİ (üç çerçeveli düğme, ~160 pt). Müşteri raporu 31 Eki 13:15
  // (yasin "yap"): kullanıcıların çoğu tek varlığı arayarak ekliyor; üstteki
  // yollar aramayı ekranın ortasına itiyordu. Şimdi arama başta, üç yol
  // sayfanın sonunda TEK gruplu kartta: iOS Ayarlar satırı kalıbı (ikon +
  // ad + ne işe yaradığı + ›). Alt satır her yolun ne istediğini söylüyor;
  // eski düğmelerde yalnız ad vardı ve "Ekstreden aktar" ne alır belli
  // değildi.
  //
  // Tur hedefleri burada: `hizliGiris` "Yazarak ekle" satırında (tur,
  // Varlık Ekle'nin açık olduğunu bu çapanın kurulu olmasından anlar; kart
  // `_kolay` iken hep kuruludur), `topluEkle` "Ekstreden aktar" satırında.
  Widget _baskaYollarKarti() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionLabel(l10n.baskaYoldanEkle),
        const SizedBox(height: SandikSpace.sm),
        SandikCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              TourAnchor(
                target: TourTarget.hizliGiris,
                child: _yolSatiri(
                  ikon: Icons.edit_note_rounded,
                  baslik: l10n.addByTyping,
                  alt: l10n.yazarakEkleAlt,
                  onTap: _showQuickEntrySheet,
                ),
              ),
              _yolAyirici(),
              TourAnchor(
                target: TourTarget.topluEkle,
                child: _yolSatiri(
                  ikon: Icons.content_paste_go_rounded,
                  baslik: l10n.importFromStatement,
                  alt: l10n.ekstredenAktarAlt,
                  onTap: () => CrashReporter.arkaPlan(_ekstredenAktar(),
                      reason: 'Varlık Ekle: ekstreden aktar'),
                ),
              ),
              _yolAyirici(),
              // Ekran görüntüsü okuması sürerken satır kilitlenir ve gösterge
              // döner (`SandikAsyncTap`): okuma saniyeler sürebilir, ikinci
              // dokunuş ikinci seçiciyi açmasın.
              SandikAsyncTap(
                onTap: _ekranGoruntusundenEkle,
                semanticLabel: l10n.importScreenshotAdd,
                child: _yolSatiriIcerik(
                  ikon: Icons.add_photo_alternate_outlined,
                  baslik: l10n.importScreenshotAdd,
                  alt: l10n.ekranGoruntusuAlt,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _yolAyirici() => Divider(
        height: 1,
        thickness: 1,
        indent: SandikSpace.md + 32 + SandikSpace.md,
        color: context.c.hairline,
      );

  Widget _yolSatiri({
    required IconData ikon,
    required String baslik,
    required String alt,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: baslik,
      hint: alt,
      excludeSemantics: true,
      child: SandikTappable(
        // Titreşim önceden elle çağrılıyordu; seçim tepkisi `goz_alici`
        // sessizliğinden bağımsız sürsün diye açıkça veriliyor.
        haptic: SandikHaptic.selection,
        onTap: onTap,
        child: _yolSatiriIcerik(ikon: ikon, baslik: baslik, alt: alt),
      ),
    );
  }

  Widget _yolSatiriIcerik({
    required IconData ikon,
    required String baslik,
    required String alt,
  }) {
    return ConstrainedBox(
      // Satır ≥ 56: iki satır metin + HIG 44 pt dokunma alanı.
      constraints: const BoxConstraints(minHeight: SandikTouch.min + 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: SandikSpace.md, vertical: SandikSpace.sm),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: context.c.amberFill.withValues(alpha: 0.14),
                borderRadius: SandikRadius.smAll,
              ),
              child: Icon(ikon, size: 18, color: context.c.amberText),
            ),
            const SizedBox(width: SandikSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(baslik,
                      style: context.t.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.c.text90)),
                  const SizedBox(height: SandikSpace.xs),
                  Text(alt,
                      style: context.t.bodySmall
                          ?.copyWith(color: context.c.text58)),
                ],
              ),
            ),
            const SizedBox(width: SandikSpace.sm),
            Icon(Icons.chevron_right_rounded,
                size: 20, color: context.c.text36),
          ],
        ),
      ),
    );
  }

  Future<void> _ekranGoruntusundenEkle() async {
    final eklendi = await ekranGoruntusundenSepete(context, ref);
    if (!eklendi || !mounted) return;
    final kaydedildi = await pushGuarded<bool>(
      context,
      adaptiveRoute(
        settings: const RouteSettings(name: 'bulk_add_asset'),
        builder: (_) => const BulkAddAssetScreen(),
      ),
    );
    if (kaydedildi == true && mounted) kendiRotasiniKapat(context, true);
  }

  // ── Notlar collapsible ─────────────────────────────────────────────────────
  Widget _notesCollapsible(ColorScheme cs, {bool komisyonDahil = false}) {
    bool doluIcerik() => _notes.text.isNotEmpty ||
        (komisyonDahil && _commission.text.isNotEmpty);
    return SandikCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          SandikTappable(
            onTap: _n.toggleNotes,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.notes_rounded, size: 16, color: context.c.text58),
                  const SizedBox(width: SandikSpace.smd),
                  // Esnek (2026-09-30): 320pt × 2.0 metin ölçeğinde 6px
                  // taşıyordu. Tembel liste bu satırı ekran dışında hiç
                  // kurmadığı için `text_scale_overflow_test` görmüyordu;
                  // form tümüyle kurulunca ortaya çıktı.
                  //
                  // Expanded, `Flexible + Spacer` DEĞİL (2026-10-04): ikisi
                  // eşit pay alıyordu, metin satırın yarısına sıkışıyor ve
                  // "Ayrıntı ekle (komisyon, not)" 412pt'de kırpılıyordu.
                  // Kısa "Not ekle"de görünüm aynı; sığmazsa ikinci satıra
                  // kırılır (metin tam okunur kuralı).
                  Expanded(
                    child: Text(
                        komisyonDahil
                            ? context.l10n.addDetails
                            : context.l10n.addNote,
                        maxLines: 2,
                        style: context.t.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: context.c.text90)),
                  ),
                  if (!_notesExpanded)
                    _metinle(
                      Listenable.merge([_notes, _commission]),
                      (_) => !doluIcerik()
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(right: SandikSpace.sm),
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: context.c.amberFill,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                    ),
                  // İkon değişmez, DÖNER — öteki katlanır bölümler gibi
                  // (animasyon denetimi 2026-10-01; eskiden iki ikon
                  // arasında tek karede atlıyordu).
                  SandikAcilirOk(
                    acik: _notesExpanded,
                    child: Icon(Icons.expand_more_rounded,
                        color: context.c.text58, size: 20),
                  ),
                ],
              ),
            ),
          ),
          // Ortak katlanır bölüm: hareketi azalt'a da uyar (eskiden ham
          // `SandikMotion.state` idi).
          SandikAcilir(
            acik: _notesExpanded,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (komisyonDahil) ...[
                    _commissionBlock(cs),
                    const SizedBox(height: SandikSpace.smd),
                  ],
                  TextFormField(
                    controller: _notes,
                    style: context.t.titleMedium
                        ?.copyWith(color: context.c.text90),
                    maxLines: 3,
                    onTapOutside: _klavyeyiKapat,
                    decoration:
                        context.inputDecoration(context.l10n.notesHint),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Sticky bottom CTA ──────────────────────────────────────────────────────
  Widget _stickyBottomBar(String saveLabel, {double? tlKuru}) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(SandikSpace.md, SandikSpace.smd, SandikSpace.md, SandikSpace.smd),
        decoration: BoxDecoration(
          color: context.c.background,
          border: Border(
            top: BorderSide(color: context.c.overlay, width: 1),
          ),
        ),
        // Tek yükleniyor davranışı (2026-10-08): gösterge ve dokunuş kilidi
        // SandikAsyncButton'da. `saving` bayrağı KALIR — formu salt okunur
        // tutar; `mesgul:` ile başarıda ekran kapanırken ve hızlı giriş
        // partisi sürerken de aynı gösterge döner (bkz. `_save` F14 notu).
        //
        // Toplam düğmenin üstünde (Ar-Ge 2026-11-12 #2, `_toplamSatiri`):
        // yalnız o satır metin alanlarını dinler; düğme her tuşta kurulmaz.
        // Çubuk `SafeArea` içinde; iOS sayı klavyesi çubuğu
        // (`SayiKlavyesiKatmani`) içeriğin `viewInsets`'ini kendi boyu kadar
        // büyüttüğü için Scaffold bu uzamış çubuğu klavye çubuğunun ÜSTÜNE
        // taşır, çakışmaz.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _metinle(_metinler, (_) => _Beliren(child: _toplamSatiri(tlKuru))),
            SandikAsyncButton(
          height: SandikTouch.anaDugme,
          onPressed: _sozlesmeFormuAcik ? _sozlesmeKaydet : _save,
          mesgul: _saving,
          basari: _basari,
          style: FilledButton.styleFrom(
            backgroundColor: context.c.amberFill,
            foregroundColor: context.c.onAmber,
            disabledBackgroundColor:
                context.c.amberFill.withValues(alpha: 0.25),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(SandikRadius.md)),
            elevation: 0,
          ),
          child: Text(
            saveLabel,
            // Renk açıkça `onAmber` (açık tema denetimi 2026-10-08):
            // `titleLarge` kendi rengini (`text90`) taşır ve düğmenin
            // `foregroundColor`'ını ezer — koyu temada amber üstüne
            // beyaz "Ekle" 1,87:1 kalıyordu.
            style: context.t.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
                color: context.c.onAmber),
          ),
        ),
          ],
        ),
      ),
    );
  }

  // ── Ortak input builder (Sandik marka) ─────────────────────────────────────
  Widget _brandInput({
    required TextEditingController controller,
    required String hint,
    String? suffixText,
    Widget? suffix,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool autocorrect = true,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      style: context.t.bodyLarge
          ?.copyWith(color: context.c.text90, fontWeight: FontWeight.w500),
      decoration: context.inputDecoration(hint).copyWith(
            suffixText: suffixText,
            suffixStyle: context.t.titleSmall?.copyWith(
                color: context.c.text58, fontWeight: FontWeight.w600),
            // Ortalanır: çıplak metin ek kutusunun üstüne yapışıyor, "TRY"
            // sayıdan yukarıda duruyordu.
            suffixIcon: suffix == null
                ? null
                : Center(widthFactor: 1, heightFactor: 1, child: suffix),
            suffixIconConstraints:
                const BoxConstraints(minWidth: 60, minHeight: 40),
          ),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      autocorrect: autocorrect,
      validator: validator,
      onChanged: onChanged,
      onTapOutside: _klavyeyiKapat,
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  // ── Tür seçici: arama + gruplu ızgara ──────────────────────────────────────
  //
  // `TurSeciciIzgara`; tür ve kimlik geçişleri burada, formun VAR OLAN
  // `select*` geçişleriyle yapılır (arama → kimlik kuralı tek yerde:
  // `AddAssetFormNotifier`). Bayrak `tur_secici_izgara` 2026-10-20'de
  // emekliye ayrıldı; eski çip `Wrap`'ı (Vadeli mevduat 2026-09-14'te,
  // kripto katalog 2026-09-25, sarmalı satır #29 kararlarıyla) kalktı —
  // tür sırası ve süzme kuralları `tur_secici_duzeni.dart`'ta.

  Widget _turIzgarasi() => TourAnchor(
        target: TourTarget.turSecici,
        child: TurSeciciIzgara(
          secili: seciliKutu(_type, isAbd: _s.isAbd),
          acik: _s.turIzgarasiAcik,
          seciliGoster: _s.turSecildi,
          tekrarAl: _kolay ? ref.watch(tekrarAlProvider) : const [],
          sozlesmeliAcik: !widget.cartMode && !_isEditing,
          onKutu: _kutuSec,
          onSonuc: _aramaSonucuSec,
          onDegistir: () => _n.turIzgarasi(acik: true),
        ),
      );

  /// Kutuya dokunuldu. Zaten seçili kutu yalnız katlar: "Değiştir"e basıp
  /// vazgeçen kullanıcının seçtiği hisse/fon silinmesin. ABD kutusu hisse
  /// türünü ABD pazarıyla açar (`selectHisseBorsasi`, segmentle aynı yol).
  void _kutuSec(TurKutusu k) {
    _klavyeyiKapat();
    if (seciliKutu(_type, isAbd: _s.isAbd) != k) {
      _yaz(_n.selectType(k.tur));
      if (k.abd) _yaz(_n.selectHisseBorsasi(abd: true));
      _schedulePricePreview();
    }
    _n.turIzgarasi(acik: false);
  }

  /// Arama sonucu: tür + kimlik, ilgili seçici sayfasından seçilmiş gibi.
  void _aramaSonucuSec(TurAramaSonucu s) {
    _klavyeyiKapat();
    final bosFiyat = _price.text.isEmpty;
    _yaz(_n.selectType(s.kutu.tur));
    switch (s.kutu.tur) {
      case AssetType.hisse when s.kutu.abd:
        _yaz(_n.selectHisseBorsasi(abd: true));
        _yaz(_n.selectAbdHisse(s.ticker!));
      case AssetType.hisse:
        _yaz(_n.selectBist100(s.ticker!));
      case AssetType.fon:
        _yaz(_n.selectFund(
          TefasFund(
            code: s.sembol,
            name: s.ad,
            price: 0,
            fundType: '',
            managerName: '',
          ),
          priceEmpty: bosFiyat,
        ));
      case AssetType.kripto:
        _yaz(_n.selectKripto(KriptoKatalogOgesi(kod: s.sembol, ad: s.ad),
            priceEmpty: bosFiyat));
      case AssetType.altin:
        _yaz(_n.selectGold(s.altin!));
      case AssetType.doviz:
        _yaz(_n.selectDoviz(dovizOptFor(s.dovizEtiketi)));
      case AssetType.eurobond:
        final (sz, f) = s.eurobond!;
        _yaz(_n.selectEurobond(sz, f, priceEmpty: bosFiyat));
      default:
        break;
    }
    _schedulePricePreview();
    _n.turIzgarasi(acik: false);
  }
}
