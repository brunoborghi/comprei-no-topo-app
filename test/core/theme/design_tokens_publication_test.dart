import 'dart:convert';
import 'dart:io';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../tool/design/publish_tokens.dart' hide main;

/// Nomes declarados numa classe de tema, sem os apelidos.
Set<String> _declared(
  String file,
  String type,
  RegExp member, {
  Set<String> except = const {},
}) {
  final source = File('lib/core/theme/$file').readAsStringSync();
  final start = source.indexOf(RegExp('class $type\\b'));
  final body = source.substring(start, source.indexOf('\n}', start));
  return {for (final match in member.allMatches(body)) match[1]!}
    ..removeAll(except);
}

void main() {
  test('design-tokens.json é igual ao tema', () {
    final published = File(tokensPath)
        .readAsStringSync()
        .replaceAll('\r\n', '\n');
    final expected = encodeTokens(designTokens());
    const hint = 'Rode: flutter test tool/design/publish_tokens.dart';
    expect(jsonDecode(published), jsonDecode(expected), reason: hint);
    expect(published, expected, reason: hint);
  });

  test('nenhum token do tema fica fora da publicação', () {
    final color = RegExp(r'^  final Color (\w+);', multiLine: true);
    expect(
      semanticColors(CntColors.dark).keys.toSet(),
      _declared('cnt_theme.dart', 'CntColors', color),
    );
    expect(
      auroraColors.keys.toSet(),
      _declared(
        'cnt_aurora.dart',
        'CntAurora',
        RegExp(r'^  static const (\w+) = Color', multiLine: true),
      ),
    );
    expect(
      textRoles(CntTheme.darkTextStyles).keys.toSet(),
      _declared(
        'cnt_theme.dart',
        'CntTextStyles',
        RegExp(r'^  final TextStyle (\w+);', multiLine: true),
      ),
    );
    final constant = RegExp(
      r'^  static const (\w+) = [\d.]+;',
      multiLine: true,
    );
    for (final (type, tokens) in [
      ('CntSpace', spaceTokens),
      ('CntRadius', radiusTokens),
      ('CntStroke', strokeTokens),
      ('CntSize', sizeTokens),
      ('CntArrange', arrangeTokens),
      ('CntLayer', layerTokens),
      ('CntOpacity', opacityTokens),
    ]) {
      expect(
        tokens.keys.toSet(),
        _declared('cnt_tokens.dart', type, constant),
        reason: type,
      );
    }
    expect(
      chartTokens.keys.toSet(),
      _declared('cnt_chart_theme.dart', 'CntChartTheme', constant),
    );
    expect(durationTokens.keys.toSet(), {
      ..._declared(
        'cnt_tokens.dart',
        'CntMotion',
        RegExp(r'^  final Duration (\w+);', multiLine: true),
      ),
      ..._declared(
        'cnt_tokens.dart',
        'CntMotion',
        RegExp(r'^  static const (\w+) = Duration', multiLine: true),
      ),
    });
    expect(
      curveTokens.keys.toSet(),
      _declared(
        'cnt_tokens.dart',
        'CntMotion',
        RegExp(r'^  static const Curve (\w+) =', multiLine: true),
      ),
    );
  });

  test('os eixos usados cabem na fonte recortada', () {
    final tokens = designTokens();
    final identity = tokens['identity']! as Map<String, Object>;
    final axes = identity['displayAxes']! as Map<String, List<num>>;
    expect(axes, {
      'opsz': [12, 96],
      'wdth': [96, 100],
      'wght': [400, 800],
    });
    for (final mobile in [false, true]) {
      final roles = textRoles(
        CntTextStyles.fromColors(CntColors.dark, isMobile: mobile),
      );
      for (final MapEntry(:key, value: style) in roles.entries) {
        if (style.fontFamily != CntTheme.displayFontFamily) continue;
        expect(style.fontSize, greaterThanOrEqualTo(16), reason: key);
        for (final axis in style.fontVariations!) {
          final [low, high] = axes[axis.axis]!;
          expect(axis.value, inInclusiveRange(low, high), reason: key);
        }
      }
    }
  });
}
