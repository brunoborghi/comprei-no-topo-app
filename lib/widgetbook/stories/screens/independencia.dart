import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Independência financeira.
const independenciaScreens = <ScreenStory>[
  ScreenStory('Independência financeira', [
    ScreenState('Pronto', _ready),
    ScreenState('Carregando', _loading),
    ScreenState('Atualizando', _refreshing),
    ScreenState('Sem ativos com proventos', _empty),
    ScreenState('Meta além do prazo', _beyond),
    ScreenState('Falha', _failure),
    ScreenState('Dado antigo', _stale),
    ScreenState('Sem conexão', _offline),
    ScreenState('Dado antigo sem conexão', _staleOffline),
    ScreenState('Falha sem conexão', _failureOffline),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

Widget _ready(BuildContext context) => const _FireStory();
Widget _loading(BuildContext context) =>
    const _FireStory(status: PortfolioLoadStatus.loading, empty: true);
Widget _refreshing(BuildContext context) =>
    const _FireStory(status: PortfolioLoadStatus.refreshing);
Widget _empty(BuildContext context) => const _FireStory(empty: true);
Widget _beyond(BuildContext context) => const _FireStory(income: 90000);
Widget _failure(BuildContext context) =>
    const _FireStory(status: PortfolioLoadStatus.failure, empty: true);
Widget _stale(BuildContext context) =>
    const _FireStory(status: PortfolioLoadStatus.failure);
Widget _offline(BuildContext context) => const _FireStory(offline: true);
Widget _staleOffline(BuildContext context) =>
    const _FireStory(status: PortfolioLoadStatus.failure, offline: true);
Widget _failureOffline(BuildContext context) => const _FireStory(
  status: PortfolioLoadStatus.failure,
  empty: true,
  offline: true,
);

class _FireStory extends StatefulWidget {
  const _FireStory({
    this.status = PortfolioLoadStatus.ready,
    this.empty = false,
    this.offline = false,
    this.income = 5000,
  });

  final PortfolioLoadStatus status;

  /// A renda mensal da meta.
  final double income;
  final bool empty, offline;

  @override
  State<_FireStory> createState() => _FireStoryState();
}

class _FireStoryState extends State<_FireStory> {
  late final _wallet = _Wallet(
    PortfolioState(
      status: widget.status,
      lastQuotesUpdatedAt: DateTime(2026, 12, 28, 14, 2),
      lastReadAt: DateTime(2026, 12, 28, 13, 40),
      snapshot: widget.empty
          ? const PortfolioSnapshot()
          : PortfolioSnapshot(
              fire: decodeFireReference(_goal(widget.income)),
              assets: _assets,
            ),
    ),
  );
  late final _feed = PortfolioFeed(_wallet);

  static const _service = FireProjectionService();

  @override
  void dispose() {
    _wallet.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<PortfolioFeed>.value(value: _feed),
      Provider<PortfolioRefresh>.value(value: const _Refresh()),
      Provider<AssetDestinations>.value(
        value: AssetDestinations(
          compose: (
            _, {
            required initialTicker,
            required initialAssetClass,
          }) async {},
          amend: ({required transactionId}) => const SizedBox.shrink(),
          details: ({
            required asset,
            required marketOnly,
            required embedInDrawer,
            required showBackHeader,
            required onAlert,
            required onChart,
          }) => const SizedBox.shrink(),
        ),
      ),
    ],
    child: ConnectionScope(
      signal: FixedConnection(offline: widget.offline),
      child: FireSimulatorPage(simulator: () => FireSimulatorCubit(_service)),
    ),
  );
}

class _Wallet extends Cubit<PortfolioView> {
  _Wallet(super.initialState);
}

class _Refresh implements PortfolioRefresh {
  const _Refresh();

  @override
  void retry(PortfolioView origin) {}
  @override
  void reloadAfterImport(PortfolioView origin) {}
  @override
  void requestQuotes({Object? markets, Object? symbols}) {}
}

Map<String, Object?> _goal(double income) => {
  'goal': {'monthlyIncomeBrl': income, 'swrPct': 5, 'revision': 1},
  'income': {
    'receivedBrl': 9840.5,
    'announcedBrl': 712.3,
    'complete': true,
    'fromExclusive': '2025-12-28',
    'through': '2026-12-28',
    'origins': ['B3'],
    'fxReferences': <Object?>[],
    'estimatedTaxCount': 1,
  },
};

final _assets = [
  for (final (ticker, name, kind, quantity, price, dividendYield) in const [
    ('VALE3', 'Vale', AssetClass.acoesBr, 900.0, 62.0, 9.4),
    ('HGLG11', 'CSHG Logística', AssetClass.fiis, 97.0, 158.0, 8.9),
    ('ITUB4', 'Itaú Unibanco', AssetClass.acoesBr, 2400.0, 38.0, 7.1),
    ('MXRF11', 'Maxi Renda', AssetClass.fiis, 1200.0, 10.0, 12.0),
    ('BBAS3', 'Banco do Brasil', AssetClass.acoesBr, 500.0, 28.0, 8.2),
  ])
    PortfolioAssetEntity(
      id: ticker,
      ownerId: 'catalogo',
      ticker: ticker,
      name: name,
      assetClass: kind,
      sector: 'Exemplo',
      currency: CurrencyCode.brl,
      quantity: quantity,
      avgPrice: price,
      currentPrice: price,
      fxRate: 1,
      balanceBrl: quantity * price,
      investedBrl: quantity * price,
      dy12m: dividendYield,
      createdAt: DateTime.utc(2026, 12, 28),
      updatedAt: DateTime.utc(2026, 12, 28),
    ),
];
