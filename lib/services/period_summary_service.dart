import 'dart:math' as math;

import '../models/asset.dart';
import '../models/asset_type.dart';
import '../models/position.dart' show positionKey;
import 'daily_summary.dart';
import 'history_service.dart';
import 'inflation_service.dart';
import 'para_agirlikli_getiri.dart';
import 'recap_service.dart' show PortfolioCharacter, RecapAsset, RecapService;
import '../utils/tr_format.dart';

/// Uygulamanın TEK dönem kümesi — Özet sekmesinin de dönemleri.
///
/// ## Neden tek küme (kullanıcı kararı, 2026-09-28)
/// "Time interval seçimleri de aynı olmalı, data kaybı olmasın." Önceden
/// beş ekran beş ayrı liste taşıyordu: Performans ve Takip 5 dönem
/// (3A ve 5Y yok), Karşılaştır GÜNLÜK ve 6A'sız, varlık sayfası ve detay
/// 3A'sız. Hiçbir ekranın dönemi düşmesin diye BİRLEŞİM alındı; her
/// seçici listeyi buradan türetir (`DonemSecici`), kendi dizisini yazmaz.
///
/// Eskiden burada "3A YOK — bilinçli" notu vardı: Grafik sekmesiyle Özet
/// aynı `_selectedPeriodIdx`'i paylaştığı için yalnızca birine dönem
/// eklemek eşlemeyi kırardı. Kural aynen geçerli, yalnızca artık iki sekme
/// de bu diziden türediği için eşleme kendiliğinden korunuyor. Sıra
/// değişirse indeksle açılan rotalar (`SummaryPeriod.birYil.index` gibi)
/// adla yazıldığı için etkilenmez; sabit sayı YAZMA.
///
/// ## YB (yıl başından beri, müşteri raporu 2026-11-08 #2, ücretsiz)
/// "Bu yıl ne kazandım" sorusu: 1Y geçen Kasım'dan ölçüyor, Yıllık rapor
/// yıl bitince anlamlı. YB enum'un SONUNA eklendi: dönem hiçbir yerde
/// kalıcı indeksle saklanmıyor (`seciliDonemProvider` yalnız bellekte),
/// ama `values[i]` ile çalışan ekranlar ve `fromIndex` 0–6'nın anlamını
/// korusun diye araya girmedi. Görüntü sırası ayrı: Performans şeridinde
/// 1Y'nin hemen önünde ([performansSirasi]).
///
/// **Yalnız Performans'ta.** Takip, Karşılaştır, varlık sayfası ve varlık
/// detayı SEMBOL serisini sabit gün aralığıyla ister (`sembolGunu`,
/// Yahoo `1y`/`5y` aralıkları, `varlikSayfasiDonemleri`); değişken uzunlukta
/// bir pencere orada yeni aralık, yeni önbellek anahtarı ve yeni getiri
/// satırı demek. Soru da portföyün sorusu. O yüzeyler [sembolDonemleri]'ni
/// çizer; ortak dönem YB iken en yakın dönemi, 1Y'yi gösterir
/// ([sembolKarsiligi]) ve ortak değeri değiştirmez — Performans'a dönen
/// kullanıcı YB'yi bulur.
enum SummaryPeriod {
  gunluk('GÜNLÜK', 0, intraday: true),
  birHafta('1H', 7),
  birAy('1A', 30, ayGeri: 1),
  ucAy('3A', 90, ayGeri: 3),
  altiAy('6A', 180, ayGeri: 6),
  birYil('1Y', 365, ayGeri: 12),
  besYil('5Y', 1825, ayGeri: 60),
  yilBasi('YB', 365, yilBasindan: true);

  final String label;

  final int _gun;

  /// Pencerenin gün cinsinden uzunluğu. Veri katmanı (çözünürlük merdiveni,
  /// önbellek anahtarı, TÜFE penceresi) gün cinsinden çalışıyor.
  ///
  /// YB'de sabit değil: 1 Ocak'tan bugüne ([yilBasindanGun]). Sabit 365
  /// Ocak'ta haftalık çözünürlük (`pickForSpan`) ve 12 aylık TÜFE
  /// penceresi seçtirirdi; yıl başından beri getiri geçen yılın
  /// enflasyonuyla kıyaslanırdı.
  int get days => yilBasindan ? yilBasindanGun(DateTime.now()) : _gun;

  /// YB'nin gün değeri: 1 Ocak'tan [simdi]'ye geçen takvim günü, en az 7.
  ///
  /// Alt sınır 7: yılın ilk haftasında YB çözünürlükte ve çizgi
  /// kalınlığında 1H gibi davranır; 2 günlük bir "dönem" 5 dakikalık
  /// gün içi katmanını isterdi. Pencerenin BAŞI bundan etkilenmez, o her
  /// zaman 1 Ocak'tır ([pencere]).
  static int yilBasindanGun(DateTime simdi) =>
      math.max(7, dayKey(simdi).difference(yilBasiGunu(simdi)).inDays);

  /// Dönem başı TAKVİM YILININ başı mı (YB)? Başlangıç [ayGeri] ile değil
  /// `yilBasiGunu` ile hesaplanır.
  final bool yilBasindan;

  /// Dönem başı TAKVİMDEN mi hesaplanır: "1A" 30 gün değil, bir önceki
  /// ayın aynı günüdür (`donemBaslangici`). `null` → sabit gün (1H, GÜNLÜK).
  final int? ayGeri;

  /// Gün içi (5 dk çözünürlük) dönem mi?
  final bool intraday;

  const SummaryPeriod(this.label, this._gun,
      {this.ayGeri, this.intraday = false, this.yilBasindan = false});

  /// Sembol serisi isteyen yüzeylerin (Takip, Karşılaştır, varlık sayfası)
  /// gün değeri: GÜNLÜK orada `1` (Yahoo `1d`), Performans'ta `0` + gün içi.
  /// YB o yüzeylerde yok; karşılığı 1Y'nin günü ([sembolKarsiligi]).
  int get sembolGunu => intraday ? 1 : sembolKarsiligi._gun;

  /// YB'yi göstermeyen yüzeylerde (Takip, Karşılaştır, varlık ekranları)
  /// bu dönemin yerine çizilen dönem: YB → 1Y, ötekiler kendisi.
  ///
  /// Neden 1Y: görüntü sırasında YB 6A ile 1Y arasında; eşitlikte uzun
  /// dönem seçilir (`gosterilebilirDonem` kuralı) ve yıl sonuna doğru YB
  /// zaten 1Y'ye yaklaşır.
  SummaryPeriod get sembolKarsiligi => yilBasindan ? birYil : this;

  /// Sembol serisi isteyen yüzeylerin dönemleri: YB hariç, enum sırası.
  ///
  /// YB enum'un sonunda olduğu için buradaki indeks [values] indeksiyle
  /// BİREBİR aynı: `values[i]` yazan eski yerler kaymaz.
  static final List<SummaryPeriod> sembolDonemleri = [
    for (final p in values)
      if (!p.yilBasindan) p,
  ];

  /// Performans dönem şeridinin GÖRÜNTÜ sırası: YB 1Y'nin hemen önünde.
  ///
  /// Seçili dönem yine enum değeridir (`seciliDonemProvider`); şerit bu
  /// listedeki konumla çizer, dokunuşu enum'a geri çevirir. Sıra kısadan
  /// uzuna okunur: Ekim'de YB ~10 ay, 1Y 12 ay.
  static const List<SummaryPeriod> performansSirasi = [
    gunluk,
    birHafta,
    birAy,
    ucAy,
    altiAy,
    yilBasi,
    birYil,
    besYil,
  ];

  /// Grafik sekmesinin `_periods` dizisindeki karşılığı.
  ///
  /// İki sekme tek bir seçili indeks paylaşıyor; dönüşüm tek yerde durur ki
  /// ikisi ayrışmasın.
  static SummaryPeriod fromIndex(int i) =>
      values[i.clamp(0, values.length - 1)];
}

/// Dönemin tek bir günü ve o günün akıştan arındırılmış getirisi — "en iyi /
/// en zor gün" satırı (Premium, 2026-11-11).
///
/// [gun] serinin o günkü kapanış noktasının günüdür (00:00); [pct] yüzde.
class DonemGunu {
  final DateTime gun;
  final double pct;

  /// Yalnız EN ZOR gün doldurur: o günün kapanışından serinin son
  /// noktasına akıştan arındırılmış değişim, yüzde
  /// ([PeriodSummaryService.oGundenBeriPct]). "−%4,2" çıplak durmasın,
  /// sonrasını da söylesin (sakinlik, 2026-11-12). Ölçülemezse `null`
  /// ve satır çizilmez.
  final double? oGundenBeriPct;

  /// O gün portföyü en çok taşıyan (en iyi gün) ya da en çok düşüren (en
  /// zor gün) pozisyonun adı ve TL etkisi (Ar-Ge 15 Kas #2): "−%4,2"
  /// nedeniyle dursun. Hesap [PeriodSummaryService.gunEnCokEtkileyen];
  /// ölçülemezse ikisi de `null` ve satır çizilmez (isim uydurulmaz).
  final String? etkileyen;
  final double? etkileyenTRY;

  /// O günün akıştan arındırılmış TL hareketi (Ar-Ge 7 Ara 22:06 #3):
  /// birikimci "−%4,2"yi değil "o gün ₺3.420 eridi"yi hisseder. Servis bu
  /// sayıyı yüzdeyle aynı adımda zaten hesaplıyordu, yalnız saklanır.
  /// İsteğe bağlı (ekleyerek): elle kurulan eski nesnelerde `null`, satır
  /// çizilmez.
  final double? piyasaTRY;

  const DonemGunu(this.gun, this.pct,
      {this.oGundenBeriPct,
      this.etkileyen,
      this.etkileyenTRY,
      this.piyasaTRY});
}

/// Bir dönemin özeti.
///
/// ## Alanların hepsi nullable — ve bu kasıtlı
/// [RecapData] ile aynı disiplin: veri yoksa `0` UYDURULMAZ. Sıfır bir
/// ÖLÇÜMDÜR ("bu dönem değişmedi") ve ölçüm yokken sıfır basmak kullanıcıyı
/// yanıltır. Seri çekilemediğinde `null` taşınır, ekran da o satırı hiç
/// çizmez.
///
/// ## Değer değişimi ≠ getiri
/// Bu sınıfın var olma sebebi bu ayrım. Dönem içinde alım yapıldığında
/// portföy değeri zıplar; bu bir kazanç DEĞİLDİR. [katkiTRY] o zıplamayı
/// ayırır, [piyasaTRY] geriye kalan saf getiriyi taşır ve [getiriPct]
/// YALNIZCA piyasa hareketinden hesaplanır. Grafik sekmesindeki
/// `_buildPeriodChangeCard` bilinçli olarak HAM "birikim" değişimini
/// gösteriyor (kullanıcı kararı, 2026-08-31); Özet sekmesi ise aynı veriyi
/// kaynağına AYIRARAK gösterir. İkisi çelişmiyor — farklı soruları
/// yanıtlıyorlar ve ekran hangisini yanıtladığını yazıyor.
class PeriodSummary {
  final SummaryPeriod period;

  /// Pencerenin uçları — ekranda tarih aralığı olarak yazılır.
  final DateTime start;
  final DateTime end;

  /// Dönem başı / sonu portföy değeri (TRY). Seri yoksa `null`.
  final double? baslangicTRY;
  final double? sonTRY;

  /// Dönem içinde portföye giren NET para (alım +, satış −, nakit temettü −).
  ///
  /// `getiriAkisi` kuralı: satışta maliyet değil ele geçen tutar
  /// (`sellProceedsTRY`) kullanılır — kârla satılan pozisyonda ikisi
  /// farklıdır ve fark yanlışlıkla "piyasa etkisi" sayılırdı. Nakit temettü
  /// 2026-10-01'den beri ÇIKIŞTIR (portföyden cebe giden para; gerekçe
  /// `getiriAkisi`), ekranda "Net katkın".
  final double? katkiTRY;

