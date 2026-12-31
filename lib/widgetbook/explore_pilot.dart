import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_listings.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_screener.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:material_ui/material_ui.dart';

enum PilotMode {
  loaded('Indicadores'),
  loading('Carregando'),
  empty('Sem resultados'),
  failed('Falha inicial'),
  stale('Falha ao atualizar'),
  refresh('Atualizando'),
  pages('Paginação'),
  filters('Busca e filtros');

  const PilotMode(this.label);
  final String label;
}

/// O buscador da API com dados fictícios: filtra, ordena e divide em páginas
/// como o servidor. Só o catálogo de componentes e os testes o usam.
class SampleScreener implements MarketIntelligenceRepository {
  const SampleScreener(this.rows);
  final List<ScreenerListing> rows;

  ScreenerPage page(ScreenerQuery query) {
    final text = query.search.trim().toLowerCase();
    final market = [
      for (final s in rows)
        if (ExploreCriteria(assetClass: AssetClass.fromContract(s.assetClass))
                .market ==
            query.market)
          s,
    ];
    double? read(ScreenerListing s) => switch (query.sort?.column) {
      ScreenerColumn.price => s.price,
      ScreenerColumn.changePct => s.changePct,
      _ => s.metrics[query.sort?.metric],
    };
    final found = [
      for (final s in market)
        if ('${s.symbol} ${s.name} ${s.sector}'.toLowerCase().contains(text) &&
            (query.sector == null || s.sector == query.sector) &&
            query.ranges.entries.every((range) {
              final value = s.metrics[range.key];
              return value != null &&
                  value >= (range.value.min ?? value) &&
                  value <= (range.value.max ?? value);
            }))
          s,
    ];
    final descending = query.sort?.descending ?? false;
    found.sort((a, b) {
      final x = read(a), y = read(b);
      final code = a.symbol.compareTo(b.symbol);
      if (x == null || y == null) {
        if (x == null && y == null) {
          final byCode = query.sort?.column == ScreenerColumn.symbol;
          return byCode && descending ? -code : code;
        }
        return x == null ? 1 : -1;
      }
      final order = x.compareTo(y);
      return order == 0 ? code : (descending ? -order : order);
    });
    final from = (query.page - 1) * query.limit;
    final items = found.skip(from).take(query.limit).toList();
    return ScreenerPage(
      items: items,
      totalCount: found.length,
      page: query.page,
      hasMore: from + items.length < found.length,
      sectors: {for (final s in market) ?s.sector}.toList()..sort(),
      source: 'brapi',
      fetchedAt: DateTime.utc(2026, 12, 28),
    );
  }

  @override
  Future<Result<Reading<ScreenerPage>>> searchScreener(
    ScreenerQuery query, {
    MarketRead? read,
  }) async => Success(ReadingReady(page(query)));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _sample = [
  for (final (symbol, sector, price, change, metrics) in const [
    ('ALFA3', 'Energia', 32.50, 1.2, (9.2, 1.44, 6.2, 15.4, 42.0)),
    ('BRAV4', 'Tecnologia', 18.40, -.8, (-4.2, 2.37, .0, -3.8, 3.1)),
    ('CORA3', 'Indústria', 45.76, .4, (12.0, .94, 3.5, 9.7, 18.6)),
    ('DELT3', 'Logística', 20.30, .3, null),
    ('ESTR3', 'Energia', 9.65, 2.1, (7.4, 1.13, 3.5, 13.7, 6.9)),
  ])
    ScreenerListing(
      symbol: symbol,
      name: symbol,
      assetClass: 'Ações BR',
      sector: sector,
      price: price,
      changePct: change,
      metrics: {
        if (metrics case (
          final pl,
          final pvp,
          final dy,
          final roe,
          final cap,
        )) ...{
          ScreenerKey.pl: pl,
          ScreenerKey.pvp: pvp,
          ScreenerKey.dividendYieldPct: dy,
          ScreenerKey.roePct: roe,
          ScreenerKey.netMarginPct: roe * .7,
          ScreenerKey.netDebtToEbitda: pvp * .8,
          ScreenerKey.evEbitda: pl * .7,
          ScreenerKey.revenueGrowthPct: roe / 2,
          ScreenerKey.marketCapBn: cap,
        },
      },
    ),
];

final _many = [
  ..._sample,
  for (var i = 1; i <= 42; i++)
    ScreenerListing(
      symbol: 'SIM${100 + i}',
      name: 'Simulação $i',
      assetClass: i % 3 == 0
          ? 'FIIs'
          : i % 3 == 1
          ? 'Fundos Listados'
          : 'Ações BR',
      sector: i % 3 == 0
          ? 'Logística'
          : i % 3 == 1
          ? 'FI-Infra'
          : 'Indústria',
      price: 10 + i / 2,
      changePct: i / 10 - 2,
      metrics: {
        ScreenerKey.pvp: 1 + i / 100,
        ScreenerKey.dividendYieldPct: 6 - i / 10,
        if (i % 3 == 2) ...{
          ScreenerKey.pl: 8 + i / 5,
          ScreenerKey.roePct: 12 - i / 8,
          ScreenerKey.netMarginPct: 9 + i / 6,
          ScreenerKey.netDebtToEbitda: i / 20,
          ScreenerKey.evEbitda: 5 + i / 10,
          ScreenerKey.revenueGrowthPct: i / 3,
          ScreenerKey.marketCapBn: 2 + i / 4,
        } else ...{
          ScreenerKey.lastDividend: .6 + i / 100,
          ScreenerKey.dailyTradedValueMn: 1 + i / 5,
          ScreenerKey.equityBn: .4 + i / 20,
          ScreenerKey.totalInvestors: 9000.0 + i * 800,
        },
      },
    ),
];

class ExplorePilot extends StatefulWidget {
  const ExplorePilot({super.key, required this.mode});
  final PilotMode mode;
  @override
  State<ExplorePilot> createState() => _ExplorePilotState();
}

class _ExplorePilotState extends State<ExplorePilot> {
  static const _byYield = ScreenerSort.metric(ScreenerKey.dividendYieldPct);

