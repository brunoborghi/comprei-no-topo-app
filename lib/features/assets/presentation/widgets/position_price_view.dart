import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_distribution.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_period_returns.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_returns_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_returns.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/benchmark_months_cubit.dart';
import 'position_candles.dart';
import 'position_summit.dart';

/// Como o preço se comportou, quando eu comprei e quanto risco carrego.
class PositionPriceView extends StatefulWidget {
  const PositionPriceView({
    super.key,
    required this.asset,
    required this.report,
    required this.transactions,
    required this.masked,
    required this.rangeShown,
    required this.surface,
    this.options,
    this.marketOnly = false,
  });

  final CntArrangeSurface surface;

  /// Nulo num ativo sem opções.
  final Widget? options;

  final PortfolioAssetEntity asset;
  final ReturnReport? report;

  /// Só as do ativo.
  final List<PortfolioTransactionEntity> transactions;
  final bool masked, rangeShown;

  /// Consulta de mercado: não há posição, compra nem retorno a mostrar.
  final bool marketOnly;

  @override
  State<PositionPriceView> createState() => _PositionPriceViewState();
}

class _PositionPriceViewState extends State<PositionPriceView> {
  late List<CntMonthReturn> _months;
  late List<WealthPoint> _points;
  late ({CntHighWater? water, int months, int estimated}) _returns;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void didUpdateWidget(PositionPriceView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.report, oldWidget.report) ||
        widget.asset.ticker != oldWidget.asset.ticker) {
      _read();
    }
  }

  void _read() {
    final ticker = widget.asset.ticker;
    _months = positionMonths(widget.report, ticker);
    _points = positionPoints(WealthHistory.position(widget.report, ticker));
    _returns = returnHighWater(_months);
  }

  DateTime? get _firstPurchase {
    DateTime? first;
    for (final tx in widget.transactions) {
      final date = tx.type == TransactionType.compra ? tx.parsedDate : null;
      if (date != null && (first == null || date.isBefore(first))) first = date;
    }
    return first;
  }

  static String? _note(PositionWindow window) => switch (window.gap) {
    null => estimatedNote(window.estimated),
    (kind: WindowGapKind.short, months: 1) => 'Falta 1 mês fechado',
    (kind: WindowGapKind.short, :final months) =>
      'Faltam $months meses fechados',
    (kind: WindowGapKind.hole, months: _) => switch (window.missing) {
      (:final month, reason: final reason?) =>
        'Sem dado em ${CntFormat.month(month)}: $reason',
      (:final month, reason: null) => 'Sem dado em ${CntFormat.month(month)}',
      null => 'Há mês sem dado no período',
    },
    (kind: WindowGapKind.unknownStart, months: _) =>
      'O histórico não alcança a primeira compra',
  };

  List<CntPeriodReturn> _rows(Map<String, double> ibov) => [
    for (final window in positionWindows(
      _months,
      firstPurchase: _firstPurchase,
      ibov: ibov,
    ))
      if (window.months case final months?)
        CntPeriodReturn(
          months,
          pct: window.pct,
          cdiPct: window.cdiPct,
          ibovPct: window.ibovPct,
          note: _note(window),
        )
      else
        CntPeriodReturn.sinceFirst(
          pct: window.pct,
          cdiPct: window.cdiPct,
          ibovPct: window.ibovPct,
          note: _note(window),
        ),
  ];

  List<Widget> _risk() {
    final row = positionRisk(widget.report?.risk, widget.asset.ticker);
    CntMetric metric(
      CntTerm term,
      String key,
      String Function(double value) show, [
      String? Function(double? value)? reading,
    ]) {
      final sample = row?.metric(key);
      final value = PortfolioRiskMetrics.read(sample);
      return CntMetric(
        term: term,
        value: value == null
            ? const Text(CntFormat.missing, semanticsLabel: 'sem dado')
            : Text(show(value)),
        helpDetail: switch ([
          ?reading?.call(value),
          ?PortfolioRiskMetrics.estimatedMonths(sample),
        ]) {
          [] => null,
          final parts => parts.join(' · '),
        },
        caption: Text(
          row == null
              ? 'Fora do relatório de risco'
              : PortfolioRiskMetrics.sampleCaption(sample),
        ),
      );
    }

    final (:water, months: count, :estimated) = _returns;
    return [
      metric(
        CntTerm.oscilacao,
        'volatility',
        (value) => CntFormat.percent(value, decimals: 1),
      ),
      metric(
        CntTerm.reacaoBolsa,
        'beta',
        CntFormat.decimal,
        PortfolioRiskMetrics.betaReading,
      ),
      metric(
        CntTerm.retornoPeloRisco,
        'sharpe',
        CntFormat.decimal,
        PortfolioRiskMetrics.sharpeReading,
      ),
      CntMetric(
        term: CntTerm.quedaMaximaMensal,
        value: water == null
            ? const Text(CntFormat.missing, semanticsLabel: 'sem dado')
            : Text(CntFormat.percent(-water.worst, decimals: 1)),
        helpDetail: water == null ? null : estimatedNote(estimated),
        caption: Text(
          water == null
              ? 'Precisa de 2 meses seguidos com retorno'
              : '${estimated > 0 ? 'Estimado · do' : 'Do'} retorno acumulado, em '
                    '${CntFormat.plural(count, 'mês', 'meses')}',
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final asset = widget.asset;
    final closed = closedMonths(_months).length;
    Widget section(String title, Widget child, {String? subtitle}) =>
        CntSectionCard(
          embedded: true,
          title: title,
          subtitle: subtitle,
          child: child,
        );
    return CntArrangeBlocks(
      surface: widget.surface,
      blocks: {
        RaioXBlock.candles: asset.effectiveDisplayProfile.hasLiveChart
            ? PositionCandles(ticker: asset.ticker, owned: !widget.marketOnly)
            : CntEmptyState(
                kind: CntEmptyKind.unavailable,
                size: widget.marketOnly
                    ? CntStateSize.section
                    : CntStateSize.inline,
                title: 'Sem gráfico ao vivo deste ativo',
                message: 'O mercado não fornece preços diários para ele.',
              ),
        if (!widget.marketOnly) ...{
          if (_firstPurchase != null)
            RaioXBlock.purchases: PositionSummit.purchases(
              asset: asset,
              transactions: widget.transactions,
              masked: widget.masked,
              rangeShown: widget.rangeShown,
            ),
          if (closed == 0)
            RaioXBlock.periods: const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem retorno mensal deste ativo',
              message: 'Ele aparece depois do primeiro mês fechado.',
            )
          else ...{
            RaioXBlock.periods: section(
              'Rentabilidade por período',
              subtitle: 'Em meses fechados',
              BlocBuilder<BenchmarkMonthsCubit, Map<String, double>>(
                builder: (context, ibov) =>
                    CntPeriodReturns(name: asset.ticker, rows: _rows(ibov)),
              ),
            ),
            RaioXBlock.risk: section(
              'Risco',
              CntStatStrip(minItemWidth: 160, children: _risk()),
            ),
            RaioXBlock.months: section(
              'Rentabilidade mensal',
              CntReturnsTable(months: _months),
            ),
            if (closed >= CntDistribution.monthsNeeded)
              RaioXBlock.distribution: section(
                'Distribuição de retornos',
                CntDistribution(months: _months),
              ),
          },
          if (!asset.hasPricingGap && _points.isNotEmpty)
            RaioXBlock.position: PositionSummit.chart(
              asset: asset,
              points: _points,
              transactions: widget.transactions,
              masked: widget.masked,
            ),
        },
        RaioXBlock.options: ?widget.options,
      },
    );
  }
}
