/// Koşul alarmı motoru (0189) — "THY'de RSI 30'un altına inerse" ve "kendi
/// Pine göstergemin koşulu oluşursa haber ver".
///
/// ## Neden (yasin, 2026-11-30)
/// *"Her varlık için göstergeler (kendi pine kodu dahil) ile kendine
/// bildirim attırabilmeli."* 0170'in gösterge alarmı yalnız fiyatın altı
/// sabit seviyeyi (EMA/MA/Bollinger) kesmesini izliyordu; osilatör eşiği
/// ve kullanıcının kendi göstergesi bildirim üretemiyordu.
///
/// ## Tek motor, iki yer
/// Bu dosya ve `gosterge_betigi/` SAF Dart'tır (`dart:math` dışında içe
/// aktarma yok). `tool/kosul_motoru/main.dart` aynı kodu `dart compile js`
/// ile `supabase/functions/_shared/kosul_motoru.js`'e çevirir; sunucudaki
/// alarm turu ile uygulamadaki önizleme AYNI hesabı yapar. İki ayrı
/// yorumlayıcı (Dart + TypeScript) yazılsaydı ekran "RSI 29" derken
/// bildirim gelmeyebilirdi. Paket bayatsa `kosul_motoru_paketi_test` kırılır.
///
/// ## Yerleşik göstergeler de Pine
/// RSI, MACD, Stochastic, Williams %R, CCI ve EMA kesişimi birer kısa Pine
/// şablonudur ([yerlesikKod]). Tek yorumlayıcı, tek doğruluk kaynağı;
/// formüller TradingView'in `ta.*` tanımları.
///
/// ## Yalnız kapanış
/// Sunucu günlük KAPANIŞ serisi tutar (0170 `gosterge_seri_onbellegi`);
/// yüksek/düşük yok. Şablonlar bu yüzden kapanışla yazılır (Stochastic ve
/// %R en yüksek/en düşük KAPANIŞI kullanır). Pine betiği `high`/`low`
/// isterse o değerler `na` gelir ve önizleme bunu söyler (uydurma yok).
///
/// ## Kural: taraf değişimi
/// Her ölçüm bir (değer, seviye) çiftidir. Değer seviyenin üstündeyse
/// taraf "üst", altındaysa "alt". Alarm tarafın değişmesiyle çalar (0170
/// `seviye_alarmi.ts` ile aynı kural, aynı kod yolu). `alertcondition` 1/0
/// serisi 0,5 eşiğine karşı ölçülür: koşulun doğru OLDUĞU an çalar.
library;

import 'gosterge_betigi/betik.dart';

/// Yerleşik koşul göstergeleri. Kod sunucu CHECK'iyle aynı (0189).
abstract final class YerlesikKosul {
  static const rsi = 'rsi';
  static const macd = 'macd';
  static const stochastic = 'stochastic';
  static const williamsR = 'williams_r';
  static const cci = 'cci';
  static const emaKesisim = 'ema_kesisim';

  static const hepsi = [rsi, macd, stochastic, williamsR, cci, emaKesisim];

  /// Ücretsiz planda kurulabilen (sinyal panelinin ücretsiz üçlüsüyle aynı
  /// aile; Bollinger'in fiyat alarmı 0170'te). Sunucu da aynı kümeyi ister.
  static const ucretsiz = {rsi, macd};

  /// Şablonun varsayılan parametreleri.
  static Map<String, int> varsayilan(String g) => switch (g) {
        rsi => const {'periyot': 14},
        macd => const {'hizli': 12, 'yavas': 26, 'sinyal': 9},
        stochastic => const {'periyot': 14},
        williamsR => const {'periyot': 14},
        cci => const {'periyot': 20},
        emaKesisim => const {'kisa': 20, 'uzun': 50},
        _ => const {},
      };

  /// Şablonun ana çizgisi ve karşılaştırıldığı şey.
  static ({String cizgi, String karsi, String? karsiCizgi, double? esik})
      varsayilanKosul(String g) => switch (g) {
            rsi => (cizgi: 'RSI', karsi: 'esik', karsiCizgi: null, esik: 30),
            macd => (
                cizgi: 'MACD',
                karsi: 'cizgi',
                karsiCizgi: 'Sinyal',
                esik: null
              ),
            stochastic => (
                cizgi: '%K',
                karsi: 'esik',
                karsiCizgi: null,
                esik: 20
              ),
            williamsR => (
                cizgi: '%R',
                karsi: 'esik',
                karsiCizgi: null,
                esik: -80
              ),
            cci => (cizgi: 'CCI', karsi: 'esik', karsiCizgi: null, esik: -100),
            _ => (
                cizgi: 'Kısa EMA',
                karsi: 'cizgi',
                karsiCizgi: 'Uzun EMA',
                esik: null
              ),
          };
}

