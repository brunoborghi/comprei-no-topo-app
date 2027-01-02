import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_purchase_label.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_range_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/trade_groups.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/purchase_reading_cubit.dart';
import 'purchase_crossings.dart';
import 'purchase_reading_scope.dart';

/// O histórico de uma posição na forma do gráfico do topo.
List<WealthPoint> positionPoints(Iterable<MonthBalance> months) => [
  for (final p in months)
    WealthPoint(
      label: CntFormat.monthKey(p.label),
      date: p.date,
      wealth: p.wealth,
      invested: p.invested,
      contribution: switch (p.contribution) {
        final value? when value > 0 => value,
        _ => null,
      },
    ),
];

/// O topo da carteira inteira, com o saldo de agora.
CntHighWater? walletSummit(PortfolioView view) => WealthPoint.highWater(
  positionPoints(
    WealthHistory.ofSnapshot(
      view.snapshot,
      balance: view.summary?.totalBalanceBrl,
      invested: view.summary?.totalInvestedBrl,
    ),
  ),
);

/// A posição contra o topo dela, com um alfinete por compra, e o que as compras
/// dizem.
class PositionSummit extends StatelessWidget {
  const PositionSummit({
    super.key,
    required this.asset,
    required this.points,
    required this.transactions,
    required this.masked,
    this.rangeShown = false,
  }) : _part = null,
       plotHeight = null;

  /// Só o gráfico do saldo, com os alfinetes. Com [plotHeight], fica só o
  /// desenho, nessa altura: sem título, leitura nem botões.
  const PositionSummit.chart({
    super.key,
    required this.asset,
    required this.points,
    required this.transactions,
    required this.masked,
    this.plotHeight,
  }) : rangeShown = false,
       _part = _SummitPart.chart;

  /// Só o que as compras dizem.
  const PositionSummit.purchases({
    super.key,
    required this.asset,
    required this.transactions,
    required this.masked,
    this.rangeShown = false,
  }) : points = const [],
       plotHeight = null,
       _part = _SummitPart.purchases;

  /// Nula mostra as duas partes.
  final _SummitPart? _part;
  final PortfolioAssetEntity asset;
  final List<WealthPoint> points;
  final List<PortfolioTransactionEntity> transactions;
  final bool masked;
  final double? plotHeight;

  /// A faixa de 52 semanas já está em outro lugar da tela.
  final bool rangeShown;

  @override
  Widget build(BuildContext context) => PurchaseReadingScope(
    ticker: asset.ticker,
    transactions: transactions,
    listed: asset.effectiveDisplayProfile.hasLiveChart,
    builder: (context, state) => _PositionSummit(widget: this, state: state),
  );
}

enum _SummitPart { chart, purchases }

class _PositionSummit extends StatefulWidget {
  const _PositionSummit({required this.widget, required this.state});
  final PositionSummit widget;
  final PurchaseReadingState state;

  @override
  State<_PositionSummit> createState() => _PositionSummitState();
}

class _PositionSummitState extends State<_PositionSummit> {
  late List<({int index, TradeMark mark})> _pins = _place();

  PositionSummit get _of => widget.widget;
  CntCurrency get _currency => _of.asset.currency == CurrencyCode.usd
      ? CntCurrency.usd
      : CntCurrency.brl;

  @override
  void didUpdateWidget(_PositionSummit oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.reading != oldWidget.state.reading ||
        !identical(_of.points, oldWidget.widget.points)) {
      _pins = _place();
    }
  }

  /// A série é mensal: o alfinete fica no mês da compra, e as compras do mesmo
  /// mês dividem um só.
  List<({int index, TradeMark mark})> _place() {
    final months = <(int, int), int>{
      for (final (i, point) in _of.points.indexed)
        if (point.date case final date?) (date.year, date.month): i,
    };
    final groups = <int, List<TradeMark>>{};
    final visible = widget.state.reading.purchases.where(
      (mark) => months.containsKey((mark.date.year, mark.date.month)),
    );
    for (final mark in groupPurchases(visible)) {
      (groups[months[(mark.date.year, mark.date.month)]!] ??= []).add(mark);
    }
    return [
      for (final MapEntry(key: index, value: group) in groups.entries)
        (index: index, mark: mergeTrades(group)),
    ];
  }

  CntSummitPin _pin(int index, TradeMark mark) {
    final label = tradeLabel(mark, _currency);
    return CntSummitPin(
      index,
      nearTop: mark.nearTop ?? false,
      spoken: label.spoken(masked: _of.masked),
      label: (_) => label,
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = context.cntText.sectionTitle;
    final chart = CntSummitChart(
      key: ValueKey(_of.asset.ticker),
      title: 'Valor da posição',
      seriesLabel: 'Posição',
      data: _of.points,
      isMasked: _of.masked,
      pins: [for (final (:index, :mark) in _pins) _pin(index, mark)],
    );
    if (_of.plotHeight case final height?) {
      return SizedBox(height: height, child: chart);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        if (_of.points.isNotEmpty) ...[
          Semantics(
            header: true,
            child: Text('Valor da posição', style: title),
          ),
          chart,
        ],
        if (_of._part != _SummitPart.chart && widget.state.reading.total > 0)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PurchaseReadingStrip(
                reading: widget.state.reading,
                loading: widget.state.loading,
                currency: _currency,
                averagePrice: _of.rangeShown ? null : _of.asset.avgPrice,
              ),
              PurchaseCrossings(
                state: widget.state,
                holding: _of.asset.quantity > 0,
              ),
            ],
          ),
      ],
    );
  }
}

