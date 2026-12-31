import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/macro_strip_preferences.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Exact 5 global index tiles matching `GLOBAL_INDICES` in `LiveMarketView.tsx`.
final class GlobalIndexSpec {
  const GlobalIndexSpec({
    required this.symbol,
    required this.shortLabel,
    required this.sublabel,
    required this.currency,
  });

  final String symbol;
  final String shortLabel;
  final String sublabel;
  final String currency;

  static const List<GlobalIndexSpec> values = [
    GlobalIndexSpec(
      symbol: '^BVSP',
      shortLabel: 'IBOV',
      sublabel: 'B3 Brasil',
      currency: 'BRL',
    ),
    GlobalIndexSpec(
      symbol: '^GSPC',
      shortLabel: 'S&P 500',
      sublabel: 'EUA',
      currency: 'USD',
    ),
    GlobalIndexSpec(
      symbol: 'USDBRL=X',
      shortLabel: 'Dólar',
      sublabel: 'USD / BRL',
      currency: 'BRL',
    ),
    GlobalIndexSpec(
      symbol: 'IFIX.SA',
      shortLabel: 'IFIX',
      sublabel: 'FIIs B3',
      currency: 'BRL',
    ),
    GlobalIndexSpec(
      symbol: 'BTC-USD',
      shortLabel: 'BTC',
      sublabel: 'BTC / USD',
      currency: 'USD',
    ),
  ];

  static const List<GlobalIndexSpec> catalog = [
    ...values,
    GlobalIndexSpec(
      symbol: '^IXIC',
      shortLabel: 'Nasdaq',
      sublabel: 'EUA',
      currency: 'USD',
    ),
    GlobalIndexSpec(
      symbol: '^DJI',
      shortLabel: 'Dow Jones',
      sublabel: 'EUA',
      currency: 'USD',
    ),
    GlobalIndexSpec(
      symbol: 'EURBRL=X',
      shortLabel: 'Euro',
      sublabel: 'EUR / BRL',
      currency: 'BRL',
    ),
    GlobalIndexSpec(
      symbol: 'GC=F',
      shortLabel: 'Ouro',
      sublabel: 'USD / oz',
      currency: 'USD',
    ),
    GlobalIndexSpec(
      symbol: 'CL=F',
      shortLabel: 'Petróleo',
      sublabel: 'WTI',
      currency: 'USD',
    ),
    GlobalIndexSpec(
      symbol: 'ETH-USD',
      shortLabel: 'ETH',
      sublabel: 'ETH / USD',
      currency: 'USD',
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
  const MarketIndicesStarted({
    this.defaults = MacroStripPreferences.defaults,
    this.known = const {},
  });

  /// A faixa de quem ainda não escolheu a sua, vinda da configuração.
  final List<String> defaults;

  /// As cotações que a carteira já tem: a faixa pede só o que falta.
  final Map<String, LiveQuoteEntity> known;

  @override
  List<Object?> get props => [defaults, known];
}

/// A faixa padrão mudou na configuração. Quem escolheu a sua não é afetado.
final class MarketIndicesDefaultsChanged extends MarketIndicesEvent {
  const MarketIndicesDefaultsChanged(this.defaults);
  final List<String> defaults;

  @override
  List<Object?> get props => [defaults];
}

/// A carteira leu cotações, inclusive as da faixa.
final class MarketIndicesQuotesShared extends MarketIndicesEvent {
  const MarketIndicesQuotesShared(this.quotes);
  final Map<String, LiveQuoteEntity> quotes;

  @override
  List<Object?> get props => [quotes];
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
    this.macroStripSymbols = MacroStripPreferences.defaults,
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
      _defaults = event.defaults;
      final version = _version;
      final saved = (await _prefs.read()).dataOrNull;
      if (isClosed || emit.isDone || version != _version) return;
      _started = true;
      // Sem escolha gravada, a preferência devolve a própria lista do código.
      _chosen =
          saved != null && !identical(saved, MacroStripPreferences.defaults);
      await _load(_chosen ? saved! : _defaults, emit, known: event.known);
    });
    on<MarketIndicesDefaultsChanged>((event, emit) async {
      if (listEquals(event.defaults, _defaults)) return;
      _defaults = event.defaults;
      if (!_started || _chosen) return;
      await _load(_defaults, emit, known: state.indexQuotes);
    });
    on<MarketIndicesQuotesShared>((event, emit) {
      final quotes = _of(state.macroStripSymbols, [
        event.quotes,
        state.indexQuotes,
      ]);
      emit(
        MarketIndicesState(
          macroStripSymbols: state.macroStripSymbols,
          indexQuotes: quotes,
          indicesLoading: state.indicesLoading,
          indicesFailed:
              state.indicesFailed &&
              quotes.length < state.macroStripSymbols.length,
        ),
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
    on<_SavedStrip>((event, emit) {
      _chosen = true;
      return _load(event.symbols, emit);
    });
  }
  final MarketQuotesRepository _quotes;
  int _version = 0;
  List<String> _defaults = MacroStripPreferences.defaults;
  bool _started = false, _chosen = false;
  final MacroStripPreferences _prefs;
  final _reads = LatestMarketRead();

  /// A cotação de cada símbolo na primeira fonte que a tem.
  static Map<String, LiveQuoteEntity> _of(
    List<String> symbols,
    List<Map<String, LiveQuoteEntity>> sources,
  ) => Map.unmodifiable({
    for (final symbol in symbols)
      symbol: ?sources
          .map((quotes) => quotes[symbol])
          .where((quote) => quote?.ticker.toUpperCase() == symbol.toUpperCase())
          .firstOrNull,
  });

  /// Pede só o que [known] não traz. Sem ele, pede a faixa toda.
  Future<void> _load(
    List<String> requested,
    Emitter<MarketIndicesState> emit, {
    Map<String, LiveQuoteEntity> known = const {},
  }) async {
    if (isClosed) return;
    final symbols = List<String>.unmodifiable(requested);
    final read = _reads.start();
    final shared = _of(symbols, [known]);
    final missing = [
      for (final symbol in symbols)
        if (!shared.containsKey(symbol)) symbol,
    ];
    final previous = _of(symbols, [shared, state.indexQuotes]);
    emit(
      MarketIndicesState(
        macroStripSymbols: symbols,
        indexQuotes: previous,
        indicesLoading: missing.isNotEmpty,
      ),
    );
    if (missing.isEmpty) return;
    final result = await _quotes.fetchQuotes(missing, read: read);
    if (isClosed || read.cancelled || emit.isDone) return;
    final batch = result.dataOrNull;
    // A carteira pode ter trazido cotações durante a espera.
    final current = state.indexQuotes;
    emit(
      MarketIndicesState(
        macroStripSymbols: symbols,
        indexQuotes: batch == null
            ? current
            : _of(symbols, [
                batch.quotes,
                {
                  for (final MapEntry(:key, :value) in current.entries)
                    if (!missing.contains(key)) key: value,
                },
              ]),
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
