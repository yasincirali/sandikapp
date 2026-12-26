import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../services/history_service.dart';
import '../theme/sandik.dart';
import '../utils/chart_axis.dart';
import '../utils/chart_line_width.dart';
import '../utils/grafik_ozeti.dart';
import '../utils/spot_lookup.dart';
import '../utils/tr_format.dart';
import '../utils/mum_turetici.dart' show Mum;
import 'fiyat_grafigi.dart' show FiyatOrtalamasi;
import 'grafik_stili.dart';
import 'zoomable_chart.dart';

/// Yüzde bazlı karşılaştırma grafiği — **Karşılaştır ve Takip ekranlarının
/// ORTAK motoru.**
///
/// ## Neden ortak
/// İki ekran aynı grafiği çiziyordu ama iki ayrı kopyayla, ve kopyalar
/// ayrışmıştı: takip grafiğinde çizgiye dokunmak seriye odaklanıyordu,
/// Karşılaştır'da beş seri çizilmesine rağmen `touchCallback` hiç yoktu;
/// takipte eksen adımı yuvarlanmışken Karşılaştır'da etiketler tekrar
/// ediyordu; ikisinde de zoom, pan ve crosshair yoktu — oysa performans
/// ekranları bunların üçünü de veriyordu. Kullanıcının "grafikler click ve
/// swipe olaylarında birebir aynı çalışmalı" bulgusunun kaynağı buydu.
///
/// Artık tek bir yüzey var: burada düzelen her şey iki ekranda birden düzelir.
///
/// ## Etkileşim sözleşmesi
/// Etkileşimin tamamı [ZoomableChart]'tan gelir — performans ekranlarıyla
/// **aynı** motor:
///   · pinch (her açıda) → zoom
///   · zoom'dayken tek parmak → pan
///   · alt eksen şeridinde yatay sürükleme → zaman ölçeğini sıkıştır/genişlet
///   · 220 ms basılı tutma → crosshair, parmakla gezdirilir
///   · çizgiye dokunma → o seriye odaklan, aynısına tekrar dokunma odağı kaldırır
///   · zoom'dayken sağ üstte "Sıfırla"
///
/// **Zoom'suzken tek parmak pan bilinçli olarak yok**: viewport zaten tüm
/// aralığı kaplar, kaydırılacak yer olmadığı için jest hiçbir şey yapmaz —
/// ama arena'da kazanıp sarmalayan listenin dikey kaydırmasını yutardı.
///
/// ## Neden yüzde
/// Dönem başı `%0` kabul edilir. Ham fiyatla çizmek anlamsız olurdu: ₺12'lik
/// bir hisse ile ₺4.800'lük altın aynı eksende görünmez. Yüzde ayrıca sahip
/// OLUNMAYAN varlığın doğasına uygun — "kazancı" tanımsızdır, tanımlı olan tek
/// şey fiyatın yüzde kaç değiştiğidir.
class PercentComparisonChart extends StatelessWidget {
  const PercentComparisonChart({
    super.key,
    required this.series,
    required this.order,
    required this.colorOf,
    required this.labelOf,
    required this.periodDays,
    this.emphasizedKey,
    this.focused,
    this.onFocusChanged,
    this.height = 210,
    this.steppedKeys = const {},
    this.katman,
    this.sifirlamaAnahtari,
  });

  /// Bir serinin araç çubuğu katmanları (Karşılaştır, yasin 2026-10-10
  /// gece: "bu 3 ekran tutarlı olmalı"). `null` → grafik BİREBİR eskisi.
  final YuzdeKatmani? katman;

  /// Bkz. [ZoomableChart.sifirlamaAnahtari]; `null` → dönem ([periodDays]):
  /// dönem değişince yakınlaştırma sıfırlanır (yasin 2026-10-11).
  final Object? sifirlamaAnahtari;

  /// BASAMAKLI çizilecek seriler. Aylık yayımlanan bir gösterge (TÜFE) iki
  /// nokta arasında doğrusal çizilirse ara günler için var olmayan bir değer
  /// ima eder; basamak "değer bir sonraki açıklamaya kadar sabit" der.
  final Set<String> steppedKeys;

  /// `anahtar → normalize edilmiş seri`.
  final Map<String, NormalizedSeries> series;

