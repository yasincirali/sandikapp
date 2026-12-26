import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/asset_type.dart';
import '../models/yatirimci_seviyesi.dart';
import '../services/contribution_history_service.dart';
import '../services/birikim_serisi.dart';
import '../services/daily_summary.dart' show DailySummary;
import '../services/inflation_service.dart'
    show EnflasyonHukmu, InflationService;
import '../services/insight_metrics_service.dart' show Concentration, Drawdown;
import '../services/period_summary_service.dart';
import '../services/recap_service.dart' show PortfolioCharacter, RecapAsset;
import '../services/tufe_koprusu.dart';
import '../services/tuik_takvimi.dart';
import '../theme/sandik.dart';
import 'aralik_cipi.dart';
import 'para_akisi_karti.dart' show KilitSatiri;
import 'sandik_acilir.dart';
import 'sandik_paylas_dugmesi.dart';
import 'sandik_bos_durum.dart';
import '../services/remote_config_service.dart';
import 'sandik_segment.dart';
import '../utils/money_format.dart';
import '../utils/tr_format.dart';
import '../l10n/l10n.dart';
import '../services/ozellik_olcumu.dart';

/// Özet sekmesinin gövdesi — Sonuç → Neden → Ayrıntı, her dönemde aynı
/// iskelet.
///
/// ## Neden bu sırayla (düzen A, kullanıcı kararı 2026-10-01)
/// Sıra yatırımcının soru sırasıdır: "ne kadar kazandım, enflasyonu
/// geçtim mi?" → "neden?" → "ayrıntısı ne?".
/// 1. **SONUÇ** — tek ana rakam ("Paranın getirisi") ve hemen altında
///    enflasyona karşı hükmü. Kullanıcı ekrana bakınca tek bir sayı ve tek
///    bir hüküm görmeli; iki eşit ağırlıklı sayı gösteren bir özet, özet
///    değildir. Reel getiri önceden köprünün ve eğrinin altında kalıyordu;
///    "enflasyonu geçtim mi" sonucun parçası, nedenin değil.
/// 2. **NEDEN** — "Nereden geldi" köprüsü (bu ekranın en ayırt edici
///    parçası: dönem başı / katkı / piyasa / bugün; katkı çubuğu MAVİ çünkü
///    getiri DEĞİL, yalnızca piyasa çubuğu yeşil/kırmızı — renk burada süs
///    değil, ekranın taşıdığı tek argüman), dönemin seyri (eğri, gün
///    sayımı), varlık uçları + dağılım ve "başka yere koysaydın" kıyası.
/// 3. **AYRINTI** — birikim disiplini ve katlanır Derinlik (XIRR, sağlık,
///    ileri metrikler, karakter, sabır, benchmark).
///
/// ## Aralık çipi
/// Her getiri yüzdesi ÖLÇÜLDÜĞÜ aralığı yanında taşır ([AralikCipi]):
/// ana rakam bugüne, reel getiri son açıklanmış TÜFE ayına, XIRR ilk
/// alımdan bugüne kadar ölçer. Gerekçe `aralik_cipi.dart` notunda.
///
/// ## Ton (`RETENTION_STRATEJISI.md` §8 ve §9 — pazarlıksız)
/// * Kayıptaki dönemde kutlama dili YOK (Monzo Wrapped'in eleştirildiği
///   hata: kötü haberi kutlama formatında sunmak).
/// * "Portföyün düştü!" gibi uyarı dili de YOK — kayıp anındaki bildirim
///   panik satışı tetikler. Yerine daha uzun pencere bağlamı verilir.
/// * Öneri/eylem dili YOK (SPK): durum bildirilir, eylem önerilmez.
///   "Portföyünün %38'i altında" ✅ — "Altın al" ❌.
/// * Emoji yağmuru, streak rozeti, geri sayım, FOMO yok.
///
/// ## Tasarım jetonları
/// Renk `context.c`, tipografi `context.t`, süre `SandikMotion`. Elle
/// `TextStyle` ya da ham `Duration` yazılmaz: `context.t` sistem "Kalın
/// Metin" erişilebilirlik ayarını tek noktada çözüyor ve elle yazılan bir
/// stil o yolu atlıyor (bkz. `bold_text_support_test`,
/// `design_token_leak_test`).
class PeriodSummaryView extends StatelessWidget {
  final PeriodSummary summary;

  /// Gösterim birimi (Faz 3.2). Varsayılan ₺; alt kartlara elle geçirilir
  /// ki widget'lar `ProviderScope`'suz testlerde de kurulabilsin.
  final BazPara baz;

  /// Daha uzun pencerenin getirisi — kayıp döneminde bağlam cümlesi için.
  ///
  /// "Bu ay ekside. Yıl hâlâ +%31,8." cümlesinin ikinci yarısı buradan
  /// gelir. `null` ise cümle yalnızca durumu bildirir.
  final double? uzunDonemPct;

  /// 1Y bloğunda gösterilen portföy karakteri.
  final PortfolioCharacter? karakter;

  /// 1Y bloğunda "en sabırlı varlık".
  final RecapAsset? enSabirli;
  final int? enSabirliGun;

  /// 6A bloğundaki yüzdelik dilim (1 = en üst, 100 = en alt).
  final int? percentile;
  final int? percentileKatilimci;

  /// 1Y paylaş butonu. `null` ise buton çizilmez.
  final VoidCallback? onShare;

  /// Birikim disiplini kartı — her dönemde gösterilir.
  ///
  /// **Neden döneme bağlı DEĞİL:** "düzenli biriktiriyor muyum" sorusu
  /// seçili pencereden bağımsız; kendi kova seçicisi var (haftalık/aylık/
  /// yıllık) ve onu ekran yönetiyor. Dönem anahtarına bağlansaydı kullanıcı
  /// aylık birikimini görmek için 1A sekmesine geçmek zorunda kalırdı.
  final Widget? katkiKarti;

  /// Portföy sağlığı kartı — 1Y bloğunda.
  ///
  /// Widget olarak alınıyor, ham metrik olarak değil: hesap ağa çıkıyor
  /// (`HistoryService` serisi) ve bu view SAF kalmalı. `_OzetYanVeri`
  /// kartı kurup buraya veriyor.
  final SaglikKarti? saglik;

  /// İleri seviye metrik kartı (Ayarlar › Görünüm › Yatırımcı seviyesi =
  /// İleri). Sağlık kartından SONRA çizilir; `null` ise yok.
  final Widget? ileriKarti;

  /// Para ağırlıklı yıllık getiri (%). `null` ise kart çizilmez.
  final double? xirr;

  /// TÜFE endeksi tabloda HİÇ YOK mu?
  ///
  /// `true` iken reel getiri yerine "veri bekleniyor" hâli çizilir. Sessiz
  /// kalmak yerine sebebi söylemek, `InflationService.isStale`
  /// notundaki gerekçeyle: dört ay sessizce çalışmayan bir cron bu projede
  /// zaten bir kez yaşandı.
  ///
  /// `false` VE reel getiri de yoksa (endeks var ama bu dönemin ucu yok)
  /// hiçbir şey çizilmez — o kullanıcıya özel ve geçici bir durum.
  final bool enflasyonVerisiBekleniyor;

  /// Derinlik bölümü (XIRR, sağlık, ileri metrikler, karakter, sabır,
  /// benchmark) başlangıçta açık mı? İleri seviye yatırımcıda açık, diğerinde
  /// katlı (2026-09-21 sadeleştirme). Testler varsayılanı açık görür.
  final bool derinlikAcik;

  /// Derinlik bölümü HİÇ çizilsin mi. Sade Başlangıç'ta (`seviye_anketi`)
  /// `false`: "bu dönem" sorusunun cevabı SONUÇ/NEDEN/AYRINTI'da tamam;
  /// XIRR, endeks kıyası, karakter gibi kartlar yeni yatırımcıya ikinci,
  /// üçüncü bir yüzde gösterip soru işareti doğuruyordu.
  final bool derinlikGorunur;

  /// "Başka yere koysaydın" kıyas kartı — NEDEN bölümünün sonunda (5. sıra).
  ///
  /// Widget olarak alınır (sağlık kartıyla aynı gerekçe: hesap ağa çıkar,
  /// bu view SAF kalır). `null` ise hiçbir şey çizilmez — slot boşken yer
  /// tutucu ya da boşluk bırakılmaz.
  final Widget? kiyasKarti;

  /// TÜFE penceresinin bitişinden BUGÜNE kadarki getiri (köprü satırı,
  /// kullanıcı kararı D2 2026-10-01). Reel getiri kartının altında çizilir;
  /// `null` ise (seri yok, pencere bugünde bitiyor) satır yok — uydurma
  /// sayı yazılmaz. Gerekçe `TufeKoprusu` notunda.
  final TufeKoprusu? tufeKoprusu;

  /// TÜFE penceresi veri olan en erken aya çekildi mi (5Y;
  /// `InflationWindow.kisaltildi`). Kart bunu söyler.
  final bool tufePenceresiKisaltildi;

  /// "Bugün" kararının saati (çip "1 Eki 25 - bugün" ve TÜFE açıklama
  /// tarihi geçti mi). `null` ise `DateTime.now()`; testler sabitler.
  final DateTime? simdi;

  /// "Ne oldu?" bölümünün ana rakam kartı çizilmesin mi (bayrak
  /// `performans_tek_akis`, sadeleştirme 2 S2).
  ///
  /// Tek akışta Özet grafiğin ALTINDA durur ve dönem kartı zaten aynı
  /// rakamı manşet yapar (`_buildPeriodChangeCard` notu: iki yüzeyin manşeti
  /// bilinçli olarak aynı fonksiyon). Aynı sayıyı tek kaydırmada iki kez
  /// göstermek "özet" değil tekrar olurdu. Varsayılan `false`: Özet sekmesi
  /// ve testler eskisi gibi kartı görür.
  final bool anaRakamGizli;

  /// NEDEN bölümünün SONUNA eklenen kart (tek akışta "Türe göre" dökümü).
  ///
  /// Tek akışta Grafik ve Özet tek listede; tür dökümü "neden böyle?"
  /// sorusunun bir cevabıdır (hangi tür ne kattı), ayrı bir bölüm açmak
  /// yerine oraya girer. `null` ise hiçbir şey eklenmez — eski düzen.
  final Widget? nedenEki;

  /// "Dönemin en iyi ve en zor günü" satırı (Premium, 2026-11-11) çizilsin
  /// mi. Çağıran `premiumOzellikleriGorunurProvider`'dan verir; view
  /// `ProviderScope`'suz testlerde kurulabilsin diye provider okumaz.
  /// Varsayılan `false`: eski çağıranlar ve testler kartı görmez.
  final bool enIyiGunGorunur;

  /// Satır kilitli mi (`premiumKilitliProvider`): kilitliyse kart yalnız
  /// kilit satırını taşır, gün ve yüzde yazılmaz.
  final bool enIyiGunKilitli;

