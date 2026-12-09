import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/pref_keys.dart';

import '../l10n/generated/app_localizations.dart';
import 'crash_reporter.dart';
import 'notification_service.dart';
import 'ozellik_olcumu.dart';
import 'satin_alma_service.dart';

/// Ücretsiz deneme bitmeden önce TEK dürüst hatırlatma (Ar-Ge 14 Kas #3).
///
/// Neden: paywall çizelgesi "Bugün · 7. gün ilk ödeme" diyordu; arada
/// hatırlatma yoktu ve Apple denemeler için hatırlatma göndermez. Sürpriz
/// ödeme = iade isteği + bir yıldız. Hatırlatma vaadi deneme başlatmanın
/// önündeki korkuyu da kaldırır (paywall'daki "Hatırlatırız" düğümü).
///
/// Kurallar:
/// - Yalnız denemede ve yenileneceği BİLİNİYORKEN (iptal edilmemiş);
///   iptal edilmiş denemede var olan hatırlatma kaldırılır.
/// - Bitişten [denemeHatirlatmaOnce] önce; o an geçmişse (bitişe 2 günden
///   az) kurulmaz: geç gelen "2 gün kaldı" yanlış bilgidir.
/// - Bildirim izni yoksa sessiz: izin sorulmaz, uyarı gösterilmez.
/// - Sabit kimlik ([bildirimId]): hak her tazelendiğinde yeniden kurmak
///   öncekinin yerine geçer, çift bildirim olmaz.
/// - Tutar yalnız mağazanın priceString'i (uydurma sayı yasak); bilinmiyorsa
///   tutarsız metin.
/// - Dönem bilinmiyorsa (mağaza yanıt vermedi, `null`) hiçbir şey
///   değiştirilmez: okuma hatası kurulu hatırlatmayı silmesin.
const denemeHatirlatmaOnce = Duration(days: 2);

/// Saf karar: hatırlatma ne zaman; kurulmayacaksa null.
DateTime? denemeHatirlatmaZamani(AbonelikDonemi d, DateTime simdi) {
  final bitis = d.bitis;
  if (!d.deneme || !d.yenilenecek || bitis == null) return null;
  final zaman = bitis.subtract(denemeHatirlatmaOnce);
  return zaman.isAfter(simdi) ? zaman : null;
}

/// Deneme süresi (mağaza teklifi `deneme7`, iOS 1 hafta). Kullanım
/// penceresinin başı `bitis - denemeSuresi`.
const denemeSuresi = Duration(days: 7);

/// Bildirimdeki kişisel satırda en fazla kaç özellik adı (kilit ekranında
/// gövde kısa kalsın).
const denemeSatiriEnFazla = 2;

/// Premium özelliğin bildirimdeki adı: paywall destesindeki kart etiketi
/// (iki dilde zaten çevrili, kullanıcı aynı adı paywall'da gördü). Adı
/// kart karşılığı olmayan ya da yanıltıcı olacak özellik null: satıra
/// girmez (ör. temettü verimi "Temettü tahmini" kartına eşlenmez).
String? denemeOzellikAdi(Ozellik o, AppLocalizations l) => switch (o) {
      Ozellik.portfoyYorumu || Ozellik.varlikYorumu => l.pwdYorumEtiket,
      Ozellik.aylikGetiri ||
      Ozellik.basaBas ||
      Ozellik.varlikBasaBas ||
      Ozellik.enIyiGun ||
      Ozellik.kurAyrismasi ||
      Ozellik.yillikGetiri =>
        l.pwdAnalizEtiket,
      Ozellik.hacimRadari => l.pwdHacimEtiket,
      Ozellik.paraAkisi => l.pwdAkisEtiket,
      Ozellik.fonXray || Ozellik.masrafDokumu => l.pwdXrayEtiket,
      Ozellik.sinyalGosterge => l.pwdSinyalEtiket,
      Ozellik.ozelGosterge => l.pwdOzelEtiket,
      Ozellik.gostergeAlarm || Ozellik.cizimAlarm => l.pwdAlarmKartEtiket,
      Ozellik.ekstreAi => l.pwdEkstreEtiket,
      Ozellik.saatliBildirim => l.pwdSaatliEtiket,
      Ozellik.zirveXray => l.pwdZirveEtiket,
      _ => null,
    };

