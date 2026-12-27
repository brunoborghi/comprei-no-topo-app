import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/dados_de_mercado_models.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MarketCubit extends Mock implements MarketIntelligenceCubit {}

void main() {
  for (final width in [390.0, 1200.0]) {
    testWidgets('Fluxo BDI mostra a cobertura real da janela parcial $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = _MarketCubit();
      final flow = InvestorFlowModel.fromJson({
        'range': '5y',
        'source': 'b3_bdi',
        'referenceDate': '2026-12-21',
        'sessionCount': 19,
        'retained': true,
        'frequency': 'year',
        'updatedAt': '2026-12-23T23:30:00Z',
        'totalsMn': {
          'foreignMn': -20,
          'institutionalMn': 10,
          'individualMn': 8,
        },
        'series': [
          {
            'date': '2026',
            'foreignMn': -20,
            'institutionalMn': 10,
            'individualMn': 8,
            'othersMn': 2,
          },
        ],
      });
      when(() => cubit.state).thenReturn(
        MarketIntelligenceState(investorFlow: flow, flowRange: '5y'),
      );
      when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
      await tester.pumpWidget(
        BlocProvider<MarketIntelligenceCubit>.value(
          value: cubit,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: const Scaffold(
              body: SingleChildScrollView(
                child: TreasuryAndInvestorFlowTab(
                  section: TreasuryFlowSection.flow,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('B3 · Boletim Diário'), findsOneWidget);
      expect(find.textContaining('Leitura anterior'), findsOneWidget);
      expect(
        find.textContaining('Janela parcial · 19 pregões'),
        findsOneWidget,
      );
      expect(find.textContaining('Até 21/12/2026'), findsOneWidget);
      expect(find.byType(CntInvestorFlowChart), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