  const PeriodSummaryView({
    super.key,
    required this.summary,
    this.baz = const BazPara.lira(),
    this.uzunDonemPct,
    this.karakter,
    this.enSabirli,
    this.enSabirliGun,
    this.percentile,
    this.percentileKatilimci,
    this.onShare,
    this.katkiKarti,
    this.saglik,
    this.ileriKarti,
    this.xirr,
    this.enflasyonVerisiBekleniyor = false,
    this.derinlikAcik = true,
    this.derinlikGorunur = true,
    this.kiyasKarti,
    this.tufeKoprusu,
    this.tufePenceresiKisaltildi = false,
    this.simdi,
    this.anaRakamGizli = false,
    this.nedenEki,
    this.enIyiGunGorunur = false,
    this.enIyiGunKilitli = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!summary.isMeaningful) {
      // Tek akışta boş özetin altında da tür dökümü kalır: döküm grafiğin
      // serisinden beslenir, özetin "anlamlı" kapısına bağlı değildir.
      final ek = nedenEki;
      if (ek == null) return _BosDurum(period: summary.period);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BosDurum(period: summary.period),
          const SizedBox(height: SandikSpace.smd),
          ek,
        ],
      );
    }

    // 2026-09-21 sadeleştirme: on altı kart art arda değil, üç başlık
    // (BU DÖNEM / VARLIKLAR / katlanır DERİNLİK).
    // 2026-10-01 düzen A: başlıklar yatırımcının soru sırasına çevrildi.
    //   · SONUÇ   — ana rakam, reel getiri/TÜFE (ya da yedek kartları),
    //               paylaş: "ne oldu, enflasyonu geçtim mi".
    //   · NEDEN   — köprü, seyir (eğri/gün sayımı), uçlar, dağılım, kıyas:
    //               "neden böyle oldu".
    //   · AYRINTI — birikim disiplini + katlanır DERİNLİK (ileri seviyede
    //               açık gelir).
    // Hiçbir kart kaldırılmadı; yalnızca yer ve sıra değişti.
    // 2026-10-04 (sadeleştirme 2, jargon): başlık METİNLERİ gündelik dile
    // çevrildi — "Ne oldu?" / "Neden böyle?" / "Ayrıntılar" / "Daha
    // fazlası". Büyük harfli tek kelime (SONUÇ, DERİNLİK) rapor dili gibi
    // okunuyordu; soru biçimi düzen A'nın zaten anlattığı soru sırasını
    // ekrana taşır. Kod içi adlar (sonuc/neden/ayrinti/derinlik) aynı kaldı.
    final g = _gruplar(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ana rakam gizliyken (tek akış) SONUÇ boş kalabilir; boş başlık
        // çizilmez. Eski düzende ana rakam hep vardır — koşul hep doğru.
        if (g.sonuc.isNotEmpty) ...[
          // Paylaş "Ne oldu?" başlığının sağ ucunda (yasin 2026-10-30:
          // "dikkat çekici olmasın, her yerde aynı standart"). Eskiden
          // SONUÇ'un altında tam genişlik amber düğmeydi; bölümün en
          // parlak öğesi paylaşım oluyordu. Artık kartların köşesindeki
          // gri simgeyle aynı (`SandikPaylasDugmesi`): bloğun sağ üstü.
          // Paylaşım kartı TUTAR İÇERMEZ (yüzde + etiket); metni
          // `RecapService.shareText` üretir, düğme yalnız tetikler.
          SandikSectionHeader(
            title: l10n.sectionResult,
            trailing: onShare == null
                ? null
                : SandikPaylasDugmesi(
                    onPressed: onShare, tooltip: l10n.shareSummary),
          ),
          const SizedBox(height: SandikSpace.sm),
          ..._arali(g.sonuc),
        ],
        // "Neden böyle?" yalnız önünde "Ne oldu?" varken (Ar-Ge 2026-11-07
        // 12:15 #3, "bir kart, bir başlık"). Tek akışta ana rakam manşette
        // olduğundan SONUÇ çoğu dönemde boş; o zaman bölüm başlığının hemen
        // altında "Nereden geldi" kart başlığı duruyordu ve iki başlık tek
        // kartı anlatıyordu. Bölüm başlığı iki bölümü AYIRMAK için vardır:
        // ayıracağı bir şey yoksa çizilmez. SONUÇ doluyken (eski düzen ya da
        // reel getiri kartı) iki bölüm yine başlıklarıyla ayrılır.
        if (g.neden.isNotEmpty) ...[
          if (g.sonuc.isNotEmpty) ...[
            const SizedBox(height: SandikSpace.md),
            SandikSectionHeader(title: l10n.sectionWhy),
            const SizedBox(height: SandikSpace.sm),
          ],
          ..._arali(g.neden),
        ],
        // AYRINTI başlığı yalnızca birikim kartı varsa: Derinlik kendi
        // başlığını taşıyor ve tek başına kaldığında üst üste iki başlık
        // ("AYRINTI" + "DERİNLİK") boş bir bölüm gibi okunurdu.
        if (g.ayrinti.isNotEmpty) ...[
          const SizedBox(height: SandikSpace.md),
          SandikSectionHeader(title: l10n.sectionDetail),
          const SizedBox(height: SandikSpace.sm),
          ..._arali(g.ayrinti),
        ],
        if (derinlikGorunur && g.derinlik.isNotEmpty) ...[
          const SizedBox(height: SandikSpace.md),
          _DerinlikBolumu(
            baslangictaAcik: derinlikAcik,
            cocuklar: _arali(g.derinlik),
          ),
        ],
      ],
    );
  }

  /// "Nereden geldi" köprüsü yerine "değişim yok" cümlesi mi çizilir
  /// (gerekçe `_KopruKarti.koprusuz`).
  static bool koprusuzMu(PeriodSummary s,
          {BazPara baz = const BazPara.lira()}) =>
      _KopruKarti.koprusuz(s, baz);

  /// Blokların arasına standart boşluk.
  static List<Widget> _arali(List<Widget> bloklar) {
    final out = <Widget>[];
    for (var i = 0; i < bloklar.length; i++) {
      if (i > 0) out.add(const SizedBox(height: SandikSpace.smd));
      out.add(bloklar[i]);
    }
    return out;
  }

  ({
    List<Widget> sonuc,
    List<Widget> neden,
    List<Widget> ayrinti,
    List<Widget> derinlik,
  }) _gruplar(BuildContext context) {
    final simdi = this.simdi ?? DateTime.now();
    // SONUÇ her zaman ana rakamla açılır; reel getiri (varsa) hemen altında.
    final sonuc = <Widget>[
      if (!anaRakamGizli)
        _AnaRakamKarti(
          summary: summary,
          uzunDonemPct: uzunDonemPct,
          baz: baz,
          simdi: simdi,
        ),
    ];
    // NEDEN üç parçadan kurulur ve bu sırayla birleşir: köprü → seyir →
    // varlıklar → kıyas. Seyir (eğri/gün sayımı) köprünün hemen altında:
    // köprü piyasanın NE KADAR getirdiğini, eğri o yolun NASIL geçtiğini
    // anlatır; uçlar ise portföyün içine iner ve ondan sonra gelir.
    final seyir = <Widget>[];
    final varliklar = <Widget>[];
    final ayrinti = <Widget>[];
    final derinlik = <Widget>[];

    void reelYaDaTufe(String donemEtiketi) {
      if (summary.reelGetiriPct != null) {
        sonuc.add(_ReelGetiriKarti(
          reel: summary.reelGetiriPct!,
          nominal: summary.tufeNominalPct,
          tufe: summary.tufePct,
          fark: summary.tufeFarki,
          baslangic: summary.tufeBaslangic,
          bitis: summary.tufeBitis,
          donemEtiketi: donemEtiketi,
          kopru: tufeKoprusu,
          simdi: simdi,
          pencereKisaltildi: tufePenceresiKisaltildi,
          ilkAlim: summary.ilkAlim,
        ));
      } else if (summary.tufeFarki != null) {
        sonuc.add(_TufeKarti(fark: summary.tufeFarki!));
      } else if (enflasyonVerisiBekleniyor) {
        sonuc.add(const _EnflasyonBekleniyorKarti());
      }
    }

    void varlikKarti(String baslik) {
      if (summary.enIyi != null || summary.enZayif != null) {
        varliklar.add(_VarlikKarti(
          baslik: baslik,
          enIyi: summary.enIyi,
          enZayif: summary.enZayif,
        ));
      }
    }

    switch (summary.period) {
      // Eğri kartı yalnız eski (Grafik | Özet sekmeli) düzende: tek akışta
      // (`anaRakamGizli`) sayfanın başındaki büyük grafik aynı dönemi zaten
      // çiziyor; küçük kopya yeni bir şey söylemeden köprü ile tür dökümünün
      // arasına giriyordu (müşteri raporu 2 Kas 20:45 #1).
      case SummaryPeriod.gunluk:
        if (!anaRakamGizli && summary.sparkline.length >= 2) {
          seyir.add(_GunIciEgriKarti(summary: summary));
        }
        varlikKarti(context.l10n.biggestMoverToday);

      case SummaryPeriod.birHafta:
        if (summary.gunSayimi != null) {
          seyir.add(_GunSayimiKarti(sayim: summary.gunSayimi!));
        }
        varlikKarti(context.l10n.weekExtremes);

      case SummaryPeriod.birAy:
        reelYaDaTufe(context.l10n.lastMonthPeriod);
        if (summary.dagilimBasi != null && summary.dagilimSonu != null) {
          varliklar.add(_DagilimKarti(
            basi: summary.dagilimBasi!,
            sonu: summary.dagilimSonu!,
          ));
        }

      // 3A ve 5Y (tek dönem kümesi, 2026-09-28): yeni kart yazılmadı —
      // ikisi de yalnızca her dönemde anlamlı olan parçaları taşır (reel
      // getiri, uçlar, eğri). Kıyas şeridi (180 kovası), XIRR ve karakter
      // kartları 6A/1Y'ye özgü sunucu/hesap sözleşmelerine bağlı; oraya
      // sessizce başka pencere vermek yanlış sayı üretirdi.
      case SummaryPeriod.ucAy:
        reelYaDaTufe(context.l10n.last3MonthsPeriod);
        varlikKarti(context.l10n.threeMonthExtremes);

      // YB (2026-11-08): 3A gibi yalnız her dönemde anlamlı parçalar.
      // XIRR, karakter ve sabır kartları 1Y'nin hesap sözleşmesine bağlı;
      // Ocak'ta birkaç günlük pencereye yıllık oran yazdırmak yanıltırdı.
      case SummaryPeriod.yilBasi:
        reelYaDaTufe(context.l10n.ytdPeriod);
        varlikKarti(context.l10n.ytdExtremes);

      case SummaryPeriod.besYil:
        reelYaDaTufe(context.l10n.last5YearsPeriod);
        if (!anaRakamGizli && summary.sparkline.length >= 2) {
          seyir.add(_GunIciEgriKarti(
              summary: summary, baslik: context.l10n.fiveYearCurve));
        }
        varlikKarti(context.l10n.fiveYearExtremes);

      case SummaryPeriod.altiAy:
        reelYaDaTufe(context.l10n.last6MonthsPeriod);
        varlikKarti(context.l10n.sixMonthExtremes);
        if (percentile != null) {
          derinlik.add(_BenchmarkKarti(
            percentile: percentile!,
            katilimci: percentileKatilimci,
          ));
        }

      case SummaryPeriod.birYil:
        reelYaDaTufe(context.l10n.lastYearPeriod);
        if (!anaRakamGizli && summary.sparkline.length >= 2) {
          seyir.add(_GunIciEgriKarti(
              summary: summary, baslik: context.l10n.yearCurve));
        }
        if (xirr != null) {
          derinlik.add(XirrKarti(
            xirr: xirr!,
            piyasaGetirisi: summary.getiriPct,
          ));
        }
        if (saglik != null) derinlik.add(saglik!);
        if (ileriKarti != null) derinlik.add(ileriKarti!);
        if (karakter != null) {
          derinlik.add(_KarakterKarti(karakter: karakter!));
        }
        if (enSabirli != null && enSabirliGun != null) {
          derinlik.add(_SabirKarti(varlik: enSabirli!, gun: enSabirliGun!));
        }
    }

    // En iyi / en zor gün: varlık uçlarının hemen ALTINDA (aynı "uçlar"
    // sorusunun gün cevabı). Varlık kartı olmayan dönemde (1A) uçlar
    // bölümünün başına. Ölçülemeyen dönemde (GÜNLÜK, haftalık çözünürlük,
    // kısa dönem) alan null ve kilit satırı da çizilmez: içi boş bir şey
    // satılmaz.
    final gunler = summary.enIyiEnZorGun;
    if (enIyiGunGorunur && gunler != null) {
      final i = varliklar.indexWhere((w) => w is _VarlikKarti);
      varliklar.insert(
          i + 1,
          _EnIyiGunKarti(
              gunler: gunler,
              kilitli: enIyiGunKilitli,
              simdi: simdi,
              baz: baz));
    }

    final neden = <Widget>[
      // Köprü eksik uçla çizilmez (bkz. `_KopruKarti.cizilir`); listeye de
      // girmez ki tek içeriği köprü olan NEDEN başlığı boş kalmasın.
      if (_KopruKarti.cizilir(summary)) _KopruKarti(summary: summary, baz: baz),
      ...seyir,
      ...varliklar,
      // Kıyas slotu (5. sıra): kartı başka bir ajan/ekran kurar, burası yalnız
      // yerini tutar. null'sa hiçbir şey eklenmez.
      if (kiyasKarti != null) kiyasKarti!,
      if (nedenEki != null) nedenEki!,
    ];

    // Birikim disiplini: gün içi hariç her dönemde, AYRINTI'da. Döneme bağlı
    // değil (kendi kova seçicisi var) — "ne oldu/neden" sorularının değil,
    // "nasıl biriktiriyorum" sorusunun kartı; bu yüzden sonuç ve nedenin
    // ardından gelir.
    if (katkiKarti != null && summary.period != SummaryPeriod.gunluk) {
      ayrinti.add(katkiKarti!);
    }

    return (
      sonuc: sonuc,
      neden: neden,
      ayrinti: ayrinti,
      derinlik: derinlik,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// BLOK 1 — tek ana rakam
// ═══════════════════════════════════════════════════════════════════════

/// Dönemin tek ana rakamı.
///
/// `_buildPeriodChangeCard` deseni: dönem adı üstte, tarih aralığı altında,
/// büyük tutar, yüzde rozeti ▲/▼. Değişim yoksa "Değişim yok" nötr hâli.
///
/// **Grafik sekmesindeki kartla aynı DEĞİL** ve olmaması kasıtlı: orası ham
/// "birikim" değişimini gösteriyor (alımlar dahil), burası saf piyasa
/// getirisini. Başlık hangisini gösterdiğini yazıyor, yoksa iki sekmede
/// farklı iki rakam gören kullanıcı hangisine güveneceğini bilemezdi.
///
/// **Başlık "Paranın getirisi" (kullanıcı kararı 2026-10-01).** Eskiden
/// "1Y piyasa getirisi" idi; düzen A'da sonucun başlığı yatırımcının
/// sorusuyla ("param ne getirdi?") adlandırıldı. Rakam değişmedi: nakit
/// akışından arındırılmış dönem getirisi, katkı köprüde ayrı durur. Eski
/// "Paranın getirisi (yıllık)" başlığı XIRR kartındaydı; karışmasın diye o
/// kart "Başlangıçtan beri (yıllık)" oldu ve çipi "İlk alımdan bugüne" der.
///
/// Tarih aralığı ayrı bir gri satır değil, başlığın yanındaki çip
/// ([AralikCipi]): pencere bugünde bitiyorsa "1 Eki 25 - bugün".
class _AnaRakamKarti extends StatelessWidget {
  final PeriodSummary summary;
  final double? uzunDonemPct;
  final BazPara baz;
  final DateTime simdi;

  const _AnaRakamKarti({
    required this.summary,
    this.uzunDonemPct,
    required this.baz,
    required this.simdi,
  });

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final piyasa = s.piyasaTRY;
    final pct = s.getiriPct;
    // 5Y (ölçülen pencere > 1 yıl): ana yüzde YILLIK oran, dönem toplamı
    // yanında küçük (GIPS; `PeriodSummary.yillikGetiriPct`). ≤1Y'de alan
    // `null`, kart eskisi gibi dönem toplamını yazar — kısa dönem
    // yıllıklandırılmaz.
    final yillik = s.yillikGetiriPct;
    final rozetPct = yillik ?? pct;

    // Sıfır bir YÖN taşımaz: yeşil bir "+₺0" olmayan bir hareketi varmış
    // gibi gösterir ve kırmızı gören kullanıcı "kaybettim" diye okur.
    final renk = s.isFlat
        ? context.c.text36
        : (s.isNegative ? context.c.loss : context.c.gain);
    final pozitif = !s.isNegative;

    final l = context.l10n;
    // Çip ilk alımdan başlar, pencere ondan eskiyse (5Y "1 Eki 21" yerine
    // "14 Eyl 23"; alan notu `PeriodSummary.ilkAlim`). Grafik kartıyla
    // aynı kural (`effectiveStart`).
    final ilkAlim = s.ilkAlim;
    final cipBasi =
        (ilkAlim != null && ilkAlim.isAfter(s.start)) ? ilkAlim : s.start;
    final aralik = s.period.intraday
        ? AralikMetni.tekGun(l, context.tarihDili, gun: s.start, simdi: simdi)
        : AralikMetni.gunlu(l, context.tarihDili,
            bas: cipBasi, son: s.end, simdi: simdi);

    // ── Enflasyon hükmü ÜST KARTTA bir satır (müşteri testi 2026-10-01) ──
    // 6A'da bu kart "+%15,06 · Bu altı ay artıda", altındaki "alım gücün
    // geriledi" diyordu; ikisi farklı pencereyi ölçüyor ve bunu yalnızca
    // dipnot söylüyordu. Hüküm pencere adıyla buraya gelir: iki sayı aynı
    // kartta, aynı bakışta. Ayrıntı kartı (`_ReelGetiriKarti`) aynı puanı
    // başlık yapar — aynı sayı iki yerde, farklı sayı değil.
    final tufeFarki = s.tufeFarki;
    final tufeBas = s.tufeBaslangic;
    final tufeBitis = s.tufeBitis;
    Widget? enflasyonSatiri;
    if (tufeFarki != null && tufeBas != null && tufeBitis != null) {
      final puan = fmtNum(tufeFarki.abs(), digits: 1);
      final basaBas = puan == fmtNum(0, digits: 1);
      final deger = basaBas
          ? l.todayRealEven
          : (tufeFarki > 0 ? l.todayRealAhead(puan) : l.todayRealBehind(puan));
      final ton = basaBas
          ? context.c.text58
          : (tufeFarki > 0 ? context.c.gain : context.c.loss);
      enflasyonSatiri = _KucukSatir(
        etiket: l.vsInflationIn(AralikMetni.olculenAylar(l, context.tarihDili,
            bas: tufeBas, bitis: tufeBitis)),
        deger: deger,
        ton: ton,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: SandikSpace.md, vertical: SandikSpace.smd),
      decoration: context.surfaceCard(radius: SandikRadius.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BaslikSatiri(
            baslik: l.moneyReturnPeriod(donemEtiketi(l, s.period.label)),
            cip: aralik,
          ),
          const SizedBox(height: SandikSpace.smd),
          Row(
            children: [
              // FittedBox: milyonluk portföyde 320pt'de punto düşsün ama
              // satır kırılmasın (taşma testi bunu kovalıyor).
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    (s.isFlat || piyasa == null)
                        ? 'Değişim yok'
                        : '${pozitif ? '+' : '−'}'
                            '${baz.fmt(piyasa.abs())}',
                    maxLines: 1,
                    style: context.t.numLarge.copyWith(color: renk),
                  ),
                ),
              ),
              if (rozetPct != null && !s.isFlat) ...[
                const SizedBox(width: SandikSpace.sm),
                // Yön ikonu renge EK bir sinyal: renk körlüğünde de okunur.
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: SandikSpace.smd, vertical: SandikSpace.xs),
                  decoration: BoxDecoration(
                    color: renk.withValues(alpha: 0.14),
                    borderRadius: SandikRadius.smAll,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        pozitif
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                        size: 13,
                        color: renk,
                      ),
                      const SizedBox(width: SandikSpace.xs),
                      // Yönlü yüzde (2026-09-29 emülatör testi): tutar
                      // "−₺48.092" yazarken rozet "%3,35" diyordu — yön
                      // yalnızca ok ve renkte kalıyordu. Tutarla aynı dil
                      // `fmtPctIsaretli`'den.
                      Text(
                        yillik == null
                            ? fmtPctIsaretli(rozetPct, digits: 2)
                            : context.l10n.annualRatePct(
                                fmtPctIsaretli(yillik, digits: 2)),
                        style: context.t.numSmall.copyWith(color: renk),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (yillik != null && pct != null && !s.isFlat) ...[
            const SizedBox(height: SandikSpace.sm),
            Text(
              context.l10n.periodTotalPct(fmtPctIsaretli(pct, digits: 2)),
              style: context.t.bodySmall?.copyWith(color: context.c.text58),
            ),
          ],
          const SizedBox(height: SandikSpace.sm),
          // Ton anahtarı: kayıpta kutlama da uyarı da yok, bağlam var.
          Text(
            PeriodSummaryService.tonCumlesi(s, uzunDonemPct: uzunDonemPct),
            style: context.t.bodySmall?.copyWith(color: context.c.text58),
          ),
          if (enflasyonSatiri != null) ...[
            const SizedBox(height: SandikSpace.smd),
            Divider(color: context.c.hairline, height: 1),
            const SizedBox(height: SandikSpace.sm),
            enflasyonSatiri,
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// BLOK 2 — "nereden geldi" köprüsü
// ═══════════════════════════════════════════════════════════════════════

/// Dönem başı → katkı → piyasa → bugün köprüsü.
///
/// **Ekranın en ayırt edici parçası ve var olma sebebi.** Dört çubuk, hepsi
/// aynı ölçekte (en büyük mutlak değere göre normalize). Kullanıcı tek
/// bakışta "portföyüm büyüdü ama ne kadarı benim paramdı" sorusunu
/// yanıtlayabilmeli.
///
/// **Renk kuralı pazarlıksız:** katkı çubuğu `info` mavisi — getiri DEĞİL,
/// kullanıcının kendi parası. Yalnızca piyasa çubuğu `gain`/`loss` alır.
/// Dördünü de yeşil yapmak ekranın taşıdığı tek argümanı yok ederdi.
class _KopruKarti extends StatelessWidget {
  final PeriodSummary summary;
  final BazPara baz;

  const _KopruKarti({required this.summary, required this.baz});

  /// Köprü ancak dört ucun hepsi ölçülebildiyse ve en az biri sıfır
  /// değilse anlam taşır. Eksik bir çubukla çizilen köprü "toplam =
  /// parçalar" iddiasını kırar. Statik: NEDEN bölümü başlığını yalnızca
  /// içerik varsa çizebilsin diye kart kurulmadan da sorulabilir.
  static bool cizilir(PeriodSummary s) {
    final bas = s.baslangicTRY;
    final son = s.sonTRY;
    final katki = s.katkiTRY;
    final piyasa = s.piyasaTRY;
    if (bas == null || son == null || katki == null || piyasa == null) {
      return false;
    }
    return [bas.abs(), son.abs(), katki.abs(), piyasa.abs()]
            .reduce((a, b) => a > b ? a : b) >
        0;
  }

  /// "Yatırdığın" = alım − satış, temettü HARİÇ.
  ///
  /// ## Neden (müşteri testi, 2026-10-01)
  /// `katkiTRY` temettüyü çıkış sayar (`getiriAkisi`); "Birikim disiplinin"
  /// kartı saymaz. Aynı altı ay için biri ₺367.751, öteki ₺517.796 yazdı —
  /// fark tam olarak ₺150.045 nakit temettü. Ekranda "net katkı" iki anlama
  /// geliyordu. Artık iki kart aynı sayıyı söyler (yatırdığın = alım −
  /// satış); temettü köprüde KENDİ satırıyla görünür (eksi: cebe gitti) ve
  /// köprü yine toplanır: baş + yatırdığın − temettü + piyasa = şimdi.
  static double yatirdigin(PeriodSummary s) =>
      (s.katkiTRY ?? 0) + (s.temettuTRY ?? 0);

  /// Köprü yerine "değişim yok" cümlesi mi? Para girip çıkmadı, temettü ve
  /// komisyon yok, fiyat etkisi yazıldığında sıfır.
  static bool koprusuz(PeriodSummary s, BazPara baz) {
    final temettu = s.temettuTRY;
    if (yatirdigin(s).abs() >= 0.005) return false;
    if (temettu != null && temettu.abs() >= 0.005) return false;
    if (s.komisyonTRY != null) return false;
    // Maskesiz kopyayla: "bakiyeyi gizle" açıkken maske rakam taşımaz ve
    // her dönemi "değişim yok" sayardı.
    final yazi = BazPara(baz.birim, baz.kur).fmt((s.piyasaTRY ?? 0).abs());
    return !RegExp(r'[1-9]').hasMatch(yazi);
  }

  @override
  Widget build(BuildContext context) {
    final s = summary;
    if (!cizilir(s)) return const SizedBox.shrink();
    final bas = s.baslangicTRY!;
    final son = s.sonTRY!;
    final piyasa = s.piyasaTRY!;
    final temettu = s.temettuTRY;
    final yatirilan = yatirdigin(s);
    final paraHareketi = yatirilan.abs() >= 0.005;
    final temettuVar = temettu != null && temettu.abs() >= 0.005;

    final enBuyuk = [
      bas.abs(),
      son.abs(),
      yatirilan.abs(),
      piyasa.abs(),
      if (temettu != null) temettu.abs(),
    ].reduce((a, b) => a > b ? a : b);

    final piyasaRenk = s.isFlat
        ? context.c.text36
        : (s.isNegative ? context.c.loss : context.c.gain);

    final l = context.l10n;
    final baslik = Text(
      l.whereItCameFrom,
      style: context.t.titleSmall?.copyWith(color: context.c.text58),
    );
    final kabuk = context.surfaceCard(radius: SandikRadius.lg);
    const dolgu = EdgeInsets.symmetric(
        horizontal: SandikSpace.md, vertical: SandikSpace.smd);

    // Hiçbir şey değişmediyse köprü YOK (Ar-Ge 2026-11-07 12:15 #2). Hafta
    // sonu ve açılıştan önce Bugün'de üç çubuk çiziliyordu: dönem başı
    // ₺31.240, fiyat etkisi ₺0, bugün ₺31.240; altındaki not da "değişimin
    // tamamı fiyattan" diyordu, oysa değişim yoktu. Para hareketi, temettü
    // ve komisyon yoksa ve fiyat etkisi yazıldığında sıfıra yuvarlanıyorsa
    // (`_CubukSatiri`'nın işaret kuralıyla aynı ölçüt) kart başlığıyla tek
    // cümle kalır. Durum renkle değil cümleyle söylenir.
    if (koprusuz(s, baz)) {
      return Container(
        key: const ValueKey('kopru_degisim_yok'),
        width: double.infinity,
        padding: dolgu,
        decoration: kabuk,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            baslik,
            const SizedBox(height: SandikSpace.sm),
            Text(
              s.period.intraday
                  ? l.noChangeBridgeToday
                  : l.noChangeBridgePeriod,
              style: context.t.bodyMedium?.copyWith(color: context.c.text58),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: dolgu,
      decoration: kabuk,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          baslik,
          const SizedBox(height: SandikSpace.smd),
          _CubukSatiri(
            baz: baz,
            etiket: l.periodStart,
            deger: bas,
            oran: bas.abs() / enBuyuk,
            renk: context.c.text36,
            isaretli: false,
          ),
          // Para hareketi olmayan dönemde "Yatırdığın ₺0" boş çubukla
          // çiziliyordu (müşteri raporu 2 Kas 20:45 #2). Satır yalnız para
          // girip çıktıysa; köprü yine toplanır (baş + piyasa = şimdi).
          if (paraHareketi) ...[
            const SizedBox(height: SandikSpace.sm),
            _CubukSatiri(
              baz: baz,
              etiket: l.investedRow,
              deger: yatirilan,
              oran: yatirilan.abs() / enBuyuk,
              // MAVİ — getiri değil, kullanıcının kendi parası.
              renk: context.c.info,
              isaretli: true,
            ),
          ],
          // Temettü kendi çubuğuyla (eksi): cebe giden para. Çubuk olarak
          // çizilmesi köprüyü BOZMAZ — artık "yatırdığın" temettüyü
          // içermiyor, dolayısıyla toplam = parçalar yine tutar.
          if (temettu != null) ...[
            const SizedBox(height: SandikSpace.sm),
            _CubukSatiri(
              baz: baz,
              etiket: l.dividendPocketRow,
              deger: -temettu,
              oran: temettu.abs() / enBuyuk,
              renk: context.c.text36,
              isaretli: true,
            ),
          ],
          const SizedBox(height: SandikSpace.sm),
          _CubukSatiri(
            baz: baz,
            etiket: l.marketAddedRow,
            deger: piyasa,
            oran: piyasa.abs() / enBuyuk,
            renk: piyasaRenk,
            isaretli: true,
          ),
          const SizedBox(height: SandikSpace.sm),
          _CubukSatiri(
            baz: baz,
            etiket: s.period.intraday ? l.todayWord : l.nowWord,
            deger: son,
            oran: son.abs() / enBuyuk,
            // Marka amberi METİN rengi olarak kullanılır; zemin amberFill
            // (bkz. design_token_leak_test — amberText zemin olamaz).
            renk: context.c.amberText,
            isaretli: false,
          ),
          // Komisyon: ÇUBUK değil, alt satır — zaten "yatırdığın"ın içinde
          // (`totalCostTRY` komisyonu içerir); satır yalnızca görünürlük
          // verir, toplama ikinci kez eklenmez.
          if (s.komisyonTRY != null) ...[
            const SizedBox(height: SandikSpace.smd),
            Divider(color: context.c.hairline, height: 1),
            const SizedBox(height: SandikSpace.smd),
            _KucukSatir(
              etiket: l.commissionPaid,
              deger: '−${baz.fmt(s.komisyonTRY!)}',
              ton: context.c.text58,
            ),
          ],

          const SizedBox(height: SandikSpace.smd),
          Divider(color: context.c.hairline, height: 1),
          const SizedBox(height: SandikSpace.smd),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 13, color: context.c.text36),
              const SizedBox(width: SandikSpace.sm),
              Expanded(
                // Dipnot yatırılan parayı ve temettüyü açıklar; ikisi de
                // yoksa tek cümle: değişimin tamamı fiyattan.
                child: Text(
                  paraHareketi || temettuVar
                      ? l.contributionNotReturn
                      : l.allChangeFromPrice,
                  style: context.t.bodySmall?.copyWith(color: context.c.text36),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Köprünün tek satırı: `[etiket] [yatay çubuk] [değer]`.
class _CubukSatiri extends StatelessWidget {
  final String etiket;
  final double deger;

  /// 0…1 — en büyük mutlak değere göre.
  final double oran;
  final Color renk;

  /// Değer `+`/`−` işaretiyle mi yazılsın? Dönem başı ve şimdiki değer
  /// birer SEVİYE, işaret taşımazlar; katkı ve piyasa birer DEĞİŞİM.
  final bool isaretli;

  final BazPara baz;

  const _CubukSatiri({
    required this.etiket,
    required this.deger,
    required this.oran,
    required this.renk,
    required this.isaretli,
    required this.baz,
  });

  @override
  Widget build(BuildContext context) {
    // Yazılan tutar sıfıra yuvarlanıyorsa işaret YOK: "−₺0" yönü olmayan
    // bir şeye yön yazardı (emülatör 2026-10-04, durgun günde "Fiyat etkisi
    // −₺0"; `isaretliYuzde` ile aynı kural).
    final mutlak = baz.fmt(deger.abs());
    final sifir = !RegExp(r'[1-9]').hasMatch(mutlak);
    final yazi =
        isaretli && !sifir ? '${deger >= 0 ? '+' : '−'}$mutlak' : mutlak;

    return Semantics(
      label: '$etiket $yazi',
      child: Row(
        children: [
          // Etiket sütunu sabit: dört çubuğun sol kenarı hizalanmalı,
          // yoksa uzunluk farkı çubukları kaydırır ve karşılaştırma bozulur.
          // 110pt + iki satır (2026-10-02): "Cebine aldığın temettü" ve
          // "Piyasanın kattığı" 86pt'te kesiliyordu ("Cebine aldığın…").
          SizedBox(
            width: 110,
            child: Text(
              etiket,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.t.bodySmall?.copyWith(color: context.c.text58),
            ),
          ),
          const SizedBox(width: SandikSpace.sm),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(SandikRadius.sm),
              child: Stack(
                children: [
                  Container(
                      height: 10,
                      color: context.c.text20.withValues(alpha: 0.25)),
                  FractionallySizedBox(
                    // Sıfır genişlikte çubuk görünmez olur; okunur bir
                    // asgari bırakılır ki "ölçüldü ve sıfıra yakın"
                    // bilgisi kaybolmasın.
                    widthFactor: oran.clamp(0.02, 1.0),
                    child: AnimatedContainer(
                      duration: SandikMotion.surfaceOf(context),
                      curve: SandikMotion.enter,
                      height: 10,
                      color: renk,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: SandikSpace.sm),
          // Değer sütunu da sabit genişlikte: sağ kenar hizalanınca göz
          // rakamları dikey olarak karşılaştırabiliyor.
          SizedBox(
            width: 92,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                yazi,
                maxLines: 1,
                style: context.t.numSmall.copyWith(color: renk),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// BLOK 3 — döneme özgü bağlam
// ═══════════════════════════════════════════════════════════════════════

/// Gün içi / yıl eğrisi — `DailySummary.normalizeForSparkline` ile aynı
/// normalize kuralından beslenir, böylece widget ve kilit ekranıyla aynı
/// eğri çizilir.
class _GunIciEgriKarti extends StatelessWidget {
  final PeriodSummary summary;

  /// `null` ise "Gün içi" (sözlükten). Varsayılan parametre olarak
  /// verilemez: `context` const bir başlangıç değerinde kullanılamaz.
  final String? baslik;

  const _GunIciEgriKarti({required this.summary, this.baslik});

  @override
  Widget build(BuildContext context) {
    final renk = summary.isFlat
        ? context.c.text36
        : (summary.isNegative ? context.c.loss : context.c.gain);

    return _BaglamKarti(
      baslik: baslik ?? context.l10n.intradayWord,
      child: SizedBox(
        height: 64,
        width: double.infinity,
        child: CustomPaint(
          painter: _SparklinePainter(
            // ORTAK katmanın normalize kuralı — ikinci bir ölçek YAZILMAZ.
            //
            // `normalizeForSparkline` saf ve statik; eksen sınırlarını
            // `niceAxisBounds` üzerinden kuruyor. Burada kendi min/max'ımızı
            // almak aynı portföyü widget'ta, kilit ekranında ve bu kartta
            // farklı gösterirdi — üç yüzeyin ayrışma sebebi tam olarak bu
            // sınıf hataydı (bkz. daily_summary.dart "Neden ayrı bir dosya").
            noktalar: DailySummary.normalizeForSparkline(summary.sparkline),
            renk: renk,
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> noktalar;
  final Color renk;

  const _SparklinePainter({required this.noktalar, required this.renk});

  @override
  void paint(Canvas canvas, Size size) {
    if (noktalar.length < 2) return;

    final path = Path();
    final dx = size.width / (noktalar.length - 1);
    for (var i = 0; i < noktalar.length; i++) {
      // Normalize 0…1 geliyor; 0 ALT kenar olduğu için y ters çevrilir.
      final y = size.height - noktalar[i].clamp(0.0, 1.0) * size.height;
      if (i == 0) {
        path.moveTo(0, y);
      } else {
        path.lineTo(dx * i, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = renk,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.renk != renk || old.noktalar != noktalar;
}

/// En iyi / en zayıf varlık satırları.
class _VarlikKarti extends StatelessWidget {
  final String baslik;
  final RecapAsset? enIyi;
  final RecapAsset? enZayif;

  const _VarlikKarti({required this.baslik, this.enIyi, this.enZayif});

  @override
  Widget build(BuildContext context) => _BaglamKarti(
        baslik: baslik,
        child: Column(
          children: [
            if (enIyi != null)
              _VarlikSatiri(varlik: enIyi!, renk: context.c.gain, yukari: true),
            if (enIyi != null && enZayif != null)
              const SizedBox(height: SandikSpace.sm),
            if (enZayif != null)
              _VarlikSatiri(
                  varlik: enZayif!, renk: context.c.loss, yukari: false),
          ],
        ),
      );
}

class _VarlikSatiri extends StatelessWidget {
  final RecapAsset varlik;
  final Color renk;
  final bool yukari;

  const _VarlikSatiri({
    required this.varlik,
    required this.renk,
    required this.yukari,
  });

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(
            yukari ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 14,
            color: renk,
          ),
          const SizedBox(width: SandikSpace.sm),
          Expanded(
            child: Text(
              varlik.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.t.bodyMedium?.copyWith(color: context.c.text90),
            ),
          ),
          const SizedBox(width: SandikSpace.sm),
          Text(
            // Elle "+"/"−" yazmak sıfırda "+%0,0" üretiyordu; ortak biçim.
            fmtPctIsaretli(varlik.changePct, digits: 1),
            style: context.t.numSmall.copyWith(color: renk),
          ),
        ],
      );
}

/// "Dönemin en iyi ve en zor günü" (Premium, 2026-11-11).
///
/// Satır deseni [_VarlikSatiri] ile aynı (ok + metin + işaretli yüzde), tek
/// farkla: metin SARILIR (`maxLines` yok). Tarih kısaltılamaz ve Dynamic
/// Type 3.1×'te "En az yükselen gün · 28 Aralık 2025" tek satıra sığmaz;
/// varlık adı gibi üç noktayla kesmek günü yok ederdi.
///
/// Durum yalnız renkle verilmez: ok yönü, işaret (+/−) ve etiket metni de
/// aynı şeyi söyler. Etiket dürüst kalır: en iyi gün de ekside ise ("hiç
/// artı gün yok") "En az düşen gün", en zor gün de artıda ise "En az
/// yükselen gün" yazar; kayıptaki günü "en iyi" diye kutlamak ekranın ton
/// kuralına aykırı (`RETENTION_STRATEJISI.md` §8).
///
/// Kilitliyken kart yarı açıktır (2026-11-12): en iyi günün TARİHİ aynı
/// hesaptan ([PeriodSummaryService.enIyiEnZorGun], Premium'un okuduğu
/// alan) ücretsiz yazılır, yüzde kilitli kalır (23 Kas'tan beri en zor
/// günün tarihi de açık; 7 Ara'dan beri açık hâlin iki satırı aynen
/// çizilir, yüzdenin yerinde kilit). Etiket açık hâldeki dürüstlük
/// kuralıyla aynı: en iyi gün de ekside ise "en az düşen gün". Kart ancak
/// hesap varken kurulur; tarihsiz eski cümleye düşülecek bir yol yok.
///
/// Grafikte o güne gitme bağlanmadı: grafiğin artı imleci yalnız dokunuşla
/// kurulan iç durum (`ZoomableChart._crosshairX`), dışarıdan seçim API'si
/// yok.
class _EnIyiGunKarti extends StatelessWidget {
  const _EnIyiGunKarti(
      {required this.gunler,
      required this.kilitli,
      this.simdi,
      this.baz = const BazPara.lira()});

  final ({DonemGunu enIyi, DonemGunu? enZor}) gunler;
  final bool kilitli;
  final DateTime? simdi;

  /// "En çok düşüren: THYAO −₺1.240" tutarı ekranın baz biriminde ve
  /// bakiye gizliyken maskeli (diğer kartların tutarlarıyla aynı nesne).
  final BazPara baz;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dil = context.tarihDili;
    final bugun = simdi ?? DateTime.now();
    String tarih(DonemGunu g) => fmtGunAy(g.gun, dil: dil, bugun: bugun);
    final enIyi = gunler.enIyi;
    final enZor = gunler.enZor;
    if (!kilitli) OzellikOlcumu.say(Ozellik.enIyiGun);
    // Başlık satırlarla AYNI kuraldan (Ar-Ge 7 Ara 22:06 #1): kayıptaki gün
    // "en iyi" diye kutlanmıyorsa başlık da kutlamaz. Tek gün → o günün adı;
    // iki gün ama dönemde hiç artı ya da hiç eksi gün yoksa "en iyi ve en
    // zor" vaadi tutmaz → nötr "uç günler". Kilitli ve açık hâl aynı başlık.
    final baslik = enZor == null
        ? (enIyi.pct < 0 ? l.leastDownDayTitle : l.bestDayTitle)
        : (enIyi.pct < 0 || enZor.pct > 0)
            ? l.extremeDaysTitle
            : l.bestToughestDayTitle;
    final iyiMetin = enIyi.pct < 0
        ? l.leastDownDayRow(tarih(enIyi))
        : l.bestDayRow(tarih(enIyi));
    final zorMetin = enZor == null
        ? null
        : enZor.pct > 0
            ? l.leastUpDayRow(tarih(enZor))
            : l.toughestDayRow(tarih(enZor));
    if (kilitli) {
      // Kilitli önizleme açık hâlin düzenini çizer (Ar-Ge 7 Ara 22:06 #2):
      // aynı iki satır, tarih açık; yüzdenin yerinde kilit, yön oku yerine
      // nötr nokta (renk/yön sızmaz). Eski tek zincir cümle 3,1×'te 4-5
      // satıra yayılıyordu. Kilit satırı nedenin VAR olduğunu söyler (#4);
      // etkileyen ölçülmediyse yalnız tutar vaat edilir (uydurma vaat yok).
      final etkiVar = enIyi.etkileyen != null || enZor?.etkileyen != null;
      return _BaglamKarti(
        baslik: baslik,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GunSatiri(gun: enIyi, baz: baz, metin: iyiMetin, kilitli: true),
            if (enZor != null && zorMetin != null) ...[
              const SizedBox(height: SandikSpace.sm),
              _GunSatiri(
                  gun: enZor, baz: baz, metin: zorMetin, kilitli: true),
            ],
            const SizedBox(height: SandikSpace.sm),
            KilitSatiri(
              metin: etkiVar ? l.bestDayMoverLocked : l.bestDayLockedHint,
              kaynak: 'en_iyi_gun',
              ozellik: 'en_iyi_gun',
            ),
          ],
        ),
      );
    }
    return _BaglamKarti(
      baslik: baslik,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GunSatiri(gun: enIyi, baz: baz, metin: iyiMetin),
          if (enZor != null && zorMetin != null) ...[
            const SizedBox(height: SandikSpace.sm),
            _GunSatiri(gun: enZor, baz: baz, metin: zorMetin),
          ],
          const SizedBox(height: SandikSpace.smd),
          Text(
            l.bestDayFootnote,
            style: context.t.bodySmall?.copyWith(color: context.c.text58),
          ),
        ],
      ),
    );
  }
}

/// Gün satırı. [DonemGunu.oGundenBeriPct] doluysa (yalnız en zor gün)
/// etiketin altına tek gri satır: "O günden beri +%6,1" (sakinlik,
/// 2026-11-12) — çıplak "−%4,2" o günün sonrasını da söylesin.
/// [DonemGunu.etkileyen] doluysa bir gri satır daha: "O gün en çok
/// düşüren: THYAO −₺1.240" / "… taşıyan: …" (Ar-Ge 15 Kas #2) — nedeni de
/// söylesin. Aynı renksiz kural; ölçülemeyen gün satırsız.
///
/// Alt satır bilerek RENKSİZ (ikincil metin rengi, kazanç/kayıp tonu yok):
/// toparlanma kutlanmaz, toparlanmama da kırmızıyla vurgulanmaz; yön
/// işaretle (+/−) okunur. Hesap serviste ([PeriodSummaryService
/// .oGundenBeriPct]); burası yalnız biçimler. Ekran okuyucu satırı alt
/// satırla birlikte tek cümle okur.
class _GunSatiri extends StatelessWidget {
  const _GunSatiri(
      {required this.gun,
      required this.metin,
      required this.baz,
      this.kilitli = false});

  final DonemGunu gun;
  final String metin;
  final BazPara baz;

  /// Kilitli önizleme (Ar-Ge 7 Ara 22:06 #2): etiket + tarih açık; yön
  /// oku yerine nötr nokta, yüzde yerine kilit. Alt satırlar (o günden
  /// beri, etkileyen, TL) hiç kurulmaz — sayı da yön de sızmaz.
  final bool kilitli;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (kilitli) {
      return _satir(
        context,
        Icon(Icons.circle, size: SandikSpace.sm, color: context.c.text58),
        Icon(Icons.lock_outline_rounded,
            size: SandikSpace.md,
            color: context.c.amberText,
            semanticLabel: l.kilitli),
        const [],
      );
    }
    // Renk ve ok YÖNDEN gelir (etiketten değil): "en iyi gün" ekside ise
    // kırmızı aşağı ok + "−" — üç işaret aynı şeyi söyler.
    final yukari = gun.pct >= 0;
    final renk = yukari ? context.c.gain : context.c.loss;
    final pct = fmtPctIsaretli(gun.pct, digits: 1);
    final beri = gun.oGundenBeriPct;
    // Günün TL hareketi (Ar-Ge 7 Ara 22:06 #3): yüzdenin altında küçük
    // gri; baz biriminde, bakiye gizliyken [BazPara] maskeler. İşaret
    // etkileyen satırıyla aynı kural. Ölçülmediyse satır yok.
    final piyasa = gun.piyasaTRY;
    final tutar = piyasa == null
        ? null
        : '${piyasa > 0 ? '+' : '\u2212'}${baz.fmt(piyasa.abs())}';
    // Ekran okuyucu tutarı yüzdenin hemen ardından okur.
    final pctOkunus = tutar == null ? pct : '$pct, $tutar';
    // En çok etkileyen pozisyon (Ar-Ge 15 Kas #2): yön GÜNÜN yönünden —
    // düşen günde "düşüren", yükselen günde "taşıyan". Hesap serviste
    // ([PeriodSummaryService.gunEnCokEtkileyen]); yoksa satır yok.
    final ad = gun.etkileyen;
    final tl = gun.etkileyenTRY;
    final etkiSatiri = (ad == null || tl == null)
        ? null
        : (yukari ? l.bestDayMover : l.toughestDayMover)(
            ad, '${tl > 0 ? '+' : '\u2212'}${baz.fmt(tl.abs())}');
    final String? beriSatiri;
    final String okunus;
    if (beri == null) {
      beriSatiri = null;
      okunus = l.dayRowA11y(metin, pctOkunus);
    } else {
      // |x| < 0,05 "+%0,0" değil düz "%0,0" (elde tutma satırının kuralı).
      final degisim = beri.abs() < 0.05
          ? fmtPct(0, digits: 1)
          : fmtPctIsaretli(beri, digits: 1);
      beriSatiri = l.toughestDaySince(degisim);
      okunus = l.toughestDaySinceA11y(metin, pctOkunus, degisim);
    }
    final altlar = [
      if (beriSatiri != null) beriSatiri,
      if (etkiSatiri != null) etkiSatiri,
    ];
    final ok = Icon(
      yukari ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
      size: SandikOlcu.ikonKucuk,
      color: renk,
    );
    final yuzde = Text(
      pct,
      style: context.t.numSmall.copyWith(color: renk),
    );
    final satir = _satir(context, ok, yuzde, altlar, tutar: tutar);
    if (altlar.isEmpty && tutar == null) return satir;
    return Semantics(
      container: true,
      label: etkiSatiri == null ? okunus : '$okunus $etkiSatiri',
      excludeSemantics: true,
      child: satir,
    );
  }

  Widget _satir(
      BuildContext context, Widget isaret, Widget sag, List<String> altlar,
      {String? tutar}) {
    final ikincil = context.t.bodySmall?.copyWith(color: context.c.text58);
    final etiket = Text(
      metin,
      style: context.t.bodyMedium?.copyWith(color: context.c.text90),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nokta da ok kadar yer tutar: kilitli ve açık hâlde etiket aynı
        // hizada başlar.
        SizedBox(width: SandikOlcu.ikonKucuk, child: Center(child: isaret)),
        const SizedBox(width: SandikSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: etiket),
                  const SizedBox(width: SandikSpace.sm),
                  sag,
                ],
              ),
              // Tutar yüzdenin altında, sağa yaslı ama kendi satırında:
              // etiketle aynı satırda yarışsaydı 3,1×'te altı haneli tutar
              // satırı taşırırdı; burada tüm genişliği kullanır, gerekirse
              // kırılır.
              if (tutar != null) ...[
                const SizedBox(height: SandikSpace.xs),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(tutar, style: ikincil, textAlign: TextAlign.end),
                ),
              ],
              for (final alt in altlar) ...[
                const SizedBox(height: SandikSpace.xs),
                Text(alt, style: ikincil),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// "5 işlem gününün 3'ü artıda" — dönem dalgalılığı bağlamı.
class _GunSayimiKarti extends StatelessWidget {
  final ({int artida, int toplam}) sayim;

  const _GunSayimiKarti({required this.sayim});

  @override
  Widget build(BuildContext context) => _BaglamKarti(
        baslik: context.l10n.periodCourse,
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.greenDaysOfTotal(sayim.toplam, sayim.artida),
                style: context.t.bodyMedium?.copyWith(color: context.c.text58),
              ),
            ),
          ],
        ),
      );
}

/// TÜFE farkı — 1A bloğu.
class _TufeKarti extends StatelessWidget {
  final double fark;

  const _TufeKarti({required this.fark});

  @override
  Widget build(BuildContext context) {
    final onde = fark >= 0;
    final ton = onde ? context.c.gain : context.c.loss;
    final mutlak = fmtNum(fark.abs(), digits: 1);

    return _BaglamKarti(
      baslik: context.l10n.againstInflation,
      child: Row(
        children: [
          // Yön RENKLE anlatılmaz — ok her zaman yanında (RealReturnStrip
          // ile aynı kural).
          Text(
            onde ? '▲' : '▼',
            style: context.t.labelLarge
                ?.copyWith(color: ton, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: SandikSpace.sm),
          Expanded(
            child: Text(
              onde
                  ? context.l10n.aheadOfInflationPeriod(mutlak)
                  : context.l10n.behindInflationPeriod(mutlak),
              style: context.t.bodyMedium?.copyWith(color: context.c.text58),
            ),
          ),
        ],
      ),
    );
  }
}

/// Enflasyona göre — ekranın en önemli kartı.
///
/// ## Tek sayı: puan farkı (müşteri testi, 2026-10-01)
/// Kart dört yüzde taşıyordu: bileşik reel getiri (başlık), nominal, TÜFE,
/// puan farkı; altında bir de "Ağu sonundan bugüne" köprüsü. Emülatör
/// turunda birikimci "reel getirim 4,03 mü, 4,5 mi?" diye sordu; Ana ekran
/// aynı anda "5,4 puan önde" diyordu (puan diliyle). Karar: **başlık puan
/// farkı** — Ana ekranla aynı sayı, aynı kelimeler ("4,5 puan önde").
/// Bileşik reel getiri matematiksel olarak daha doğru ama gündelik dilin
/// okuduğu sayı değil; katlanır "Nasıl hesaplandı" bölümüne iner, silinmez.
///
/// ## Pencere cümlenin İÇİNDE
/// Üst kart bugüne kadar, bu kart son açıklanmış TÜFE ayının sonuna kadar
/// ölçer. Eskiden bu fark iki paragraflık dipnotla anlatılıyordu; 6A'da üst
/// kart "+%15 artıda", bu kart "alım gücün geriledi" yazınca kullanıcı
/// dipnotu değil çelişkiyi okudu. Şimdi ilk cümle pencereyi adıyla söyler:
/// "Mart – Ağustos arasında birikimin %8,6 arttı, enflasyon %13,1 oldu."
/// 1A'da "Ağustos ayında…" (kart Eylül'ü değil Ağustos'u ölçüyor; bunu
/// gizlemek yerine ilk kelimede söylüyoruz). Tek not kalır: bir sonraki
/// TÜFE'nin ne zaman geleceği.
///
/// ## Pencere kısaltıldıysa
/// 5Y'de endeks o kadar geriye gitmiyor; kart eskiden HİÇ çizilmiyordu.
/// `InflationService.pencereKapsayan` veri olan en erken aya (ya da ilk
/// alıma) çeker, kart "ilk alımından … sonuna" diye yazar ve kısaltıldığını
/// söyler. Uydurma yok, sessizlik de yok.
///
/// Ay biçimleri `context.tarihDili` ile kurulur (delegate'siz testte
/// Türkçe'ye düşer). Gün yazılmaz: endeks aylık bir ölçüm.
class _ReelGetiriKarti extends StatefulWidget {
  /// Bileşik reel getiri (%). Katlanır bölümde.
  final double reel;

  /// Nominal getiri (%) — cümlenin "birikimin %36,0 arttı" parçası.
  final double? nominal;

  /// Dönemin kümülatif TÜFE'si (%).
  final double? tufe;

  /// Puan farkı (nominal − TÜFE). BAŞLIK bu sayıdır.
  final double? fark;

  /// Dönem etiketi ("son 1 yıl"). Yalnızca gerçek pencere bilinmiyorsa.
  final String donemEtiketi;

  /// Karşılaştırmanın GERÇEK uçları (portföy serisi: ay SONLARI).
  final DateTime? baslangic;
  final DateTime? bitis;

  /// TÜFE penceresinin sonundan bugüne getiri — katlanır bölümde.
  final TufeKoprusu? kopru;

  /// Açıklama tarihi geçti mi kararı için.
  final DateTime simdi;

  /// Pencere veri olan en erken aya çekildi (`InflationWindow.kisaltildi`).
  final bool pencereKisaltildi;

  /// Kapsamdaki ilk alım — kısaltılmış pencerede cümle buradan başlar.
  final DateTime? ilkAlim;

  const _ReelGetiriKarti({
    required this.reel,
    required this.donemEtiketi,
    required this.simdi,
    this.nominal,
    this.tufe,
    this.fark,
    this.baslangic,
    this.bitis,
    this.kopru,
    this.pencereKisaltildi = false,
    this.ilkAlim,
  });

  @override
  State<_ReelGetiriKarti> createState() => _ReelGetiriKartiState();
}

class _ReelGetiriKartiState extends State<_ReelGetiriKarti> {
  /// "Nasıl hesaplandı" açık mı. Varsayılan kapalı: kartın ilk bakışta tek
  /// sayı söylemesi bu kararın özü.
  bool _ayrintiAcik = false;

  static int _ayAdedi(DateTime bas, DateTime bitis) =>
      (bitis.year - bas.year) * 12 + (bitis.month - bas.month);

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final l = context.l10n;
    final c = context.c;
    final dil = context.tarihDili;
    final pencereBelli = w.baslangic != null && w.bitis != null;

    // ── Hüküm: puan farkından (Ana ekranla AYNI kural) ────────────────
    // Ekranda "0,0 puan"a yuvarlanan fark yön söylemez — başa baş.
    final fark = w.fark;
    final puanMetni = fark == null ? null : fmtNum(fark.abs(), digits: 1);
    final basaBas = puanMetni != null && puanMetni == fmtNum(0, digits: 1);
    final hukum = fark == null
        ? InflationService.hukum(w.reel)
        : basaBas
            ? EnflasyonHukmu.basaBas
            : (fark > 0 ? EnflasyonHukmu.ustunde : EnflasyonHukmu.altinda);
    final ton = switch (hukum) {
      EnflasyonHukmu.ustunde => c.gain,
      EnflasyonHukmu.altinda => c.loss,
      EnflasyonHukmu.basaBas => c.text58,
    };
    final ok = switch (hukum) {
      EnflasyonHukmu.ustunde => '▲',
      EnflasyonHukmu.altinda => '▼',
      EnflasyonHukmu.basaBas => '=',
    };
    // Başlık sayısı: puan farkı; yoksa (eski veri yolu) bileşik reel.
    final baslikSayisi = puanMetni == null
        ? fmtPct(w.reel.abs())
        : switch (hukum) {
            EnflasyonHukmu.ustunde => l.todayRealAhead(puanMetni),
            EnflasyonHukmu.altinda => l.todayRealBehind(puanMetni),
            EnflasyonHukmu.basaBas => l.todayRealEven,
          };

    // ── Cümle: pencere + nominal + TÜFE tek cümlede ────────────────────
    String? cumle;
    if (pencereBelli && w.nominal != null && w.tufe != null) {
      final n = w.nominal!;
      final degisim = n.abs() < 0.05
          ? l.savingsFlat
          : n > 0
              ? l.savingsRose(fmtPct(n.abs(), digits: 1))
              : l.savingsFell(fmtPct(n.abs(), digits: 1));
      final cpi = fmtPct(w.tufe!, digits: 1);
      final bas = w.baslangic!;
      final bitis = w.bitis!;
      final ayAdedi = (bitis.year - bas.year) * 12 + (bitis.month - bas.month);
      // Ölçülen ilk ay: seri bir önceki ayın SONUNDAN başlar.
      final ilkOlculenAy = DateTime(bas.year, bas.month + 1, 1);
      final uzunAy = DateFormat('MMMM', dil);
      final uzunAyYil = DateFormat('MMMM yyyy', dil);
      // "İlk alımından" yalnızca pencere gerçekten ilk alımın ayına
      // çekildiyse; endeksin ilk ayına çekildiyse (ilk alım daha eski)
      // aralık cümlesi + kısaltma notu — "14 Eyl 2023'ten" deyip Ekim
      // 2024'ten ölçmek yanlış bilgi olurdu (emülatör 2026-10-02).
      final ilkAlimAyinaCekildi = w.pencereKisaltildi &&
          w.ilkAlim != null &&
          ilkOlculenAy.year == w.ilkAlim!.year &&
          ilkOlculenAy.month == w.ilkAlim!.month;
      if (ilkAlimAyinaCekildi) {
        cumle = l.cpiSentenceSinceFirstBuy(
          DateFormat('d MMMM yyyy', dil).format(w.ilkAlim!),
          uzunAy.format(bitis),
          degisim,
          cpi,
        );
      } else if (ayAdedi == 1) {
        cumle = l.cpiSentenceMonth(uzunAyYil.format(bitis), degisim, cpi);
      } else if (ayAdedi == 12) {
        final kisa = DateFormat('MMM yyyy', dil);
        cumle = l.cpiSentenceYear(
            kisa.format(bas), kisa.format(bitis), degisim, cpi);
      } else {
        cumle = l.cpiSentenceRange(
            uzunAy.format(ilkOlculenAy), uzunAyYil.format(bitis), degisim, cpi);
      }
    }
    final hukumCumlesi = switch (hukum) {
      EnflasyonHukmu.ustunde => l.purchasingPowerUp,
      EnflasyonHukmu.altinda => l.purchasingPowerDown,
      EnflasyonHukmu.basaBas => l.purchasingPowerKept,
    };

    // ── Not: bir sonraki TÜFE ne zaman ─────────────────────────────────
    String? sonrakiNot;
    if (pencereBelli) {
      final eksikAy = DateTime(w.bitis!.year, w.bitis!.month + 1, 1);
      final aciklama = TuikTakvimi.aciklamaTarihi(eksikAy);
      final ayAdi = DateFormat('MMMM', dil).format(eksikAy);
      sonrakiNot = aciklama.isAfter(w.simdi)
          ? l.cpiNextNote(ayAdi, DateFormat('d MMMM', dil).format(aciklama))
          : l.cpiNextNoteLate(ayAdi);
    }
    String? kisaltmaNotu;
    if (w.pencereKisaltildi && w.baslangic != null) {
      final ilkOlculenAy =
          DateTime(w.baslangic!.year, w.baslangic!.month + 1, 1);
      kisaltmaNotu =
          l.cpiShortenedNote(DateFormat('MMMM yyyy', dil).format(ilkOlculenAy));
    }

    return _BaglamKarti(
      // Ana ekrandaki satırla AYNI başlık ("Enflasyona göre"): iki yüzey
      // aynı soruyu aynı adla sormalı.
      baslik: l.todayRealLabel,
      cip: pencereBelli
          ? AralikMetni.olculenAylar(l, dil, bas: w.baslangic!, bitis: w.bitis!)
          : w.donemEtiketi,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              // Yön RENKLE anlatılmaz — ok her zaman yanında.
              Text(
                ok,
                style: context.t.labelLarge
                    ?.copyWith(color: ton, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: SandikSpace.sm),
              Expanded(
                child: Text(
                  baslikSayisi,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.t.numMedium.copyWith(color: ton),
                ),
              ),
            ],
          ),
          const SizedBox(height: SandikSpace.xs),
          Text(
            // "…enflasyon %13,1 oldu; alım gücün geriledi." — hüküm aynı
            // cümlenin devamı. Cümle kurulamadıysa hüküm tek başına, büyük
            // harfle.
            cumle == null
                ? (hukumCumlesi.isEmpty
                    ? hukumCumlesi
                    : hukumCumlesi[0].toUpperCase() + hukumCumlesi.substring(1))
                : '${cumle.endsWith('.') ? cumle.substring(0, cumle.length - 1) : cumle}; $hukumCumlesi',
            style: context.t.bodySmall?.copyWith(color: c.text58),
          ),
          if (kisaltmaNotu != null) ...[
            const SizedBox(height: SandikSpace.xs),
            Text(
              kisaltmaNotu,
              style: context.t.bodySmall?.copyWith(color: c.text36),
            ),
          ],
          if (sonrakiNot != null) ...[
            const SizedBox(height: SandikSpace.xs),
            Text(
              sonrakiNot,
              style: context.t.bodySmall?.copyWith(color: c.text36),
            ),
          ],
          // ── Nasıl hesaplandı (katlanır) ──────────────────────────────
          // Ham girdiler burada: kullanıcı TÜİK'le doğrulayabilmeli ama
          // ilk bakışta tek sayı görmeli.
          const SizedBox(height: SandikSpace.smd),
          Divider(color: c.hairline, height: 1),
          SandikTappable(
            semanticLabel: _ayrintiAcik
                ? l.rowExpandedSemantics(l.cpiHowComputed)
                : l.rowCollapsedSemantics(l.cpiHowComputed),
            onTap: () => setState(() => _ayrintiAcik = !_ayrintiAcik),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: SandikTouch.min),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.cpiHowComputed,
                      style: context.t.bodySmall?.copyWith(
                          color: c.text58, fontWeight: FontWeight.w600),
                    ),
                  ),
                  SandikAcilirOk(
                    acik: _ayrintiAcik,
                    child: Icon(Icons.expand_more_rounded,
                        size: 18, color: c.text36),
                  ),
                ],
              ),
            ),
          ),
          SandikAcilir(
            acik: _ayrintiAcik,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _KucukSatir(
                    etiket: l.compoundRealReturn,
                    deger: fmtPctIsaretli(w.reel)),
                if (w.nominal != null && w.tufe != null) ...[
                  const SizedBox(height: SandikSpace.sm),
                  _KucukSatir(
                      etiket: pencereBelli
                          ? l.nominalReturnInWindow
                          : l.nominalReturn,
                      deger: fmtPctIsaretli(w.nominal!)),
                  const SizedBox(height: SandikSpace.sm),
                  _KucukSatir(etiket: l.periodCpi, deger: fmtPct(w.tufe!)),
                ],
                if (pencereBelli) ...[
                  const SizedBox(height: SandikSpace.sm),
                  Text(
                    // Çiple aynı kural (`AralikMetni.olculenAylar`): tek ay
                    // adıyla, on iki ay TÜİK diliyle (Ağustos → Ağustos),
                    // arası ilk ÖLÇÜLEN aydan.
                    AralikMetni.tekAyMi(w.baslangic!, w.bitis!)
                        ? l.cpiWindowMonth(
                            DateFormat('MMMM yyyy', dil).format(w.bitis!))
                        : l.cpiWindowRange(
                            DateFormat('MMMM yyyy', dil).format(
                                _ayAdedi(w.baslangic!, w.bitis!) == 12
                                    ? w.baslangic!
                                    : DateTime(w.baslangic!.year,
                                        w.baslangic!.month + 1, 1)),
                            DateFormat('MMMM yyyy', dil).format(w.bitis!),
                          ),
                    style: context.t.bodySmall?.copyWith(color: c.text36),
                  ),
                ],
                if (pencereBelli && w.kopru != null) ...[
                  const SizedBox(height: SandikSpace.sm),
                  _KucukSatir(
                    etiket: l.sinceCpiWindowEnd(
                        DateFormat('MMM', dil).format(w.kopru!.pencereSonu)),
                    deger: fmtPctIsaretli(w.kopru!.getiriPct),
                    ton: context.signColor(w.kopru!.getiriPct),
                  ),
                ],
                const SizedBox(height: SandikSpace.sm),
                _KucukSatir(etiket: l.cpiSourceLabel, deger: l.cpiSourceValue),
                const SizedBox(height: SandikSpace.xs),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// TÜFE endeksi henüz yok — reel getirinin YERİNE çizilir.
///
/// **Neden sessiz kalmıyoruz.** `inflation_index` boş doğuyor ve
/// doldurulması bir kurulum adımına bağlı (`EVDS_API_KEY`). Kart hiç
/// çizilmediğinde iki taraf da kör kalıyordu: kullanıcı özelliğin var
/// olduğunu bilmiyor, geliştirici de kurulumun eksik kaldığını fark
/// etmiyordu. Bu projede tam olarak bu hata sınıfı dört ay boyunca sessizce
/// yaşandı (bkz. `0054_cron_auth_header.sql`).
///
/// Ton dikkatli: bu bir HATA mesajı değil. Kullanıcının yaptığı bir şeyle
/// ilgili değil, düzeltebileceği bir şey de yok — bilgilendirir ve geçer.
/// Uyarı ikonu ya da kırmızı renk kullanılmaz.
class _EnflasyonBekleniyorKarti extends StatelessWidget {
  const _EnflasyonBekleniyorKarti();

  @override
  Widget build(BuildContext context) => _BaglamKarti(
        baslik: context.l10n.realReturn,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.schedule_rounded, size: 15, color: context.c.text36),
            const SizedBox(width: SandikSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.cpiNotLoaded,
                    style:
                        context.t.bodyMedium?.copyWith(color: context.c.text58),
                  ),
                  const SizedBox(height: SandikSpace.xs),
                  Text(
                    context.l10n.cpiNotLoadedBody,
                    style:
                        context.t.bodySmall?.copyWith(color: context.c.text36),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

/// Kart içi `etiket … değer` satırı — ham girdileri listelemek için.
class _KucukSatir extends StatelessWidget {
  final String etiket;
  final String deger;
  final Color? ton;

  const _KucukSatir({required this.etiket, required this.deger, this.ton});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              etiket,
              style: context.t.bodySmall?.copyWith(color: context.c.text36),
            ),
          ),
          const SizedBox(width: SandikSpace.sm),
          Text(
            deger,
            style: context.t.numSmall
                .copyWith(color: ton ?? context.c.text58, fontSize: null),
          ),
        ],
      );
}

/// Tür dağılımı değişimi — 1A bloğu.
class _DagilimKarti extends StatelessWidget {
  final Map<AssetType, double> basi;
  final Map<AssetType, double> sonu;

  const _DagilimKarti({required this.basi, required this.sonu});

  @override
  Widget build(BuildContext context) {
    final basToplam = basi.values.fold<double>(0, (a, b) => a + b);
    final sonToplam = sonu.values.fold<double>(0, (a, b) => a + b);
    if (basToplam <= 0 || sonToplam <= 0) return const SizedBox.shrink();

    // İki uçtaki türlerin BİRLEŞİMİ: dönem içinde girilen ya da tamamen
    // çıkılan tür de görünmeli.
    final turler = <AssetType>{...basi.keys, ...sonu.keys}.toList()
      ..sort((a, b) =>
          ((sonu[b] ?? 0) / sonToplam).compareTo((sonu[a] ?? 0) / sonToplam));

    return _BaglamKarti(
      baslik: context.l10n.allocationChange,
      child: Column(
        children: [
          for (final t in turler.take(5)) ...[
            _DagilimSatiri(
              tur: t,
              basPay: (basi[t] ?? 0) / basToplam * 100,
              sonPay: (sonu[t] ?? 0) / sonToplam * 100,
            ),
            if (t != turler.take(5).last)
              const SizedBox(height: SandikSpace.sm),
          ],
        ],
      ),
    );
  }
}

class _DagilimSatiri extends StatelessWidget {
  final AssetType tur;
  final double basPay;
  final double sonPay;

  const _DagilimSatiri({
    required this.tur,
    required this.basPay,
    required this.sonPay,
  });

  @override
  Widget build(BuildContext context) {
    final delta = sonPay - basPay;
    // Yarım puanın altı gürültüdür; ok göstermek "değişti" sinyali verirdi.
    final anlamli = delta.abs() >= 0.5;

    return Row(
      children: [
        Expanded(
          child: Text(
            tur.labelOf(context.l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.t.bodyMedium?.copyWith(color: context.c.text90),
          ),
        ),
        Text(
          '${fmtPct(basPay, digits: 0)} → ${fmtPct(sonPay, digits: 0)}',
          style: context.t.numSmall.copyWith(color: context.c.text58),
        ),
        if (anlamli) ...[
          const SizedBox(width: SandikSpace.sm),
          // Dağılım kayması bir KAZANÇ değil; yeşil/kırmızı vermek
          // "altına kayman iyi oldu" gibi bir yargı üretirdi (SPK: durum
          // bildir, eylem/yargı önerme). Nötr ton.
          Icon(
            delta > 0
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            size: 12,
            color: context.c.text36,
          ),
        ],
      ],
    );
  }
}

/// Benchmark şeridi — 6A bloğu.
///
/// **Renk kuralı:** bütün çubuklar sessiz `text20`; YALNIZCA kullanıcının
/// çubuğu `amberFill`. Beş kategorik renk (kırmızıdan yeşile bir duvar)
/// sinyali öldürür — göz tek vurguyu arıyor.
class _BenchmarkKarti extends StatelessWidget {
  /// 1 = en üst dilim, 100 = en alt.
  final int percentile;
  final int? katilimci;

  const _BenchmarkKarti({required this.percentile, this.katilimci});

  /// Beş kova: ilk %20, %20-40, … Kullanıcının kovası vurgulanır.
  static const _kovaSayisi = 5;

  @override
  Widget build(BuildContext context) {
    final kova = ((percentile - 1) / (100 / _kovaSayisi))
        .floor()
        .clamp(0, _kovaSayisi - 1);
    final ustundeOlduklari = 100 - percentile;

    return _BaglamKarti(
      baslik: context.l10n.sixMonthComparison,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < _kovaSayisi; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: SandikMotion.surfaceOf(context),
                    curve: SandikMotion.enter,
                    height: 28,
                    decoration: BoxDecoration(
                      color: i == kova
                          ? context.c.amberFill
                          : context.c.text20.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(SandikRadius.sm),
                    ),
                  ),
                ),
                if (i < _kovaSayisi - 1) const SizedBox(width: SandikSpace.xs),
              ],
            ],
          ),
          const SizedBox(height: SandikSpace.sm),
          Text(
            '${context.l10n.percentileSentence(ustundeOlduklari)}'
            '${katilimci != null ? ' ${context.l10n.nPeopleParen(katilimci!)}' : ''}',
            style: context.t.bodySmall?.copyWith(color: context.c.text58),
          ),
        ],
      ),
    );
  }
}

/// Portföy karakteri — 1Y bloğu.
class _KarakterKarti extends StatelessWidget {
  final PortfolioCharacter karakter;

  const _KarakterKarti({required this.karakter});

  @override
  Widget build(BuildContext context) => _BaglamKarti(
        baslik: context.l10n.portfolioCharacter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              karakter.label,
              style: context.t.numMedium.copyWith(color: context.c.amberText),
            ),
            const SizedBox(height: SandikSpace.xs),
            Text(
              karakter.tagline,
              style: context.t.bodySmall?.copyWith(color: context.c.text58),
            ),
          ],
        ),
      );
}

/// En sabırlı varlık — 1Y bloğu.
class _SabirKarti extends StatelessWidget {
  final RecapAsset varlik;
  final int gun;

  const _SabirKarti({required this.varlik, required this.gun});

  @override
  Widget build(BuildContext context) => _BaglamKarti(
        baslik: context.l10n.mostPatientAsset,
        child: Row(
          children: [
            Expanded(
              child: Text(
                varlik.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.t.bodyMedium?.copyWith(color: context.c.text90),
              ),
            ),
            Text(
              context.l10n.nDays(gun),
              style: context.t.numSmall.copyWith(color: context.c.text58),
            ),
          ],
        ),
      );
}

/// Bağlam bloklarının ortak kabuğu.
class _BaglamKarti extends StatelessWidget {
  final String baslik;
  final Widget child;

  /// Başlığın yanındaki aralık çipi ([AralikCipi]); `null` ise yok.
  final String? cip;

  const _BaglamKarti({required this.baslik, required this.child, this.cip});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
            horizontal: SandikSpace.md, vertical: SandikSpace.smd),
        decoration: context.surfaceCard(radius: SandikRadius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BaslikSatiri(baslik: baslik, cip: cip),
            const SizedBox(height: SandikSpace.smd),
            child,
          ],
        ),
      );
}

/// Kart başlığı + (varsa) aralık çipi.
///
/// `Wrap`: 320pt'de uzun başlık ("Paranın getirisi · 1Y") ile çip
/// ("1 Eki 25 - bugün") yan yana sığmazsa çip alt satıra iner; `Row` ile
/// ya başlık kesilirdi ya taşardı.
class _BaslikSatiri extends StatelessWidget {
  const _BaslikSatiri({required this.baslik, this.cip});

  final String baslik;
  final String? cip;

  @override
  Widget build(BuildContext context) {
    final yazi = Text(
      baslik,
      style: context.t.titleSmall?.copyWith(color: context.c.text58),
    );
    if (cip == null) return yazi;
    return Wrap(
      spacing: SandikSpace.sm,
      runSpacing: SandikSpace.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [yazi, AralikCipi(cip!)],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// BLOK 4 — birikim disiplini, portföy sağlığı, para ağırlıklı getiri
//
// Bu üçü döneme DEĞİL kullanıcıya ait sorular:
//   · "düzenli biriktiriyor muyum?"      → ContributionKarti
//   · "yumurtalar tek sepette mi?"       → SaglikKarti
//   · "zamanlamam işe yaradı mı?"        → XirrKarti
// Hepsi verisi geldiğinde çizilir, gelmediğinde HİÇ çizilmez — bu ekranın
// baştan beri taşıdığı "ölçülmeyen sayı uydurulmaz" kuralı.
// ═══════════════════════════════════════════════════════════════════════

/// Birikim disiplini — haftalık / aylık / yıllık net katkı çubukları.
///
/// Kartın taşıdığı argüman: **piyasa senin kontrolünde değil, birikim
/// senin kontrolünde.** Kayıp dönemde bile doğru ve kullanıcıyı işlem
/// yapmaya değil devam etmeye yönlendiren tek sayı bu.
///
/// Negatif kova KIRMIZI çizilir ve "birikim" sayılmaz: para çekilen bir ayı
/// yeşil göstermek, kullanıcının kendi davranışı hakkında yanlış bilgi
/// vermek olurdu.
class ContributionKarti extends StatelessWidget {
  final ContributionSummary ozet;
  final ContributionInterval aralik;

  /// Aralık değiştirildiğinde. `null` ise seçici çizilmez.
  final ValueChanged<ContributionInterval>? onAralik;

  /// Gösterim birimi (Faz 3.2); varsayılan ₺.
  final BazPara baz;

  /// Aylık birikim serisi (bayrak `birikim_serisi`). `null` iken kart
  /// birebir eski hâlinde çizilir. Aralık seçicisinden BAĞIMSIZ: seri her
  /// zaman aylıktır (yasin kararı 2026-10-05), haftalık çubuklara bakarken
  /// de aynı seri görünür.
  final BirikimSerisi? seri;

  /// Defterde BES var mı — "BES otomatik katkıları dahil" notu için.
  final bool besDahil;

  const ContributionKarti({
    super.key,
    required this.ozet,
    required this.aralik,
    this.onAralik,
    this.baz = const BazPara.lira(),
    this.seri,
    this.besDahil = false,
  });

  /// Kova ifadesi: "Eylül ayında" / "29 Eyl haftasında" / "2025 yılında".
  /// Türkçe ek uyumu için ("Eylül'de" / "Ağustos'ta") ay adı yerine
  /// "ayında" kalıbı — ek seçmek gerekmez.
  String _kovaIfadesi(BuildContext context, ContributionBucket k) {
    final l = context.l10n;
    final dil = context.tarihDili;
    return switch (aralik) {
      ContributionInterval.aylik =>
        l.inMonthPhrase(DateFormat('MMMM', dil).format(k.start)),
      ContributionInterval.haftalik =>
        l.inWeekPhrase(DateFormat('d MMM', dil).format(k.start)),
      ContributionInterval.yillik => l.inYearPhrase('${k.start.year}'),
    };
  }

  /// "Son 6 ayın" — tek katkı cümlesinin öznesi.
  String _donemIfadesi(BuildContext context) {
    final l = context.l10n;
    final n = '${ozet.kovalar.length}';
    return switch (aralik) {
      ContributionInterval.aylik => l.ofLastNMonths(n),
      ContributionInterval.haftalik => l.ofLastNWeeks(n),
      ContributionInterval.yillik => l.ofLastNYears(n),
    };
  }

  /// Tek katkı dönemi: "Son 6 ayın yalnızca birinde para yatırdın: Eylül
  /// ayında ₺529.881. Haziran ayında ₺12.000 çektin."
  String _tekKatkiCumlesi(BuildContext context) {
    final l = context.l10n;
    final katki = ozet.kovalar
        .firstWhere((k) => k.netTRY > 0, orElse: () => ozet.kovalar.first);
    final parcalar = [
      l.singleContribution(_donemIfadesi(context), _kovaIfadesi(context, katki),
          baz.fmt(katki.netTRY)),
      for (final k in ozet.kovalar)
        if (k.netTRY < -0.5)
          l.singleWithdrawal(_kovaIfadesi(context, k), baz.fmt(k.netTRY.abs())),
    ];
    return parcalar.join(' ');
  }

  /// Hiç katkı yok: satış varsa onu söyler, yoksa "yeni para girmemiş".
  String _bosCumle(BuildContext context) {
    final l = context.l10n;
    final satislar = ozet.kovalar.where((k) => k.netTRY < -0.5).toList();
    if (satislar.isEmpty) return l.noNewMoney;
    if (satislar.length == 1) {
      return l.onlySalesInWindow(_kovaIfadesi(context, satislar.first),
          '−${baz.fmt(satislar.first.netTRY.abs())}');
    }
    final toplam = satislar.fold(0.0, (a, k) => a + k.netTRY.abs());
    return l.onlySalesInWindowTotal('−${baz.fmt(toplam)}');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enBuyuk = ozet.enBuyukMutlak;

    return _BaglamKarti(
      baslik: context.l10n.savingDiscipline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onAralik != null) ...[
            _AralikSecici(secili: aralik, onSec: onAralik!),
            const SizedBox(height: SandikSpace.smd),
          ],

          // Hiç katkı yoksa büyük sayı yok — dürüst boş hâl. Satış varsa
          // onu söyler: "yeni para girmemiş" cümlesinin altında kırmızı
          // bir satış çubuğu çelişkiydi (müşteri testi 2026-10-01, Hisse).
          if (ozet.bos)
            Text(
              _bosCumle(context),
              style: context.t.bodyMedium?.copyWith(color: c.text58),
            )
          else ...[
            Text(
              baz.fmt(ozet.toplamTRY),
              style: context.t.numMedium.copyWith(
                color: ozet.toplamTRY >= 0 ? c.amberText : c.loss,
              ),
            ),
            const SizedBox(height: SandikSpace.xs),
            Text(
              aralik.sonNDonem(context.l10n, ozet.kovalar.length),
              style: context.t.bodySmall?.copyWith(color: c.text36),
            ),
          ],

          if (enBuyuk > 0) ...[
            const SizedBox(height: SandikSpace.md),
            SizedBox(
              height: 64,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < ozet.kovalar.length; i++) ...[
                    if (i > 0) const SizedBox(width: SandikSpace.sm),
                    Expanded(
                      child: _KatkiCubugu(
                        baz: baz,
                        kova: ozet.kovalar[i],
                        oran: ozet.kovalar[i].netTRY.abs() / enBuyuk,
                        aralik: aralik,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // Tek katkı dönemi: ortalama, en yüksek ve "geçen döneme göre"
          // üçü de aynı sayıyı tekrarlıyordu (₺529.881 × 3; müşteri testi
          // 2026-10-01). Dört satır yerine tek cümle: "Son 6 ayın yalnızca
          // birinde para yatırdın: Eylül ayında ₺529.881." Satırlar iki ve
          // üzeri katkı döneminde anlam taşır, orada kalır.
          if (ozet.katkiliKovaSayisi == 1) ...[
            const SizedBox(height: SandikSpace.smd),
            Divider(color: c.hairline, height: 1),
            const SizedBox(height: SandikSpace.smd),
            Text(
              _tekKatkiCumlesi(context),
              style: context.t.bodySmall?.copyWith(color: c.text58),
            ),
          ] else if (!ozet.bos) ...[
            const SizedBox(height: SandikSpace.smd),
            Divider(color: c.hairline, height: 1),
            const SizedBox(height: SandikSpace.smd),
            if (ozet.ortalamaTRY != null)
              _KucukSatir(
                etiket: aralik.ortalamaBasligi(context.l10n),
                deger: baz.fmt(ozet.ortalamaTRY!),
              ),
            if (ozet.zirve != null) ...[
              const SizedBox(height: SandikSpace.sm),
              _KucukSatir(
                etiket: context.l10n.highestWord,
                deger: baz.fmt(ozet.zirve!.netTRY),
              ),
            ],
            const SizedBox(height: SandikSpace.sm),
            _KucukSatir(
              etiket: context.l10n.contributingPeriods,
              deger: '${ozet.katkiliKovaSayisi} / ${ozet.kovalar.length}',
            ),
            if (ozet.sonFarkTRY != null) ...[
              const SizedBox(height: SandikSpace.sm),
              _KucukSatir(
                etiket: aralik.gecenDonemeGore(context.l10n),
                deger: '${ozet.sonFarkTRY! >= 0 ? '+' : '−'}'
                    '${baz.fmt(ozet.sonFarkTRY!.abs())}',
                ton: ozet.sonFarkTRY! >= 0 ? c.gain : c.loss,
              ),
            ],
          ],

          if (ozet.trend != null && ozet.katkiliKovaSayisi > 1) ...[
            const SizedBox(height: SandikSpace.smd),
            Text(
              aralik.trendCumlesi(
                  context.l10n,
                  switch (ozet.trend!) {
                    ContributionTrend.artiyor => 1,
                    ContributionTrend.sabit => 0,
                    ContributionTrend.azaliyor => -1,
                  }),
              style: context.t.bodySmall?.copyWith(color: c.text58),
            ),
          ],

          // Seri en altta: kartın mevcut düzenine dokunmadan eklenir ve
          // bayrak kapalıyken hiçbir şey çizilmez.
          if (seri != null) ...[
            const SizedBox(height: SandikSpace.md),
            Divider(color: c.hairline, height: 1),
            const SizedBox(height: SandikSpace.smd),
            _SeriBolumu(seri: seri!, besDahil: besDahil),
          ],
        ],
      ),
    );
  }
}

/// Birikim serisi bölümü — sayı, 12 aylık şerit, en uzun seri, mola hakkı.
///
/// Ton (`RETENTION_STRATEJISI.md` §5.D, §8): kırmızı yok, alev/emoji yok,
/// geri sayım yok. Seri sıfırlandığında "kaybettin" değil "yeniden
/// başladı" denir ve en uzun seri görünür kalır. Açık ay bir uyarı değil,
/// bilgidir: "ay sonuna kadar açık".
class _SeriBolumu extends StatelessWidget {
  const _SeriBolumu({required this.seri, required this.besDahil});

  final BirikimSerisi seri;
  final bool besDahil;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = context.l10n;
    final dil = context.tarihDili;
    final kaydedilen =
        seri.serit.where((a) => a.durum == SeriAyDurumu.birikim).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.streakTitle,
          style: context.t.bodySmall?.copyWith(color: c.text36),
        ),
        const SizedBox(height: SandikSpace.xs),
        Text(
          seri.yenidenBasladi
              ? l.streakRestarted
              : l.streakMonths('${seri.guncel}'),
          style: context.t.numMedium.copyWith(color: c.amberText),
        ),
        const SizedBox(height: SandikSpace.smd),
        Semantics(
          label: l.streakStripSemantics('${seri.serit.length}', '$kaydedilen'),
          excludeSemantics: true,
          child: Row(
            children: [
              for (var i = 0; i < seri.serit.length; i++) ...[
                if (i > 0) const SizedBox(width: SandikSpace.xs),
                Expanded(
                  child: Column(
                    children: [
                      _SeriNoktasi(durum: seri.serit[i].durum),
                      const SizedBox(height: SandikSpace.xs),
                      Text(
                        DateFormat('MMMMM', dil).format(seri.serit[i].ay),
                        style: context.t.labelSmall?.copyWith(color: c.text36),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: SandikSpace.sm),
        Wrap(
          spacing: SandikSpace.smd,
          runSpacing: SandikSpace.xs,
          children: [
            _SeriLejant(
                durum: SeriAyDurumu.birikim, etiket: l.streakLegendSaving),
            _SeriLejant(durum: SeriAyDurumu.mola, etiket: l.streakLegendPause),
            _SeriLejant(durum: SeriAyDurumu.ara, etiket: l.streakLegendGap),
            _SeriLejant(durum: SeriAyDurumu.acik, etiket: l.streakLegendOpen),
          ],
        ),
        const SizedBox(height: SandikSpace.smd),
        _SeriSatiri(
          etiket: l.streakLongest,
          deger: l.streakMonthsValue('${seri.enUzun}'),
        ),
        const SizedBox(height: SandikSpace.sm),
        _SeriSatiri(
          etiket: l.streakPause,
          deger: seri.kalanMola > 0 || seri.molaAcilisAyi == null
              ? l.streakPauseAvailable
              : l.streakPauseUsed(
                  DateFormat('MMMM', dil).format(seri.molaAcilisAyi!)),
        ),
        if (!seri.buAyKatkiVar && seri.guncel > 0) ...[
          const SizedBox(height: SandikSpace.smd),
          Text(
            l.streakOpenMonth,
            style: context.t.bodySmall?.copyWith(color: c.text58),
          ),
        ],
        const SizedBox(height: SandikSpace.sm),
        Text(
          besDahil
              ? '${l.streakExplain} ${l.streakBesIncluded}'
              : l.streakExplain,
          style: context.t.bodySmall?.copyWith(color: c.text36),
        ),
      ],
    );
  }
}

/// Şeritteki tek ay: dolu amber = birikim, amber halka = mola, sönük dolu =
/// ara, kesik olmayan sönük halka = açık ay ya da başlangıç öncesi boşluk.
class _SeriNoktasi extends StatelessWidget {
  const _SeriNoktasi({required this.durum, this.boyut = SandikSpace.md});

  final SeriAyDurumu durum;
  final double boyut;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (dolgu, cerceve) = switch (durum) {
      SeriAyDurumu.birikim => (c.amberFill, null),
      SeriAyDurumu.mola => (null, c.amberText),
      SeriAyDurumu.ara => (c.text20, null),
      SeriAyDurumu.acik => (null, c.text36),
      SeriAyDurumu.oncesi => (null, c.hairline),
    };
    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dolgu,
        border: cerceve == null
            ? null
            : Border.all(color: cerceve, width: SandikOlcu.cizgi),
      ),
    );
  }
}

/// [_KucukSatir] gibi, ama değer de esner: mola satırının değeri
/// ("Kullanıldı · Haziran ayında açılır") dar ekranda sayı değil cümledir
/// ve sabit genişlikli değer satırı taşırırdı.
class _SeriSatiri extends StatelessWidget {
  const _SeriSatiri({required this.etiket, required this.deger});

  final String etiket;
  final String deger;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              etiket,
              style: context.t.bodySmall?.copyWith(color: context.c.text36),
            ),
          ),
          const SizedBox(width: SandikSpace.sm),
          Flexible(
            flex: 2,
            child: Text(
              deger,
              textAlign: TextAlign.end,
              style: context.t.bodySmall?.copyWith(color: context.c.text58),
            ),
          ),
        ],
      );
}

class _SeriLejant extends StatelessWidget {
  const _SeriLejant({required this.durum, required this.etiket});

  final SeriAyDurumu durum;
  final String etiket;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SeriNoktasi(durum: durum, boyut: SandikOlcu.rozet),
          const SizedBox(width: SandikSpace.xs),
          Text(
            etiket,
            style: context.t.labelSmall?.copyWith(color: context.c.text58),
          ),
        ],
      );
}

