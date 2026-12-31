/// Sürüm notları — "Yenilikler" ekranının TEK kaynağı.
///
/// **Neden uygulama içi sabit (Remote Config ya da Supabase değil):** yeni
/// sürüm zaten yeni bir derleme demektir, yani notu uzaktan güncelleyebilmenin
/// bir karşılığı yok. Buna karşılık uygulama içi liste çevrimdışı çalışır,
/// test edilebilir ve i18n'e girer. Uzak kaynak seçilseydi ağı olmayan
/// kullanıcı güncelleme sonrası boş ekran görürdü.
///
/// ## Yeni sürüm çıkarırken
/// 1. Listenin BAŞINA yeni bir [SurumNotu] ekle (en yeni önce).
/// 2. [surum] alanı `pubspec.yaml`'daki sürümle AYNI olmalı — build numarası
///    (`+7`) olmadan. Eşleşmezse not hiç gösterilmez (bkz. `SurumNotuService`).
///
///    ⚠️ Sürümü `pubspec.yaml`'da ELLE bump ETME: fastlane bunu CI'da yapar
///    (bkz. `YAPMAN_GEREKENLER` / TestFlight akışı). Buraya YAYINLANACAK
///    sürümü yaz; pubspec o değere CI'da ulaşır. `surum_notu_test.dart`
///    biçimi denetler ama pubspec eşitliğini denetleyemez — çünkü doğru
///    değer henüz pubspec'te değildir.
/// 3. Kullanıcının fark edeceği şeyleri yaz; "refactor", "bağımlılık
///    güncellendi" gibi maddeler buraya girmez — onlar CHANGELOG'un işi.
/// 4. Özellik uygulamanın ANA yüzeylerinden birini değiştiriyorsa
///    [onemli] işaretle: hem Yenilikler otomatik açılır hem de tanıtım
///    turuna girmeye adaydır (bkz. `onboarding_screen.dart`).
library;

/// Tek bir yenilik maddesi.
class Yenilik {
  const Yenilik({
    required this.baslik,
    required this.aciklama,
    this.ikon = YenilikIkonu.genel,
    this.bayrak,
  });

  /// Remote Config bayrağı: verilirse madde YALNIZ bayrak açıkken görünür
  /// (2026-10-05, Balina radarı). Bayrak arkasındaki özellik derlemeyle
  /// birlikte gelir ama kapalıdır; notu bayraksız yazmak kullanıcıya
  /// göremeyeceği bir şeyi anlatmak olurdu.
  final String? bayrak;

  final String baslik;
  final String aciklama;

  /// Satırın ikonu. Varsayılan [YenilikIkonu.genel].
  ///
  /// **Neden enum, neden `IconData` değil:** sabit listeye `IconData`
  /// yazmak ikon tree-shake'ini bozar (derleme `--no-tree-shake-icons`
  /// ister, uygulama boyutu büyür). Kod noktasından `IconData` üretmek de
  /// aynı sorunu doğuruyor ("codePoint must be a constant"). Enum, ikonu
  /// gösterim katmanındaki sabit bir `switch`'e bağlar — hem tree-shake
  /// çalışır hem de sürüm notu yazarken ikon seçimi sınırlı ve tutarlı
  /// kalır.
  final YenilikIkonu ikon;
}

/// Yenilik satırında kullanılabilecek ikonlar.
///
/// Liste kasıtlı olarak kısa: her yeniliğe ayrı bir ikon aramak, sürüm
/// notunu yazma maliyetini artırır ve görsel tutarlılığı bozar.
enum YenilikIkonu {
  /// Varsayılan — özel bir karşılığı olmayan yenilik.
  genel,
  bildirim,
  grafik,
  para,
  liste,
  ayar,
  guvenlik,
}

/// Bir sürümün notu.
class SurumNotu {
  const SurumNotu({
    required this.surum,
    required this.tarih,
    required this.yenilikler,
    this.onemli = false,
    this.baslik,
  });

  /// `pubspec.yaml` sürümü, build numarası OLMADAN: '1.2.0'.
  final String surum;

  /// Yayın tarihi — 'Eylül 2026' gibi okunur biçim, kullanıcıya gösterilir.
  final String tarih;

  /// Sürümün tek cümlelik başlığı. null → jenerik başlık kullanılır.
  final String? baslik;

  /// Ana yüzeyleri değiştiren sürüm mü?
  ///
  /// `true` → güncelleme sonrası Yenilikler ekranı KENDİLİĞİNDEN açılır.
  /// `false` → yalnızca Ayarlar'dan bakılır (yama sürümleri).
  ///
  /// Her sürümde otomatik açmak, iki satırlık bir düzeltme için kullanıcının
  /// önüne modal koymak demekti; üçüncü seferde kapatılan bir şeye dönerdi.
  final bool onemli;

  final List<Yenilik> yenilikler;
}

