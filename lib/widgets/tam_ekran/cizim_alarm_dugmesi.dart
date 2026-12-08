import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../demo/demo_modu.dart';
import '../../l10n/l10n.dart';
import '../../models/asset.dart';
import '../../models/grafik_cizimi.dart';
import '../../models/price_alert.dart';
import '../../models/seviye_alarmi.dart';
import '../../providers/auth_provider.dart';
import '../../providers/preferences_provider.dart'
    show premiumKilitliProvider, priceAlertLimitProvider;
import '../../providers/price_alert_provider.dart';
import '../../providers/premium_provider.dart'
    show premiumOzellikleriGorunurProvider;
import '../../providers/seviye_alarmi_provider.dart';
import '../../screens/paywall_screen.dart' show PaywallScreen;
import '../../services/alarm_siniri.dart';
import '../../services/cizim_alarmi.dart';
import '../../services/crash_reporter.dart';
import '../../services/ozellik_olcumu.dart';
import '../../theme/sandik.dart';
import '../../utils/tr_format.dart' show fiyatOndaligi;
import '../../utils/friendly_error.dart' show showAppError;
import '../alarm_kur_sheet.dart';
import '../cizgi_adi_sayfasi.dart';
import '../sandik_async_button.dart';
import '../sinir_uyarisi.dart' show alarmSiniriUyarisi;
import 'grafik_olcegi.dart';

/// Yatay grafikte seçili çizimin üstündeki "Alarm kur" düğmesi (0170).
///
/// ## Neden (yasin, 2026-10-29)
/// *"Gösterge ya da çizgiye değdiğinde push gelmesi yapılabilir mi?"* —
/// TradingView'in çizim araç çubuğundaki zil. İki yol:
/// - **Yatay çizgi / yatay ışın → normal fiyat alarmı** (ücretsiz, 20
///   alarm tavanı içinde). Var olan alarm sayfası çizginin fiyatıyla ön
///   dolu açılır ([alarmKurAkisi], `baslangicHedef`); yön güncel fiyattan
///   türer, kullanıcı kaydetmeden önce görür. Alarm sıradan bir fiyat
///   alarmıdır (Alarmlarım'da öyle görünür) ama çizgiye BAĞLIDIR
///   (2026-10-29, uçtan uca test: bağ yokken zil dolmuyor, ikinci dokunuş
///   ikinci alarm açıyor, çizgi silinince alarm ortada kalıyordu). Bağ
///   cihazda tutulur ([yatayAlarmBaglariProvider]): `price_alerts`'e çizim
///   kolonu eklemek eski build'lerin okuduğu tabloyu değiştirmek olurdu,
///   çizim zaten cihazda yaşıyor. Zil trend çizgisindeki gibi durum taşır
///   (ikinci dokunuş kaldırır); çizgi taşınınca hedef, silinince alarm
///   gider, geri al alarmı da geri getirir ([cizimAlarmlariniEsitle]).
/// - **Trend çizgisi / ışın → çizgi alarmı** (Premium, `cizim_alarmlari`).
///   Dokunuş kısa bir ad sayfası açar (ad isteğe bağlı, boşsa varlığın
///   adı; yasin 2026-10-29 "Çizgi alarmında isim verebilelim"), ikinci
///   dokunuş kaldırır (TradingView'deki gibi zil durum taşır). Çizim taşınınca/silinince alarm da taşınır/silinir
///   ([cizimAlarmlariniEsitle]).
///
/// Kutu (dikdörtgen) için alarm yok: "kutuya girince" ayrı bir soru.
///
/// ## Birim
/// Yalnız grafiğin birimi alarmın birimiyle aynıysa ([cizimAlarmSembolu]:
/// TL kote semboller) görünür; değilse düğme hiç çizilmez.
///
/// ## Paylaşım görseli
/// Bu düğme yalnız seçim çubuğunda yaşar; seçim çubuğu paylaşım kipinde
/// çizilmez (`tam_ekran_grafik_paylas_test`). Grafiğe alarm çizgisi
/// çizilmez — kişisel katman eklenmedi.
/// Grafiğin kısa bildirim satırı. [geriAl] verilirse satırda ≥44 pt
/// "Geri al" eylemi çıkar (Ar-Ge 8 Ara 22:06 #3: zilden kaldırma tek
/// dokunuş kalır, ama yanlış dokunuş geri alınabilir).
typedef CizimBildirimi = void Function(String metin, {VoidCallback? geriAl});