/// Tek bir birikim çubuğu — yükseklik oranla, renk işaretle.
class _KatkiCubugu extends StatelessWidget {
  final ContributionBucket kova;
  final double oran;
  final ContributionInterval aralik;

  final BazPara baz;

  const _KatkiCubugu({
    required this.kova,
    required this.oran,
    required this.aralik,
    required this.baz,
  });

  /// Kova altındaki kısa etiket — pencereye göre değişir.
  String get _etiket => switch (aralik) {
        ContributionInterval.haftalik => '${kova.start.day}',
        ContributionInterval.aylik => _ayKisa[kova.start.month - 1],
        ContributionInterval.yillik => "'${kova.start.year % 100}",
      };

  static const _ayKisa = [
    'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', //
    'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // Katkı AMBER: `_KopruKarti`'nda mavi olan "senin paran" fikri burada
    // markanın vurgu rengiyle taşınıyor — bu kartın tamamı zaten katkıyla
    // ilgili, mavi/yeşil ayrımına gerek yok. Negatif kova kırmızı.
    final renk = kova.bos
        ? c.text20.withValues(alpha: 0.35)
        : (kova.pozitif ? c.amberFill : c.loss);

    return Semantics(
      label: '$_etiket ${baz.fmt(kova.netTRY)}'
          '${kova.kismi ? aralik.devamEden(context.l10n) : ""}',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: FractionallySizedBox(
              alignment: Alignment.bottomCenter,
              // Sıfır kova görünmez olmasın: ölçüldüğü belli olmalı.
              heightFactor: oran.clamp(0.04, 1.0),
              child: AnimatedContainer(
                duration: SandikMotion.surfaceOf(context),
                curve: SandikMotion.enter,
                decoration: BoxDecoration(
                  color: renk,
                  borderRadius: BorderRadius.circular(SandikRadius.sm),
                  // Devam eden dönem KESİKLİ kenarla ayrılır: yarım ayı
                  // tam aylarla aynı görünümde çizmek, düşen bir çubuğu
                  // "birikimin azaldı" diye okuturdu.
                  border: kova.kismi
                      ? Border.all(color: context.c.amberText, width: 1)
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: SandikSpace.xs),
          Text(
            _etiket,
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: context.t.bodySmall?.copyWith(
              color: kova.kismi ? context.c.amberText : context.c.text36,
            ),
          ),
        ],
      ),
    );
  }
}

