import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/golden_config_web.dart'
    if (dart.library.io) 'support/golden_config.dart';

/// Vale para todos os testes: carrega as fontes do produto e configura os
/// testes de imagem de `test/golden`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (kIsWeb) return testMain();
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<void> load(String family, List<String> files) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load(file));
    }
    return loader.load();
  }

  await load('IBM Plex Sans', [
    for (final weight in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/IBMPlexSans-$weight.ttf',
  ]);
  await load('IBM Plex Mono', ['assets/fonts/IBMPlexMono-Regular.ttf']);
  await load('BricolageGrotesque', [
    'assets/fonts/BricolageGrotesque-Variable.ttf',
  ]);
  const lucide = 'packages/lucide_icons_flutter';
  await load('$lucide/Lucide', ['$lucide/assets/lucide.ttf']);
  await load('$lucide/Lucide400', [
    '$lucide/assets/build_font/LucideVariable-w400.ttf',
  ]);
  await load('MaterialIcons', ['fonts/MaterialIcons-Regular.otf']);
  return runWithGoldenConfig(() async => testMain());
}
