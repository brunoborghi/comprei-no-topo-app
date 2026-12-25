import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Raios públicos acompanham o tema Flutter', () {
    final r = jsonDecode(
      File('openspec/contracts/design-tokens.json').readAsStringSync(),
    )['layout']['radii'];
    expect(r['compact'], CntRadius.compact);
    expect(r['control'], CntRadius.control);
    expect(r['md'], CntRadius.panel);
    for (final key in ['kpiCard', 'sectionCard', 'lg']) {
      expect(r[key], CntRadius.card);
    }
    for (final key in ['modal', 'bottomSheet']) {
      expect(r[key], CntRadius.overlay);
    }
  });
  test(
    'design-tokens.json publishes graphite canvas and white canvas',
    () {
      final file = File('openspec/contracts/design-tokens.json');
      expect(file.existsSync(), isTrue);

      final decoded =
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final themes = decoded['brand']['themes'] as Map<String, dynamic>;
      final dark = themes['dark']['colors'] as Map<String, dynamic>;
      final light = themes['light']['colors'] as Map<String, dynamic>;

      expect(dark['canvas'], '#101114');
      for (final token in ['canvas', 'bg', 'surface', 'card']) {
        expect(light[token], '#FFFFFF');
      }
      expect(light['chrome'], '#16141A');
      expect(decoded['brand']['highContrast'], isA<Map<String, dynamic>>());
      expect(decoded['typography']['scale']['kpiValue']['px'], 28);
      expect(decoded['typography']['scale']['kpiValue']['mobilePx'], 24);
      expect(decoded['sourceOfTruth'], 'flutter');
    },
  );
}
