import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/macro_strip_preferences.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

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

sealed class MarketIndicesEvent extends Equatable {
  const MarketIndicesEvent();

  @override
  List<Object?> get props => [];
}

final class MarketIndicesStarted extends MarketIndicesEvent {
  const MarketIndicesStarted();
}

final class LiveMarketIndicesRequested extends MarketIndicesEvent {
  const LiveMarketIndicesRequested();
}

final class LiveMarketMacroStripChanged extends MarketIndicesEvent {
  LiveMarketMacroStripChanged(List<String> symbols)
    : symbols = MacroStripPreferences.normalize(symbols);

  final List<String> symbols;

  @override
  List<Object?> get props => [symbols];
}

final class MarketIndicesState extends Equatable {
  const MarketIndicesState({
    this.macroStripSymbols = MacroStripPreferences.defaultSymbols,
    this.indexQuotes = const {},
    this.indicesLoading = false,
    this.indicesFailed = false,
  });
  final List<String> macroStripSymbols;
  final Map<String, LiveQuoteEntity> indexQuotes;
  final bool indicesLoading, indicesFailed;
  @override
  List<Object?> get props => [
    macroStripSymbols,
    indexQuotes,
    indicesLoading,
    indicesFailed,
  ];
}

@injectable
class MarketIndicesBloc extends Bloc<MarketIndicesEvent, MarketIndicesState> {
  MarketIndicesBloc(this._quotes, this._prefs)
    : super(const MarketIndicesState()) {
    on<MarketIndicesStarted>((event, emit) async {
      final version = _version;
      final saved = await _prefs.read();
      if (isClosed || emit.isDone || version != _version) return;
      await _load(
        saved.dataOrNull ?? MacroStripPreferences.defaultSymbols,
        emit,
      );
    });
    on<LiveMarketIndicesRequested>(
      (event, emit) => _load(state.macroStripSymbols, emit),
    );
    on<LiveMarketMacroStripChanged>((event, emit) async {
      if (isClosed) return;
      _version++;
      final saved = await _prefs.write(event.symbols);
      if (isClosed || emit.isDone) return;
      if (saved.isErr) {
        emit(
          MarketIndicesState(
            macroStripSymbols: state.macroStripSymbols,
            indexQuotes: state.indexQuotes,
            indicesFailed: true,
          ),
        );
        return;
      }
      if (!isClosed && !emit.isDone) add(_SavedStrip(event.symbols));
    }, transformer: sequential());
    on<_SavedStrip>((event, emit) => _load(event.symbols, emit));
  }
  final MarketQuotesRepository _quotes;
  int _version = 0;
  final MacroStripPreferences _prefs;
  final _reads = LatestMarketRead();
  Future<void> _load(
    List<String> requested,
    Emitter<MarketIndicesState> emit,
  ) async {
    if (isClosed) return;
    final symbols = List<String>.unmodifiable(requested);
    final read = _reads.start();
    Map<String, LiveQuoteEntity> selected(
      Map<String, LiveQuoteEntity> quotes,
    ) => Map.unmodifiable({
      for (final symbol in symbols)
        if (quotes[symbol]?.ticker.toUpperCase() == symbol.toUpperCase())
          symbol: quotes[symbol]!,
    });
    final previous = selected(state.indexQuotes);
    emit(
      MarketIndicesState(
        macroStripSymbols: symbols,
        indexQuotes: previous,
        indicesLoading: true,
      ),
    );
    final result = await _quotes.fetchQuotes(symbols, read: read);
    if (isClosed || read.cancelled || emit.isDone) return;
    final batch = result.dataOrNull;
    emit(
      MarketIndicesState(
        macroStripSymbols: symbols,
        indexQuotes: batch == null ? previous : selected(batch.quotes),
        indicesFailed: batch == null,
      ),
    );
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}

final class _SavedStrip extends MarketIndicesEvent {
  const _SavedStrip(this.symbols);
  final List<String> symbols;
  @override
  List<Object?> get props => [symbols];
}