/// Sürüm notları — **en yeni önce**.
///
/// Sıra önemli: `SurumNotuService` "kullanıcının en son gördüğü sürümden
/// bu yana çıkanlar"ı bu listeden baştan itibaren toplar.
const List<SurumNotu> surumNotlari = [
  SurumNotu(
    surum: '1.1.13',
    tarih: 'Aralık 2026',
    // Yama (2026-12-30): TestFlight hattı 29 Ara'da sürümü 1.1.13'e çekti
    // (d39d21b, CI atlanarak); not yokken surum_notu_test her PR'da kırmızı.
    // Kapsam 1.1.12 notundan sonra main'e girip kullanıcının gördükleri.
    // Dışarıda: kayıt formu düzeltmesi (#488; yeni kurulumda not gösterilmez).
    baslik: 'Daha okunaklı ekranlar',
    yenilikler: [
      // #486
      Yenilik(
        baslik: 'Yazılar ve düğmeler büyüdü',
        aciklama: 'En küçük yazılar büyüdü, boşluklar her ekranda aynı oldu. '
            'Yazı boyutunu büyüttüğünde düğmelerin yazısı artık kesilmez.',
        ikon: YenilikIkonu.ayar,
      ),
      // #487
      Yenilik(
        baslik: 'Seçili seçenek hep görünür',
        aciklama: 'Yana kayan seçenek satırlarında seçtiğin seçenek ekran '
            'açılınca tam görünür.',
        ikon: YenilikIkonu.liste,
      ),
    ],
  ),
  SurumNotu(
    surum: '1.1.12',
    tarih: 'Aralık 2026',
    // Yama (2026-12-11): pubspec CI'da 1.1.12'ye çıktı; kapsam #477 ve
    // #480 (görünürlük paketleri 3-4). Yalnız kullanıcının gördüğü iki iş;
    // ölçüm olayları ve test dışarıda.
    baslik: 'Premium ekranında küçük iyileştirmeler',
    yenilikler: [
      // #477
      Yenilik(
        baslik: 'Premium ekranı ayın işini öne alır',
        aciklama: 'Ocak\'ta portföy yorumu, Şubat ve Mart\'ta gerçekleşen kâr '
            'raporu, Nisan ve Mayıs\'ta temettü takvimi ilk sırada.',
        ikon: YenilikIkonu.liste,
      ),
      // #480
      Yenilik(
        baslik: 'Örnek portföyde Premium',
        aciklama: 'Örnek portföyde Premium\'a dokununca önce hesap açmanı '
            'isteriz; Premium hesabına bağlanır, telefon değiştirsen de '
            'seninle gelir.',
        ikon: YenilikIkonu.guvenlik,
      ),
    ],
  ),
  SurumNotu(
    surum: '1.1.11',
    tarih: 'Aralık 2026',
    onemli: true,
    // Sürüm kararı (2026-12-10, yasin "sandığa yeni sürüm çık, notları doldur"):
    // pubspec 1.1.11+7; kapsam 1.1.10'dan (3cd6ff0) sonra main'e girenler,
    // PR başlıklarından (uydurma yok, 6 madde sınırı). Bayrak arkasındakiler
    // (Fon X-Ray KAP katmanı) ve yalnız iç düzeltmeler dışarıda.
    baslik: 'Göstergelerinden bildirim al',
    yenilikler: [
      // #445, #447, #463
      Yenilik(
        baslik: 'Göstergelerinden bildirim al',
        aciklama: 'Artık her varlığın için RSI, MACD gibi göstergelerle ya da '
            'kendi Pine kodunla bildirim kurabilirsin. Varlığın sayfasındaki '
            'zilden ya da grafikteki ƒx göstergenden kur; göstergenin '
            'periyodunu seçebilirsin.',
        ikon: YenilikIkonu.bildirim,
      ),
      // #448
      Yenilik(
        baslik: 'Portföyünde olmayan varlığa da alarm',
        aciklama: 'Portföyünde ya da takip listende olmayan bir varlığın '
            'sayfasında da zile dokunup alarm kurabilirsin.',
        ikon: YenilikIkonu.bildirim,
      ),
      // #462, #473
      Yenilik(
        baslik: 'Saatli bildirim ve alarmlarda Geri al',
        aciklama: 'Saatli bildirimde seçtiğin saat kaydedilir. Bir bildirimi '
            'ya da alarmı silince Geri al ile hemen döndürebilirsin.',
        ikon: YenilikIkonu.ayar,
      ),
      // #459
      Yenilik(
        baslik: 'Hedef sayfası',
        aciklama: 'Hedefin için kayıtlı bitiş günü sayfada yazar, sildiğin '
            'hedefi Geri al ile döndürebilirsin.',
        ikon: YenilikIkonu.liste,
      ),
      // #468
      Yenilik(
        baslik: 'Aylık rapor PDF\'i',
        aciklama: 'Aylık raporun PDF düğmesi sayfanın sonuna taşındı ve PDF '
            'görünümü düzeldi.',
        ikon: YenilikIkonu.grafik,
      ),
      // #460
      Yenilik(
        baslik: 'Şifre sıfırlama',
        aciklama: 'Şifreni sıfırlayınca doğrudan giriş yapmış olursun. Kod '
            'gelmediyse yeniden gönderebilirsin.',
        ikon: YenilikIkonu.guvenlik,
      ),
    ],
  ),
  SurumNotu(
    surum: '1.1.10',
    tarih: 'Kasım 2026',
    // TestFlight hattı 19 Kas'ta sürümü 1.1.10'a çekti (76859d0, CI atlanarak);
    // not yazılmadığı için surum_notu_test her PR'da kırmızıydı. Kapsam:
    // 1.1.9 notundan (64e60b0, 11 Kas) sonra main'e girenler, git geçmişinden
    // (koordinatör 19 Kas: uydurma yok, en fazla 6 madde). Yama sürümü:
    // yalnız Ayarlar'da. Ücretsiz maddeler önce; Premium maddeleri
    // `paywall_enabled` bayrağıyla (1.1.9 ile aynı gerekçe).
    // Bilerek dışarıda: kayıt e-posta yazım önerisi (yeni kurulumda not
    // gösterilmez), Profil/Portföy tek seferde çizilir (fark edilen ama
    // anlatılacak bir öğe değil), abonelik hatırlatmaları (yalnız deneme
    // kullanıcısında, kendi anında söylüyor). 6 madde sınırı.
    yenilikler: [
      // 9985e14 (#353): ZekatProfilSatiri, ücretsiz, bayraksız, hep görünür.
      Yenilik(
        baslik: 'Zekât hesabı',
        aciklama: 'Profil\'deki Zekât hesabı satırı portföyünden Diyanet '
            'ölçüsüyle tahmini zekâtı hesaplar. Bir yıl henüz dolmadıysa '
            'hangi gün dolacağını yazar.',
      ),
      // 9985e14 (#353): Hareketler uzun bas → çoklu seçim, toplu sil, Geri
      // al. Hareketle açılan şey anlatılmazsa bulunmuyor (1.1.7 gerekçesi).
      Yenilik(
        baslik: 'Hareketleri toplu sil',
        aciklama: 'Hareketler\'de bir satıra uzun bas, diğerlerini dokunarak '
            'seç ve hepsini birden sil. Silindikten sonra birkaç saniye '
            'Geri al düğmesi durur.',
        ikon: YenilikIkonu.liste,
      ),
      // 1d19e2b (#392): Face ID'li ve Face ID'siz aynı açılış karesi.
      Yenilik(
        baslik: 'Sade açılış',
        aciklama: 'Uygulama açılırken ekranın ortasında yalnız sandık işareti '
            'görünür. Face ID açıksa istem aynı karenin üstünde çıkar, '
            'ayrı bir kilit sayfası açılmaz.',
      ),
      // f45b0fc (#384) + eb0d486 (#393). coklu_portfoy varsayılanı 15 Kas'ta
      // açıldı; madde yalnız Premium görünürken.
      Yenilik(
        bayrak: 'paywall_enabled',
        baslik: 'Birden fazla portföy',
        aciklama: 'Portföy sekmesindeki Yeni portföy satırıyla ayrı '
            'portföyler açarsın. Her birinin kendi hedefi, toplamdaki payı '
            've kâr/zararı görünür. Premium ile.',
        ikon: YenilikIkonu.liste,
      ),
      // 0b283a8 (#389): AdaTutarGizleIntent; yalnız Premium oturumda.
      Yenilik(
        bayrak: 'paywall_enabled',
        baslik: 'Dinamik Ada\'da tutarı gizle',
        aciklama: 'Genişletilmiş Dinamik Ada\'daki düğmeyle tutarı tek '
            'dokunuşla gizler ya da gösterirsin. Kilit ekranı kartı da aynı '
            'seçime uyar. Premium ile.',
        ikon: YenilikIkonu.bildirim,
      ),
      // f0c42d0 (#373) + 6bb875b (#351): iOS 26'da paylaşım hatası ve uzun
      // geçmişte PDF'in hiç üretilmemesi düzeldi. Döküm Raporlar'da, Premium.
      Yenilik(
        bayrak: 'paywall_enabled',
        baslik: 'Portföy dökümü paylaşımı düzeldi',
        aciklama: 'Raporlar\'daki portföy dökümü PDF ve Excel olarak hatasız '
            'paylaşılır. İşlem geçmişi uzun olan hesaplarda da PDF oluşur. '
            'Premium ile.',
        ikon: YenilikIkonu.grafik,
      ),
    ],
  ),
  SurumNotu(
    surum: '1.1.9',
    tarih: 'Kasım 2026',
    // TestFlight hattı 10 Kas'ta sürümü 1.1.9'a çekti (479290a); not
    // yazılmadığı için 1.1.9 kullanıcısı hiçbir şey görmüyordu (Ar-Ge 11 Kas
    // 17:04 #1). Kapsam: o kesimden sonra main'e girenler + wt-e dalı.
    // Yama sürümü: yalnız Ayarlar'da. Ücretsiz maddeler önce; Premium
    // maddeleri `paywall_enabled` bayrağıyla, çünkü paywall kapalıyken iki
    // kart da ekranda yok (premiumOzellikleriGorunurProvider).
    // Bilerek dışarıda: PDF rapor sadeleşmesi (rapor zaten Premium, 1.1.8
    // notu "raporuna özet" maddesiyle anlattı) ve tek "Vazgeç" (düğme adı
    // birleşmesi, kullanıcının arayacağı bir şey değil). 6 madde sınırı.
    yenilikler: [
      // de5361a + 2f26b9a: ortak TarihCipleri. Hızlı Al'da yalnız Bugün ·
      // Dün var; son iş günü çipi gün adıyla ("Cuma") görünür, bu yüzden
      // metin "son iş günü" der, etiketi taklit etmez.
      Yenilik(
        baslik: 'Geçmiş tarihli işlem tek dokunuşla',
        aciklama: 'Varlık eklerken işlem tarihini Bugün, Dün ya da son iş '
            'günü çipiyle seçersin; takvim yalnız başka bir gün için açılır. '
            'Hızlı alım ve satışta da Bugün ve Dün çipleri var. Dünü '
            'seçersen fiyat o günün kapanışıyla dolar.',
        ikon: YenilikIkonu.liste,
      ),
      // 72dee76: ücretsiz, bayraksız. Değer varlık sayfasının 52 hafta
      // satırıyla aynı seriden; TL dışı varlıkta çip çıkmaz.
      Yenilik(
        baslik: 'Alarmı 52 haftanın zirvesine kur',
        aciklama: 'Varlık sayfasından alarm kurarken "52 hafta zirvesi" ve '
            '"52 hafta dibi" çipleri hedefi tek dokunuşla doldurur.',
        ikon: YenilikIkonu.bildirim,
      ),
      // #346 "Varlık başlığı ve fiyatı: uzun bas → kodu/fiyatı kopyala".
      // Görünür yeni öğe yok; hareketle açılan şey anlatılmazsa bulunmuyor
      // (1.1.7 notunun gerekçesi).
      Yenilik(
        baslik: 'Kodu ve fiyatı kopyala',
        aciklama: 'Varlık sayfasında başlığa ya da büyük fiyata uzun bas. '
            'Kodu ya da fiyatı ekranda yazdığı gibi panoya alırsın.',
      ),
      // 782490a: yasin TestFlight 11 Kas "grafik hopluyor". Düzeltme ama
      // her gün dokunulan yüzey; fark edilen bir değişiklik.
      Yenilik(
        baslik: 'Grafik dönem değişince yerinde kalır',
        aciklama: 'Performans\'ta dönem değiştirdiğinde grafik baştan '
            'çizilmez. Eski çizgi yeni döneme doğru akar.',
        ikon: YenilikIkonu.grafik,
      ),
      // #346 geçmiş fiyatlar tablosu (Premium, 2026-11-10). Satır GÜNLÜK
      // dönemde yok; metin "seçtiğin dönem" der, Bugün'ü vaat etmez.
      Yenilik(
        bayrak: 'paywall_enabled',
        baslik: 'Geçmiş fiyatlar tablosu',
        aciklama: 'Varlık grafiğinin altındaki "Tablo olarak gör" satırı '
            'seçtiğin dönemin gün sonu kapanışlarını ve günlük değişimi '
            'listeler. Premium ile.',
        ikon: YenilikIkonu.liste,
      ),
      // 1d4f5d0: yalnız günlük çözünürlüklü dönemlerde (1H, 1A, 3A) çizilir;
      // metin dönem adı saymaz, "kısa dönemler" der.
      Yenilik(
        bayrak: 'paywall_enabled',
        baslik: 'Dönemin en iyi ve en zor günü',
        aciklama: 'Performans › Özet\'te kısa dönemlerde portföyünün en çok '
            'kazandığı ve en çok kaybettiği gün yazıyor. Para ekleyip '
            'çektiğin günler hesabı bozmaz. Premium ile.',
        ikon: YenilikIkonu.grafik,
      ),
    ],
  ),
  SurumNotu(
    surum: '1.1.8',
    tarih: 'Kasım 2026',
    // 1.1.7 paywall derlemesiyle kapandı; sonrası buraya (koordinatör,
    // 1 Kas). Yama sürümü: yalnız Ayarlar'da görünür.
    yenilikler: [
      // Ar-Ge 7 Kas 06:00 #4 (a) + #1: #306 Türkçe fon arama ve
      // "Portföyündekiler"; fon karnesine TEFAS risk değeri (ücretsiz).
      // En çok 6 madde kuralı: karne satırı ayrı madde olmaz, fon işiyle
      // aynı maddeye girer.
      Yenilik(
        baslik: 'Varlık eklemek daha hızlı',
        aciklama: 'Fonu Türkçe harflerle ya da koduyla bulursun; '
            'portföyündekiler listenin başında. Fon karnesinde artık '
            'TEFAS\'ın açıkladığı risk değeri de yazıyor.',
      ),
      // Ar-Ge 7 Kas 06:00 #4 (b) + #2: #305 "Mevduatta" kıyas satırı, #307
      // kıyası paylaş (ayrı madde olmaz, cümle olarak girer) ve 0174 vade
      // bildirimi (mevduat konusu, aynı madde).
      Yenilik(
        baslik: 'Mevduatta kalsaydı?',
        aciklama: 'Özet\'teki "Başka yere koysaydın" kartında aynı paranın '
            'TL mevduatta ne olacağını gösteren bir satır var: geçmiş faiz '
            'oranlarıyla, stopaj düşülmüş. Karşılaştır\'da kıyası tek '
            'dokunuşla paylaşabilirsin. Vadeli mevduatının vadesi dolunca '
            'o sabah haber veririz.',
        ikon: YenilikIkonu.para,
      ),
      // yasin 2 Kas 07:09 (müşteri thread'i): AI yorumu bayraktan çıktı,
      // Premium'la gelir. Ücretsiz hesap kartı kilitli görür; not yine de
      // yazılır çünkü kart herkesin ekranında (Premium maddesi deseni).
      Yenilik(
        baslik: 'Portföyüne yapay zekâ yorumu',
        aciklama: 'Performans › Özet\'te ve varlık sayfasında seçili dönem '
            'için kısa bir değerlendirme: enflasyon, dolar, altın ve BIST '
            '100 ile kıyas. Sen istemeden yazılmaz; günde 10, ayda 30 yeni '
            'yorum. Premium ile.',
      ),
      // Ar-Ge 1 Kas 20:45 #1, yasin "önerini uygula" (ücretsiz).
      Yenilik(
        baslik: 'Kilometre taşların',
        aciklama: 'Profil\'de geçtiğin eşikler duruyor: 100 bin, ilk '
            'çeyrek altın, portföyünün yaşı. Dokununca o anı yeniden '
            'açarsın. Sıradaki taşa ne kadar kaldığını halkada görürsün, '
            'geçtiğin taşı tutar göstermeden paylaşabilirsin.',
      ),
      // Ar-Ge 2 Kas 08:45 #1-#2 + Ar-Ge 5 Kas 21:20 #1/#3 (kilit örtüsü),
      // müşteri YAP. 6 madde sınırı için iki ücretsiz küçük iyileştirme
      // tek maddede. Kilit maddesinin sonundaki Yardım cümlesi konu dışıydı
      // (Ar-Ge 7 Kas #4), çıktı.
      Yenilik(
        baslik: 'Hedef, alarm ve kilit',
        aciklama: 'Hedef sayfasındaki hazır tutarlar portföyüne göre geliyor '
            've yazdığın hedefin yüzde kaçında olduğunu hemen görüyorsun. '
            'Çan boşken tek dokunuşla fiyat alarmı kurabilirsin. Uygulama '
            'kilidi açıksa uygulamalar arasında geçerken tutarların görünmez.',
        ikon: YenilikIkonu.bildirim,
      ),
      // yasin 2026-11-06 (hedefe tarih) + Ar-Ge 2 Kas 12:45 #1-#2 (aylık
      // rapor). İkisi de Premium ve aynı bayrak: paywall'ın açık olduğu
      // platformda görünür; 6 madde sınırı için tek maddede.
      Yenilik(
        ikon: YenilikIkonu.liste,
        bayrak: 'paywall_enabled',
        baslik: 'Hedefine tarih, raporuna özet',
        aciklama: 'Hedef sayfasında ne zamana kadar istediğini seç; ayda ne '
            'kadar eklemen gerektiğini gör (getiri hesaba katılmaz). Aylık '
            'PDF raporunda ay sonu değerin, kârın, yatırdığın para ve en çok '
            'kazandıran varlık var. Premium ile.',
      ),
    ],
  ),
  SurumNotu(
    surum: '1.1.7',
    tarih: 'Ekim 2026',
    onemli: true,
    // Müşteri raporu 2026-10-21 21:15 (yasin: "yapılmayan yap'ları yap"):
    // 1.1.6 notundan sonra gelenler. Yalnız HERKESİN gördüğü özellikler:
    // paywall kapalıyken yalnız admin'e görünenler (Zirve "fonların içi",
    // Premium göstergeler, AI seviye bilgisi) yazılmaz. Ekran görüntüsünden
    // ekleme, "Fotoğrafla ekle" hatası kapanana kadar bilerek dışarıda:
    // vaat edilen ilk denemede çalışmazsa güven kaybı yazmamaktan büyük.
    //
    // 2026-10-25 (müşteri raporu 09:15, yasin "yap"): #239/#245 ile gelenler
    // başa alındı. Çoğu bir hareketle açılıyor (yan çevir, uzun bas, widget
    // ekle, aramaya yaz); anlatılmazsa bulunmuyor. Sayfa ilk altıyı gösterir
    // (`YeniliklerSheet.oneCikanSayisi`), bu yüzden ilk altı yeni ve en çok
    // kullanılacak olanlar. Not en fazla 8 madde: emtia, tek ayar, kısayol,
    // bildirim uyarısı ve eksik maliyet maddeleri çıkarıldı (özellikler
    // duruyor; not her şeyi değil, bulunması zor olanı anlatır). Satış
    // fiyatından maliyet ayrı madde değil, tutar maddesinde tek cümle:
    // "neden ilk gün eksideyim" sorusunun cevabı orada.
    //
    // 2026-10-30 (Ar-Ge 08:45 #2, yasin "yap"): 29 Ekim alarm paketi (#260:
    // tek dokunuşla yüzde alarmı, "her geçişte", grafikte alarm çizgisi) ve
    // vitrin widget'ı eklendi. Madde sayısı ARTMADI: "Daha hızlı alarmlar"
    // tek "Alarmlar" maddesine dönüştü ve ikinci sıraya çıktı (hedef kitlenin
    // en sık kullanacağı yeni şey; ilk altı kuralı), vitrin widget maddesine
    // bir cümle olarak girdi. "Çalmış alarma dokununca yeniden kurulur"
    // cümlesi çıktı: özellik duruyor, ama yeni üç şeyin yanında not uzardı.
    //
    // 2026-11-01 (yasin: paywall 1.1.7'de, Remote Config bayrağı yok, kodda
    // açık): Premium maddesi BAŞA eklendi. `bayrak: 'paywall_enabled'`
    // platforma bağlı: iOS'ta görünür, Android'de RevenueCat kurulana kadar
    // hiç yok (sayaca girmez). Fiyat yazılmaz (mağaza gösterir). Ücretsiz
    // sınırlar sayıyla verilir ki "bir sabah kilit" sürprizi olmasın.
    // "Önceden kuranlara 90 gün hediye" maddesi aynı gün KALKTI (yasin: eski
    // kullanıcı da yeni gibi görür; hediye yok).
    baslik: 'Premium, alarmlar, widget\'lar',
    yenilikler: [
      Yenilik(
        ikon: YenilikIkonu.para,
        bayrak: 'paywall_enabled',
        baslik: 'sandık Premium',
        aciklama: 'Sınırsız varlık, takip listesi, alarm, ortak ve portföy; '
            'yıllık rapor, PDF ve Excel; fon X-Ray; 8 gösterge ve sınırsız '
            'sinyal bildirimi; kendi göstergen. Aylık ya da yıllık, yıllıkta '
            '7 gün ücretsiz. Profil › Sandık Premium\'dan bakarsın. Hiçbir '
            'verin silinmez; 10 varlık, 5 takip, 20 alarm, 1 ortak ve temel '
            'özellikler ücretsiz kalır.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Tek varlık ve Vitrin widget\'ı (iPhone)',
        aciklama: 'Gram altın, dolar ya da bir fon: ana ekranda ve kilit '
            'ekranında tek başına görünür. Ana ekrana basılı tut, artıya '
            'dokun, sandık\'ı seç ve "Tek varlık"ı ekle. Varlığı widget\'ı '
            'düzenleyerek seçersin. Orta boy "Vitrin" üç varlığı alt alta '
            'gösterir. Altın, döviz, kripto ve fonda uygulamayı açmasan da '
            'fiyat kendiliğinden tazelenir.',
      ),
      Yenilik(
        ikon: YenilikIkonu.bildirim,
        baslik: 'Alarmlar',
        aciklama: 'Altın, dolar ya da kripto ekleyince "Bugün %2 oynarsa '
            'haber verelim mi?" sorusu çıkar; "Kur"a dokunman yeter. Fiyat '
            'alarmında "Her geçişte haber ver"i açarsan alarm çalınca '
            'kapanmaz, fiyat yeniden geçerse yine haber verir (günde en çok '
            '3 kez). Kurduğun alarm varlık grafiğinde kesikli çizgi olarak '
            'görünür. Altın, döviz ve kripto alarmları 5 dakikada bir kontrol '
            'edilir.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Aramada hızlı hesap',
        aciklama: 'Aramaya "5 çeyrek" ya da "100 dolar" yaz, TL karşılığı en '
            'üstte çıkar. Dokununca ekleme sayfası dolu açılır. Arama boşken '
            'son baktığın varlıklar orada durur.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Tutarla ekle',
        aciklama: '"10.000 TL\'lik aldım" diye hatırlıyorsan Varlık Ekle\'de '
            'Tutar\'ı seç, adedi uygulama hesaplasın. Altın ve dövizde fiyatı '
            'boş bırakırsan maliyet kuyumcunun satış fiyatından yazılır; '
            'bu yüzden yeni altın ilk gün kuyumcu farkı kadar eksi görünür. '
            'Altın ve döviz sayfasında artık iki fiyat var: bozdurursan '
            'eline geçen ve alırsan ödeyeceğin.',
      ),
      Yenilik(
        ikon: YenilikIkonu.liste,
        baslik: 'Takip listesi senin sıranda',
        aciklama: 'Satırı uzun basıp sürükle; fiyatlar değişse de yerinde '
            'kalır. İstersen "En çok yükselen" ya da "En çok düşen" diye sırala. '
            'Liste boşsa gram altın, dolar ya da BIST 100\'ü tek dokunuşla ekle. '
            'Alarm kurduğun satırda çan ve hedef fiyat görünür.',
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Telefonu yan çevir',
        aciklama: 'Varlık grafiği tam ekran açılır. Trend çizgisi, yatay '
            'seviye ve dikdörtgen çizebilirsin; çizimlerin o varlıkta kalır. '
            'Paylaş düğmesi grafiği çizimleriyle birlikte görsel olarak gönderir.',
      ),
      Yenilik(
        ikon: YenilikIkonu.bildirim,
        baslik: 'Yaklaşan önemli günler',
        aciklama: 'Ana sayfada, Bugün kartının altında önümüzdeki iki günün '
            'önemli günü yazar: TCMB ya da ABD faiz kararı, elindeki bir '
            'hissenin geçen yıl temettü dağıttığı gün. Dokununca iki '
            'haftalık liste açılır.',
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Zirve yenilendi',
        aciklama: 'Zirvedeki portföyler daha okunaklı: türler büyükten '
            'küçüğe sıralı, hepsi aynı ölçekte. Ayrıntı sayfası aşağı '
            'çekince kapanıyor.',
      ),
    ],
  ),
  SurumNotu(
    surum: '1.1.6',
    tarih: 'Ekim 2026',
    onemli: true,
    // Başlık ve ilk altı madde sürümün asıl hikâyesi (2026-10-02 müşteri
    // testi): sayfa ilk altıyı gösterir, gerisi katlıdır
    // (`YeniliklerSheet.oneCikanSayisi`). Kripto ve kilit ekranı bu yüzden
    // öne alındı — App Store'daki 1.0.5'ten gelen kullanıcı ikisini de ilk
    // kez görüyor.
    baslik: 'Yeni Bugün kartı, paranın getirisi, kripto ve mevduat',
    yenilikler: [
      // 2026-10-11: mum ve EMA herkese, bayraksız (yasin: "mum grafik ve
      // ema herkeste gösterilebilsin flag arkasında olmasın").
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Mum grafik ve EMA',
        aciklama: 'Varlık grafiğinin üstündeki MUM çipiyle fiyatı mum '
            'olarak gör; 1 dakikadan 1 aya kadar aralığı sen seç. EMA50 ve '
            'EMA200 çipleri hareketli ortalamaları grafiğe ekler. Mum, '
            'Karşılaştır ve Performans grafiklerinde de var.',
      ),
      // 2026-10-10: çoklu hesap (#152) + tek yükleme / tek Face ID geçişi.
      Yenilik(
        ikon: YenilikIkonu.guvenlik,
        bayrak: 'coklu_hesap',
        baslik: 'Hesapların arasında geç',
        aciklama: 'Profil\'de üstteki adına dokun: bu telefondaki hesapların '
            'listelenir, birine dokununca o hesaba geçersin. Öbür hesaplar '
            'açık kalır, şifre sorulmaz. "Hesap ekle" ile 5 hesaba kadar.',
      ),
      // 2026-10-08: ABD borsası, eurobond, masraflar. Üçü de kendi
      // bayrağıyla görünür; kapalıyken madde sayılmaz.
      Yenilik(
        ikon: YenilikIkonu.liste,
        // Bayrak `tur_secici_izgara` 2026-10-20'de emekliye ayrıldı.
        baslik: 'Varlık eklemek daha kolay',
        aciklama: 'Ekleme sayfasının başında arama: THYAO, Apple, BTC ya da '
            'ISIN yaz, türü uygulama bulsun. Aranmayanlar üç grupta: Borsa '
            've fon, Döviz ve değerli, Birikim. Seçince liste tek satıra '
            'iner.',
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        bayrak: 'abd_hisse',
        baslik: 'ABD hisseleri ve ETF\'ler',
        aciklama: 'Hisse eklerken BIST ya da ABD seç: Apple, Nvidia, S&P 500 '
            'ETF\'leri gibi 200\'ü aşkın sembol listede, olmayanı kodla '
            'yazabilirsin. Fiyat dolar, portföyde güncel kurla TL.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        bayrak: 'eurobond',
        baslik: 'Eurobond',
        aciklama: 'Hazine ve şirket eurobondlarını nominal tutarla ekle. '
            'Değer işlemiş faiziyle birlikte; varlık sayfasında vadeye '
            'getiri, sıradaki kupon ve bankaya satarsan alacağın fiyat.',
      ),
      Yenilik(
        ikon: YenilikIkonu.liste,
        bayrak: 'varlik_masraflari',
        baslik: 'Varlığa özgü masraflar',
        aciklama: 'Varlık sayfasında Masraflar kartı: kaydettiğin '
            'komisyonlar, ABD hissesinde satışta kesilecek SEC ve FINRA '
            'ücreti, fonda yönetim ücreti, altın ve dövizde alış-satış '
            'makası. Tutar yalnızca kaydın ya da resmî orandan.',
      ),
      // 2026-10-05: Balina radarı (S10-A). Bayrak `balina_radari_acik`
      // açılınca görünür; kapalıyken madde sayılmaz bile.
      Yenilik(
        ikon: YenilikIkonu.grafik,
        bayrak: 'balina_radari_acik',
        baslik: 'Varlıklarında olağandışı hareket',
        aciklama: 'Fonuna büyük para girdiğinde ya da çıktığında, hissende '
            'hacim olağanın çok üstüne çıktığında, kriptoda alıcılar ya da '
            'satıcılar belirgin biçimde istekli olduğunda ana ekranda bir '
            'şerit çıkar. Dokununca Haftanın özeti: her varlık tek kelimelik '
            'etiketiyle. Varlığın sayfasında haftalık seyir; altı noktalı '
            'terimlere dokununca ne anlama geldiği açılır.',
      ),
      // 2026-10-03: tek aktif cihaz + kayıtlı cihazlar (0098). Kullanıcı
      // ilk kez kod ekranı ya da "başka cihazda açıldı" çıkışı görünce
      // nedenini buradan öğrenir; sessiz kalsa arıza sanılırdı.
      Yenilik(
        ikon: YenilikIkonu.guvenlik,
        baslik: 'Hesabın tek cihazda açık',
        aciklama: 'Hesabın artık aynı anda yalnızca bir cihazda açık '
            'kalır; başka cihazda açılınca öbüründe oturum kapanır. '
            'Listende olmayan bir cihazdan girişte e-postana 6 haneli kod '
            'gelir. Kayıtlı cihazlarını Ayarlar › Hesap & Güvenlik › '
            "Kayıtlı cihazlar'da görüp kaldırabilirsin.",
      ),
      // 2026-10-01: Bugün kartı "sakin pano" (kullanıcı seçimi D);
      // 2026-10-09: benchmark düzeni (aynı sürüm, not güncellendi — 1.1.6
      // henüz yayında değil, iki ayrı madde iki ayrı kartı vaat ederdi).
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Bugün kartı yenilendi',
        aciklama: 'Günün hükmü tek kelimeyle (Yükseldi, Geriledi, Yerinde '
            'saydı), yanında renkli rozette tutar; altında günün eğrisi ve '
            'Hafta, Ay, Yıl kısayolları. Bugün en çok oynayan varlıkların '
            'yan yana. Enflasyon artık soruyla: "Paran fiyatlara yetişiyor '
            'mu?" Geçen yılki 100 liranın bugün kaç lira ettiği ve dolu '
            'bir çubuk. En altta hedefine kalan.',
      ),
      // 2026-10-01: tek getiri dili (M1 + D2 + düzen A + kıyas kartı).
      // Ana rakam bu sürümde değişiyor (temettü dahil, para ağırlıklı);
      // not bunu açıkça söylemeli, yoksa kullanıcı farkı hata sanar.
      // 2026-10-02 (müşteri testi sadeleştirmesi, aynı sürüm): enflasyon
      // kartı tek sayı (puan farkı), pencere cümlede; Grafik kartında yüzde
      // yalnızca piyasanın kattığı; köprüde temettü kendi satırında.
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Performans özeti yenilendi',
        aciklama: 'Ana rakam artık "Paranın getirisi": eklediğin paranın ne '
            'zaman girdiği hesaba katılır ve nakit temettülerin de getiriye '
            'dahildir, bu yüzden rakam öncekinden farklı görünebilir. Her '
            'yüzdenin yanında hangi tarihler arasında ölçüldüğü yazar. '
            'Enflasyon karşılaştırması tek sayı söyler: kaç puan önde ya da '
            "geride olduğun, hangi aylar arasında ölçüldüğüyle birlikte; "
            'ayrıntı "Nasıl hesaplandı" altında. Grafik kartındaki yüzde '
            'yalnızca fiyat etkisidir; yatırdığın para ve cebine aldığın '
            'temettü ayrı yazılır. Yeni "Başka yere koysaydın" kartı, aynı '
            'paraları aynı günlerde dolara, altına ya da BIST 100\'e '
            'koysaydın ne olacağını gösterir.',
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Kilit ekranında sandık (iPhone)',
        aciklama: 'Kilit ekranına widget olarak ekle: günün yönü, yüzdesi '
            've eğrisi tek kartta. Tutar yalnız "Kilit ekranında tutar '
            "göster\" açıksa görünür. Dinamik Ada'da renkli yön halkası "
            'günün yönünü ve büyüklüğünü tek bakışta gösterir.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Kripto ekle',
        aciklama: 'Varlık Ekle\'de yeni Kripto türü var: listeden coin\'i '
            'seç, fiyatı TL karşılığıyla kendiliğinden gelir. Türk lirası '
            'paritesi olan tüm coin\'ler ve en çok işlem gören 250 coin '
            'listede. Hızlı Giriş\'e "0,05 btc" yazman da yeter.',
      ),
      // 2026-10-01: evrensel ekstre motoru (docs/EKSTRE_MOTORU.md).
      Yenilik(
        ikon: YenilikIkonu.liste,
        baslik: 'Ekstreni dosyadan içe aktar',
        aciklama: "Toplu ekle › Ekstreden içe aktar: aracı kurum ya da "
            'bankanın PDF, Excel veya CSV ekstresini seç. Sütunların adı ve '
            'sırası önemli değil; sembol, adet, maliyet, tarih ve alış/satış '
            'kendiliğinden bulunur. Emin olmadığımız sütunu sana sorarız.',
      ),
      // 2026-09-30 (çalışma seçenekleri M2 + B3). Sunucu tarafı 0088 iki
      // sunucuya ulaşmadan bu sürüm yayına çıkmamalı (YAPMAN_GEREKENLER).
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Vadeli mevduat ve BES',
        aciklama: "Varlık Ekle'de iki yeni tür. Mevduat: banka, tutar, faiz "
            've vadeyi yaz; net getiriyi stopajıyla birlikte hesaplarız, '
            'vade dolunca varlık sayfasından yeni faizle yenilersin. Günlük '
            'faizli hesaplar da olur. BES: şirketini, ana paranı, getirini '
            've fon dağılımını gir; kârın korunur, grafik ve dönem getirileri '
            'emeklilik fonlarının gerçek fiyatıyla yürür. Fonunu '
            'değiştirdiğinde grafik yeni fonlarla devam eder. Devlet katkısı hak ediş oranıyla ayrı durur, aylık '
            'katkını tek dokunuşla eklersin.',
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Zirvedeki portföyler',
        aciklama: 'Performans\'ta tür dökümünün altındaki yeni kart, dönemin '
            'en çok kazanan anonim portföylerini gösterir. Dokununca yeni '
            'ekran: haftalık, aylık ve yıllık; herkes aynı çizgide, sen de '
            'üstünde. Bir portföye dokun, neye yatırdığını (fonlarda hangi '
            'fonlar, ne oranda) ve senden farkını oku. Katılım isteğe bağlı '
            've anonim: katılanlar birbirinin tür dağılımını ve getirisini '
            'görür; kimlik, miktar ve TL asla paylaşılmaz.',
      ),
      Yenilik(
        ikon: YenilikIkonu.liste,
        baslik: 'İşlem notların artık görünüyor',
        aciklama: "Varlık eklerken yazdığın not kayboluyordu. Artık notu olan "
            "işlemin tarihinin yanında küçük bir işaret var; harekete "
            "dokununca notu okur, düzeltir ya da yeni not yazarsın. Notlar "
            "Portföy'de varlık kartını açınca da görünür, Tüm Hareketler'de "
            "aranır.",
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Daha net rakamlar',
        aciklama: 'Bugün kartında günlük yüzde artık tutarla aynı işareti '
            'taşıyor (+%1,23 / −%0,06); yön yalnızca renkten okunmuyor. '
            'Enflasyon farkı yönüyle yazılıyor: "20,6 puan geride", '
            '"5,2 puan önde".',
      ),
      // Büyüme bayrakları 2026-09-30'da açık doğdu (remote_config_service);
      // notlar onlarla birlikte geldi. Bir bayrak Console'dan kapatılırsa
      // notu da buradan çıkar — kapalı özelliği anlatan not kullanıcıya
      // görmediği şeyi vaat eder. Örnek portföy ve ilk açılış sırası yeni
      // kullanıcı akışı, not gerektirmez.
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Fon karnesi',
        aciklama: 'Fon ekranında fonun kendi kategorisindeki sırası (1 ay, '
            'yılbaşından beri, 1 yıl) ve kategori ortancasına farkı. '
            "Portföy'de fon kartını açınca tek satırlık özeti görünür.",
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Temettülerini kaçırma',
        aciklama: 'Hisse ekranında son 12 ayın temettüleri; "Kaydet" ile '
            'tutar hazır gelir, yalnızca onaylarsın. Elindeki bir hisse '
            'temettü dağıttığında akşam haber veririz.',
      ),
      Yenilik(
        ikon: YenilikIkonu.liste,
        baslik: 'Halka arz takvimi',
        aciklama: 'Profil › Halka arzlar: kaynağıyla birlikte yaklaşan ve '
            'son halka arzlar. "Katıldım" ile lotunu halka arz fiyatı ve '
            'tarihiyle portföyüne eklersin.',
      ),
      // 2026-09-30 karar tahtası (4–8). Aynı sürüm (1.1.6) notunu bugün
      // görmüş TestFlight kullanıcısına bunlar otomatik açılmaz (kural 3,
      // `yeniNotlar`); Ayarlar › Yenilikler'de durur. Mağazadan 1.1.6'yı
      // ilk alan kullanıcı hepsini görür.
      Yenilik(
        ikon: YenilikIkonu.liste,
        baslik: 'Aracı kurum ekstresi: alış ve satış',
        aciklama: 'Toplu ekle › yapıştır artık kurumların sütun adlarını '
            '(Menkul Kıymet, Nominal, Ortalama Maliyet…) tanıyor; satış '
            'satırları da kendi tarihiyle deftere girer. Elinde olandan '
            'fazla satış kaydedilmez.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Temettüde net tutar ve KAP',
        aciklama: 'Temettü önerisi %15 stopaj düşülmüş net tutarla gelir; '
            'düşülen tutar yazar, istersen düzeltirsin. Hisse ekranındaki '
            '"KAP bildirimleri" şirketin KAP sayfasını açar.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Daha okunaklı, daha hızlı',
        aciklama: 'Koyu temada ikincil yazılar daha okunaklı; sekmeler '
            'arasında geçiş anında. Grafiklerde eksen yazıları artık hiç '
            'iki satıra kırılmıyor. Fiyatlar yenilenince ana sayfadaki '
            'toplam, değişimin yönünü kısa bir renkle gösterir.',
      ),
      // Kripto (2026-09-25) ayrı bir 1.1.7 notu olarak yazılmıştı; ASC'de
      // 1.1.6 train'i hâlâ açık ve fastlane yalnızca kapalı train'de bump
      // yapıyor, yani derleme 1.1.6 çıkacak. '1.1.7' notu hiç gösterilmezdi
      // (sessiz arıza, dosya başı). Bu yüzden 1.1.6 notuna katıldı.
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Toplamda, grafikte, alarmda',
        aciklama: 'Kripto, portföy toplamına TL olarak girer; miktar '
            'gerektiği kadar ondalıkla tutulur. Kripto 7/24 işlediği için '
            'grafikte hafta sonu da görünür. Takip listesine ekleyebilir, '
            'fiyat alarmı kurabilirsin.',
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Takip listesi: Ekle üstte, 7 varlık',
        aciklama: 'Ekle düğmesi listenin dibinden üstteki karta taşındı; '
            'yanındaki bölmeli şerit kaç yerin kaldığını gösterir. Takip '
            'listesi şimdilik 7 varlıkla sınırlı: grafik okunur kalsın diye.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Fiyatlar nereden geliyor',
        aciklama: 'Kripto fiyatları Binance\'ten, dakikada bir güncellenir. '
            'Fiyat 10 dakikadan eskiyse varlık ekranında "Gecikmeli" yazar. '
            'Yatırım tavsiyesi değildir.',
      ),
      Yenilik(
        ikon: YenilikIkonu.ayar,
        baslik: 'Giriş: artık şifre sormuyor',
        aciklama: 'Biyometrik kilidin açıksa uzun aradan sonra da çıkış '
            'yapılmıyor, yalnızca kilitleniyor: Face ID ya da parmak izinle '
            'giriyorsun. '
            'Güncelleme sonrası da öyle. Oturumun kapanmadığı için fiyat '
            'alarmların ve günlük özetin kesintisiz geliyor. Kilit ekranına '
            '"Farklı hesapla giriş yap" eklendi; giriş sayfasında boş alana '
            'dokununca klavye kapanıyor.',
      ),
      Yenilik(
        ikon: YenilikIkonu.ayar,
        baslik: 'Kilit önerisi',
        aciklama: 'Kilidi kapalıysan uygulama bir kez Face ID / parmak izi '
            'kilidini açmayı '
            'öneriyor: neden işine yaradığını da anlatıyor. İstemezsen '
            '"Şimdi değil" diyebilirsin, sonra Ayarlar\'dan açılır.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Kâr/zarar hesabı düzeltildi',
        aciklama: 'Sattığın lotlar artık maliyete sayılmıyor: kısmi satış '
            'yaptığın varlıklarda toplam kâr ve yüzde doğru çıkıyor. '
            'Ortak görünümünde de herkesin hesabı kendi defterinden.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Hangi varlıktan ne temettü aldın',
        aciklama: 'Portföy sayfasında bir varlığa dokunup açtığında '
            '"Tahsil Edilen Temettü" satırını görüyorsun. Daha önce bu '
            'bilgi yalnızca portföy genelindeydi.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Temettü artık kartta yazıyor',
        aciklama: 'Üstteki kâr/zarar temettüyü de içeriyordu ama bunu '
            'söylemiyordu; varlık satırlarını toplayınca tutmuyordu. '
            'Artık "bunun temettüsü" ayrı satırda.',
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Ortak görünümünde Özet düzeldi',
        aciklama: 'Performans › Özet\'te ortağına ya da Birlikte\'ye '
            'geçtiğinde günlük kâr/zarar ve toplam artık yalnızca o '
            'defteri anlatıyor. Birlikte\'deki tutar da kişilerin '
            'toplamını veriyor; eskiden ikisi tutmuyordu.',
      ),
      Yenilik(
        ikon: YenilikIkonu.ayar,
        baslik: 'VPN açıkken ne olduğu anlaşılıyor',
        aciklama: 'Bağlantı kurulamadığında uygulama artık VPN\'i de '
            'hatırlatıyor. VPN çoğu zaman fiyat ve hesap sunucularına '
            'erişimi kesiyor; mesaj kapatıp denemeni söylüyor.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Bugün kartı yenilendi',
        aciklama: 'Tarih ve günün hareketi başta; enflasyona göre durumun, '
            'geçen hafta, hedef ve artıdaki varlıkların defter gibi alt '
            'alta, her birinin altında kısa açıklamayla. Yaklaşan tarih en '
            'altta.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Bugün kartı ortaklarda da',
        aciklama: 'Ortağına ya da Birlikte\'ye geçince kart o defterin '
            'gününü anlatır; başında kimin olduğu yazar. Hedef yalnızca '
            'senin görünümünde.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Ana ekran ve Performans sadeleşti',
        aciklama: 'Reel getiri ve haftalık özet artık Bugün kartının '
            'satırları; Ben/ortak/Birlikte seçimi toplam kartının başlığında. '
            'Performans › Özet üç başlığa ayrıldı: Bu dönem, Varlıklar, '
            'Derinlik (katlanır). Hiçbir bilgi kaldırılmadı, yeri değişti.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Ana ekranda piyasa şeridi',
        aciklama: 'Dolar, euro, gram altın ve BIST 100 günlük değişimiyle '
            'ana ekranın en üstünde. Portföyüne bakmadan önce piyasayı gör.',
      ),
      Yenilik(
        ikon: YenilikIkonu.bildirim,
        baslik: 'Takip listende büyük hareket',
        aciklama: 'İzlediğin bir varlık gün içinde %5\'ten fazla oynadıysa '
            'kapanışta tek bildirimle haber verir; alarm kurman gerekmez.',
      ),
      Yenilik(
        ikon: YenilikIkonu.bildirim,
        baslik: 'Enflasyon günü bildirimi',
        aciklama: 'TÜİK aylık enflasyonu açıkladığında oran cebine gelir; '
            'dokununca portföyünün enflasyonu geçip geçmediğini görürsün.',
      ),
      Yenilik(
        ikon: YenilikIkonu.bildirim,
        baslik: 'Brifing saati: sabah ya da akşam',
        aciklama: 'Günlük portföy özetini sabah 09:45 yerine kapanışta '
            '18:30\'da alabilirsin. Ayarlar › Bildirimler › Brifing saati.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Varlık eklerken alarm önerisi',
        aciklama: 'Yeni varlık kaydettiğinde tek dokunuşla fiyat alarmı '
            'kurabilirsin.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Aylık özet bildirimi',
        aciklama: 'Her ayın 1\'inde geçen ayın özeti cebine gelir; '
            'dokununca Özet\'te getirin, enflasyon farkı ve en iyi varlığın '
            'açılır. Sessiz saatlerine uyar.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Paylaşımlarda indirme bağlantısı',
        aciklama: 'Özet kartını ya da ortak davetini paylaştığında mesaja '
            'indirme bağlantısı eklenir; karşı taraf mağazada aramaz.',
      ),
      Yenilik(
        ikon: YenilikIkonu.genel,
        baslik: 'Ana ekranda "Bugün" kartı',
        aciklama: 'Günün hareketi, kaç varlığının artıda olduğu, hedefine '
            'kalan yol ve yaklaşan tarihler (TÜİK enflasyon açıklaması, '
            'borsa tatili, ay sonu) tek kartta. Her gün değişir; ayın ilk '
            'günlerinde geçen ayın özetine buradan gidersin.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Portföy hedefi',
        aciklama: 'Bir tutar belirle, ilerlemeyi ve kalanı her gün Bugün '
            'kartında gör. Yalnızca gösterim; hesapları değiştirmez.',
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Daha dolu bir paylaşım kartı',
        aciklama: 'Performans özetini ve yıl sonu özetini paylaşırken kart '
            'artık en iyi / en zayıf varlığını, artıda kapanan gün oranını, '
            'reel getiriyi ve portföy dağılımını da gösteriyor. Tutar yine '
            'yok. iPad\'de paylaş düğmesinin hata vermesi de düzeltildi.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Enflasyon farkı her yerde aynı',
        aciklama: 'Ana ekrandaki "enflasyonun X puan önündesin" rozeti, '
            'Performans kartı ve paylaşım kartı artık aynı hesabı kullanıyor: '
            'son 12 ayın nakit akışı düzeltilmiş piyasa getirisi. Eskiden ana '
            'ekran yıl içinde eklediğin parayı görmüyor ve farklı bir puan '
            'söylüyordu.',
      ),
      Yenilik(
        ikon: YenilikIkonu.bildirim,
        baslik: 'Fiyat alarmı kur',
        aciklama: 'Bir varlık hedeflediğin fiyata gelince haber ver. '
            'Varlık ekranındaki zil simgesinden kurulur; uygulama kapalıyken '
            'de çalışır.',
      ),
      Yenilik(
        ikon: YenilikIkonu.liste,
        baslik: 'Bildirim merkezi',
        aciklama: 'Teknik sinyaller ve tetiklenen fiyat alarmları artık aynı '
            'listede. Bildirimi kaçırsan bile ne olduğunu buradan görürsün.',
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Bildirimden doğrudan varlığa',
        aciklama: 'Alarm bildirimine dokununca o varlığın ekranı GÜNLÜK '
            'sekmesinde açılır; fiyatın gün içinde ne yaptığını tek bakışta '
            'görürsün.',
      ),
      Yenilik(
        ikon: YenilikIkonu.para,
        baslik: 'Altın fiyatlarında düzeltme',
        aciklama: 'Gram altın 22 ayar üzerinden fiyatlanıyor. Veri '
            'kaynağındaki bir değişiklik yüzünden bir süredir farklı bir '
            'ayardan okunuyordu; düzeltildi.',
      ),
      Yenilik(
        ikon: YenilikIkonu.grafik,
        baslik: 'Altın grafiğindeki sahte düşüş gitti',
        aciklama: 'Altın grafiğinin son noktası, olmayan bir düşüş gibi '
            'aşağı iniyordu, üstelik bazen. Sebep iki ayrı fiyat '
            'kaynağıydı: veri gelmediğinde grafik, spot altın yerine vadeli '
            'sözleşmeye düşüyor ve tüm çizgi biraz yukarı kayıyordu. Artık '
            'tüm dönem sekmeleri aynı kaynağı aynı sırayla kullanıyor ve '
            'seri güncel fiyatın ölçeğine oturuyor.',
      ),
    ],
  ),
];