/// Haftalık / Aylık / Yıllık anahtarı.
///
/// Kabuk ortak [SandikSegment] (tek seçici, 2026-10-08 — yol haritası
/// 2.12): eskiden 34pt'lik amber dolgulu bir kopyaydı; zemin yerinde
/// sönüp yanıyordu, öteki segmentlerde kayıyordu. Seçiliye dokunuş artık
/// yok sayılır (eskiden aynı değeri yeniden bildiriyordu — etkisizdi).
class _AralikSecici extends StatelessWidget {
  final ContributionInterval secili;
  final ValueChanged<ContributionInterval> onSec;

  const _AralikSecici({required this.secili, required this.onSec});

  @override
  Widget build(BuildContext context) {
    const degerler = ContributionInterval.values;
    return SandikSegment(
      adet: degerler.length,
      secili: degerler.indexOf(secili),
      onSec: (i) => onSec(degerler[i]),
      metinStili: context.t.labelMedium,
      oge: (context, i, _) => Text(degerler[i].labelOf(context.l10n)),
    );
  }
}

/// Portföy sağlığı — düşüş, oynaklık, yoğunlaşma.
///
/// ## Neden hiçbir yerde "riskli" yazmıyor
/// Üç metrik de OLAN BİTENİ bildirir, yorum yapmaz. "Portföyün riskli"
/// demek kullanıcının risk toleransı hakkında bir varsayım yapmaktır —
/// aynı %60 tek-varlık ağırlığı, 25 yaşındaki biri için makul, emekli için
/// değil ve bu ekran hangisi olduğunu bilmiyor. Sayı verilir, cümle
/// tanımlayıcıdır ("portföyünün %X'i tek varlıkta"), hüküm içermez.
class SaglikKarti extends StatelessWidget {
  final Drawdown? drawdown;
  final double? volatilite;
  final Concentration? yogunlasma;

