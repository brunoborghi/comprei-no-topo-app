import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/position_sparkline.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

void main() {
  test('Histórico opcional ignora pontos inválidos e nunca cria preços', () {
    for (final raw in [
      null,
      'sem série',
      [0, -1, null, double.infinity, 15],
    ]) {
      expect(
        LiveQuoteModel.fromJson({'sparkline': raw}).toEntity().sparkline,
        isEmpty,
      );
    }
  });

  testWidgets(
    'Série do lote aparece no fechamento sem alterar o saldo ou a curva própria',
    (tester) async {
      final bloc = _Portfolio();
      final quote = LiveQuoteModel.fromJson({
        'ticker': 'ABCD3.SA',
        'price': 10,
        'sparkline': [12, null, 11, 10],
        'clock': {'operational': false},
      }).toEntity();
      when(() => bloc.state)
          .thenReturn(PortfolioState(liveQuotes: {quote.ticker: quote}));
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      final asset = PortfolioAssetModel.fromJson({
        'ticker': 'ABCD3',
        'assetClass': 'Ações BR',
        'pricing': {'valueBrl': 50},
        'balanceBrl': 50,
      }).toEntity();
      await tester.pumpWidget(
        BlocProvider<PortfolioBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: Column(
                children: [
                  PositionSparkline(asset: asset),
                  PositionSparkline(
                    asset: asset.copyWith(
                      customProductId: 'custom',
                      sparkline: [1, 2],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final charts = tester.widgetList<CntMicroSparkline>(
        find.byType(CntMicroSparkline),
      );
      expect(charts.first.values, [12, 11, 10]);
      expect(charts.first.positive, isFalse);
      expect(charts.last.values, [1, 2]);
      expect(asset.balanceBrl, 50);
      expect(asset.sparkline, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
