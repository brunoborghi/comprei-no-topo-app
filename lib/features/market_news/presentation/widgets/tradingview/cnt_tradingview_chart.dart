import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/trade_groups.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_bridge.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_mobile.dart'
    if (dart.library.js_interop) 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_web.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_bridge.dart'
    show CntTvChartController;
export 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';

/// Cross-platform TradingView Lightweight Charts v5.4.0 widget.
/// - Android / iOS: `webview_flutter` loading `assets/charts/tv_chart.html`
/// - Web: `HtmlElementView` + `iframe.srcdoc` with `lightweight-charts.standalone.production.js` inlined
class CntTradingViewChart extends StatefulWidget {
  const CntTradingViewChart({
    super.key,
    required this.bars,
    required this.chartStyle,
    required this.indicators,
    required this.isIntraday,
    this.seriesKey,
    this.drawings = const [],
    this.controller,
    this.disablePointerEvents = false,
    this.onHoverBar,
    this.onChartClick,
    this.trades = const [],
    this.averagePrice,
    this.tradeLabel,
    this.name,
    this.format = CntFormat.decimal,
    this.onEscape,
  });

  final List<CandleBarEntity> bars;
  final CntTvChartStyle chartStyle;
  final CntTvIndicatorFlags indicators;
  final bool isIntraday;

  /// Ver [CntTvChartData.seriesKey].
  final String? seriesKey;
  final List<CntTvDrawing> drawings;
  final CntTvChartController? controller;

  /// Ligue enquanto houver algo do Flutter sobre o gráfico. Rotas já são
  /// tratadas pela página. Um `CntPopover` avisa por `onOpenChanged`.
  final bool disablePointerEvents;
  final ValueChanged<CandleBarEntity?>? onHoverBar;
  final ValueChanged<CntTvClickPoint>? onChartClick;

  /// Compras, vendas e proventos do titular neste ativo.
  final List<TradeMark> trades;

  /// Nível "PM". Nulo com valores ocultos: o eixo diria o preço.
  final double? averagePrice;

  /// A etiqueta de um movimento, mostrada sobre o marcador.
  final Widget Function(BuildContext context, TradeMark mark)? tradeLabel;

  /// Nome do ativo e preço no resumo para o leitor de tela.
  final String? name;
  final String Function(double price) format;

  /// Esc com o foco dentro do gráfico, onde o Flutter não recebe a tecla.
  final VoidCallback? onEscape;

  @override
  State<CntTradingViewChart> createState() => _CntTradingViewChartState();
}

class _CntTradingViewChartState extends State<CntTradingViewChart> {
  /// Só os títulos se redesenham quando a página informa os painéis.
  final _panes = ValueNotifier<List<CntTvPane>>(const []);
  late List<TradeOnBar> _trades = _place();
  late String _summary = _describe();

  /// O marcador com a etiqueta aberta. Enquanto ela está sobre o quadro, o
  /// ponteiro é do Flutter, e é ele quem a fecha.
  CntTvMarkerSpot? _open;

  List<TradeOnBar> _place() => tradesOnBars(widget.trades, widget.bars);

  String _describe() => tvChartSummary(
    bars: widget.bars,
    style: widget.chartStyle,
    isIntraday: widget.isIntraday,
    name: widget.name,
    format: widget.format,
  );

  /// A roda sobre o quadro move a rolagem em volta. No fim dela, passa à de
  /// fora, como o navegador faz.
  void _wheel(double dy) {
    var area = Scrollable.maybeOf(context, axis: Axis.vertical);
    while (area != null) {
      final position = area.position;
      final target = (position.pixels + dy).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (target != position.pixels) return position.pointerScroll(dy);
      area = Scrollable.maybeOf(area.context, axis: Axis.vertical);
    }
  }

