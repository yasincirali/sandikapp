part of '../paywall_screen.dart';

// ── Kart desteli paywall (yasin 2026-10-08; 10 Kas'tan beri tek tasarım) ──
//
// Son hâl prototipi: https://claude.ai/artifact/Fwm1QWqhox792DBk32HEPJ.
// Amber sandık başlığı, sonsuz kart destesi, Yıllık/Aylık sekmesi, büyük
// fiyat, varsa deneme zaman çizelgesi, iki güven satırı ve yapışkan düğme.
// 10 Kas 2026'ya kadar `paywall_deste` bayrağı kapalıyken eski liste
// çiziliyordu; yasin "Deste her yerde" dedi, liste silindi.
//
// Kurallar (müşteri gözüyle analiz, 2026-10-08):
//  - Deste kullanıcının DOKUNDUĞU kilidin kartıyla açılır ([desteSirasi]);
//    neden burada olduğunu ilk kart söyler.
//  - Kartlardaki sınırlar Remote Config'ten okunur; uygulamada gerçekten
//    kilitli olmayan bir şey kart olmaz (radar kartları `balinaRadariAcik`,
//    ekstre kartı `ekstreAiEsleme` açıkken).
//  - ⚠️ KARTA YALNIZCA UYGULAMADA GERÇEKTEN KİLİTLİ OLAN ÖZELLİK YAZILIR
//    (silinen liste görünümündeki uyarı): ücretsizde de açık bir şey
//    "parası alınıp verilmeyen" vaattir, yazılmamış özellik App Store
//    2.3.1 ihlalidir. Kaldırılanlar ("Aylık AI portföy raporu", "Fiyat
//    alarmları", "Yıllık vergi PDF raporu", "5 yıl grafik") kilidi
//    yazılmadan geri gelmez.
//  - Ödenecek tutar ekrandaki en büyük metindir; deneme yalnız mağaza bir
//    deneme döndürdüyse gösterilir. "Hatırlatırız" düğümü 2026-11-14'ten
//    beri var: hatırlatmayı `DenemeHatirlatici` gönderir (bitişten 2 gün
//    önce yerel bildirim). Önce gönderen servis yoktu, vaat edilmiyordu.

/// Destedeki Premium kartları, varsayılan sırasıyla.
///
/// Sıra (2026-10-10, olgun Premium seti): araştırmada para ödenen işler
/// önde — sınır, rapor/vergi, temettü — sonra alışkanlık ve analiz.
/// Fon X-Ray (2026-10-10) temettünün hemen ardında: o da "param gerçekte
/// ne yapıyor" sorusunun ücretli cevabı (getquin/Parqet'te ücretli).
enum PaywallKarti {
  varlik,
  rapor,
  temettu,
  xray,
  // Koşul alarmı (2026-11-30): her gösterge ve kendi Pine kodun ile bildirim.
  // Sinyalden ayrı kart: sinyal "sana bildirim gelir" der, bu "kuralı sen
  // yazarsın" der; alarm kilidine dokunan ikincisini okumalı.
  alarm,
  sinyal,
  // Kendi göstergeni yaz (0141, Pine). Eskiden "grafik" kartıydı (mum +
  // EMA, #150); yasin 2026-10-10 20:38 mum/EMA'yı ücretsiz yaptı, kart
  // kilitli kalan tek grafik işine döndü. Sinyalin yanında: ikisi de teknik
  // analiz yapan kullanıcının işi.
  ozelGosterge,
  karsilastir,
  ortak,
  // Zirvedeki portföylerin varlık varlık oranları + seninle ortakları
  // (0158, yasin 2026-10-19). Yalnız Zirve'nin Premium kapısı canlıyken
  // destede (`desteSirasi(zirve:)`); vitrinden açılan paywall bu kartla
  // başlar.
  zirve,
  // Çoklu portföy (0133): yalnız `coklu_portfoy` açıkken destede.
  portfoy,
  // Çoklu hesap kartı (#152) kalktı: hesap ekleme/geçiş ücretsiz
  // (yasin 2026-10-10 akşam).
  akis,
  hacim,
  not,
  ekstre,
  // Saatli fiyat bildirimi (0188). Yalnız o kilitten açılan destede
  // (`desteSirasi`): özellik sunucuda tablo yokken gizlidir, deste bunu
  // bilmez; dokunulan kilit "özellik canlı" demektir.
  saatli
}

/// Saf: paywall'u açan kaynağın kartı. Bilinmeyen kaynak (profil bandı,
/// ayarlar…) null.
PaywallKarti? kaynaktanKart(String source) {
  if (source.startsWith('asset_limit') ||
      source == 'bulk_add_asset_limit' ||
      source == 'watchlist_limit' ||
      // Profil'deki sayaçlı "Premium'a geç · 9/10 varlık" satırı (Ar-Ge 23
      // Kas 0203 #1): kalem varlık, takip ya da alarm; üçü de bu kartta.
      source == 'profile_banner_sinir') {
    return PaywallKarti.varlik;
  }
  // Alarm (2026-11-30): eskiden alarm sınırı ve sayacı varlık kartındaydı;
  // o kart yalnız sayı satıyordu ("N etkin alarm"). Asıl Premium değeri kural:
  // her gösterge ve Pine ile alarm. Sınıra ya da sayaca dokunan kişi kuralı
  // okusun diye bu kartta. `profile_banner_sinir` varlık kartında kalır
  // (kalem varlık, takip ya da alarm; üçünü birden anlatan kart o).
  if (source == 'alarm_limit' ||
      // Alarmlar ekranındaki "3/5 alarm" sayacı (Ar-Ge 22 Kas 2203 #1):
      // alarm_limit ile aynı kapı, sınıra dokunmadan önce görünen hâli.
      source == 'alarm_sayaci' ||
      // Göstergeye ve çizime alarm kurmak ve gösterge alarmını düzenlemek
      // (Ar-Ge 22 Kas 2203 #1): eskiden eşlemede yoktu, sonra sinyal
      // kartına bağlandı; kural işi olduğu için alarm kartında.
      source == 'gosterge_alarmi' ||
      source == 'cizim_alarmi' ||
      source == 'alarm_gosterge_duzenle' ||
      // Koşul alarmı (RSI, MACD… ve Pine): ücretsizde 1, Premium'da sınırsız.
      source == 'kosul_alarmi' ||
      source == 'pine_alarmi') {
    return PaywallKarti.alarm;
  }
  // Sinyal: ayarlardaki kilitli gösterge (`signal_settings_<id>`), kilitli
  // sıklık ve ön ayar (günde 1 bildirim kapısı), paneldeki "5 gösterge
  // daha" satırı ve periyot ayarı.
  if (source.startsWith('signal_settings_') ||
      source == 'signal_frequency' ||
      source == 'signal_on_ayar' ||
      source == 'sinyal_gosterge' ||
      source == 'gosterge_parametre') {
    return PaywallKarti.sinyal;
  }
  return switch (source) {
    // Aylık rapor da rapor kartında (eskiden radar bayrağına bağlı haftalık
    // not kartına düşüyordu; radar kapalıyken kart destede yoktu).
    // Varlık grafiğinin "Tablo olarak gör" sayfası (2026-11-10): gün sonu
    // kapanışlarını satır satır okumak rapor/dışa aktarma işinin yanı.
    'yillik_rapor' ||
    'portfoy_disa_aktar' ||
    'aylik_rapor' ||
    'gecmis_fiyatlar' ||
    // Portföy › Sattıkların (2026-11-12): kapanmış pozisyonun gerçekleşen
    // kârı yıllık raporun "bu yıl ne gerçekleşti" sorusunun satır satır hâli.
    'sattiklarin' ||
    // Kapanış özetindeki "Bu satışın yıllık raporu Premium'da" bağlantısı
    // (Ar-Ge 22 Kas 2203 #1 taramasında eşlemesiz bulundu).
    'kapanis_rapor' ||
    // Yıllık özetin son sayfası (2026-12-11): "gelecek yılı aylık raporla
    // izle" satırı; rapor kartı o sözün karşılığı.
    'yil_sonu_ozeti' =>
      PaywallKarti.rapor,
    // Temettü kartındaki "maliyetine göre verim" kilidi (2026-11-07).
    'temettu_tahmini' || 'temettu_verimi' => PaywallKarti.temettu,
    // Masraf dökümü "param gerçekte nereye gidiyor" sorusu: X-Ray'in yanı.
    // Kur ayrışması (varlık detayı, 2026-11-07) da aynı sorunun kâr tarafı:
    // "kârım gerçekte nereden geliyor".
    'fon_xray' ||
    'portfoy_xray' ||
    'masraf_dokumu' ||
    'kur_ayrismasi' ||
    // Yıllık ortalama getiri (varlık detayı, Ar-Ge 7 Kas 20:30 #6): aynı
    // soru, "kârım yılda ne ediyor".
    'yillik_getiri' ||
    // Performans'ta dönemin en iyi / en zor günü (2026-11-11): aynı analiz
    // sorusu, "param bu dönem hangi gün ne yaptı".
    'en_iyi_gun' ||
    // Portföy kart panelinde "Başa baş için %X yükselmeli" (Ar-Ge 11 Kas
    // #1): aynı soru, "zarardaki param gerçekte ne durumda".
    'basa_bas' ||
    // Aynı satır varlık detayının pozisyon kartında (Ar-Ge 15 Kas #2).
    'varlik_basa_bas' ||
    // Hızlı Sat'ta "Anaparam" çipi (Ar-Ge 12 Kas #1): başa başın kâr
    // tarafı, "kârdaki param gerçekte ne durumda, maliyetim kaç lot".
    'anaparam' ||
    // Performans'ta aylık getiri tablosu (2026-11-11): aynı analiz sorusu,
    // "param hangi ay ne yaptı".
    'aylik_getiri' ||
    // AI portföy ve varlık yorumu (Ar-Ge 22 Kas 2203 #1): aynı "param ne
    // yapıyor" sorusunun yazılı cevabı.
    'portfoy_yorumu' ||
    'varlik_yorumu' =>
      PaywallKarti.xray,
    'grafik_ozel_gosterge' => PaywallKarti.ozelGosterge,
    'compare_series' => PaywallKarti.karsilastir,
    'partner_limit' => PaywallKarti.ortak,
    // Zirve'deki "Fonların içi" kilidi de Zirve'nin Premium yarısı (Ar-Ge
    // 22 Kas 2203 #1: dokunan kullanıcı paywall'u temettü kartıyla görüyordu).
    'zirve' || 'zirve_xray' => PaywallKarti.zirve,
    // `portfoy_hedef` / `hedef_tarihi` BİLEREK eşlemesiz (Ar-Ge 22 Kas 2203
    // #1): destede hedef işini anlatan kart yok; en yakın kart bile başka bir
    // vaadi öne alırdı. Persona sırası daha dürüst. Hedef kartı gelirse buraya.
    // Kısmi aktarım ve ortağın göreceği portföyü seçmek de çoklu portföyün
    // Premium yarısı (#148); kart aynı.
    'portfoy_limit' ||
    'portfoy_kismi_aktar' ||
    'ortak_paylasim' =>
      PaywallKarti.portfoy,
    'para_akisi_karti' => PaywallKarti.akis,
    'hacim_radari' || 'kripto_baski' => PaywallKarti.hacim,
    'analiz_notu' => PaywallKarti.not,
    // Ekran görüntüsünden maliyet de ekstre içe aktarmanın parçası.
    'ekstre_ai' || 'ekran_goruntusu' => PaywallKarti.ekstre,
    'saatli_bildirim' => PaywallKarti.saatli,
    _ => null,
  };
}