  late PilotMode mode = widget.mode;
  late final search = TextEditingController(
    text: mode == PilotMode.empty ? 'XYZ' : '',
  );
  final compared = <String>[];
  String? notice;
  late ExploreCriteria criteria = ExploreCriteria(
    query: search.text,
    chosenSort: _byYield,
  );
  int page = 1, size = 10;

  /// No celular, os lotes já trazidos.
  int lots = 1;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void ask(CatalogRequested event) => setState(() {
    criteria = event.criteria ?? criteria;
    size = event.pageSize ?? size;
    page = event.page ?? (event.append ? page : 1);
    lots = event.append ? lots + 1 : 1;
    if (mode != PilotMode.filters && mode != PilotMode.pages) {
      mode = PilotMode.loaded;
    }
  });

  ExploreList get list {
    final rows = mode == PilotMode.pages || mode == PilotMode.filters
        ? _many
        : _sample;
    final market = criteria.market;
    final all = ExploreList(
      criteria: criteria,
      page: page + lots - 1,
      pageSize: size,
      status: switch (mode) {
        PilotMode.loading || PilotMode.refresh => ExploreStatus.loading,
        PilotMode.failed || PilotMode.stale => ExploreStatus.failed,
        _ => ExploreStatus.ready,
      },
    );
    if (mode == PilotMode.loading || mode == PilotMode.failed) return all;
    if (market == null) {
      // O catálogo não traz indicadores.
      return all.copyWith(
        items: [
          for (final s in rows)
            if (criteria.assetClass == null &&
                '${s.symbol} ${s.name}'.toLowerCase().contains(
                  criteria.query.toLowerCase(),
                ))
              ExploreListings.fromScreener(s),
        ],
      );
    }
    final pages = [
      for (var i = page; i < page + lots; i++)
        SampleScreener(rows)
            .page(criteria.toQuery(market, page: i, limit: size)),
    ];
    return all.copyWith(
      items: [
        for (final page in pages)
          for (final s in page.items) ExploreListings.fromScreener(s),
      ],
      total: pages.last.totalCount,
      sectors: pages.last.sectors,
      hasMore: pages.last.hasMore,
    );
  }

  @override
  Widget build(BuildContext context) {
    void preview(String label, Security asset) => setState(
      () => notice = '$label · ${asset.ticker} · Demonstração local',
    );
    return Scaffold(
      backgroundColor: context.cnt.canvas,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < 680 ? 12 : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Explorar ativos', style: context.cntText.pageTitle),
            const SizedBox(height: 4),
            Text(
              notice ?? 'Mercado  /  Dados fictícios',
              style: context.cntText.label,
            ),
            const SizedBox(height: 16),
            ExploreScreener(
              list: list,
              controller: search,
              filtersOpen: mode == PilotMode.filters,
              onRequest: ask,
              compared: compared,
              onCompare: (s) => setState(() {
                if (!compared.remove(s.ticker)) compared.add(s.ticker);
              }),
              onChart: (s) => preview('Gráfico', s),
              onAlert: (s) => preview('Alerta', s),
              onRecord: (s) => preview('Registro', s),
            ),
          ],
        ),
      ),
    );
  }
}