  /// Metriklerin hesaplandığı pencere ("son 1 yıl").
  final String donemEtiketi;

  const SaglikKarti({
    super.key,
    required this.donemEtiketi,
    this.drawdown,
    this.volatilite,
    this.yogunlasma,
  });

  /// Tek bir metrik bile yoksa kart hiç çizilmemeli.
  bool get hasData =>
      drawdown != null || volatilite != null || yogunlasma != null;

  @override
  Widget build(BuildContext context) {
    if (!hasData) return const SizedBox.shrink();
    final c = context.c;
    final d = drawdown;
    final y = yogunlasma;

    return _BaglamKarti(
      baslik: context.l10n.portfolioHealthPeriod(donemEtiketi),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (d != null) ...[
            _SaglikSatiri(
              baslik: context.l10n.maxDrawdown,
              deger: d.isFlat ? '—' : '%${fmtNum(d.yuzde, digits: 1)}',
              aciklama: d.isFlat
                  ? context.l10n.noDrawdown
                  : context.l10n.drawdownBody(
                      fmtNum(d.yuzde, digits: 1),
                      d.toparlandi
                          ? context.l10n.recoveredInDays(d.toparlanmaGun ?? 0)
                          : context.l10n.notRecoveredYet),
              ton: d.isFlat ? c.text58 : c.loss,
            ),
          ],
          if (volatilite != null) ...[
            if (d != null) const SizedBox(height: SandikSpace.smd),
            _SaglikSatiri(
              baslik: context.l10n.volatility,
              deger: '%${fmtNum(volatilite!, digits: 1)}',
              aciklama: context.l10n.volatilityBody,
              ton: c.text58,
            ),
          ],
          if (y != null) ...[
            if (d != null || volatilite != null)
              const SizedBox(height: SandikSpace.smd),
            _SaglikSatiri(
              baslik: context.l10n.concentration,
              deger: '%${fmtNum(y.enBuyukPay, digits: 0)}',
              aciklama: context.l10n.concentrationBody(
                  fmtNum(y.enBuyukPay, digits: 0),
                  y.enBuyukEtiket,
                  y.pozisyonSayisi,
                  y.tekVarlikAgir ? ' ${context.l10n.singleAssetHeavy}' : ''),
              ton: y.tekVarlikAgir ? c.amberText : c.text58,
            ),
          ],
        ],
      ),
    );
  }
}

