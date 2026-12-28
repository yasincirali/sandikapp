import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/l10n/generated/app_localizations.dart';
import 'package:portfoy_takip/models/user_model.dart';
import 'package:portfoy_takip/providers/auth_provider.dart';
import 'package:portfoy_takip/screens/register_screen.dart';
import 'package:portfoy_takip/services/social_auth_service.dart';

/// Kayıt formundan Apple/Google ile giriş formu KAPATIR (2026-12-29).
///
/// Form kökün üstüne itilir, AuthGate yalnız kökü değiştirir: giriş başarılı
/// olduğu hâlde kişi aynı formu görüyordu. `kayit_sosyal_ustte_test` yalnız
/// düğmenin yerini denetler, bunu yakalayamaz.
void main() {
  const apple = 'Apple ile devam et';

  Future<void> formuAc(WidgetTester tester, _SosyalAuth Function() auth) async {
    tester.view.physicalSize = const Size(390 * 3, 1600 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ProviderScope(
      overrides: [authProvider.overrideWith(auth)],
      child: MaterialApp(
        locale: const Locale('tr', 'TR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // AuthGate'in yaptığı: kök, oturuma göre değişir.
        home: Consumer(builder: (context, ref, _) {
          final oturum = ref.watch(authProvider).valueOrNull != null;
          return Scaffold(
            body: oturum
                ? const Text('ANA EKRAN')
                : TextButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    ),
                    child: const Text('KAYIT AÇ'),
                  ),
          );
        }),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('KAYIT AÇ'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
  }

  testWidgets('başarılı girişte form kapanır, kök görünür', (tester) async {
    await formuAc(tester, () => _SosyalAuth(_Sonuc.basari));
    await tester.tap(find.text(apple));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsNothing);
    expect(find.text('ANA EKRAN'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('kişi Apple penceresinden vazgeçerse form açık kalır',
      (tester) async {
    await formuAc(tester, () => _SosyalAuth(_Sonuc.vazgecme));
    await tester.tap(find.text(apple));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('giriş hata verirse form açık kalır', (tester) async {
    await formuAc(tester, () => _SosyalAuth(_Sonuc.hata));
    await tester.tap(find.text(apple));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(RegisterScreen), findsOneWidget);
    // Hata bildirimi kendi süresiyle kapanır; açık sayaç kalmasın.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}

enum _Sonuc { basari, vazgecme, hata }

class _SosyalAuth extends AuthNotifier {
  _SosyalAuth(this._sonuc);
  final _Sonuc _sonuc;

  @override
  Future<AppUser?> build() async => null;

  @override
  Future<void> loginWithSocial(SocialProvider provider) async {
    final once = state;
    state = const AsyncLoading();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    state = switch (_sonuc) {
      _Sonuc.basari => AsyncData(AppUser(
          id: 'u1',
          email: 'deneme@ornek.com',
          displayName: 'Deneme',
          createdAt: DateTime(2026, 12, 29),
        )),
      _Sonuc.vazgecme => once,
      _Sonuc.hata => AsyncError(StateError('x'), StackTrace.current),
    };
  }
}