  /// Saf getiri (TRY) = (son − baş) − katkı. Katkı temettüyü çıkış
  /// saydığı için bu rakam fiyat hareketi + nakit temettüdür.
  final double? piyasaTRY;

  /// Saf getiri yüzdesi = [piyasaTRY] / dönemin ORTALAMA sermayesi
  /// (bkz. `PeriodSummaryService.ortalamaSermaye`).
  ///
  /// **2026-10-01'e kadar** `piyasaTRY / (başlangıç + max(katkı, 0))` idi:
  /// ay içinde eklenen para ayın BAŞINDAN beri portföydeymiş gibi paydaya
  /// tam giriyordu. Ölçüldü: ₺100.000 ile başlayıp %3 kazanan, 29'unda
  /// ₺100.000 ekleyen kullanıcıya %3,00 yerine %1,55 yazıyordu; TÜFE
  /// kartında enflasyonun "gerisinde" görünüyordu (kullanıcı bildirimi,
  /// Eylül özeti). Şimdi her akış dönemde kaldığı süre oranında paydaya
  /// girer; akış yoksa sonuç eski formülle BİREBİR aynıdır.
  /// Köprünün TRY satırları ([katkiTRY], [piyasaTRY]) değişmedi.
  ///
  /// Aynı gün, best practice kıyasından sonra: ortalama sermaye (Modified
  /// Dietz) doğrusal yaklaşık olarak kaldı, sayının kendisi aynı akış ve
  /// ağırlıklarla KESİN para ağırlıklı getiri (dönem IRR'ı;
  /// `PeriodSummaryService.paraAgirlikliGetiri`). İşaret yine `piyasaTRY`'nin.
  final double? getiriPct;

  /// Yıllık getiri oranı (yüzde) — YALNIZCA ölçülen pencere bir yıldan
  /// uzunsa (5Y), aksi halde `null`.
  ///
  /// ## Neden yalnız >1 yıl (GIPS, 2026-10-01 K2)
  /// Bir yıldan kısa bir dönemin getirisini yıllığa çevirmek, olmamış bir
  /// geleceği varsaymaktır: üç ayda %8, "yıllık %36" diye okunur. GIPS bu
  /// yüzden 1 yıldan kısa dönemde yıllıklandırmayı yasaklar; ≤1Y'de
  /// [getiriPct] (dönem toplamı) tek sayı olarak kalır. Beş yıllık
  /// toplamda ise tersi yanıltır: %180 "beş yılda" bir yıllık TÜFE ile
  /// yan yana okunamaz. Orada ana yüzde bu oran, dönem toplamı yanında
  /// küçük yazılır.
  ///
  /// `(1 + getiriPct)^(365 / gün) − 1`; gün, ÖLÇÜLEN pencere (serinin ilk
  /// dolu noktasından uca) — beş yıl seçili ama portföy 8 aylıksa
  /// yıllıklandırılmaz.
  final double? yillikGetiriPct;

  /// Dönemin en iyi / en zayıf varlığı — DÖNEME ait, ömürlük değil.
  ///
  /// [RecapData.bestAsset]'ten ayrıldığı nokta bu: orası `gainLossPercentage`
  /// üzerinden ömürlük getiriyi veriyor (üç yıl önce alınmış varlığın bu
  /// yılki getirisi elde yoktu). Burada `byPosition` serisi olduğu için
  /// gerçekten dönemin içindeki hareket ölçülebiliyor.
  final RecapAsset? enIyi;
  final RecapAsset? enZayif;

  /// Nominal getirinin TÜFE'yi kaç PUAN geçtiği. Endeks eksikse `null`.
  final double? tufeFarki;

  /// Dönemin kümülatif TÜFE'si (yüzde). Endeks eksikse `null`.
  ///
  /// [tufeFarki] tek başına kara kutu: "8,2 puan öndesin" diyen bir ekran
  /// kullanıcının TÜİK rakamıyla doğrulamasına izin vermez. Ham TÜFE ayrı
  /// taşınır ki kart üç sayıyı da yazabilsin (nominal, TÜFE, reel).
  final double? tufePct;

  /// Reel getiri, yüzde.
  ///
  /// TÜFE endeksi verildiğinde (`compute(tufeEndeksi:)`, Özet ve ana ekran
  /// yolu) REEL PARA AĞIRLIKLI getiridir (`reelParaAgirlikliGetiriPct`):
  /// her akış kendi tarihindeki fiyat düzeyine taşınır. Yalnızca dönemin
  /// toplam TÜFE'si bilindiğinde (`inflationPct`) kapalı formül
  /// (1+n)/(1+e) − 1; akış yoksa ikisi birebir aynıdır.
  ///
  /// [tufeFarki]'ndan FARKLI bir sayıdır ve ikisi birlikte gösterilir.
  /// Puan farkı gündelik dilin okuduğu şey ("TÜFE'yi 6 puan geçtim"),
  /// bileşik reel getiri matematiksel olarak doğru olan. Yüksek enflasyonda
  /// aralarındaki fark büyür: %48,1 nominal / %36,7 TÜFE → puan farkı 11,4
  /// ama reel getiri 8,34. Birini silip diğerini bırakmak, ya doğruluğu ya
  /// okunabilirliği feda ederdi.
  final double? reelGetiriPct;

  /// TÜFE karşılaştırmasında kullanılan NOMİNAL getiri (yüzde).
  ///
  /// **[getiriPct]'ten farklı olabilir ve bu kasıtlı (2026-09-16).** Dönem
  /// kartının penceresi takvimden türetilir (bugünden geriye: "son 1 ay" =
  /// 16 Ağustos–16 Eylül). TÜFE ise AYLIK yayımlanır ve son açıklanmış aya
  /// kadardır (Temmuz sonu–Ağustos sonu). İki pencere örtüşmüyor; 1A'da
  /// hiç kesişmiyordu. Fark bu yüzden [getiriPct] üzerinden değil, TÜFE
  /// penceresinde YENİDEN hesaplanmış bu nominal üzerinden alınır.
  ///
  /// Endeks yoksa `null` — o zaman [tufeFarki] de yoktur.
  final double? tufeNominalPct;

  /// [tufeNominalPct] ve [tufePct]'in ölçüldüğü ORTAK aralık.
  ///
  /// [start]/[end] ile karıştırılmamalı: onlar dönem kartının aralığı.
  /// Kart bu ikisini ayrıca yazar ki kullanıcı "%31,51 hangi tarihler
  /// arası" sorusunu TÜİK'te doğrulayabilsin.
  final DateTime? tufeBaslangic;
  final DateTime? tufeBitis;

  /// Dönem içinde tahsil edilen nakit temettü (TRY). Yoksa `null`.
  ///
  /// [piyasaTRY]'nin İÇİNDEDİR, [katkiTRY]'de çıkış olarak durur
  /// (`getiriAkisi`). Ayrı satır "bu getirinin şu kadarı nakit olarak elime
  /// geçti" bilgisini verir; toplama İKİNCİ KEZ eklenmez.
  ///
  /// **2026-10-01'e kadar** buradaki not "piyasaTRY içinde ERİR, çünkü
  /// fiyat temettü kadar düşer" diyordu — yanlıştı: fiyat düşüşü seride
  /// vardı, ödenen nakit yoktu; temettü getiriye hiç girmiyordu. Pencere
  /// [piyasaTRY]'nin akış kapısıyla aynı (`temettuArasi`).
  final double? temettuTRY;

  /// Dönem içinde ödenen komisyon (TRY). Yoksa `null`.
  ///
  /// `totalCostTRY` komisyonu zaten içerdiği için `katkiTRY`'nin İÇİNDEDİR;
  /// ayrı satır yalnızca görünürlük sağlar, toplamdan tekrar düşülmez.
  final double? komisyonTRY;

  /// Dönem başı / sonu tür dağılımı (TRY). Seri yoksa `null`.
  final Map<AssetType, double>? dagilimBasi;
  final Map<AssetType, double>? dagilimSonu;

  /// Gün içi ham (TRY) seri — yalnızca [SummaryPeriod.gunluk] doldurur.
  final List<double> sparkline;

  /// Dönem içindeki işlem günlerinden kaçı artıda kapadı.
  ///
  /// `(artida, toplam)`. Gün ayrımı yapılamayan çözünürlükte (`weekly`)
  /// `null`.
  final ({int artida, int toplam})? gunSayimi;

  /// Dönemin akıştan arındırılmış günlük getirisi en yüksek ve en düşük
  /// günü ([PeriodSummaryService.enIyiEnZorGun]). Ölçülemeyen dönemde
  /// (GÜNLÜK, haftalık çözünürlük, < [PeriodSummaryService.enIyiGunAsgari]
  /// gün) `null`. Tek gün ölçülebildiyse ya da ikisi aynı günse `enZor`
  /// `null`.
  final ({DonemGunu enIyi, DonemGunu? enZor})? enIyiEnZorGun;

  /// Kapsamdaki İLK alımın tarihi. Dönem penceresi ([start]) bundan
  /// ESKİYSE ekran aralık çipini buradan başlatır (2026-10-01 emülatör
  /// testi: 5Y çipi "1 Eki 21 – bugün · Dönem başı ₺137.500" yazıyordu,
  /// oysa ilk alım 14 Eyl 2023 — 2021'de portföy yoktu; Grafik kartı
  /// doğru tarihi yazıyordu, Özet yazmıyordu). Lot yoksa `null`.
  final DateTime? ilkAlim;

  const PeriodSummary({
    required this.period,
    required this.start,
    required this.end,
    this.ilkAlim,
    this.baslangicTRY,
    this.sonTRY,
    this.katkiTRY,
    this.piyasaTRY,
    this.getiriPct,
    this.yillikGetiriPct,
    this.enIyi,
    this.enZayif,
    this.tufeFarki,
    this.tufePct,
    this.reelGetiriPct,
    this.tufeNominalPct,
    this.tufeBaslangic,
    this.tufeBitis,
    this.temettuTRY,
    this.komisyonTRY,
    this.dagilimBasi,
    this.dagilimSonu,
    this.sparkline = const [],
    this.gunSayimi,
    this.enIyiEnZorGun,
  });

  /// Dönem kayıpta mı?
  ///
  /// PİYASA hareketine bakar, portföy değerine değil: ₺12.000 alım yapılmış
  /// ve piyasa ₺2.000 kaybetmiş bir dönemde portföy değeri ARTMIŞTIR ama
  /// dönem kayıptadır. Ton anahtarı (kutlama dili yok) bu alana bağlı.
  bool get isNegative => (piyasaTRY ?? 0) < 0;

  /// Gösterilmeye değer mi? Tek bir gerçek sayı olmadan özet gösterilmez.
  bool get isMeaningful => getiriPct != null || enIyi != null;

  /// Ölçüldü ama SIFIR mı?
  ///
  /// `DailySummary.isFlat` ile aynı kural. Sıfır bir YÖN taşımaz: `−₺0` ya da
  /// yeşil bir `+₺0` yazmak olmayan bir hareketi varmış gibi gösterir.
  bool get isFlat =>
      piyasaTRY != null &&
      piyasaTRY!.abs().round() == 0 &&
      (getiriPct?.abs() ?? 0) < 0.005;
}

/// Dönemsel özet hesabı.
///
/// `RecapService` deseni: tamamı saf ve statik. [compute] ağa çıkmaz —
/// `HistoryService` çağrısı ÇAĞIRANIN işi ve sonuç `breakdown` olarak
/// parametreyle gelir. Testler böylece ağ olmadan gerçek veri şekliyle
/// koşabiliyor.
class PeriodSummaryService {
  PeriodSummaryService._();

