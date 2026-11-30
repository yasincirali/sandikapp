import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/kosul_alarmi.dart';
import '../services/alarm_onbellegi.dart';
import '../services/crash_reporter.dart';
import '../services/seviye_alarmi_service.dart';
import 'alarm_disk_ilk.dart';
import 'auth_provider.dart';

/// Koşul alarmları (0189). Okuma, önbellek ve hata davranışı gösterge
/// alarmıyla aynı ([GostergeAlarmlariNotifier]): okuma hatası boş liste,
/// diskteki son kopya önce. Depo arayüzü ortak ([SeviyeAlarmiStore]) — tablo
/// adı dışında bir fark yok, ikinci bir depo yazılmadı.
const kosulTablosu = 'kosul_alarmlari';

final kosulAlarmiStoreProvider =
    Provider<SeviyeAlarmiStore>((_) => SupabaseSeviyeAlarmiStore());

/// Sunucu tetikleyicisinin (0189) sabit işaretleri: ücretsiz 1 koşul alarmı
/// ya da Premium 20 Pine alarmı dolu. Ham sunucu metni kullanıcıya gitmez.
bool kosulSiniriHatasiMi(Object e) => e.toString().contains('kosul_siniri');
bool pineSiniriHatasiMi(Object e) => e.toString().contains('pine_siniri');

class KosulAlarmlariNotifier extends AsyncNotifier<List<KosulAlarmi>> {
  SeviyeAlarmiStore get _store => ref.read(kosulAlarmiStoreProvider);

  @override
  Future<List<KosulAlarmi>> build() async {
    final me = ref.watch(authProvider).valueOrNull;
    if (me == null) return const [];
    List<KosulAlarmi> coz(List<Map<String, dynamic>> satirlar) => [
          for (final r in satirlar)
            if (KosulAlarmi.fromMap(r) case final a?) a,
        ];
    Future<List<KosulAlarmi>> sunucu() async {
      try {
        return coz(await AlarmOnbellegi.secOnbellekli(
            kosulTablosu, me.id, () => _store.select(kosulTablosu, me.id)));
      } catch (e, st) {
        CrashReporter.report(e, st, reason: 'kosulAlarmlari.fetch');
        return const [];
      }
    }

    return diskIlkYukle(
      ref: ref,
      disk: () async {
        final k = await AlarmOnbellegi.oku(kosulTablosu, me.id);
        return k == null ? null : coz(k);
      },
      sunucu: sunucu,
      taze: (l) => state = AsyncData(l),
      neden: 'kosulAlarmlari.arkaPlanOkuma',
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<KosulAlarmi> create(KosulAlarmi alarm) async {
    final satir = await _store.insert(kosulTablosu, alarm.toInsertMap());
    final kayit = KosulAlarmi.fromMap(satir);
    if (kayit == null) throw StateError('kosul_alarmlari: bilinmeyen satır');
    await AlarmOnbellegi.satirYaz(kosulTablosu, satir);
    state = AsyncData([kayit, ...(state.valueOrNull ?? const [])]);
    return kayit;
  }

  Future<void> delete(String id) async {
    await _store.delete(kosulTablosu, id);
    await AlarmOnbellegi.satirSil(kosulTablosu, id);
    state = AsyncData([
      for (final a in state.valueOrNull ?? const <KosulAlarmi>[])
        if (a.id != id) a,
    ]);
  }
}

final kosulAlarmlariProvider =
    AsyncNotifierProvider<KosulAlarmlariNotifier, List<KosulAlarmi>>(
        KosulAlarmlariNotifier.new);
