import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/remote_config_service.dart';
import 'portfolio_provider.dart' show kotaAnahtarlariProvider;
import 'portfoy_provider.dart';
import 'preferences_provider.dart';
import 'price_alert_provider.dart';
import 'seviye_alarmi_provider.dart';
import 'watchlist_provider.dart';
import 'yuzde_alarmi_provider.dart';
import 'kosul_alarmi_provider.dart';

/// Profil abonelik satırının altındaki "Premium'la kullandıkların" satırının
/// kalemleri (Ar-Ge 14 Kas #2).
///
/// Neden: satır yalnız tarih söylüyordu; yenileme öncesi "neye ödüyorum"
/// sorusu cevapsızdı. Cevap kullanıcının KENDİ sayılarıdır: yalnız ücretsiz
/// sınırı aşan ya da yalnız Premium'da olan kalemler. Sıfır olan yazılmaz,
/// hiçbiri yoksa satır yok (uydurma sayı yasak; "0 gösterge alarmı" değer
/// değil gürültü).
enum PremiumKalem { varlik, takip, fiyatAlarmi, gostergeAlarmi, cizgiAlarmi, portfoy }

typedef PremiumKullanim = ({PremiumKalem kalem, int sayi});

/// Saf karar. Sınırlar ÜCRETSİZ planınkiler (Premium'daki "sınırsız" değil):
/// soru "Premium bitse hangisi sınırın üstünde kalır".
///
/// - Varlık ve takip: sayı sınırı aşıyorsa.
/// - Fiyat alarmı: ücretsiz tavan dört alarm türünün TOPLAMINA uygulanır
///   (`etkinAlarmlariSay`, sunucuda 0181). Toplam tavanı aşıyorsa fiyat ve
///   yüzde alarmlarının sayısı yazılır; gösterge/çizgi zaten ayrı kalemdir,
///   iki kez sayılmasın.
/// - Gösterge ve çizgi alarmı: yalnız Premium'da kurulur, sıfırdan büyükse.
/// - Portföy: Ana dahil birden fazlaysa; [portfoy] null = çoklu portföy bu
///   kullanıcıya görünmüyor, kalem hiç düşünülmez.
List<PremiumKullanim> premiumKullanimKalemleri({
  required int varlik,
  required int varlikSiniri,
  required int takip,
  required int takipSiniri,
  required int fiyatAlarmi,
  required int toplamAlarm,
  required int alarmSiniri,
  required int gostergeAlarmi,
  required int cizgiAlarmi,
  int? portfoy,
}) =>
    [
      if (varlik > varlikSiniri) (kalem: PremiumKalem.varlik, sayi: varlik),
      if (takip > takipSiniri) (kalem: PremiumKalem.takip, sayi: takip),
      if (toplamAlarm > alarmSiniri && fiyatAlarmi > 0)
        (kalem: PremiumKalem.fiyatAlarmi, sayi: fiyatAlarmi),
      if (gostergeAlarmi > 0)
        (kalem: PremiumKalem.gostergeAlarmi, sayi: gostergeAlarmi),
      if (cizgiAlarmi > 0) (kalem: PremiumKalem.cizgiAlarmi, sayi: cizgiAlarmi),
      if (portfoy != null && portfoy > 1)
        (kalem: PremiumKalem.portfoy, sayi: portfoy),
    ];

/// Sayım burada, `build()` içinde değil. Paywall kapalıyken ya da Premium
/// erişimi olmayan (bitmiş) kullanıcıda boş: "Premium'la kullandıkların"
/// yalnız Premium'u süren biri için doğru cümle. Sayımlar mevcut kapıların
/// saydığıyla aynı: varlık `kotaAnahtarlari` (addAsset kapısı), alarmlar
/// model `isActive` (alarm tavanı). Henüz yüklenmemiş liste 0 sayılır
/// (bilinmeyen sayı satıra girmez, yüklenince satır güncellenir).
final premiumKullanimProvider = Provider<List<PremiumKullanim>>((ref) {
  if (!ref.watch(paywallVisibleProvider)) return const [];
  if (!ref.watch(effectivePremiumProvider)) return const [];
  return ref.watch(premiumSinirUstuProvider);
});

