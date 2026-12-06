import 'dart:async';

import 'helpers/kaynak.dart';

import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoy_takip/main.dart' show SandikApp;
import 'package:portfoy_takip/models/asset_type.dart';
import 'package:portfoy_takip/models/saatli_bildirim.dart';
import 'package:portfoy_takip/models/user_model.dart';
import 'package:portfoy_takip/models/varlik_kimligi.dart';
import 'package:portfoy_takip/providers/auth_provider.dart';
import 'package:portfoy_takip/providers/preferences_provider.dart';
import 'package:portfoy_takip/providers/premium_provider.dart'
    show denemeHakkiGunuProvider;
import 'package:portfoy_takip/providers/quiet_hours_provider.dart';
import 'package:portfoy_takip/providers/saatli_bildirim_provider.dart';
import 'package:portfoy_takip/services/fiyat_kaynagi.dart' show OlcekHafizasi;
import 'package:portfoy_takip/services/price_service.dart';
import 'package:portfoy_takip/services/saatli_bildirim_service.dart';
import 'package:portfoy_takip/services/symbol_search_service.dart';
import 'package:portfoy_takip/theme/sandik.dart';
import 'package:portfoy_takip/widgets/saatli_bildirim.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// Ar-Ge turu 27 (2026-12-07_0206) saatli bildirim akış düzeltmeleri:
/// 1 Premium'u biten Kaydet → paywall (sessiz kapanış değil), 2 Kaydet
/// çarktaki saati ekler, 3 Sil → "Geri al", 4 hata satırı ikon + duyuru,
/// 5 beş varlık doluyken "5/5" ve soluk seçici satırları.

Object? _kaydetHatasi;
List<({String symbol, String label, List<int> saatler})> _kaydedilen = [];
List<String> _silinen = [];

SaatliBildirim _b(String s, {List<int> saatler = const [540, 900]}) =>
    SaatliBildirim(
      id: 'id_$s',
      userId: 'u',
      symbol: s,
      label: 'Ad $s',
      saatler: saatler,
      createdAt: DateTime(2026, 11, 26),
    );

class _Saatli extends SaatliBildirimlerNotifier {
  _Saatli([this.ilk = const []]);
  final List<SaatliBildirim> ilk;

  @override
  Future<List<SaatliBildirim>> build() async => ilk;

  @override
  Future<SaatliBildirim> kaydet({
    required String userId,
    required String symbol,
    required String label,
    required List<int> saatler,
  }) async {
    if (_kaydetHatasi case final e?) throw e;
    _kaydedilen.add((symbol: symbol, label: label, saatler: [...saatler]));
    return SaatliBildirim(
        id: 'x',
        userId: userId,
        symbol: symbol,
        label: label,
        saatler: saatler,
        createdAt: DateTime(2026, 12, 7));
  }

  @override
  Future<void> sil(String id) async => _silinen.add(id);
}

class _Sessiz extends QuietHoursNotifier {
  @override
  Future<QuietHours> build() async => const QuietHours();
}

class _Auth extends AuthNotifier {
  @override
  Future<AppUser?> build() async => AppUser(
        id: 'u',
        email: 'test@example.com',
        displayName: 'Deneme',
        createdAt: DateTime(2026, 1, 1),
      );
}

/// Sayfa gerçek akıştaki gibi bir rotada açılır: kapanışın sonucu (`true`
/// = paywall) ve kapanıştan sonra yaşayan snack görülebilsin.
Future<Future<bool?> Function()> _pump(
  WidgetTester tester, {
  SaatliBildirim? mevcut,
  OzellikDurumu durum = OzellikDurumu.acik,
  double genislik = 390,
  double olcek = 1,
}) async {
  tester.view.physicalSize = Size(genislik * 3, 844 * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  Future<bool?>? sonuc;
  late BuildContext kok;
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authProvider.overrideWith(_Auth.new),
      saatliBildirimlerProvider.overrideWith(_Saatli.new),
      quietHoursProvider.overrideWith(_Sessiz.new),
      saatliBildirimDurumuProvider.overrideWithValue(durum),
    ],
    child: MaterialApp(
      theme: SandikApp.buildTheme(SandikPalette.light, Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(olcek)),
        child: child!,
      ),
      home: Scaffold(body: Builder(builder: (c) {
        kok = c;
        return const SizedBox.expand();
      })),
    ),
  ));
  return () {
    sonuc = Navigator.of(kok).push<bool>(MaterialPageRoute(
      builder: (_) => Scaffold(
        body: SaatSecimSayfasi(
          sembol: 'THYAO.IS',
          ad: 'Türk Hava Yolları',
          mevcut: mevcut,
        ),
      ),
    ));
    return sonuc!;
  };
}

