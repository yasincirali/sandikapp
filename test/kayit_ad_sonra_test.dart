import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Kayıt formu kullanıcı adı sormaz (yasin 2026-11-26); ad OTP sonrası
/// `KullaniciAdiScreen` kapısında alınır ve e-posta parçası kullanıcı adı olmaz.
void main() {
  test('kayıt ekranında ad alanı yok, kapı kalır', () {
    final s = File('lib/screens/register_screen.dart').readAsStringSync();
    expect(s.contains('_nameCtrl'), isFalse);
    expect(s.contains('KullaniciAdiDenetimi'), isFalse);
    final m = File('lib/main.dart').readAsStringSync();
    expect(m.contains('user.kullaniciAdiGerekli'), isTrue);
  });

  test('ad verilmediyse sunucuda kullanıcı adı atanmaz', () {
    final s = File('lib/services/auth_service.dart').readAsStringSync();
    expect(s.contains('if (!adVar) return user;'), isTrue);
  });

  // 26 Kasım–14 Aralık 2026: boş ad metadata'ya '' olarak gidince
  // handle_new_user profil satırını görünen ad kuralına takıyor, her
  // e-postalı kayıt 500 ile düşüyordu. İki taraf da boşu yakalar.
  test('boş ad kayıt verisine yazılmaz, sunucu boşu yakalar', () {
    final s = File('lib/services/auth_service.dart').readAsStringSync();
    expect(s.contains("ad.isEmpty ? null : {'display_name': ad}"), isTrue);
    expect(s.contains("data: {'display_name': displayName.trim()}"), isFalse);
    final m = File('supabase/migrations/0192_kayit_gorunen_ad_bos.sql')
        .readAsStringSync();
    expect(m.contains("nullif(btrim(new.raw_user_meta_data->>'display_name'), '')"),
        isTrue);
    expect(m.contains('left(ad, 60)'), isTrue);
  });
}
