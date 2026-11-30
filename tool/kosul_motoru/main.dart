// Koşul alarmı motorunun sunucu paketi (0189). `lib/services/kosul_motoru.dart`
// ve Pine yorumlayıcısı SAF Dart; bu giriş onları `dart compile js` ile
// `supabase/functions/_shared/kosul_motoru.js`e çevirir ki sunucudaki alarm
// turu uygulamadaki önizlemeyle AYNI hesabı yapsın (iki yorumlayıcı yok).
//
// Yeniden üret: `bash tool/kosul_motoru/derle.sh` (kaynak değişince
// `kosul_motoru_paketi_test` kırılır ve bunu söyler).
import 'dart:convert';
import 'dart:js_interop';

import '../../lib/services/kosul_motoru.dart';

@JS('globalThis.sandikKosul')
external set _sandikKosul(JSFunction f);

/// Girdi JSON: {tanim: KosulTanimi.toJson, kapanislar: [..]}.
/// Çıktı JSON: {deger, seviye} | {yok: true} (veri yetmedi) | {hata, hata_en}.
String _olc(String girdi) {
  try {
    final j = jsonDecode(girdi) as Map<String, Object?>;
    final t = KosulTanimi.fromJson((j['tanim'] as Map).cast<String, Object?>());
    final k = [for (final v in j['kapanislar'] as List) (v as num).toDouble()];
    final son = kosulSerisi(t, k).son;
    if (son == null) return jsonEncode({'yok': true});
    return jsonEncode({'deger': son.deger, 'seviye': son.seviye});
  } on KosulHatasi catch (e) {
    return jsonEncode({'hata': e.tr, 'hata_en': e.en});
  } catch (e) {
    return jsonEncode({'hata': 'Koşul hesaplanamadı.', 'hata_en': 'Condition failed.'});
  }
}

void main() {
  _sandikKosul = _olc.toJS;
}