  /// Bir varlık satırının nakit akışına katkısı (TRY).
  ///
  /// **TEK KAYNAK.** Bu kural daha önce üç yerde ayrı ayrı yazılıydı
  /// (`portfolio_performance_screen._flowOf`, `DailySummary.inflowOnDay`,
  /// ve widget katmanı) — bu projede ons→gram formülünün beş kopyası tam
  /// olarak böyle ayrışmıştı. Yeni hesap buraya bakar.
  ///
  /// Alım para GİRİŞİ (+), satışta ele geçen tutar ÇIKIŞ (−). Silinen lot
  /// akışa girmez: `isActive` hem mezar taşını hem yumuşak silinmiş lot'u
  /// eler.
  ///
  /// **Bu KATKI kuralıdır, getiri kuralı değil (2026-10-01).** Soru "bu
  /// dönem portföye ne kadar para koydum" (birikim disiplini, en iyi/en
  /// zayıf yarışından elenen akışlı pozisyon): temettü kullanıcının
  /// koyduğu ya da çektiği para değildir, burada 0'dır. GETİRİ hesabı
  /// (para ağırlıklı getiri, piyasa etkisi) temettüyü portföyden çıkan
  /// nakit sayar — `getiriAkisi` (gerekçe orada). Alım/satış kuralı tek
  /// yerde durur: bu fonksiyon ona delege eder.
  static double flowOf(Asset a) => a.isDividend ? 0 : getiriAkisi(a);

  /// [start]…[end] penceresinde portföye giren net nakit (TRY).
  ///
  /// Pencere GÜN sınırlarına genişletilir: `addedDate` gün içi bir damga
  /// taşıyor ve dönem başı 00:00 alındığında o günün alımı pencereye
  /// girmiyordu.
  ///
  /// [temettuCikis] `true` iken akış GETİRİ kuralıyla sayılır
  /// (`getiriAkisi`: nakit temettü portföyden çıkan para, −). Piyasa etkisi
  /// ve para ağırlıklı getiri hesabı bunu verir; birikim disiplini
  /// (`ContributionHistoryService`) vermez — orada soru "ne kadar para
  /// koydum" ve temettü koyulan para değildir.
  static double netInflow(
    List<Asset> assets,
    DateTime start,
    DateTime end, {
    int? startExclusiveMs,
    int? endInclusiveMs,
    bool temettuCikis = false,
  }) {
    // [startExclusiveMs] verildiğinde gün yuvarlaması YAPILMAZ: sayım o
    // damgadan SONRA başlar.
    //
    // Neden gerekli: taban (`u.first`) bir SLOT damgasında ölçülüyor ve o
    // slotta zaten portföyde olan varlıklar (`addedDate <= slotTs`) tabanın
    // içinde. Aynı günün erken saatindeki bir alım gün yuvarlamasıyla
    // katkıya da girerse iki kez sayılır. Damga sınırı ikisini ayırır.
    final startMs = startExclusiveMs ?? dayKey(start).millisecondsSinceEpoch;
    // [endInclusiveMs] verildiğinde gün sonuna GENİŞLETİLMEZ: uç değer bir
    // SLOTTA ölçüldüyse (ör. 31 Ağu 00:00), o slottan sonraki alım uç
    // değerin içinde yoktur ve katkıya da girmemelidir (bkz. `piyasaEtkisi`).
    final endMs = endInclusiveMs ??
        DateTime(end.year, end.month, end.day, 23, 59, 59)
            .millisecondsSinceEpoch;

    var total = 0.0;
    for (final a in assets) {
      final ms = a.addedDate.millisecondsSinceEpoch;
      if (startExclusiveMs != null) {
        if (ms <= startExclusiveMs) continue;
      } else if (ms < startMs) {
        continue;
      }
      if (ms > endMs) continue;
      total += temettuCikis ? getiriAkisi(a) : flowOf(a);
    }
    return total;
  }

  /// `(sonrasiMs, sonuMs]` aralığında ödenen nakit temettü (TRY).
  ///
  /// Damga kapısı [piyasaEtkisi]'nin akış kapısıyla AYNI — köprünün
  /// "Bunun nakit temettüsü" satırı tam olarak piyasa rakamına eklenen
  /// temettüyü söylemeli; gün sınırına genişleyen ayrı bir pencere
  /// (`XirrService.dividendsInPeriod`) tabandan önceki bir temettüyü de
  /// sayabilirdi.
  static double temettuArasi(
    List<Asset> lotlar, {
    required int sonrasiMs,
    required int sonuMs,
  }) {
    var toplam = 0.0;
    for (final a in lotlar) {
      if (!a.isActive || !a.isDividend) continue;
      final ms = a.addedDate.millisecondsSinceEpoch;
      if (ms <= sonrasiMs || ms > sonuMs) continue;
      toplam += a.dividendTRY;
    }
    return toplam;
  }

  /// Grafik kartı ve tür dökümünün dönem içi akışı — TEK kural.
  ///
  /// [tabanMs] tabanın ölçüldüğü an (grafiğin pencere içindeki ilk dolu
  /// noktası). Gün içinde kural [DailySummary.gunIciKatki] (ana sayfayla
  /// aynı sayı), diğer dönemlerde [piyasaEtkisi] ile aynı damga sınırı.
  /// İki kart bu kuralı ayrı ayrı yazıyordu (2026-09-24 kod incelemesi).
  static double grafikKatkisi(
    List<Asset> lotlar, {
    required DateTime start,
    required DateTime end,
    required int tabanMs,
    required bool intraday,
  }) =>
      intraday
          ? DailySummary.gunIciKatki(lotlar,
              acilisMs: tabanMs, seansGunu: start, now: end)
          : netInflow(lotlar, start, end,
              startExclusiveMs: tabanMs, temettuCikis: true);

  /// [start]…[end] penceresinde ödenen komisyon (TRY).
  ///
  /// Pencere kuralı [netInflow] ile AYNI olmak zorunda: iki sayı aynı
  /// dönemi anlatmıyorsa köprünün alt satırı toplamla çelişir.
  ///
  /// `commission` varlığın PARA BİRİMİNDE tutuluyor (bkz. `Asset.commission`
  /// notu), bu yüzden `purchaseFxRate` ile çevrilir. Temettü satırlarında
  /// komisyon alanı anlamsız — yalnızca alım/satım taranır.
  static double komisyonInPeriod(
    List<Asset> assets,
    DateTime start,
    DateTime end,
  ) {
    final startMs = dayKey(start).millisecondsSinceEpoch;
    final endMs = DateTime(end.year, end.month, end.day, 23, 59, 59)
        .millisecondsSinceEpoch;

    var toplam = 0.0;
    for (final a in assets) {
      if (!a.isActive) continue;
      if (!a.isBuy && !a.isSell) continue;
      final ms = a.addedDate.millisecondsSinceEpoch;
      if (ms < startMs || ms > endMs) continue;
      // Satış komisyonu satışla aynı anda ödenir: satış kuru (0111;
      // kayıtlı değilse alım kuru — eski davranış).
      toplam += a.commission * (a.isSell ? a.satisKuru : a.purchaseFxRate);
    }
    return toplam;
  }

  /// NaN/sonsuz değerleri `null`'a çevirir.
  ///
  /// `InflationService.realReturnPct` tanımsızı NaN ile bildiriyor;
  /// NaN'ı modele taşımak ekranda "%NaN" yazdırırdı.
  static double? _sonluVeyaNull(double v) => v.isFinite ? v : null;

  /// Dönem başlangıcı — TAKVİMDEN, sabit gün sayısından değil.
  ///
  /// `PortfolioPerformanceScreen.donemBaslangici` ile aynı kural: "1 ay" 30
  /// gün değil, bir önceki ayın AYNI günüdür. Sabit gün sayısı kullanıcının
  /// kurduğu cümleyle uyuşmuyordu — 31 günlük aylarda pencere bir gün eksik,
  /// Şubat'ta iki-üç gün fazla oluyordu.
  ///
  /// Ayın 31'i gibi karşılığı olmayan günler ayın son gününe kırpılır
  /// (31 Mart − 1 ay → 28/29 Şubat), aksi halde DateTime bir sonraki aya
  /// taşardı.
  static DateTime donemBaslangici(DateTime bitis, int ayGeri) {
    final hedefAy = bitis.month - ayGeri;
    var yil = bitis.year;
    var ay = hedefAy;
    while (ay <= 0) {
      ay += 12;
      yil -= 1;
    }
    final ayinSonGunu = DateTime(yil, ay + 1, 0).day;
    final gun = bitis.day > ayinSonGunu ? ayinSonGunu : bitis.day;
    return DateTime(yil, ay, gun);
  }

  /// Dönemin pencere uçları.
  ///
  /// 1A / 3A / 6A / 1Y / 5Y takvimden hesaplanır, YB 1 Ocak'tan; 1H sabit yedi gündür (hafta kavramı
  /// takvim ayına bağlı değil). GÜNLÜK'te pencere ÇİZİLEN SEANS günüdür —
  /// bugün olmak zorunda değil: piyasa kapalıyken `HistoryService` son
  /// seansı döndürür ve hafta sonu çizilen eğri Cuma'nındır.
  static ({DateTime start, DateTime end}) pencere(
    SummaryPeriod period,
    DateTime now, {
    DateTime? seansGunu,
  }) {
    if (period.intraday) {
      final gun = seansGunu ?? dayKey(now);
      return (
        start: dayKey(gun),
        end: DateTime(gun.year, gun.month, gun.day, 23, 59, 59),
      );
    }
    final ayGeri = period.ayGeri;
    // YB: 1 Ocak, yılın ilk günü de dahil (o gün pencere tek gündür).
    final start = period.yilBasindan
        ? yilBasiGunu(now)
        : ayGeri == null
            ? now.subtract(Duration(days: period.days))
            : donemBaslangici(now, ayGeri);
    return (
      start: dayKey(start),
      end: now,
    );
  }

  /// Bir zaman serisinin dönem içindeki ilk ve son ölçümü.
  ///
  /// `y <= 0` slotlar ATLANIR: borsa açılmadan önceki boş slotlar bırakılsa
  /// dönem başı sıfır sanılır ve getiri sonsuza giderdi. Aynı kural
  /// `DailySummary.dayValues` içinde de var.
  static ({double first, double last, int firstTs, int lastTs})? uclar(
    Map<int, double> series, {
    int? fromMs,
    int? toMs,
  }) {
    if (series.isEmpty) return null;
    final keys = series.keys.toList()..sort();

    double? first;
    double? last;
    var firstTs = 0;
    var lastTs = 0;
    for (final k in keys) {
      if (fromMs != null && k < fromMs) continue;
      if (toMs != null && k > toMs) break;
      final v = series[k];
      if (v == null || v <= 0) continue;
      if (first == null) {
        first = v;
        firstTs = k;
      }
      last = v;
      lastTs = k;
    }
    if (first == null || last == null) return null;
    return (first: first, last: last, firstTs: firstTs, lastTs: lastTs);
  }

  /// Bir slot haritasının belirli bir damgadaki değeri (o damgaya kadarki
  /// en son ölçüm).
  static double? _degerAt(Map<int, double> series, int ts) {
    double? out;
    final keys = series.keys.toList()..sort();
    for (final k in keys) {
      if (k > ts) break;
      final v = series[k];
      if (v != null && v > 0) out = v;
    }
    return out;
  }

  /// Türe göre dağılım — verilen damgada.
  static Map<AssetType, double>? _dagilim(
    Map<AssetType, Map<int, double>> byType,
    int ts,
  ) {
    if (byType.isEmpty) return null;
    final out = <AssetType, double>{};
    byType.forEach((tur, seri) {
      final v = _degerAt(seri, ts);
      if (v != null && v > 0) out[tur] = v;
    });
    return out.isEmpty ? null : out;
  }

