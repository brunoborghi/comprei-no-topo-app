import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_summit_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  MonthlyWealthPointEntity balance(int n) => MonthlyWealthPointEntity(
    month: '2026-0$n',
    label: 'm$n',
    wealthBrl: 100 * n.toDouble(),
    investedBrl: 0,
  );
  MonthlyProfitabilityPointEntity rate(int n, double value) =>
      MonthlyProfitabilityPointEntity(
        month: '2026-0$n',
        label: 'm$n',
        portfolioTwrPct: value,
        cdiTwrPct: 0,
      );
  test(
    'Capital disponível não substitui saldo ausente e o consolidado prevalece',
    () {
      final report = {
        'portfolio': {
          'points': [
            for (var i = 1; i <= 3; i++)
              {
                'input': {
                  'month': '2026-0$i',
                  'capital': i * 10,
                  'balance': null,
                },
              },
          ],
        },
      };
      final points = OverviewHistory.balances(
        [balance(3)],
        decodeReturnReport(report),
        2,
      );
      expect(points.map((p) => p.invested), [20, 0]);
      expect(points.map((p) => p.wealth), [null, 300]);
    },
  );
  test('Histórico ausente não produz curva de demonstração', () {
    final h = OverviewHistory.select([], []);
    expect(h.wealth, isEmpty);
    expect(h.returns, isEmpty);
    expect(h.coverage(performance: false), contains('insuficiente'));
  });
  test('Ordena pelo mês e não conecta pontos separados por uma lacuna', () {
    final h = OverviewHistory.select(
      [balance(5), balance(1), balance(4)],
      [],
      limit: 6,
    );
    expect(h.wealth.map((p) => p.label), ['m4', 'm5']);
    expect(h.coverage(performance: false), contains('2 de 6'));
    expect(h.returns, isEmpty);
  });
  test('Usa a base do período selecionado e mantém o CDI zero', () {
    final h = OverviewHistory.select([], [
      rate(1, 0),
      rate(2, 10),
      rate(3, 21),
    ], limit: 2);
    expect(h.returns.first.personalPct, closeTo(10, 0.001));
    expect(h.returns.last.personalPct, closeTo(21, 0.001));
    expect(h.returns.last.cdiPct, 0);
    expect(h.returns.last.ibovPct.isNaN, isTrue);
    expect(h.coverage(performance: true), contains('m2 – m3'));
  });
  test('Base inválida e janela sem taxas não criam retorno zero', () {
    expect(
      OverviewHistory.select([], [rate(1, -100), rate(2, 1)]).returns,
      isEmpty,
    );
    expect(
      OverviewHistory.select(
        [balance(9)],
        [rate(1, 1), rate(2, 2)],
        limit: 6,
      ).returns,
      isEmpty,
    );
  });
  test(
    'Aporte é a entrada do mês; retirada e mês sem fluxo ficam sem marca',
    () {
      final report = decodeReturnReport({
        'portfolio': {
          'points': [
            for (final (n, flow) in [
              (1, 500.0),
              (2, -80.0),
              (3, 0.0),
              (4, 250.0),
            ])
              {
                'input': {
                  'month': '2026-0$n',
                  'capital': 10,
                  'balance': n == 4 ? 900 : null,
                  'flow': flow,
                },
              },
          ],
        },
      });
      final points = OverviewHistory.balances(
        [for (var n = 1; n <= 3; n++) balance(n)],
        report,
        null,
      );
      expect(points.map((p) => p.contribution), [500, null, null, 250]);
    },
  );
  test(
    'A distância do topo usa o maior saldo e cala o valor quando oculta',
    () {
      WealthPoint at(double? wealth) =>
          WealthPoint(label: 'm', wealth: wealth, invested: 0);
      CntReadout say(List<WealthPoint> points, {bool masked = false}) =>
          highWaterReadout(WealthPoint.highWater(points), masked: masked);
      final falling = [at(100000), at(200000), at(null), at(190000)];
      expect(
        say(falling),
        const CntReadout('5,0% abaixo do topo de R\$ 200 mil.', strong: '5,0%'),
      );
      expect(
        say(falling, masked: true),
        const CntReadout('5,0% abaixo do topo.', strong: '5,0%'),
      );
      expect(
        say([at(100), at(110), at(120)]),
        const CntReadout('No topo.', strong: 'No topo'),
      );
      expect(say([]).text, 'Ainda sem histórico para medir o topo.');
    },
  );
}