/// X-Ray kartının hangi işi anlattığı (Premium dengesi turu, 29 Kas).
///
/// Başa baş, aylık getiri, en iyi gün, kur payı ve AI yorumu kilitleri
/// [PaywallKarti.xray]'e düşer (aynı "param ne yapıyor" sorusu), ama kart
/// yalnız fonların içini anlatıyordu: fonu olmayan hisse yatırımcısı başa
/// baş kilidine dokunup "Fonlarının içinde ne var" okuyordu. Yeni kart türü
/// yok (ekstre kartındaki kaynak satırı emsali); yalnız üç satır konuya göre.
enum XrayKonusu { xray, analiz, yorum }

/// Saf: kaynağın X-Ray kartındaki konusu. Bilinmeyen kaynak ve persona
/// sırasıyla gelen kart X-Ray'i anlatır.
XrayKonusu xrayKonusu(String source) => switch (source) {
      'basa_bas' ||
      'varlik_basa_bas' ||
      'anaparam' ||
      'aylik_getiri' ||
      'en_iyi_gun' ||
      'yillik_getiri' ||
      'kur_ayrismasi' =>
        XrayKonusu.analiz,
      'portfoy_yorumu' || 'varlik_yorumu' => XrayKonusu.yorum,
      _ => XrayKonusu.xray,
    };

/// Saf: mevsimin öne aldığı kart (görünürlük turu, yasin 2026-12-10 "yap").
/// Yatırımcının aklındaki soru takvimle değişir: ocakta "geçen yıl ne oldu"
/// (AI yorumu), şubat-mart beyanname/stopaj dönemi (gerçekleşen kâr
/// raporu), nisan-mayıs BIST temettü dağıtım sezonu (temettü takvimi).
/// AI yorumunun ayrı kartı yok; X-Ray kartı yorum konusuyla gösterilir
/// ([desteXrayKonusu]). Diğer aylarda `null`: deste eski sırada.
PaywallKarti? sezonKarti(DateTime an) => switch (an.month) {
      1 => PaywallKarti.xray,
      2 || 3 => PaywallKarti.rapor,
      4 || 5 => PaywallKarti.temettu,
      _ => null,
    };

/// X-Ray kartının konusu: kaynak belirliyse o ([xrayKonusu]); tetikleyicisiz
/// girişte ocakta kart AI yorumunu anlatır ki mevsim kartı yerini tutsun.
XrayKonusu desteXrayKonusu(String source, DateTime? an) {
  final konu = xrayKonusu(source);
  if (konu != XrayKonusu.xray || an == null) return konu;
  if (kaynaktanKart(source) != null) return konu;
  return sezonKarti(an) == PaywallKarti.xray ? XrayKonusu.yorum : konu;
}

/// Kullanıcının paywall'a tetikleyicisiz geldiği (profil bandı, ayarlar)
/// durumda destenin hangi işle açılacağı (paywall incelemesi, 2026-10-20).
///
/// Tetikleyici varsa dokunulan kilidin kartı önde; yoksa eskiden herkes
/// aynı varsayılan sırayı görüyordu. Portföyü fon ağırlıklı olana X-Ray ve
/// rapor, sinyal kuranla teknik analiz, ortağı olana ortak/portföy kartı
/// önce gelir; gerisi varsayılan sırada. Saf karar [paywallPersona]'da.
enum PaywallPersona { genel, fon, hisse, teknik, ortakli }

/// Saf: ne tür yatırımcı. Sinyal kurmuş olmak en güçlü işaret (bilinçli bir
/// kurulum); sonra ortak; sonra fon ağırlığı (fon ≥ hisse ve en az bir fon).
PaywallPersona paywallPersona({
  required int fonSayisi,
  required int hisseSayisi,
  required bool sinyalVar,
  required bool ortakVar,
}) {
  if (sinyalVar) return PaywallPersona.teknik;
  if (ortakVar) return PaywallPersona.ortakli;
  if (fonSayisi > 0 && fonSayisi >= hisseSayisi) return PaywallPersona.fon;
  // Hisse ağırlıklı (Premium dengesi turu 4): eskiden "genel"e düşüp
  // varlık sınırı kartıyla açılıyordu; hisse tutan için en somut Premium
  // işi temettü tahmini ve gerçekleşen kâr/stopaj raporu.
  if (hisseSayisi > 0) return PaywallPersona.hisse;
  return PaywallPersona.genel;
}

/// Persona'nın öne aldığı kartlar (sırayla).
List<PaywallKarti> _personaOncelik(PaywallPersona p) => switch (p) {
      PaywallPersona.fon => const [
          PaywallKarti.xray,
          PaywallKarti.rapor,
          PaywallKarti.temettu
        ],
      PaywallPersona.teknik => const [
          PaywallKarti.alarm,
          PaywallKarti.sinyal,
          PaywallKarti.ozelGosterge
        ],
      PaywallPersona.hisse => const [PaywallKarti.temettu, PaywallKarti.rapor],
      PaywallPersona.ortakli => const [PaywallKarti.ortak, PaywallKarti.portfoy],
      PaywallPersona.genel => const [],
    };

