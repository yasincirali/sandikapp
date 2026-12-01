import 'app_notification.dart';
import 'price_alert_notification.dart';
import 'signal_alert.dart';

/// Çan sayfasındaki tek bir satır — teknik sinyal ya da fiyat alarmı.
///
/// **Neden sealed bir sarmalayıcı:** iki bildirim türünün veri modeli ayrı
/// (bkz. `PriceAlertNotification` sınıf notu) ama kullanıcı için ikisi de
/// "bildirim". Ayrılık veri katmanında, birlik sunum katmanında: liste tek
/// bir zaman akışı gösterir, tür farkı yalnızca satırın nasıl çizildiğini
/// belirler.
///
/// Ortak alanlar (`zaman`, `dismissEdilmis`) burada tanımlı ki sıralama ve
/// aktif/geçmiş ayrımı türü bilmeden yapılabilsin.
sealed class BildirimOgesi {
  const BildirimOgesi();

  /// Sıralama anahtarı — iki tür tek akışta harmanlanır.
  DateTime get zaman;

  /// Listeden düşürülmüş mü (GEÇMİŞ bölümüne ait mi).
  bool get dismissEdilmis;

  /// Satır kimliği — tür içinde benzersiz, türler arası çakışabilir
  /// (iki ayrı tablo, iki ayrı uuid uzayı). Bu yüzden silme/dismiss
  /// çağrıları türe göre AYRI notifier'a gider.
  String get kimlik;
}

/// Teknik sinyal satırı.
class SinyalOgesi extends BildirimOgesi {
  const SinyalOgesi(this.alert);
  final SignalAlert alert;

  @override
  DateTime get zaman => alert.detectedAt;

  @override
  bool get dismissEdilmis => alert.isDismissed;

  @override
  String get kimlik => alert.id ?? '';
}

/// Fiyat alarmı satırı.
class FiyatAlarmiOgesi extends BildirimOgesi {
  const FiyatAlarmiOgesi(this.bildirim);
  final PriceAlertNotification bildirim;

  @override
  DateTime get zaman => bildirim.sentAt;

  @override
  bool get dismissEdilmis => bildirim.isDismissed;

  @override
  String get kimlik => bildirim.id;
}

/// Genel bildirim satırı (0066): ortaklık, günlük/haftalık özet, takvim.
class GenelOgesi extends BildirimOgesi {
  const GenelOgesi(this.bildirim);
  final AppNotification bildirim;

  @override
  DateTime get zaman => bildirim.sentAt;

  @override
  bool get dismissEdilmis => bildirim.isDismissed;

  @override
  String get kimlik => bildirim.id;
}

/// Rozetteki "yeni" sayısı: çan sayfası en son açıldıktan ([sonGorulen])
/// SONRA gelen ve temizlenmemiş kayıtlar. [sonGorulen] null → sayfa hiç
/// açılmadı, aktiflerin hepsi yeni.
///
/// Eskiden rozet aktif sayısıydı; sayfa açılıp okunduktan sonra da "1 yeni
/// bildirim" kalıyordu (emülatör testi #26, 2026-09-29).
int yeniBildirimSayisi(Iterable<BildirimOgesi> akis, DateTime? sonGorulen) =>
    akis
        .where((e) =>
            !e.dismissEdilmis &&
            (sonGorulen == null || e.zaman.isAfter(sonGorulen)))
        .length;

/// Çan sayfası açılınca yazılacak "görüldü" damgası: [simdi] ya da akıştaki
/// en yeni kaydın zamanı, hangisi İLERİDEYSE. Sunucu saati cihazdan ileride
/// olabilir; yalnız `simdi` yazılsaydı az önce görülen kayıt "yeni" kalırdı.
DateTime gorulduDamgasi(Iterable<BildirimOgesi> akis, DateTime simdi) {
  var d = simdi;
  for (final e in akis) {
    if (e.zaman.isAfter(d)) d = e.zaman;
  }
  return d;
}

