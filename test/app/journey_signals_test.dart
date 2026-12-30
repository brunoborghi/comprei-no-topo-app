import 'package:comprei_no_topo_app/app/journey_signals.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/journey_app.dart';
import '../support/journey_fixture.dart';
import '../support/journey_income_fixture.dart';
import '../support/journey_steps_fixture.dart';
import '../support/journey_tops_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
}

/// O que a Travessia apurou chega às outras telas sem pedir preço.
void main() {
  late HeldMarket market;
  late FakeJourneySettings settings;
  late PortfolioFeed feed;

  setUp(() async {
    await getIt.reset();
    addTearDown(getIt.reset);
    market = HeldMarket();
    settings = FakeJourneySettings();
    registerJourney(market: market, settings: settings);
    final portfolio = _Portfolio(journeyPortfolio(journeyStepsSnapshot()));
    addTearDown(portfolio.close);
    feed = PortfolioFeed(portfolio);
  });

  Widget app(Widget child, {bool visible = true}) => Directionality(
    textDirection: TextDirection.ltr,
    child: RepositoryProvider<PortfolioFeed>.value(
      value: feed,
      child: TickerMode(enabled: visible, child: child),
    ),
  );

  Future<void> openJourney(WidgetTester tester) async {
    final view = feed.state;
    final done = getIt<LoadJourneyCandles>()(
      journeyReading(view, now: journeyNow).input!,
      ownerId: view.ownerId,
      revision: view.snapshot.revision!,
      assets: view.snapshot.assets,
    ).toList();
    for (var i = 0; i < 40; i++) {
      await tester.pump();
      if (i < market.requests.length) market.succeed(i, crossingCloses);
    }
    await done;
  }

  testWidgets('a contagem aparece quando a tela volta', (tester) async {
    final seen = <int?>[];
    final screen = AppCrossingsSignal(
      now: () => journeyNow,
      child: Builder(
        builder: (context) {
          seen.add(CntJourneySignals.crossingsOf(context));
          return const SizedBox();
        },
      ),
    );
    await tester.pumpWidget(app(screen));
    expect(seen, [null]);
    expect(market.requests, isEmpty, reason: 'a tela não pede preço');

    await tester.pumpWidget(app(screen, visible: false));
    await openJourney(tester);
    final asked = market.requests.length;
    expect(asked, isPositive);
    expect(seen.last, isNull);
    await tester.pumpWidget(app(screen));
    await tester.pump();
    expect(seen.last, isPositive);
    expect(market.requests, hasLength(asked));
  });

  testWidgets('sem os motores registrados, a contagem é nula', (tester) async {
    int? seen = -1;
    await tester.pumpWidget(
      app(
        AppCrossingsSignal(
          candles: () => null,
          child: Builder(
            builder: (context) {
              seen = CntJourneySignals.crossingsOf(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(seen, isNull);
  });

  testWidgets('o próximo degrau espera os degraus da conta', (tester) async {
    settings.saved = JourneySettings(
      ownerId: 'uid',
      incomeSteps: [incomeStep('s1', 'Conta de luz', 1000000)],
      closings: const [],
    );
    final seen = <int?>[];
    await tester.pumpWidget(
      app(
        AppIncomeStepSignal(
          child: Builder(
            builder: (context) {
              seen.add(CntJourneySignals.missingToNextStepOf(context));
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(seen.first, isNull);
    expect(seen.last, inInclusiveRange(1, 100));
  });
}