class CizimAlarmDugmesi extends ConsumerWidget {
  const CizimAlarmDugmesi({
    super.key,
    required this.cizim,
    required this.varlik,
    required this.ad,
    required this.canliBirim,
    required this.olcek,
    required this.kimlikVer,
    required this.bildir,
  });

  final GrafikCizimi cizim;
  final Asset varlik;

  /// Alarmda ve bildirimde okunan ad.
  final String ad;

  /// Grafiğin canlı birim fiyatı (yön ve birim denetimi).
  final double canliBirim;
  final GrafikOlcegi olcek;

  /// Çizimin kimliği yoksa verir, kaydeder ve döndürür.
  final String Function() kimlikVer;

  /// Grafiğin kısa bildirim satırı (yatay ekranda snackbar yerine).
  final CizimBildirimi bildir;

  /// Bu çizimde düğme görünür mü (seçim çubuğunun genişliği için de).
  static bool sunulur(WidgetRef ref, GrafikCizimi c, Asset varlik,
      double canliBirim) {
    if (cizimAlarmSembolu(varlik, canliBirim) == null) return false;
    if (c.tur.tekNokta) return true;
    if (c.tur == CizimTuru.trend || c.tur == CizimTuru.isin) {
      return ref.watch(premiumOzellikleriGorunurProvider);
    }
    return false;
  }

  CizimAlarmi? _mevcut(WidgetRef ref, String sembol) {
    final id = cizim.id;
    if (id == null) return null;
    return (ref.watch(cizimAlarmlariProvider).valueOrNull ?? const [])
        .where((a) => a.symbol == sembol && a.cizimId == id && a.isActive)
        .firstOrNull;
  }