  /// Çizim SIRASI. fl_chart son barı en üste çizer; vurgulanan seri (portföy
  /// çizgisi) sona konursa diğerlerinin altında kalmaz.
  ///
  /// Sıra çağırana bırakıldı çünkü iki ekranın önceliği farklı: Takip
  /// listesinde portföy en üstte durmalı, Karşılaştır'da seçim sırası korunur.
  final List<String> order;

  /// Seri rengi. Odak solukluğu BURADA uygulanmaz — widget kendisi ekler.
  final Color Function(String key) colorOf;

  /// Tooltip ve crosshair'de görünen ad.
  final String Function(String key) labelOf;

  /// Seçili dönemin gün sayısı — X ekseninin penceresini ve adımını belirler.
  ///
  /// **Veriden ÇIKARILAMAZ.** GÜNLÜK ekseni 4 saatlik adımla etiketlenir ve
  /// son noktanın %18 ötesinde biter (bkz. [gunIciEksenSonuDk]); serinin
  /// kapladığı aralığa bakarak "bu bir gün mü" diye tahmin etmek belirsiz
  /// (bir günlük seri ile 1H'nin ilk günü aynı görünür). Dönemi bilen taraf
  /// çağırandır.
  final int periodDays;

  /// Kalın çizilecek seri (portföy kıyas çizgisi). Kıyas noktası olduğu
  /// çizgi kalınlığından da okunmalı, yalnızca renkten değil.
  final String? emphasizedKey;

  /// Odaklanılan seri. Odak bir FİLTRE DEĞİL: diğerleri ekrandan kalkmaz,
  /// soluklaşır — kıyas ancak diğerleri görünürken anlamlıdır.
  final String? focused;

  /// Çizgiye dokunulduğunda çağrılır. `null` verilirse dokunma odak
  /// değiştirmez (yalnızca tooltip çalışır).
  final ValueChanged<String?>? onFocusChanged;

  final double height;

  /// Alt eksen etiket şeridinin yüksekliği. [ZoomableChart] yalnızca bu
  /// şeritte zaman ölçeği sürüklemesini yakalar, üstü pinch'e serbest kalır.
  static const _bottomAxisHeight = 26.0;

  static const _bosDurumYuksekligi = 200.0;

