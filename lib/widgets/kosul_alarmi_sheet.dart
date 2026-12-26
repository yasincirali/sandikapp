import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/asset.dart';
import '../models/kosul_alarmi.dart';
import '../models/ozel_gosterge.dart';
import '../models/seviye_alarmi.dart' show SeviyeYon;
import '../providers/auth_provider.dart';
import '../providers/kosul_alarmi_provider.dart';
import '../providers/ozel_gosterge_provider.dart';
import '../providers/preferences_provider.dart' show premiumKilitliProvider;
import '../providers/premium_provider.dart'
    show premiumOzellikleriGorunurProvider;
import '../screens/paywall_screen.dart' show PaywallScreen;
import '../services/alarm_siniri.dart';
import '../services/crash_reporter.dart';
import '../services/fiyat_kaynagi.dart';
import '../services/gosterge_degeri.dart'
    show gostergeKapanislari, gostergeSerisiProvider;
import '../services/kosul_motoru.dart';
import '../services/technical_analysis_service.dart'
    show GostergeParametresi, GostergeParametreleri, IndicatorId;
import '../theme/sandik.dart';
import '../utils/friendly_error.dart';
import '../utils/tr_format.dart';
import 'alarm_kur_sheet.dart'
    show AlarmAdayi, alarmSembolu, alarmSiniriDoluysaUyar, alarmYazimiTavanli;
import 'bildirim_izni_uyarisi.dart';
import 'para_akisi_karti.dart' show KilitSatiri;
import 'sandik_adimlayici.dart';
import 'sandik_async_button.dart';
import 'sinir_uyarisi.dart' show alarmSiniriUyarisi;
import 'tur_filtre_cipleri.dart' show SandikFiltreCipi;
import '../providers/preferences_provider.dart' show priceAlertLimitProvider;

/// Koşul alarmı kurma sayfası (0189) — her varlıkta yerleşik göstergeler
/// (RSI, MACD, Stochastic, Williams %R, CCI, EMA kesişimi) ve kullanıcının
/// kendi Pine göstergesi ile bildirim.
///
/// ## Neden ayrı sayfa (alarm sayfasının dördüncü kipi değil)
/// Alarm sayfasının kipleri tek bir sayıyı (hedef fiyat, yüzde, seviye)
/// seçtiriyor. Koşul alarmı iki adım ister: neyi izliyorum (gösterge ya da
/// kendi kodum) ve hangi koşulda. Dört kipli segment hem 320 pt'de sığmaz
/// hem de seçici seçicinin içinde kalırdı. Giriş alarm sayfasındaki
/// "Göstergeyle kur" satırı, ƒx göstergesinin "Bildirim kur" eylemi ve
/// Alarmlarım'dır; üçü de buraya gelir.
///
/// ## Ne gösterir
/// Seçilen koşulun ŞU ANKİ değeri ve son bir yılda kaç kez oluştuğu
/// ("gürültü önizlemesi"): kişi bildirimin ne sıklıkla geleceğini kurmadan
/// görür. Yalnız sayım; "sonra fiyat ne yaptı" ya da başarı yorumu YOK
/// (SPK sınırı; CLAUDE.md `trader-*` tuzağı: olmuş olanı say).
/// Hesap sunucuyla aynı kod ([kosulSerisi], `kosul_motoru.js`) ve aynı seri
/// ([gostergeSerisiProvider] + [gostergeKapanislari], 0170'in satır değeri).
///
/// ## Kilit
/// Ücretsizde yalnız RSI ve MACD, bir alarm ([YerlesikKosul.ucretsiz];
/// sunucu 0189 aynı kuralı RLS + tetikleyiciyle uygular). Kilitli çip
/// görünür, dokununca Premium (`kosul_alarmi` / `pine_alarmi` kaynağı).
Future<void> kosulAlarmiKurAkisi(
  BuildContext context,
  WidgetRef ref,
  AlarmAdayi aday, {
  String? gostergeId,
  KosulAlarmi? duzenlenen,
  String? yerlesik,
}) async {
  // Teknik panelden kilitli göstergeyle gelen ücretsiz kullanıcı önce
  // Premium'u görür (sayfada kilitli çip seçili açılmasın).
  if (yerlesik != null &&
      !YerlesikKosul.ucretsiz.contains(yerlesik) &&
      ref.read(premiumKilitliProvider)) {
    final aldi = await PaywallScreen.show(context, source: 'kosul_alarmi');
    if (!context.mounted ||
        (aldi != true && ref.read(premiumKilitliProvider))) {
      return;
    }
  }
  // Düzenleme yeni alarm açmaz (eskisinin yerine geçer): tavan sorulmaz.
  if (duzenlenen == null && await alarmSiniriDoluysaUyar(context, ref)) {
    return;
  }
  if (!context.mounted) return;
  final n = ref.read(kosulAlarmlariProvider.notifier);
  final sonuc = await showSandikSheet<Object>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => KosulAlarmiSayfasi(
      aday: aday,
      baslangicGostergeId: gostergeId ?? duzenlenen?.gostergeId,
      baslangicYerlesik: yerlesik,
      duzenlenen: duzenlenen,
      kur: (a) async {
        final eski = duzenlenen;
        if (eski == null) {
          await alarmYazimiTavanli(ref, () => n.create(a));
          return;
        }
        // Düzenleme = eskisini sil + yenisini yaz (2026-12-01). Önce silinir:
        // ücretsizdeki tek koşul alarmı ve genel tavan yeni satırı eskisiyle
        // birlikte saymasın. Yazım reddedilirse eskisi geri kurulur, kişi
        // alarmını kaybetmez.
        await n.delete(eski.id);
        try {
          await n.create(a);
        } catch (_) {
          try {
            await n.create(eski);
          } catch (e, st) {
            CrashReporter.report(e, st, reason: 'kosulAlarmi.duzenleGeriKur');
          }
          rethrow;
        }
      },
    ),
  );
  if (!context.mounted) return;
  if (sonuc is AlarmSiniriDolu) {
    alarmSiniriUyarisi(context, ref, ref.read(priceAlertLimitProvider));
    return;
  }
  // Başarı snack'ı yok: kaydet düğmesi SandikBasariSinyali ile onaylar ve
  // alarm Alarmlarım'da görünür (snack_basari_kurali).
}

