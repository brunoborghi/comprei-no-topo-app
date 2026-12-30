import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/app/portfolio_entry.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Meus ativos e Tabela.
const ativosScreens = <ScreenStory>[
  ScreenStory('Meus ativos, tela', [
    ScreenState('Pronto', _ready),
    ScreenState('Valores ocultos', _ready, masked: true),
    ScreenState('Carregando', _loading),
    ScreenState('Vazio', _empty),
    ScreenState('Falha', _failure),
    ScreenState('Uma classe só', _single),
    ScreenState('Posição sem preço', _unpriced),
    ScreenState('Dado antigo', _stale),
    ScreenState('Sem conexão', _offline),
    ScreenState('Dado antigo sem conexão', _staleOffline),
  ]),
  ScreenStory('Tabela de Meus ativos (a partir de 1200)', [
    ScreenState('Pronta', _bench),
    ScreenState('Valores ocultos', _bench, masked: true),
    ScreenState('Carregando', _benchLoading),
    ScreenState('Dado antigo', _benchStale),
    ScreenState('Sem conexão', _benchOffline),
    ScreenState('Dado antigo sem conexão', _benchStaleOffline),
  ]),
];

Widget _ready(BuildContext context) => _Assets(_state());
Widget _loading(BuildContext context) =>
    const _Assets(PortfolioState(status: PortfolioLoadStatus.loading));
Widget _empty(BuildContext context) =>
    const _Assets(PortfolioState(status: PortfolioLoadStatus.ready));
Widget _failure(BuildContext context) =>
    const _Assets(PortfolioState(status: PortfolioLoadStatus.failure));
Widget _single(BuildContext context) =>
    _Assets(_state(only: AssetClass.acoesBr));
Widget _unpriced(BuildContext context) => _Assets(_state(unpriced: true));
Widget _stale(BuildContext context) =>
    _Assets(_state().copyWith(readFailed: true));
Widget _offline(BuildContext context) => _Assets(_state(), offline: true);
Widget _staleOffline(BuildContext context) =>
    _Assets(_state().copyWith(readFailed: true), offline: true);
Widget _bench(BuildContext context) => _Assets(_state(), bench: true);
Widget _benchLoading(BuildContext context) => const _Assets(
  PortfolioState(status: PortfolioLoadStatus.loading),
  bench: true,
);
Widget _benchStale(BuildContext context) =>
    _Assets(_state().copyWith(readFailed: true), bench: true);
Widget _benchOffline(BuildContext context) =>
    _Assets(_state(), bench: true, offline: true);
Widget _benchStaleOffline(BuildContext context) =>
    _Assets(_state().copyWith(readFailed: true), bench: true, offline: true);

/// Código, nome, classe, quantidade, preço, preço médio, variação do dia e
/// rendimento. A posição sem preço só entra no estado dela.
const _positions = [
  ('ITUB4', 'Itaú Unibanco', AssetClass.acoesBr, 900.0, 34.72, 27.4, .84, 6.8),
  ('WEGE3', 'WEG', AssetClass.acoesBr, 620.0, 41.08, 44.9, -1.32, 1.7),
  ('PETR4', 'Petrobras', AssetClass.acoesBr, 700.0, 36.55, 31.2, 2.26, 11.4),
  ('BBAS3', 'Banco do Brasil', AssetClass.acoesBr, 400.0, 27.9, 28.3, 0.0, 9.1),
  ('EGIE3', 'Engie Brasil', AssetClass.acoesBr, 210.0, 0.0, 39.8, null, 7.2),
  (
    'HGLG11',
    'Pátria Logística',
    AssetClass.fiis,
    180.0,
    158.4,
    161.2,
    -.41,
    8.9,
  ),
  (
    'KNRI11',
    'Kinea Renda Imobiliária',
    AssetClass.fiis,
    150.0,
    142.6,
    138.0,
    .37,
    8.4,
  ),
  ('MXRF11', 'Maxi Renda', AssetClass.fiis, 2600.0, 9.84, 10.1, .1, 12.7),
  (
    'IVVB11',
    'iShares S&P 500',
    AssetClass.etfs,
    60.0,
    392.1,
    301.5,
    1.18,
    null,
  ),
  (
    'CDB BANCO 2029',
    'CDB 110% do CDI',
    AssetClass.rendaFixa,
    20000.0,
    1.12,
    1.0,
    null,
    null,
  ),
];

final _at = DateTime.utc(2026, 12, 28, 18, 5);

