import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:equatable/equatable.dart';

/// O que o cartão da maior queda mostra, com os dados que a carteira já traz.
final class RiskDrawdownView extends Equatable {
  RiskDrawdownView._(this.drawdown, this._months);

  /// Nulo quando o servidor não publica a queda.
  static RiskDrawdownView? of(
    PortfolioSnapshot snapshot,
    PortfolioSummaryEntity? summary,
  ) {
    final drawdown = snapshot.maxDrawdown;
    if (drawdown == null || !drawdown.pct.isFinite) return null;
    return RiskDrawdownView._(
      drawdown,
      drawdown.pct == 0
          ? const []
          : _window(
              drawdown,
              WealthHistory.ofSnapshot(
                snapshot,
                balance: summary?.totalBalanceBrl,
                invested: summary?.totalInvestedBrl,
              ),
            ),
    );
  }

  /// Meses antes do topo, para a linha chegar até ele.
  static const _before = 2;

  final MaxDrawdown drawdown;
  final List<MonthBalance> _months;

  late final CntReadout sentence = drawdownReadout(
    pct: drawdown.pct,
    from: drawdown.peakDate,
    to: drawdown.troughDate,
  );

  /// Sem queda, não há período a citar.
  String? get dates => drawdown.pct == 0
      ? null
      : 'De ${CntFormat.dateBr(drawdown.peakDate)} a '
            '${CntFormat.dateBr(drawdown.troughDate)}';

  bool get estimated => drawdown.estimated || drawdown.partial;

  /// A linha do patrimônio até o ponto mais baixo. Vazia quando não há desenho.
  late final List<WealthPoint> points = _pointsOf(_months);

  /// Onde fica o alfinete em [points].
  late final int? peak = WealthPoint.highWater(points)?.peak;

  static int _month(DateTime date) => date.year * 12 + date.month;

  /// A queda é medida pela rentabilidade de cada dia, e a série é o saldo de fim
  /// de mês, com aportes e retiradas. O desenho só vale quando os dois contam a
  /// mesma história: o maior saldo está no fechamento do mês do topo, ou no
  /// anterior, e a linha termina abaixo dele no mês do ponto mais baixo.
  static List<MonthBalance> _window(
    MaxDrawdown drawdown,
    List<MonthBalance> months,
  ) {
    final top = _month(drawdown.peakDate), low = _month(drawdown.troughDate);
    final window = [
      for (final month in months)
        if (month.date case final date?
            when _month(date) >= top - _before && _month(date) <= low)
          month,
    ];
    final high = WealthPoint.highWater(_pointsOf(window));
    if (high == null || high.atTop) return const [];
    final from = _month(window[high.peak].date!);
    return (from == top || from == top - 1) &&
            _month(window[high.last].date!) == low
        ? window
        : const [];
  }

  static List<WealthPoint> _pointsOf(List<MonthBalance> months) => [
    for (final month in months)
      WealthPoint(
        label: CntFormat.monthKey(month.label),
        date: month.date,
        wealth: month.wealth,
      ),
  ];

  @override
  List<Object?> get props => [drawdown, _months];
}
