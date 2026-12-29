// Capturas finais de `travessia-1-motor-e-retrospectiva`: a página real, com uma
// carteira fictícia que passa pela leitura e pelo motor. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/travessia_final_capture.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/pages/journey_page.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_share_card.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/cnt_app.dart';
import '../support/journey_fixture.dart';

const _folder =
    '../../openspec/changes/archive/2026-12-29-travessia-1-motor-e-retrospectiva/evidencias/final';
const _capture = Key('capture');

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

void main() {
  Future<void> show(
    WidgetTester tester,
    PortfolioState state, {
    required Size size,
    bool dark = true,
    bool masked = false,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final portfolio = _Portfolio();
    whenListen(
      portfolio,
      const Stream<PortfolioState>.empty(),
      initialState: state,
    );
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    final theme = ThemeCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(theme.close);
    await tester.pumpWidget(
      RepaintBoundary(
        key: _capture,
        child: AppPortfolioScope.value(
          value: portfolio,
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: privacy),
              BlocProvider.value(value: theme),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: AppShell(
                currentIndex: AppDestination.travessia.index,
                onSelectDestination: (_) {},
                onOpenComposer: () {},
                body: JourneyPage(
                  share: (_, _) async => true,
                  onTabChanged: (_) {},
                  onOpenAsset: (_) {},
                  create: () => JourneyBloc(const BuildJourney()),
                  now: () => journeyNow,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // O esqueleto nunca para de se mover.
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> shoot(String name) => expectLater(
    find.byKey(_capture),
    matchesGoldenFile('$_folder/$name.png'),
  );

  final loaded = journeyPortfolio(journeySnapshot());
  const sizes = [Size(390, 2100), Size(1440, 1500)];

  for (final size in sizes) {
    final width = size.width.toInt();
    for (final dark in [true, false]) {
      final theme = dark ? 'escuro' : 'claro';
      for (final masked in [false, true]) {
        final name = 'pagina-$width-$theme-${masked ? 'oculto' : 'visivel'}';
        testWidgets(name, (tester) async {
          await show(tester, loaded, size: size, dark: dark, masked: masked);
          if (masked) {
            await tester.tap(find.byTooltip('Próximo'));
            await tester.pumpAndSettle();
          }
          await shoot(name);
        });
      }
    }
    for (final (name, state) in [
      (
        'carregando',
        const PortfolioState(
          ownerId: 'uid',
          isAuthenticated: true,
          status: PortfolioLoadStatus.loading,
        ),
      ),
      ('vazio', journeyPortfolio(const PortfolioSnapshot(revision: 1))),
      ('parcial', journeyPortfolio(journeySnapshot(revision: null))),
      (
        'falha',
        const PortfolioState(
          ownerId: 'uid',
          isAuthenticated: true,
          status: PortfolioLoadStatus.failure,
        ),
      ),
      (
        'sem-marcos',
        journeyPortfolio(
          PortfolioSnapshot(
            revision: 1,
            transactions: [
              journeyTx(
                '2026-02-10',
                type: TransactionType.aporte,
                ticker: null,
              ),
            ],
            consolidatedHistory: journeySnapshot().consolidatedHistory
                .where((point) => point.month.compareTo('2026-10') > 0)
                .toList(),
          ),
        ),
      ),
    ]) {
      testWidgets('estado-$name-$width', (tester) async {
        await show(tester, state, size: Size(size.width, 1000));
        await shoot('estado-$name-$width');
      });
    }
  }

  testWidgets('anos anteriores', (tester) async {
    await show(tester, loaded, size: sizes.last);
    for (final year in ['2025', '2023']) {
      await tester.tap(find.text(year).hitTestable().first);
      await tester.pumpAndSettle();
      await shoot('ano-$year-1440');
    }
  });

  testWidgets('cartão de compartilhar', (tester) async {
    final journey = const BuildJourney()(
      journeyReading(loaded, now: journeyNow).input!,
    );
    tester.view
      ..physicalSize = JourneyShareCard.size * JourneyShareCard.pixelRatio
      ..devicePixelRatio = JourneyShareCard.pixelRatio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: CntTheme.light(),
        home: RepaintBoundary(
          key: _capture,
          child: Material(
            child: JourneyShareCard(JourneyView.of(journey).years.last),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_capture),
    );
    final image = (await tester.runAsync(
      () => boundary.toImage(pixelRatio: JourneyShareCard.pixelRatio),
    ))!;
    addTearDown(image.dispose);
    expect((image.width, image.height), (1080, 1350));
    await expectLater(
      image,
      matchesGoldenFile('$_folder/compartilhar-2026.png'),
    );
  });
}