int _p(Map<String, num> p, String g, String ad) {
  final v = p[ad] ?? YerlesikKosul.varsayilan(g)[ad] ?? 14;
  // Sunucu ve sayfa aynı aralığı ister; bozuk satır betiği patlatmasın.
  return v.round().clamp(1, 500);
}

/// Yerleşik göstergenin Pine şablonu. Bilinmeyen kod → null.
String? yerlesikKod(String gosterge, Map<String, num> parametreler) {
  final g = gosterge;
  int p(String ad) => _p(parametreler, g, ad);
  const bas = '//@version=5\nindicator("k")\n';
  return switch (g) {
    YerlesikKosul.rsi => '${bas}plot(ta.rsi(close, ${p('periyot')}), "RSI")',
    YerlesikKosul.macd => '$bas[m, s, h] = ta.macd(close, ${p('hizli')}, '
        '${p('yavas')}, ${p('sinyal')})\nplot(m, "MACD")\nplot(s, "Sinyal")',
    YerlesikKosul.stochastic =>
      '${bas}plot(ta.stoch(close, close, close, ${p('periyot')}), "%K")',
    YerlesikKosul.williamsR => '${bas}hh = ta.highest(close, ${p('periyot')})\n'
        'll = ta.lowest(close, ${p('periyot')})\n'
        'plot(hh == ll ? na : -100 * (hh - close) / (hh - ll), "%R")',
    YerlesikKosul.cci => '${bas}plot(ta.cci(close, ${p('periyot')}), "CCI")',
    YerlesikKosul.emaKesisim => '${bas}plot(ta.ema(close, ${p('kisa')}), '
        '"Kısa EMA")\nplot(ta.ema(close, ${p('uzun')}), "Uzun EMA")',
    _ => null,
  };
}

/// `alertcondition` koşulunun [KosulTanimi.cizgi] öneki.
const kAlarmKosuluOneki = 'alertcondition:';

/// Bir koşul alarmının hesap tanımı — sunucu satırının (0189) hesaba giren
/// alanları. JSON biçimi sunucuyla ortaktır (`kosul_motoru.js` girdisi).
class KosulTanimi {
  const KosulTanimi({
    this.gosterge,
    this.parametreler = const {},
    this.kod,
    required this.cizgi,
    required this.karsi,
    this.karsiCizgi,
    this.esik,
  });

  /// Yerleşik kod ([YerlesikKosul]); Pine alarmında null.
  final String? gosterge;
  final Map<String, num> parametreler;

  /// Kullanıcının Pine kodu; yerleşikte null.
  final String? kod;

  /// İzlenen çizgi (plot adı) ya da `alertcondition:<başlık>`.
  final String cizgi;

  /// 'esik' (sabit sayı), 'fiyat' (kapanış) ya da 'cizgi' (başka plot).
  final String karsi;
  final String? karsiCizgi;
  final double? esik;

  bool get alarmKosulu => cizgi.startsWith(kAlarmKosuluOneki);

  String? get calisacakKod =>
      kod ?? (gosterge == null ? null : yerlesikKod(gosterge!, parametreler));

  Map<String, Object?> toJson() => {
        'gosterge': gosterge,
        'parametreler': parametreler,
        'kod': kod,
        'cizgi': cizgi,
        'karsi': karsi,
        'karsi_cizgi': karsiCizgi,
        'esik': esik,
      };

  factory KosulTanimi.fromJson(Map<String, Object?> j) => KosulTanimi(
        gosterge: j['gosterge'] as String?,
        parametreler: {
          for (final e
              in ((j['parametreler'] as Map?) ?? const {}).entries)
            if (e.value is num) e.key.toString(): e.value as num,
        },
        kod: j['kod'] as String?,
        cizgi: (j['cizgi'] as String?) ?? '',
        karsi: (j['karsi'] as String?) ?? 'esik',
        karsiCizgi: j['karsi_cizgi'] as String?,
        esik: (j['esik'] as num?)?.toDouble(),
      );
}

/// Çubuk çubuk (değer, seviye). Uzunluklar kapanış sayısına eşit; hesap
/// yetmeyen çubuk NaN.
class KosulSerisi {
  const KosulSerisi(this.deger, this.seviye);
  final List<double> deger;
  final List<double> seviye;

  /// Son çubuk ikisi de sayıysa ölçüm; değilse null (uydurma yok).
  ({double deger, double seviye})? get son {
    if (deger.isEmpty) return null;
    final d = deger.last, s = seviye.last;
    if (d.isNaN || s.isNaN || d.isInfinite || s.isInfinite) return null;
    return (deger: d, seviye: s);
  }
}

/// Koşul hesaplanamadı: sebep kullanıcıya gösterilebilir (TR/EN).
class KosulHatasi implements Exception {
  const KosulHatasi(this.tr, this.en);
  final String tr;
  final String en;
  @override
  String toString() => 'KosulHatasi($tr)';
}

