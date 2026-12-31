import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Exact timeframe specs matching `TIMEFRAMES` in `LiveMarketView.tsx`.
enum CntTvTimeframe {
  d1('1D', '1d', '5m', '5 min'),
  d5('5D', '5d', '15m', '15 min'),
  m1('1M', '1mo', '1h', '1 hora'),
  m3('3M', '3mo', '1d', 'diária'),
  m6('6M', '6mo', '1d', 'diária'),
  y1('1A', '1y', '1d', 'diária'),
  y5('5A', '5y', '1wk', 'semanal');

  const CntTvTimeframe(this.label, this.range, this.interval, this.detail);
  final String label;
  final String range;
  final String interval;
  final String detail;
}

sealed class LiveMarketEvent extends Equatable {
  const LiveMarketEvent();

  @override
  List<Object?> get props => [];
}

final class LiveMarketSymbolRequested extends LiveMarketEvent {
  const LiveMarketSymbolRequested({required this.symbol, this.timeframe});

  final String symbol;
  final CntTvTimeframe? timeframe;

  @override
  List<Object?> get props => [symbol, timeframe];
}

final class LiveMarketStyleChanged extends LiveMarketEvent {
  const LiveMarketStyleChanged(this.style);

  final CntTvChartStyle style;

  @override
  List<Object?> get props => [style];
}

final class LiveMarketIndicatorToggled extends LiveMarketEvent {
  const LiveMarketIndicatorToggled(this.indicatorKey);

  final String indicatorKey;

  @override
  List<Object?> get props => [indicatorKey];
}

final class LiveMarketHoverBarChanged extends LiveMarketEvent {
  const LiveMarketHoverBarChanged(this.bar);

  final CandleBarEntity? bar;

  @override
  List<Object?> get props => [bar];
}

final class LiveMarketDrawToolChanged extends LiveMarketEvent {
  const LiveMarketDrawToolChanged(this.tool);

  final CntTvDrawTool tool;

  @override
  List<Object?> get props => [tool];
}

final class LiveMarketChartClicked extends LiveMarketEvent {
  const LiveMarketChartClicked(this.point);

  final CntTvClickPoint point;

  @override
  List<Object?> get props => [point];
}

final class LiveMarketDrawingsCleared extends LiveMarketEvent {
  const LiveMarketDrawingsCleared();
}

enum LiveMarketStatus { initial, loading, ready, failure }

final class LiveMarketState extends Equatable {
  const LiveMarketState({
    this.status = LiveMarketStatus.initial,
    this.symbol = 'PETR4',
    this.timeframe = CntTvTimeframe.m6,
    this.chartStyle = CntTvChartStyle.candlestick,
    this.indicators = const CntTvIndicatorFlags(),
    this.series,
    this.hoveredBar,
    this.drawTool = CntTvDrawTool.cursor,
    this.pendingTrendStart,
    this.drawingsBySymbol = const {},
    this.errorMessage,
    this.refreshFailed = false,
  });

  /// Outcome of the last finished request. It survives the next attempt, so a
  /// retry in progress never looks like a recovered connection.
  final bool refreshFailed;
  final LiveMarketStatus status;
  final String symbol;
  final CntTvTimeframe timeframe;
  final CntTvChartStyle chartStyle;
  final CntTvIndicatorFlags indicators;
  final CandleSeriesEntity? series;
  final CandleBarEntity? hoveredBar;
  final CntTvDrawTool drawTool;
  final CntTvClickPoint? pendingTrendStart;
  final Map<String, List<CntTvDrawing>> drawingsBySymbol;
  final String? errorMessage;

  String get displayTicker =>
      symbol.replaceFirst(RegExp(r'\.SA$', caseSensitive: false), '');

  List<CntTvDrawing> get activeDrawings =>
      drawingsBySymbol[displayTicker] ?? const [];

  CandleBarEntity? get displayBar {
    if (hoveredBar != null) return hoveredBar;
    final bars = series?.bars ?? const [];
    return bars.isNotEmpty ? bars.last : null;
  }