  /// Dönemin en iyi / en zayıf pozisyonu.
  ///
  /// Ölçüm DÖNEME aittir: her pozisyonun kendi serisinin iki ucu arasındaki
  /// yüzde değişim. Dönem içinde alım yapılan pozisyon ELENİR — miktar
  /// arttığı için serisi zıplar ve o zıplama getiri sanılırdı. Elemek,
  /// yanlış bir şampiyon ilan etmekten iyidir.
  static ({RecapAsset? enIyi, RecapAsset? enZayif}) enIyiEnZayif({
    required Map<String, Map<int, double>> byPosition,
    required int fromMs,
    required int toMs,
    required Set<String> akisliPozisyonlar,
    required String Function(String positionKey) etiket,
  }) {
    final olculebilir = <({String key, double pct})>[];

    byPosition.forEach((key, seri) {
      if (akisliPozisyonlar.contains(key)) return;
      final u = uclar(seri, fromMs: fromMs, toMs: toMs);
      if (u == null || u.first <= 0) return;
      // Tek noktalı seri değişim TAŞIMAZ — iki uç aynı slot ise yüzde 0
      // çıkar ve "değişmedi" ile ayırt edilemez.
      if (u.firstTs == u.lastTs) return;
      olculebilir.add((key: key, pct: (u.last / u.first - 1) * 100));
    });

    if (olculebilir.isEmpty) return (enIyi: null, enZayif: null);
    olculebilir.sort((a, b) => a.pct.compareTo(b.pct));

    final dusuk = olculebilir.first;
    final yuksek = olculebilir.last;

    // En iyi yalnızca GERÇEKTEN artıdaysa, en zayıf yalnızca GERÇEKTEN
    // ekside gösterilir. Kârdaki bir varlığı "en zayıfın" diye sunmak
    // bilgilendirmeyi azarlamaya çevirir (RecapService ile aynı kural).
    return (
      enIyi: yuksek.pct > 0 ? RecapAsset(etiket(yuksek.key), yuksek.pct) : null,
      enZayif: (dusuk.pct < 0 && dusuk.key != yuksek.key)
          ? RecapAsset(etiket(dusuk.key), dusuk.pct)
          : null,
    );
  }

  /// Dönem hareketine TL olarak en çok katkı yapan pozisyon (2026-11-13;
  /// ücretsiz hesabın AI yorum kartındaki kilit cümlesi: "en çok THYAO
  /// etkiledi").
  ///
  /// [enIyiEnZayif] yüzdeye bakar: küçük bir pozisyonun %40'ı portföyü
  /// kıpırdatmaz, "en çok etkileyen" o değildir. Burada etki = serinin iki
  /// ucu arasındaki değer farkı − aradaki akış ([flowOf]: alım +, satış −).
  /// Akış yalnız `(ilk ölçüm, son ölçüm]` içinde düşülür: ilk ölçümden
  /// önceki alım ilk değerin zaten içindedir ([compute]'taki çifte sayım
  /// notu), son ölçümden sonraki alım son değerde yoktur. Akışlı pozisyon
  /// elenmez (en iyi/en zayıftan farkı): akış düşülünce kalan fiyat etkisidir
  /// ve ayın en büyük alımı çoğu zaman en etkili varlıktır.
  ///
  /// [yon] dönem getirisinin işareti; yalnız o yönde etki yapan aday olur
  /// (artan ayda düşen varlığı "etkiledi" diye yazmak yanıltırdı). Aday
  /// yoksa `null`: isim uydurulmaz. Test `portfoy_yorumu_tanitim_test`.
  static String? enEtkiliPozisyon({
    required Map<String, Map<int, double>> byPosition,
    required List<Asset> assets,
    required int fromMs,
    required int toMs,
    required double yon,
    required String Function(String positionKey) etiket,
  }) {
    if (yon == 0 || !yon.isFinite) return null;
    final isaret = yon.sign;
    String? enKey;
    var enEtki = 0.0;
    byPosition.forEach((key, seri) {
      final u = uclar(seri, fromMs: fromMs, toMs: toMs);
      if (u == null || u.firstTs == u.lastTs) return;
      var akis = 0.0;
      for (final a in assets) {
        final ms = a.addedDate.millisecondsSinceEpoch;
        if (ms <= u.firstTs || ms > u.lastTs) continue;
        if (positionKey(a) != key) continue;
        akis += flowOf(a);
      }
      final etki = (u.last - u.first - akis) * isaret;
      if (etki.isFinite && etki > enEtki) {
        enEtki = etki;
        enKey = key;
      }
    });
    final k = enKey;
    return k == null ? null : etiket(k);
  }

  /// Dönem içindeki işlem günlerinden kaçı artıda kapadı.
  ///
  /// Gün başına SON ölçüm alınır ve ardışık günler karşılaştırılır. Nakit
  /// akışından arındırılmaz: bu sayım bir getiri ölçüsü değil, "dönem ne
  /// kadar dalgalıydı" bağlamıdır ve ekranda da öyle etiketlenir.
  static ({int artida, int toplam})? gunSayimi(
    Map<int, double> total, {
    required int fromMs,
    required int toMs,
  }) {
    if (total.isEmpty) return null;

    final gunSon = <int, double>{};
    final keys = total.keys.toList()..sort();
    for (final k in keys) {
      if (k < fromMs || k > toMs) continue;
      final v = total[k];
      if (v == null || v <= 0) continue;
      final d = DateTime.fromMillisecondsSinceEpoch(k);
      gunSon[dayKey(d).millisecondsSinceEpoch] = v;
    }
    if (gunSon.length < 2) return null;

    final gunler = gunSon.keys.toList()..sort();
    var artida = 0;
    for (var i = 1; i < gunler.length; i++) {
      if (gunSon[gunler[i]]! > gunSon[gunler[i - 1]]!) artida++;
    }
    return (artida: artida, toplam: gunler.length - 1);
  }

  /// "En iyi / en zor gün" için asgari ölçülmüş gün sayısı. Daha kısa bir
  /// dönemde iki-üç günün en iyisi "dönemin en iyi günü" diye sunulacak
  /// kadar bilgi taşımaz.
  static const enIyiGunAsgari = 5;

  /// Dönemin akıştan ARINDIRILMIŞ günlük getirisi en yüksek ve en düşük gün.
  ///
  /// ## Arındırma nereden
  /// [gunSayimi] bilinçli olarak arındırmaz (ham "artıda kapandı mı"); bu
  /// soru ise bir GETİRİ sorusu: alım yapılan gün değer zıplar ve o zıplama
  /// "en iyi gün" sanılırdı. Kural `InsightMetricsService
  /// .annualizedVolatility`'nin bar getirisiyle AYNI (2026-10-01):
  /// `r_t = (V_t − F_t) / V_{t−1} − 1`, `F_t` = `(t−1, t]` damga aralığındaki
  /// akış toplamı. Kapı [piyasaEtkisi] ile aynı: slottaki değer
  /// `addedDate <= slot` lotlarını içerir
  /// (`getPortfolioHistoryBreakdownAtResolution.signedQtyOnSlot`), akış o
  /// slota yazılır. İkinci bir arındırma formülü yazılmadı.
  ///
  /// Akış GÜN ölçeğinin kuralıyla sayılır (`gunlukAkis`: alım +, satış −,
  /// nakit temettü YOK). Dönem ölçeğindeki `getiriAkisi` temettüyü çıkış
  /// sayar; tek günde bu, seri kıpırdamadığı hâlde ödeme gününü "+%0,8 en
  /// iyi gün" yapardı. Gerekçe `gunlukAkis` notunda (ana sayfanın günlük
  /// kartıyla aynı karar).
  ///
  /// ## Hangi günler aday
  /// Gün başına SON ölçüm alınır ([gunSayimi] ile aynı). Bir gün yalnızca
  /// bir önceki GERÇEK günle ardışıksa ölçülür:
  ///  · pencerenin ilk günü (öncesi yok) ölçülmez;
  ///  · arada eksik iş günü varsa (boşluk, `y <= 0` slot, haftalık
  ///    çözünürlük) o fark birden çok günün hareketidir, tek gün sayılmaz.
  ///    Aradaki Cumartesi/Pazar boşluk sayılmaz: saatlik ızgara hafta
  ///    sonunu eler, Cuma → Pazartesi ardışıktır;
  ///  · hiç oynamayan gün (hafta sonu/tatil taşıması, `|piyasa| < ₺0,005`)
  ///    aday değildir ama ardışıklığı bozmaz — "en zor gün Cumartesi %0"
  ///    yazmak bilgi değil;
  ///  · [bugun] ve sonrası ölçülmez: gün kapanmadı, sayı akşama değişir;
  ///  · oran pozitif değilse (veri defterle çelişiyor) gün atlanır.
  /// Ölçülen gün [enIyiGunAsgari]'dan azsa `null` — sayı uydurulmaz.
  ///
  /// En iyi gün eksi olabilir (hiç artı gün yoksa); işaret olduğu gibi
  /// taşınır, metin ekranda dürüst kalır. En iyi ile en zor aynı günse
  /// (eşit oranlar) yalnız en iyi döner.
  ///
  /// [byPosition] + [etiket] verilirse her iki güne o günün en çok
  /// etkileyen pozisyonu eklenir ([gunEnCokEtkileyen]; aynı `breakdown`,
  /// yeni istek yok). [etiket] yoksa eklenmez: ham `positionKey`
  /// ("altin|sub:çeyrek|TRY") ekrana çıkmasın.
  static ({DonemGunu enIyi, DonemGunu? enZor})? enIyiEnZorGun(
    Map<int, double> total, {
    required List<Asset> lotlar,
    required int fromMs,
    required int toMs,
    required DateTime bugun,
    Map<String, Map<int, double>> byPosition = const {},
    String Function(String positionKey)? etiket,
  }) {
    if (total.isEmpty) return null;
    final bugunMs = dayKey(bugun).millisecondsSinceEpoch;

    // Gün → o günün son ölçümü (damgasıyla: akış kapısı damgaya bakar).
    final gunSon = <int, ({int ts, double v})>{};
    final keys = total.keys.toList()..sort();
    for (final k in keys) {
      if (k < fromMs || k > toMs) continue;
      final v = total[k];
      if (v == null || v <= 0) continue;
      final g = dayKey(DateTime.fromMillisecondsSinceEpoch(k));
      gunSon[g.millisecondsSinceEpoch] = (ts: k, v: v);
    }
    if (gunSon.length < 2) return null;
    final gunler = gunSon.keys.toList()..sort();

    final akislar = <({int ms, double f})>[
      for (final l in lotlar)
        if (gunlukAkis(l) != 0)
          (ms: l.addedDate.millisecondsSinceEpoch, f: gunlukAkis(l)),
    ]..sort((a, b) => a.ms.compareTo(b.ms));

    final olculen = <DonemGunu>[];
    // Gün → (önceki kapanış damgası, o günün kapanış damgası): en çok
    // etkileyen pozisyon AYNI iki slot arasında ölçülür.
    final damgalar = <DateTime, ({int onceki, int simdi})>{};
    for (var i = 1; i < gunler.length; i++) {
      final gun = gunler[i];
      if (gun >= bugunMs) break;
      final onceki = gunSon[gunler[i - 1]]!;
      final simdi = gunSon[gun]!;
      if (!_ardisikGun(gunler[i - 1], gun)) continue;
      var akis = 0.0;
      for (final a in akislar) {
        if (a.ms <= onceki.ts) continue;
        if (a.ms > simdi.ts) break;
        akis += a.f;
      }
      final piyasa = simdi.v - onceki.v - akis;
      if (piyasa.abs() < 0.005) continue;
      final oran = (simdi.v - akis) / onceki.v;
      if (oran <= 0) continue;
      final g = DateTime.fromMillisecondsSinceEpoch(gun);
      olculen.add(DonemGunu(g, (oran - 1) * 100, piyasaTRY: piyasa));
      damgalar[g] = (onceki: onceki.ts, simdi: simdi.ts);
    }
    if (olculen.length < enIyiGunAsgari) return null;

    var enIyi = olculen.first;
    var enZor = olculen.first;
    for (final g in olculen) {
      if (g.pct > enIyi.pct) enIyi = g;
      if (g.pct < enZor.pct) enZor = g;
    }
    ({String ad, double tl})? etkileyen(DonemGunu g) {
      final d = damgalar[g.gun];
      if (etiket == null || byPosition.isEmpty || d == null) return null;
      return gunEnCokEtkileyen(
        byPosition: byPosition,
        lotlar: lotlar,
        oncekiTs: d.onceki,
        simdiTs: d.simdi,
        yon: g.pct,
        etiket: etiket,
      );
    }

    final iyiEtki = etkileyen(enIyi);
    final enIyiSonuc = DonemGunu(enIyi.gun, enIyi.pct,
        etkileyen: iyiEtki?.ad,
        etkileyenTRY: iyiEtki?.tl,
        piyasaTRY: enIyi.piyasaTRY);
    if (identical(enIyi, enZor) || enZor.pct == enIyi.pct) {
      return (enIyi: enIyiSonuc, enZor: null);
    }
    final zorEtki = etkileyen(enZor);
    return (
      enIyi: enIyiSonuc,
      enZor: DonemGunu(enZor.gun, enZor.pct,
          oGundenBeriPct: oGundenBeriPct(total,
              lotlar: lotlar, gun: enZor.gun, fromMs: fromMs, toMs: toMs),
          etkileyen: zorEtki?.ad,
          etkileyenTRY: zorEtki?.tl,
          piyasaTRY: enZor.piyasaTRY),
    );
  }

