import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `/indir/` kapısı (docs/indir/index.html) App Store bağlantısı (2026-10-25).
///
/// App Store Connect Kampanyalar raporu utm_*'i saymaz, yalnız `pt` + `ct`
/// okur. Kapı ct/pt'yi YALNIZ `PT` doluyken (ve utm_source varken) ekler;
/// PT boşken bağlantı eskisinin birebir aynısı kalır. ct en fazla 40
/// karakter (ASC sınırı). Sayfanın kendi `<script>`'i node'da sahte
/// DOM ile koşulur; node yoksa (yerel makine) o testler atlanır, CI taşır.
void main() {
  final html = File('docs/indir/index.html')
      .readAsStringSync()
      .replaceAll('\r\n', '\n');
  final betik = RegExp(r'<script>(.*?)</script>', dotAll: true)
      .firstMatch(html)!
      .group(1)!;
  const ptSatiri = "var PT = '';";

  final node = Process.runSync('node', ['--version'], runInShell: true);
  final nodeVar = node.exitCode == 0;

  /// Betiği [arama] ile koşar, [dugme] düğmesinin son durumunu döner
  /// (href, hidden, className, yönlendirme hedefi).
  Map<String, dynamic> kos(String arama,
      {String pt = '', String ua = 'Mozilla/5.0 (Macintosh)'}) {
    final kod = betik.replaceFirst(ptSatiri, 'var PT = ${jsonEncode(pt)};');
    final r = Process.runSync('node', [
      '-e',
      'const el={};'
          'const H={ios:"https://apps.apple.com/tr/app/id6786837699",'
          'android:"https://play.google.com/store/apps/details?id=com.sandik.app"};'
          'function e(id){return el[id]||(el[id]={href:H[id]||"#",style:{},hidden:false,className:"",textContent:""});}'
          'let git=null;'
          'globalThis.document={getElementById:e};'
          'globalThis.location={search:${jsonEncode(arama)},replace(u){git=u;}};'
          'Object.defineProperty(globalThis,"navigator",{value:{userAgent:${jsonEncode(ua)}}});'
          'globalThis.setTimeout=function(f){f();};'
          'eval(${jsonEncode(kod)});'
          'process.stdout.write(JSON.stringify({ios:e("ios"),android:e("android"),git}));',
    ]);
    expect(r.exitCode, 0, reason: '${r.stderr}');
    return jsonDecode(r.stdout as String) as Map<String, dynamic>;
  }

  String iosHref(String arama, {String pt = ''}) =>
      (kos(arama, pt: pt)['ios'] as Map)['href'] as String;

  test('PT sabiti betiğin başında ve bugün boş', () {
    expect(betik, contains(ptSatiri));
    // ct/pt ekleme PT koşuluna bağlı; koşulsuz ekleme kalıbı yok.
    expect(betik, contains('if (PT && kaynak)'));
    expect(betik, contains('.slice(0, 40)'));
  });

  test('PT boş: yalnız utm, ct/pt yok (eski davranış)', () {
    final h = iosHref('?utm_source=paylasim&utm_campaign=kart&kod=AB12');
    expect(h,
        'https://apps.apple.com/tr/app/id6786837699?utm_source=paylasim&utm_campaign=kart');
    expect(iosHref(''), 'https://apps.apple.com/tr/app/id6786837699');
  }, skip: nodeVar ? false : 'node yok');

  test('PT dolu: ct = kaynak_kampanya, pt eklenir; utm kalır', () {
    final h = iosHref('?utm_source=grafik_paylas&utm_campaign=grafik',
        pt: '123456');
    final u = Uri.parse(h);
    expect(u.queryParameters['utm_source'], 'grafik_paylas');
    expect(u.queryParameters['ct'], 'grafik_paylas_grafik');
    expect(u.queryParameters['pt'], '123456');
    final yalnizKaynak = Uri.parse(iosHref('?utm_source=ortak', pt: '1'));
    expect(yalnizKaynak.queryParameters['ct'], 'ortak');
  }, skip: nodeVar ? false : 'node yok');

  test('PT dolu: ct en fazla 40 karakter; utm_source yoksa eklenmez', () {
    final uzun = Uri.parse(iosHref(
        '?utm_source=${'a' * 30}&utm_campaign=${'b' * 30}',
        pt: '1'));
    expect(uzun.queryParameters['ct']!.length, 40);
    final kaynaksiz = iosHref('?utm_campaign=x', pt: '1');
    expect(kaynaksiz.contains('ct='), isFalse);
    expect(kaynaksiz.contains('pt='), isFalse);
  }, skip: nodeVar ? false : 'node yok');

  // 2026-12-07: Play herkese açık; bekleme listesi kalktı, Android Play'e gider.
  const android = 'Mozilla/5.0 (Linux; Android 14; Pixel 7)';
  test('Bekleme listesi yok, Play düğmesi HTML\'de görünür', () {
    expect(html, isNot(contains('bekleme listesi')));
    expect(html, contains('id="android" href="https://play.google.com/store/apps/details?id=com.sandik.app"'));
  });

  test('utm Play referrer\'ına kodlanır; ct/pt referrer\'a girmez', () {
    final s = kos('?utm_source=grafik_paylas&utm_campaign=grafik', pt: '123');
    final u = Uri.parse((s['android'] as Map)['href'] as String);
    expect(u.queryParameters['id'], 'com.sandik.app');
    expect(u.queryParameters['referrer'],
        'utm_source=grafik_paylas&utm_campaign=grafik');
  }, skip: nodeVar ? false : 'node yok');

  test('Android cihaz: Play birincil, iOS gizli, kodsuzsa Play\'e geçer', () {
    final s = kos('?utm_source=web', ua: android);
    expect((s['android'] as Map)['className'], 'btn');
    expect((s['ios'] as Map)['hidden'], isTrue);
    expect(s['git'], startsWith('https://play.google.com/'));
    final kodlu = kos('?kod=AB12', ua: android);
    expect(kodlu['git'], isNull);
  }, skip: nodeVar ? false : 'node yok');

  test('Masaüstü: iki düğme de görünür, yönlendirme yok', () {
    final s = kos('');
    expect((s['ios'] as Map)['hidden'], isFalse);
    expect((s['android'] as Map)['className'], '');
    expect(s['git'], isNull);
    expect((s['android'] as Map)['href'],
        'https://play.google.com/store/apps/details?id=com.sandik.app');
  }, skip: nodeVar ? false : 'node yok');
}
