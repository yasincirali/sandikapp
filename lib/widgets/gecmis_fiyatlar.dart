import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../models/asset.dart';
import '../models/gecmis_fiyatlar.dart';
import '../providers/preferences_provider.dart' show premiumKilitliProvider;
import '../providers/premium_provider.dart'
    show premiumOzellikleriGorunurProvider;
import '../theme/sandik.dart';
import '../utils/tr_format.dart';
import '../services/ozellik_olcumu.dart';
import 'para_akisi_karti.dart' show KilitSatiri;

/// Grafiğin altındaki "Tablo olarak gör" satırı → seçili dönemin gün sonu
/// kapanışları alt sayfada (Premium, 2026-11-10).
///
/// ## Neden ortak bileşen
/// Grafik iki yüzeyde var: portföy varlık detayı (`asset_detail_screen`) ve
/// varlık sayfası (`varlik_sayfasi`). Satır ve sayfa bir kez yazılır, iki
/// kabuk kendi elindeki seriyi ve fiyat biçimini verir — "aynı varlık sayfası
/// iki kez yazılmış" hatası (Sadeleştirme 2 madde 6) burada tekrarlanmasın.
///
/// ## Veri
/// [seri] grafiğin şu an çizdiği seçili dönem serisidir; yeni istek yok.
/// Satırlar dokunuşta bir kez hesaplanır ([gunlukKapanislar], saf), `build`
/// içinde değil.
///
/// ## GÜNLÜK dönemde satır yok (karar)
/// Gün içi seri 5 dakikalık ve tek (ya da birkaç) günü kapsar: gün sonu
/// tablosu bir-iki satır olurdu, "geçmiş fiyatlar" diye açılan sayfada boşluk
/// gibi okunur. Gün içinde başka dönemlerin serisinden kapanış ödünç almak
/// da tablo ile grafiği ayrıştırırdı (tek kaynak). Bu yüzden [gunIci]
/// iken satır çizilmez; kullanıcı 1H ve üstünde görür.
///
/// ## Premium kilidi — mevcut desen
/// Temettü verimi / yıllık getiri / kur ayrışması satırlarıyla aynı:
/// `premiumOzellikleriGorunurProvider` false (paywall kapalı, admin değil)
/// → hiçbir şey; `premiumKilitliProvider` → aynı yerde [KilitSatiri]
/// (kaynak `gecmis_fiyatlar`, paywall rapor kartıyla açılır); aksi halde
/// açık satır. Paywall kapalıyken canlı kullanıcının ekranı birebir eskisi.
///
/// ## Kilit satırı yarım sonuçla (Ar-Ge 15 Kas #3)
/// Ücretsiz kullanıcı aynı seriden "1 yıl · 248 kapanış · en yüksek 14 Ağu
/// · tablo Premium'da" görür: sayı ve tarih açık, fiyatlar kilitli (diğer
/// kilitlerin yarım sonuç deseni). Seri kapanış vermezse eski metin.
///
/// ## İşlem günleri (Ar-Ge 15 Kas #1)
/// [lotlar] verilirse (portföy varlık detayı) tablo satırında kullanıcının
/// alış/satış günü etiketlenir ve sayfa başında "Son alışın … · o günden
/// beri …" yazar. Eşleştirme saf ([islemGunleri], [sonAlistanBeri]) ve
/// dokunuşta bir kez; varlık sayfasında lot yok, tablo eskisi gibi.
class GecmisFiyatlarSatiri extends ConsumerWidget {
  const GecmisFiyatlarSatiri({
    super.key,
    required this.seri,
    required this.bicim,
    required this.donemEtiketi,
    this.gunIci = false,
    this.lotlar = const [],
  });

  /// Grafiğin seçili dönem serisi (epoch ms → birim fiyat).
  final Map<int, double> seri;

  /// Ekrandaki büyük fiyatın biçimi: tablo aynı hane ve simgeyle yazar.
  final NumberFormat bicim;

  /// Sayfanın alt satırındaki dönem adı ("1 yıl").
  final String donemEtiketi;

  final bool gunIci;

  /// Bu varlığın lotları (alım/satım defteri). Boşsa işlem etiketi yok.
  final List<Asset> lotlar;