Future<Future<bool?>> _ac(WidgetTester tester,
    {SaatliBildirim? mevcut,
    OzellikDurumu durum = OzellikDurumu.acik,
    double genislik = 390,
    double olcek = 1}) async {
  final ac = await _pump(tester,
      mevcut: mevcut, durum: durum, genislik: genislik, olcek: olcek);
  await tester.pump();
  final sonuc = ac();
  await tester.pumpAndSettle();
  // Uygulamada oturum sayfa açılmadan çözülmüş olur.
  await ProviderScope.containerOf(tester.element(find.byType(SaatSecimSayfasi)))
      .read(authProvider.future);
  await tester.pumpAndSettle();
  return sonuc;
}

final _kaydet = find.byKey(const ValueKey('saatliKaydet'));

Future<void> _bas(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    _kaydetHatasi = null;
    _kaydedilen = [];
    _silinen = [];
  });

  group('1 · Premium\'u biten Kaydet', () {
    testWidgets('sunucu saatli_siniri + kilitli → sayfa true ile kapanır',
        (tester) async {
      _kaydetHatasi = const PostgrestException(
          message: 'saatli_siniri: premium yok', code: '54000');
      final sonuc = await _ac(tester,
          mevcut: _b('THYAO.IS'), durum: OzellikDurumu.kilitli);
      await _bas(tester, _kaydet);
      expect(find.byType(SaatSecimSayfasi), findsNothing);
      expect(await sonuc, isTrue);
    });

    testWidgets('kilit yoksa sınır cümlesi, sayfa açık kalır', (tester) async {
      _kaydetHatasi = const PostgrestException(
          message: 'saatli_siniri: en fazla 5', code: '54000');
      await _ac(tester, mevcut: _b('THYAO.IS'));
      await _bas(tester, _kaydet);
      expect(find.byType(SaatSecimSayfasi), findsOneWidget);
      expect(find.byKey(const ValueKey('saatliHata')), findsOneWidget);
    });

    test('çağıran true sonucunda paywall\'u açar (KilitSatiri.ac)', () {
      final k = ekranKaynagiSync('lib/widgets/saatli_bildirim.dart');
      final akis = k.substring(k.indexOf('Future<void> saatliBildirimAkisi('),
          k.indexOf('String saatliHataMetni('));
      expect(akis, contains('await showSandikSheet<bool>('));
      expect(
          akis,
          matches(RegExp(r'if \(kilitlendi == true && context\.mounted\) \{\s*'
              r'KilitSatiri\.ac\(context, kaynak: saatliKaynak, '
              r'ozellik: saatliKaynak\);')));
      expect(k, contains('Navigator.pop(context, true);'));
    });
  });

  group('2 · Kaydet çarktaki saati ekler', () {
    testWidgets('boş liste: Kaydet etkin, "09:00\'i ekle ve kaydet" → [540]',
        (tester) async {
      await _ac(tester);
      expect(find.text("09:00'i ekle ve kaydet"), findsOneWidget);
      await _bas(tester, _kaydet);
      expect(_kaydedilen.single.saatler, [540]);
    });

    testWidgets('düzenleme: çarka dokunulmadan "Kaydet"; çevrilince eklenir',
        (tester) async {
      await _ac(tester, mevcut: _b('THYAO.IS'));
      // Dokunulmamış çarktaki ilk boş adım sessizce eklenmez.
      expect(find.text('Kaydet'), findsOneWidget);
      tester
          .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
          .onDateTimeChanged(DateTime(2026, 12, 7, 10, 30));
      await tester.pump();
      expect(find.text("10:30'i ekle ve kaydet"), findsOneWidget);
      await _bas(tester, _kaydet);
      expect(_kaydedilen.single.saatler, [540, 630, 900]);
    });

    testWidgets('çarktaki saat listedeyse düğme "Kaydet", eklemez',
        (tester) async {
      await _ac(tester, mevcut: _b('THYAO.IS'));
      tester
          .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
          .onDateTimeChanged(DateTime(2026, 12, 7, 9));
      await tester.pump();
      expect(find.text('Kaydet'), findsOneWidget);
      await _bas(tester, _kaydet);
      expect(_kaydedilen.single.saatler, [540, 900]);
    });

    testWidgets('3.1× yazı, 320 pt: uzun düğme metni kırılır, kesilmez',
        (tester) async {
      await _ac(tester, genislik: 320, olcek: 3.1);
      expect(tester.takeException(), isNull);
      final metin = find.text("09:00'i ekle ve kaydet");
      await tester.ensureVisible(metin);
      await tester.pumpAndSettle();
      final p = tester.renderObject<RenderParagraph>(metin);
      expect(p.didExceedMaxLines, isFalse);
      expect(p.size.height, lessThanOrEqualTo(tester.getSize(_kaydet).height));
      expect(tester.takeException(), isNull);
    });
  });

  group('3 · Sil → Geri al', () {
    testWidgets('silince snack + Geri al aynı kaydı yeniden yazar',
        (tester) async {
      final m = _b('THYAO.IS', saatler: const [480, 1020]);
      await _ac(tester, mevcut: m);
      final sil = find.byKey(const ValueKey('saatliSil'));
      // Yıkıcı görünür: çöp simgesi.
      expect(
          find.descendant(
              of: sil, matching: find.byIcon(Icons.delete_outline_rounded)),
          findsOneWidget);
      await _bas(tester, sil);
      expect(_silinen, ['id_THYAO.IS']);
      expect(find.byType(SaatSecimSayfasi), findsNothing);
      expect(find.text('Saatli bildirim silindi'), findsOneWidget);
      expect(tester.widget<SnackBar>(find.byType(SnackBar)).duration,
          const Duration(seconds: 5));
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      final geri = _kaydedilen.single;
      expect((geri.symbol, geri.label), ('THYAO.IS', 'Ad THYAO.IS'));
      expect(geri.saatler, [480, 1020]);
    });
  });

  group('4 · hata satırı', () {
    testWidgets('ikon + liveRegion', (tester) async {
      _kaydetHatasi = Exception('ağ');
      await _ac(tester, mevcut: _b('THYAO.IS'));
      await _bas(tester, _kaydet);
      expect(find.byKey(const ValueKey('saatliHataIkon')), findsOneWidget);
      expect(
          find.ancestor(
              of: find.byKey(const ValueKey('saatliHata')),
              matching: find.byWidgetPredicate(
                  (w) => w is Semantics && w.properties.liveRegion == true)),
          findsOneWidget);
    });
  });

  group('5 · beş varlık dolu', () {
    testWidgets('bölüm: "+" yerine 5/5, ekran okuyucuya tam cümle',
        (tester) async {
      final h = tester.ensureSemantics();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          authProvider.overrideWith(_Auth.new),
          saatliBildirimServiceProvider.overrideWithValue(SaatliBildirimService(
              _Store([for (var i = 0; i < 5; i++) _b('S$i')]))),
          paywallVisibleProvider.overrideWithValue(true),
          premiumErisimProvider.overrideWithValue(true),
          isPushAdminProvider.overrideWith((ref) async => false),
          denemeHakkiGunuProvider.overrideWith((ref) async => null),
        ],
        child: const MaterialApp(
          home: Scaffold(
              body: SingleChildScrollView(child: SaatliBildirimBolumu())),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('saatliEkle')), findsNothing);
      expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('saatliVarlikSayac')))
              .data,
          '5/5');
      expect(find.bySemanticsLabel(RegExp('^5 varlık, En fazla 5 varlık')),
          findsOneWidget);
      h.dispose();
    });

    group('seçici', () {
      setUp(() async {
        SharedPreferences.setMockInitialValues({});
        await initPreferencesCache();
        SymbolSearchService.clearCacheForTest();
        PriceService.instance.sonBilinenFiyatlariTemizle();
        OlcekHafizasi.instance.temizle();
      });

      Future<Future<SaatliSecim?> Function()> kur(
          WidgetTester t, List<SaatliBildirim> liste) async {
        t.view.physicalSize = const Size(390 * 3, 844 * 3);
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        late BuildContext kok;
        await t.pumpWidget(ProviderScope(
          overrides: [
            saatliBildirimlerProvider.overrideWith(() => _Saatli(liste)),
          ],
          child: MaterialApp(
            theme: SandikApp.buildTheme(SandikPalette.light, Brightness.light),
            home: Scaffold(body: Builder(builder: (c) {
              kok = c;
              return const SizedBox.expand();
            })),
          ),
        ));
        return () => Navigator.of(kok).push<SaatliSecim>(MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: SingleChildScrollView(
                    child: SaatliVarlikSecici(kendi: [
                  VarlikKimligi(
                      ticker: 'S0',
                      name: 'Saatli varlık',
                      type: AssetType.hisse,
                      currency: 'TRY'),
                  VarlikKimligi(
                      ticker: 'ASELS.IS',
                      name: 'Aselsan',
                      type: AssetType.hisse,
                      currency: 'TRY'),
                ])),
              ),
            ));
      }

      Future<void> bekle(WidgetTester t) async {
        for (var i = 0; i < 6; i++) {
          await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)));
          await t.pump(const Duration(milliseconds: 50));
        }
      }

      Finder opak(String ad) =>
          find.ancestor(of: find.text(ad), matching: find.byType(Opacity));

      testWidgets('dolu: üstte sınır cümlesi, yeni varlık soluk ve dokunulmaz',
          (t) async {
        final ac = await kur(t, [for (var i = 0; i < 5; i++) _b('S$i')]);
        await t.pump();
        final sonuc = ac();
        await bekle(t);
        expect(find.byKey(const ValueKey('saatliSeciciDolu')), findsOneWidget);
        expect(
            find.text('En fazla 5 varlık, varlık başına 5 saat seçebilirsin.'),
            findsOneWidget);
        expect(opak('Aselsan'), findsOneWidget);
        expect(opak('Saatli varlık'), findsNothing);
        await t.tap(find.text('Aselsan'), warnIfMissed: false);
        await bekle(t);
        expect(find.byType(SaatliVarlikSecici), findsOneWidget);
        // Saatlisi olan satır düzenlemek için seçilebilir.
        await t.tap(find.text('Saatli varlık'));
        await bekle(t);
        expect((await sonuc)?.sembol, 'S0');
      });

      testWidgets('dolu değil: cümle yok, satırlar soluk değil', (t) async {
        final ac = await kur(t, [_b('S0')]);
        await t.pump();
        unawaited(ac());
        await bekle(t);
        expect(find.byKey(const ValueKey('saatliSeciciDolu')), findsNothing);
        expect(opak('Aselsan'), findsNothing);
      });
    });
  });
}

class _Store implements SaatliBildirimStore {
  _Store(this.liste);
  final List<SaatliBildirim> liste;

  @override
  Future<void> yoklama() async {}

  @override
  Future<List<Map<String, dynamic>>> select(String userId) async => [
        for (final b in liste)
          {
            ...b.toInsertMap(),
            'id': b.id,
            'created_at': b.createdAt.toIso8601String()
          },
      ];

  @override
  Future<Map<String, dynamic>> insert(Map<String, dynamic> row) =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> updateSaatler(String id, List<int> saatler) =>
      throw UnimplementedError();

  @override
  Future<void> delete(String id) async {}
}