  /// Yatay çizginin bağlı, hâlâ nöbetteki fiyat alarmı. Çalmış alarm
  /// zili doldurmaz: dokunuş yeni alarm kurar, bağ yenisine geçer.
  PriceAlert? _yatayMevcut(WidgetRef ref) {
    final id = cizim.id;
    if (id == null) return null;
    final bag = ref.watch(yatayAlarmBaglariProvider)[id];
    if (bag == null) return null;
    return (ref.watch(priceAlertsProvider).valueOrNull ?? const [])
        .where((a) => a.id == bag.alarmId && a.isActive)
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!sunulur(ref, cizim, varlik, canliBirim)) return const SizedBox.shrink();
    final sembol = cizimAlarmSembolu(varlik, canliBirim)!;
    final l10n = context.l10n;
    final c = context.c;
    final yatay = cizim.tur.tekNokta;
    final mevcut = yatay ? null : _mevcut(ref, sembol);
    final yatayMevcut = yatay ? _yatayMevcut(ref) : null;
    final aktif = mevcut != null || yatayMevcut != null;
    final kilitli = !yatay && ref.watch(premiumKilitliProvider);
    final etiket = aktif
        ? l10n.tegAlarmKaldir
        : kilitli
            ? l10n.tegAlarmKurPremium
            : l10n.tegAlarmKur;
    return Tooltip(
      message: etiket,
      // Etiket SandikAsyncTap'ten; ipucu ikinci kez okunmasın (ekran okuyucu
      // "Bu çizgiye alarm kur" iki kez okuyordu, e2e 2026-10-29).
      excludeFromSemantics: true,
      child: SandikAsyncTap(
        key: const ValueKey('tamEkranCizimAlarmi'),
        semanticLabel: etiket,
        onTap: () => yatay
            ? _yatay(context, ref, sembol, yatayMevcut)
            : _cizgi(context, ref, sembol, mevcut),
        child: SizedBox(
          width: SandikTouch.min,
          height: SandikTouch.min,
          child: Icon(
            aktif
                ? Icons.notifications_active_rounded
                : kilitli
                    ? Icons.lock_outline_rounded
                    : Icons.add_alert_outlined,
            color: aktif ? c.amberText : c.text90,
          ),
        ),
      ),
    );
  }

  Future<void> _yatay(BuildContext context, WidgetRef ref, String sembol,
      PriceAlert? mevcut) async {
    final l10n = context.l10n;
    final baglar = ref.read(yatayAlarmBaglariProvider.notifier);
    if (mevcut != null) {
      // Zil durum taşır (trend çizgisiyle aynı): ikinci dokunuş kaldırır.
      // Hedefi değiştirmek çizgiyi sürüklemektir; ayrı düzenleme sayfası
      // aynı işi ikinci yoldan yapardı.
      if (DemoModu.yazmaKapisi('alarm')) return;
      try {
        final id = cizim.id;
        final bagFiyat = id == null ? null : baglar.baglar[id]?.fiyat;
        // Geri al: aynı alarm yeni kayıtla kurulur ve çizgiye yeniden
        // bağlanır (Alarmlarım'ın `n.create` deseni). Zil geri al anında
        // ağaçtan çıkmış olabilir: okuyucu ve notifier'lar silmeden ÖNCE
        // alınır, `context.mounted` bakılır.
        final oku = ProviderScope.containerOf(context, listen: false).read;
        final n = ref.read(priceAlertsProvider.notifier);
        await n.delete(mevcut.id);
        if (id != null) baglar.coz(id);
        bildir(l10n.tegAlarmKaldirildi,
            geriAl: id == null
                ? null
                : () => _geriAl(context, ref, oku, () async {
                      final yeni = await n.create(mevcut);
                      baglar.bagla(id, yeni.id, bagFiyat ?? cizim.a.p);
                    }));
      } catch (e) {
        if (context.mounted) showAppError(context, e);
      }
      return;
    }
    // Kimlik sayfa açılmadan verilir: sayfa modal, kapanınca seçim aynı
    // çizimde ama `kimlikVer` seçili çizime bakar — beklemeden almak
    // güvenli. Vazgeçilirse kimlik yine de kalır; zararsız.
    final id = cizim.id ?? kimlikVer();
    final kurulan = await alarmKurAkisi(
      context,
      ref,
      sabit: AlarmAdayi(sembol, ad, canliBirim),
      baslangicHedef: cizim.a.p,
      odakla: false,
      // Yatay çizgiye de ad verilir (trend çizgisiyle aynı istek); ad
      // alarmın `label`'ına "varlık · ad" olarak girer.
      cizgiAdi: true,
    );
    if (kurulan == null) return;
    baglar.bagla(id, kurulan.id, cizim.a.p);
    OzellikOlcumu.say(Ozellik.yatayCizgiAlarm);
  }

  /// "Geri al": alarm yeniden AKTİF olur, tavana uyar (Alarmlarım'ın geri
  /// al kuralı, 2026-11-12); tavan doluysa ortak uyarı açılır, başka hata
  /// Crashlytics'e gider (satır kapandı, söyleyecek yer yok).
  Future<void> _geriAl(BuildContext context, WidgetRef ref, AlarmOkuyucu oku,
      Future<void> Function() yaz) async {
    try {
      await alarmYazimiTavanliOku(oku, yaz);
    } catch (e, st) {
      if (alarmSiniriHatasiMi(e)) {
        if (context.mounted) {
          alarmSiniriUyarisi(context, ref, oku(priceAlertLimitProvider));
        }
      } else {
        CrashReporter.report(e, st, reason: 'cizimAlarmi.zilGeriAl');
      }
    }
  }

  Future<void> _cizgi(BuildContext context, WidgetRef ref, String sembol,
      CizimAlarmi? mevcut) async {
    final l10n = context.l10n;
    if (DemoModu.yazmaKapisi('alarm')) return;
    final n = ref.read(cizimAlarmlariProvider.notifier);
    try {
      if (mevcut != null) {
        // Zil durum taşır: ikinci dokunuş kaldırır.
        final oku = ProviderScope.containerOf(context, listen: false).read;
        await n.delete(mevcut.id);
        bildir(l10n.tegAlarmKaldirildi,
            geriAl: () =>
                _geriAl(context, ref, oku, () async => n.create(mevcut)));
        return;
      }
      // Çizgi önce doğrulanır (Ar-Ge 7 Ara 12:05 #5): ücretsiz kullanıcı
      // Premium'u alıp ilk işinde "çizgi bitti" engeline çarpmasın; paywall
      // yalnız kurulabilir çizgide açılır.
      final simdi = DateTime.now();
      final sonuc = cizimAlarmDogrusu(cizim,
          indeks: olcek.zamanIndeksi,
          aralikMs: olcek.aralikMs,
          simdiMs: simdi.millisecondsSinceEpoch);
      final d = sonuc?.dogru;
      if (d == null) {
        bildir(switch (sonuc?.engel) {
          CizimAlarmEngeli.bitti => l10n.tegAlarmBitti,
          CizimAlarmEngeli.gecersiz => l10n.tegAlarmGecersiz,
          _ => l10n.tegAlarmYonsuz,
        });
        return;
      }
      if (ref.read(premiumKilitliProvider)) {
        // Satın alındıysa kurulum aynı dokunuşla sürer (Ar-Ge 22 Kas
        // 12:03 #4); `aldi` doğrudan sinyal, sağlayıcı akıştan geç
        // güncellenebilir (`sinirUyarisi` kuralı).
        final aldi = await PaywallScreen.show(context, source: 'cizim_alarmi');
        if (!context.mounted) return;
        if (aldi != true && ref.read(premiumKilitliProvider)) return;
      }
      if (await alarmSiniriDoluysaUyar(context, ref)) return;
      if (!context.mounted) return;
      final me = ref.read(authProvider).valueOrNull;
      if (me == null) return;
      final id = cizim.id ?? kimlikVer();
      final yon = SeviyeYon.fiyattan(guncel: canliBirim, seviye: d.p1);
      // Ad sayfası (yasin 2026-10-29: "Çizgi alarmında isim verebilelim").
      // Ad isteğe bağlı: boş bırakılırsa alarm bugünkü gibi varlığın adıyla
      // kurulur. Yazma sayfanın düğmesinde koşar; hata sayfada söylenir.
      var kuruldu = false;
      var tavanDolu = false;
      var verilenAd = '';
      await showCizgiAdiSayfasi(
        context,
        baslik: l10n.cizgiAlarmiBaslik,
        dugme: l10n.setAlert,
        kaydet: (isim) async {
          // Ad sayfası açıkken tavan dolmuş olabilir: yazmadan hemen önce
          // yeniden sayılır, sunucu reddi de aynı uyarıya bağlanır.
          try {
            await alarmYazimiTavanli(
                ref,
                () => n.create(CizimAlarmi(
                      id: '',
                      userId: me.id,
                      symbol: sembol,
                      label: cizgiAlarmEtiketi(ad, isim),
                      cizimId: id,
                      cizimImzasi: cizimImzasi(cizim),
                      t1: d.t1,
                      p1: d.p1,
                      t2: d.t2,
                      p2: d.p2,
                      uzanir: d.uzanir,
                      yon: yon,
                      createdAt: simdi,
                    )));
          } on AlarmSiniriDolu {
            tavanDolu = true;
            rethrow; // Sayfa ✓'siz kapanır (CizgiAdiSayfasi).
          }
          kuruldu = true;
          verilenAd = cizgiEtiketiniAyir(cizgiAlarmEtiketi(ad, isim)).isim ?? '';
        },
      );
      if (tavanDolu) {
        if (context.mounted) {
          alarmSiniriUyarisi(context, ref, ref.read(priceAlertLimitProvider));
        }
        return;
      }
      if (!kuruldu) return;
      OzellikOlcumu.say(Ozellik.cizimAlarm);
      // Onay adı söyler (e2e 2026-10-29): kullanıcı hangi çizgiyi
      // kurduğunu okur. Adsızda eski metin birebir.
      bildir(verilenAd.isEmpty
          ? switch (yon) {
              SeviyeYon.yukari => l10n.tegAlarmKurulduUst,
              SeviyeYon.asagi => l10n.tegAlarmKurulduAlt,
              SeviyeYon.herIkisi => l10n.tegAlarmKurulduIkisi,
            }
          : switch (yon) {
              SeviyeYon.yukari => l10n.tegAdliAlarmKurulduUst(verilenAd),
              SeviyeYon.asagi => l10n.tegAdliAlarmKurulduAlt(verilenAd),
              SeviyeYon.herIkisi => l10n.tegAdliAlarmKurulduIkisi(verilenAd),
            });
    } catch (e) {
      if (context.mounted) showAppError(context, e);
    }
  }
}

