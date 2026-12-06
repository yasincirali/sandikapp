import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoy_takip/models/asset.dart';
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/models/portfoy.dart';
import 'package:portfoy_takip/models/user_model.dart';
import 'package:portfoy_takip/providers/auth_provider.dart';
import 'package:portfoy_takip/providers/portfoy_provider.dart';
import 'package:portfoy_takip/providers/portfolio_provider.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart';
import 'package:portfoy_takip/providers/premium_provider.dart';
import 'package:portfoy_takip/screens/portfoy_yonetimi_screen.dart';
import 'package:portfoy_takip/services/remote_config_service.dart';
import 'package:portfoy_takip/widgets/para_akisi_karti.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Portföy yönetimi, Premium kapıları tur 24 (6 Ara 06:14).
///
/// 1. Premium bitince kayıtlı hedef kilit satırıyla görünür; hedef yoksa ya
///    da Premium'da satır yok; değer silinmez.
/// 2. Sınır doluyken "Yeni portföy" kilitli ve altında neden; Premium'da yok.
/// 3. Liste boşken düğme Ana kartının hemen altında (`Expanded` liste yok).
/// 4. Kartta açıklama hedef satırından önce (ekran okuyucu sırası).
const _uid = 'user-1';
const _a = 'pf-a';

final _defter = [
  Asset(
    id: '1',
    userId: _uid,
    name: 'THYAO',
    ticker: 'THYAO',
    type: AssetType.hisse,
    quantity: 5,
    purchasePrice: 300,
    currency: 'TRY',
    purchaseFxRate: 1,
    notes: '',
    isManualPrice: true,
    currentPrice: 320,
    addedDate: DateTime(2026, 3, 14),
  ),
];

class _FakeAuth extends AuthNotifier {
  @override
  Future<AppUser?> build() async => AppUser(
        id: _uid,
        email: 'test@example.com',
        displayName: 'Test',
        createdAt: DateTime(2026, 1, 1),
      );
}

class _FakePortfolio extends PortfolioNotifier {
  @override
  Future<PortfolioState> build() async =>
      PortfolioState(assets: _defter, ownerId: _uid);
}

class _FakePartners extends PartnersNotifier {
  @override
  Future<List<PartnerAccount>> build() async => const [];
}

class _Portfoyler extends PortfoylerNotifier {
  _Portfoyler(this.liste);
  final List<Portfoy> liste;
  @override
  Future<List<Portfoy>> build() async => liste;
}

const _bir = [Portfoy(id: _a, userId: _uid, ad: 'Emeklilik', sira: 1)];

Future<ProviderContainer> _kur(WidgetTester t,
    {required bool premium, List<Portfoy> liste = const []}) async {
  t.view.physicalSize = const Size(390 * 3, 844 * 3);
  t.view.devicePixelRatio = 3.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [
      authProvider.overrideWith(_FakeAuth.new),
      portfolioProvider.overrideWith(_FakePortfolio.new),
      partnersProvider.overrideWith(_FakePartners.new),
      portfoylerProvider.overrideWith(() => _Portfoyler(liste)),
      isPushAdminProvider.overrideWith((_) async => false),
      gelistiriciAnahtariSayilirProvider.overrideWithValue(false),
      gecerliPremiumHakkiProvider.overrideWithValue(null),
    ],
    child: MaterialApp(
        theme: ThemeData.dark(), home: const PortfoyYonetimiScreen()),
  ));
  final c = ProviderScope.containerOf(t.element(find.byType(MaterialApp)));
  c.read(magazaPremiumProvider.notifier).state = premium;
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
  return c;
}

const _kilitMetni = "Hedefin kayıtlı, Premium'la görünür.";
const _sinirMetni =
    "Ücretsiz planda tek portföy (Ana) var. Premium'da istediğin kadar.";