/// Aynı sayım, Premium kapısı OLMADAN (tur 22, 2026-12-05): Premium bitti
/// sayfası tam da erişimi düşmüş kişiye açılır, kapılı sağlayıcı orada hep
/// boştu. Sayfa "N varlık ücretsiz kalır"ın yanında kişinin sınırı aşan
/// kendi sayılarını gösterir; başka yüzey bunu doğrudan okumaz.
final premiumSinirUstuProvider = Provider<List<PremiumKullanim>>((ref) {
  final rc = RemoteConfigService.instance;
  int etkin<T>(List<T>? l, bool Function(T) aktif) =>
      (l ?? const []).where(aktif).length;
  final fiyat = etkin(ref.watch(priceAlertsProvider).valueOrNull,
      (a) => a.isActive);
  final yuzde = etkin(ref.watch(yuzdeAlarmlariProvider).valueOrNull,
      (a) => a.isActive);
  final gosterge = etkin(ref.watch(gostergeAlarmlariProvider).valueOrNull,
      (a) => a.isActive);
  final cizgi = etkin(ref.watch(cizimAlarmlariProvider).valueOrNull,
      (a) => a.isActive);
  final portfoy = ref.watch(cokluPortfoyGorunurProvider)
      ? (ref.watch(portfoylerProvider).valueOrNull?.length ?? 0) + 1
      : null;
  return premiumKullanimKalemleri(
    varlik: ref.watch(kotaAnahtarlariProvider)?.length ?? 0,
    varlikSiniri: rc.freeAssetLimit,
    takip: ref.watch(watchlistProvider).valueOrNull?.length ?? 0,
    // Paywall açıkken ücretsiz takip sınırı ayrı anahtar
    // (`watchlistLimitProvider` gerekçesi).
    takipSiniri: rc.paywallWatchlistLimit,
    fiyatAlarmi: fiyat + yuzde,
    toplamAlarm: fiyat + yuzde + gosterge + cizgi,
    alarmSiniri: rc.freePriceAlertLimit,
    gostergeAlarmi: gosterge,
    cizgiAlarmi: cizgi,
    portfoy: portfoy,
  );
});

/// Profil'deki "Premium'a geç" satırının sayacı (Ar-Ge 23 Kas 0203 #1).
///
/// Neden: ücretsiz kullanıcı sınırı ancak duvara çarpınca öğreniyordu;
/// Profil satırı sınıra ne kadar yakın olduğunu hiç söylemiyordu. Cevap
/// yine kullanıcının KENDİ sayısıdır ("9/10 varlık"); uydurma yok, geri
/// sayım ya da uyarı rengi yok (nazik sayaç kuralı).
enum SinirKalemi { varlik, takip, alarm }

typedef SinirSayaci = ({SinirKalemi kalem, int sayi, int sinir});

/// Saf seçim: sınırının %80'ine ulaşmış kalemlerden ORANI en yüksek olan;
/// hiçbiri eşikte değilse null (satır bugünkü gibi kalır). Eşitlikte
/// verilen sıra kazanır (varlık, takip, alarm: satın alınan asıl şey).
/// Sınırı aşmış sayı da yazılır (Premium'u bitmiş biri "12/10" görür,
/// gerçek durum budur). Sınırı 0 ya da negatif kalem (RC ile kapatılmış)
/// düşünülmez. Oran bölme yerine çapraz çarpımla kıyaslanır: 4/5 ile
/// 8/10 kayan nokta yüzünden ayrışmasın.
SinirSayaci? enYakinSinir(List<SinirSayaci> kalemler) {
  SinirSayaci? enIyi;
  for (final k in kalemler) {
    if (k.sinir <= 0 || k.sayi * 5 < k.sinir * 4) continue;
    if (enIyi == null || k.sayi * enIyi.sinir > enIyi.sayi * k.sinir) {
      enIyi = k;
    }
  }
  return enIyi;
}

