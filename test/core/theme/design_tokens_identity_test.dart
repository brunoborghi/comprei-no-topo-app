import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('design-tokens.json publishes graphite canvas and warm paper canvas', () {
    final file = File('openspec/contracts/design-tokens.json');
    expect(file.existsSync(), isTrue);

    final decoded = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final themes = decoded['brand']['themes'] as Map<String, dynamic>;
    final dark = themes['dark']['colors'] as Map<String, dynamic>;
    final light = themes['light']['colors'] as Map<String, dynamic>;

    expect(dark['canvas'], '#101114');
    expect(light['canvas'], '#F4F1EA');
    expect(light['chrome'], '#16141A');
    expect(decoded['brand']['highContrast'], isA<Map<String, dynamic>>());
    expect(decoded['typography']['scale']['kpiValue']['px'], 28);
    expect(decoded['typography']['scale']['kpiValue']['mobilePx'], 24);
    expect(decoded['sourceOfTruth'], 'flutter');
  });
}