/// Alarmlı çizginin adı, çizginin sağ ucunda küçük yazı (yasin
/// 2026-10-29: "Çizgi alarmında isim verebilelim"). Ad yoksa (eski ya da
/// adsız alarm) hiçbir şey çizilmez; grafik birebir eskisi.
///
/// ## Neden boyacıda değil, ayrı katman
/// Alarm kişisel veridir ve paylaşım görseline girmez
/// (`tam_ekran_grafik_paylas_test`). Ekran bu katmanı yalnız paylaşım kipi
/// kapalıyken koyar; boyacı alarm bilmez. Dokunuşları geçirir (çizimi
/// seçmek/taşımak altındaki grafiğin işi).
///
/// Konum: trend/ışın çizgisinde görünen sağ uç (ışın alan kenarına kadar),
/// yatay çizgide alanın sağ kenarı; yazı çizginin hemen üstünde, ucun
/// soluna hizalı. Uç alanın dışındaysa çizilmez (kenara sıkıştırılmış ad
/// başka bir yeri gösteriyor sanılırdı).
class CizimAlarmAdlari extends ConsumerWidget {
  const CizimAlarmAdlari({
    super.key,
    required this.cizimler,
    required this.olcek,
    required this.alan,
    required this.varlik,
    required this.canliBirim,
    required this.renk,
  });