  /// Bir günün ([oncekiTs], [simdiTs]] aralığında portföyü [yon] yönünde
  /// en çok hareket ettiren pozisyon ve TL etkisi — "O gün en çok düşüren:
  /// THYAO −₺1.240" (Ar-Ge 15 Kas #2). Saf.
  ///
  /// Etki = pozisyonun iki slottaki değer farkı − aradaki akışı
  /// ([gunlukAkis]: alım +, satış −; [enIyiEnZorGun] ile aynı kural), yani
  /// o gün alınan pozisyonun alım tutarı "taşıdı" sayılmaz.
  ///
  /// Uydurma yok:
  ///  · Bir slotta değeri olmayan pozisyon yalnız aradaki akış bunu
  ///    açıklıyorsa (o gün alındı / tamamen satıldı) 0 sayılır; akışsız
  ///    eksik slot veri boşluğudur, pozisyon ölçülmez (yoksa tüm değeri
  ///    "o günün etkisi" görünürdü).
  ///  · Yalnız günün yönünde etki yapan aday olur (düşen günde yükselen
  ///    varlığı "düşüren" diye yazmak yanlış olurdu); |etki| ₺0,5'in
  ///    altındaysa ("−₺0") aday yok.
  /// Aday yoksa `null`.
  static ({String ad, double tl})? gunEnCokEtkileyen({
    required Map<String, Map<int, double>> byPosition,
    required List<Asset> lotlar,
    required int oncekiTs,
    required int simdiTs,
    required double yon,
    required String Function(String positionKey) etiket,
  }) {
    if (yon == 0 || !yon.isFinite) return null;
    final isaret = yon.sign;
    String? enKey;
    var enEtki = 0.0;
    byPosition.forEach((key, seri) {
      final v0 = seri[oncekiTs];
      final v1 = seri[simdiTs];
      if (v0 == null && v1 == null) return;
      var alim = 0.0;
      var satim = 0.0;
      for (final l in lotlar) {
        final ms = l.addedDate.millisecondsSinceEpoch;
        if (ms <= oncekiTs || ms > simdiTs) continue;
        if (positionKey(l) != key) continue;
        final f = gunlukAkis(l);
        if (f > 0) alim += f;
        if (f < 0) satim += f;
      }
      if (v0 == null && alim == 0) return;
      if (v1 == null && satim == 0) return;
      final etki = (v1 ?? 0) - (v0 ?? 0) - (alim + satim);
      if (!etki.isFinite) return;
      final yonlu = etki * isaret;
      if (yonlu >= 0.5 && yonlu > enEtki) {
        enEtki = yonlu;
        enKey = key;
      }
    });
    final k = enKey;
    return k == null ? null : (ad: etiket(k), tl: enEtki * isaret);
  }

  /// [gun]'ün kapanışından ([total]'ın o günkü SON ölçümü) pencerenin son
  /// ölçümüne kadar akıştan arındırılmış değişim, yüzde. "En zor gün"
  /// satırının altındaki "O günden beri +%6,1" (sakinlik, 2026-11-12). Saf.
  ///
  /// ## Kaynak ve kural
  /// Seri [enIyiEnZorGun]'ün okuduğu seriyle AYNI (`breakdown.total`, aynı
  /// pencere, aynı `v > 0` kapısı); ikinci bir seri çekilmez. Getiri TEK
  /// hesaptan: [paraAgirlikliGetiriPct] (Özet'in yüzdesi). Arada alım
  /// yapıldıysa değer zıplaması "toparlandı" sanılmasın diye akış çıkarılır.
  /// Akış DÖNEM ölçeğinin kuralıyla sayılır ([getiriAkisi], temettü dahil):
  /// birden çok günü kapsayan bir getiri sorusu, temettü burada gerçek gelir
  /// (`gunlukAkis` notu: tek gün ölçeğinde dışarıda kalma sebebi bu
  /// pencerede yok). Ağırlık damgadan: akışın pencerede kaldığı süre payı.
  ///
  /// ## `null` — satır yok, sayı uydurulmaz
  ///   · seri boş ya da [gun]'de pencere içinde ölçüm yok;
  ///   · [gun] serinin son günü (sonrası yok: "o günden beri" boş söz);
  ///   · getiri çözülemedi (ortalama sermaye ≤ 0) ya da sonlu değil.
  static double? oGundenBeriPct(
    Map<int, double> total, {
    required List<Asset> lotlar,
    required DateTime gun,
    required int fromMs,
    required int toMs,
  }) {
    final gunMs = dayKey(gun).millisecondsSinceEpoch;
    ({int ts, double v})? bas;
    ({int ts, double v})? son;
    final keys = total.keys.toList()..sort();
    for (final k in keys) {
      if (k < fromMs || k > toMs) continue;
      final v = total[k];
      if (v == null || v <= 0) continue;
      final g =
          dayKey(DateTime.fromMillisecondsSinceEpoch(k)).millisecondsSinceEpoch;
      if (g == gunMs) bas = (ts: k, v: v);
      son = (ts: k, v: v);
    }
    if (bas == null || son == null) return null;
    final sonGun = dayKey(DateTime.fromMillisecondsSinceEpoch(son.ts))
        .millisecondsSinceEpoch;
    if (sonGun <= gunMs) return null;

    final sure = (son.ts - bas.ts).toDouble();
    final akislar = <DonemAkisi>[
      for (final l in lotlar)
        if (getiriAkisi(l) != 0 &&
            l.addedDate.millisecondsSinceEpoch > bas.ts &&
            l.addedDate.millisecondsSinceEpoch <= son.ts)
          (
            f: getiriAkisi(l),
            w: (son.ts - l.addedDate.millisecondsSinceEpoch) / sure,
          ),
    ];
    final r = paraAgirlikliGetiriPct(bas: bas.v, son: son.v, akislar: akislar);
    return (r == null || !r.isFinite) ? null : r;
  }

  /// İki gün (00:00 damgası) arasında eksik İŞ günü yok mu? Aradaki
  /// Cumartesi/Pazar boşluk sayılmaz (saatlik ızgara onları eler). Gün
  /// farkı saatten değil takvimden: yaz saati geçişinde 23/25 saat olur.
  static bool _ardisikGun(int oncekiMs, int sonrakiMs) {
    final a = DateTime.fromMillisecondsSinceEpoch(oncekiMs);
    final b = DateTime.fromMillisecondsSinceEpoch(sonrakiMs);
    var d = DateTime(a.year, a.month, a.day + 1);
    final hedef = dayKey(b);
    while (d.isBefore(hedef)) {
      if (d.weekday != DateTime.saturday && d.weekday != DateTime.sunday) {
        return false;
      }
      d = DateTime(d.year, d.month, d.day + 1);
    }
    return true;
  }

