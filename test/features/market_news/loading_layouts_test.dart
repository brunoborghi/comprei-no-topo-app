import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/live_market_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final width in [320.0, 768.0, 1366.0]) {
    testWidgets(
      'Carregamento mantém estrutura e sinaliza somente o topo · $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.reset);
        Future<void> show(Widget body) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: width == 320 ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(body: CntLoadingHost(child: body)),
            ),
          );
          await tester.pump(const Duration(milliseconds: 100));
          expect(find.byType(CntTopProgress), findsOneWidget);
          expect(find.byType(LinearProgressIndicator), findsNothing);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(tester.takeException(), isNull);
        }

        await show(const FireKpiStrip());
        expect(find.text('Quanto você precisa juntar'), findsOneWidget);
        expect(find.text('No cenário otimista'), findsOneWidget);
        final first = tester.getTopLeft(
          find.text('Quanto você precisa juntar'),
        );
        final last = tester.getTopLeft(find.text('Renda possível em 30 anos'));
        expect(
          last.dy,
          width >= 1040 ? equals(first.dy) : greaterThan(first.dy),
        );
        await show(const RiskKpiStrip());
        expect(find.text('Diversificação'), findsOneWidget);
        expect(find.text('Peso das 3 maiores'), findsOneWidget);
        await show(const TaxPeriodCard());
        expect(find.text('Imposto de Renda'), findsOneWidget);
        expect(find.bySemanticsLabel('Carregando os anos'), findsOneWidget);
        await show(const SingleChildScrollView(child: FocusIndicatorGrid()));
        expect(find.byType(FocusIndicatorGrid), findsOneWidget);
        await show(
          const SizedBox(height: 380, child: MarketChartLoadingLayout()),
        );
        expect(
          tester.getSize(find.byType(MarketChartLoadingLayout)).height,
          380,
        );
        await show(
          CntQueryPanel(
            loading: true,
            failed: false,
            hasData: true,
            onRetry: () {},
            child: const Text('Seleção preservada'),
          ),
        );
        expect(find.text('Seleção preservada'), findsOneWidget);
        expect(tester.getTopLeft(find.text('Seleção preservada')).dy, 0);
      },
    );
  }
}