  LiveMarketState copyWith({
    LiveMarketStatus? status,
    String? symbol,
    CntTvTimeframe? timeframe,
    CntTvChartStyle? chartStyle,
    CntTvIndicatorFlags? indicators,
    CandleSeriesEntity? series,
    bool clearSeries = false,
    CandleBarEntity? hoveredBar,
    bool clearHoveredBar = false,
    CntTvDrawTool? drawTool,
    CntTvClickPoint? pendingTrendStart,
    bool clearPendingTrend = false,
    Map<String, List<CntTvDrawing>>? drawingsBySymbol,
    String? errorMessage,
    bool clearError = false,
    bool? refreshFailed,
  }) {
    return LiveMarketState(
      refreshFailed: refreshFailed ?? this.refreshFailed,
      status: status ?? this.status,
      symbol: symbol ?? this.symbol,
      timeframe: timeframe ?? this.timeframe,
      chartStyle: chartStyle ?? this.chartStyle,
      indicators: indicators ?? this.indicators,
      series: clearSeries ? null : series ?? this.series,
      hoveredBar: clearHoveredBar ? null : (hoveredBar ?? this.hoveredBar),
      drawTool: drawTool ?? this.drawTool,
      pendingTrendStart: clearPendingTrend
          ? null
          : (pendingTrendStart ?? this.pendingTrendStart),
      drawingsBySymbol: drawingsBySymbol ?? this.drawingsBySymbol,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  /// True while a newly requested symbol's candles have not yet arrived,
  /// preventing the UI from showing the previous symbol's price under the new ticker.
  bool get isSymbolSwitching =>
      status == LiveMarketStatus.loading &&
      (series == null || series!.symbol.toUpperCase() != symbol.toUpperCase());

  @override
  List<Object?> get props => [
    status,
    refreshFailed,
    symbol,
    timeframe,
    chartStyle,
    indicators,
    series,
    hoveredBar,
    drawTool,
    pendingTrendStart,
    drawingsBySymbol,
    errorMessage,
  ];
}

@injectable
class LiveMarketBloc extends Bloc<LiveMarketEvent, LiveMarketState> {
  LiveMarketBloc(this._candles) : super(const LiveMarketState()) {
    on<LiveMarketSymbolRequested>(
      _onSymbolRequested,
      transformer: restartable(),
    );
    on<LiveMarketStyleChanged>(
      (event, emit) => emit(state.copyWith(chartStyle: event.style)),
    );
    on<LiveMarketIndicatorToggled>(
      (event, emit) => emit(
        state.copyWith(indicators: state.indicators.toggle(event.indicatorKey)),
      ),
    );
    on<LiveMarketHoverBarChanged>(
      (event, emit) => emit(
        event.bar == null
            ? state.copyWith(clearHoveredBar: true)
            : state.copyWith(hoveredBar: event.bar),
      ),
    );
    on<LiveMarketDrawToolChanged>(
      (event, emit) =>
          emit(state.copyWith(drawTool: event.tool, clearPendingTrend: true)),
    );
    on<LiveMarketChartClicked>(_onChartClicked);
    on<LiveMarketDrawingsCleared>(_onDrawingsCleared);
  }

  final LoadMarketCandles _candles;
  final _reads = LatestMarketRead();

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }

  Future<void> _onSymbolRequested(
    LiveMarketSymbolRequested event,
    Emitter<LiveMarketState> emit,
  ) async {
    if (isClosed) return;
    final targetSymbol = event.symbol.trim().toUpperCase();
    final targetTf = event.timeframe ?? state.timeframe;
    // A recarga periódica e o botão pedem o ativo e o período à vista.
    final reloading =
        state.series != null &&
        targetSymbol == state.symbol &&
        event.timeframe == state.timeframe;
    final read = _reads.start(fresh: reloading);

    emit(
      state.copyWith(
        status: LiveMarketStatus.loading,
        symbol: targetSymbol,
        clearSeries:
            state.symbol != targetSymbol || state.timeframe != targetTf,
        timeframe: targetTf,
        clearHoveredBar: true,
        clearPendingTrend: true,
        clearError: true,
        refreshFailed: state.symbol == targetSymbol && state.refreshFailed,
      ),
    );

    final result = await _candles(
      read,
      symbol: targetSymbol,
      range: targetTf.range,
      interval: targetTf.interval,
    );
    if (emit.isDone || read.cancelled || isClosed) return;

    result.fold(
      onSuccess: (series) {
        emit(
          state.copyWith(
            status: LiveMarketStatus.ready,
            series: series,
            clearError: true,
            refreshFailed: false,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: LiveMarketStatus.failure,
            errorMessage: failure.message,
            refreshFailed: true,
          ),
        );
      },
    );
  }

  void _onChartClicked(
    LiveMarketChartClicked event,
    Emitter<LiveMarketState> emit,
  ) {
    if (state.drawTool == CntTvDrawTool.cursor) return;

    final sym = state.displayTicker;
    final existing = List<CntTvDrawing>.from(state.activeDrawings);

    if (state.drawTool == CntTvDrawTool.horizontal) {
      final price = event.point.price;
      existing.add(
        CntTvDrawing.horizontal(
          id: 'hl_${DateTime.now().millisecondsSinceEpoch}',
          price: price,
          label: 'S/R ${CntFormat.decimal(price)}',
        ),
      );
      emit(
        state.copyWith(
          drawTool: CntTvDrawTool.cursor,
          drawingsBySymbol: {...state.drawingsBySymbol, sym: existing},
        ),
      );
      return;
    }

    if (state.drawTool == CntTvDrawTool.trendline) {
      final p1 = state.pendingTrendStart;
      if (p1 == null) {
        emit(state.copyWith(pendingTrendStart: event.point));
      } else if (p1.time != event.point.time) {
        existing.add(
          CntTvDrawing.trendline(
            id: 'tl_${DateTime.now().millisecondsSinceEpoch}',
            p1: p1,
            p2: event.point,
          ),
        );
        emit(
          state.copyWith(
            drawTool: CntTvDrawTool.cursor,
            clearPendingTrend: true,
            drawingsBySymbol: {...state.drawingsBySymbol, sym: existing},
          ),
        );
      }
    }
  }

  void _onDrawingsCleared(
    LiveMarketDrawingsCleared event,
    Emitter<LiveMarketState> emit,
  ) {
    final sym = state.displayTicker;
    final nextMap = Map<String, List<CntTvDrawing>>.from(state.drawingsBySymbol)
      ..remove(sym);
    emit(state.copyWith(drawingsBySymbol: nextMap, clearPendingTrend: true));
  }
}
