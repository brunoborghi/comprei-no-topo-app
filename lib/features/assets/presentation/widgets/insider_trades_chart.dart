import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:material_ui/material_ui.dart';

/// O que as barras medem.
enum InsiderUnit {
  value('Valor'),
  quantity('Quantidade');

  const InsiderUnit(this.label);
  final String label;

  double? of(InsiderMonth row) => switch (this) {
    value => row.volumeBrl,
    quantity => row.quantity,
  };

  String format(double amount) => switch (this) {
    value => CntFormat.brlCompact(amount),
    quantity => '${CntFormat.decimal(amount, decimals: 0)} ações',
  };
}

String _roleLabel(InsiderRole role) => switch (role) {
  InsiderRole.controller => 'Controlador',
  InsiderRole.board => 'Conselho de administração',
  InsiderRole.director => 'Diretoria',
  InsiderRole.fiscalCouncil => 'Conselho fiscal',
  InsiderRole.statutoryBody => 'Órgão estatutário',
  InsiderRole.unknown => 'Grupo não informado',
};

/// O nome na legenda, onde cada grupo aparece até duas vezes. A tabela do gráfico
/// e o leitor de tela usam o nome inteiro.
String _shortRole(InsiderRole role) => switch (role) {
  InsiderRole.board => 'Conselho',
  InsiderRole.fiscalCouncil => 'Fiscal',
  InsiderRole.statutoryBody => 'Estatutário',
  InsiderRole.unknown => 'Não informado',
  InsiderRole.controller || InsiderRole.director => _roleLabel(role),
};

String _directionLabel(InsiderDirection direction) => switch (direction) {
  InsiderDirection.buy => 'compras',
  InsiderDirection.sell => 'vendas',
};

typedef _Key = (int month, InsiderRole role, InsiderDirection direction);

/// As negociações em meses seguidos. A API só manda o mês com negociação: os
/// outros entram com zero, e o mês ainda sem formulário, vazio.
class InsiderTimeline {
  factory InsiderTimeline(
    InsiderActivity activity, {
    required DateTime asOf,

    /// O mês mais antigo ficou de fora: antes do primeiro que veio, não se sabe.
    bool partial = false,
  }) {
    final rows = activity.months, known = rows.map((row) => _slot(row.month));
    final reported = activity.latestReportDate;
    final last = [
      _slot(asOf),
      if (reported != null) _slot(reported),
      ...known,
    ].reduce((a, b) => a > b ? a : b);
    final full = last - span + 1;
    final oldest = known.fold(last, (a, b) => a < b ? a : b);
    final first = partial && rows.isNotEmpty && oldest > full ? oldest : full;
    final sums = <_Key, List<InsiderMonth>>{};
    for (final row in rows) {
      final month = _slot(row.month);
      if (month < first) continue;
      (sums[(month, row.role, row.direction)] ??= []).add(row);
    }
    return InsiderTimeline._(
      [for (var at = first; at <= last; at++) DateTime(at ~/ 12, at % 12 + 1)],
      sums,
      reported == null ? null : _slot(reported),
    );
  }

  const InsiderTimeline._(this.months, this._rows, this._reported);

  static const span = 24;
  static int _slot(DateTime at) => at.year * 12 + at.month - 1;

  final List<DateTime> months;
  final Map<_Key, List<InsiderMonth>> _rows;
  final int? _reported;

  /// A empresa ainda não entregou o formulário deste mês.
  bool pending(int i) {
    final month = _slot(months[i]);
    return _reported != null &&
        month > _reported &&
        !_rows.keys.any((key) => key.$1 == month);
  }

  /// Um valor ilegível na fonte deixa a soma ausente, e não menor.
  double? value(
    int i,
    InsiderRole role,
    InsiderDirection direction,
    InsiderUnit unit,
  ) {
    final rows = _rows[(_slot(months[i]), role, direction)];
    if (rows == null) return pending(i) ? null : 0;
    return _sum(rows, unit);
  }

  static double? _sum(List<InsiderMonth> rows, InsiderUnit unit) {
    var sum = 0.0;
    for (final row in rows) {
      final amount = unit.of(row);
      if (amount == null) return null;
      sum += amount;
    }
    return sum;
  }

  bool get isEmpty => _rows.isEmpty;

  /// Se o grupo negociou neste sentido em algum mês.
  bool has(InsiderRole role, InsiderDirection direction) =>
      _rows.keys.any((key) => key.$2 == role && key.$3 == direction);