  /// Kilit özeti seri başına bir kez ([kilitOzeti]); `build` her
  /// yeniden çizimde seriyi gezmesin. Seri haritası dönem değişince yeni
  /// nesne, Expando eskisini kendiliğinden bırakır.
  static final _kilitOzetleri = Expando<_KilitOzeti>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (gunIci || seri.length < 2) return const SizedBox.shrink();
    if (!ref.watch(premiumOzellikleriGorunurProvider)) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    if (ref.watch(premiumKilitliProvider)) {
      final ozet =
          (_kilitOzetleri[seri] ??= _KilitOzeti(kilitOzeti(seri))).deger;
      return KilitSatiri(
        metin: ozet == null
            ? l.gecmisFiyatlarKilitli
            : l.gecmisFiyatlarKilitliOzet(
                donemEtiketi,
                '${ozet.sayi}',
                fmtGunAy(ozet.enYuksekGun,
                    dil: context.tarihDili, kisa: true)),
        kaynak: 'gecmis_fiyatlar',
        ozellik: 'gecmis_fiyatlar',
        kilitEtiketi: l.goalDateLockedLabel,
      );
    }
    final c = context.c;
    return SandikTappable(
      onTap: () => _ac(context),
      semanticLabel: l.gecmisFiyatlarSatiri,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: SandikTouch.min),
        child: Row(
          children: [
            Icon(Icons.table_rows_outlined,
                size: SandikSpace.md, color: c.text58),
            const SizedBox(width: SandikSpace.sm),
            Expanded(
              child: Text(l.gecmisFiyatlarSatiri,
                  style: context.t.bodySmall
                      ?.copyWith(color: c.text90, fontWeight: FontWeight.w600)),
            ),
            Icon(Icons.chevron_right_rounded,
                size: SandikSpace.lgs, color: c.text58),
          ],
        ),
      ),
    );
  }

  void _ac(BuildContext context) {
    final tablo = gunlukKapanisTablosu(seri);
    if (tablo.tum.isEmpty) return;
    // Ölçüm sayfa açılınca (Ar-Ge 8 Ara iç 1): satır çizilince saymak
    // Premium kullanıcıyı detayı açtığı her gün "kullandı" gösteriyordu.
    OzellikOlcumu.say(Ozellik.gecmisFiyatlar);
    final satirlar = tablo.satirlar;
    final haftalik = tablo.haftalik;
    final islemler = islemGunleri(lotlar);
    final sonAlis = sonAlistanBeri(tablo.tum, islemler, haftalik: haftalik);
    final l = context.l10n;
    final ozet = sonAlis == null
        ? null
        : l.gecmisFiyatlarSonAlis(
            fmtGunAy(sonAlis.gun, dil: context.tarihDili, kisa: true),
            // |x| < 0,05 düz "%0,0" (en zor gün "o günden beri" kuralı).
            sonAlis.pct.abs() < 0.05
                ? fmtPct(0, digits: 1)
                : fmtPctIsaretli(sonAlis.pct, digits: 1));
    showSandikSheet<void>(
      context: context,
      baslik: l.gecmisFiyatlarBaslik,
      altMetin: _altMetin(l, tablo),
      builder: (_) => GecmisFiyatlarTablosu(
        satirlar: satirlar,
        haftalik: haftalik,
        bicim: bicim,
        islemler: islemler,
        ozet: ozet,
      ),
    );
  }
}

extension on GecmisFiyatlarSatiri {
  /// Kesilmişse "son N" (dönemin tamamı değil), haftalıkta "haftalık"
  /// (Ar-Ge 8 Ara #1, #3). Kesilmemiş günlük metin eskisi gibi.
  String _altMetin(AppLocalizations l, KapanisTablosu t) {
    final n = '${t.satirlar.length}';
    if (t.haftalik) {
      return t.kesildi
          ? l.gecmisFiyatlarAltMetinSonHaftalik(this.donemEtiketi, n)
          : l.gecmisFiyatlarAltMetinHaftalik(this.donemEtiketi, n);
    }
    return t.kesildi
        ? l.gecmisFiyatlarAltMetinSon(this.donemEtiketi, n)
        : l.gecmisFiyatlarAltMetin(this.donemEtiketi, n);
  }
}

/// [kilitOzeti] sonucu `null` da olabilir; Expando null tutamadığı için
/// sarmalanır.
class _KilitOzeti {
  const _KilitOzeti(this.deger);
  final ({int sayi, DateTime enYuksekGun})? deger;
}

/// Sayfanın gövdesi: sütun başlıkları, satırlar (en yeni üstte), dipnot.
///
/// Yön yalnız renkle verilmez: ok ikonu + işaretli yüzde (`fmtPctIsaretli`),
/// ekran okuyucu satırı tek cümle okur ("… önceki kapanışa göre %1,20 artış").
class GecmisFiyatlarTablosu extends StatelessWidget {
  const GecmisFiyatlarTablosu({
    super.key,
    required this.satirlar,
    required this.bicim,
    this.islemler = const {},
    this.ozet,
    this.haftalik = false,
  });

  /// Satırlar haftalık: tarih hafta aralığı, dipnot ve okunuş "hafta" der.
  final bool haftalik;

  final List<GunlukKapanis> satirlar;
  final NumberFormat bicim;

