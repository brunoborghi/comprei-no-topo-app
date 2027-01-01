import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:mocktail/mocktail.dart';

typedef ScreenerResult = Result<Reading<ScreenerPage>>;

/// O buscador da API, com a resposta de cada teste. Guarda o que foi pedido.
base class ScreenerStub implements MarketIntelligenceRepository {
  ScreenerStub(this.answer);

  FutureOr<ScreenerResult> Function(ScreenerQuery query) answer;
  final asked = <ScreenerQuery>[];
  final reads = <MarketRead?>[];

  @override
  Future<ScreenerResult> searchScreener(
    ScreenerQuery query, {
    MarketRead? read,
  }) async {
    asked.add(query);
    reads.add(read);
    return answer(query);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// O buscador não responde a este comparador: vale o que o perfil trouxer.
void stubScreenerDown(MarketIntelligenceRepository mock) {
  registerFallbackValue(MarketRead());
  registerFallbackValue(const ScreenerQuery(market: ScreenerMarket.acoes));
  when(() => mock.searchScreener(any(), read: any(named: 'read')))
      .thenAnswer((_) async => const Err(NetworkFailure()));
}

ScreenerListing screenerRow(
  String symbol, {
  String assetClass = 'Ações BR',
  String? sector = 'Energia',
  double? price = 10,
  double? changePct = 1.5,
  Map<ScreenerKey, double> metrics = const {},
}) => ScreenerListing(
  symbol: symbol,
  name: 'Empresa $symbol',
  assetClass: assetClass,
  sector: sector,
  price: price,
  changePct: changePct,
  metrics: metrics,
);

/// A página [ScreenerQuery.page] de um mercado com [total] ativos.
ScreenerResult screenerPage(
  ScreenerQuery query, {
  int total = 25,
  List<ScreenerListing>? items,
  List<String> sectors = const ['Energia', 'Bancos'],
}) {
  final from = (query.page - 1) * query.limit;
  final rows =
      items ??
      [
        for (var i = from; i < from + query.limit && i < total; i++)
          screenerRow('${query.market.name.substring(0, 3).toUpperCase()}$i'),
      ];
  return Success(
    ReadingReady(
      ScreenerPage(
        items: rows,
        totalCount: items?.length ?? total,
        page: query.page,
        hasMore: items == null && from + rows.length < total,
        sectors: sectors,
        source: 'brapi',
        fetchedAt: DateTime.utc(2026, 12, 31),
      ),
    ),
  );
}

/// Responde pelo buscador com o catálogo que o teste já simula, uma página de
/// cada vez e sem indicadores.
ScreenerStub screenerOver(MarketQuotesRepository quotes) =>
    ScreenerStub((query) async {
      final result = await quotes.fetchCatalog(
        market: query.market.code,
        search: query.search.isEmpty ? null : query.search,
        limit: query.limit,
        page: query.page,
      );
      final page = result.dataOrNull;
      if (page == null) return Err(result.failureOrNull!);
      return Success(
        ReadingReady(
          ScreenerPage(
            items: [
              // O catálogo simulado ignora o limite: a página sai daqui.
              for (final item
                  in page.items.length > query.limit
                      ? page.items
                            .skip((query.page - 1) * query.limit)
                            .take(query.limit)
                      : page.items)
                screenerRow(
                  item.displayTicker,
                  assetClass: item.assetClass,
                  sector: item.sector.isEmpty ? null : item.sector,
                  price: item.price,
                  changePct: item.changePct,
                ),
            ],
            totalCount: page.totalCount,
            page: query.page,
            hasMore: query.page * query.limit < page.totalCount,
            sectors: page.sectors,
            source: 'brapi',
            fetchedAt: page.fetchedAt,
          ),
        ),
      );
    });
