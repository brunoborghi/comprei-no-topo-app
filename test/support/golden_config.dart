import 'package:alchemist/alchemist.dart';

/// Imagens versionadas ao lado do teste, com o texto em blocos. Com
/// `--dart-define=GOLDEN_TEXT=true` saem também as de texto real, em
/// `build/golden`, só para olhar.
T runWithGoldenConfig<T>(T Function() run) => AlchemistConfig.runWithConfig(
  config: AlchemistConfig(
    ciGoldensConfig: CiGoldensConfig(
      filePathResolver: (name, _) => '$name.png',
    ),
    platformGoldensConfig: PlatformGoldensConfig(
      enabled: const bool.fromEnvironment('GOLDEN_TEXT'),
      filePathResolver: (name, _) => '../../build/golden/$name.png',
    ),
  ),
  run: run,
);