/// Sağlık kartının tek satırı: `başlık · büyük değer` + açıklama.
class _SaglikSatiri extends StatelessWidget {
  final String baslik;
  final String deger;
  final String aciklama;
  final Color ton;

  const _SaglikSatiri({
    required this.baslik,
    required this.deger,
    required this.aciklama,
    required this.ton,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  baslik,
                  style: context.t.labelMedium?.copyWith(
                    color: context.c.text58,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: SandikSpace.sm),
              Text(deger, style: context.t.numSmall.copyWith(color: ton)),
            ],
          ),
          const SizedBox(height: SandikSpace.xs),
          Text(
            aciklama,
            style: context.t.bodySmall?.copyWith(color: context.c.text36),
          ),
        ],
      );
}

/// Para ağırlıklı getiri (XIRR) — "zamanlaman işe yaradı mı".
///
/// Nominal getirinin YANINDA gösterilir ve ikisinin farklı sayılar olması
/// beklenen bir durumdur. Kart bunu açıkça yazmak zorunda: iki farklı yüzde
/// gören ve hangisinin "gerçek" olduğunu bilmeyen kullanıcı ikisine de
/// güvenmez.
class XirrKarti extends StatelessWidget {
  final double xirr;

  /// Karşılaştırma için saf piyasa getirisi (%). `null` ise tek sayı çizilir.
  final double? piyasaGetirisi;