/// Com [only], a maior posição passa de 25% e vira caminho.
PortfolioState _state({bool unpriced = false, AssetClass? only}) {
  final positions = [
    for (final position in _positions)
      if ((unpriced || position.$5 > 0) &&
          (only == null || position.$3 == only))
        position,
  ];
  final total = positions.fold(0.0, (sum, p) => sum + p.$4 * p.$5);
  final invested = positions.fold(0.0, (sum, p) => sum + p.$4 * p.$6);
  final snapshot = PortfolioSnapshot(
    assets: [
      for (final (code, name, kind, units, price, cost, move, yield)
          in positions)
        PortfolioAssetEntity(
          id: code,
          ownerId: 'catalogo',
          ticker: code,
          name: name,
          assetClass: kind,
          sector: 'Exemplo',
          currency: CurrencyCode.brl,
          quantity: units,
          avgPrice: cost,
          currentPrice: price,
          fxRate: 1,
          balanceBrl: units * price,
          investedBrl: units * cost,
          weightPct: units * price * 100 / total,
          dailyChangePct: move,
          variationPct: price == 0 ? null : (price / cost - 1) * 100,
          profitabilityPct: price == 0 ? null : (price / cost - 1) * 100 + 4.2,
          totalDividendsBrl: yield == null ? null : units * price * yield / 80,
          dy12m: yield,
          yoc12m: yield == null ? null : yield * 1.1,
          displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(kind),
          pricing: price == 0
              ? const {'reason': 'missing_price', 'valueBrl': null}
              : null,
          createdAt: _at,
          updatedAt: _at,
        ),
    ],
    consolidatedHistory: [
      for (final (month, share) in const [
        ('2026-07', .94),
        ('2026-08', 1.06),
        ('2026-09', 1.02),
        ('2026-10', .97),
        ('2026-11', .99),
      ])
        MonthlyWealthPointEntity(
          month: month,
          label: month,
          wealthBrl: total * share,
          investedBrl: invested,
        ),
    ],
  );
  return PortfolioState(
    ownerId: 'catalogo',
    isAuthenticated: true,
    status: PortfolioLoadStatus.ready,
    quotesSettled: true,
    lastQuotesUpdatedAt: _at,
    lastReadAt: _at,
    liveQuotes: {
      for (final (code, _, _, _, price, _, move, _) in positions)
        if (move != null)
          code: LiveQuoteEntity(
            ticker: code,
            price: price,
            changePct: move,
            currency: 'BRL',
            source: 'Exemplo',
            updatedAt: _at,
            sparkline: [
              for (final step in const [.03, .01, .02, .005, 0.0])
                price * (1 - step * (move < 0 ? -1 : 1)),
            ],
          ),
    },
    snapshot: snapshot,
    summary: const PortfolioValuationService().computeSummary(snapshot),
  );
}

/// A página de verdade, com uma leitura que não muda.
class _Assets extends StatefulWidget {
  const _Assets(this.state, {this.bench = false, this.offline = false});
  final PortfolioState state;
  final bool bench, offline;

  @override
  State<_Assets> createState() => _AssetsState();
}

class _AssetsState extends State<_Assets> {
  late var _reading = _Reading(widget.state);

  @override
  void initState() {
    super.initState();
    _setBench();
  }

  @override
  void didUpdateWidget(_Assets old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      _reading.close();
      _reading = _Reading(widget.state);
    }
    if (old.bench != widget.bench) _setBench();
  }

  /// A Tabela é uma preferência do aparelho: aqui, do catálogo.
  void _setBench() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) context.read<BenchCubit?>()?.setEnabled(widget.bench);
  });

  @override
  void dispose() {
    _reading.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<PortfolioFeed>.value(value: PortfolioFeed(_reading)),
      RepositoryProvider<PortfolioRefresh>.value(value: const _NoRefresh()),
    ],
    child: ConnectionScope(
      signal: FixedConnection(offline: widget.offline),
      child: AppPortfolioEntry(
        child: ColoredBox(
          color: context.cnt.canvas,
          child: AssetsPage(key: ObjectKey(_reading)),
        ),
      ),
    ),
  );
}

class _Reading extends Cubit<PortfolioView> {
  _Reading(super.initialState);
}

final class _NoRefresh implements PortfolioRefresh {
  const _NoRefresh();

  @override
  void retry(PortfolioView origin) {}

  @override
  void reloadAfterImport(PortfolioView origin) {}

  @override
  void requestQuotes() {}
}
