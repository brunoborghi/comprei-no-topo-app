import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/purchase_reading_cubit.dart';
import 'position_trades.dart';

/// As velas do Mercado, entregues pelo app: a tela do ativo não conhece o
/// gráfico de outra área.
typedef PositionChartBuilder = Widget Function({
  required List<CandleBarEntity> bars,
  required String seriesKey,
  required List<TradeMark> trades,
  required double? averagePrice,
  required Widget Function(BuildContext context, TradeMark mark) tradeLabel,
});

enum _Span {
  month('1 mês', 1),
  half('6 meses', 6),
  year('1 ano', 12),
  all('5 anos', null);

  const _Span(this.label, this.months);
  final String label;

  /// Nulo mostra tudo o que veio.
  final int? months;
}

/// As velas diárias com um ponto por movimento e a linha
/// do preço médio. Fica sob um `PurchaseReadingHost`, que guarda as velas.
class PositionCandles extends StatefulWidget {
  const PositionCandles({super.key, required this.ticker, this.owned = true});

  final String ticker;

  /// Fora da carteira não há compra nem preço médio a explicar.
  final bool owned;

  @override
  State<PositionCandles> createState() => _PositionCandlesState();
}

class _PositionCandlesState extends State<PositionCandles> {
  _Span _span = _Span.year;
  (CandleSeriesEntity, _Span)? _key;
  List<CandleBarEntity> _bars = const [];

  @override
  void initState() {
    super.initState();
    context.read<PurchaseReadingCubit>().requestCandles();
  }

  /// A mesma lista enquanto a série e o período forem os mesmos: o gráfico
  /// compara por identidade.
  List<CandleBarEntity> _visible(CandleSeriesEntity series) {
    final key = (series, _span);
    if (identical(_key?.$1, series) && _key?.$2 == _span) return _bars;
    _key = key;
    final months = _span.months;
    if (months == null || series.bars.isEmpty) return _bars = series.bars;
    final last = DateTime.fromMillisecondsSinceEpoch(
      series.bars.last.time * 1000,
      isUtc: true,
    );
    final from =
        DateTime.utc(
          last.year,
          last.month - months,
          last.day,
        ).millisecondsSinceEpoch ~/
        1000;
    return _bars = [
      for (final bar in series.bars)
        if (bar.time >= from) bar,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final chart = context.read<PositionChartBuilder?>();
    if (chart == null) return const SizedBox.shrink();
    return CntSectionCard(
      embedded: true,
      title: 'Cotação',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CntSegmentedTabs<_Span>(
              items: [
                for (final span in _Span.values) (id: span, label: span.label),
              ],
              selected: _span,
              onChanged: (span) => setState(() => _span = span),
            ),
          ),
          PositionTrades(
            symbol: widget.ticker,
            builder: (context, trades, averagePrice, label) {
              final state = context.watch<PurchaseReadingCubit>().state;
              final series = state.series;
              final marks = [
                if (widget.owned && trades.isNotEmpty) 'Pontos: operações',
                if (averagePrice != null) 'PM: preço médio',
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x2,
                children: [
                  // A falha com o texto ampliado pode passar da altura do gráfico.
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: CntChartTheme.heightWide,
                    ),
                    child: CntPending(
                      loading: state.loading && series == null,
                      label: 'Carregando as velas',
                      placeholder: const CntShapedSkeleton.curve(
                        height: CntChartTheme.heightWide,
                      ),
                      // Uma resposta sem preços ainda traz a série. Sem ela, a
                      // consulta falhou.
                      child: series == null
                          ? CntLoadFailure(
                              subject: 'as velas',
                              onRetry: context
                                  .read<PurchaseReadingCubit>()
                                  .requestCandles,
                            )
                          : series.bars.isEmpty
                          ? const CntEmptyState(
                              kind: CntEmptyKind.unavailable,
                              title: 'Sem velas deste ativo',
                              message:
                                  'O mercado respondeu sem preços diários '
                                  'nos últimos 5 anos.',
                            )
                          : SizedBox(
                              height: CntChartTheme.heightWide,
                              child: chart(
                                bars: _visible(series),
                                seriesKey:
                                    '${series.symbol}|raiox|${_span.name}',
                                trades: trades,
                                averagePrice: averagePrice,
                                tradeLabel: label,
                              ),
                            ),
                    ),
                  ),
                  if (series != null &&
                      series.bars.isNotEmpty &&
                      marks.isNotEmpty)
                    Text(
                      marks.join(' · '),
                      style: context.cntText.caption.copyWith(
                        color: context.cnt.textSecondary,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
