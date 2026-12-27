import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_filters.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_listings.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_screener.dart';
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

final _sample = [
  for (final row in const [
    ('ALFA3', 'Energia', 32.50, 9.2, 1.44, 6.2, 15.4),
    ('BRAV4', 'Tecnologia', 18.40, -4.2, 2.37, 0.0, -3.8),
    ('CORA3', 'Indústria', 45.76, 12.0, 0.94, 3.5, 9.7),
    ('DELT3', 'Logística', 20.30, 0.0, 0.0, 0.0, 0.0),
    ('ESTR3', 'Energia', 9.65, 7.4, 1.13, 3.5, 13.7),
  ])
    ScreenerSecurityEntity(
      ticker: row.$1,
      name: row.$1,
      assetClass: AssetClass.acoesBr,
      sector: row.$2,
      price: row.$3,
      pl: row.$4,
      pvp: row.$5,
      dyPct: row.$6,
      roePct: row.$7,
      unavailable: row.$1 == 'DELT3'
          ? const {
              ScreenerMetric.pl,
              ScreenerMetric.pvp,
              ScreenerMetric.dy,
              ScreenerMetric.roe,
            }
          : const {},
    ),
];

final _many = [
  ..._sample,
  for (var i = 1; i <= 42; i++)
    ScreenerSecurityEntity(
      ticker: 'SIM${100 + i}',
      name: 'Simulação $i',
      assetClass: i % 3 == 0
          ? AssetClass.fiis
          : i % 3 == 1
          ? AssetClass.stocksEua
          : AssetClass.acoesBr,
      sector: 'Indústria',
      price: 10 + i / 2,
      pl: 8 + i / 5,
      pvp: 1 + i / 100,
      dyPct: 6 - i / 10,
      roePct: 12 - i / 8,
    ),
];

class ExplorePilot extends StatefulWidget {
  const ExplorePilot({super.key, required this.mode});
  final PilotMode mode;
  @override
  State<ExplorePilot> createState() => _ExplorePilotState();
}

class _ExplorePilotState extends State<ExplorePilot> {
  late PilotMode mode = widget.mode;
  late final search = TextEditingController(
    text: mode == PilotMode.empty ? 'XYZ' : '',
  );
  final compared = <String>[];
  String? notice;
  ExploreState criteria = const ExploreState();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void reset() => setState(() {
    search.clear();
    criteria = const ExploreState();
    mode = widget.mode == PilotMode.filters || widget.mode == PilotMode.pages
        ? widget.mode
        : PilotMode.loaded;
  });

  @override
  Widget build(BuildContext context) {
    final query = (mode == PilotMode.empty ? search.text : criteria.query)
        .trim()
        .toLowerCase();
    final items = [
      if (mode != PilotMode.loading && mode != PilotMode.failed)
        for (final s
            in mode == PilotMode.pages || mode == PilotMode.filters
                ? _many
                : _sample)
          if ((criteria.selectedClass == null ||
                  s.assetClass == criteria.selectedClass) &&
              matchesExploreMetrics(
                s,
                minDy: criteria.minDy,
                maxPl: criteria.maxPl,
                maxPvp: criteria.maxPvp,
                minRoe: criteria.minRoe,
              ) &&
              '${s.ticker} ${s.name} ${s.sector}'.toLowerCase().contains(query))
            s,
    ];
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
            Text(
              'Explorar Ativos',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              notice ?? 'Mercado  /  Dados fictícios',
              style: context.cntText.label,
            ),
            const SizedBox(height: 16),
            ExploreScreener(
              query: query,
              items: items,
              loading: mode == PilotMode.loading || mode == PilotMode.refresh,
              failed: mode == PilotMode.failed || mode == PilotMode.stale,
              filterKey: '$query|${criteria.criteriaKey}',
              compared: compared,
              onRetry: reset,
              onClear: query.isNotEmpty || criteria.hasCriteria ? reset : null,
              toolbar: ExploreFilters(
                controller: search,
                applied: mode == PilotMode.empty
                    ? criteria.copyWith(query: 'XYZ')
                    : criteria,
                initiallyOpen: mode == PilotMode.filters,
                onSearch: (q) => setState(() {
                  criteria = criteria.copyWith(query: q);
                  if (mode != PilotMode.filters && mode != PilotMode.pages) {
                    mode = PilotMode.loaded;
                  }
                }),
                onApply: (next) => setState(() {
                  criteria = next;
                  if (mode != PilotMode.filters && mode != PilotMode.pages) {
                    mode = PilotMode.loaded;
                  }
                }),
              ),
              onCompare: (s) => setState(() {
                if (!compared.remove(s.ticker)) compared.add(s.ticker);
              }),
              onChart: (s) => preview('Gráfico', s),
              onAlert: (s) => preview('Alerta', s),
              onRecord: (s) => preview('Lançamento', s),
            ),
          ],
        ),
      ),
    );
  }
}