  final List<GrafikCizimi> cizimler;
  final GrafikOlcegi olcek;

  /// Çizim alanı (fiyat ve zaman ekseni hariç).
  final Size alan;
  final Asset varlik;
  final double canliBirim;

  /// Çizimlerin rengi — ad aynı renkte, hangi çizgiye ait olduğu belli olsun.
  final Color renk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sembol = cizimAlarmSembolu(varlik, canliBirim);
    if (sembol == null) return const SizedBox.shrink();
    final adlar = <String, String>{};
    for (final a in ref.watch(cizimAlarmlariProvider).valueOrNull ??
        const <CizimAlarmi>[]) {
      if (a.symbol != sembol || !a.isActive) continue;
      final isim = cizgiEtiketiniAyir(a.label).isim;
      if (isim != null) adlar[a.cizimId] = isim;
    }
    final fiyat = ref.watch(priceAlertsProvider).valueOrNull ?? const [];
    for (final e in ref.watch(yatayAlarmBaglariProvider).entries) {
      final a = fiyat.where((x) => x.id == e.value.alarmId).firstOrNull;
      if (a == null || a.symbol != sembol || !a.isActive) continue;
      final isim = cizgiEtiketiniAyir(a.label).isim;
      if (isim != null) adlar[e.key] = isim;
    }
    if (adlar.isEmpty) return const SizedBox.shrink();
    final stil = context.t.labelSmall
        ?.copyWith(color: renk, fontWeight: FontWeight.w600);
    final zemin = context.c.background;
    final yazilar = <Widget>[];
    for (final c in cizimler) {
      final isim = c.id == null ? null : adlar[c.id];
      if (isim == null) continue;
      final a = olcek.ekranda(c.a);
      final Offset uc = switch (c.tur) {
        CizimTuru.yatay || CizimTuru.yatayIsin => Offset(alan.width, a.dy),
        CizimTuru.isin when c.b != null =>
          isinUcu(a, olcek.ekranda(c.b!), alan),
        _ when c.b != null => olcek.ekranda(c.b!),
        _ => a,
      };
      if (uc.dx < 0 || uc.dx > alan.width || uc.dy < 0 || uc.dy > alan.height) {
        continue;
      }
      yazilar.add(Positioned(
        right: alan.width - uc.dx + SandikSpace.xs,
        bottom: alan.height - uc.dy + SandikSpace.xxs,
        // Zemin (e2e 2026-10-29): mumların üstünde ad okunmuyordu. Grafik
        // zemininden yarı saydam hap; çizgi rengi yazıda kalır.
        child: Container(
          constraints: BoxConstraints(maxWidth: alan.width / 2),
          padding: const EdgeInsets.symmetric(
              horizontal: SandikSpace.xs, vertical: SandikSpace.xxs),
          decoration: BoxDecoration(
            color: zemin.withValues(alpha: 0.85),
            borderRadius: SandikRadius.smAll,
          ),
          child: Text(isim,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: stil),
        ),
      ));
    }
    return IgnorePointer(
      child: SizedBox.fromSize(
        size: alan,
        child: Stack(clipBehavior: Clip.hardEdge, children: yazilar),
      ),
    );
  }
}

/// Çizimle birlikte silinen alarmların geri al için saklandığı yer —
/// yatay grafik ekranı açık kaldıkça yaşar (ekranın geri al geçmişi de öyle).
///
/// ## Neden (uçtan uca test, 2026-10-29)
/// "Bu grafikteki tüm çizimleri sil" çizgi alarmını da siliyordu (doğru)
/// ama "Geri al" yalnız çizimleri getiriyordu; bildirim "geri al ile geri
/// getirebilirsin" diyordu. Silinen satır burada çizim kimliğiyle durur;
/// çizim geri gelince ([cizimAlarmlariniEsitle]) alarm yeniden kurulur.
/// Geri al çizimi aynı kimlikle döndürdüğü için eşleme kimlik üzerinden.
///
/// Yalnız NÖBETTEKİ alarm geri gelir: çalmış satır geçmiştir, yeniden
/// kurmak kullanıcının istemediği bir nöbet açardı.
class CizimAlarmCopu {
  /// Trend/ışın alarmları (`cizim_alarmlari`), çizim kimliğine göre.
  final Map<String, CizimAlarmi> cizgi = {};