/// [kapanislar] üzerinde koşulun (değer, seviye) serisi.
///
/// Betik derlenemezse, çizgi bulunamazsa → [KosulHatasi]. Veri yetmezse
/// seri NaN taşır ve [KosulSerisi.son] null döner.
KosulSerisi kosulSerisi(KosulTanimi t, List<double> kapanislar) {
  final kod = t.calisacakKod;
  if (kod == null) {
    throw const KosulHatasi('Bilinmeyen gösterge.', 'Unknown indicator.');
  }
  final x = [for (var i = 0; i < kapanislar.length; i++) i.toDouble()];
  final BetikSonucu s;
  try {
    s = GostergeBetigi.calistir(
        kod, BetikVerisi.yalnizKapanis(x, kapanislar));
  } on BetikHatasi catch (e) {
    throw KosulHatasi(e.mesaj, e.mesajEn);
  }
  // Yorumlayıcı en fazla son [kBetikAzamiCubuk] çubuğu döndürür; kapanışları
  // aynı pencereye hizala.
  final n = s.x.length;
  final kap = kapanislar.sublist(kapanislar.length - n);

  List<double>? cizgi(String ad) {
    if (ad.startsWith(kAlarmKosuluOneki)) {
      final b = ad.substring(kAlarmKosuluOneki.length);
      return s.alarmKosullari.where((k) => k.baslik == b).firstOrNull?.degerler;
    }
    return s.cizgiler.where((c) => c.ad == ad).firstOrNull?.degerler;
  }

  final deger = cizgi(t.cizgi);
  if (deger == null) {
    throw KosulHatasi('"${_gorunenAd(t.cizgi)}" göstergede bulunamadı.',
        '"${_gorunenAd(t.cizgi)}" was not found in the indicator.');
  }
  final List<double> seviye;
  if (t.alarmKosulu) {
    seviye = List<double>.filled(n, 0.5);
  } else {
    switch (t.karsi) {
      case 'fiyat':
        // Değer fiyat, seviye çizgi: "fiyat SuperTrend'i keserse".
        return KosulSerisi(kap, deger);
      case 'cizgi':
        final k = t.karsiCizgi == null ? null : cizgi(t.karsiCizgi!);
        if (k == null) {
          throw KosulHatasi(
              '"${_gorunenAd(t.karsiCizgi ?? '')}" göstergede bulunamadı.',
              '"${_gorunenAd(t.karsiCizgi ?? '')}" was not found.');
        }
        seviye = k;
      default:
        final e = t.esik;
        if (e == null || e.isNaN) {
          throw const KosulHatasi('Eşik değeri yok.', 'Threshold missing.');
        }
        seviye = List<double>.filled(n, e);
    }
  }
  return KosulSerisi(deger, seviye);
}

String _gorunenAd(String c) => c.startsWith(kAlarmKosuluOneki)
    ? c.substring(kAlarmKosuluOneki.length)
    : c;

/// Değerin seviyeye göre tarafı: 'ust' / 'alt'; eşit ya da NaN → null.
String? kosulTarafi(double deger, double seviye) {
  if (deger.isNaN || seviye.isNaN) return null;
  if (deger > seviye) return 'ust';
  if (deger < seviye) return 'alt';
  return null;
}

/// Seride koşulun kaç kez oluştuğu ("son 1 yılda 7 kez"): taraf değişip
/// yön uyduğunda bir sayılır. İlk bilinen taraf sayılmaz (alarm turu da
/// kurulduğu turda çalmaz). [yon]: 'yukari' | 'asagi' | 'her_ikisi'.
int kosulGecisSayisi(KosulSerisi s, String yon, {int sonCubuk = 0}) {
  final n = s.deger.length;
  final bas = sonCubuk <= 0 || sonCubuk >= n ? 0 : n - sonCubuk;
  String? onceki;
  var sayi = 0;
  for (var i = 0; i < n; i++) {
    final t = kosulTarafi(s.deger[i], s.seviye[i]);
    if (t == null) continue;
    if (onceki != null && t != onceki && i >= bas) {
      if (yon == 'her_ikisi' ||
          (yon == 'yukari' && t == 'ust') ||
          (yon == 'asagi' && t == 'alt')) {
        sayi++;
      }
    }
    onceki = t;
  }
  return sayi;
}

/// Pine kodunda alarm kurulabilecek çizgiler ve koşullar (sayfanın
/// seçicisi). Derlenmezse [KosulHatasi].
({List<String> cizgiler, List<String> kosullar}) betikSecenekleri(
    String kod, List<double> kapanislar) {
  final x = [for (var i = 0; i < kapanislar.length; i++) i.toDouble()];
  try {
    final s = GostergeBetigi.calistir(
        kod, BetikVerisi.yalnizKapanis(x, kapanislar));
    return (
      cizgiler: [
        for (final c in s.cizgiler)
          if (c.degerler.any((v) => !v.isNaN)) c.ad
      ],
      kosullar: [for (final k in s.alarmKosullari) k.baslik],
    );
  } on BetikHatasi catch (e) {
    throw KosulHatasi(e.mesaj, e.mesajEn);
  }
}