  @override
  Widget build(BuildContext context) {
    final p = context.c;

    final ciz = _hazirla();
    if (ciz == null) return _bosDurum(context);

    // Not: burada bir zamanlar `LayoutBuilder` vardı — piksel bazlı seyreltme
    // gerçek çizim genişliğini bilmek zorundaydı. Seyreltme kalkınca kısıtı
    // okumaya gerek kalmadı; [ZoomableChart] zaten kendi `LayoutBuilder`ını
    // kuruyor.
    return ZoomableChart(
      semanticLabel: context.l10n
          .chartComparisonSemantics(ciz.cizilenler.length, periodDays),
      // Seri başına görünen aralık değişimi. Y "dönem başı 0" yüzdesi;
      // pencere içi oran `100 + y` üzerinden (tutar yok: hepsi yüzde).
      semanticValueBuilder: (a, b) => karsilastirmaOzeti(
        context.l10n,
        [
          for (var i = 0; i < ciz.cizilenler.length; i++)
            (labelOf(ciz.cizilenler[i]), ciz.bars[i].spots),
        ],
        a,
        b,
      ),
      height: height,
      fullMinX: ciz.minX,
      fullMaxX: ciz.maxX,
      sifirlamaAnahtari: sifirlamaAnahtari ?? periodDays,
      bottomAxisHeight: _bottomAxisHeight,
      // Sol Y ekseni rezervi — crosshair'in etiket bandına girmemesi için
      // `leftTitles.reservedSize` ile AYNI olmak zorunda.
      plotPaddingLeft: _yEkseniGenisligi,
      crosshairSnapX: (x) {
        // En yoğun seriye snap: dikey çizgi gerçek bir veri noktasına otursun,
        // aradaki boşluğa değil.
        final spots = ciz.snapSpots;
        if (spots.isEmpty) return x;
        // **Clamp EKSENE, snap serisine DEĞİL.** Snap serisi ekseni tam
        // kaplamayabilir (BIST hissesi yalnızca seans saatlerini kapsar,
        // eksen ise geceyi de içerir). Seriye clamp'lemek ekseninin bir
        // bölümünü ÖLÜ BÖLGEYE çeviriyordu: kullanıcı sola dokunduğunda
        // crosshair 14 saat sağa zıplıyor ve grafiğin %64'ünde hiç
        // gezdirilemiyordu — "tüm grafiğin üzerinde gezdiremiyorum" bulgusu.
        final clamped = x.clamp(ciz.minX, ciz.maxX);
        // `_degerAt` ve `crosshairLabelBuilder` ile AYNI arama — üçü ayrışırsa
        // dikey çizgi bir noktayı, etiket başka bir noktayı gösterir.
        final i = coveringSpotIndex(spots, clamped);
        // Eksenin başı snap serisinden önceyse ham konumu koru: zıplatmak
        // yerine çizgi parmağın altında kalsın.
        return i < 0 ? clamped : spots[i].x;
      },
      crosshairLabelBuilder: (x) {
        final spots = ciz.snapSpots;
        if (spots.isEmpty) return null;
        // Değer ile TARİH aynı noktadan okunur. Eskiden yüzde en yakın
        // noktadan, tarih ise ham `x`'ten geliyordu; snap sonrası ikisi
        // birbirini tutuyordu ama snap noktası ile ham `x` arasındaki fark
        // kadar tarih kayabiliyordu. Tek kaynak = tutarlılık garantisi.
        final i = coveringSpotIndex(spots, x);
        // Snap serisi henüz başlamamışsa yüzde göstermek uydurma olurdu;
        // tarih yine de gösterilir — kullanıcı nereye baktığını bilmeli.
        if (i < 0) {
          final t = DateTime.fromMillisecondsSinceEpoch(x.round());
          final span = ciz.maxX - ciz.minX;
          final b = span < const Duration(days: 2).inMilliseconds
              ? DateFormat('d MMM HH:mm', 'tr_TR')
              : DateFormat('d MMM yyyy', 'tr_TR');
          return ('—', b.format(t));
        }
        final s = spots[i];
        final tarih = DateTime.fromMillisecondsSinceEpoch(s.x.round());
        // Gün içi seride tarih tek başına yetmez — saat de gösterilmeli,
        // yoksa "4 Eyl 2026" etiketi 288 noktanın hepsi için aynı görünür.
        // Uzun pencerede de saatlik nokta SAAT taşır (2026-09-24,
        // `fmtTarihSaat`); günlük nokta 00:00'dır, yalnızca tarih yazılır.
        final span = ciz.maxX - ciz.minX;
        return (
          fmtPctIsaretli(s.y, digits: 1),
          span < const Duration(days: 2).inMilliseconds
              ? DateFormat('d MMM HH:mm', 'tr_TR').format(tarih)
              : fmtTarihSaat(tarih),
        );
      },
      // Crosshair açıkken her serinin o andaki değeri listelenir — kıyasın
      // asıl sorusu "şu tarihte kim neredeydi".
      crosshairDetailsBuilder: (x) => [
        for (var i = 0; i < ciz.cizilenler.length; i++)
          if (_degerAt(ciz.bars[i].spots, x) case final y?)
            (
              '${labelOf(ciz.cizilenler[i])}  '
                  '${fmtPctIsaretli(y, digits: 1)}',
              colorOf(ciz.cizilenler[i])
            ),
      ],
      builder: (minX, maxX) => _data(
          p, ciz, minX, maxX, MediaQuery.textScalerOf(context),
          katmanCubuklari: _katmanCubuklari(context, ciz, minX, maxX)),
    );
  }

  /// `leftTitles.reservedSize` ile aynı — ikisi ayrışırsa crosshair etiket
  /// bandının içine girer.
  static const _yEkseniGenisligi = 42.0;