/// Bir seçim: yerleşik gösterge kodu ya da kullanıcının göstergesi.
typedef _Kaynak = ({String? yerlesik, OzelGosterge? pine});

class KosulAlarmiSayfasi extends ConsumerStatefulWidget {
  const KosulAlarmiSayfasi({
    super.key,
    required this.aday,
    required this.kur,
    this.baslangicGostergeId,
    this.baslangicYerlesik,
    this.duzenlenen,
  });

  /// Teknik analiz panelinin satırından gelince seçili yerleşik gösterge
  /// ([YerlesikKosul], 2026-12-01).
  final String? baslangicYerlesik;

  final AlarmAdayi aday;
  final String? baslangicGostergeId;

  /// Verilirse sayfa bu alarmın ayarlarıyla dolu açılır (Alarmlarım'da
  /// "Düzenle", 2026-12-01): eşiği 30'dan 25'e çekmek için alarmı silip
  /// baştan kurmak gerekiyordu.
  final KosulAlarmi? duzenlenen;

  /// Sunucuya yazar; tavan doluysa [AlarmSiniriDolu] fırlatır.
  final Future<void> Function(KosulAlarmi alarm) kur;

  @override
  ConsumerState<KosulAlarmiSayfasi> createState() => _KosulAlarmiSayfasiState();
}

/// Bir koşul seçeneği: hesap tanımı + yön + çipte okunan kısa ad.
typedef _Secenek = ({
  String ad,
  String cizgi,
  String karsi,
  String? karsiCizgi,
  double? esik,
  SeviyeYon yon,
});

class _KosulAlarmiSayfasiState extends ConsumerState<KosulAlarmiSayfasi> {
  final _basari = SandikBasariSinyali();
  final _esikAlani = TextEditingController();
  _Kaynak _kaynak = (yerlesik: YerlesikKosul.rsi, pine: null);
  int _secenek = 0;

  /// Kişinin değiştirdiği pencere uzunlukları; boşsa şablon varsayılanı.
  Map<String, int> _ayar = {};
  bool _tekrar = false;
  String? _hata;

  /// Son hesap (önizleme). [_hesapla] yazar; build yalnız okur.
  KosulSerisi? _seri;
  String? _hesapHatasi;
  List<double>? _kapanislar;
  ({List<String> cizgiler, List<String> kosullar})? _betik;

  @override
  void initState() {
    super.initState();
    final id = widget.baslangicGostergeId;
    if (id != null) {
      final g = (ref.read(ozelGostergelerProvider).valueOrNull ?? const [])
          .where((x) => x.id == id)
          .firstOrNull;
      if (g != null) _kaynak = (yerlesik: null, pine: g);
    }
    final y = widget.baslangicYerlesik;
    if (y != null && YerlesikKosul.hepsi.contains(y)) {
      _kaynak = (yerlesik: y, pine: null);
    }
    final d = widget.duzenlenen;
    if (d != null) {
      if (!d.pine && d.gosterge != null) {
        _kaynak = (yerlesik: d.gosterge, pine: null);
        // Yalnız varsayılandan farklı pencereler: etiket gereksiz sayı
        // taşımasın ([_adParametreli]).
        final v = YerlesikKosul.varsayilan(d.gosterge!);
        _ayar = {
          for (final e in d.parametreler.entries)
            if (v[e.key] != e.value.toInt()) e.key: e.value.toInt(),
        };
      }
      _tekrar = d.tekrar;
      _duzenSecimiBekliyor = true;
    }
    _esikAlani.addListener(_hesapla);
    CrashReporter.arkaPlan(_seriYukle(), reason: 'kosulAlarmi.seri');
  }