final _dugme = find.byKey(const ValueKey('portfoy-yeni-dugmesi'));
final _kilit = find.descendant(
    of: _dugme, matching: find.byIcon(Icons.lock_outline_rounded));

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initPreferencesCache();
    RemoteConfigService.testAcik = {'coklu_portfoy', 'paywall_enabled'};
    portfoyHedefSaati = () => DateTime(2026, 12, 6);
  });
  tearDown(() {
    RemoteConfigService.testAcik = {};
    portfoyHedefSaati = DateTime.now;
  });

  group('#1 kayıtlı hedef Premium bitince iz bırakır', () {
    testWidgets('ücretsiz + kayıtlı hedef: kilit satırı, değer durur',
        (t) async {
      final c = await _kur(t, premium: false, liste: _bir);
      await c
          .read(kapsamHedefiProvider(portfoyHedefKapsami(_a)).notifier)
          .set(5000);
      await t.pump();
      final satir = find.byKey(const ValueKey('portfoy-satir-$_a'));
      expect(find.descendant(of: satir, matching: find.byType(KilitSatiri)),
          findsOneWidget);
      expect(find.text(_kilitMetni), findsOneWidget,
          reason: 'Ana\'da hedef yok: yalnız bir satır');
      expect(find.textContaining('5.000'), findsNothing,
          reason: 'tutar sızmaz');
      expect(c.read(kapsamHedefiProvider(portfoyHedefKapsami(_a))), 5000);
    });

    testWidgets('ücretsiz + hedef yok: satır yok', (t) async {
      await _kur(t, premium: false, liste: _bir);
      expect(find.text(_kilitMetni), findsNothing);
    });

    testWidgets('Premium: kilit yok, hedef görünür', (t) async {
      final c = await _kur(t, premium: true, liste: _bir);
      await c
          .read(kapsamHedefiProvider(portfoyHedefKapsami(null)).notifier)
          .set(5000);
      await t.pump();
      expect(find.text(_kilitMetni), findsNothing);
      expect(find.byType(KilitSatiri), findsNothing);
    });
  });

  group('#2 sınır dolu: düğme kilitli ve nedenini söyler', () {
    testWidgets('ücretsiz: kilit ikonu ve satır', (t) async {
      await _kur(t, premium: false);
      expect(find.text(_sinirMetni), findsOneWidget);
      expect(_kilit, findsOneWidget);
      expect(
          find.descendant(of: _dugme, matching: find.byIcon(Icons.add_rounded)),
          findsNothing);
    });

    testWidgets('Premium: kilit ve satır yok', (t) async {
      await _kur(t, premium: true);
      expect(find.text(_sinirMetni), findsNothing);
      expect(_kilit, findsNothing);
      expect(
          find.descendant(of: _dugme, matching: find.byIcon(Icons.add_rounded)),
          findsOneWidget);
    });
  });

  group('#3 boş listede düğme Ana kartının altında', () {
    testWidgets('liste boş: Expanded liste yok, düğme Ana\'ya yakın',
        (t) async {
      await _kur(t, premium: false);
      expect(find.byType(ReorderableListView), findsNothing);
      final ana = t.getRect(find.byKey(const ValueKey('portfoy-satir-ana')));
      final dugme = t.getRect(_dugme);
      expect(dugme.top - ana.bottom, lessThan(40),
          reason: 'arada ölü boşluk yok');
      expect(dugme.bottom, lessThan(844 / 2), reason: 'ekranın dibinde değil');
    });

    testWidgets('liste dolu: yerleşim eski (liste var, düğme altta)',
        (t) async {
      await _kur(t, premium: true, liste: _bir);
      expect(find.byType(ReorderableListView), findsOneWidget);
      expect(t.getRect(_dugme).bottom, greaterThan(844 * 0.8));
    });
  });

  testWidgets('#4 Ana kartında açıklama hedef satırından önce', (t) async {
    await _kur(t, premium: true);
    final ana = find.byKey(const ValueKey('portfoy-satir-ana'));
    final aciklama = find.descendant(
        of: ana, matching: find.textContaining('Portföy seçmeden'));
    final hedef =
        find.descendant(of: ana, matching: find.text('Hedef belirle'));
    expect(aciklama, findsOneWidget);
    expect(hedef, findsOneWidget);
    expect(t.getRect(aciklama).bottom, lessThanOrEqualTo(t.getRect(hedef).top));
  });
}
