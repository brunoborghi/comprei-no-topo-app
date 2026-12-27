import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/preferences/macro_strip_store.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// Exact 5 global index tiles matching `GLOBAL_INDICES` in `LiveMarketView.tsx`.
final class GlobalIndexSpec {
  const GlobalIndexSpec({
    required this.symbol,
    required this.shortLabel,
    required this.sublabel,
    required this.currency,
    required this.fallbackPrice,
    required this.fallbackChangePct,
  });

  final String symbol;
  final String shortLabel;
  final String sublabel;
  final String currency;
  final double fallbackPrice;
  final double fallbackChangePct;

  static const List<GlobalIndexSpec> values = [
    GlobalIndexSpec(
      symbol: '^BVSP',
      shortLabel: 'IBOV',
      sublabel: 'B3 Brasil',
      currency: 'BRL',
      fallbackPrice: 131420.0,
      fallbackChangePct: 0.84,
    ),
    GlobalIndexSpec(
      symbol: '^GSPC',
      shortLabel: 'S&P 500',
      sublabel: 'EUA',
      currency: 'USD',
      fallbackPrice: 5982.40,
      fallbackChangePct: 0.42,
    ),
    GlobalIndexSpec(
      symbol: 'USDBRL=X',
      shortLabel: 'Dólar',
      sublabel: 'USD / BRL',
      currency: 'BRL',
      fallbackPrice: 5.72,
      fallbackChangePct: -0.31,
    ),
    GlobalIndexSpec(
      symbol: 'IFIX.SA',
      shortLabel: 'IFIX',
      sublabel: 'FIIs B3',
      currency: 'BRL',
      fallbackPrice: 3348.10,
      fallbackChangePct: 0.19,
    ),
    GlobalIndexSpec(
      symbol: 'BTC-USD',
      shortLabel: 'BTC',
      sublabel: 'BTC / USD',
      currency: 'USD',
      fallbackPrice: 96450.0,
      fallbackChangePct: 2.15,
    ),
  ];

  static const List<GlobalIndexSpec> catalog = [
    ...values,
    GlobalIndexSpec(
      symbol: '^IXIC',
      shortLabel: 'Nasdaq',
      sublabel: 'EUA',
      currency: 'USD',
      fallbackPrice: 0,
      fallbackChangePct: 0,
    ),
    GlobalIndexSpec(
      symbol: '^DJI',
      shortLabel: 'Dow Jones',
      sublabel: 'EUA',
      currency: 'USD',
      fallbackPrice: 0,
      fallbackChangePct: 0,
    ),
    GlobalIndexSpec(
      symbol: 'EURBRL=X',
      shortLabel: 'Euro',
      sublabel: 'EUR / BRL',
      currency: 'BRL',
      fallbackPrice: 0,
      fallbackChangePct: 0,
    ),
    GlobalIndexSpec(
      symbol: 'GC=F',
      shortLabel: 'Ouro',
      sublabel: 'USD / oz',
      currency: 'USD',
      fallbackPrice: 0,
      fallbackChangePct: 0,
    ),
    GlobalIndexSpec(
      symbol: 'CL=F',
      shortLabel: 'Petróleo',
      sublabel: 'WTI',
      currency: 'USD',
      fallbackPrice: 0,
      fallbackChangePct: 0,
    ),
    GlobalIndexSpec(
      symbol: 'ETH-USD',
      shortLabel: 'ETH',
      sublabel: 'ETH / USD',
      currency: 'USD',
      fallbackPrice: 0,
      fallbackChangePct: 0,
    ),
  ];

  static GlobalIndexSpec? bySymbol(String symbol) {
    for (final spec in catalog) {
      if (spec.symbol.toUpperCase() == symbol.toUpperCase()) return spec;
    }
    return null;
  }
}

sealed class LiveMarketEvent extends Equatable {
  const LiveMarketEvent();

  @override
  List<Object?> get props => [];
}

final class LiveMarketStarted extends LiveMarketEvent {
  const LiveMarketStarted({this.initialSymbol = 'PETR4'});

  final String initialSymbol;

  @override
  List<Object?> get props => [initialSymbol];
}

final class LiveMarketIndicesRequested extends LiveMarketEvent {
  const LiveMarketIndicesRequested();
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

final class LiveMarketMacroStripChanged extends LiveMarketEvent {
  const LiveMarketMacroStripChanged(this.symbols);

  final List<String> symbols;

