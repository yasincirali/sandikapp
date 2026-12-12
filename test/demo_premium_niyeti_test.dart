import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/config/pref_keys.dart';
import 'package:portfoy_takip/services/demo_premium_niyeti.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Örnek portföyde Premium kilidine dokunanın niyeti (2026-12-12): hesap
/// açılınca Premium ekranı bir kez, 24 saat içinde, o kaynakla.
void main() {
  final t0 = DateTime(2026, 12, 12, 10);

  test('24 saat içinde geçerli, sonra değil; bozuk kayıt yok sayılır', () {
    final k = DemoPremiumNiyeti.kayitMetni('asset_limit', t0);
    expect(DemoPremiumNiyeti.coz(k, t0), 'asset_limit');
    expect(DemoPremiumNiyeti.coz(k, t0.add(const Duration(hours: 23))),
        'asset_limit');
    expect(DemoPremiumNiyeti.coz(k, t0.add(const Duration(hours: 25))),
        isNull);
    expect(DemoPremiumNiyeti.coz(k, t0.subtract(const Duration(minutes: 1))),
        isNull,
        reason: 'saat geri alınmışsa güvenme');
    expect(DemoPremiumNiyeti.coz(null, t0), isNull);
    expect(DemoPremiumNiyeti.coz('bozuk', t0), isNull);
    expect(DemoPremiumNiyeti.coz('a|b', t0), isNull);
    // Kaynakta `|` olsa da son ayraç zamanı ayırır.
    expect(
        DemoPremiumNiyeti.coz(DemoPremiumNiyeti.kayitMetni('x|y', t0), t0),
        'x|y');
  });

  test('al: bir kez döner ve siler; süresi geçmiş de silinir', () async {
    SharedPreferences.setMockInitialValues({});
    await DemoPremiumNiyeti.kaydet('watchlist_limit', zaman: t0);
    expect(await DemoPremiumNiyeti.varMi(simdi: t0), isTrue);
    expect(await DemoPremiumNiyeti.al(simdi: t0), 'watchlist_limit');
    expect(await DemoPremiumNiyeti.al(simdi: t0), isNull);

    await DemoPremiumNiyeti.kaydet('x', zaman: t0);
    expect(
        await DemoPremiumNiyeti.al(simdi: t0.add(const Duration(days: 2))),
        isNull);
    final sp = await SharedPreferences.getInstance();
    expect(sp.containsKey(PrefKeys.demoPremiumNiyeti), isFalse);
  });
}
