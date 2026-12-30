import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/payment_reconciliation_card.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/statement_widgets.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/stock_income_card.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/proventos_extrato.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/cume_widths.dart';

const CumeCase _wide = (width: 2560, scale: 1, dark: true, masked: false);
const CumeCase _wideMasked = (width: 2560, scale: 1, dark: true, masked: true);

void main() {
  for (final (name, view) in [
    ('Proventos, análise', DividendsSampleView.analysis),
    ('Proventos, mapa anual', DividendsSampleView.map),
    ('Extrato', DividendsSampleView.statement),
  ]) {
    // Alta o bastante para a página inteira montar.
    testCume(name, build: (_) => DividendsSample(view), height: 4000);
  }

  Future<void> open(
    WidgetTester tester,
    DividendsSampleView view, [
    DividendsSampleState state = DividendsSampleState.ready,
    CumeCase at = _wide,
  ]) async {
    await showCume(tester, DividendsSample(view, state), at, height: 4000);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  }

  testWidgets('em 2560, o gráfico mensal divide a linha com o anual', (
    tester,
  ) async {
    await open(tester, DividendsSampleView.analysis);
    final monthly = tester.getRect(find.byType(CntStackedDividendsChart));
    final annual = tester.getRect(find.byType(CntAnnualDividendsChart));
    expect(annual.left, greaterThan(monthly.right));
    expect(annual.top < monthly.bottom && monthly.top < annual.bottom, isTrue);
    final strip = find.byType(CntStatStrip).first;
    for (final metric
        in find
            .descendant(of: strip, matching: find.byType(CntMetric))
            .evaluate()) {
      expect(
        tester.getSize(find.byElementPredicate((e) => e == metric)).width,
        lessThanOrEqualTo(CntStatStrip.itemMax),
      );
    }
  });

  testWidgets(
    'mensais, anuais e classes dividem a linha, e pagadores a ocupa',
    (tester) async {
      Rect card(String title) => tester.getRect(
        find.ancestor(
          of: find.textContaining(title),
          matching: find.byType(CntSectionCard),
        ),
      );
      for (final width in [1920.0, 2560.0]) {
        await open(
          tester,
          DividendsSampleView.analysis,
          DividendsSampleState.ready,
          (width: width, scale: 1, dark: true, masked: false),
        );
        final monthly = card('Proventos mensais');
        final annual = card('Proventos anuais');
        final classes = card('Proventos por classe');
        final payers = card('Maiores pagadores');
        expect([annual.top, classes.top], everyElement(monthly.top));
        expect(monthly.width, closeTo(annual.width, 1));
        expect(classes.width, closeTo(annual.width, 1));
        expect(payers.top, greaterThan(classes.bottom));
        expect(payers.left, closeTo(monthly.left, 1));
        expect(payers.right, closeTo(classes.right, 1));
        // A rosca fica em cima da legenda, que para no limite de um indicador.
        final ring = tester.getRect(find.byType(CntAllocationDonutChart));
        final legend = find.descendant(
          of: find.ancestor(
            of: find.text('Proventos por classe'),
            matching: find.byType(CntSectionCard),
          ),
          matching: find.byType(CntLegend),
        );
        final list = tester.getRect(legend.last);
        expect(list.top, greaterThan(ring.bottom));
        expect(list.width, lessThanOrEqualTo(CntStatStrip.itemMax));
        expect(list.center.dx, closeTo(ring.center.dx, 1));
      }
    },
  );

  testWidgets('em 2560, Realizados vai de margem a margem', (tester) async {
    await open(tester, DividendsSampleView.statement);
    final card = tester.getRect(
      find.ancestor(
        of: find.text('Realizados'),
        matching: find.byType(CntSectionCard),
      ),
    );
    final margin = CntPageScaffold.marginFor(2560);
    expect(card.left, closeTo(CntSize.sidebar + margin, 1));
    expect(card.right, closeTo(2560 - margin, 1));
    expect(find.text('Observação'), findsOneWidget);
    expect(find.text('Quantidade'), findsOneWidget);
    expect(find.text('Valor unitário'), findsOneWidget);
  });

  for (final view in DividendsSampleView.values) {
    for (final state in DividendsSampleState.values) {
      testWidgets('${view.name}, estado ${state.name}, monta sem erro', (
        tester,
      ) async {
        await open(tester, view, state);
        expect(
          find.textContaining('Você está sem conexão'),
          state.isOffline ? findsOneWidget : findsNothing,
        );
        // Sem conexão e com leitura falha, um aviso só.
        expect(
          find.text('Tentar de novo'),
          state.isOffline || state.isStale || state.isFailed
              ? findsOneWidget
              : findsNothing,
        );
        expect(
          find.textContaining('Exibindo os dados de 28/12/2026 14:02.'),
          state.isStale ? findsOneWidget : findsNothing,
        );
        if (state.isFailed && view != DividendsSampleView.statement) {
          expect(find.text('Mapa anual'), findsOneWidget);
        }
      });
    }
  }

  testWidgets('sem nenhum registro, o extrato leva ao registro', (
    tester,
  ) async {
    await open(
      tester,
      DividendsSampleView.statement,
      DividendsSampleState.empty,
    );
    expect(find.text('Registrar movimentação'), findsOneWidget);
    expect(find.text('Importar histórico'), findsOneWidget);
  });

  testWidgets('ocultos, conferência, stocks e colunas novas ficam mascarados', (
    tester,
  ) async {
    await open(
      tester,
      DividendsSampleView.analysis,
      DividendsSampleState.ready,
      _wideMasked,
    );
    expect(find.byType(PaymentReconciliationCard), findsOneWidget);
    expect(find.byType(StockIncomeCard), findsOneWidget);
    await open(
      tester,
      DividendsSampleView.statement,
      DividendsSampleState.ready,
      _wideMasked,
    );
    final money = RegExp(r'\d,\d{2}');
    for (final row in find.byType(StatementRecord).evaluate()) {
      expect(
        find.descendant(
          of: find.byElementPredicate((e) => e == row),
          matching: find.textContaining(money, findRichText: true),
        ),
        findsNothing,
      );
    }
    expect(find.text('Compra na corretora'), findsNothing);
  });

  testWidgets('painel do registro mascara dinheiro e quantidade', (
    tester,
  ) async {
    await open(
      tester,
      DividendsSampleView.statement,
      DividendsSampleState.ready,
      _wideMasked,
    );
    await tester.tap(find.text('ITUB4').first);
    await tester.pumpAndSettle();
    expect(find.text('Valor do registro'), findsOneWidget);
    expect(find.text('Classe'), findsOneWidget);
    final panel = find.ancestor(
      of: find.text('Valor do registro'),
      matching: find.byType(Column),
    );
    expect(
      find.descendant(
        of: panel.first,
        matching: find.textContaining('600', findRichText: true),
      ),
      findsNothing,
    );
  });
}