  const XirrKarti({super.key, required this.xirr, this.piyasaGetirisi});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final onde = xirr >= 0;
    final ton = onde ? c.gain : c.loss;

    return _BaglamKarti(
      // 2026-10-01: başlık "Paranın getirisi (yıllık)" → "Başlangıçtan beri
      // (yıllık)". "Paranın getirisi" artık SONUÇ'taki dönem rakamının adı;
      // bu kart ilk alımdan bugüne ölçer ve çip bunu söyler — iki rakam
      // aynı adı taşısaydı kullanıcı dönem yüzdesiyle kıyaslardı.
      baslik: context.l10n.moneyReturnAnnual,
      cip: context.l10n.rangeSinceFirstBuy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                onde ? '▲' : '▼',
                style: context.t.labelLarge
                    ?.copyWith(color: ton, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: SandikSpace.sm),
              Text(fmtPct(xirr),
                  style: context.t.numMedium.copyWith(color: ton)),
            ],
          ),
          const SizedBox(height: SandikSpace.xs),
          Text(
            context.l10n.xirrBody,
            style: context.t.bodySmall?.copyWith(color: c.text58),
          ),
          if (piyasaGetirisi != null) ...[
            const SizedBox(height: SandikSpace.smd),
            Divider(color: c.hairline, height: 1),
            const SizedBox(height: SandikSpace.smd),
            _KucukSatir(
              etiket: context.l10n.periodMarketReturnLabel,
              deger: fmtPct(piyasaGetirisi!),
            ),
            const SizedBox(height: SandikSpace.sm),
            Text(
              context.l10n.xirrVsMarketBody,
              style: context.t.bodySmall?.copyWith(color: c.text36),
            ),
          ],
        ],
      ),
    );
  }
}

