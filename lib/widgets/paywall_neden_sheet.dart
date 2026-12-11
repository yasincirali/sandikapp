import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/pref_keys.dart';
import '../l10n/l10n.dart';
import '../services/analytics_service.dart';
import '../services/crash_reporter.dart';
import '../theme/sandik.dart';

/// Paywall'u okuyup almadan kapatana tek dokunuşluk "neden" sorusu
/// (görünürlük turu, yasin "Hepsini yap" 2026-12-10).
///
/// ## Neden
/// GA4 6 Ara: 7 günde 8 kişi paywall'u açtı, kişi başı 2 dk 42 sn okudu,
/// kimse almadı. Fiyat mı, değer mi bilinmiyordu; yasin indirime "hayır"
/// dedi (7 Ara), karar veriye dayansın.
///
/// ## Neden bu kadar dar
/// - Cihaz başına BİR kez ([PrefKeys.paywallNedenSoruldu]); soru gösterildiği
///   an işaretlenir, kapatılsa da tekrar gelmez.
/// - Yalnız paywall'da en az [paywallNedenEsigi] kalıp satın almadan
///   kapatana: hızlıca kapatan zaten okumamıştır, soru ona gürültü.
/// - Yalnız sabit kod analitiğe gider, serbest metin yok; yeni veri alıcısı
///   ya da amaç yok (Firebase Analytics yasal metinde var).
/// - "Kapat" her zaman tek dokunuş; seçim zorunlu değil.
const paywallNedenEsigi = Duration(seconds: 30);

/// Saf: paywall'ın açık kaldığı sürenin kovası. Ham saniye gönderilmez
/// (kişi başı iz değil, dağılım isteniyor): `kisa` <5 sn (yanlışlıkla ya da
/// hemen kapattı), `orta` 5-30 sn (göz attı), `uzun` ≥30 sn (okudu; neden
/// sorusunun eşiği [paywallNedenEsigi]).
String paywallSureKovasi(Duration acikKaldi) => acikKaldi.inSeconds < 5
    ? 'kisa'
    : acikKaldi < paywallNedenEsigi
        ? 'orta'
        : 'uzun';

enum PaywallNeden { fiyat, gerekYok, sonra }

extension PaywallNedenKodu on PaywallNeden {
  /// Analitik değeri: sabit, çeviriden bağımsız.
  String get kod => switch (this) {
        PaywallNeden.fiyat => 'fiyat',
        PaywallNeden.gerekYok => 'gerek_yok',
        PaywallNeden.sonra => 'sonra',
      };
}

/// Saf karar.
bool paywallNedenSorulsun({
  required bool? sonuc,
  required Duration acikKaldi,
  required bool dahaOnceSoruldu,
}) =>
    sonuc != true && !dahaOnceSoruldu && acikKaldi >= paywallNedenEsigi;

/// Paywall kapandıktan sonra çağrılır (`PaywallScreen.show`). Okuma/yazma
/// hatası soruyu düşürür, akışı bozmaz.
Future<void> paywallNedenSor(
  BuildContext context, {
  required String source,
  required bool? sonuc,
  required Duration acikKaldi,
}) async {
  // Disk okumadan önce ucuz koşullar: satın alan ya da hızlı kapatan için
  // tercih deposuna hiç gidilmez (paywall dönüşü beklemesin).
  if (!paywallNedenSorulsun(
      sonuc: sonuc, acikKaldi: acikKaldi, dahaOnceSoruldu: false)) {
    return;
  }
  try {
    final sp = await SharedPreferences.getInstance();
    if (!paywallNedenSorulsun(
        sonuc: sonuc,
        acikKaldi: acikKaldi,
        dahaOnceSoruldu: sp.getBool(PrefKeys.paywallNedenSoruldu) ?? false)) {
      return;
    }
    await sp.setBool(PrefKeys.paywallNedenSoruldu, true);
    if (!context.mounted) return;
    final l = context.l10n;
    await showSandikSheet<void>(
      context: context,
      baslik: l.pwnBaslik,
      altMetin: l.pwnAlt,
      builder: (_) => PaywallNedenSheet(source: source),
    );
  } catch (e, st) {
    CrashReporter.report(e, st, reason: 'paywallNedenSor');
  }
}

class PaywallNedenSheet extends StatelessWidget {
  const PaywallNedenSheet({super.key, required this.source});

  final String source;

  String _etiket(BuildContext context, PaywallNeden n) {
    final l = context.l10n;
    return switch (n) {
      PaywallNeden.fiyat => l.pwnFiyat,
      PaywallNeden.gerekYok => l.pwnGerekYok,
      PaywallNeden.sonra => l.pwnSonra,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(SandikSpace.screenH(context),
            SandikSpace.sm, SandikSpace.screenH(context), SandikSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final n in PaywallNeden.values) ...[
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: SandikTouch.minSize,
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () {
                  SandikHaptic.selection.perform();
                  AnalyticsService.instance
                      .logPremiumPaywallNeden(source: source, neden: n.kod);
                  Navigator.of(context).pop();
                },
                child: Text(_etiket(context, n)),
              ),
              const SizedBox(height: SandikSpace.xs2),
            ],
            const SizedBox(height: SandikSpace.xs),
            TextButton(
              style: TextButton.styleFrom(minimumSize: SandikTouch.minSize),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.close),
            ),
          ],
        ),
      ),
    );
  }
}