  /// Quantas somas do período ficaram sem número em [unit].
  int unread(InsiderUnit unit) =>
      _rows.values.where((rows) => _sum(rows, unit) == null).length;

  bool known(InsiderUnit unit) => unread(unit) < _rows.length;

  /// O total de um sentido no mês [i] ou, sem ele, no período. Nulo sem
  /// negociação com número.
  double? total(InsiderDirection direction, InsiderUnit unit, [int? i]) {
    final month = i == null ? null : _slot(months[i]);
    double? sum;
    for (final MapEntry(:key, :value) in _rows.entries) {
      if (key.$3 != direction || month != null && key.$1 != month) continue;
      if (_sum(value, unit) case final amount?) sum = (sum ?? 0) + amount;
    }
    return sum;
  }

  bool traded(int i) => _rows.keys.any((key) => key.$1 == _slot(months[i]));
}

/// Compras para cima e vendas para baixo, por mês e grupo. É dado público da
/// empresa: não tem máscara. As cores são as dos grupos, e não de ganho e perda.
class InsiderTradesChart extends StatelessWidget {
  const InsiderTradesChart({super.key, this.trades, required this.unit});

  /// Nulo durante a carga.
  final InsiderTimeline? trades;
  final InsiderUnit unit;

  static (Color, CntAreaPattern) _look(
    CntColors c,
    InsiderRole role,
  ) => switch (role) {
    InsiderRole.controller => (c.primary, CntAreaPattern.solid),
    InsiderRole.board => (c.assetClassColor('Cripto'), CntAreaPattern.diagonal),
    InsiderRole.director => (
      c.assetClassColor('Stocks EUA'),
      CntAreaPattern.dots,
    ),
    InsiderRole.fiscalCouncil => (
      c.assetClassColor('Tesouro'),
      CntAreaPattern.horizontal,
    ),
    InsiderRole.statutoryBody => (c.textSecondary, CntAreaPattern.antiDiagonal),
    InsiderRole.unknown => (c.textTertiary, CntAreaPattern.vertical),
  };

  String _note(InsiderTimeline trades, int? i) {
    if (i != null && !trades.traded(i)) {
      return trades.pending(i)
          ? 'Formulário do mês ainda não publicado'
          : 'Sem negociação';
    }
    final parts = [
      for (final (direction, name) in const [
        (InsiderDirection.buy, 'Compras'),
        (InsiderDirection.sell, 'Vendas'),
      ])
        if (trades.total(direction, unit, i) case final sum?)
          '$name ${unit.format(sum)}',
    ];
    return parts.isEmpty ? 'Sem número na fonte' : parts.join(' · ');
  }

  CntReadout _readout(InsiderTimeline trades) {
    String amount(InsiderDirection direction) =>
        unit.format(trades.total(direction, unit) ?? 0);
    return CntReadout(
      'Em ${CntFormat.plural(trades.months.length, 'mês', 'meses')}, '
      'administradores compraram ${amount(InsiderDirection.buy)} e '
      'venderam ${amount(InsiderDirection.sell)}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, trades = this.trades;
    final money = unit == InsiderUnit.value;
    // Sem entrada animada: o desenho aparece pronto.
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: RepaintBoundary(
        child: CntChartFrame(
          title: 'Compras menos vendas de administradores por mês',
          kind: CntPlotKind.stacked,
          loading: trades == null,
          labels: [
            for (final month in trades?.months ?? const <DateTime>[])
              CntFormat.month(month),
          ],
          series: [
            if (trades == null)
              CntSeries('Compras', c.primary, (_) => null)
            else
              for (final role in InsiderRole.values)
                for (final direction in InsiderDirection.values)
                  if (trades.has(role, direction))
                    CntSeries(
                      '${_roleLabel(role)}, '
                      '${_directionLabel(direction)}',
                      _look(c, role).$1,
                      (i) {
                        final sum = trades.value(i, role, direction, unit);
                        return sum == null || direction == InsiderDirection.buy
                            ? sum
                            : -sum;
                      },
                      pattern: _look(c, role).$2,
                      legendLabel:
                          '${_shortRole(role)}, ${_directionLabel(direction)}',
                    ),
          ],
          totalLabel: 'Compras menos vendas',
          note: trades == null ? null : (i) => _note(trades, i),
          readout: trades == null ? null : _readout(trades),
          axisPrefix: money ? 'R\$ ' : '',
          format: unit.format,
        ),
      ),
    );
  }
}