  /// Düzenlenen alarmın koşulu seçeneklerden biriyle eşleşince bir kez
  /// seçilir. Pine'da seçenekler betik yüklenince belli olur; o yüzden
  /// [initState]'te değil ilk hesapta.
  bool _duzenSecimiBekliyor = false;

  void _duzenSeciminiUygula(AppLocalizations l) {
    final d = widget.duzenlenen;
    if (!_duzenSecimiBekliyor || d == null) return;
    final liste = _secenekler(l);
    if (liste.isEmpty) return;
    _duzenSecimiBekliyor = false;
    // Eşik karşılaştırılmaz: eşikli seçenekte çizgi + yön yeter, farklı
    // eşik aşağıda kendi alanına yazılır.
    final i = liste.indexWhere((s) =>
        s.cizgi == d.cizgi &&
        s.karsi == d.karsi &&
        s.karsiCizgi == d.karsiCizgi &&
        s.yon == d.yon);
    if (i < 0) return;
    _secenek = i;
    final e = d.esik;
    if (e != null &&
        d.karsi == 'esik' &&
        !d.cizgi.startsWith(kAlarmKosuluOneki) &&
        liste[i].esik != e) {
      _esikAlani.text = fmtNumFlex(e);
    }
  }

  @override
  void dispose() {
    _esikAlani.dispose();
    super.dispose();
  }

  Future<void> _seriYukle() async {
    final noktalar =
        await ref.read(gostergeSerisiProvider(widget.aday.sembol).future);
    if (!mounted) return;
    _kapanislar =
        gostergeKapanislari(noktalar, widget.aday.guncelFiyat, DateTime.now());
    _betikYukle();
    _hesapla();
  }

  void _betikYukle() {
    final g = _kaynak.pine;
    final k = _kapanislar;
    _betik = null;
    if (g == null || k == null) return;
    try {
      _betik = betikSecenekleri(g.kod, k);
      _hesapHatasi = null;
    } on KosulHatasi catch (e) {
      _hesapHatasi = _ingilizce ? e.en : e.tr;
    }
  }

  bool get _ingilizce => Localizations.localeOf(context).languageCode == 'en';

  bool get _kilitli => ref.read(premiumKilitliProvider);

  /// Bu kaynak ücretsizde kilitli mi.
  bool _kaynakKilitli(_Kaynak k) =>
      _kilitli &&
      (k.pine != null || !YerlesikKosul.ucretsiz.contains(k.yerlesik));

  double? get _ozelEsik => parseTrNumber(_esikAlani.text);

  /// Seçili kaynağın koşul seçenekleri.
  List<_Secenek> _secenekler(AppLocalizations l) {
    final g = _kaynak.yerlesik;
    if (g != null) {
      _Secenek esik(String cizgi, double e, SeviyeYon y) => (
            ad: y == SeviyeYon.asagi
                ? l.kosulAltinaIner(fmtNumFlex(e))
                : l.kosulUstuneCikar(fmtNumFlex(e)),
            cizgi: cizgi,
            karsi: 'esik',
            karsiCizgi: null,
            esik: e,
            yon: y,
          );
      _Secenek kesis(String cizgi, String karsi, SeviyeYon y) => (
            ad: y == SeviyeYon.yukari ? l.kosulYukariKeser : l.kosulAsagiKeser,
            cizgi: cizgi,
            karsi: 'cizgi',
            karsiCizgi: karsi,
            esik: null,
            yon: y,
          );
      return switch (g) {
        YerlesikKosul.rsi => [
            esik('RSI', 30, SeviyeYon.asagi),
            esik('RSI', 70, SeviyeYon.yukari),
          ],
        YerlesikKosul.stochastic => [
            esik('%K', 20, SeviyeYon.asagi),
            esik('%K', 80, SeviyeYon.yukari),
          ],
        YerlesikKosul.williamsR => [
            esik('%R', -80, SeviyeYon.asagi),
            esik('%R', -20, SeviyeYon.yukari),
          ],
        YerlesikKosul.cci => [
            esik('CCI', -100, SeviyeYon.asagi),
            esik('CCI', 100, SeviyeYon.yukari),
          ],
        YerlesikKosul.macd => [
            kesis('MACD', 'Sinyal', SeviyeYon.yukari),
            kesis('MACD', 'Sinyal', SeviyeYon.asagi),
            esik('MACD', 0, SeviyeYon.yukari),
            esik('MACD', 0, SeviyeYon.asagi),
          ],
        _ => [
            kesis('Kısa EMA', 'Uzun EMA', SeviyeYon.yukari),
            kesis('Kısa EMA', 'Uzun EMA', SeviyeYon.asagi),
          ],
      };
    }
    final b = _betik;
    if (b == null) return const [];
    return [
      for (final k in b.kosullar)
        (
          ad: l.kosulBetikKosulu(k),
          cizgi: '$kAlarmKosuluOneki$k',
          karsi: 'esik',
          karsiCizgi: null,
          esik: 0.5,
          yon: SeviyeYon.yukari,
        ),
      for (final c in b.cizgiler) ...[
        (
          ad: l.kosulFiyatYukari(c),
          cizgi: c,
          karsi: 'fiyat',
          karsiCizgi: null,
          esik: null,
          yon: SeviyeYon.yukari,
        ),
        (
          ad: l.kosulFiyatAsagi(c),
          cizgi: c,
          karsi: 'fiyat',
          karsiCizgi: null,
          esik: null,
          yon: SeviyeYon.asagi,
        ),
      ],
    ];
  }