/// Sayım burada, `build()` içinde değil. Kapılar satırın kapılarıyla aynı:
/// paywall görünür, Premium erişimi yok, kilit gerçekten var (askıdaysa
/// satır zaten çizilmez). Sınırlar ücretsiz planınkiler, kapıların
/// kullandığı anahtarlar: varlık `free_asset_limit` (`assetLimitProvider`),
/// takip paywall açıkken `paywall_watchlist_limit` (`watchlistLimitProvider`),
/// alarm dört türün TOPLAMINA `free_price_alert_limit` (`etkinAlarmlariSay`,
/// sunucuda 0181). Sayımlar [premiumKullanimProvider] ile aynı tanım;
/// yüklenmemiş liste 0 sayılır (bilinmeyen sayı satıra girmez).
final premiumSinirSayaciProvider = Provider<SinirSayaci?>((ref) {
  if (!ref.watch(paywallVisibleProvider)) return null;
  if (ref.watch(effectivePremiumProvider)) return null;
  if (!ref.watch(premiumKilitliProvider)) return null;
  final b = ref.watch(_sinirBilgisiProvider);
  return enYakinSinir([
    for (final k in SinirKalemi.values)
      (kalem: k, sayi: b[k]?.sayi ?? 0, sinir: b[k]!.sinir),
  ]);
});

/// Her kalemin ücretsiz sınırı ve bugünkü sayısı. Sayı yüklenmemişse
/// (oturum yok, liste gelmedi) `null`: Profil satırı bunu 0 sayar
/// (bilinmeyen sayı satıra girmez), paywall kartı ise kesri hiç yazmaz.
final _sinirBilgisiProvider =
    Provider<Map<SinirKalemi, ({int? sayi, int sinir})>>((ref) {
  final rc = RemoteConfigService.instance;
  int? etkin<T>(List<T>? l, bool Function(T) aktif) =>
      l?.where(aktif).length;
  final alarmlar = [
    etkin(ref.watch(priceAlertsProvider).valueOrNull, (a) => a.isActive),
    etkin(ref.watch(yuzdeAlarmlariProvider).valueOrNull, (a) => a.isActive),
    etkin(ref.watch(gostergeAlarmlariProvider).valueOrNull, (a) => a.isActive),
    etkin(ref.watch(cizimAlarmlariProvider).valueOrNull, (a) => a.isActive),
    etkin(ref.watch(kosulAlarmlariProvider).valueOrNull, (a) => a.isActive),
  ];
  return {
    SinirKalemi.varlik: (
      sayi: ref.watch(kotaAnahtarlariProvider)?.length,
      sinir: rc.freeAssetLimit,
    ),
    SinirKalemi.takip: (
      sayi: ref.watch(watchlistProvider).valueOrNull?.length,
      sinir: rc.paywallWatchlistLimit,
    ),
    SinirKalemi.alarm: (
      sayi: alarmlar.contains(null)
          ? null
          : alarmlar.fold<int>(0, (t, n) => t + n!),
      sinir: rc.freePriceAlertLimit,
    ),
  };
});

/// Paywall'ın sınır kartı (Premium dengesi turu 3, 29 Kas): kart eskiden
/// her girişte "10 varlık ücretsiz" ve "10 / 10" yazıyordu. Takip ya da
/// alarm sınırından gelen kişi kendi sınırını görmüyor, 3 varlığı olan
/// kişi dolu bir sayaç görüyordu (uydurma sayı). Şimdi kart dokunulan
/// kalemi ve kullanıcının gerçek sayısını yazar; sayı bilinmiyorsa yalnız
/// sınırı. Kalem seçimi saf [sinirKalemi]'nde.
final paywallSinirProvider = Provider.family<
    ({SinirKalemi kalem, int? sayi, int sinir}), String>((ref, source) {
  final kalem =
      sinirKalemi(source, ref.watch(premiumSinirSayaciProvider)?.kalem);
  final b = ref.watch(_sinirBilgisiProvider)[kalem]!;
  return (kalem: kalem, sayi: b.sayi, sinir: b.sinir);
});

/// Saf: paywall kaynağının sınır kalemi. Profil'in sayaçlı satırı o an
/// gösterdiği kalemi ([profilKalemi]) açar; geri kalan her giriş varlık
/// (satın alınan asıl şey, eski davranış).
SinirKalemi sinirKalemi(String source, SinirKalemi? profilKalemi) =>
    switch (source) {
      'watchlist_limit' => SinirKalemi.takip,
      'alarm_limit' || 'alarm_sayaci' => SinirKalemi.alarm,
      'profile_banner_sinir' => profilKalemi ?? SinirKalemi.varlik,
      _ => SinirKalemi.varlik,
    };