/// Saf: denemede gerçekten kullanılan Premium işlerin adları, en son
/// kullanılan önce, tekrarsız, en fazla [denemeSatiriEnFazla].
///
/// Neden (görünürlük turu, yasin "Hepsini yap" 2026-12-09): hatırlatma
/// yalnız tarih + tutar söylüyordu; kişi bitişte neyi kaybedeceğini
/// görmüyordu. Kaynak [OzellikOlcumu]'nun cihazdaki "son kullanılan gün"
/// işaretleri: yeni veri toplanmaz, sunucuya bir şey gitmez. Kullanım
/// yoksa satır yok (uydurma "şunları denedin" yazılmaz).
/// [sonGunler]: özellik → `yyyy-aa-gg` (TR günü).
List<String> denemedeKullanilanlar(
    Map<Ozellik, String> sonGunler, DateTime bitis, AppLocalizations l) {
  final bas = OzellikOlcumu.gunAnahtari(bitis.subtract(denemeSuresi));
  final adaylar = sonGunler.entries
      .where((e) => e.key.premium && e.value.compareTo(bas) >= 0)
      .toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final adlar = <String>[];
  for (final e in adaylar) {
    final ad = denemeOzellikAdi(e.key, l);
    if (ad == null || adlar.contains(ad)) continue;
    adlar.add(ad);
    if (adlar.length == denemeSatiriEnFazla) break;
  }
  return adlar;
}

/// Cihazdaki ölçüm işaretleri (yalnız Premium özellikler).
Future<Map<Ozellik, String>> cihazdakiSonGunler() async {
  final sp = await SharedPreferences.getInstance();
  return {
    for (final o in Ozellik.values)
      if (o.premium)
        if (sp.getString('${PrefKeys.ozellikOlcumuPrefix}${o.kod}')
            case final String g)
          o: g,
  };
}

/// Platform çağrıları; testte sahtesi verilir.
abstract class YerelBildirimPlatformu {
  Future<bool> izinVar();
  Future<void> planla({
    required int id,
    required DateTime zaman,
    required String baslik,
    required String govde,
    required String payload,
  });
  Future<void> iptal(int id);
}

/// Uygulamadaki platform: [NotificationService].
class BildirimServisiPlatformu implements YerelBildirimPlatformu {
  const BildirimServisiPlatformu();

  @override
  Future<bool> izinVar() => NotificationService.instance.bildirimIzniVar();

  @override
  Future<void> planla({
    required int id,
    required DateTime zaman,
    required String baslik,
    required String govde,
    required String payload,
  }) =>
      NotificationService.instance.planliBildirimKur(
          id: id, zaman: zaman, baslik: baslik, govde: govde, payload: payload);

  @override
  Future<void> iptal(int id) =>
      NotificationService.instance.planliBildirimIptal(id);
}

class DenemeHatirlatici {
  const DenemeHatirlatici(this.platform, {this.sonGunler = cihazdakiSonGunler});

  final YerelBildirimPlatformu platform;

  /// Premium özelliklerin son kullanıldığı gün; testte sahtesi verilir.
  final Future<Map<Ozellik, String>> Function() sonGunler;

  /// Sabit kimlik; başka yerel bildirimlerin `Object.hash` kimlikleriyle
  /// çakışma olasılığı ihmal edilebilir.
  static const bildirimId = 141120261;

  /// [d] her yeni okunduğunda çağrılır (`abonelikDonemiProvider`).
  Future<void> guncelle(AbonelikDonemi? d,
      {required AppLocalizations l10n, DateTime? simdi}) async {
    if (d == null) return;
    final zaman = denemeHatirlatmaZamani(d, simdi ?? DateTime.now());
    if (zaman == null || !await platform.izinVar()) {
      await platform.iptal(bildirimId);
      return;
    }
    final dil = l10n.localeName == 'en' ? 'en_US' : 'tr_TR';
    final tarih = DateFormat('d MMMM', dil).format(d.bitis!.toLocal());
    final tutar = d.ilkOdemeTutari;
    var govde = tutar == null
        ? l10n.denemeHatirlatmaGovdeTutarsiz(tarih)
        : l10n.denemeHatirlatmaGovde(tarih, tutar);
    // Kişisel satır dürüst metnin ARKASINDA: tarih, tutar ve iptal yolu
    // her zaman önce okunur. Okuma hatası hatırlatmayı düşürmesin.
    try {
      final adlar = denemedeKullanilanlar(await sonGunler(), d.bitis!, l10n);
      if (adlar.isNotEmpty) {
        govde =
            '$govde ${l10n.denemeHatirlatmaKullandiklarin(adlar.join(', '))}';
      }
    } catch (e, st) {
      CrashReporter.report(e, st, reason: 'DenemeHatirlatici.kisiselSatir');
    }
    await platform.planla(
      id: bildirimId,
      zaman: zaman,
      baslik: l10n.denemeHatirlatmaBaslik,
      govde: govde,
      payload: NotificationService.denemeHatirlatmaPayload,
    );
  }
}