  /// Gün → kullanıcının o günkü alım/satımı ([islemGunleri]).
  final Map<DateTime, GunIslemi> islemler;

  /// Sütun başlıklarının üstündeki tek satır ("Son alışın …"); yoksa yok.
  final String? ozet;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.c;
    final yatay = SandikSpace.screenH(context);
    final baslikStili = context.t.labelSmall?.copyWith(color: c.text58);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ozet != null)
          Padding(
            padding: EdgeInsets.fromLTRB(yatay, SandikSpace.md, yatay, 0),
            child: Text(ozet!,
                style: context.t.bodyMedium?.copyWith(color: c.text90)),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(yatay, SandikSpace.md, yatay, 0),
          child: ExcludeSemantics(
            child: _SatirDuzeni(
              tarih: Text(l.gecmisFiyatlarTarih, style: baslikStili),
              kapanis: Text(l.gecmisFiyatlarKapanis, style: baslikStili),
              degisim: Text(l.gecmisFiyatlarDegisim, style: baslikStili),
            ),
          ),
        ),
        Divider(height: SandikSpace.md, color: c.hairline),
        // Dipnot listenin SON öğesi (Ar-Ge 15 Kas #1): sabit kalsaydı başa
        // eklenen "Son alışın …" satırıyla birlikte yazı ×2'de sayfanın
        // sabit kısmı listeye yer bırakmıyor, Column taşıyordu. Dipnot
        // tablonun sonunu açıklar; sonunda okunması yeterli.
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            padding: EdgeInsets.symmetric(horizontal: yatay),
            itemCount: satirlar.length + 1,
            separatorBuilder: (context, i) => i == satirlar.length - 1
                ? const SizedBox.shrink()
                : Divider(height: SandikSpace.xxs, color: c.hairline),
            itemBuilder: (context, i) => i == satirlar.length
                ? Padding(
                    padding: const EdgeInsets.only(
                        top: SandikSpace.sm, bottom: SandikSpace.lg),
                    child: Text(
                        haftalik
                            ? l.gecmisFiyatlarDipnotHaftalik
                            : l.gecmisFiyatlarDipnot,
                        style: context.t.bodySmall?.copyWith(color: c.text58)),
                  )
                : _KapanisSatiri(
                    satir: satirlar[i],
                    bicim: bicim,
                    haftalik: haftalik,
                    islem: haftalik
                        ? _haftaIslemi(islemler, satirlar[i].gun)
                        : islemler[satirlar[i].gun]),
          ),
        ),
      ],
    );
  }
}

/// Haftalık satırda o haftanın (pzt-paz) alım/satımları tek etikette
/// toplanır: alış günü satırın tarihi (pazartesi) olmayabilir, etiket
/// kaybolmasın. Hafta içinde işlem yoksa `null`.
GunIslemi? _haftaIslemi(Map<DateTime, GunIslemi> islemler, DateTime gun) {
  if (islemler.isEmpty) return null;
  final h = haftaBasi(gun);
  var alis = 0.0, satis = 0.0;
  GunIslemi? ornek;
  for (var d = 0; d < 7; d++) {
    final i = islemler[DateTime(h.year, h.month, h.day + d)];
    if (i == null) continue;
    alis += i.alisMiktar;
    satis += i.satisMiktar;
    ornek ??= i;
  }
  return ornek == null
      ? null
      : GunIslemi(alisMiktar: alis, satisMiktar: satis, ornek: ornek.ornek);
}

class _KapanisSatiri extends StatelessWidget {
  const _KapanisSatiri(
      {required this.satir,
      required this.bicim,
      required this.islem,
      this.haftalik = false});

  final bool haftalik;

  final GunlukKapanis satir;
  final NumberFormat bicim;

