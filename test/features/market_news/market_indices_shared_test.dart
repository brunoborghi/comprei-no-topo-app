import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/macro_strip_store.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/macro_strip_preferences.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_macro_strip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Quotes extends Mock implements MarketQuotesRepository {}

final _now = DateTime.utc(2027, 1, 6, 14);

LiveQuoteEntity _quote(String symbol, double price) => LiveQuoteEntity(
  ticker: symbol,
  price: price,
  currency: 'BRL',
  source: 'brapi',
  updatedAt: _now,
);

void main() {
  late _Quotes quotes;
  late List<List<String>> asked;
  var answers = true;

  Future<MarketIndicesBloc> build([
    Map<String, Object> saved = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(saved);
    final bloc = MarketIndicesBloc(
      quotes,
      MacroStripStore(await SharedPreferences.getInstance()),
    );
    addTearDown(bloc.close);
    return bloc;
  }

  setUp(() {
    quotes = _Quotes();
    asked = [];
    answers = true;
    when(() => quotes.fetchQuotes(any(), read: any(named: 'read')))
        .thenAnswer((call) async {
          final symbols = call.positionalArguments.single as List<String>;
          asked.add(symbols);
          return Success(
            MarketQuotesBatchEntity(
              quotes: {
                if (answers)
                  for (final symbol in symbols) symbol: _quote(symbol, 7),
              },
              liveCount: 0,
              requestedCount: symbols.length,
              fetchedAt: _now,
            ),
          );
        });
  });

  final wallet = {
    for (final symbol in ['^BVSP', '^GSPC', 'USDBRL=X', 'IFIX.SA'])
      symbol: _quote(symbol, 5),
  };

  test('com a carteira carregada, a faixa pede só o que falta', () async {
    final bloc = await build();
    bloc.add(MarketIndicesStarted(known: wallet));
    await pumpEventQueue();
    expect(asked, [
      ['BTC-USD'],
    ]);
    expect(bloc.state.indexQuotes['^BVSP']?.price, 5);
    expect(bloc.state.indexQuotes['BTC-USD']?.price, 7);

    bloc.add(const LiveMarketIndicesRequested());
    await pumpEventQueue();
    expect(asked.last, MacroStripPreferences.defaults);
  });

  test('as cotações novas da carteira chegam à faixa sem pedido', () async {
    final bloc = await build();
    bloc.add(MarketIndicesStarted(known: wallet));
    await pumpEventQueue();
    bloc.add(MarketIndicesQuotesShared({'^BVSP': _quote('^BVSP', 9)}));
    await pumpEventQueue();
    expect(asked, hasLength(1));
    expect(bloc.state.indexQuotes['^BVSP']?.price, 9);
    expect(bloc.state.indexQuotes['BTC-USD']?.price, 7);
  });

  test(
    'a faixa padrão vem da configuração, inclusive depois de abrir',
    () async {
      final bloc = await build();
      bloc.add(const MarketIndicesStarted(defaults: ['^IXIC']));
      await pumpEventQueue();
      expect(bloc.state.macroStripSymbols, ['^IXIC']);
      bloc.add(const MarketIndicesDefaultsChanged(['^IXIC', '^DJI']));
      await pumpEventQueue();
      expect(bloc.state.macroStripSymbols, ['^IXIC', '^DJI']);
      expect(asked, [
        ['^IXIC'],
        ['^DJI'],
      ]);
    },
  );

  test('a escolha gravada vale sobre a configuração, mesmo igual ao '
      'padrão do código', () async {
    final bloc = await build({
      'live_market_macro_strip_v1': MacroStripPreferences.defaults.toList(),
    });
    bloc.add(const MarketIndicesStarted(defaults: ['^IXIC']));
    await pumpEventQueue();
    bloc.add(const MarketIndicesDefaultsChanged(['^DJI']));
    await pumpEventQueue();
    expect(bloc.state.macroStripSymbols, MacroStripPreferences.defaults);
  });

  testWidgets('índice sem resposta fica sem dado, sem preço de reserva', (
    tester,
  ) async {
    answers = false;
    final bloc = await build();
    bloc.add(const MarketIndicesStarted(defaults: ['^BVSP']));
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: BlocProvider.value(
            value: bloc,
            child: LiveMarketMacroStrip(
              isMobile: false,
              onSelectSymbol: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('IBOV'), findsOneWidget);
    expect(find.text('Indisponível'), findsOneWidget);
    expect(find.textContaining('131'), findsNothing);
  });
}