  /// Bir değer serisinin dönem içi **piyasa etkisi** — "fiyat hareketi bu
  /// dönemde bana ne kazandırdı".
  ///
  /// ## Neden tek fonksiyon (kullanıcı kararı, 2026-09-23)
  /// *"Varlık performans ekranındaki altın grafiği ve değişimi ile
  /// performans ekranında altın seçtiğimde, dönem içi eklemeler dışında
  /// aynı farkı görmem lazım — piyasa etkisi olarak."*
  ///
  /// Aynı soru üç yüzeyde soruluyor: Özet sekmesi ([compute]), Grafik
  /// sekmesinin dönem kartı ("Yalnızca piyasa hareketi") ve tekil varlık
  /// ekranının dönem satırı. Üçü ayrı formül taşıyordu; varlık ekranı hiç
  /// akış düşmüyor, Grafik kartı ise çifte sayım düzeltmesini
  /// (`startExclusiveMs`, 2026-09-16) hiç almamıştı. Bu projede "aynı hesabın
  /// iki kopyası" defalarca ayrıştı — kural artık burada.
  ///
  /// ## Formül
  /// `piyasa = (son − ilk) − katkı`; katkı, tabanın ÖLÇÜLDÜĞÜ slottan
  /// ([uclar] `firstTs`) SONRA giren net nakittir. O slotta zaten elde olan
  /// lot tabanın içindedir, bir daha düşülmez.
  ///
  /// Doğrusaldır: seriler ve lot kümeleri toplanabilir olduğu için
  /// pozisyon bazında hesaplanan etkilerin toplamı, tür filtresinin
  /// etkisine eşittir (Σ parça == bütün).
  ///
  /// [canliSon] verilirse son değer olarak O kullanılır — grafiğin sağ ucu
  /// canlı kotasyona sabitlendiği için "grafik başı ile sonu arasındaki
  /// fark" budur. Sıfırsa iki anlamı var: elde açık pozisyon kalmadıysa
  /// (hepsi satıldı) 0 bir ÖLÇÜMDÜR ve kullanılır; pozisyon varsa fiyat
  /// bilinmiyordur, serinin son değerine düşülür. Eskiden her sıfır "ölçüm
  /// yok" sayılıyordu: bugün her şeyini satan kullanıcıda uç satış öncesi
  /// değerde kalıyor, satış geliri katkıdan düşülünce piyasa etkisi satış
  /// tutarı kadar şişiyordu (ölçüldü: ≈+₺500 yerine +₺41.400 / %102,
  /// 2026-09-24 kod incelemesi).
  ///
  /// ## Temettü piyasanın İÇİNDE (2026-10-01, "tek getiri dili")
  /// Katkı GETİRİ akışıdır (`getiriAkisi`): nakit temettü portföyden çıkan
  /// para (−). Seri ödenen nakdi taşımadığı için `piyasa = brüt − katkı`
  /// temettüyü otomatik olarak geri ekler; [temettu] o tutarı ayrıca
  /// taşır (köprünün "Bunun nakit temettüsü" satırı). Köprü değişmezi
  /// `ilk + katkı + piyasa = son` aynen durur; katkı artık NET akıştır
  /// (eklenen − satıştan çekilen − nakit alınan temettü).
  ///
  /// Neden "piyasa = fiyat + temettü, katkı yalnız alım/satım, köprüye ayrı
  /// −temettü satırı" değil: kural tek fonksiyonda (`getiriAkisi`) durunca
  /// Grafik kartı ("Katkın + piyasa = birikim"), tür dökümü, varlık ekranı
  /// ve GÜNLÜK aynı anda doğru olur; ayrı satır her yüzeye üçüncü bir
  /// kalem eklemek ve Σ parça == bütün'ü her birinde yeniden kurmak
  /// demekti. Etiket "Net katkın" olarak düzeltildi.
  ///
  /// Seri iki uç taşımıyorsa `null` — sayı uydurulmaz.
  static ({
    double ilk,
    double son,
    int ilkTs,
    int sonTs,
    double brut,
    double katki,
    double piyasa,
    double temettu,
    double taban,
    double? pct,
    int olcumSonuMs,
    int akisSonuMs,
  })? piyasaEtkisi({
    required Map<int, double> seri,
    required List<Asset> lotlar,
    required DateTime start,
    required DateTime end,
    double? canliSon,
  }) {
    final u = uclar(seri,
        fromMs: start.millisecondsSinceEpoch, toMs: end.millisecondsSinceEpoch);
    if (u == null) return null;
    final canli = canliSon != null &&
        (canliSon > 0 ||
            (canliSon == 0 &&
                lotlar.isNotEmpty &&
                DailySummary.acikPozisyonYok(lotlar)));
    final son = canli ? canliSon : u.last;
    // Katkının SAĞ sınırı uç değerin ölçüldüğü an (2026-10-01).
    //
    // Uç canlıysa (bugünkü toplam) bugün yapılan her alım içindedir; sınır
    // gün sonu kalır. Uç bir SLOTSA (TÜFE hizası: 31 Ağu 00:00) o slottan
    // sonraki alım değerin içinde YOK ama gün sonuna genişleyen sınır onu
    // katkıya yazıyordu. Ölçüldü: ayın son günü ₺50.000 alan kullanıcının
    // %3'lük ayı −%31 görünüyordu — alım hem değerden eksik hem katkıdan
    // düşülmüş.
    final akisSonuMs = canli ? null : u.lastTs;
    final katki = netInflow(lotlar, start, end,
        startExclusiveMs: u.firstTs,
        endInclusiveMs: akisSonuMs,
        temettuCikis: true);
    final brut = son - u.first;
    // Canlı uçta dönem ŞİMDİ biter; slot ucunda son slotta.
    final sonTs = canli ? end.millisecondsSinceEpoch : u.lastTs;
    final akisSonu = akisSonuMs ??
        DateTime(end.year, end.month, end.day, 23, 59, 59)
            .millisecondsSinceEpoch;
    // Yüzdenin paydası: dönemin ortalama sermayesi (`ortalamaSermaye`).
    final sermaye = ortalamaSermaye(
      lotlar: lotlar,
      bas: u.first,
      basTs: u.firstTs,
      sonTs: sonTs,
      akisSonuMs: akisSonu,
    );
    final piyasa = brut - katki;
    return (
      ilk: u.first,
      son: son,
      ilkTs: u.firstTs,
      sonTs: u.lastTs,
      brut: brut,
      katki: katki,
      piyasa: piyasa,
      temettu: temettuArasi(lotlar, sonrasiMs: u.firstTs, sonuMs: akisSonu),
      olcumSonuMs: sonTs,
      akisSonuMs: akisSonu,
      // Eski payda (baş + POZİTİF katkı) — yalnızca tutar eşikleri için;
      // yüzde artık [pct] (para ağırlıklı getiri).
      taban: u.first + (katki > 0 ? katki : 0),
      pct: sermaye == null
          ? null
          : paraAgirlikliGetiri(
              lotlar: lotlar,
              bas: u.first,
              son: son,
              basTs: u.firstTs,
              sonTs: sonTs,
              akisSonuMs: akisSonu,
              piyasa: piyasa,
              sermaye: sermaye,
            ),
    );
  }

  /// Dönemin PARA AĞIRLIKLI getirisi (yüzde) — dönem içi IRR.
  ///
  /// Akış kümesi ve ağırlıklar [ortalamaSermaye] ile AYNI (damga kapısı
  /// `(basTs, akisSonuMs]`); hesap ve gerekçe `paraAgirlikliGetiriPct`'te
  /// (best practice kıyası, 2026-10-01). Kök yoksa Dietz sonucu.
  static double paraAgirlikliGetiri({
    required List<Asset> lotlar,
    required double bas,
    required double son,
    required int basTs,
    required int sonTs,
    required int akisSonuMs,
    required double piyasa,
    required double sermaye,
  }) {
    final akislar = [
      for (final a in donemAkislari(
          lotlar: lotlar,
          basTs: basTs,
          sonTs: sonTs,
          akisSonuMs: akisSonuMs))
        (f: a.f, w: a.w),
    ];
    return paraAgirlikliGetiriPct(bas: bas, son: son, akislar: akislar) ??
        piyasa / sermaye * 100;
  }

  /// Dönemin akış kümesi — [ortalamaSermaye], [paraAgirlikliGetiri] ve
  /// reel getirinin ORTAK girdisi.
  ///
  /// Kapı `(basTs, akisSonuMs]`, tutar `getiriAkisi` (temettü çıkış),
  /// ağırlık akışın dönemde KALDIĞI sürenin payı. Üç hesap bu listeyi ayrı
  /// ayrı kuruyordu; biri temettüyü alıp öteki almasa yüzde ile payda
  /// farklı akış kümelerini ölçerdi.
  static List<({double f, double w, int ms})> donemAkislari({
    required List<Asset> lotlar,
    required int basTs,
    required int sonTs,
    required int akisSonuMs,
  }) {
    final sure = sonTs - basTs;
    final out = <({double f, double w, int ms})>[];
    for (final a in lotlar) {
      final f = getiriAkisi(a);
      if (f == 0) continue;
      final ms = a.addedDate.millisecondsSinceEpoch;
      if (ms <= basTs || ms > akisSonuMs) continue;
      final w = sure <= 0 ? 0.0 : ((sonTs - ms) / sure).clamp(0.0, 1.0);
      out.add((f: f, w: w, ms: ms));
    }
    return out;
  }

  /// Dönemin ORTALAMA sermayesi (TRY) — Modified Dietz paydası; yüzde artık
  /// [paraAgirlikliGetiri] ile kesinleşir, bu payda onun kapısı ve yedeği.
  ///
  /// ## Neden (kullanıcı bildirimi ve önerisi, 2026-10-01)
  /// *"1 ay içerisinde TÜFE'yle karşılaştırılan değerde dönem içi
  /// eklemeleri de dahil ediyor."* Eski payda `baş + max(katkı, 0)` idi:
  /// ayın son günü eklenen para ayın TAMAMINDA çalışmış sayılıyor, yüzde
  /// sıfıra doğru eziliyordu (₺100.000 ile başlayıp %3 kazanan, 29'unda
  /// ₺100.000 ekleyen kullanıcıya %1,55). Kullanıcının önerisi: piyasa
  /// etkisi dönem içinde ORTALAMA olarak çalışan sermayeye bölünsün,
  /// eklenen para piyasanın kazandırdığını bozmasın.
  ///
  /// ## Formül
  ///     sermaye = baş + Σ F_i × (T_son − t_i) / (T_son − T_baş)
  /// Her akış dönemde KALDIĞI süre oranında sayılır: ayın ilk günü eklenen
  /// para tam, son günü eklenen neredeyse hiç. Satış (F < 0) da aynı
  /// ağırlıkla sermayeden düşer — satılan para o günden sonra çalışmadı.
  /// Nakit temettü de satış gibi ÇIKIŞTIR (`getiriAkisi`, 2026-10-01).
  ///
  /// **Neden zaman ağırlıklı (TWR) değil.** TWR her slotu ayrı zincirler
  /// ve TRY "Piyasa" satırıyla İŞARETİ ayrışabilir (₺ eksi, % artı). Bu
  /// payda yalnızca ölçeği değiştirir: yüzde her zaman `piyasaTRY`'nin
  /// işaretini taşır ve köprüyle aynı hikâyeyi anlatır. Akış yoksa payda
  /// `baş`tır — eski sayıyla birebir.
  ///
  /// Damga kapısı `piyasaEtkisi` ile aynı: akış `(T_baş, akisSonuMs]`
  /// aralığında sayılır. Payda pozitif değilse `null` (tümü satılıp
  /// yeniden alınmayan dönem gibi) — sayı uydurulmaz.
  static double? ortalamaSermaye({
    required List<Asset> lotlar,
    required double bas,
    required int basTs,
    required int sonTs,
    required int akisSonuMs,
  }) {
    var sermaye = bas;
    for (final a in donemAkislari(
        lotlar: lotlar,
        basTs: basTs,
        sonTs: sonTs,
        akisSonuMs: akisSonuMs)) {
      sermaye += a.f * a.w;
    }
    return sermaye > 0 ? sermaye : null;
  }

  /// TEK pozisyonun piyasa etkisi — BİRİM seriden ve lot miktarlarından.
  ///
  /// `piyasa = son miktar × son birim − baş miktar × baş birim − katkı`
  ///
  /// ## Neden [piyasaEtkisi] değil (emülatörde ölçüldü, 2026-09-23)
  /// Varlık ekranı önce pozisyon serisini [piyasaEtkisi]'ne veriyordu. Bugün
  /// AÇILAN pozisyonda (100 gr gram, bugün alındı) ekran **−₺619.300**
  /// yazdı: pozisyon serisinin ilk dolu slotu alımı zaten içeriyordu
  /// (gün içi motor alım saatini 5 dk'lık kovaya YUVARLAYARAK kapılıyor:
  /// 14:32'lik alım 14:30 slotunda var), `startExclusiveMs` ise ham damgayı
  /// kullanıp aynı alımı katkıya da yazıyordu. Motorun kapısını burada
  /// kopyalamak — bir önceki `miktarDamgada` düzeltmesinin düştüğü tuzak.
  ///
  /// Bu fonksiyon motorun POZİSYON değerine hiç dokunmaz: baş/son miktar
  /// lot listesinden, baş/son fiyat birim seriden gelir. Baş miktar ile
  /// katkı AYNI damgayla (`u.firstTs`) ayrılır, yani her lot ya tabandadır
  /// ya katkıdadır — ikisinde birden olamaz.
  ///
  /// Dönem içinde açılan pozisyonda taban 0, katkı alış tutarıdır: kazanç
  /// ALIŞ FİYATINDAN ölçülür ("kazanç hesaplanarak yazılmalı"). Dönem
  /// başında elde olan lot'lar için sonuç, Performans'ın tür filtresindeki
  /// payıyla aynıdır (Σ parça == bütün).
  ///
  /// [canliBirim] grafiğin sağ ucudur; yoksa serinin son değeri.
  static ({double piyasa, double katki, double basMiktar, double sonMiktar})?
      birimPiyasaEtkisi({
    required Map<int, double> birimSeri,
    required List<Asset> lotlar,
    required DateTime start,
    required DateTime end,
    double? canliBirim,
  }) {
    final u = uclar(birimSeri,
        fromMs: start.millisecondsSinceEpoch, toMs: end.millisecondsSinceEpoch);
    if (u == null) return null;
    final sonBirim =
        (canliBirim != null && canliBirim > 0) ? canliBirim : u.last;
    final endMs = end.millisecondsSinceEpoch;
    var bas = 0.0;
    var son = 0.0;
    for (final l in lotlar) {
      // Temettü/mezar taşı miktar taşımaz; silinen lot hiç olmamış sayılır.
      if (l.isQuantityNeutral || !l.isActive) continue;
      final q = l.isSell ? -l.quantity : l.quantity;
      final ms = l.addedDate.millisecondsSinceEpoch;
      if (ms <= u.firstTs) bas += q;
      if (ms <= endMs) son += q;
    }
    // Temettü ÇIKIŞ (`getiriAkisi`): pozisyonun nakit temettüsü piyasa
    // etkisine eklenir — Performans'ın tür filtresi de aynı kuralla sayar,
    // Σ parça == bütün korunur (2026-10-01). Yüzde (ürünün birim hareketi)
    // temettüyü bilmez ve bilmemeli: o, sahibin değil ürünün sorusu.
    final katki = netInflow(lotlar, start, end,
        startExclusiveMs: u.firstTs, temettuCikis: true);
    return (
      piyasa: son * sonBirim - bas * u.first - katki,
      katki: katki,
      basMiktar: bas,
      sonMiktar: son,
    );
  }