  /// Yatay çizgi fiyat alarmları (`price_alerts`), çizim kimliğine göre.
  final Map<String, PriceAlert> yatay = {};

  /// Eşitlemeler sırayla koşar: "sil" ardından hızlı "geri al" iki eşitlemeyi
  /// üst üste başlatır; ikincisi birincinin silmesini görmeden bakarsa alarm
  /// ne silinmiş ne geri gelmiş sayılır ve kaybolurdu.
  Future<void> _sira = Future.value();

  Future<void> sirala(Future<void> Function() isle) {
    final f = _sira.then((_) => isle());
    _sira = f.catchError((_) {});
    return f;
  }
}

/// Çizimler değişti (taşındı, silindi, geri alındı): bu sembolün çizgi
/// alarmlarını ve yatay çizgi fiyat alarmlarını çizimlerle eşitler.
///
/// - Çizimi artık olmayan alarm silinir (kullanıcı çizgiyi sildi); nöbetteyse
///   [cop]'a konur.
/// - [cop]'taki alarmın çizimi geri geldiyse (geri al) alarm yeniden kurulur.
/// - Çizimi taşınmış etkin alarm yeni doğruya geçer; yeni doğru alarm
///   kuramıyorsa (çizgi geçmişte bitti) silinir ve [bildir] söyler. Yatay
///   çizgide hedef çizginin yeni fiyatına, yön güncel fiyata göre geçer.
/// - Çalmış (kapanmış) alarmın çizimi taşındıysa dokunulmaz: liste geçmişi.
///
/// Notifier'lar çağrı anında alınır: sıradaki eşitleme ekran kapandıktan
/// sonra koşabilir, o zaman `ref` artık okunamaz. Aynı nedenle tavan sayımı
/// [oku] ile yapılır (ekran `ProviderScope.containerOf(...).read` geçirir);
/// verilmezse `ref.read` (ekran açıkken eşdeğer).
///
/// Geri al ve ücretsiz alarm tavanı (yasin 2026-11-12, "sonsuz alarm"):
/// geri gelen alarm da bir alarmı AKTİF yapan yazmadır, diğer bütün
/// yollarla aynı karara uyar ([alarmYazimiTavanliOku]). Eskiden "az önce
/// silindi, tavanı aşmaz" diye bakılmıyordu; çizgiyi sil → başka alarm kur
/// → geri al döngüsü sınırsız alarm açıyordu. Tavan doluysa ÇİZGİ geri
/// gelir (çizim kullanıcınındır, alarm kuralına rehin edilmez) ama alarmı
/// gelmez, zil boş kalır; [tavanDolu] bir kez çağrılır ve ekran ortak
/// sınır uyarısını (Premium yolu dahil) gösterir. Çöpteki kayıt düşer:
/// sonraki eşitleme alarmı sessizce geri getirmez, kullanıcı zile yeniden
/// dokunarak kurar (o yol da aynı tavana bakar).
///
/// Arka planda koşar; hata Crashlytics'e gider, çizim kaydını durdurmaz.
Future<void> cizimAlarmlariniEsitle(
  WidgetRef ref, {
  required Asset varlik,
  required double canliBirim,
  required List<GrafikCizimi> cizimler,
  required GrafikOlcegi? olcek,
  required void Function(String metin) bildir,
  required AppLocalizations l10n,
  CizimAlarmCopu? cop,
  AlarmOkuyucu? oku,
  void Function()? tavanDolu,
}) {
  final sembol = cizimAlarmSembolu(varlik, canliBirim);
  if (sembol == null) return Future.value();
  final okuyucu = oku ?? ref.read;
  final cizgiN = ref.read(cizimAlarmlariProvider.notifier);
  final fiyatN = ref.read(priceAlertsProvider.notifier);
  final bagN = ref.read(yatayAlarmBaglariProvider.notifier);
  Future<void> isle() => _esitle(
        sembol: sembol,
        canliBirim: canliBirim,
        cizimler: cizimler,
        olcek: olcek,
        bildir: bildir,
        l10n: l10n,
        cop: cop,
        cizgiN: cizgiN,
        fiyatN: fiyatN,
        bagN: bagN,
        oku: okuyucu,
        tavanDolu: tavanDolu,
      );
  return cop == null ? isle() : cop.sirala(isle);
}