/// Saf: destenin kart sırası. Açık olmayan özelliğin kartı çıkar; kaynağın
/// kartı başa alınır, gerisi varsayılan sırada. Kaynak yoksa (bilinmeyen
/// giriş) [persona]'nın kartları öne gelir.
///
/// Kaynağın kartı HER ZAMAN destededir, bayrağı kapalı görünse bile:
/// kullanıcı o kilide dokunduysa özellik canlıdır. Ekran görüntüsünden
/// maliyet (`ekran_goruntusu`) Premium kapısıyla (`radarKilitli`) açılır
/// ama kartı ekstre kartı; `ekstreAiEsleme` kapalıyken deste o kartsız
/// açılıyor, kullanıcı neden burada olduğunu göremiyordu (paywall
/// incelemesi, 2026-10-20).
List<PaywallKarti> desteSirasi(
  String source, {
  required bool radar,
  required bool ekstreAi,
  // Varsayılan kapalı: bayrak açılmadan satılmaz (açılmamış şey satılmaz).
  bool portfoy = false,
  // Zirve Premium kapısı (0158) canlı mı. Varsayılan kapalı: kapı yokken
  // kart satılmaz.
  bool zirve = false,
  PaywallPersona persona = PaywallPersona.genel,
  // Kullanıcı bir ücretsiz sınırın %80'ine geldi mi (Profil sayacıyla aynı
  // eşik, `premiumSinirSayaciProvider`). Değilse tetikleyicisiz girişte
  // sınır kartı sona iner (Premium dengesi turu 4): 3 varlığı olan biri
  // desteyi "10 varlık ücretsiz · 3 / 10" ile açıyordu, yani ilk kart ona
  // Premium'a ihtiyacı olmadığını söylüyordu. Varsayılan eski sıra.
  bool sinirYakin = true,
  // Bugün (çağıran `DateTime.now()` verir). Tetikleyicisiz girişte mevsim
  // kartı ([sezonKarti]) persona kartlarının da önüne geçer. `null` = eski
  // sıra (testler ve saatin bilinmediği yer).
  DateTime? an,
}) {
  final bas = kaynaktanKart(source);
  final acik = [
    for (final k in PaywallKarti.values)
      if (k == bas ||
          switch (k) {
            PaywallKarti.akis ||
            PaywallKarti.hacim ||
            PaywallKarti.not =>
              radar,
            PaywallKarti.ekstre => ekstreAi,
            PaywallKarti.saatli => false,
            PaywallKarti.portfoy => portfoy,
            PaywallKarti.zirve => zirve,
            _ => true,
          })
        k,
  ];
  if (bas != null) return [bas, ...acik.where((k) => k != bas)];
  final sezon = an == null ? null : sezonKarti(an);
  final once = [
    if (sezon != null && acik.contains(sezon)) sezon,
    ..._personaOncelik(persona).where((k) => acik.contains(k) && k != sezon),
  ];
  final sira = [...once, ...acik.where((k) => !once.contains(k))];
  if (sinirYakin || !sira.remove(PaywallKarti.varlik)) return sira;
  return [...sira, PaywallKarti.varlik];
}

/// Portföy kartının teşvik sayıları: bugünkü mülkiyet (`aktifLotlar`,
/// çağıran verir) net pozisyon olarak sayılır, tür [PortfoyGrubu] ile
/// (BIST/ABD ayrımı olmadan: "kaç türde" sorusu). Pozisyon yoksa `null` —
/// kart eski metnine döner (uydurma sayı yok).
({int varlik, int tur})? portfoyTesvikSayilari(List<Asset> aktif) {
  final pozisyonlar = aggregatePositions(aktif);
  if (pozisyonlar.isEmpty) return null;
  return (
    varlik: pozisyonlar.length,
    tur: {for (final p in pozisyonlar) PortfoyGrubu.of(p.asDisplayAsset(), pazarAyir: false)}
        .length,
  );
}

/// Kart renkleri. Kartlar marka yüzeyleridir; iki temada da aynı görünür
/// (prototipteki koyu yeşil / amber / krem / orta yeşil). Değerler paletten
/// gelir, ham renk yazılmaz.
class _KartRengi {
  const _KartRengi(this.zemin, this.metin, this.vurgu, this.soluk);

  final Color zemin;
  final Color metin;
  final Color vurgu;

  /// Grafiklerde vurgulanmayan çubuk / çizgi.
  final Color soluk;

  static const _d = SandikPalette.dark;
  static const _a = SandikPalette.light;

  static final koyu = _KartRengi(
      _d.surface2, _d.text90, _d.gold, _d.text90.withValues(alpha: 0.28));
  static final amber = _KartRengi(
      _d.amberFill, _d.onAmber, _d.onAmber, _d.onAmber.withValues(alpha: 0.2));
  static final krem = _KartRengi(
      _a.surface2, _a.text90, _a.amberText, _a.text90.withValues(alpha: 0.22));
  // Krem kart açık temada zeminle aynı tonda kayboluyordu; beyaz yüzey.
  // Orta yeşil üstünde beyaz metin 5,37:1 (`onStatus` gerekçesi).
  static final yesil = _KartRengi(
      _a.gain, _a.onStatus, _d.gold, _a.onStatus.withValues(alpha: 0.22));
}

class _DesteGovdesi extends StatefulWidget {
  const _DesteGovdesi({
    required this.source,
    required this.yillik,
    required this.onPlan,
    required this.fiyatYillik,
    required this.fiyatAylik,
    required this.aylikKarsiligi,
    required this.oran,
    required this.yillikDeneme,
    required this.aylikDeneme,
    required this.android,
    required this.busy,
    required this.onSatinAl,
    required this.onGeriYukle,
    this.persona = PaywallPersona.genel,
    this.portfoySayilari,
    required this.sinir,
    this.sinirYakin = true,
  });

  final String source;
  final PaywallPersona persona;

  /// Kullanıcının kendi defteri ([portfoyTesvikSayilari]); `null` = veri yok.
  final ({int varlik, int tur})? portfoySayilari;

  /// Sınır kartının kalemi ve kullanıcının sayısı (`paywallSinirProvider`).
  final ({SinirKalemi kalem, int? sayi, int sinir}) sinir;

  /// Bir ücretsiz sınıra yakın mı ([desteSirasi] `sinirYakin`).
  final bool sinirYakin;
  final bool yillik;
  final ValueChanged<bool> onPlan;

  /// Ham fiyat metinleri ('399,99 ₺'); birim ekini burası koyar.
  final String fiyatYillik;
  final String fiyatAylik;

  /// Yıllık planın aylık karşılığı (mağaza `pricePerMonthString`); yoksa
  /// satır kısalır, hesaplanıp uydurulmaz.
  final String? aylikKarsiligi;
  final int? oran;
  final int? yillikDeneme;
  final int? aylikDeneme;
  final bool android;
  final bool busy;
  final Future<void> Function() onSatinAl;
  final Future<void> Function() onGeriYukle;

  @override
  State<_DesteGovdesi> createState() => _DesteGovdesiState();
}

class _DesteGovdesiState extends State<_DesteGovdesi> {
  List<DesteKarti>? _kartlar;
  Locale? _dil;
  ({int varlik, int tur})? _sayilar;
  ({SinirKalemi kalem, int? sayi, int sinir})? _sinir;
  // Mevsim kartı bir kez, deste açılırken okunur: gece yarısı açık kalan
  // destede kart sırası kaymasın.
  final DateTime _an = DateTime.now();

