import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio() : super(const PortfolioState());
}

class _Analyst extends MockBloc<AiAnalystEvent, AiAnalystState>
    implements AiAnalystBloc {}

AiAnalystState _ready(String headline) => AiAnalystState(
  briefingStatus: AiLoadStatus.ready,
  briefing: AiMarketBriefingEntity(
    headline: headline,
    sentiment: '',
    summary: 'Resumo',
    portfolioImpact: '',
    watchToday: const [],
    macroHighlights: const [],
    model: 'exemplo',
    usedFallback: false,
    cached: false,
    generatedAt: DateTime.utc(2026, 12, 28, 12),
  ),
);

void main() {
  testWidgets(
    'a página recebe a manchete à vista e a perde com o cartão refeito',
    (tester) async {
      await getIt.reset();
      addTearDown(getIt.reset);
      final replies = [
        Stream.fromIterable([
          const AiAnalystState(briefingStatus: AiLoadStatus.loading),
          _ready('Bolsa sobe'),
          _ready('Bolsa sobe'),
        ]),
        const Stream<AiAnalystState>.empty(),
      ];
      getIt.registerFactory<AiAnalystBloc>(() {
        final bloc = _Analyst();
        whenListen(
          bloc,
          replies.removeAt(0).asBroadcastStream(),
          initialState: const AiAnalystState(),
        );
        return bloc;
      });
      final portfolio = _Portfolio();
      addTearDown(portfolio.close);
      final told = <String?>[];
      // A página muda ao ser avisada: nunca durante a construção do cartão.
      Widget app(List<String> headlines) => RepositoryProvider.value(
        value: PortfolioFeed(portfolio),
        child: AppMarketActions(
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, rebuild) =>
                    NotificationListener<BriefingHeadlineChanged>(
                      onNotification: (briefing) {
                        rebuild(() => told.add(briefing.headline));
                        return true;
                      },
                      child: SingleChildScrollView(
                        child: MarketActions.of(context).briefing(
                          headlines: headlines,
                          focusIndicators: const [],
                        ),
                      ),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app(const ['A']));
      await tester.pump();
      expect(told, ['Bolsa sobe']);

      await tester.pumpWidget(app(const ['B']));
      await tester.pump();
      expect(told, ['Bolsa sobe', null]);
      expect(tester.takeException(), isNull);
    },
  );
}