  /// Tam özeti kurar.
  ///
  /// Saf: ağ yok, `DateTime.now()` yok — [now] parametreyle gelir.
  ///
  /// [gunlukOzet] yalnızca [SummaryPeriod.gunluk] için verilir ve verildiğinde
  /// günlük rakamlar ONDAN okunur. **İkinci bir günlük hesap YAZILMAZ:**
  /// widget, Live Activity, üst kart ve bu sekme aynı rakamı göstermek
  /// ZORUNDA (bkz. `daily_summary.dart` "Değişmezler"). Burada ayrı bir
  /// formül kurmak o değişmezi sessizce kırardı.
  /// Kapsamdaki ilk AKTİF alımın tarihi; alım yoksa `null`.
  /// Grafik kartının "ilk alımdan itibaren çiz" kuralıyla aynı kaynak
  /// (`effectiveStart`): iki yüzey aynı tarihi yazsın.
  static DateTime? ilkAlimTarihi(List<Asset> lotlar) {
    DateTime? ilk;
    for (final a in lotlar) {
      if (!a.isBuy || !a.isActive) continue;
      if (ilk == null || a.addedDate.isBefore(ilk)) ilk = a.addedDate;
    }
    return ilk;
  }

  static PeriodSummary compute({
    required SummaryPeriod period,
    required List<Asset> assets,
    required PortfolioHistoryBreakdown breakdown,
    required DateTime now,
    DailySummary? gunlukOzet,
    double? inflationPct,
    Map<DateTime, double>? tufeEndeksi,
    String Function(String positionKey)? etiket,
    DateTime? pencereBaslangici,
    double? canliSon,
    Map<AssetType, double>? canliDagilim,
  }) {
    // [tufeEndeksi]: aylık TÜFE endeksi (ay başı → değer). Verilirse
    // `reelGetiriPct` REEL PARA AĞIRLIKLI getiridir (akışlar kendi
    // tarihlerinin fiyat düzeyinde); verilmez ama [inflationPct] verilirse
    // kapalı formül. Gerekçe `reelParaAgirlikliGetiriPct`.
    // [canliSon]: dönemin sağ ucu olarak CANLI kapsam toplamı
    // (`DailySummary.kapsamToplami`). Pencere bugünde bitiyorsa verilmeli —
    // serinin son slotu bugünkü alımları içermez ama katkı onları sayar,
    // uç canlıya bağlanmazsa piyasa etkisi o alımların değeri kadar eksik
    // çıkar (2026-09-24; Grafik kartı ucunu zaten canlıya bağlıyor).
    // Geçmişte biten pencerede (TÜFE hizalaması) verilmez.
    // [canliDagilim]: aynı canlı ucun türe göre dağılımı
    // (`DailySummary.kapsamDagilimi`). Verilirse "dönem sonu" dağılımı ondan
    // okunur; verilmezse son ölçülen slottan (bugünkü alımlar eksik).
    // [pencereBaslangici] verildiğinde takvimden TÜRETİLEN başlangıç
    // yerine o kullanılır. Tek çağıranı `RealReturnService`: TÜFE
    // karşılaştırmasında pencere endeksin son açıklanmış ayından gelir,
    // bugünden değil (gerekçe orada). Dışarıdan pencere geçirmek yerine
    // `now`'ı oynatmak yetmezdi — `pencere()` başlangıcı `now`'dan
    // türetiyor ve hizalama geri alınırdı.
    final p = pencereBaslangici == null
        ? pencere(period, now, seansGunu: breakdown.seansGunu)
        : (start: dayKey(pencereBaslangici), end: now);
    final fromMs = p.start.millisecondsSinceEpoch;
    final toMs = p.end.millisecondsSinceEpoch;

    // ── GÜNLÜK: ortak katmana DELEGE ────────────────────────────────────
    if (period.intraday && gunlukOzet != null) {
      final u = uclar(breakdown.total, fromMs: fromMs, toMs: toMs);
      // Katkı ortak katmanın DÜŞTÜĞÜ akıştır — ayrı hesaplanırsa köprü
      // (başlangıç + katkı + piyasa = son) tutmaz (2026-09-24).
      final katki = gunlukOzet.inflowTRY;
      return PeriodSummary(
        period: period,
        start: p.start,
        end: p.end,
        baslangicTRY: gunlukOzet.sparkline.isEmpty
            ? u?.first
            : gunlukOzet.sparkline.first,
        sonTRY:
            gunlukOzet.sparkline.isEmpty ? u?.last : gunlukOzet.sparkline.last,
        katkiTRY: katki,
        // Ortak katman zaten nakit akışından ARINDIRMIŞ rakamı veriyor.
        piyasaTRY: gunlukOzet.changeTRY,
        getiriPct: gunlukOzet.changePct,
        sparkline: gunlukOzet.sparkline,
        dagilimBasi: _dagilim(breakdown.byType, fromMs),
        dagilimSonu: _dagilim(breakdown.byType, toMs),
        enIyi:
            _gunIciEnHareketli(breakdown, fromMs, toMs, assets, etiket)?.enIyi,
        enZayif: _gunIciEnHareketli(breakdown, fromMs, toMs, assets, etiket)
            ?.enZayif,
      );
    }

    // ── Dönem uçları + piyasa etkisi — ORTAK fonksiyon ──────────────────
    final pe = piyasaEtkisi(
      seri: breakdown.total,
      lotlar: assets,
      start: p.start,
      end: p.end,
      canliSon: canliSon,
    );
    if (pe == null) {
      // Seri yok: HİÇBİR sayı uydurulmaz. Ekran "henüz veri yok" der.
      return PeriodSummary(
        period: period,
        start: p.start,
        end: p.end,
      );
    }

    // Katkı, serinin GERÇEK ilk ölçümünden sayılır — `p.start`'tan değil.
    //
    // **Çifte sayım (kullanıcı bildirimi, 2026-09-16).** `u.first` serinin
    // ilk DOLU slotudur ve pencere başından sonra olabilir: yeni kullanıcıda
    // portföy o tarihte henüz boştur, ya da fiyat serisi o aralığı
    // kapsamaz. İkisi ayrıştığında aradaki alımlar HEM `u.first` değerinin
    // içinde (varlık o slotta zaten portföyde) HEM de `netInflow`'da
    // sayılıyordu; formül onları iki kez düşüyordu.
    //
    // Ölçüldü: pencere 31.08.2025 başlıyor, seri 15.09.2025'te; 08.09'da
    // alınan ₺195.879'luk altın iki kez sayılıp getiri %20,73 yerine
    // −%7,30 çıkıyordu. Portföyü 4'e katlamış bir kullanıcı ana ekranda
    // "enflasyonun 38,81 puan gerisindesin" görüyordu.
    //
    // Doğrusu: taban hangi ANDA ölçüldüyse katkı da o andan sonrasını
    // saymalı. `u.firstTs` o an.
    // Sınır DAMGA bazlı: `u.firstTs` slotunda zaten portföyde olan varlık
    // (`addedDate <= slotTs`) tabanın içinde ve katkıya girmemeli; o
    // damgadan sonraki alım ise gerçek bir katkıdır.
    //
    // Kural artık `piyasaEtkisi` içinde — Grafik kartı ve varlık ekranı da
    // AYNI fonksiyonu çağırıyor (2026-09-23).
    final katki = pe.katki;
    final piyasa = pe.piyasa;

    // Temettü ve komisyon: köprünün ALT SATIRLARI, ayrı bileşen değil.
    // İkisi de zaten mevcut sayıların içinde (alan notlarına bakın); burada
    // yalnızca görünür kılınıyorlar. Sıfırsa `null` taşınır ki ekran hiç
    // olmayan bir satırı "₺0" diye çizmesin. Temettü piyasa etkisinin
    // KENDİ kapısından gelir (`pe.temettu`): satır, piyasa rakamına
    // gerçekten eklenen tutarı söyler.
    final temettu = pe.temettu.abs() < 0.005 ? null : pe.temettu;
    final komisyonHam = komisyonInPeriod(assets, p.start, p.end);
    final komisyon = komisyonHam.abs() < 0.005 ? null : komisyonHam;

    // Payda: dönem başı + POZİTİF katkı. Negatif katkı (net satış)
    // eklenmez — satılan para artık piyasada değil.
    // Yüzdenin paydası ORTALAMA sermaye (2026-10-01, `ortalamaSermaye`):
    // dönem içi eklemeler ayın tamamında çalışmış sayılmaz. TRY köprüsü
    // aynı kaldı.
    final pct = pe.pct;

    // Yıllık oran yalnızca ÖLÇÜLEN pencere bir yılı aşınca (GIPS; alan
    // notu `yillikGetiriPct`). Dönem de 1Y'den uzun olmalı: takvimden
    // türeyen 1Y penceresi artık yıllarda 366 gün sürer, saat payıyla
    // 365'i aşar; 1Y'nin toplamı zaten yıllık orandır.
    final olculenGun =
        (pe.olcumSonuMs - pe.ilkTs) / Duration.millisecondsPerDay;
    final yillik = (pct != null &&
            period.days > SummaryPeriod.birYil.days &&
            olculenGun > 365 &&
            pct > -100)
        ? _sonluVeyaNull(
            (math.pow(1 + pct / 100, 365 / olculenGun) - 1) * 100)
        : null;

    // Reel: endeks varsa para ağırlıklı (her akış kendi fiyat düzeyinde),
    // yoksa ve yalnız toplam TÜFE varsa kapalı formül.
    double? reel;
    if (pct != null && tufeEndeksi != null) {
      reel = reelParaAgirlikliGetiriPct(
        bas: pe.ilk,
        son: pe.son,
        // Uçların fiyat düzeyi PENCERE uçlarında (TÜFE penceresi:
        // `seriBaslangici`/`seriBitisi`): nominal o pencereye atfedilip
        // TÜFE ile kıyaslanıyor; haftalık serinin ilk slotu (Pazartesi)
        // pencere başından bir gün sonra düşebiliyor ve ölçüm anı
        // alınırsa akışsız portföyde bile kapalı formülden sapardı.
        basAn: p.start,
        sonAn: p.end,
        akislar: [
          for (final a in donemAkislari(
              lotlar: assets,
              basTs: pe.ilkTs,
              sonTs: pe.olcumSonuMs,
              akisSonuMs: pe.akisSonuMs))
            (f: a.f, w: a.w, an: DateTime.fromMillisecondsSinceEpoch(a.ms)),
        ],
        endeks: tufeEndeksi,
      );
    } else if (pct != null && inflationPct != null) {
      reel = InflationService.realReturnPct(pct, inflationPct);
    }

    // Dönem içinde AKIŞ görmüş pozisyonlar en iyi/en zayıf yarışından
    // elenir (miktar değişimi getiri sanılmasın).
    final akisli = <String>{};
    for (final a in assets) {
      final ms = a.addedDate.millisecondsSinceEpoch;
      if (ms < fromMs || ms > toMs) continue;
      if (flowOf(a) == 0) continue;
      akisli.add(positionKey(a));
    }

    final uclar2 = enIyiEnZayif(
      byPosition: breakdown.byPosition,
      fromMs: fromMs,
      toMs: toMs,
      akisliPozisyonlar: akisli,
      etiket: etiket ?? (k) => k,
    );

    final donemEgrisi =
        donemSerisi(breakdown.total, fromMs: fromMs, toMs: toMs);
    return PeriodSummary(
      period: period,
      start: p.start,
      end: p.end,
      ilkAlim: ilkAlimTarihi(assets),
      baslangicTRY: pe.ilk,
      sonTRY: pe.son,
      katkiTRY: katki,
      piyasaTRY: piyasa,
      getiriPct: pct,
      yillikGetiriPct: yillik,
      enIyi: uclar2.enIyi,
      enZayif: uclar2.enZayif,
      tufeFarki: (pct != null && inflationPct != null)
          ? InflationService.spreadPoints(pct, inflationPct)
          : null,
      tufePct: inflationPct,
      // Bileşik reel getiri puan farkının YANINDA taşınır (alan notuna
      // bakın). NaN filtrelenir: −%100 enflasyonda payda sıfırlanıyor ve
      // `realReturnPct` tanımsızı NaN ile bildiriyor — NaN'ı ekrana
      // taşımak "%NaN" yazdırırdı.
      reelGetiriPct: reel == null ? null : _sonluVeyaNull(reel),
      temettuTRY: temettu,
      komisyonTRY: komisyon,
      dagilimBasi: _dagilim(breakdown.byType, pe.ilkTs),
      // Sonu ve eğri de rakamla AYNI uca bakar (2026-09-24 kod incelemesi):
      // `sonTRY` canlıyken dağılım ve eğri son slotta kalıyordu.
      dagilimSonu: canliDagilim == null
          ? _dagilim(breakdown.byType, pe.sonTs)
          : (canliDagilim.isEmpty ? null : canliDagilim),
      gunSayimi: gunSayimi(breakdown.total, fromMs: fromMs, toMs: toMs),
      enIyiEnZorGun: enIyiEnZorGun(breakdown.total,
          lotlar: assets,
          fromMs: fromMs,
          toMs: toMs,
          bugun: now,
          byPosition: breakdown.byPosition,
          etiket: etiket),
      sparkline: [
        ...donemEgrisi,
        if (donemEgrisi.isNotEmpty && donemEgrisi.last != pe.son) pe.son,
      ],
    );
  }