Future<void> _esitle({
  required String sembol,
  required double canliBirim,
  required List<GrafikCizimi> cizimler,
  required GrafikOlcegi? olcek,
  required void Function(String metin) bildir,
  required AppLocalizations l10n,
  required CizimAlarmCopu? cop,
  required CizimAlarmlariNotifier cizgiN,
  required PriceAlertsNotifier fiyatN,
  required YatayAlarmBaglariNotifier bagN,
  required AlarmOkuyucu oku,
  required void Function()? tavanDolu,
}) async {
  final cizimIle = {
    for (final c in cizimler)
      if (c.id != null) c.id!: c,
  };
  var silinen = 0;
  var gelen = 0;
  var tavanaTakilan = 0;
  var eskiYerde = false;

  // Geri gelen alarmın yazması: tavan doluysa (istemci sayımı ya da
  // sunucunun 0181 reddi) `false`, alarm kurulmaz.
  Future<bool> tavanli(Future<void> Function() yaz) async {
    try {
      await alarmYazimiTavanliOku(oku, yaz);
      return true;
    } on AlarmSiniriDolu {
      tavanaTakilan += 1;
      return false;
    }
  }

  CizimDogrusu? dogru(GrafikCizimi c) => olcek == null
      ? null
      : cizimAlarmDogrusu(c,
              indeks: olcek.zamanIndeksi,
              aralikMs: olcek.aralikMs,
              simdiMs: DateTime.now().millisecondsSinceEpoch)
          ?.dogru;

  // ── Trend / ışın alarmları ──────────────────────────────────────────
  for (final a in [
    for (final x in cizgiN.liste)
      if (x.symbol == sembol) x,
  ]) {
    final c = cizimIle[a.cizimId];
    try {
      if (c == null) {
        await cizgiN.delete(a.id);
        if (a.isActive) {
          silinen += 1;
          cop?.cizgi[a.cizimId] = a;
        }
        continue;
      }
      if (!a.isActive || olcek == null || cizimImzasi(c) == a.cizimImzasi) {
        continue;
      }
      final d = dogru(c);
      if (d == null) {
        await cizgiN.delete(a.id);
        silinen += 1;
        continue;
      }
      await cizgiN.tasi(a.id, _cizgiAlarmi(a, c, d, canliBirim));
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'cizimAlarmi.esitle');
      // Premium bitince taşıma RLS'e takılır, çizgi yeni yerinde alarm eski
      // seviyede kalır: kişi görmediği bir seviyede bildirim alırdı. Sessiz
      // kalmaz; alarm silinmez (silme serbest, kurduğu şey elinden alınmaz).
      if (alarmYazimiRlsReddiMi(e) || oku(premiumKilitliProvider)) {
        eskiYerde = true;
      }
    }
  }
  // Geri al: çizimi dönen alarm yeniden kurulur. Ölçek yoksa (grafik
  // yüklenmedi) silinen doğru aynen yazılır — çizim aynı çizim.
  if (cop != null) {
    for (final e in cop.cizgi.entries.toList()) {
      final c = cizimIle[e.key];
      if (c == null) continue;
      cop.cizgi.remove(e.key);
      if (cizgiN.liste.any((x) => x.symbol == sembol && x.cizimId == e.key)) {
        continue;
      }
      final eski = e.value;
      final d = olcek == null
          ? (t1: eski.t1, p1: eski.p1, t2: eski.t2, p2: eski.p2, uzanir: eski.uzanir)
          : dogru(c);
      if (d == null) continue; // Çizgi bu arada geçmişte bitti.
      try {
        if (await tavanli(() => cizgiN.create(_cizgiAlarmi(
            eski, c, d, canliBirim,
            id: '', createdAt: DateTime.now())))) {
          gelen += 1;
        }
      } catch (e, st) {
        CrashReporter.report(e, st, reason: 'cizimAlarmi.geriAl');
      }
    }
  }

  // ── Yatay çizgi fiyat alarmları ─────────────────────────────────────
  await bagN.yuklendi;
  // Liste gelmeden "alarm yok" denmez: bağ yanlışlıkla çözülür, geri al
  // eşleşmesi kaybolurdu.
  if (fiyatN.yuklendi) {
    for (final e in bagN.baglar.entries.toList()) {
      final alarm =
          fiyatN.liste.where((a) => a.id == e.value.alarmId).firstOrNull;
      if (alarm == null) {
        // Alarmlarım'dan silinmiş: bağ da gider (zil boşalır).
        bagN.coz(e.key);
        continue;
      }
      if (alarm.symbol != sembol) continue;
      final c = cizimIle[e.key];
      try {
        if (c == null) {
          await fiyatN.delete(alarm.id);
          bagN.coz(e.key);
          if (alarm.isActive) {
            silinen += 1;
            cop?.yatay[e.key] = alarm;
          }
          continue;
        }
        if (!alarm.isActive || c.a.p == e.value.fiyat) continue;
        // Çizgi taşındı: alarm aynı satırda yeni seviyeye geçer.
        await fiyatN.hedefiGuncelle(
            alarm.id,
            _hedefFiyati(c.a.p),
            PriceAlert.suggestDirection(
                currentPrice: canliBirim, targetPrice: c.a.p));
        bagN.bagla(e.key, alarm.id, c.a.p);
      } catch (e, st) {
        CrashReporter.report(e, st, reason: 'cizimAlarmi.yatayEsitle');
      }
    }
    if (cop != null) {
      for (final e in cop.yatay.entries.toList()) {
        final c = cizimIle[e.key];
        if (c == null) continue;
        cop.yatay.remove(e.key);
        if (bagN.baglar.containsKey(e.key)) continue;
        final eski = e.value;
        try {
          // Tavan [tavanli] içinde: arada başka alarm kurulduysa geri al
          // tavanı aşardı (bkz. [cizimAlarmlariniEsitle]). Sunucu (0181)
          // yalnız aktif cihazı iOS olan ücretsiz hesapta keser; Android
          // build'inde paywall henüz açık değil (RevenueCat anahtarı yok),
          // sunucu orada keserse istemcide sınırsız olan canlı kullanıcı
          // duvara çarpar. Bu yüzden karar burada da verilir.
          PriceAlert? yeni;
          final kuruldu = await tavanli(() async {
            yeni = await fiyatN.create(PriceAlert(
              id: '',
              userId: eski.userId,
              symbol: eski.symbol,
              label: eski.label,
              targetPrice: _hedefFiyati(c.a.p),
              direction: PriceAlert.suggestDirection(
                  currentPrice: canliBirim, targetPrice: c.a.p),
              enabled: true,
              createdAt: DateTime.now(),
            ));
          });
          if (!kuruldu) continue;
          bagN.bagla(e.key, yeni!.id, c.a.p);
          gelen += 1;
        } catch (e, st) {
          CrashReporter.report(e, st, reason: 'cizimAlarmi.yatayGeriAl');
        }
      }
    }
  }
  if (silinen > 0) bildir(l10n.tegAlarmSilindi);
  if (gelen > 0) bildir(l10n.tegAlarmGeriGeldi);
  if (tavanaTakilan > 0) tavanDolu?.call();
  if (eskiYerde) bildir(l10n.tegAlarmEskiYerde);
}