  /// Kartlar bir kez kurulur (plan sekmesi değişince deste yeniden
  /// kurulmasın: kabuklar `RepaintBoundary`'de önbellekte kalır). Dil
  /// değişirse yeniden.
  List<DesteKarti> _desteKartlari(BuildContext context) {
    final dil = Localizations.maybeLocaleOf(context);
    // Teşvik sayıları defterden gelir; deste defter yüklenmeden açıldıysa
    // sayılar sonradan gelince kart bir kez yeniden kurulur.
    if (_kartlar != null &&
        dil == _dil &&
        widget.portfoySayilari == _sayilar &&
        widget.sinir == _sinir) {
      return _kartlar!;
    }
    _dil = dil;
    _sayilar = widget.portfoySayilari;
    _sinir = widget.sinir;
    final rc = RemoteConfigService.instance;
    final sira = desteSirasi(widget.source,
        radar: rc.balinaRadariAcik,
        ekstreAi: rc.ekstreAiEsleme,
        portfoy: rc.cokluPortfoy,
        // Paywall yalnız `paywall_enabled` açıkken açılır; o an Zirve'nin
        // Premium kapısı da canlıdır (yeni katılım + varlık ayrıntısı).
        zirve: true,
        persona: widget.persona,
        sinirYakin: widget.sinirYakin,
        an: _an);
    return _kartlar = [for (final k in sira) _kart(context, k)];
  }

  DesteKarti _kart(BuildContext context, PaywallKarti k) {
    final l = context.l10n;
    final rc = RemoteConfigService.instance;
    final (renk, etiket, baslik, rozet, gorsel, ucretsiz, premium) =
        switch (k) {
      // Dokunulan kalem ve kullanıcının gerçek sayısı (`paywallSinirProvider`
      // gerekçesi, Premium dengesi turu 3).
      PaywallKarti.varlik => (
          _KartRengi.koyu,
          switch (widget.sinir.kalem) {
            SinirKalemi.varlik => l.pwdVarlikEtiket,
            SinirKalemi.takip => l.pwdTakipEtiket,
            SinirKalemi.alarm => l.pwdAlarmEtiket,
          },
          switch (widget.sinir.kalem) {
            SinirKalemi.varlik => l.pwdVarlikBaslik(widget.sinir.sinir),
            SinirKalemi.takip => l.pwdTakipBaslik(widget.sinir.sinir),
            SinirKalemi.alarm => l.pwdAlarmBaslik(widget.sinir.sinir),
          },
          null,
          _VarlikGorseli(
              sinir: widget.sinir.sinir,
              sayi: widget.sinir.sayi,
              renk: _KartRengi.koyu),
          widget.sinir.kalem == SinirKalemi.alarm
              ? l.pwdAlarmUcretsiz(widget.sinir.sinir)
              : l.pwdVarlikUcretsiz(
                  rc.freeAssetLimit, rc.paywallWatchlistLimit),
          l.prmSinirsiz,
        ),
      PaywallKarti.rapor => (
          _KartRengi.krem,
          l.pwdRaporEtiket,
          l.pwdRaporBaslik,
          'PDF · Excel',
          _BelgeGorseli(renk: _KartRengi.krem),
          null,
          l.pwdRaporPremium,
        ),
      PaywallKarti.temettu => (
          _KartRengi.yesil,
          l.pwdTemettuEtiket,
          l.pwdTemettuBaslik,
          null,
          _Cubuklar(
              degerler: const [8, 18, 8, 64, 8, 8, 22, 8, 40, 8, 30, 92],
              vurgulu: 1,
              aralik: SandikSpace.xs,
              renk: _KartRengi.yesil),
          null,
          l.pwdTemettuPremium,
        ),
      // Fon X-Ray bütünüyle Premium: ücretsiz satırı yok. Aynı kart başa
      // baş, aylık getiri ve AI yorumu kilitlerinden de açılır; kişi kendi
      // dokunduğu işi okusun diye üç satır konuya göre ([xrayKonusu]).
      PaywallKarti.xray => (
          _KartRengi.koyu,
          switch (desteXrayKonusu(widget.source, _an)) {
            XrayKonusu.analiz => l.pwdAnalizEtiket,
            XrayKonusu.yorum => l.pwdYorumEtiket,
            XrayKonusu.xray => l.pwdXrayEtiket,
          },
          switch (desteXrayKonusu(widget.source, _an)) {
            XrayKonusu.analiz => l.pwdAnalizBaslik,
            XrayKonusu.yorum => l.pwdYorumBaslik,
            XrayKonusu.xray => l.pwdXrayBaslik,
          },
          null,
          _YiginGorseli(renk: _KartRengi.koyu),
          null,
          switch (desteXrayKonusu(widget.source, _an)) {
            XrayKonusu.analiz => l.pwdAnalizPremium,
            XrayKonusu.yorum => l.pwdYorumPremium,
            XrayKonusu.xray => l.pwdXrayPremium,
          },
        ),
      // Ücretsiz satırı ücretsizde açık olanı söyler (fiyat/yüzde alarmı ve
      // 1 gösterge alarmı); Premium satırı kuralın kendisi. Görsel temsilî
      // mum + EMA çizgileri (sayı yok).
      PaywallKarti.alarm => (
          _KartRengi.koyu,
          l.pwdAlarmKartEtiket,
          l.pwdAlarmKartBaslik,
          null,
          const _MumGorseli(),
          l.pwdAlarmKartUcretsiz,
          l.pwdAlarmKartPremium,
        ),
      // Sinyal üç katman (2026-10-10 20:38): ücretsizde üç gösterge ekranda.
      PaywallKarti.sinyal => (
          _KartRengi.amber,
          l.pwdSinyalEtiket,
          l.pwdSinyalBaslik,
          l.pwdSinyalRozet,
          _SaatGorseli(renk: _KartRengi.amber),
          l.prmSinyalUcretsiz,
          l.pwdSinyalPremium,
        ),
      // Kendi göstergeni yaz bütünüyle Premium. Ücretsiz satırı grafiğin
      // ücretsiz kalan yarısını söyler (mum, 1 dk–1 ay aralık, EMA; yasin
      // 2026-10-10 gece: "paywall desteyi de uygun şekilde değiştir") —
      // araç çubuğu artık varlık detayı, varlık sayfası ve Karşılaştır'da
      // aynı. Görsel: göstergenin grafikteki çıktısı (mum + iki çizgi).
      PaywallKarti.ozelGosterge => (
          _KartRengi.koyu,
          l.pwdOzelEtiket,
          l.pwdOzelBaslik,
          'Pine v4, v5, v6',
          const _MumGorseli(),
          l.pwdOzelUcretsiz,
          l.pwdOzelPremium,
        ),
      PaywallKarti.karsilastir => (
          _KartRengi.krem,
          l.pwdKarsEtiket,
          l.pwdKarsBaslik,
          l.pwdKarsRozet(_ucretsizSeri, kKarsilastirmaEnFazla),
          _CizgiGorseli(renk: _KartRengi.krem),
          l.pwdSeri(_ucretsizSeri),
          l.pwdSeri(kKarsilastirmaEnFazla),
        ),
      PaywallKarti.ortak => (
          _KartRengi.yesil,
          l.pwdOrtakEtiket,
          l.pwdOrtakBaslik,
          null,
          _OrtakGorseli(renk: _KartRengi.yesil),
          l.pwdOrtakSayi(rc.freePartnerLimit),
          l.prmSinirsiz,
        ),
      // Zirve: ücretsizde kendi sıran ve tür payları; Premium'da zirvedeki
      // portföylerin varlık varlık oranları ve seninle ortakları (0158).
      PaywallKarti.zirve => (
          _KartRengi.amber,
          l.pwdZirveEtiket,
          l.pwdZirveBaslik,
          null,
          _Cubuklar(
              degerler: const [92, 64, 48, 38, 22],
              vurgulu: 1,
              aralik: SandikSpace.sm,
              renk: _KartRengi.amber),
          l.prmZirveUcretsiz,
          l.prmZirvePremium,
        ),
      // Çoklu portföy: ücretsizde 1 (Ana), Premium sınırsız
      // (`portfoyLimitProvider`).
      PaywallKarti.portfoy => (
          _KartRengi.koyu,
          l.pwdPortfoyEtiket,
          l.pwdPortfoyBaslik,
          null,
          _Cubuklar(
              degerler: const [34, 58, 82, 46],
              vurgulu: 1,
              aralik: SandikSpace.sm,
              renk: _KartRengi.koyu),
          // "+ Yeni"den gelen ücretsiz kullanıcı: kendi verisi (Ar-Ge 15
          // Kas 17:03 #4). Soyut "1 portföy" yerine bugün tek listede
          // duran gerçek sayı; veri yoksa eski metin. Baskı/aciliyet yok.
          switch (widget.portfoySayilari) {
            final p? when widget.source == 'portfoy_limit' =>
              l.pwdPortfoyVeri(p.varlik, p.tur),
            _ => l.pwdPortfoySayi(1),
          },
          l.pwdPortfoyPremium,
        ),
      PaywallKarti.akis => (
          _KartRengi.amber,
          l.pwdAkisEtiket,
          l.pwdAkisBaslik,
          null,
          _Cubuklar(
              degerler: const [40, 62, 30, 74, 55, 82, 66, 96],
              vurgulu: 1,
              aralik: SandikSpace.sm,
              renk: _KartRengi.amber),
          l.prmAkisUcretsiz,
          l.prmAkisPremium,
        ),
      PaywallKarti.hacim => (
          _KartRengi.koyu,
          l.pwdHacimEtiket,
          l.pwdHacimBaslik,
          null,
          _Cubuklar(degerler: const [
            22, 30, 26, 35, 28, 24, 31, 27, 33, 29, //
            25, 30, 28, 26, 34, 27, 30, 29, 88, 64,
          ], vurgulu: 2, aralik: SandikSpace.xs, renk: _KartRengi.koyu),
          l.prmHacimUcretsiz,
          l.prmHacimPremium,
        ),
      PaywallKarti.not => (
          _KartRengi.krem,
          l.pwdNotEtiket,
          l.pwdNotBaslik,
          null,
          const _NotGorseli(),
          l.prmNotUcretsiz,
          l.prmNotPremium,
        ),
      // Ekran görüntüsünden maliyetle gelen kişi aynı kartta kendi
      // dokunduğu işi okur (Ar-Ge 26 Kas 1203 #3): görüntü cihazda okunur,
      // yapay zekâ değil; "yapay zekâ eşlesin" başlığı tıklananı
      // anlatmıyordu. Yeni kart türü yok, yalnız iki satır kaynağa göre.
      PaywallKarti.ekstre => (
          _KartRengi.yesil,
          l.pwdEkstreEtiket,
          widget.source == 'ekran_goruntusu'
              ? l.pwdEkstreGorselBaslik
              : l.pwdEkstreBaslik,
          null,
          _EkstreGorseli(renk: _KartRengi.yesil),
          null,
          widget.source == 'ekran_goruntusu'
              ? l.pwdEkstreGorselPremium
              : l.pwdEkstrePremium,
        ),
      // Ücretsiz satırı ücretsizde kalan zamanlı fiyat yüzeyi (sabah/akşam
      // özeti); Premium satırı sunucu sınırının kendisi (0188).
      PaywallKarti.saatli => (
          _KartRengi.koyu,
          l.pwdSaatliEtiket,
          l.pwdSaatliBaslik,
          null,
          _SaatGorseli(renk: _KartRengi.koyu),
          l.pwdSaatliUcretsiz,
          l.pwdSaatliPremium(
              SaatliBildirim.enFazlaVarlik, SaatliBildirim.enFazlaSaat),
        ),
    };
    return DesteKarti(
      zemin: renk.zemin,
      semantik: '$etiket. $baslik',
      // Kart sabit boylu bir vitrin (çizim + iki satır); 3.1× yazıda içerik
      // kartı aşıyordu. Yazı 1.3×te durur (paylaşım kartı emsali); kartın
      // tamamı ekran okuyucuya `semantik` ile okunur (Ar-Ge 20 Kas #5).
      child: _KartIcerik(
        renk: renk,
        etiket: etiket,
        rozet: rozet,
        baslik: baslik,
        gorsel: gorsel,
        ucretsiz: ucretsiz == null ? null : l.pwdUcretsiz(ucretsiz),
        premium: l.pwdPremium(premium),
      ),
    );
  }