  /// Dönem penceresine düşen HAM (TRY) değer serisi — eğri çizimi için.
  ///
  /// 1Y bloğundaki "yıl eğrisi" bunu kullanıyor. Daha önce yalnızca GÜNLÜK
  /// dalı `sparkline`'ı dolduruyordu, dolayısıyla o blok ÖLÜ KODDU: kart
  /// `sparkline.length >= 2` kapısının arkasındaydı ve dizi her zaman
  /// boştu, yani hiç çizilmiyordu (sessiz eksik — hata vermiyor,
  /// görünmüyor).
  ///
  /// `y <= 0` slotlar atlanır: veri başlamadan önceki boş slotlar bırakılsa
  /// eğri sıfırdan zıplayarak başlar ve gerçek hareket düzleşir. Aynı kural
  /// `DailySummary.dayValues` ve [uclar] içinde de var.
  ///
  /// Normalize EDİLMEZ — çizim tarafı `DailySummary.normalizeForSparkline`
  /// ile ölçekliyor ve o kural ortak katmanda tek yerde duruyor.
  static List<double> donemSerisi(
    Map<int, double> total, {
    required int fromMs,
    required int toMs,
  }) {
    if (total.isEmpty) return const [];
    final keys = total.keys.toList()..sort();
    final out = <double>[];
    for (final k in keys) {
      if (k < fromMs) continue;
      if (k > toMs) break;
      final v = total[k];
      if (v == null || v <= 0) continue;
      out.add(v);
    }
    // Tek noktalı bir "eğri" yanıltıcıdır; çizim tarafı da iki nokta
    // istiyor. Boş dönmek o kapıyı kapatır.
    return out.length < 2 ? const [] : out;
  }

  /// Gün içinde en çok hareket eden pozisyon.
  static ({RecapAsset? enIyi, RecapAsset? enZayif})? _gunIciEnHareketli(
    PortfolioHistoryBreakdown breakdown,
    int fromMs,
    int toMs,
    List<Asset> assets,
    String Function(String)? etiket,
  ) {
    if (breakdown.byPosition.isEmpty) return null;
    final akisli = <String>{};
    for (final a in assets) {
      final ms = a.addedDate.millisecondsSinceEpoch;
      if (ms < fromMs || ms > toMs) continue;
      if (flowOf(a) == 0) continue;
      akisli.add(positionKey(a));
    }
    return enIyiEnZayif(
      byPosition: breakdown.byPosition,
      fromMs: fromMs,
      toMs: toMs,
      akisliPozisyonlar: akisli,
      etiket: etiket ?? (k) => k,
    );
  }

  /// Kayıptaki dönemde gösterilecek bağlam cümlesi.
  ///
  /// **Ton anahtarı (`RETENTION_STRATEJISI.md` §8).** Kayıp anında uyarı
  /// dili ("Portföyün düştü!") panik satışı tetikler; kutlama dili ise
  /// Monzo Wrapped'in eleştirildiği hatadır. İkisi de yok. Yerine DAHA UZUN
  /// pencere bağlamı verilir: "Bu ay ekside. Yıl hâlâ +%31,8."
  ///
  /// Öneri/eylem dili de YOK (§9 SPK): durum bildirilir, eylem önerilmez.
  /// [uzunDonemPct] yoksa yalnızca nötr durum cümlesi döner.
  /// Dönemin cümle içinde kullanılan adı ("Bu ay", "Bu yıl").
  ///
  /// Hem ton cümlesi hem paylaşım başlığı buradan okur — iki yerde ayrı
  /// yazılsa biri güncellenip öteki kalırdı.
  static String donemAdi(SummaryPeriod p) => switch (p) {
        SummaryPeriod.gunluk => 'Bugün',
        SummaryPeriod.birHafta => 'Bu hafta',
        SummaryPeriod.birAy => 'Bu ay',
        SummaryPeriod.ucAy => 'Bu üç ay',
        SummaryPeriod.altiAy => 'Bu altı ay',
        SummaryPeriod.birYil => 'Bu yıl',
        SummaryPeriod.besYil => 'Bu beş yıl',
        SummaryPeriod.yilBasi => 'Yıl başından beri',
      };

  static String tonCumlesi(PeriodSummary s, {double? uzunDonemPct}) {
    final ad = donemAdi(s.period);

    if (s.isFlat) return '$ad piyasa hareketi yok.';

    if (s.isNegative) {
      if (uzunDonemPct != null && uzunDonemPct > 0) {
        final v = uzunDonemPct.toStringAsFixed(1).replaceAll('.', ',');
        return '$ad ekside. Daha uzun pencerede hâlâ +%$v.';
      }
      return '$ad ekside.';
    }

    if (uzunDonemPct != null && uzunDonemPct < 0) {
      final v = uzunDonemPct.abs().toStringAsFixed(1).replaceAll('.', ',');
      return '$ad artıda. Daha uzun pencerede −%$v.';
    }
    return '$ad artıda.';
  }

  /// Dönem özetinin paylaşım metni.
  ///
  /// `RecapService.composeShareText`'e DELEGE eder — metnin biçimi ve
  /// **TUTAR İÇERMEME** kuralı tek yerde durur. İkinci bir metin kurucusu
  /// yazmak o kuralın ikinci bir kopyasını doğurur ve biri güncellenip
  /// öteki kalırdı (`TECHNICAL_DEBT.md`'de bu yüzden ertelenmişti).
  ///
  /// **Başlıkta TARİH ARALIĞI yok — bilinçli.** "14 Ağu → 13 Eyl" gibi bir
  /// aralık hem gereksiz (dönem adı zaten söylüyor) hem de riskli: yıl
  /// içeren dört haneli sayılar paylaşılan metinde TUTAR gibi okunur.
  /// `recap_service_test`'in "dört haneli sayı tutar demektir" iddiası da
  /// tam olarak bunu kovalıyor.
  ///
  /// Yüzde SAF PİYASA getirisidir ([PeriodSummary.getiriPct]), portföy
  /// değeri değişimi değil — etiket de bunu söylüyor. Katkının şişirdiği
  /// bir rakamı "getirim" diye paylaşmak, ekranın tüm mesajını tersine
  /// çevirirdi.
  ///
  /// Ölçülebilir bir yüzde yoksa `null` döner ve çağıran taraf paylaşım
  /// butonunu HİÇ göstermez: içinde tek bir sayı olmayan bir kart
  /// paylaşılmaz.
  ///
  /// [xirrPct] özetin parçası değil (ağdan sonra, ayrı hesaplanıyor) ve
  /// yalnızca gösterildiği seviyede geçirilir — ekranda görünmeyen bir
  /// sayı paylaşıma girmez.
  /// Bir pencereyi paylaşım metni için yazar: "31.08.25 – 31.08.26".
  ///
  /// Gün DAHİL: dönem penceresi (1A/6A/1Y) ay ortasında başlayıp bitebiliyor
  /// ve yalnızca ay yazmak aralığı yanlış gösterirdi.
  ///
  /// **Yıl İKİ haneli — gizlilik kuralı gereği.** Paylaşım metninde dört
  /// haneli sayı YASAK: tutar sızıntısının tek imzası o ve kural
  /// `period_summary_test`/`recap_service_test` ile kilitli
  /// (`RegExp(r'\d{4,}')`). "2025" o kalıba takılıyor ve testi kırıyordu.
  /// İki hane aralığı belirsizleştirmiyor — metin zaten "son 1 yıl" gibi bir
  /// dönem adıyla başlıyor.
  static String _aralikMetni(DateTime bas, DateTime bit) {
    String g(DateTime t) => '${t.day.toString().padLeft(2, '0')}.'
        '${t.month.toString().padLeft(2, '0')}.'
        '${(t.year % 100).toString().padLeft(2, '0')}';
    return '${g(bas)} - ${g(bit)}';
  }

  static String? shareText(
    PeriodSummary s, {
    PortfolioCharacter? karakter,
    double? xirrPct,
  }) {
    if (s.getiriPct == null) return null;

    return RecapService.composeShareText(
      baslik: 'sandık · ${donemAdi(s.period)}',
      karakter: karakter,
      degisimPct: s.getiriPct,
      degisimEtiketi: 'Piyasa getirim',
      enflasyonPuan: s.tufeFarki,
      reelGetiriPct: s.reelGetiriPct,
      enIyi: s.enIyi,
      enZayif: s.enZayif,
      gunSayimi: s.gunSayimi,
      xirrPct: xirrPct,
      // "Nasıl hesaplandı" bölümünün ham girdileri.
      //
      // Nominal, dönem kartının `getiriPct`'i DEĞİL `tufeNominalPct`:
      // puan farkı onun üzerinden alınıyor ve metindeki çıkarma elle
      // doğrulanabilmeli (gerekçe `PeriodSummary.tufeNominalPct`).
      nominalPct: s.tufeNominalPct == null
          ? null
          : RecapService.isaretli(s.tufeNominalPct!),
      // TÜFE İŞARETSİZ: enflasyon pratikte hep pozitif ve "+%36,5 − +%31,5"
      // okunaksız. Çıkarmanın kendisi metinde zaten yazılı.
      tufePct: s.tufePct == null ? null : '%${RecapService.yuzde(s.tufePct!)}',
      donemAralik: _aralikMetni(s.start, s.end),
      nominalAralik: (s.tufeBaslangic == null || s.tufeBitis == null)
          ? null
          : _aralikMetni(s.tufeBaslangic!, s.tufeBitis!),
      kampanya: s.period.name,
    );
  }
}