CizimAlarmi _cizgiAlarmi(
        CizimAlarmi a, GrafikCizimi c, CizimDogrusu d, double canliBirim,
        {String? id, DateTime? createdAt}) =>
    CizimAlarmi(
      id: id ?? a.id,
      userId: a.userId,
      symbol: a.symbol,
      label: a.label,
      cizimId: a.cizimId,
      cizimImzasi: cizimImzasi(c),
      t1: d.t1,
      p1: d.p1,
      t2: d.t2,
      p2: d.p2,
      uzanir: d.uzanir,
      yon: SeviyeYon.fiyattan(guncel: canliBirim, seviye: d.p1),
      createdAt: createdAt ?? a.createdAt,
    );

/// Sürüklenen çizginin fiyatı ekran pikselinden gelir (247,9144963791);
/// alarm sayfasıyla kurulan hedef ise birim fiyat hanesine yuvarlıdır
/// (247,91). Taşıma ve geri al da aynı haneyi yazar ki Alarmlarım'daki
/// hedef ile sunucudaki değer aynı olsun (e2e 2026-10-29). Bağdaki çizgi
/// fiyatı ham kalır: "çizgi taşındı mı" karşılaştırması onunla yapılır.
double _hedefFiyati(double p) {
  final k = math.pow(10, fiyatOndaligi(p)).toDouble();
  return (p * k).round() / k;
}