/// İki bildirim türünü TEK zaman akışında birleştirir — en yeni önce.
///
/// Saf fonksiyon: provider'a, context'e, servise dokunmaz. Sıralama kuralı
/// istemci olmadan test edilir (`test/bildirim_akisi_test.dart`).
///
/// **Neden istemcide birleştiriliyor:** iki ayrı tablo tek sorguda
/// okunamaz (UNION için view gerekirdi ve o view'ın RLS'i iki tablonun
/// politikalarını tekrar etmek zorunda kalırdı — sızıntı riski, bakım
/// maliyeti). Liste zaten 100 satırla sınırlı; birleştirme O(n log n) ve
/// tamamen bellekte.
List<BildirimOgesi> bildirimAkisi(
  List<SignalAlert> sinyaller,
  List<PriceAlertNotification> alarmlar, [
  // Üçüncü kaynak (0066) isteğe bağlı: eski çağıranlar ve testler iki
  // listeyle çalışmaya devam eder.
  List<AppNotification> genel = const [],
]) {
  final hepsi = <BildirimOgesi>[
    // Kimliksiz sinyal satırı dismiss/delete edilemez (id'siz kayıt yerel
    // bir artık olabilir) — listeye alınmaz, aksi halde dokunulunca hiçbir
    // şey olmayan bir satır çizerdik.
    for (final s in sinyaller)
      if ((s.id ?? '').isNotEmpty) SinyalOgesi(s),
    for (final a in alarmlar) FiyatAlarmiOgesi(a),
    for (final g in genel) GenelOgesi(g),
  ];
  // En yeni önce. Eşit zamanda sıra belirsiz kalmasın diye kimliğe düşülür:
  // aynı saniyede yazılmış iki bildirimin her build'de yer değiştirmesi
  // listeyi titretirdi.
  hepsi.sort((a, b) {
    final c = b.zaman.compareTo(a.zaman);
    return c != 0 ? c : a.kimlik.compareTo(b.kimlik);
  });
  return hepsi;
}

/// Çan sayfasının tür süzgeci (2026-12-01). Premium'da alarm, sinyal ve
/// özetler sınırsız olduğu için tek akışta karışıyordu; kişi "alarmlarım ne
/// dedi" sorusu için listeyi baştan sona tarıyordu.
enum BildirimTuru { alarm, sinyal, ozet, diger }

/// Bir satırın süzgeç türü. Saf. Alarm: fiyat/yüzde/gösterge/çizgi/koşul
/// alarmı, saatli fiyat bildirimi ve takip listesi hareketi (hepsi kişinin
/// kurduğu bir eşik). Özet: günlük brifing, haftalık/aylık özet, TÜFE günü.
/// Kalanlar (ortaklık, temettü, takvim) yalnız "Tümü"nde.
BildirimTuru bildirimTuru(BildirimOgesi e) => switch (e) {
      FiyatAlarmiOgesi() => BildirimTuru.alarm,
      SinyalOgesi() => BildirimTuru.sinyal,
      GenelOgesi(:final bildirim) => switch (bildirim.type) {
          AppNotification.yuzdeAlarm ||
          AppNotification.gostergeAlarm ||
          AppNotification.cizimAlarm ||
          AppNotification.kosulAlarm ||
          AppNotification.saatliBildirim ||
          AppNotification.watchlistMove =>
            BildirimTuru.alarm,
          AppNotification.dailyBrief ||
          AppNotification.weeklySummary ||
          AppNotification.monthlySummary ||
          AppNotification.inflationDay =>
            BildirimTuru.ozet,
          _ => BildirimTuru.diger,
        },
    };

/// Süzgeç çipleri yalnız akışta en az iki süzülebilir tür varsa çıkar:
/// tek türlü listede çip satırı boş yer kaplar. Sıra sabit.
List<BildirimTuru> suzgecTurleri(Iterable<BildirimOgesi> akis) {
  final mevcut = {for (final e in akis) bildirimTuru(e)};
  final liste = [
    for (final t in const [BildirimTuru.alarm, BildirimTuru.sinyal, BildirimTuru.ozet])
      if (mevcut.contains(t)) t,
  ];
  return liste.length >= 2 ? liste : const [];
}