  /// Bu gün kullanıcının işlemi varsa dolu: tarihin altında ikon + metin
  /// etiketi (yalnız renk değil) ve a11y cümlesine ek.
  final GunIslemi? islem;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.c;
    // Haftalık satır: tarih haftanın başı, fiyat haftanın son kapanışı →
    // "1-5 Ara" (pzt-cum). Tek gün yazmak pazartesi kapanışı sanılırdı.
    final hBas = haftalik ? haftaBasi(satir.gun) : satir.gun;
    final tarih = fmtTarihAraligi(
        hBas, haftalik ? DateTime(hBas.year, hBas.month, hBas.day + 4) : hBas,
        dil: context.tarihDili, kisa: true);
    final fiyat = bicim.format(satir.kapanis);
    final pct = satir.degisimPct;
    // Düz eşiği: iki haneli yüzdede "%0,00" yazılan değişim yön taşımaz.
    final duz = pct != null && pct.abs() < 0.005;
    final IconData ikon;
    final Color renk;
    final String metin;
    final String okunus;
    if (pct == null) {
      ikon = Icons.remove_rounded;
      renk = c.text36;
      metin = '—';
      okunus = haftalik
          ? l.gecmisFiyatlarOncekiYokHaftalik
          : l.gecmisFiyatlarOncekiYok;
    } else if (duz) {
      ikon = Icons.remove_rounded;
      renk = c.text58;
      metin = fmtPct(0);
      okunus = haftalik
          ? l.gecmisFiyatlarDegismediHaftalik
          : l.gecmisFiyatlarDegismedi;
    } else {
      ikon =
          pct > 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;
      renk = pct > 0 ? c.gain : c.loss;
      metin = fmtPctIsaretli(pct);
      final y = fmtPct(pct.abs());
      okunus = pct > 0
          ? (haftalik
              ? l.gecmisFiyatlarArtisHaftalik(y)
              : l.gecmisFiyatlarArtis(y))
          : (haftalik
              ? l.gecmisFiyatlarDususHaftalik(y)
              : l.gecmisFiyatlarDusus(y));
    }
    final sayi = context.t.numSmall;
    final i = islem;
    String miktar(double q) =>
        i!.ornek.miktarMetni(q, (d, o) => fmtNum(d, digits: o));
    final islemMetni = i == null
        ? null
        : (i.alis && i.satis)
            ? l.gecmisFiyatlarAlisSatis
            : i.alis
                ? l.gecmisFiyatlarAlis(miktar(i.alisMiktar))
                : l.gecmisFiyatlarSatis(miktar(i.satisMiktar));
    final satirOkunus = l.gecmisFiyatlarSatirA11y(tarih, fiyat, okunus);
    final tarihMetni =
        Text(tarih, style: context.t.bodyMedium?.copyWith(color: c.text90));
    return Semantics(
      label: islemMetni == null
          ? satirOkunus
          : l.gecmisFiyatlarIslemA11y(satirOkunus, islemMetni),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SandikSpace.sm),
        child: _SatirDuzeni(
          ikiSatir: _ikiSatirMi(context),
          tarih: islemMetni == null
              ? tarihMetni
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    tarihMetni,
                    const SizedBox(height: SandikSpace.xxs),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                            i!.alis
                                ? Icons.add_circle_outline_rounded
                                : Icons.remove_circle_outline_rounded,
                            size: SandikSpace.smd,
                            color: c.amberText),
                        const SizedBox(width: SandikSpace.xxs),
                        // Flexible: iki satırlı düzende FittedBox yok, dar
                        // ekranda ×2'de etiket kesilmeden alta sarar.
                        Flexible(
                          child: Text(islemMetni,
                              style: context.t.labelSmall
                                  ?.copyWith(color: c.amberText)),
                        ),
                      ],
                    ),
                  ],
                ),
          kapanis: Text(fiyat, style: sayi.copyWith(color: c.text90)),
          degisim: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(ikon, size: SandikSpace.md, color: renk),
              const SizedBox(width: SandikSpace.xxs),
              Text(metin, style: sayi.copyWith(color: renk)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Yazı bu orandan büyükse satır iki satıra geçer (HIG Dynamic Type,
/// Ar-Ge 8 Ara #4): üç sütunlu FittedBox ×2'de tarihi ve fiyatı sistemin
/// istediği boydan küçük çiziyordu.
const _ikiSatirOlcegi = 1.6;

bool _ikiSatirMi(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) / 10 >= _ikiSatirOlcegi;

/// Üç sütun: tarih solda, kapanış ve değişim sağa yaslı. Başlık satırında
/// (küçük etiket) sayılar sütununa sığacak kadar küçülür — üç nokta bir
/// fiyatı yanlış okuturdu. Veri satırı [ikiSatir]'da küçülmez: üstte tarih,
/// altında kapanış ve değişim (sığmazsa alt satıra kayar).
class _SatirDuzeni extends StatelessWidget {
  const _SatirDuzeni(
      {required this.tarih,
      required this.kapanis,
      required this.degisim,
      this.ikiSatir = false});

  final Widget tarih;
  final Widget kapanis;
  final Widget degisim;
  final bool ikiSatir;

  @override
  Widget build(BuildContext context) {
    if (ikiSatir) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          tarih,
          const SizedBox(height: SandikSpace.xxs),
          Wrap(
            spacing: SandikSpace.md,
            runSpacing: SandikSpace.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [kapanis, degisim],
          ),
        ],
      );
    }
    Widget sag(Widget w) => FittedBox(
        fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: w);
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: tarih),
        ),
        const SizedBox(width: SandikSpace.sm),
        Expanded(flex: 5, child: sag(kapanis)),
        const SizedBox(width: SandikSpace.sm),
        Expanded(flex: 4, child: sag(degisim)),
      ],
    );
  }
}