/// A etiqueta de um movimento, no gráfico da posição e nas velas.
CntPurchaseLabel tradeLabel(TradeMark mark, CntCurrency currency) {
  final (name, plural) = switch (mark.kind) {
    TradeKind.purchase => ('Compra', 'compras'),
    TradeKind.sale => ('Venda', 'vendas'),
    TradeKind.income => ('Provento', 'proventos'),
  };
  return CntPurchaseLabel(
    name: name,
    plural: plural,
    date: mark.date,
    until: mark.until,
    quantity: mark.quantity,
    price: mark.price,
    currency: currency,
    changePct: mark.changePct,
    nearTop: mark.nearTop ?? false,
    count: mark.count,
    nearTopCount: mark.nearTopCount,
  );
}

/// O que as compras dizem: o preço médio na faixa de 52 semanas, quantas foram
/// perto da máxima, a melhor e a pior.
class PurchaseReadingStrip extends StatelessWidget {
  const PurchaseReadingStrip({
    super.key,
    required this.reading,
    this.loading = false,
    this.currency = CntCurrency.brl,
    this.averagePrice,
  });

  final PurchaseReading reading;

  /// As velas ainda não chegaram.
  final bool loading;
  final CntCurrency currency;

  /// Nulo quando a faixa já está em outro lugar da tela.
  final double? averagePrice;

  String _nearCaption(CntVoiceCopy voice) {
    if (reading.assessed == 0) return 'Sem preços da época para comparar';
    return [
      // O rótulo não diz de que período é a máxima.
      '52 semanas',
      if (reading.assessed < reading.total)
        '${reading.assessed} de ${reading.total} avaliadas',
      if (reading.nearTop > 0) ?voice.nearHigh,
    ].join(' · ');
  }

  CntMetric _result(String label, TradeMark mark) => CntMetric(
    label: label,
    value: CntDelta(mark.changePct),
    caption: Text(
      CntFormat.dateBr(mark.date.toIso8601String().substring(0, 10)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final PurchaseReading(:low, :high, :price, :best, :worst) = reading;
    final near = _nearCaption(CntVoice.of(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        Semantics(
          header: true,
          child: Text('Compras', style: context.cntText.sectionTitle),
        ),
        if (averagePrice case final average?
            when average > 0 && low != null && high != null && low < high)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x1,
            children: [
              Text('Preço médio · 52 semanas', style: context.cntText.label),
              CntRangeBar(
                value: price,
                min: low,
                max: high,
                valueName: 'Preço de hoje',
                minName: 'mínimo de 52 semanas',
                maxName: 'máximo de 52 semanas',
                currency: currency,
                marks: [CntRangeMark('Preço médio', average, private: true)],
              ),
            ],
          ),
        CntStatStrip(
          children: [
            CntMetric(
              label: 'Compras perto da máxima',
              value: loading
                  ? null
                  : Text(
                      reading.assessed == 0
                          ? CntFormat.missing
                          : '${reading.nearTop} de ${reading.assessed}',
                    ),
              caption: loading ? null : Text(near),
            ),
            if (best != null && worst != null)
              if (identical(best, worst))
                _result('Desde a compra', best)
              else ...[
                _result('Melhor compra', best),
                _result('Pior compra', worst),
              ],
          ],
        ),
      ],
    );
  }
}