  @override
  List<Object?> get props => [symbols];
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
    this.indexQuotes = const {},
    this.indicesLoading = false,
    this.indicesFailed = false,
    this.macroStripSymbols = MacroStripStore.defaultSymbols,
    this.hoveredBar,
    this.drawTool = CntTvDrawTool.cursor,
    this.pendingTrendStart,
    this.drawingsBySymbol = const {},
    this.errorMessage,
  });

  final LiveMarketStatus status;
  final String symbol;
  final CntTvTimeframe timeframe;
  final CntTvChartStyle chartStyle;
  final CntTvIndicatorFlags indicators;
  final CandleSeriesEntity? series;
  final Map<String, LiveQuoteEntity> indexQuotes;
  final bool indicesLoading, indicesFailed;
  final List<String> macroStripSymbols;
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
    Map<String, LiveQuoteEntity>? indexQuotes,
    bool clearSeries = false,
    bool? indicesLoading,
    bool? indicesFailed,
    List<String>? macroStripSymbols,
    CandleBarEntity? hoveredBar,
    bool clearHoveredBar = false,
    CntTvDrawTool? drawTool,
    CntTvClickPoint? pendingTrendStart,
    bool clearPendingTrend = false,
    Map<String, List<CntTvDrawing>>? drawingsBySymbol,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LiveMarketState(
      status: status ?? this.status,
      symbol: symbol ?? this.symbol,
      timeframe: timeframe ?? this.timeframe,
      chartStyle: chartStyle ?? this.chartStyle,
      indicators: indicators ?? this.indicators,
      series: clearSeries ? null : (series ?? this.series),
      indexQuotes: indexQuotes ?? this.indexQuotes,
      indicesLoading: indicesLoading ?? this.indicesLoading,
      indicesFailed: indicesFailed ?? this.indicesFailed,
      macroStripSymbols: macroStripSymbols ?? this.macroStripSymbols,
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
    symbol,
    timeframe,
    chartStyle,
    indicators,
    series,
    indexQuotes,
    indicesLoading,
    indicesFailed,
    macroStripSymbols,
    hoveredBar,
    drawTool,
    pendingTrendStart,
    drawingsBySymbol,
    errorMessage,
  ];
}

@injectable
class LiveMarketBloc extends Bloc<LiveMarketEvent, LiveMarketState> {
  LiveMarketBloc(
    this._liveMarketRepository,
    this._marketQuotesRepository,
    this._prefs,
  ) : super(const LiveMarketState()) {
    on<LiveMarketStarted>(_onStarted);
    on<LiveMarketIndicesRequested>(
      _onIndicesRequested,
      transformer: restartable(),
    );
    on<LiveMarketMacroStripChanged>(_onMacroStripChanged);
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

  final LiveMarketRepository _liveMarketRepository;
  final MarketQuotesRepository _marketQuotesRepository;
  final SharedPreferences _prefs;

  Future<void> _onStarted(
    LiveMarketStarted event,
    Emitter<LiveMarketState> emit,
  ) async {
    emit(
      state.copyWith(
        indicesLoading: true,
        indicesFailed: false,
        macroStripSymbols: MacroStripStore.read(_prefs),
      ),
    );
    add(const LiveMarketIndicesRequested());
    add(LiveMarketSymbolRequested(symbol: event.initialSymbol));
  }

  Future<void> _onMacroStripChanged(
    LiveMarketMacroStripChanged event,
    Emitter<LiveMarketState> emit,
  ) async {
    final symbols = event.symbols.isEmpty
        ? MacroStripStore.defaultSymbols
        : event.symbols;
    await MacroStripStore.write(_prefs, symbols);
    emit(
      state.copyWith(
        indicesLoading: true,
        indicesFailed: false,
        macroStripSymbols: symbols,
      ),
    );
    add(const LiveMarketIndicesRequested());
  }

  // Five-day intraday bars cover indices with no daily archive.
  Future<CandleSeriesEntity?> brazilSeries(String symbol) async {
    final result = await _liveMarketRepository.fetchCandles(
      symbol: symbol,
      range: CntTvTimeframe.d5.range,
      interval: CntTvTimeframe.d5.interval,
    );
    return result.dataOrNull;
  }

  Future<void> _onIndicesRequested(
    LiveMarketIndicesRequested event,
    Emitter<LiveMarketState> emit,
  ) async {
    final symbols = state.macroStripSymbols;
    emit(state.copyWith(indicesLoading: true, indicesFailed: false));
    final result = await _marketQuotesRepository.fetchQuotes(symbols);
    if (emit.isDone) return;
    result.fold(
      onSuccess: (batch) => emit(
        state.copyWith(indicesLoading: false, indexQuotes: batch.quotes),
      ),
      onFailure: (_) =>
          emit(state.copyWith(indicesLoading: false, indicesFailed: true)),
    );
  }

  Future<void> _onSymbolRequested(
    LiveMarketSymbolRequested event,
    Emitter<LiveMarketState> emit,
  ) async {
    final targetSymbol = event.symbol.trim().toUpperCase();
    final targetTf = event.timeframe ?? state.timeframe;

    emit(
      state.copyWith(
        status: LiveMarketStatus.loading,
        symbol: targetSymbol,
        timeframe: targetTf,
        // Candles of another asset must not sit under the new ticker.
        clearSeries: targetSymbol != state.symbol,
        clearHoveredBar: true,
        clearPendingTrend: true,
        clearError: true,
      ),
    );

    final result = await _liveMarketRepository.fetchCandles(
      symbol: targetSymbol,
      range: targetTf.range,
      interval: targetTf.interval,
    );

    result.fold(
      onSuccess: (series) {
        emit(
          state.copyWith(
            status: LiveMarketStatus.ready,
            series: series,
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: LiveMarketStatus.failure,
            errorMessage: failure.message,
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
          label: 'S/R ${price.toStringAsFixed(2)}',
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