/// İleri seviye metrikleri — risk-ayarlı getiri, zamanlama etkisi, toparlanma.
///
/// Yalnızca Yatırımcı seviyesi = İleri'de çizilir (`seviyeGorunurlugu`).
/// Üç sayı da zaten hesaplanan girdilerden türetilir (`IleriMetrikler`);
/// kart yeni veri ÇEKMEZ. Her satırın altında bir cümlelik tanım var:
/// "risk-ayarlı" gibi terimleri ileri kullanıcı bilir ama TANIMIN hangisi
/// olduğunu (risksiz oransız Sharpe) ancak yazarsak bilir.
class IleriMetrikKarti extends StatelessWidget {
  final IleriMetrikler metrikler;

  const IleriMetrikKarti({super.key, required this.metrikler});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final m = metrikler;
    if (!m.hasData) return const SizedBox.shrink();

    final satirlar = <Widget>[];
    void satir(String etiket, String deger, String aciklama, {Color? ton}) {
      if (satirlar.isNotEmpty) {
        satirlar.add(const SizedBox(height: SandikSpace.smd));
      }
      satirlar.add(_KucukSatir(etiket: etiket, deger: deger, ton: ton));
      satirlar.add(const SizedBox(height: SandikSpace.sm));
      satirlar.add(Text(aciklama,
          style: context.t.bodySmall?.copyWith(color: c.text36)));
    }

    final risk = m.riskAyarliGetiri;
    if (risk != null) {
      satir(
        context.l10n.riskAdjustedReturn,
        fmtNum(risk),
        context.l10n.riskAdjustedBody,
        ton: context.signColor(risk),
      );
    }
    final zamanlama = m.zamanlamaEtkisi;
    if (zamanlama != null) {
      satir(
        context.l10n.timingEffect,
        '${zamanlama >= 0 ? '+' : ''}${fmtNum(zamanlama, digits: 1)} puan',
        context.l10n.timingEffectBody,
        ton: context.signColor(zamanlama),
      );
    }
    if (m.toparlanmaGun != null) {
      satir(
        context.l10n.recoveryWord,
        context.l10n.recoveryDays(m.toparlanmaGun!),
        context.l10n.recoveryBody,
      );
    } else if (m.toparlanmadi) {
      satir(
        context.l10n.recoveryWord,
        context.l10n.notYet,
        context.l10n.notRecoveredBody,
        ton: c.loss,
      );
    }

    return _BaglamKarti(
      baslik: context.l10n.advancedMetricsYear,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: satirlar,
      ),
    );
  }
}

/// Veri yetersizse — sayı UYDURULMAZ.
///
/// `RecapData.isMeaningful` ile aynı disiplin: tek bir gerçek sayı olmadan
/// özet gösterilmez. Boş bir kutlama gören kullanıcı özelliği ciddiye almaz.
class _BosDurum extends StatelessWidget {
  final SummaryPeriod period;

  const _BosDurum({required this.period});

  @override
  Widget build(BuildContext context) {
    final metin =
        context.l10n.notEnoughHistory(donemEtiketi(context.l10n, period.label));
    // Bayrak `goz_alici`: ortak boş durum `SandikBosDurum` (Ar-Ge 5 Kas
    // 22:40 #6). Metin ve alt satır stilleri bileşeninkiyle zaten aynıydı;
    // değişen yalnız baştaki saat ikonunun yerine kapalı sandık ve iç pay
    // (bileşen kendi `lg` payını taşır). Kapalıyken eski kart birebir.
    if (RemoteConfigService.instance.gozAlici) {
      return Container(
        width: double.infinity,
        decoration: context.surfaceCard(radius: SandikRadius.lg),
        child: SandikBosDurum(
            metin: metin, alt: context.l10n.notEnoughHistoryBody),
      );
    }
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
            horizontal: SandikSpace.md, vertical: SandikSpace.lg),
        decoration: context.surfaceCard(radius: SandikRadius.lg),
        child: Column(
          children: [
            Icon(Icons.timelapse_rounded, size: 28, color: context.c.text36),
            const SizedBox(height: SandikSpace.smd),
            Text(
              metin,
              textAlign: TextAlign.center,
              style: context.t.bodyMedium?.copyWith(color: context.c.text58),
            ),
            const SizedBox(height: SandikSpace.xs),
            Text(
              context.l10n.notEnoughHistoryBody,
              textAlign: TextAlign.center,
              style: context.t.bodySmall?.copyWith(color: context.c.text36),
            ),
          ],
        ),
      );
  }
}

/// Derinlik — katlanır bölüm (2026-09-21).
///
/// Başlık satırı her zaman görünür ("Daha fazlası · Yıllık getiri, sağlık,
/// karakter"; 2026-10-04'e kadar "DERİNLİK · XIRR, sağlık…"), içerik
/// dokununca açılır. [SandikAcilir] yükseklik + solma geçişi yapar; kapalı
/// durumda (kapanış bittikten sonra) çocuklar ağaçta DEĞİLDİR — kapalıyken
/// hesaplama/çizim maliyeti sıfır (CPU/GPU kaygısı). Açık/kapalı durumu oturum içi, tercih değil.
class _DerinlikBolumu extends StatefulWidget {
  const _DerinlikBolumu({
    required this.baslangictaAcik,
    required this.cocuklar,
  });

  final bool baslangictaAcik;
  final List<Widget> cocuklar;

  @override
  State<_DerinlikBolumu> createState() => _DerinlikBolumuState();
}

class _DerinlikBolumuState extends State<_DerinlikBolumu> {
  late bool _acik = widget.baslangictaAcik;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _acik,
          label: l10n.sectionDepth,
          // Performans sekmesi CupertinoPageScaffold altında. Eskiden InkWell
          // vardı ve Material atası olmadan cihazda kırmızı "No Material
          // widget found" basıyordu (2026-09-21); SandikTappable mürekkep
          // katmanı istemez, Material sarmalı bu yüzden kalktı.
          child: SandikTappable(
            onTap: () => setState(() => _acik = !_acik),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: SandikTouch.min),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SandikSectionHeader(title: l10n.sectionDepth),
                        Text(
                          l10n.sectionDepthHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.t.bodySmall
                              ?.copyWith(color: context.c.text58),
                        ),
                      ],
                    ),
                  ),
                  // Ok panelle aynı süre/eğride (animasyon denetimi
                  // 2026-10-01: ok 180 ms, panel 240 ms'deydi).
                  SandikAcilirOk(
                    acik: _acik,
                    child: Icon(Icons.expand_more_rounded,
                        color: context.c.text58),
                  ),
                ],
              ),
            ),
          ),
        ),
        SandikAcilir(
          acik: _acik,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: SandikSpace.sm),
              ...widget.cocuklar,
            ],
          ),
        ),
      ],
    );
  }
}
