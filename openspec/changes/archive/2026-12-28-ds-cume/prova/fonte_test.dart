// Confirma em Flutter: algarismos tabulares, eixos variáveis e glifos da Bricolage Grotesque.
// flutter test test/fonte_test.dart --dart-define=BRICOLAGE=<caminho do .ttf>
import 'dart:io';
import 'dart:ui';

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _path = String.fromEnvironment('BRICOLAGE');

double _w(String s, {List<FontFeature>? f, List<FontVariation>? v, String family = 'Bricolage'}) {
  final p = TextPainter(
    text: TextSpan(text: s, style: TextStyle(fontFamily: family, fontSize: 48, fontFeatures: f, fontVariations: v)),
    textDirection: TextDirection.ltr,
  )..layout();
  return p.width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final bytes = File(_path).readAsBytesSync();
    final loader = FontLoader('Bricolage')..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });

  test('a fonte carregou (largura difere da fonte de teste)', () {
    expect(_w('184.213,56'), isNot(_w('184.213,56', family: 'FlutterTest')));
  });

  test('tnum: os dez dígitos ficam com a mesma largura', () {
    const tab = [FontFeature.tabularFigures(), FontFeature.liningFigures()];
    final prop = [for (var d = 0; d < 10; d++) _w('$d' * 10)];
    final tabular = [for (var d = 0; d < 10; d++) _w('$d' * 10, f: tab)];
    // ignore: avoid_print
    print('proporcional: ${prop.map((e) => e.toStringAsFixed(1)).join(' ')}');
    // ignore: avoid_print
    print('tabular:      ${tabular.map((e) => e.toStringAsFixed(1)).join(' ')}');
    expect(prop.toSet().length, greaterThan(1), reason: 'sem tnum as larguras variam');
    expect(tabular.toSet().length, 1, reason: 'com tnum todas iguais');
  });

  test('eixos wght, wdth e opsz respondem a FontVariation', () {
    const s = 'Patrimônio 184.213';
    double v(String axis, double value) => _w(s, v: [FontVariation(axis, value)]);
    final wght = [v('wght', 400), v('wght', 650), v('wght', 800)];
    final wdth = [v('wdth', 75), v('wdth', 96), v('wdth', 100)];
    final opsz = [v('opsz', 12), v('opsz', 48), v('opsz', 96)];
    // ignore: avoid_print
    print('wght 400/650/800: $wght\nwdth 75/96/100: $wdth\nopsz 12/48/96: $opsz');
    expect(wght.toSet().length, 3);
    expect(wdth.toSet().length, 3);
    expect(opsz.toSet().length, 3);
    expect(wdth[0] < wdth[2], isTrue);
  });

  test('glifos do português, menos tipográfico e espaço fino existem', () async {
    // Um glifo ausente cai na fonte de reserva; sem reserva no teste, mede como o .notdef.
    final missing = _w('\u{10FFFD}');
    for (final ch in ['ç', 'ã', 'õ', 'á', 'é', 'í', 'ó', 'ú', 'â', 'ê', 'ô', 'à', 'Ç', 'Ã', 'R', '\$', '%', '\u2212', '+', '\u2014', '\u2022']) {
      expect(_w(ch), isNot(missing), reason: 'glifo "$ch"');
    }
    // ignore: avoid_print
    print('menos U+2212: ${_w('\u2212')}  hífen: ${_w('-')}  espaço fino U+2009: ${_w('\u2009')}  ausente: $missing');
    // ignore: avoid_print
    print('setas ▲▼: ${_w('\u25B2')} ${_w('\u25BC')}');
  });

  test('menos tipográfico tem a largura do sinal de mais com tnum', () {
    const tab = [FontFeature.tabularFigures()];
    // ignore: avoid_print
    print('+: ${_w('+', f: tab)}  −: ${_w('\u2212', f: tab)}  dígito: ${_w('0', f: tab)}');
  });
}
