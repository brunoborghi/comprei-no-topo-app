import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/what_if_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Month = ({MonthBalance balance, double? flow});

/// O saldo do mês e o que entrou menos o que saiu.
_Month _month(String month, double? wealth, double? flow) => (
  balance: (
    month: month,
    label: month,
    date: null,
    wealth: wealth,
    invested: null,
    contribution: null,
  ),
  flow: flow,
);

void main() {
  List<WhatIf> read(
    List<_Month> months, {
    Map<String, double> cdi = const {},
    Map<String, double> ibov = const {},
  }) => WhatIfService.scenarios(
    [for (final m in months) m.balance],
    flows: {for (final m in months) m.balance.month: ?m.flow},
    cdi: cdi,
    ibov: ibov,
  );

  /// Aportes de 1.000, 100 e 0.
  final history = [
    _month('2026-01', 1000, 1000),
    _month('2026-02', 1150, 100),
    _month('2026-03', 1331, 0),
  ];

  test('refaz os aportes no rendimento de cada índice', () {
    final [cdi, ibov] = read(
      history,
      cdi: {'2026-01': 5, '2026-02': 10, '2026-03': 10},
      ibov: {'2026-02': -10, '2026-03': 50},
    );
    // 1.000; 1.000 × 1,1 + 100; 1.200 × 1,1.
    expect(cdi.id, WhatIfId.cdi);
    expect(cdi.partial, isFalse);
    expect(
      [for (final m in cdi.months) m.scenarioBrl],
      [1000, closeTo(1200, 1e-9), closeTo(1320, 1e-9)],
    );
    expect([for (final m in cdi.months) m.portfolioBrl], [1000, 1150, 1331]);
    expect(cdi.months.first.month, DateTime(2026));
    expect(cdi.differencePct, closeTo((1331 / 1320 - 1) * 100, 1e-9));
    // O aporte do primeiro mês ainda não rendeu: o índice dele não faz falta.
    expect(ibov.partial, isFalse);
    expect(ibov.months.last.scenarioBrl, closeTo(1500, 1e-9));
    expect(ibov.differencePct, closeTo((1331 / 1500 - 1) * 100, 1e-9));
  });

  test('mês sem índice no meio: começa no seguinte, do saldo da carteira', () {
    final [cdi] = read(
      [...history, _month('2026-04', 1500, 50)],
      cdi: {'2026-02': 10, '2026-04': 10},
    );
    expect(cdi.partial, isTrue);
    expect(cdi.months.single.month, DateTime(2026, 4));
    expect(cdi.months.single.scenarioBrl, closeTo(1331 * 1.1 + 50, 1e-9));
  });

  test('índice que ainda não fechou encerra antes, sem apagar o resto', () {
    final [ibov] = read(history, ibov: {'2026-02': 10});
    expect(ibov.partial, isFalse);
    expect(ibov.months, hasLength(2));
    expect(ibov.months.last.month, DateTime(2026, 2));
    expect(ibov.differencePct, closeTo((1150 / 1200 - 1) * 100, 1e-9));
  });

  test('aporte ou saldo desconhecido interrompe, e não vira zero', () {
    final rates = {for (var m = 1; m <= 5; m++) '2026-0$m': 10.0};
    final [flow] = read([
      history[0],
      _month('2026-02', 1150, null),
      history[2],
    ], cdi: rates);
    expect(flow.partial, isTrue);
    expect(flow.months.single.scenarioBrl, closeTo(1265, 1e-9));

    // Sem o saldo do mês da falha, as duas linhas partem do mês seguinte.
    final [wealth] = read([
      history[0],
      _month('2026-02', null, 100),
      history[2],
      _month('2026-04', 1400, 0),
    ], cdi: rates);
    expect(
      [for (final m in wealth.months) m.scenarioBrl],
      [1331, closeTo(1464.1, 1e-9)],
    );
  });

  test('mês que nem aparece no histórico também interrompe', () {
    final [cdi] = read(
      [history[0], history[2], _month('2026-04', 1400, 0)],
      cdi: {'2026-03': 10, '2026-04': 10},
    );
    expect(cdi.partial, isTrue);
    expect(cdi.months.first.month, DateTime(2026, 3));
    expect(cdi.months.first.scenarioBrl, 1331);
  });

  final tens = {for (var m = 1; m <= 6; m++) '2026-0$m': 10.0};

  test('a retirada sai do cenário no mês em que saiu da carteira', () {
    // A carteira rende o mesmo que o índice: a diferença é zero, com retirada.
    final [cdi] = read([
      _month('2026-01', 1000, 1000),
      _month('2026-02', 700, -400),
      _month('2026-03', 770, 0),
    ], cdi: tens);
    expect(
      [for (final m in cdi.months) m.scenarioBrl],
      [1000, closeTo(700, 1e-9), closeTo(770, 1e-9)],
    );
    expect(cdi.differencePct, closeTo(0, 1e-9));
    expect(cdi.partial, isFalse);
  });

  test('retirada maior que o cenário: recomeça do saldo da carteira', () {
    final [cdi] = read([
      _month('2026-01', 1000, 1000),
      _month('2026-02', 500, -1500),
      _month('2026-03', 600, 0),
    ], cdi: tens);
    expect(cdi.partial, isTrue);
    expect(cdi.months.single.month, DateTime(2026, 3));
    expect(cdi.months.single.scenarioBrl, closeTo(550, 1e-9));
  });

  test('carteira zerada encerra a comparação, e um aporte novo a retoma', () {
    final sold = [
      _month('2026-01', 1000, 1000),
      _month('2026-02', 1200, 0),
      _month('2026-03', 0, -1200),
      _month('2026-04', 0, 0),
    ];
    final [ended] = read(sold, cdi: tens);
    expect(ended.partial, isFalse);
    expect(ended.months.last.month, DateTime(2026, 2));
    expect(ended.differencePct, closeTo((1200 / 1100 - 1) * 100, 1e-9));

    final [back] = read([
      ...sold,
      _month('2026-05', 300, 300),
      _month('2026-06', 360, 0),
    ], cdi: tens);
    expect(back.partial, isTrue);
    expect(
      [for (final m in back.months) m.scenarioBrl],
      [300, closeTo(330, 1e-9)],
    );
  });

  test('mês vazio antes do primeiro aporte não conta como interrupção', () {
    final [cdi] = read([_month('2025-12', 0, 0), ...history], cdi: tens);
    expect(cdi.partial, isFalse);
    expect(cdi.months.first.month, DateTime(2026));
  });

  test('sem aporte, sem índice ou com um mês só, não há cenário', () {
    final rates = {'2026-01': 1.0, '2026-02': 1.0};
    expect(read(const [], cdi: rates), isEmpty);
    expect(read(history), isEmpty);
    expect(read([history.first], cdi: rates), isEmpty);
    final idle = [_month('2026-01', 500, 0), _month('2026-02', 510, 0)];
    expect(read(idle, cdi: rates), isEmpty);
    expect(WhatIfService.hasContributions(const [0, -50]), isFalse);
    expect(WhatIfService.hasContributions(const [-50, 1]), isTrue);
  });
}
