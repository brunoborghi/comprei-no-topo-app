// Os próximos passos da Travessia ligados aos motores, com uma carteira de
// teste, e a nota no Widgetbook, com dados falsos. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/travessia_5_app_capture.dart
import 'package:comprei_no_topo_app/app/journey.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_habitos_prototype.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_nota.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/journey_app.dart';
import '../support/journey_fixture.dart';
import '../support/journey_income_fixture.dart';
import '../support/journey_steps_fixture.dart';
import '../support/journey_tops_fixture.dart';

const _folder =
    '../../openspec/changes/archive/2026-12-29-travessia-5-narracao/evidencias/app';
const _capture = Key('capture');

class _Portfolio extends Mock implements PortfolioBloc {}

void main() {
  late SharedDevicePreferences preferences;
  late HeldMarket market;
  late FakeJourneySettings settings;
  setUp(() async {
    await getIt.reset();
    addTearDown(getIt.reset);
    SharedPreferences.setMockInitialValues({});
    preferences = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    market = HeldMarket();
    settings = FakeJourneySettings();
    registerJourney(
      market: market,
      settings: settings,
      preferences: preferences,
    );
  });

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    required double width,
    required double height,
    required bool dark,
    bool masked = false,
    bool playful = false,
  }) async {
    final portfolio = _Portfolio();
    when(() => portfolio.state)
        .thenReturn(journeyPortfolio(journeyStepsSnapshot()));
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    final privacy = PrivacyCubit(preferences);
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    final theme = ThemeCubit(preferences);
    addTearDown(theme.close);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, height);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: _capture,
        child: MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: portfolio),
            BlocProvider<PrivacyCubit>.value(value: privacy),
            BlocProvider<ThemeCubit>.value(value: theme),
          ],
          child: CntVoice(
            playful: playful,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              builder: (context, app) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: app!,
              ),
              home: home,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> shoot(String name) => expectLater(
    find.byKey(_capture),
    matchesGoldenFile('$_folder/$name.png'),
  );

  for (final width in [390.0, 1440.0]) {
    for (final dark in [true, false]) {
      final base = '${width.toInt()}-${dark ? 'escuro' : 'claro'}';
      for (final masked in [false, true]) {
        for (final late in [false, true]) {
          final name =
              '${late ? 'passos-aporte-e-topo' : 'passos-fechamento-e-degrau'}'
              '-$base${masked ? '-oculto' : ''}';
          testWidgets(name, (tester) async {
            settings.saved = JourneySettings(
              ownerId: 'uid',
              incomeSteps: [incomeStep('s1', 'Conta de luz', late ? 900 : 260)],
              closings: [
                if (late) MonthClosing(month: '2026-11', closedAt: journeyNow),
              ],
            );
            await show(
              tester,
              AppShell(
                currentIndex: AppDestination.travessia.index,
                onSelectDestination: (_) {},
                onOpenComposer: () {},
                body: AppJourneyPage(now: () => journeyNow),
              ),
              width: width,
              height: width < 600 ? 1300 : 1100,
              dark: dark,
              masked: masked,
            );
            for (var i = 0; i < market.requests.length; i++) {
              market.succeed(i, i == 0 ? nearTopCloses : const {});
            }
            await tester.pumpAndSettle();
            await shoot(name);
          });
        }
      }
      for (final playful in [false, true]) {
        final voice = playful ? 'descontraido' : 'seco';
        for (final (part, story, height) in [
          ('nota-pagina', const CatalogJourneyNote(), 560.0),
          ('nota-boletim', const CatalogBriefingWithNote(), 640.0),
        ]) {
          testWidgets('$part-$base-$voice', (tester) async {
            await show(
              tester,
              story,
              width: width,
              height: width < 600 ? height + 160 : height,
              dark: dark,
              playful: playful,
            );
            await shoot('$part-$base-$voice');
          });
        }
      }
    }
  }
}