  /// Eşikli seçenekte kişinin yazdığı değer seçili çipin yerine geçer.
  _Secenek? _etkinSecenek(AppLocalizations l) {
    final liste = _secenekler(l);
    if (liste.isEmpty) return null;
    final s = liste[_secenek.clamp(0, liste.length - 1)];
    final o = _ozelEsik;
    if (s.karsi == 'esik' &&
        !s.cizgi.startsWith(kAlarmKosuluOneki) &&
        o != null) {
      return (
        ad: s.yon == SeviyeYon.asagi
            ? l.kosulAltinaIner(fmtNumFlex(o))
            : l.kosulUstuneCikar(fmtNumFlex(o)),
        cizgi: s.cizgi,
        karsi: s.karsi,
        karsiCizgi: null,
        esik: o,
        yon: s.yon,
      );
    }
    return s;
  }

  Map<String, num> get _parametreler {
    final g = _kaynak.yerlesik;
    if (g == null) return const {};
    return {...YerlesikKosul.varsayilan(g), ..._ayar};
  }

  /// Adın yanında değiştirilmiş pencere: "RSI (21)". Varsayılanda yalnız ad,
  /// ki alarm satırı ve bildirim gereksiz sayı taşımasın.
  String _adParametreli(AppLocalizations l) {
    final ad = _kaynakAdi(l, _kaynak);
    final g = _kaynak.yerlesik;
    if (g == null || _ayar.isEmpty) return ad;
    final p = _parametreler;
    final v = YerlesikKosul.varsayilan(g);
    if (v.keys.every((k) => p[k] == v[k])) return ad;
    return '$ad (${v.keys.map((k) => p[k]).join('/')})';
  }

  Future<void> _ayarDegis(String anahtar, int deger) async {
    // Ücretsizde varsayılan sabit (yasin 2026-11-30): değiştirmek Premium.
    if (_kilitli) {
      await PaywallScreen.show(context, source: 'kosul_alarmi');
      if (!mounted || ref.read(premiumKilitliProvider)) return;
    }
    final yeni = {..._parametreler, anahtar: deger};
    // Kısa/hızlı pencere uzundan küçük kalır; aksi kesişim anlamsız.
    if ((yeni['hizli'] ?? 0) >= (yeni['yavas'] ?? 1 << 30) ||
        (yeni['kisa'] ?? 0) >= (yeni['uzun'] ?? 1 << 30)) {
      return;
    }
    setState(() => _ayar = {..._ayar, anahtar: deger});
    _hesapla();
  }

  KosulTanimi? _tanim(AppLocalizations l) {
    final s = _etkinSecenek(l);
    if (s == null) return null;
    return KosulTanimi(
      gosterge: _kaynak.yerlesik,
      parametreler: _parametreler,
      kod: _kaynak.pine?.kod,
      cizgi: s.cizgi,
      karsi: s.karsi,
      karsiCizgi: s.karsiCizgi,
      esik: s.esik,
    );
  }

  void _hesapla() {
    if (!mounted) return;
    _duzenSeciminiUygula(context.l10n);
    final k = _kapanislar;
    final t = _tanim(context.l10n);
    KosulSerisi? seri;
    String? hata;
    if (k != null && t != null) {
      try {
        seri = kosulSerisi(t, k);
      } on KosulHatasi catch (e) {
        hata = _ingilizce ? e.en : e.tr;
      }
    }
    setState(() {
      _seri = seri;
      if (_kaynak.pine == null || _betik != null) _hesapHatasi = hata;
    });
  }