  /// Viewport'a düşen noktalar — **seyreltilmeden**.
  ///
  /// ## Neden seyreltme YOK
  /// Burada bir zamanlar piksel bazlı bir seyreltme vardı (3px kuralı, gün
  /// içinde 7px) ve GÜNLÜK seriyi 288 noktadan ~42'ye indiriyordu. Performans
  /// ekranı ise aynı günü aynı genişlikte **288 noktanın tamamıyla** çiziyor:
  /// çizgi orada hiç seyreltilmez, sıklığı yalnızca [ResolutionTier] belirler.
  /// Aynı portföyün aynı günü iki ekranda iki farklı çözünürlükte
  /// görünüyordu — kullanıcı bulgusu: "zaman aralığı seçildiğinde data
  /// çizilirken sıklık değeri de performans ekranındaki charttaki gibi
  /// birebir olmalı."
  ///
  /// Sıklık artık TEK yerden gelir: `ResolutionTierMeta.pickForSpan` (gün içi
  /// 5 dk · 1H saatlik · 1A/6A günlük · 1Y haftalık). Grafik katmanı o kararı
  /// ikinci kez ezmez; ezmesi, iki ekranın ayrışmasının tek sebebiydi.
  ///
  /// Okunurluk artık ÇİZGİ KALINLIĞIYLA sağlanır ([donemCizgiKalinligi]):
  /// yoğun dönemlerde çizgi incelir, seyrek dönemlerde kalınlaşır — performans
  /// ekranının kuralının aynısı.
  ///
  /// Kırpma kalıyor: viewport dışındaki noktaları fl_chart'a vermek zoom'da
  /// gereksiz iş demek. Kenarların bir DIŞINDAKİ nokta korunur, aksi halde
  /// çizgi grafiğin kenarına ulaşmadan biter.
  static List<FlSpot> _gorunurSpots(
      List<FlSpot> tam, double minX, double maxX) {
    if (tam.length < 2) return tam;

    var bas = 0;
    while (bas + 1 < tam.length && tam[bas + 1].x < minX) {
      bas++;
    }
    var son = tam.length - 1;
    while (son > bas && tam[son - 1].x > maxX) {
      son--;
    }

    return tam.sublist(bas, son + 1);
  }

  Widget _bosDurum(BuildContext context) => SizedBox(
        height: _bosDurumYuksekligi,
        child: Center(
          child: Text(
            'Grafik için yeterli fiyat geçmişi yok.',
            style: context.t.bodySmall?.copyWith(color: context.c.text36),
          ),
        ),
      );

  /// Serinin [x] anındaki yüzdesi — [x]'i KAPSAYAN noktadan.
  ///
  /// **"En yakın" DEĞİL "kapsayan".** Seriler farklı yoğunlukta olabiliyor:
  /// USDTRY=X GÜNLÜK'te 5 dakikada bir tikler, bir TEFAS fonu günde bir fiyat
  /// açıklar. Crosshair en uzun seriye snap ettiği için, seyrek serilerde
  /// "en yakın" nokta İLERİDE olabiliyordu — kullanıcı 06:00'a basarken
  /// 12:00'nin değeri gösteriliyor, üstelik üstteki tarih göstergesi 06:00
  /// yazıyordu (ölçüldü: en kötü sapma 11 sa 55 dk).
  ///
  /// Kapsayan nokta (`spot.x <= x` olan son nokta) bu tutarsızlığı kaldırır:
  /// gösterilen değer her zaman o ana kadar BİLİNEN son değerdir — fiyat
  /// grafiklerinin standart okuması. İşlem noktalarında da aynı gerekçeyle
  /// `coveringSpotIndex` kullanılıyor.
  ///
  /// [x] serinin ilk noktasından önceyse `null` — o seri henüz başlamamıştır
  /// ve uydurma bir değer göstermek yanlış olurdu.
  double? _degerAt(List<FlSpot> spots, double x) {
    if (spots.isEmpty) return null;
    final i = coveringSpotIndex(spots, x);
    return i < 0 ? null : spots[i].y;
  }