  int get _ucretsizSeri => RemoteConfigService.instance.freeCompareSeries
      .clamp(1, kKarsilastirmaEnFazla);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.c;
    final t = context.t;
    final yillik = widget.yillik;
    final deneme = yillik ? widget.yillikDeneme : widget.aylikDeneme;
    final fiyat = yillik
        ? l.pwFiyatYillik(widget.fiyatYillik)
        : l.pwFiyatAylik(widget.fiyatAylik);
    final alt = switch ((yillik, deneme)) {
      (true, final int d) => l.pwdYillikDenemeAlt(d, widget.fiyatYillik),
      (false, final int d) => l.pwdAylikDenemeAlt(d, widget.fiyatAylik),
      (true, null) => widget.aylikKarsiligi == null
          ? l.pwdYillikAltSade
          : l.pwdYillikAlt(widget.aylikKarsiligi!),
      (false, null) => l.pwdAylikAlt,
    };
    final yan = SandikSpace.md;

    return Scaffold(
      backgroundColor: c.background,
      // `expand`: içerik ekrandan kısaysa (iPad, büyük telefon) kaydırma
      // görünümü içeriğe büzülüyor, alttaki abone ol çubuğu ekranın
      // ortasında asılı kalıyordu (Premium dengesi turu 5).
      body: Stack(
        fit: StackFit.expand,
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 184),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DesteBaslik(
                    onGeriYukle: widget.busy ? null : widget.onGeriYukle),
                const SizedBox(height: SandikSpace.lg),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: yan),
                  child: KartDestesi(
                    kartlar: _desteKartlari(context),
                    oncekiEtiketi: l.pwdOnceki,
                    sonrakiEtiketi: l.pwdSonraki,
                    ipucu: l.pwdIpucu,
                  ),
                ),
                const SizedBox(height: SandikSpace.md),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: yan),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PlanSekmeleri(yillik: yillik, onPlan: widget.onPlan),
                      const SizedBox(height: SandikSpace.smd),
                      // Fiyat tek satır (Premium dengesi turu, 29 Kas):
                      // rozet `Flexible`, fiyat `Expanded` iken satır ikiye
                      // bölünüyordu, fiyat yarı genişliğe düşüp "649,99₺/"
                      // ile alt satıra kayan "yıl"a ayrılıyor, "yıl" alt
                      // çubuğun altında kalıyordu. Şimdi rozet satırın en
                      // fazla üçte biri, fiyat kalanı alır; sığmazsa bölünmez,
                      // küçülür.
                      LayoutBuilder(
                        builder: (context, k) => Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  fiyat,
                                  maxLines: 1,
                                  style: t.displaySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: c.gold,
                                    letterSpacing: -0.5,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Büyük yazıda (3.1×) rozet fiyatı taşırmaz,
                            // sığacak kadar küçülür (Ar-Ge 20 Kas #5).
                            if (yillik && widget.oran != null) ...[
                              const SizedBox(width: SandikSpace.sm),
                              ConstrainedBox(
                                constraints:
                                    BoxConstraints(maxWidth: k.maxWidth / 3),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: SandikSpace.sm,
                                      vertical: SandikSpace.xs),
                                  decoration: BoxDecoration(
                                    color: c.gain,
                                    borderRadius: BorderRadius.circular(
                                        SandikRadius.sm),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      l.prmYillikTasarruf('${widget.oran}'),
                                      maxLines: 1,
                                      style: t.labelMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0,
                                          color: c.onStatus),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: SandikSpace.xs),
                      Text(alt,
                          style: t.bodySmall
                              ?.copyWith(color: c.text58, height: 1.4)),
                      // Aylık sekmesinde tasarruf rozeti gizleniyordu; aylığı
                      // seçen kişi yıllığın farkını hiç görmüyordu (Premium
                      // dengesi turu 6). Sayı yıllık rozetiyle aynı hesap
                      // (`oran`, uydurma yok); dokununca yıllığa geçer, ödeme
                      // başlatmaz.
                      if (!yillik && widget.oran != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            onPressed: () => widget.onPlan(true),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, SandikTouch.min),
                              padding: EdgeInsets.zero,
                              foregroundColor: c.gain,
                            ),
                            child: Text(
                              l.pwdYillikaGec('${widget.oran}'),
                              style: t.bodySmall?.copyWith(
                                  color: c.gain, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      if (deneme != null) ...[
                        const SizedBox(height: SandikSpace.smd),
                        DenemeCizelgesi(gun: deneme),
                      ],
                      const SizedBox(height: SandikSpace.smd),
                      // Varlık kartındaki "N varlık ücretsiz" ile aynı sayı:
                      // "takip her zaman ücretsiz" cümlesi sınırla
                      // çelişiyordu (paywall incelemesi, 2026-10-20).
                      _GuvenSatiri(
                          metin: l.pwdGuvenTakip(
                              RemoteConfigService.instance.freeAssetLimit)),
                      const SizedBox(height: SandikSpace.sm),
                      _GuvenSatiri(metin: l.pwdGuvenIptal),
                      const SizedBox(height: SandikSpace.md),
                      // Mağaza kuralı: yenileme/iptal, varsa deneme koşulu,
                      // Koşullar + Gizlilik bağlantıları satın alma ekranında.
                      Text(
                        [
                          widget.android
                              ? l.pwKosulAndroid
                              : l.subscriptionTerms,
                          if (deneme != null) l.pwDenemeKosul(deneme),
                        ].join(' '),
                        style:
                            t.bodySmall?.copyWith(color: c.text36, height: 1.5),
                      ),
                      const SizedBox(height: SandikSpace.sm),
                      Wrap(
                        spacing: SandikSpace.md,
                        children: [
                          _BelgeBaglantisi(
                              metin: l.termsOfUse, belge: YasalBelge.kosullar),
                          _BelgeBaglantisi(
                              metin: l.privacyPolicy,
                              belge: YasalBelge.gizlilik),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomBar(
              busy: widget.busy,
              etiket: deneme != null
                  ? l.pwDenemeDugme(deneme)
                  : (yillik ? l.pwdYillikAboneOl : l.pwdAylikAboneOl),
              onSubscribe: widget.onSatinAl,
              onRestore: widget.onGeriYukle,
              // Ödenecek tutar düğmenin altında hep görünür (Premium dengesi
              // turu 3): kısa ekranlarda (SE, 667 pt) gövdedeki fiyat
              // kaydırmadan görünmüyordu, kişi "abone ol"a fiyatı görmeden
              // basıyordu. Denemede "N gün ücretsiz, sonra …" satırı.
              fiyatSatiri: deneme != null ? alt : fiyat,
              // Geri yükle başlıkta; altta ikinci kez durmaz.
              geriYukleGoster: false,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Başlık: amber panel, kapat + geri yükle, slogan ve sandık ─────────────

class _DesteBaslik extends StatelessWidget {
  const _DesteBaslik({required this.onGeriYukle});

  final Future<void> Function()? onGeriYukle;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = context.t;
    final l = context.l10n;
    final ust = MediaQuery.paddingOf(context).top;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.amberFill,
        borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(SandikSpace.xl)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            SandikSpace.sm, ust + SandikSpace.sm, SandikSpace.sm, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  // Uygulamanın kendi "Kapat"ı (l10n); Material'in ipucu
                  // dil ayarından ayrı düşebiliyordu (Ar-Ge 20 Kas #6).
                  tooltip: l.close,
                  icon: Icon(Icons.close_rounded, color: c.onAmber),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    // İstek atan düğme: mağazaya sorarken etiketin yerinde
                    // gösterge (tek yükleniyor davranışı; Ar-Ge 20 Kas #4).
                    // Büyük yazıda etiket kırpılmaz, küçülür (#5).
                    child: SandikAsyncButton.kompakt(
                      tur: SandikAsyncTur.metin,
                      onPressed: onGeriYukle,
                      style: TextButton.styleFrom(foregroundColor: c.onAmber),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l.restorePurchase,
                            maxLines: 1,
                            style: t.titleSmall?.copyWith(
                                color: c.onAmber,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: SandikSpace.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Padding(
                      // Sağ pay: slogan sandık çizimine değmesin.
                      padding: const EdgeInsets.only(
                          right: SandikSpace.md, bottom: SandikSpace.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.sandikPremiumUpper,
                              style: t.labelMedium?.copyWith(
                                  color: c.onAmber,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: SandikSpace.sm),
                          // Slogan süs başlığıdır: büyük yazıda sandık
                          // çiziminin açılan kapağı metnin üstüne biniyordu
                          // (Premium dengesi turu 3). Bilgi taşıyan metinler
                          // ölçeklenmeye devam eder.
                          Text(l.pwdSlogan,
                              textScaler: MediaQuery.textScalerOf(context)
                                  .clamp(maxScaleFactor: 1.3),
                              style: t.headlineMedium?.copyWith(
                                  color: c.onAmber,
                                  fontWeight: FontWeight.w600,
                                  height: 1.15,
                                  letterSpacing: -0.6)),
                        ],
                      ),
                    ),
                  ),
                  // Ortak çizim (`sandik_cizimi.dart`); paywall'daki ilk
                  // hâli birebir: amber zemin, açılarak gelir, dokununca
                  // açılır/kapanır.
                  const SandikCizimi(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Plan sekmesi, deneme çizelgesi, güven satırı ──────────────────────────

class _PlanSekmeleri extends StatelessWidget {
  const _PlanSekmeleri({required this.yillik, required this.onPlan});

  final bool yillik;
  final ValueChanged<bool> onPlan;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = context.l10n;
    // `goz_alici` (seçici denetimi 2026-10-12): plan seçimi bir mod; tüm
    // uygulamadaki kayan segment. Dolu amber burada fiyat kartıyla ve
    // satın al düğmesiyle yarışıyordu; vurgu satın al düğmesinde kalır.
    if (RemoteConfigService.instance.gozAlici) {
      return SandikSegment(
        adet: 2,
        secili: yillik ? 0 : 1,
        onSec: (i) => onPlan(i == 0),
        yukseklik: SandikTouch.min + SandikSpace.sm,
        icBosluk: SandikSpace.xs,
        metinStili: context.t.titleSmall,
        oge: (_, i, __) => Text(i == 0 ? l.planYearly : l.planMonthly),
      );
    }
    Widget sekme(String metin, bool secili, bool deger) => Expanded(
          child: Semantics(
            button: true,
            selected: secili,
            child: SandikTappable(
              soluk: true,
              haptic: SandikHaptic.none,
              onTap: () => onPlan(deger),
              scale: 0.98,
              child: AnimatedContainer(
                duration: SandikMotion.stateOf(context),
                curve: SandikMotion.enter,
                height: SandikTouch.min,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      secili ? c.amberFill : c.amberFill.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(SandikOlcu.rozet),
                ),
                child: Text(metin,
                    style: context.t.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: secili ? c.onAmber : c.text58)),
              ),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(SandikSpace.xs),
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(SandikRadius.md),
        border: Border.all(color: c.hairline),
      ),
      child: Row(
        children: [
          sekme(l.planYearly, yillik, true),
          const SizedBox(width: SandikSpace.xs),
          sekme(l.planMonthly, !yillik, false),
        ],
      ),
    );
  }
}

/// Deneme zaman çizelgesi: bugün her şey açık, (N−2). gün hatırlatırız,
/// N. gün ilk ödeme. Yalnız mağaza bir deneme döndürdüyse çizilir.
///
/// Hatırlatma düğümü (Ar-Ge 14 Kas #3, #5): `DenemeHatirlatici` bitişten
/// [denemeHatirlatmaOnce] önce yerel bildirim kurar; gün sabit "5" değil,
/// deneme süresinden türetilir. Süre hatırlatmaya yer bırakmıyorsa
/// (≤ 2 gün) düğüm yok: kurulmayacak hatırlatma vaat edilmez.
///
/// Büyük yazıda (Dynamic Type) üç hücre yan yana sığmaz, "Hatırlatırız"
/// harf harf kırılırdı: ölçek eşiği aşılınca hücreler alt alta dizilir.
/// Açık (public) çünkü paywall teklifi mağazadan gelir ve testte yoktur;
/// çizelge doğrudan test edilir.
class DenemeCizelgesi extends StatelessWidget {
  const DenemeCizelgesi({super.key, required this.gun});

  final int gun;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = context.t;
    final l = context.l10n;
    final hatirlatmaGunu = gun - denemeHatirlatmaOnce.inDays;
    final dikey = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    Widget hucre(String ust, String alt) {
      final icerik = Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: SandikSpace.smd, vertical: SandikSpace.smd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ust,
                style: t.labelMedium?.copyWith(
                    color: c.amberText, fontWeight: FontWeight.w600)),
            const SizedBox(height: SandikSpace.xs),
            Text(alt,
                style: t.bodyMedium
                    ?.copyWith(color: c.text90, fontWeight: FontWeight.w600)),
          ],
        ),
      );
      return dikey ? icerik : Expanded(child: icerik);
    }

    final hucreler = [
      hucre(l.pwdBugun, l.pwdHerSeyAcik),
      if (hatirlatmaGunu >= 1) hucre(l.pwdGun(hatirlatmaGunu), l.pwdHatirlatiriz),
      hucre(l.pwdGun(gun), l.pwdIlkOdeme),
    ];
    final ayrac = dikey
        ? Divider(height: 1, thickness: 1, color: c.hairline)
        : VerticalDivider(width: 1, thickness: 1, color: c.hairline);
    final dizili = [
      for (var i = 0; i < hucreler.length; i++) ...[
        if (i > 0) ayrac,
        hucreler[i],
      ],
    ];
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SandikRadius.md),
        border: Border.all(color: c.hairline),
      ),
      child: dikey
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch, children: dizili)
          : IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: dizili),
            ),
    );
  }
}