  Future<void> _kaynakSec(_Kaynak k) async {
    if (_kaynakKilitli(k)) {
      final aldi = await PaywallScreen.show(context,
          source: k.pine != null ? 'pine_alarmi' : 'kosul_alarmi');
      if (!mounted || (aldi != true && ref.read(premiumKilitliProvider))) {
        return;
      }
    }
    setState(() {
      _kaynak = k;
      _secenek = 0;
      _ayar = {};
      _hata = null;
      _esikAlani.clear();
    });
    _betikYukle();
    _hesapla();
  }

  Future<void> _kaydet() async {
    final l = context.l10n;
    final s = _etkinSecenek(l);
    final t = _tanim(l);
    final me = ref.read(authProvider).valueOrNull;
    if (s == null || t == null || me == null) return;
    // Ücretsizde tek koşul alarmı (0189): sunucu da reddeder, ama kişi
    // formu doldurup "kaydedilemedi" görmesin; Premium yolu önce.
    // Düzenlenen alarm sayılmaz: yerine geçecek olan o.
    if (_kilitli &&
        (ref.read(kosulAlarmlariProvider).valueOrNull ?? const [])
            .any((a) => a.id != widget.duzenlenen?.id)) {
      await PaywallScreen.show(context, source: 'kosul_alarmi');
      if (!mounted || ref.read(premiumKilitliProvider)) return;
    }
    final kaynakAdi = _adParametreli(l);
    final cumle = kosulCumlesi(l,
        ad: kaynakAdi,
        cizgi: t.cizgi,
        karsi: t.karsi,
        karsiCizgi: t.karsiCizgi,
        esik: t.esik,
        yon: s.yon);
    var label = '${widget.aday.ad} · $cumle';
    if (label.length > 80) label = '${label.substring(0, 79)}…';
    final alarm = KosulAlarmi(
      id: '',
      userId: me.id,
      symbol: widget.aday.sembol,
      label: label,
      kaynak: _kaynak.pine != null ? 'pine' : 'yerlesik',
      gosterge: _kaynak.yerlesik,
      parametreler: _parametreler,
      gostergeId: _kaynak.pine?.id,
      cizgi: t.cizgi,
      karsi: t.karsi,
      karsiCizgi: t.karsiCizgi,
      esik: t.esik,
      yon: s.yon,
      tekrar: _tekrar,
      createdAt: DateTime.now(),
    );
    try {
      await widget.kur(alarm);
    } catch (e) {
      if (!mounted) return;
      if (alarmSiniriHatasiMi(e)) {
        Navigator.of(context).pop(const AlarmSiniriDolu());
        return;
      }
      if (kosulSiniriHatasiMi(e)) {
        await PaywallScreen.show(context, source: 'kosul_alarmi');
        return;
      }
      setState(() => _hata = pineSiniriHatasiMi(e)
          ? l.kosulPineSinir
          : '${l.alertSetFailed}. ${friendlyError(e)}');
      return;
    }
    if (!mounted) return;
    await _basari.goster();
    if (!mounted) return;
    Navigator.of(context).pop(alarm);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = context.l10n;
    final kenar = SandikSpace.screenH(context);
    final pineGorunur = ref.watch(premiumOzellikleriGorunurProvider);
    final pineler = pineGorunur
        ? (ref.watch(ozelGostergelerProvider).valueOrNull ?? const [])
        : const <OzelGosterge>[];
    ref.watch(premiumKilitliProvider);
    final secenekler = _secenekler(l);
    final etkin = _etkinSecenek(l);
    final son = _seri?.son;
    final esikli = etkin != null &&
        etkin.karsi == 'esik' &&
        !etkin.cizgi.startsWith(kAlarmKosuluOneki);
    final gecis = _seri == null || etkin == null
        ? null
        : kosulGecisSayisi(_seri!, etkin.yon.kod, sonCubuk: 252);

    Widget baslik(String s) => Padding(
          padding: const EdgeInsets.only(bottom: SandikSpace.xs),
          child:
              Text(s, style: context.t.labelMedium?.copyWith(color: c.text58)),
        );

    Widget kaynakCipi(_Kaynak k) {
      final kilit = _kaynakKilitli(k);
      return SandikFiltreCipi(
        key: ValueKey('kosulKaynak_${k.yerlesik ?? k.pine!.id}'),
        ad: _kaynakAdi(l, k),
        // Premium kilidi tek biçim (tur 22): dış hatlı kilit, `KilitSatiri`
        // ve kilitli segmentle aynı.
        ikon: kilit ? Icons.lock_outline_rounded : null,
        semantik:
            kilit ? '${_kaynakAdi(l, k)}, ${l.alarmPremiumGerekli}' : null,
        secili:
            _kaynak.yerlesik == k.yerlesik && _kaynak.pine?.id == k.pine?.id,
        onTap: () =>
            CrashReporter.arkaPlan(_kaynakSec(k), reason: 'kosulAlarmi.kaynak'),
      );
    }

    return Padding(
      padding:
          EdgeInsets.fromLTRB(kenar, SandikSpace.sm, kenar, SandikSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SandikSheetBasligi(l.kosulBaslik(widget.aday.ad)),
                  // Ücretsizdeki tek koşul alarmı doluysa kişi bunu formu
                  // doldurup Kaydet'te öğrenmesin (tur 23); Kaydet kapısı
                  // savunma olarak kalır. Düzenlenen alarm sayılmaz.
                  if (_kilitli &&
                      (ref.watch(kosulAlarmlariProvider).valueOrNull ??
                              const [])
                          .any((a) => a.id != widget.duzenlenen?.id)) ...[
                    const SizedBox(height: SandikSpace.xs),
                    KilitSatiri(
                      key: const ValueKey('kosulTekAlarmKilidi'),
                      metin: l.kosulUcretsizTekAlarm,
                      kaynak: 'kosul_alarmi',
                      ozellik: 'kosul_alarmi',
                    ),
                  ],
                  const SizedBox(height: SandikSpace.md),
                  baslik(l.kosulGosterge),
                  Wrap(
                    spacing: SandikSpace.sm,
                    runSpacing: SandikSpace.sm,
                    children: [
                      for (final g in YerlesikKosul.hepsi)
                        kaynakCipi((yerlesik: g, pine: null)),
                    ],
                  ),
                  if (pineGorunur) ...[
                    const SizedBox(height: SandikSpace.smd),
                    baslik(l.kosulKendi),
                    if (pineler.isEmpty)
                      Text(l.kosulPineYok,
                          style: context.t.bodySmall?.copyWith(color: c.text58))
                    else
                      Wrap(
                        spacing: SandikSpace.sm,
                        runSpacing: SandikSpace.sm,
                        children: [
                          for (final g in pineler)
                            kaynakCipi((yerlesik: null, pine: g)),
                        ],
                      ),
                  ],
                  if (_kaynak.yerlesik case final g?) ...[
                    const SizedBox(height: SandikSpace.smd),
                    baslik(l.sgnParametreAyarla(yerlesikKosulAdi(l, g))),
                    // Düz gri metin dokunulmaz ve ekran okuyucuya kilidi
                    // söylemiyordu (tur 23); tek kilit biçimi KilitSatiri.
                    if (_kilitli)
                      KilitSatiri(
                        key: const ValueKey('kosulAyarKilidi'),
                        metin: l.sgnParametreKilitli,
                        kaynak: 'kosul_alarmi',
                        ozellik: 'kosul_parametre',
                      ),
                    for (final t in kosulParametreTanimlari(g))
                      SandikAdimlayici(
                        key: ValueKey('kosulAyar_${t.anahtar}'),
                        etiket: t.etiket,
                        deger: _parametreler[t.anahtar]?.toInt() ?? t.enAz,
                        varsayilan: YerlesikKosul.varsayilan(g)[t.anahtar],
                        enAz: t.enAz,
                        enCok: t.enCok,
                        // Kilitliyken soluk; Premium alınınca izlenen
                        // kilit sağlayıcısı yeniden çizer ve açılır.
                        onDegis: _kilitli
                            ? null
                            : (v) => CrashReporter.arkaPlan(
                                _ayarDegis(t.anahtar, v),
                                reason: 'kosulAlarmi.ayar'),
                        ipucu: _kilitli ? l.alarmPremiumGerekli : null,
                      ),
                  ],
                  const SizedBox(height: SandikSpace.smd),
                  baslik(l.kosulKosul),
                  if (secenekler.isEmpty && _kaynak.pine != null)
                    Text(
                      _hesapHatasi ??
                          (_kapanislar == null
                              ? l.indicatorsCalculating
                              : l.kosulPineSecenekYok),
                      style: context.t.bodySmall?.copyWith(color: c.text58),
                    )
                  else
                    Wrap(
                      spacing: SandikSpace.sm,
                      runSpacing: SandikSpace.sm,
                      children: [
                        for (var i = 0; i < secenekler.length; i++)
                          SandikFiltreCipi(
                            key: ValueKey('kosulSecenek_$i'),
                            ad: secenekler[i].ad,
                            ikon: switch (secenekler[i].yon) {
                              SeviyeYon.yukari => Icons.arrow_upward_rounded,
                              SeviyeYon.asagi => Icons.arrow_downward_rounded,
                              SeviyeYon.herIkisi => Icons.swap_vert_rounded,
                            },
                            secili: _secenek == i,
                            onTap: () {
                              setState(() {
                                _secenek = i;
                                _hata = null;
                              });
                              _hesapla();
                            },
                          ),
                      ],
                    ),
                  if (esikli) ...[
                    const SizedBox(height: SandikSpace.sm),
                    TextField(
                      key: const ValueKey('kosulEsikAlani'),
                      controller: _esikAlani,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true, signed: true),
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: l.kosulEsik,
                        hintText: l.kosulEsikIpucu,
                      ),
                    ),
                  ],
                  const SizedBox(height: SandikSpace.smd),
                  // Canlı özet: kişinin seçtiği cümle, şu anki değer ve
                  // son bir yıldaki sayım. Yön metinde yazılı (renk körlüğü).
                  if (etkin != null)
                    Text(
                      kosulCumlesi(l,
                          ad: _adParametreli(l),
                          cizgi: etkin.cizgi,
                          karsi: etkin.karsi,
                          karsiCizgi: etkin.karsiCizgi,
                          esik: etkin.esik,
                          yon: etkin.yon),
                      key: const ValueKey('kosulOzeti'),
                      style: context.t.bodyMedium?.copyWith(color: c.amberText),
                    ),
                  if (son != null &&
                      etkin != null &&
                      !etkin.cizgi.startsWith(kAlarmKosuluOneki)) ...[
                    const SizedBox(height: SandikSpace.xs),
                    Text(
                      l.kosulSimdi(
                          etkin.cizgi,
                          fmtNumFlex(
                              etkin.karsi == 'fiyat' ? son.seviye : son.deger)),
                      key: const ValueKey('kosulSimdi'),
                      style: context.t.bodySmall?.copyWith(color: c.text90),
                    ),
                  ],
                  if (gecis != null && (_kapanislar?.length ?? 0) >= 252) ...[
                    const SizedBox(height: SandikSpace.xs),
                    Text(
                      l.kosulGecis(gecis),
                      key: const ValueKey('kosulGecis'),
                      style: context.t.bodySmall?.copyWith(color: c.text90),
                    ),
                  ],
                  if (_hesapHatasi != null && secenekler.isNotEmpty) ...[
                    const SizedBox(height: SandikSpace.xs),
                    Text(_hesapHatasi!,
                        style: context.t.bodySmall?.copyWith(color: c.text58)),
                  ],
                  const SizedBox(height: SandikSpace.sm),
                  _tekrarSatiri(c, l),
                  const SizedBox(height: SandikSpace.xs),
                  Text(l.kosulNot,
                      style: context.t.bodySmall?.copyWith(color: c.text58)),
                  if (_hata != null) ...[
                    const SizedBox(height: SandikSpace.xs),
                    Text(_hata!,
                        style: context.t.bodyMedium?.copyWith(color: c.danger)),
                  ],
                  const SizedBox(height: SandikSpace.lg),
                  const BildirimIzniUyarisi(
                      padding: EdgeInsets.only(bottom: SandikSpace.md)),
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: SandikAsyncButton.kompakt(
              key: const ValueKey('kosulKur'),
              basari: _basari,
              style: FilledButton.styleFrom(
                backgroundColor: c.amberFill,
                foregroundColor: c.onAmber,
                padding: const EdgeInsets.symmetric(vertical: SandikSpace.smd),
              ),
              onPressed: etkin == null ? null : _kaydet,
              child: Text(l.setAlert),
            ),
          ),
        ],
      ),
    );
  }

  /// "Her seferinde haber ver" (alarm sayfasındaki 0171 satırının eşi).
  /// Bütün satır dokunma alanı (≥44 pt), ekran okuyucu tek öğe okur.
  Widget _tekrarSatiri(SandikPalette c, AppLocalizations l) {
    void degistir(bool v) {
      SandikHaptic.selection.perform();
      setState(() => _tekrar = v);
    }

    return MergeSemantics(
      child: SandikTappable(
        onTap: () => degistir(!_tekrar),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SandikTouch.min),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.alarmTekrarAnahtar,
                        style: context.t.bodyMedium?.copyWith(
                            color: c.text90, fontWeight: FontWeight.w600)),
                    const SizedBox(height: SandikSpace.xs),
                    Text(l.kosulTekrarAciklama,
                        style: context.t.bodySmall?.copyWith(color: c.text58)),
                  ],
                ),
              ),
              const SizedBox(width: SandikSpace.sm),
              Switch.adaptive(
                value: _tekrar,
                activeTrackColor: c.amberText,
                onChanged: degistir,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Alarm sayfasında ayarlanabilen pencereler: sinyal ayarlarının tanımı
/// (etiket, alt sınır) tek kaynak. Üst sınır alarmda daha geniş: alarm bir
/// yıllık seriyle ölçülür, sinyal panelinin ~120 günlük penceresiyle değil;
/// EMA 50/200 kesişimi (önceki hazır çift) bu yüzden kurulabilir kalır.
List<GostergeParametresi> kosulParametreTanimlari(String g) => [
      for (final t in GostergeParametreleri
              .tanimlar[g == YerlesikKosul.emaKesisim ? IndicatorId.ema : g] ??
          const <GostergeParametresi>[])
        GostergeParametresi(t.anahtar, t.etiket,
            enAz: t.enAz, enCok: t.anahtar == 'uzun' ? 200 : t.enCok),
    ];

String _kaynakAdi(AppLocalizations l, _Kaynak k) =>
    k.pine?.ad ?? yerlesikKosulAdi(l, k.yerlesik ?? '');

/// Yerleşik göstergenin okunan adı.
String yerlesikKosulAdi(AppLocalizations l, String g) => switch (g) {
      YerlesikKosul.rsi => 'RSI',
      YerlesikKosul.macd => 'MACD',
      YerlesikKosul.stochastic => 'Stochastic',
      YerlesikKosul.williamsR => 'Williams %R',
      YerlesikKosul.cci => 'CCI',
      YerlesikKosul.emaKesisim => l.kosulEmaKesisim,
      _ => g,
    };

/// Koşulun tek cümlesi: sayfanın özeti, Alarmlarım satırı ve etiket aynı
/// cümleyi kullanır. Yön metinde yazılı (yalnız okla anlatılmaz). Saf.
String kosulCumlesi(
  AppLocalizations l, {
  required String ad,
  required String cizgi,
  required String karsi,
  String? karsiCizgi,
  double? esik,
  required SeviyeYon yon,
}) {
  final yukari = yon != SeviyeYon.asagi;
  if (cizgi.startsWith(kAlarmKosuluOneki)) {
    return l.kosulCumleBetik(cizgi.substring(kAlarmKosuluOneki.length));
  }
  // Pine'da çizginin adı göstergeden farklı olabilir ("Kendi RSI'm · Üst").
  final ozne = cizgi == ad || _yerlesikCizgi(cizgi) ? ad : '$ad · $cizgi';
  return switch (karsi) {
    'fiyat' =>
      yukari ? l.kosulCumleFiyatYukari(ozne) : l.kosulCumleFiyatAsagi(ozne),
    'cizgi' => yukari
        ? l.kosulCumleCizgiYukari(ozne, karsiCizgi ?? '')
        : l.kosulCumleCizgiAsagi(ozne, karsiCizgi ?? ''),
    _ => yukari
        ? l.kosulCumleEsikUstu(ozne, fmtNumFlex(esik ?? 0))
        : l.kosulCumleEsikAlti(ozne, fmtNumFlex(esik ?? 0)),
  };
}

bool _yerlesikCizgi(String c) =>
    const {'RSI', 'MACD', '%K', '%R', 'CCI', 'Kısa EMA'}.contains(c);

/// Bu adaya koşul alarmı sunulur mu: 0170 gösterge alarmıyla aynı kapsam
/// (günlük seri ve canlı fiyat aynı kaynaktan; altın ayarları ve TL döviz
/// hariç). Sunucu `gostergeAlarmKapsamindaMi` ile aynı karar.
/// Teknik analiz panelindeki göstergenin ([IndicatorId]) koşul alarmı
/// karşılığı; alarmı olmayan (Bollinger fiyat alarmında, ADX) `null`.
/// Saf (2026-12-01).
String? kosulYerlesikKarsiligi(String? indicatorId) => switch (indicatorId) {
      'rsi' => YerlesikKosul.rsi,
      'macd' => YerlesikKosul.macd,
      'stochastic' => YerlesikKosul.stochastic,
      'williams_r' => YerlesikKosul.williamsR,
      'cci' => YerlesikKosul.cci,
      'ema' => YerlesikKosul.emaKesisim,
      _ => null,
    };

bool kosulAlarmiSunulur(AlarmAdayi aday) =>
    FiyatKaynagi.gostergeAlarmiKapsamindaMi(aday.sembol);

/// Grafik yüzeyinin (tam ekran, katmanlı grafik) koşul alarmı adayı: varlık
/// detayındaki zille aynı karar (sözleşmeli varlıkta sembol yok, kapsam
/// [kosulAlarmiSunulur]); sunulmuyorsa `null`, gösterge satırında zil çıkmaz
/// (Ar-Ge 7 Ara #4). Fiyat varlığın kendi birimindedir; bilinmiyorsa ve
/// grafik TL değilse 0, akış fiyatsız sürer (uydurma yok).
AlarmAdayi? grafikKosulAdayi(Asset a, double canliBirim) {
  final sembol =
      a.type.sozlesmeli ? null : alarmSembolu(a.ticker, a.subCategory);
  if (sembol == null) return null;
  final aday = AlarmAdayi(
      sembol,
      a.name,
      a.currentPrice > 0
          ? a.currentPrice
          : (a.currency.trim().toUpperCase() == 'TRY' ? canliBirim : 0));
  return kosulAlarmiSunulur(aday) ? aday : null;
}
