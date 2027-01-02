import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/pages/journey_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_habitos_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_renda_fixture.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_topos_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Travessia.
const travessiaScreens = <ScreenStory>[
  ScreenStory('Travessia', [
    ScreenState('Linha', _line),
    ScreenState('Topos', _tops),
    ScreenState('Renda', _income),
    ScreenState('Hábitos', _habits),
    ScreenState('Retrospectiva', _retrospective),
    ScreenState('Linha carregando', _lineLoading),
    ScreenState('Topos carregando', _topsLoading),
    ScreenState('Renda carregando', _incomeLoading),
    ScreenState('Hábitos carregando', _habitsLoading),
    ScreenState('Retrospectiva carregando', _retrospectiveLoading),
    ScreenState('Vazia', _empty),
    ScreenState('Falha', _failure),
    ScreenState('Histórico parcial', _partial),
    ScreenState('Dado antigo', _stale),
    ScreenState('Sem conexão', _offline),
    ScreenState('Dado antigo sem conexão', _staleOffline),
    ScreenState('Valores ocultos', _line, masked: true),
  ]),
];

Widget _line(BuildContext _) => const CatalogJourneyPage(tab: JourneyTab.line);
Widget _tops(BuildContext _) => const CatalogJourneyPage(tab: JourneyTab.tops);
Widget _income(BuildContext _) =>
    const CatalogJourneyPage(tab: JourneyTab.income);
Widget _habits(BuildContext _) =>
    const CatalogJourneyPage(tab: JourneyTab.habits);
Widget _retrospective(BuildContext _) =>
    const CatalogJourneyPage(tab: JourneyTab.retrospective);
Widget _lineLoading(BuildContext _) =>
    const CatalogJourneyState(CatalogJourneyRead.loading, tab: JourneyTab.line);
Widget _topsLoading(BuildContext _) =>
    const CatalogJourneyState(CatalogJourneyRead.loading, tab: JourneyTab.tops);
Widget _incomeLoading(BuildContext _) => const CatalogJourneyState(
  CatalogJourneyRead.loading,
  tab: JourneyTab.income,
);
Widget _habitsLoading(BuildContext _) => const CatalogJourneyState(
  CatalogJourneyRead.loading,
  tab: JourneyTab.habits,
);
Widget _retrospectiveLoading(BuildContext _) => const CatalogJourneyState(
  CatalogJourneyRead.loading,
  tab: JourneyTab.retrospective,
);
Widget _empty(BuildContext _) =>
    const CatalogJourneyState(CatalogJourneyRead.empty);
Widget _failure(BuildContext _) =>
    const CatalogJourneyState(CatalogJourneyRead.failure);
Widget _partial(BuildContext _) =>
    const CatalogJourneyState(CatalogJourneyRead.partial);
Widget _stale(BuildContext _) =>
    const CatalogJourneyState(CatalogJourneyRead.stale);
Widget _staleOffline(BuildContext _) => const ConnectionScope(
  signal: FixedConnection(offline: true),
  child: CatalogJourneyState(CatalogJourneyRead.stale),
);
Widget _offline(BuildContext _) => const ConnectionScope(
  signal: FixedConnection(offline: true),
  child: CatalogJourneyPage(),
);

/// O que a carteira respondeu à página.
enum CatalogJourneyRead { loading, empty, failure, partial, stale }

/// A página de verdade sobre uma carteira parada em [read].
class CatalogJourneyState extends StatefulWidget {
  const CatalogJourneyState(this.read, {super.key, this.tab});

  final CatalogJourneyRead read;
  final JourneyTab? tab;

  @override
  State<CatalogJourneyState> createState() => _CatalogJourneyStateState();
}

class _CatalogJourneyStateState extends State<CatalogJourneyState> {
  late final _wallet = _Wallet(_state(widget.read));
  late var _tab = widget.tab;

  static PortfolioState _state(CatalogJourneyRead read) {
    if (read == CatalogJourneyRead.loading ||
        read == CatalogJourneyRead.failure) {
      final failed = read == CatalogJourneyRead.failure;
      return PortfolioState(
        ownerId: 'catalogo',
        isAuthenticated: true,
        status: failed
            ? PortfolioLoadStatus.failure
            : PortfolioLoadStatus.loading,
        readInProgress: !failed,
      );
    }
    final snapshot = PortfolioSnapshot(
      revision: read == CatalogJourneyRead.partial ? null : 1,
      consolidatedHistory: [
        if (read != CatalogJourneyRead.empty)
          for (final point in journeyLinePrototype.points)
            if (point.date case final date?)
              if ('${date.year}-${'${date.month}'.padLeft(2, '0')}'
                  case final month)
                MonthlyWealthPointEntity(
                  month: month,
                  label: month,
                  wealthBrl: point.wealth!,
                  investedBrl: point.wealth! * .9,
                ),
      ],
    );
    return PortfolioState(
      ownerId: 'catalogo',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      readFailed: read == CatalogJourneyRead.stale,
      lastReadAt: DateTime(2026, 12, 28, 14, 2),
      snapshot: snapshot,
      summary: const PortfolioValuationService().computeSummary(snapshot),
    );
  }

  @override
  void dispose() {
    _wallet.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: PortfolioFeed(_wallet)),
      RepositoryProvider<PortfolioRefresh>.value(value: const _NoRefresh()),
    ],
    child: Scaffold(
      backgroundColor: context.cnt.canvas,
      body: JourneyPage(
        share: (_, _) async => true,
        tab: _tab,
        onTabChanged: (tab) => setState(() => _tab = tab),
        onOpenAsset: (_) {},
        create: () => JourneyBloc(const BuildJourney()),
        now: () => DateTime.utc(2026, 12, 28, 15),
        sources: JourneySources(
          line: (_) => JourneyTabReady(journeyLinePrototype),
          tops: (_) => JourneyTabReady(journeyTopsPrototype),
          income: (_) => JourneyTabReady(journeyIncome),
          habits: (_) => JourneyTabReady(journeyHabitsPrototype()),
          onEditSteps: (_) {},
          onCloseMonth: (_, _) {},
        ),
      ),
    ),
  );
}

class _Wallet extends Cubit<PortfolioView> {
  _Wallet(super.state);
}

class _NoRefresh implements PortfolioRefresh {
  const _NoRefresh();

  @override
  void retry(PortfolioView origin) {}
  @override
  void reloadAfterImport(PortfolioView origin) {}
  @override
  void requestQuotes({Object? markets, Object? symbols}) {}
}