class _GuvenSatiri extends StatelessWidget {
  const _GuvenSatiri({required this.metin});

  final String metin;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.check_rounded, size: 18, color: context.c.gain),
        const SizedBox(width: SandikSpace.smd),
        Expanded(
          child: Text(metin,
              style: context.t.bodyMedium?.copyWith(color: context.c.text90)),
        ),
      ],
    );
  }
}

// ── Kart içeriği ve görselleri ────────────────────────────────────────────

class _KartIcerik extends StatelessWidget {
  const _KartIcerik({
    required this.renk,
    required this.etiket,
    required this.rozet,
    required this.baslik,
    required this.gorsel,
    required this.ucretsiz,
    required this.premium,
  });

  final _KartRengi renk;
  final String etiket;
  final String? rozet;
  final String baslik;
  final Widget gorsel;
  final String? ucretsiz;
  final String premium;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3, child: Builder(builder: _icerik));

  Widget _icerik(BuildContext context) {
    final t = context.t;
    final kucuk = t.bodySmall
        ?.copyWith(color: renk.metin, fontWeight: FontWeight.w700, height: 1.3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(etiket,
                  style: t.labelMedium?.copyWith(
                      color: renk.vurgu,
                      fontWeight: FontWeight.w600)),
            ),
            if (rozet != null)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: SandikSpace.sm, vertical: SandikSpace.xs),
                decoration: BoxDecoration(
                  color: renk.metin.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(SandikRadius.sm),
                ),
                child: Text(rozet!,
                    style: t.labelMedium?.copyWith(
                        color: renk.metin, fontWeight: FontWeight.w700)),
              ),
          ],
        ),
        const SizedBox(height: SandikSpace.smd),
        Text(baslik,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: t.headlineMedium?.copyWith(
                color: renk.metin,
                fontWeight: FontWeight.w600,
                height: 1.1,
                letterSpacing: -0.3)),
        const SizedBox(height: SandikSpace.smd),
        Expanded(
          child: LayoutBuilder(
            builder: (context, k) => Align(
              alignment: Alignment.bottomCenter,
              // Çizim 84 pt'den kısaysa kendi içinde taşar; metin uzayınca
              // yer 84'ün altına düşerse çizim oranıyla küçülür.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  height: k.maxHeight.clamp(84.0, 100.0).toDouble(),
                  width: k.maxWidth,
                  child: gorsel,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: SandikSpace.smd),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (ucretsiz != null)
              Expanded(
                child: Text(ucretsiz!,
                    maxLines: 4, overflow: TextOverflow.ellipsis, style: kucuk),
              ),
            const SizedBox(width: SandikSpace.smd),
            Expanded(
              child: Text(premium,
                  textAlign: TextAlign.end,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: kucuk?.copyWith(color: renk.vurgu)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Çubuk grafik (temsilî; veri değil). Son [vurgulu] çubuk vurgulanır.
class _Cubuklar extends StatelessWidget {
  const _Cubuklar({
    required this.degerler,
    required this.vurgulu,
    required this.aralik,
    required this.renk,
  });

  final List<double> degerler;
  final int vurgulu;
  final double aralik;
  final _KartRengi renk;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, k) {
      final h = k.maxHeight.isFinite ? k.maxHeight : 100.0;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < degerler.length; i++) ...[
            if (i > 0) SizedBox(width: aralik),
            Expanded(
              child: Container(
                height: h * degerler[i] / 100,
                decoration: BoxDecoration(
                  color:
                      i >= degerler.length - vurgulu ? renk.vurgu : renk.soluk,
                  borderRadius: BorderRadius.circular(SandikSpace.xs),
                ),
              ),
            ),
          ],
        ],
      );
    });
  }
}