  @override
  void didUpdateWidget(CntTradingViewChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.trades, oldWidget.trades) ||
        !identical(widget.bars, oldWidget.bars)) {
      _trades = _place();
    }
    if (!identical(widget.bars, oldWidget.bars) ||
        widget.chartStyle != oldWidget.chartStyle ||
        widget.name != oldWidget.name) {
      _summary = _describe();
    }
    if (widget.seriesKey != oldWidget.seriesKey ||
        widget.disablePointerEvents ||
        _open != null && _marked(_open!.id) == null) {
      _open = null;
    }
  }

  TradeMark? _marked(String id) {
    final index = int.tryParse(id);
    return index == null || index < 0 || index >= _trades.length
        ? null
        : _trades[index].mark;
  }

  /// Ao sair do quadro, a página avisa que não há marcador sob o ponteiro. Isso
  /// acontece sempre que a etiqueta abre, e não a fecha.
  void _marker(CntTvMarkerSpot? spot) {
    if (spot == null || widget.tradeLabel == null) return;
    if (widget.disablePointerEvents || _marked(spot.id) == null) return;
    setState(() => _open = spot);
  }

  void _close() {
    setState(() => _open = null);
    widget.onHoverBar?.call(null);
  }

  void _hover(CandleBarEntity? bar) {
    if (_open == null || bar != null) widget.onHoverBar?.call(bar);
  }

  @override
  void dispose() {
    _panes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          container: true,
          label: _summary,
          child: LayoutBuilder(
            builder: (context, box) => CntTradingViewChartImpl(
              data: CntTvChartData(
                bars: widget.bars,
                theme: CntTvTheme.of(context, width: box.maxWidth),
                chartStyle: widget.chartStyle,
                indicators: widget.indicators,
                isIntraday: widget.isIntraday,
                seriesKey: widget.seriesKey,
                drawings: widget.drawings,
                markers: [
                  for (final (i, (:time, :mark)) in _trades.indexed)
                    CntTvMarker(
                      id: '$i',
                      time: time,
                      kind: mark.kind,
                      color: switch (mark.kind) {
                        TradeKind.income => context.cnt.positive,
                        TradeKind.purchase when mark.nearTop ?? false =>
                          context.cnt.pin,
                        _ => context.cnt.textPrimary,
                      },
                    ),
                ],
                priceLines: [
                  if (widget.averagePrice case final price?)
                    CntTvPriceLine(
                      // Duas casas, como em todo o app. O eixo mostraria seis.
                      price: double.parse(price.toStringAsFixed(2)),
                      title: 'PM',
                      color: context.cnt.textSecondary,
                      labelColor: context.cnt.overlay,
                      labelText: context.cnt.textPrimary,
                    ),
                ],
              ),
              controller: widget.controller,
              disablePointerEvents:
                  widget.disablePointerEvents || _open != null,
              onPanes: (panes) => _panes.value = panes,
              onMarker: _marker,
              onHoverBar: _hover,
              onChartClick: widget.onChartClick,
              onWheel: _wheel,
              onEscape: widget.onEscape,
              title: 'Gráfico de ${widget.name ?? 'preço'}',
            ),
          ),
        ),
        // O ponteiro continua na página.
        IgnorePointer(
          child: ValueListenableBuilder(
            valueListenable: _panes,
            builder: (context, panes, _) => Stack(
              children: [
                for (final pane in panes)
                  Positioned(
                    left: CntSpace.x2,
                    top: pane.top + CntSpace.x1,
                    child: Text(
                      pane.title,
                      style: context.cntText.caption.copyWith(
                        color: context.cnt.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_open case final spot?)
          if (_marked(spot.id) case final mark?)
            _TradeLabel(
              key: ValueKey(spot.id),
              at: spot.at,
              onClose: _close,
              child: widget.tradeLabel!(context, mark),
            ),
      ],
    ),
  );
}

/// A etiqueta sobre um marcador. Fecha quando o ponteiro se afasta dele, com um
/// toque em qualquer ponto ou com Esc.
class _TradeLabel extends StatelessWidget {
  const _TradeLabel({
    super.key,
    required this.at,
    required this.onClose,
    required this.child,
  });
  final Offset at;
  final VoidCallback onClose;
  final Widget child;

  /// Até onde o ponteiro ainda está no marcador.
  static const _reach = CntSpace.x4;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
    child: MouseRegion(
      onHover: (event) {
        if ((event.localPosition - at).distance > _reach) onClose();
      },
      onExit: (_) => onClose(),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => onClose(),
        child: CustomSingleChildLayout(
          delegate: _AboveMark(at),
          child: IgnorePointer(
            child: Semantics(
              liveRegion: true,
              container: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: CntSpace.x3,
                  vertical: CntSpace.x2,
                ),
                decoration: CntElevation.raised.decoration(
                  context.cnt,
                  CntRadius.controls,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// 12 px acima do ponto, sem sair do gráfico. Sem espaço em cima, vai para
/// baixo.
class _AboveMark extends SingleChildLayoutDelegate {
  const _AboveMark(this.at);
  final Offset at;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final above = at.dy - child.height - CntSpace.x3;
    return Offset(
      (at.dx - child.width / 2).clamp(
        0,
        (size.width - child.width).clamp(0, double.infinity),
      ),
      above >= 0
          ? above
          : (at.dy + CntSpace.x3).clamp(
              0,
              (size.height - child.height).clamp(0, double.infinity),
            ),
    );
  }

  @override
  bool shouldRelayout(_AboveMark old) => old.at != at;
}
