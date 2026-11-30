/// Koşul alarmı (0189) — "THY'de RSI 30'un altına inerse", "MACD sinyal
/// çizgisini keserse", "kendi Pine göstergemin koşulu oluşursa".
///
/// Neden ayrı tablo (0169/0170 ile aynı gerekçe): eski build
/// `gosterge_alarmlari`nı okuyor ve bilinmeyen kodu listeden düşürüyor;
/// yeni türler oraya girseydi eski sürümde görünmeyen ama tavana sayılan
/// alarm olurdu. Ayrı tabloyu eski istemci hiç görmez.
///
/// Hesap tanımı [KosulTanimi]'dır (sunucunun `kosul_motoru.js` girdisi);
/// Pine alarmında kod satırda değil, kullanıcının göstergesinde
/// (`kullanici_gostergeleri`, [gostergeId]) durur — kod düzenlenince alarm
/// yeni kodla değerlendirilir.
library;

import '../services/kosul_motoru.dart';
import 'seviye_alarmi.dart' show SeviyeYon;

double? _sayi(Object? v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

DateTime? _zaman(Object? v) =>
    v == null ? null : DateTime.tryParse(v.toString());

class KosulAlarmi {
  final String id;
  final String userId;
  final String symbol;
  final String label;

  /// 'yerlesik' ya da 'pine'.
  final String kaynak;
  final String? gosterge;
  final Map<String, num> parametreler;
  final String? gostergeId;
  final String cizgi;
  final String karsi;
  final String? karsiCizgi;
  final double? esik;
  final SeviyeYon yon;

  /// Her geçişte haber ver (fiyat alarmındaki 0171 seçeneğinin eşi).
  final bool tekrar;
  final bool enabled;
  final DateTime? triggeredAt;
  final double? tetikDeger;
  final double? tetikSeviye;
  final DateTime createdAt;

  const KosulAlarmi({
    required this.id,
    required this.userId,
    required this.symbol,
    required this.label,
    required this.kaynak,
    required this.cizgi,
    required this.karsi,
    required this.yon,
    required this.createdAt,
    this.gosterge,
    this.parametreler = const {},
    this.gostergeId,
    this.karsiCizgi,
    this.esik,
    this.tekrar = false,
    this.enabled = true,
    this.triggeredAt,
    this.tetikDeger,
    this.tetikSeviye,
  });

  bool get pine => kaynak == 'pine';

  /// Nöbette mi (tavana sayılır; sunucu 0189 `alarm_satiri_aktif` ile aynı).
  bool get isActive => enabled && (tekrar || triggeredAt == null);

  /// Çalıp kapanmış mı (listede "Çalanlar" grubuna iner). Tekrarlı alarm
  /// çalsa da nöbettedir.
  bool get sondu => !tekrar && triggeredAt != null;

  /// Hesap tanımı; Pine'da [kod] çağıran verir (göstergenin güncel kodu).
  KosulTanimi tanim({String? kod}) => KosulTanimi(
        gosterge: gosterge,
        parametreler: parametreler,
        kod: kod,
        cizgi: cizgi,
        karsi: karsi,
        karsiCizgi: karsiCizgi,
        esik: esik,
      );

  /// Bilinmeyen kaynak/yerleşik kodlu satır null: ileri sürümün yeni
  /// türünü eski build yanlış adla göstermesin (0170 kuralı).
  static KosulAlarmi? fromMap(Map<String, dynamic> m) {
    final kaynak = m['kaynak']?.toString();
    final gosterge = m['gosterge']?.toString();
    if (kaynak == 'yerlesik') {
      if (!YerlesikKosul.hepsi.contains(gosterge)) return null;
    } else if (kaynak != 'pine' || m['gosterge_id'] == null) {
      return null;
    }
    final p = m['parametreler'];
    return KosulAlarmi(
      id: m['id'].toString(),
      userId: m['user_id']?.toString() ?? '',
      symbol: m['symbol']?.toString() ?? '',
      label: m['label']?.toString() ?? '',
      kaynak: kaynak!,
      gosterge: kaynak == 'yerlesik' ? gosterge : null,
      parametreler: {
        if (p is Map)
          for (final e in p.entries)
            if (e.value is num) e.key.toString(): e.value as num,
      },
      gostergeId: m['gosterge_id']?.toString(),
      cizgi: m['cizgi']?.toString() ?? '',
      karsi: m['karsi']?.toString() ?? 'esik',
      karsiCizgi: m['karsi_cizgi']?.toString(),
      esik: _sayi(m['esik']),
      yon: SeviyeYon.koddan(m['yon']?.toString()),
      tekrar: m['tekrar'] == true,
      enabled: m['enabled'] != false,
      triggeredAt: _zaman(m['triggered_at']),
      tetikDeger: _sayi(m['tetik_deger']),
      tetikSeviye: _sayi(m['tetik_seviye']),
      createdAt: _zaman(m['created_at']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toInsertMap() => {
        'user_id': userId,
        'symbol': symbol,
        'label': label,
        'kaynak': kaynak,
        'gosterge': gosterge,
        'parametreler': parametreler,
        'gosterge_id': gostergeId,
        'cizgi': cizgi,
        'karsi': karsi,
        'karsi_cizgi': karsiCizgi,
        'esik': esik,
        'yon': yon.kod,
        'tekrar': tekrar,
      };
}