class _VarlikGorseli extends StatelessWidget {
  const _VarlikGorseli({required this.sinir, this.sayi, required this.renk});

  final int sinir;

  /// Kullanıcının bugünkü sayısı; bilinmiyorsa null (kesir yazılmaz, çubuk
  /// dolu çizilmez: eskiden herkese "10 / 10" gösteriyordu).
  final int? sayi;
  final _KartRengi renk;

  @override
  Widget build(BuildContext context) {
    final stil = context.t.bodyMedium
        ?.copyWith(color: renk.metin, fontWeight: FontWeight.w700);
    final oran = sayi == null || sinir <= 0
        ? 1.0
        : (sayi! / sinir).clamp(0.0, 1.0).toDouble();
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          children: [
            Expanded(child: Text(context.l10n.pwdVarlikCubuk, style: stil)),
            Text(sayi == null ? '$sinir' : '$sayi / $sinir',
                style: stil?.copyWith(color: renk.vurgu)),
          ],
        ),
        const SizedBox(height: SandikSpace.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(SandikOlcu.nokta),
          child: SizedBox(
            height: 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: renk.soluk),
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: oran,
                  child: ColoredBox(color: renk.vurgu),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Saat çubukları: seçtiğin iki saat (11 ve 15) yüksek.
class _SaatGorseli extends StatelessWidget {
  const _SaatGorseli({required this.renk});

  final _KartRengi renk;

  @override
  Widget build(BuildContext context) {
    final stil = context.t.labelSmall
        ?.copyWith(color: renk.metin, fontWeight: FontWeight.w700);
    return LayoutBuilder(builder: (context, k) {
      final h = (k.maxHeight.isFinite ? k.maxHeight : 100.0) - 18;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var s = 10; s <= 18; s++) ...[
            if (s > 10) const SizedBox(width: SandikSpace.xs),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: math.max(0, h * (s == 11 || s == 15 ? 0.8 : 0.3)),
                    decoration: BoxDecoration(
                      color: s == 11 || s == 15 ? renk.vurgu : renk.soluk,
                      borderRadius: BorderRadius.circular(SandikSpace.xs),
                    ),
                  ),
                  const SizedBox(height: SandikSpace.xs),
                  Text('$s', style: stil, maxLines: 1),
                ],
              ),
            ),
          ],
        ],
      );
    });
  }
}

/// Karşılaştırma çizgileri (temsilî): iki seçili seri koyu, kilitli iki
/// seri soluk.
class _CizgiGorseli extends StatelessWidget {
  const _CizgiGorseli({required this.renk});

  final _KartRengi renk;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _CizgiBoyasi(
          ana: SandikPalette.light.gain,
          ikinci: SandikPalette.dark.amberFill,
          soluk: renk.soluk,
        ),
      );
}

class _CizgiBoyasi extends CustomPainter {
  const _CizgiBoyasi(
      {required this.ana, required this.ikinci, required this.soluk});

  final Color ana;
  final Color ikinci;
  final Color soluk;

  static const _seriler = [
    [80.0, 72, 60, 64, 40, 34, 20],
    [85.0, 80, 78, 66, 62, 50, 44],
    [90.0, 88, 82, 84, 74, 70, 66],
    [70.0, 74, 76, 72, 78, 74, 80],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var s = 0; s < _seriler.length; s++) {
      final noktalar = _seriler[s];
      final yol = Path();
      for (var i = 0; i < noktalar.length; i++) {
        final x = size.width * i / (noktalar.length - 1);
        final y = size.height * noktalar[i] / 100;
        i == 0 ? yol.moveTo(x, y) : yol.lineTo(x, y);
      }
      canvas.drawPath(
        yol,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = switch (s) { 0 => ana, 1 => ikinci, _ => soluk },
      );
    }
  }

  @override
  bool shouldRepaint(_CizgiBoyasi old) =>
      old.ana != ana || old.ikinci != ikinci || old.soluk != soluk;
}