  /// Bar'ları ve eksen sınırlarını tek geçişte hazırlar.
  ///
  /// `null` dönerse çizilecek seri yok (her seri iki noktadan kısa).
  _CizimVerisi? _hazirla() {
    var minX = double.infinity;
    var maxX = double.negativeInfinity;
    var minY = double.infinity;
    var maxY = double.negativeInfinity;

    final bars = <LineChartBarData>[];
    // `bars` ile AYNI SIRADA. Tooltip ve odak, barIndex'i buradan çözer.
    //
    // Bu liste ayrı tutuluyor çünkü Karşılaştır ekranında hata tam da burada
    // çıkmıştı: bar'lar yalnızca YÜKLENMİŞ serilerden kuruluyor, tooltip ise
    // barIndex'i seçim listesinde arıyordu. Bir sembol yüklenmemişse tooltip
    // yanlış ticker ve yanlış renk gösteriyordu.
    final cizilenler = <String>[];
    var snapSpots = const <FlSpot>[];

    for (final key in order) {
      final norm = series[key];
      if (norm == null) continue;

      final keys = norm.points.keys.toList()..sort();
      final spots = [
        for (final k in keys) FlSpot(k.toDouble(), norm.points[k]!),
      ];
      // Tek noktalı seri ÇİZİLMEZ; sınırları da genişletmemeli. Aksi halde
      // çizilmeyen bir veri, çizilenlerin eksenini kaydırırdı.
      if (spots.length < 2) continue;

      for (final s in spots) {
        if (s.x < minX) minX = s.x;
        if (s.x > maxX) maxX = s.x;
        if (s.y < minY) minY = s.y;
        if (s.y > maxY) maxY = s.y;
      }

      final vurgulu = key == emphasizedKey;
      final temelRenk = colorOf(key);
      final odakVar = focused != null;
      final buOdakta = focused == key;

      // Mum açıkken o serinin çizgisi mumların YERİNE geçer (varlık detayı
      // gibi); çubuk yine listede kalır ki crosshair değeri okunsun.
      final mumlu = katman != null &&
          katman!.anahtar == key &&
          katman!.mumlar.isNotEmpty;
      bars.add(LineChartBarData(
        spots: spots,
        color: mumlu
            ? temelRenk.withValues(alpha: 0)
            : odakVar && !buOdakta
                ? temelRenk.withValues(alpha: 0.18)
                : temelRenk,
        // **Kalınlık DÖNEME bağlı** — performans ekranıyla birebir aynı
        // merdiven ([donemCizgiKalinligi]). Eskiden sabitti (1,8 / vurgulu 3)
        // ve gün içi 288 noktalık seride komşu noktaların arasını doldurup
        // zikzağı yutuyordu; 1Y'nin 52 noktalık serisinde ise aynı kalınlık
        // gereksiz cılız kalıyordu.
        //
        // Vurgu (kıyas çizgisi) ve odak bu tabanın ÜSTÜNE eklenir, yani
        // hiyerarşi her dönemde korunur.
        barWidth: kiyasCizgiKalinligi(
          periodDays: periodDays,
          vurgulu: vurgulu,
          odakta: buOdakta,
        ),
        // Tüm çizgi grafiklerde AYNI: eğri interpolasyon veride olmayan
        // tepe ve dip uydurur, fiyat grafiğinde bu yanıltıcıdır.
        isCurved: false,
        isStepLineChart: steppedKeys.contains(key),
        dotData: const FlDotData(show: false),
      ));
      cizilenler.add(key);
      // Crosshair en uzun seriye snap eder — en ince adımı o verir.
      if (spots.length > snapSpots.length) snapSpots = spots;
    }

    if (bars.isEmpty) return null;

    // Mum fitilleri banda girer (fiyattır). Ortalamalar yalnız taşarsa
    // (aşağıda) — varlık detayı ve varlık sayfasıyla aynı kural.
    final k = katman;
    if (k != null && cizilenler.contains(k.anahtar)) {
      void kat(double y) {
        if (!y.isFinite) return;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
      for (final m in k.mumlar) {
        kat(m.enYuksek);
        kat(m.enDusuk);
      }
    }

    // Y ekseninde nefes payı; düz çizgide (minY == maxY) sıfıra bölme olmasın.
    var span = (maxY - minY).abs() < 1e-9 ? 1.0 : (maxY - minY);
    var pad = span * 0.12;

    // Ortalamalar bandı yalnız DIŞINA taşarlarsa genişletir (yasin
    // 2026-10-11, kural `gostergeyiKapsayanBant`): payın içinde kalan
    // gösterge ekseni kıpırdatmaz, taşan gösterge görünür olur.
    if (k != null && cizilenler.contains(k.anahtar)) {
      var gMin = double.infinity, gMax = double.negativeInfinity;
      for (final o in k.ortalamalar) {
        for (final s in o.spots) {
          if (!s.y.isFinite) continue;
          if (s.y < gMin) gMin = s.y;
          if (s.y > gMax) gMax = s.y;
        }
      }
      if (gMin.isFinite && (gMin < minY - pad || gMax > maxY + pad)) {
        minY = math.min(minY, gMin);
        maxY = math.max(maxY, gMax);
        span = (maxY - minY).abs() < 1e-9 ? 1.0 : (maxY - minY);
        pad = span * 0.12;
      }
    }

    return _CizimVerisi(
      bars: bars,
      cizilenler: cizilenler,
      snapSpots: snapSpots,
      // **Eksen veriden DEĞİL dönemden türetilir.** Veri aralığına oturtmak
      // GÜNLÜK sekmesinde ekseni gün ilerledikçe büyüyen bir pencereye
      // çeviriyordu (sabah 09:00'da 9 saat, akşam 18:00'de 18 saat) ve
      // performans ekranının sabit 00:00 → 24:00 ölçeğiyle ayrışıyordu.
      eksenX: zamanEkseni(
        ilkMs: minX,
        sonMs: maxX,
        periodDays: periodDays,
      ),
      eksen: yuzdeEkseni(minY - pad, maxY + pad),
    );
  }

  /// [katman]ın çubukları: ortalamalar (MA20 kesikli, EMA çip renginde)
  /// ve mumlar. Seri çizilmiyorsa (yüklenmedi) hiçbiri.
  List<LineChartBarData> _katmanCubuklari(
      BuildContext context, _CizimVerisi ciz, double minX, double maxX) {
    final k = katman;
    if (k == null || !ciz.cizilenler.contains(k.anahtar)) return const [];
    return [
      for (final o in k.ortalamalar)
        if (o.spots.length >= 2)
          LineChartBarData(
            spots: _gorunurSpots(o.spots, minX, maxX),
            isCurved: false,
            color: o.cizgiRengi,
            barWidth: o.kesikli ? 1.4 : 1.6,
            isStrokeCapRound: true,
            dashArray: o.kesikli ? const [3, 3] : null,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
      if (k.mumlar.isNotEmpty)
        ...GrafikStili.mumCubuklariToplu(
          context,
          k.mumlar,
          genislik:
              (MediaQuery.sizeOf(context).width - 60 - 40).clamp(120.0, 2000.0),
          gorunurAralik: maxX > minX ? maxX - minX : null,
        ),
    ];
  }

  LineChartData _data(SandikPalette p, _CizimVerisi ciz, double minX,
      double maxX, TextScaler olcek,
      {List<LineChartBarData> katmanCubuklari = const []}) {
    final eksen = ciz.eksen;
    final span = maxX - minX;
    final spanGun = span / const Duration(days: 1).inMilliseconds;
    // Etiketler ekran genişliğine göre seyrelir (`xEtiketiAtlanir`).
    final xStil = TextStyle(fontSize: 11, color: p.text36);
    final etiketPx = GrafikStili.xEtiketAraligi(
      zamanEtiketiOrnegi(spanGun: spanGun, gunIci: ciz.eksenX.gunIci),
      stil: xStil,
      olcek: olcek,
    );

    return LineChartData(
      minX: minX,
      maxX: maxX,
      minY: eksen.min,
      maxY: eksen.max,
      // **Çizim kendi kutusunun dışına taşmaz.** `LineChart` bir
      // ImplicitlyAnimatedWidget: pan/pinch sırasında eski ve yeni
      // `LineChartData` arasında lerp'liyor ve ara karelerde noktalar anlık
      // olarak minY/maxY'nin dışına düşebiliyor. Clip yokken o karelerde
      // çizgiler Y ekseni etiketlerinin ve ızgaranın üstüne basıyordu
      // (kullanıcı ekran görüntüsü: yeşil çizgi "+10,0%" etiketini kesiyor).
      //
      // Stack'in `Clip.hardEdge`'i yalnızca KARTIN dışına taşmayı engelliyor;
      // çizim alanının kendi sınırını fl_chart'a bu bayrak söyler. Performans
      // ekranlarının ikisi de aynı bayrağı taşıyor — grafikler burada da
      // birebir aynı davranır.
      clipData: const FlClipData.all(),
      // Bar'lar TAM çözünürlükte tutulur (crosshair gerçek veriye snap etsin),
      // çizime giderken yalnızca viewport'a kırpılır — seyreltme YOK
      // (bkz. [_gorunurSpots]).
      lineBarsData: [
        for (final b in ciz.bars)
          b.copyWith(spots: _gorunurSpots(b.spots, minX, maxX)),
        ...katmanCubuklari,
      ],
      // Sıfır çizgisi = dönem başı. Olmadan yüzdelerin neye göre okunacağı
      // belirsiz kalır.
      extraLinesData: ExtraLinesData(
        horizontalLines: [
          HorizontalLine(
            y: 0,
            color: p.text36.withValues(alpha: 0.4),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ],
      ),
      // Tick'lerin nereye oturacağını belirler. fl_chart varsayılan olarak
      // 0'ı (1970-01-01 UTC) taban alıp adımın katlarını işaretler; epoch
      // milisaniye uzayında bu, UTC+3'te "03:00 · 07:00 · 11:00" gibi kayık
      // etiketler demekti. Taban gün başına alınınca tick'ler performans
      // ekranındaki gibi 00:00 · 04:00 · 08:00'a oturur.
      baselineX: ciz.eksenX.baseline,
      gridData: FlGridData(
        show: true,
        // Gün içi seride dikey ızgara VAR — performans ekranının GÜNLÜK
        // sekmesiyle aynı: saat dilimleri okunur bir referans verir. Uzun
        // dönemlerde çizgiler veriyi bastırdığı için kapalı kalır.
        drawVerticalLine: ciz.eksenX.gunIci,
        verticalInterval: ciz.eksenX.interval,
        getDrawingVerticalLine: (_) =>
            FlLine(color: p.hairline, strokeWidth: 1),
        // Izgara çizgileri etiketlerle AYNI adımda olmalı; ayrışırsa çizgiler
        // etiketsiz, etiketler çizgisiz kalır.
        horizontalInterval: eksen.interval,
        getDrawingHorizontalLine: (_) =>
            FlLine(color: p.hairline, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _bottomAxisHeight,
            // **Adım ham `span / 4` DEĞİL.** Ham bölme, eksenin başladığı
            // rastgele ana kilitleniyordu: GÜNLÜK sekmesinde etiketler
            // "14:30 · 20:30 · 02:30 · 08:30" okunuyordu. Performans ekranı
            // aynı günü 4 saatlik yuvarlak adımlarla çiziyor; kural artık
            // ortak (`zamanEkseni`).
            interval: ciz.eksenX.interval,
            getTitlesWidget: (value, meta) {
              // Kenar payı performans ekranıyla aynı (%6). Salt
              // `value <= meta.min` kontrolü zoom'da yetmiyordu: adım artık
              // sınırlara denk gelmediği için kenara bir tık uzak bir tick
              // etiketi çizim alanının dışına taşıyordu.
              if (eksenKenarinda(value, meta.min, meta.max) ||
                  xEtiketiAtlanir(value,
                      aralik: meta.max - meta.min,
                      tickAraligi: meta.appliedInterval,
                      eksenPx: meta.parentAxisSize,
                      etiketPx: etiketPx,
                      taban: ciz.eksenX.baseline)) {
                return const SizedBox.shrink();
              }
              final t = DateTime.fromMillisecondsSinceEpoch(value.round());
              return GrafikStili.xEtiketi(
                zamanEtiketi(t, spanGun: spanGun, gunIci: ciz.eksenX.gunIci),
                dolgu: const EdgeInsets.only(top: SandikSpace.sm),
                stil: xStil,
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _yEkseniGenisligi,
            // Adım AÇIKÇA verilir — verilmezse fl_chart kendi seçer ve dar
            // bantlarda etiketler tekrar eder ("+0%, +0%, +1%").
            interval: eksen.interval,
            getTitlesWidget: (value, meta) {
              // Kenar etiketleri kırpılır ve komşusuyla üst üste biner.
              if (value <= meta.min || value >= meta.max) {
                return const SizedBox.shrink();
              }
              // Kayan nokta hatası: 15.000000000000002 gibi değerler ondalık
              // gösterimde "15,0" yerine gürültü üretir.
              final v = (value / eksen.interval).round() * eksen.interval;
              // Türkçe yönlü yüzde: "−%10 · %0 · +%10" (eskiden "-10% |
              // +0% | +10%": İngilizce sıra, tire eksi ve yönsüz sıfıra
              // "+" — 2026-09-29 emülatör testi #5).
              return GrafikStili.yEtiketi(
                fmtPctIsaretli(v, digits: eksen.ondalik),
                dolgu: EdgeInsets.zero,
                stil: TextStyle(fontSize: 11, color: p.text58),
              );
            },
          ),
        ),
      ),
      lineTouchData: LineTouchData(
        // Çizgiye dokunmak o seriye ODAKLANIR; aynısına tekrar dokunmak odağı
        // kaldırır. `portfolio_screen`'deki donut `touchCallback` deseninin
        // aynısı — kullanıcı her grafikte aynı davranışı görsün.
        touchCallback: (event, response) {
          if (onFocusChanged == null) return;
          // Yalnızca TAP: sürükleme tooltip gezdirmek içindir, her hareket
          // odağı değiştirseydi grafik okunamaz hale gelirdi.
          if (event is! FlTapUpEvent) return;
          final spots = response?.lineBarSpots;
          if (spots == null || spots.isEmpty) {
            // Boşluğa dokunma odağı temizler — çıkış yolu her zaman açık.
            onFocusChanged!(null);
            return;
          }
          final i = spots.first.barIndex;
          if (i < 0 || i >= ciz.cizilenler.length) return;
          onFocusChanged!(
              yeniOdak(mevcut: focused, dokunulan: ciz.cizilenler[i]));
        },
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => p.surface2,
          getTooltipItems: (spots) => spots.map((s) {
            // barIndex her zaman ÇİZİLEN seriler üzerinde çözülür — seçim
            // listesi üzerinde değil. Yüklenememiş bir sembol varken bu ikisi
            // ayrışıyor ve tooltip yanlış varlığı gösteriyordu.
            final key = s.barIndex < ciz.cizilenler.length
                ? ciz.cizilenler[s.barIndex]
                : null;
            return LineTooltipItem(
              '${key == null ? '' : labelOf(key)}  '
              '${fmtPctIsaretli(s.y, digits: 1)}',
              TextStyle(
                // Seri rengi metin olarak tooltip zemininde okunur tona
                // kaydırılır (açık temada amber beyaz üstünde 2:1 idi).
                color: key == null
                    ? p.text90
                    : colorOf(key).okunurUstunde(p.surface2),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// Tek geçişte hesaplanan çizim girdileri.
class _CizimVerisi {
  const _CizimVerisi({
    required this.bars,
    required this.cizilenler,
    required this.snapSpots,
    required this.eksenX,
    required this.eksen,
  });

  final List<LineChartBarData> bars;

  /// `bars` ile aynı sıradaki seri anahtarları.
  final List<String> cizilenler;

  /// Crosshair'in snap edeceği referans seri.
  final List<FlSpot> snapSpots;

  /// Zaman ekseni — pencere, adım ve tick hizası. Veri aralığından DEĞİL,
  /// dönemden türetilir (bkz. [zamanEkseni]).
  final ({
    double min,
    double max,
    double interval,
    double baseline,
    bool gunIci
  }) eksenX;

  double get minX => eksenX.min;
  double get maxX => eksenX.max;

  final ({double min, double max, double interval, int ondalik}) eksen;
}

/// [PercentComparisonChart]'ta TEK serinin katmanları — yüzde uzayında
/// (X epoch ms, Y dönem başına göre %). Karşılaştır'da katmanlar odaktaki
/// seriye (odak yoksa ilk varlığa) uygulanır: birden çok serinin mumu ve
/// ortalaması aynı eksende okunmaz.
class YuzdeKatmani {
  const YuzdeKatmani({
    required this.anahtar,
    this.ortalamalar = const [],
    this.mumlar = const [],
  });
  final String anahtar;
  final List<FiyatOrtalamasi> ortalamalar;
  final List<Mum> mumlar;
}
