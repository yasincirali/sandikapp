/// Genel uygulama bildirimi — ortaklık daveti, günlük brifing, haftalık özet,
/// takvim hatırlatması. Sunucu eşi `app_notifications` (migration 0066).
///
/// **Neden `SignalAlert`/`PriceAlertNotification`'dan ayrı:** o ikisi türe
/// özgü sayısal alan taşıyor (güven, hedef fiyat). Bu dört türün ortak yapısı
/// başlık + gövde + küçük bir yönlendirme sözlüğü; tek model yeter. Çan
/// sayfasında üçü `bildirimAkisi` ile zaman sırasına göre birleşir.
class AppNotification {
  static const partnerInvite = 'partner_invite';
  static const dailyBrief = 'daily_brief';
  static const weeklySummary = 'weekly_summary';
  /// Ayın 1'i, geçen ayın özeti (`weekly-summary` fonksiyonu, `period: month`).
  static const monthlySummary = 'monthly_summary';
  /// Takip listesinde günlük büyük hareket (0068, `check-price-alerts` watchlist).
  static const watchlistMove = 'watchlist_move';
  /// TÜİK açıklama günü (0068, `fetch-inflation`).
  static const inflationDay = 'inflation_day';
  /// Takvim anı; hangisi olduğu `data.occasion`'da (`inflation_day` 0048,
  /// `year_end_recap` 0087).
  static const calendarNudge = 'calendar_nudge';

  /// Temettü önerisi (0086, `temettu-yakala`); `data` push'la aynı
  /// (`ticker`, `hak_tarihi`, `tutar_pay`, `lot`).
  static const temettu = 'temettu';

  /// Günlük yüzde alarmı çaldı (0169, `check-price-alerts`); `data`
  /// `symbol` + `yuzde_alarm_id`. Dokununca varlık ekranı (push'la aynı).
  static const yuzdeAlarm = 'yuzde_alarm';

  /// Gösterge alarmı çaldı (0170); `data` `symbol` + `gosterge_alarm_id`.
  static const gostergeAlarm = 'gosterge_alarm';

  /// Çizgi (trend/ışın) alarmı çaldı (0170); `data` `symbol` +
  /// `cizim_alarm_id`. İkisi de dokununca varlık ekranı (push'la aynı).
  static const cizimAlarm = 'cizim_alarm';

  /// Koşul alarmı çaldı (0189, `_shared/kosul_alarmi.ts`); `data` `symbol` +
  /// `kosul_alarm_id`. Eksikken zilde "Hatırlatma" görünüyor ve dokunuş
  /// boşa düşüyordu (2026-12-01); push'la aynı varış: varlık ekranı.
  static const kosulAlarm = 'kosul_alarm';

  /// Saatli fiyat bildirimi (0188, `saatli-bildirim`); `data` push'la aynı
  /// (`symbol`, `label`, `saatli`). Dokununca varlık (push'la aynı varış).
  static const saatliBildirim = 'saatli_bildirim';

  final String id;
  final String type;
  final String title;
  final String body;

  /// Yönlendirme için gereken kimlikler (`invite_id` vb.). Tür başına farklı.
  final Map<String, dynamic> data;
  final DateTime sentAt;
  final DateTime? dismissedAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.data = const {},
    required this.sentAt,
    this.dismissedAt,
  });

  bool get isDismissed => dismissedAt != null;

  AppNotification copyWith({DateTime? dismissedAt}) => AppNotification(
        id: id,
        type: type,
        title: title,
        body: body,
        data: data,
        sentAt: sentAt,
        dismissedAt: dismissedAt ?? this.dismissedAt,
      );

  factory AppNotification.fromMap(Map<String, dynamic> m) => AppNotification(
        id: m['id'] as String,
        type: (m['type'] as String?) ?? '',
        title: (m['title'] as String?) ?? '',
        body: (m['body'] as String?) ?? '',
        data: (m['data'] as Map?)?.cast<String, dynamic>() ?? const {},
        sentAt: DateTime.parse(m['sent_at'] as String),
        dismissedAt: m['dismissed_at'] != null
            ? DateTime.parse(m['dismissed_at'] as String)
            : null,
      );
}
