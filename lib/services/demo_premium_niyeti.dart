import 'package:shared_preferences/shared_preferences.dart';

import '../config/pref_keys.dart';

/// Örnek portföyde Premium kilidine dokunan kişinin niyeti (görünürlük turu
/// 2026-12-12, yasin "yap").
///
/// ## Neden
/// Demoda paywall açılmaz (#480: satın alma hesaba bağlanmadan mağazaya
/// giderdi); yerine "Premium için önce hesap oluştur" sayfası çıkar. Kişi
/// hesabını açtığında aradığı Premium ekranı kaybolmuş olurdu. Niyet burada
/// saklanır; ilk uygun anda (yasal onay, tanıtım turu, yenilikler bittikten
/// sonra, ana ekranda başka sayfa yokken; `main.dart`) Premium ekranı o
/// kilidin kartıyla BİR KEZ açılır.
///
/// ## Sınırlar
/// - [gecerlilik] (24 saat) geçtiyse sessizce silinir: ertesi hafta hesap
///   açan kişiye eski bir merakı hatırlatmak rahatsız eder.
/// - Okunan niyet hemen silinir; ikinci kez açılmaz.
/// - Yalnız kaynak ve zaman; kişisel veri yok.
class DemoPremiumNiyeti {
  DemoPremiumNiyeti._();

  static const gecerlilik = Duration(hours: 24);

  /// Saf: `kaynak|epochMs` kaydı [simdi]'de hâlâ geçerli mi; geçerliyse
  /// kaynağı döner.
  static String? coz(String? kayit, DateTime simdi) {
    if (kayit == null) return null;
    final i = kayit.lastIndexOf('|');
    if (i <= 0) return null;
    final ms = int.tryParse(kayit.substring(i + 1));
    if (ms == null) return null;
    final zaman = DateTime.fromMillisecondsSinceEpoch(ms);
    final gecen = simdi.difference(zaman);
    if (gecen.isNegative || gecen > gecerlilik) return null;
    return kayit.substring(0, i);
  }

  static String kayitMetni(String kaynak, DateTime zaman) =>
      '$kaynak|${zaman.millisecondsSinceEpoch}';

  static Future<void> kaydet(String kaynak, {DateTime? zaman}) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(PrefKeys.demoPremiumNiyeti,
        kayitMetni(kaynak, zaman ?? DateTime.now()));
  }

  /// Geçerli niyeti alır ve SİLER (geçersizse de siler).
  static Future<String?> al({DateTime? simdi}) async {
    final sp = await SharedPreferences.getInstance();
    final kayit = sp.getString(PrefKeys.demoPremiumNiyeti);
    if (kayit == null) return null;
    await sp.remove(PrefKeys.demoPremiumNiyeti);
    return coz(kayit, simdi ?? DateTime.now());
  }

  /// Geçerli bir niyet var mı (silmeden).
  static Future<bool> varMi({DateTime? simdi}) async {
    final sp = await SharedPreferences.getInstance();
    return coz(sp.getString(PrefKeys.demoPremiumNiyeti),
            simdi ?? DateTime.now()) !=
        null;
  }
}