/// Mum grafik + iki EMA (temsilî): yükselen mum yeşil, düşen kırmızı;
/// EMA50 yeşil, EMA200 kırmızı çizgi — uygulamadaki grafikle aynı renk
/// anlamı (`grafik_katmanlari.dart`). Koyu kartta okunsun diye koyu palet.
class _MumGorseli extends StatelessWidget {
  const _MumGorseli();

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _MumBoyasi(
          artis: SandikPalette.dark.gain,
          dusus: SandikPalette.dark.loss,
        ),
      );
}

class _MumBoyasi extends CustomPainter {
  const _MumBoyasi({required this.artis, required this.dusus});

  final Color artis;
  final Color dusus;

  // (açılış, kapanış, en yüksek, en düşük); 0 üst, 100 alt.
  static const _mumlar = [
    (88.0, 70.0, 62.0, 96.0),
    (70.0, 80.0, 64.0, 90.0),
    (80.0, 58.0, 50.0, 84.0),
    (58.0, 66.0, 52.0, 76.0),
    (66.0, 42.0, 34.0, 70.0),
    (42.0, 50.0, 36.0, 60.0),
    (50.0, 30.0, 22.0, 54.0),
    (30.0, 38.0, 24.0, 46.0),
    (38.0, 12.0, 4.0, 42.0),
  ];
  static const _ema50 = <double>[86, 80, 74, 68, 60, 54, 46, 40, 30];
  static const _ema200 = <double>[96, 93, 89, 85, 81, 77, 72, 68, 63];

  @override
  void paint(Canvas canvas, Size size) {
    final n = _mumlar.length;
    final adim = size.width / n;
    double y(double v) => size.height * v / 100;
    double x(int i) => adim * (i + 0.5);

    for (final (seri, renk) in [(_ema200, dusus), (_ema50, artis)]) {
      final yol = Path();
      for (var i = 0; i < seri.length; i++) {
        i == 0 ? yol.moveTo(x(i), y(seri[i])) : yol.lineTo(x(i), y(seri[i]));
      }
      canvas.drawPath(
        yol,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = renk.withValues(alpha: 0.75),
      );
    }

    for (var i = 0; i < n; i++) {
      final (ac, kap, yuk, dus) = _mumlar[i];
      // Ekran koordinatı ters: kapanış yukarıdaysa (küçük sayı) yükseliş.
      final renk = kap < ac ? artis : dusus;
      final boya = Paint()..color = renk;
      canvas.drawLine(
        Offset(x(i), y(yuk)),
        Offset(x(i), y(dus)),
        boya..strokeWidth = 2,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x(i) - adim * 0.28, y(ac < kap ? ac : kap),
              x(i) + adim * 0.28, y(ac < kap ? kap : ac)),
          const Radius.circular(2),
        ),
        boya,
      );
    }
  }

  @override
  bool shouldRepaint(_MumBoyasi old) =>
      old.artis != artis || old.dusus != dusus;
}

class _OrtakGorseli extends StatelessWidget {
  const _OrtakGorseli({required this.renk});

  final _KartRengi renk;

  @override
  Widget build(BuildContext context) {
    final zeminler = [
      renk.vurgu,
      renk.metin,
      renk.metin.withValues(alpha: 0.18),
      renk.metin.withValues(alpha: 0.18),
    ];
    final ikonlar = [
      SandikPalette.dark.onAmber,
      SandikPalette.dark.onAmber,
      renk.metin,
      renk.metin,
    ];
    return Align(
      alignment: Alignment.bottomLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomLeft,
        child: Row(
          children: [
            for (var i = 0; i < 4; i++)
              Align(
                widthFactor: i == 3 ? 1 : 0.78,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Color.alphaBlend(zeminler[i], renk.zemin),
                    shape: BoxShape.circle,
                    border: Border.all(color: renk.zemin, width: 3),
                  ),
                  child:
                      Icon(Icons.person_rounded, color: ikonlar[i], size: 28),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NotGorseli extends StatelessWidget {
  const _NotGorseli();

  @override
  Widget build(BuildContext context) {
    const a = SandikPalette.light;
    final l = context.l10n;
    final stil = context.t.bodyMedium?.copyWith(height: 1.45, color: a.text90);
    return Container(
      padding: const EdgeInsets.all(SandikSpace.smd),
      decoration: BoxDecoration(
        color: a.background,
        borderRadius: BorderRadius.circular(SandikRadius.md),
      ),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(
              text: l.pwdNotIlk,
              style: stil?.copyWith(fontWeight: FontWeight.w600)),
          TextSpan(
              text: l.pwdNotDevam,
              style: stil?.copyWith(color: a.text90.withValues(alpha: 0.3))),
        ]),
        overflow: TextOverflow.fade,
      ),
    );
  }
}

/// Yıllık rapor kartı: üç satırlık belge — sol etiket, sağ tutar sütunu.
class _BelgeGorseli extends StatelessWidget {
  const _BelgeGorseli({required this.renk});

  final _KartRengi renk;

  @override
  Widget build(BuildContext context) {
    Widget cubuk(double oran, Color c) => FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: oran,
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(SandikSpace.xs),
            ),
          ),
        );
    Widget satir(double sol, double sag) => Padding(
          padding: const EdgeInsets.symmetric(vertical: SandikSpace.xs),
          child: Row(
            children: [
              Expanded(flex: 3, child: cubuk(sol, renk.soluk)),
              const SizedBox(width: SandikSpace.smd),
              Expanded(flex: 2, child: cubuk(sag, renk.vurgu)),
            ],
          ),
        );
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [satir(0.9, 0.7), satir(0.6, 0.5), satir(0.8, 0.9)],
    );
  }
}

/// Fon X-Ray kartı: üç yığılmış çubuk (iki fonun içi ve portföyün
/// toplamı). Oranlar temsilîdir, gerçek veri değil — öteki kart
/// görselleri gibi yalnız biçimi anlatır.
class _YiginGorseli extends StatelessWidget {
  const _YiginGorseli({required this.renk});

  final _KartRengi renk;

  @override
  Widget build(BuildContext context) {
    final tonlar = [
      renk.vurgu,
      renk.vurgu.withValues(alpha: 0.6),
      renk.vurgu.withValues(alpha: 0.3),
      renk.soluk,
    ];
    Widget satir(List<int> paylar) => Padding(
          padding: const EdgeInsets.symmetric(vertical: SandikSpace.xs),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(SandikSpace.xs),
            child: SizedBox(
              height: SandikSpace.smd,
              // `stretch`: çocuksuz ColoredBox gevşek yükseklikte 0 boy
              // alıyordu; X-Ray kartının görseli hiç çizilmiyordu (29 Kas).
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < paylar.length; i++)
                    Expanded(
                      flex: paylar[i],
                      child: ColoredBox(color: tonlar[i % tonlar.length]),
                    ),
                ],
              ),
            ),
          ),
        );
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        satir(const [62, 18, 12, 8]),
        satir(const [20, 45, 25, 10]),
        satir(const [38, 30, 20, 12]),
      ],
    );
  }
}

class _EkstreGorseli extends StatelessWidget {
  const _EkstreGorseli({required this.renk});

  final _KartRengi renk;

  @override
  Widget build(BuildContext context) {
    Widget satir(double oran, bool tamam) => Padding(
          padding: const EdgeInsets.symmetric(vertical: SandikSpace.xs),
          child: Row(
            children: [
              Expanded(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: oran,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: renk.soluk,
                      borderRadius: BorderRadius.circular(SandikSpace.xs),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: SandikSpace.smd),
              Icon(tamam ? Icons.check_circle_rounded : Icons.auto_awesome,
                  size: 18, color: renk.vurgu),
            ],
          ),
        );
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [satir(0.9, true), satir(0.7, true), satir(0.8, false)],
    );
  }
}
