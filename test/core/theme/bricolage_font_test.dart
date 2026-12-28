import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Confere o arquivo embarcado, como em
/// `openspec/changes/archive/2026-12-28-ds-cume/prova/fonte_test.dart`. Um recorte futuro da
/// fonte precisa passar aqui sem mudança.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const family = 'BricolageGrotesque';
  const tabular = [FontFeature.tabularFigures(), FontFeature.liningFigures()];

  setUpAll(
    () =>
        (FontLoader(family)..addFont(
              rootBundle.load('assets/fonts/BricolageGrotesque-Variable.ttf'),
            ))
            .load(),
  );

  double width(
    String text, {
    List<FontFeature>? features,
    List<FontVariation>? axes,
    String font = family,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: font,
          fontSize: 48,
          fontFeatures: features,
          fontVariations: axes,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    addTearDown(painter.dispose);
    return painter.width;
  }

  test('a fonte carrega do pacote, com a licença', () async {
    expect(
      width('184.213,56'),
      isNot(width('184.213,56', font: 'FlutterTest')),
    );
    expect(
      await rootBundle.loadString('assets/fonts/BricolageGrotesque-OFL.txt'),
      contains('SIL Open Font License'),
    );
  });

  test('algarismos tabulares têm a mesma largura', () {
    final loose = {for (var d = 0; d < 10; d++) width('$d' * 10)};
    final fixed = {
      for (var d = 0; d < 10; d++) width('$d' * 10, features: tabular),
    };
    expect(loose.length, greaterThan(1));
    expect(fixed, hasLength(1));
  });

  test('os eixos wght, wdth e opsz respondem', () {
    for (final (axis, values) in [
      ('wght', [400.0, 650.0, 800.0]),
      ('wdth', [96.0, 98.0, 100.0]),
      ('opsz', [12.0, 48.0, 96.0]),
    ]) {
      final widths = {
        for (final v in values)
          width('Patrimônio 184.213', axes: [FontVariation(axis, v)]),
      };
      expect(widths, hasLength(3), reason: axis);
    }
  });

  test('glifos do português e o menos tipográfico existem', () {
    final missing = width('\u{10FFFD}');
    for (final glyph in 'çãõáéíóúâêôàÇÃR\$%+\u2212\u2014\u2022\u2009'.split(
      '',
    )) {
      expect(width(glyph), isNot(missing), reason: 'glifo "$glyph"');
    }
  });
}
