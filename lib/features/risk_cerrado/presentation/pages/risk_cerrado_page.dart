import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';

import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/overview_targets.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';

import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:go_router/go_router.dart';

import 'package:comprei_no_topo_app/features/portfolio/domain/services/management_volatility.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'risk_cerrado_page_layout.dart';
part 'risk_cerrado_page_exposure.dart';
part 'risk_cerrado_page_stress.dart';
part 'risk_cerrado_page_holdings.dart';
part 'risk_cerrado_page_notes.dart';

enum _Tab { risk, targets, notes, stress }

enum _StressScenario {
  mild('Queda -10%', -0.10),
  moderate('Queda -20%', -0.20),
  severe('Crise -30%', -0.30),
  selicShock('Selic +2 p.p.', 0);

  const _StressScenario(this.label, this.equityShock);
  final String label;
  final double equityShock;
}

const _riskTabs = [
  (id: _Tab.risk, label: 'Risco', count: null),
  (id: _Tab.targets, label: 'Metas', count: null),
  (id: _Tab.notes, label: 'Notas por ativo', count: null),
  (id: _Tab.stress, label: 'Simulações', count: null),
];

class RiskKpiStrip extends StatelessWidget {
  const RiskKpiStrip({super.key, this.summary, this.estimate});
  final ManagementVolatility? estimate;
  final RiskMetricsSummary? summary;
  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    final fallback = summary?.weightedVolatilityPct == null ? estimate : null;
    final volatility = summary?.weightedVolatilityPct ?? fallback?.pct;
    final c = context.cnt;
    final masked =
        summary != null && context.select<PrivacyCubit, bool>((c) => c.state);
    Widget metric({
      required CntTerm term,
      required String? value,
      required String caption,
      required Color valueColor,
      bool percentage = false,
      bool featured = false,
    }) => CntMetric(
      term: term,
      tone: featured ? CntCardTone.featured : CntCardTone.standard,
      valueColor: masked ? c.textSecondary : valueColor,
      value: value == null
          ? null
          : CntMaskedValue(
              value,
              overflow: TextOverflow.visible,
              placeholder: percentage ? '•••%' : '•••',
            ),
      caption: masked ? null : Text(caption),
    );
    final cards = [
      metric(
        term: CntTerm.retornoPeloRisco,
        value: summary == null
            ? null
            : summary.estimatedSharpe == null
            ? '—'
            : CntFormat.decimal(summary.estimatedSharpe!, decimals: 2),
        caption: summary == null ? '' : summary.caption('sharpe'),
        valueColor:
            summary != null &&
                summary.estimatedSharpe != null &&
                summary.estimatedSharpe! >= 0.8
            ? c.positive
            : c.textPrimary,
      ),
      metric(
        term: CntTerm.oscilacao,
        percentage: true,
        value: summary == null
            ? null
            : volatility == null
            ? '—'
            : CntFormat.percent(volatility, decimals: 1),
        caption: summary == null
            ? ''
            : fallback != null
            ? 'Estimado · ${fallback.months} meses analisados'
            : summary.caption('volatility'),
        valueColor: c.textPrimary,
      ),
      metric(
        term: CntTerm.reacaoBolsa,
        value: summary == null
            ? null
            : summary.weightedBeta == null
            ? '—'
            : CntFormat.decimal(summary.weightedBeta!, decimals: 2),
        caption: summary == null ? '' : summary.caption('beta'),
        valueColor: c.textPrimary,
      ),
      metric(
        term: CntTerm.pesoTresMaiores,
        featured: true,
        percentage: true,
        value: summary == null
            ? null
            : CntFormat.percent(summary.top3ConcentrationPct, decimals: 1),
        caption: 'Soma das três maiores posições',
        valueColor: summary != null && summary.top3ConcentrationPct > 55
            ? c.warning
            : c.positive,
      ),
      metric(
        term: CntTerm.diversificacao,
        value: summary == null
            ? null
            : PortfolioRiskMetrics.diversification(summary.hhi),
        caption: summary == null || summary.hhi <= 0
            ? 'Sem saldo para calcular'
            : 'Índice ${CntFormat.decimal(summary.hhi, decimals: 0)} de 10.000',
        valueColor: summary != null && summary.hhi >= 2500
            ? c.warning
            : c.textPrimary,
      ),
    ];

    final ordered = [
      for (final i in const [3, 4, 0, 1, 2]) cards[i],
    ];
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= MediaQuery.textScalerOf(context).scale(900)) {
          return CntMetricGrid(minWidth: 165, children: ordered);
        }
        return Column(
          spacing: 20,
          children: [
            CntMetricGrid(minWidth: 138, children: ordered.take(2).toList()),
            CntMetricGrid(minWidth: 138, children: ordered.skip(2).toList()),
          ],
        );
      },
    );
  }
}

/// Portfolio-owned panels supplied by the app. Risk retains its tabs,
/// focus and privacy controls without taking ownership of target writes.
typedef RiskAllocationPanels = ({
  Widget Function({
    required PortfolioSummaryEntity summary,
    required Map<AssetClass, double> targets,
    required VoidCallback onOpen,
  })
  gaps,
  Widget Function({
    required Key key,
    required PortfolioSummaryEntity summary,
    required Map<AssetClass, double> serverTargets,
    required bool embedded,
    required bool isDesktop,
    required bool isWideCards,
  })
  goals,
});

class RiskCerradoPage extends StatelessWidget {
  const RiskCerradoPage({
    super.key,
    required this.allocation,
    this.openTargets = false,
  });

  final RiskAllocationPanels allocation;
  final bool openTargets;

  @override
  Widget build(BuildContext context) {
    final session = context.select<PortfolioFeed, (String, bool)>(
      (feed) => (feed.state.ownerId, feed.state.isAuthenticated),
    );
    return BlocProvider<RiskCerradoBloc>(
      key: ValueKey(session),
      create: (context) => ScreenFactory.riskCerradoBloc()
        ..add(RiskPortfolioChanged.from(context.read<PortfolioFeed>().state)),
      child: BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (prev, curr) =>
            (curr.ownerId, curr.isAuthenticated) == session &&
            (prev.snapshot.returnReport != curr.snapshot.returnReport ||
                prev.snapshot.assets != curr.snapshot.assets ||
                prev.status != curr.status ||
                prev.readInProgress != curr.readInProgress ||
                prev.readFailed != curr.readFailed),
        listener: (context, portfolio) => context.read<RiskCerradoBloc>().add(
          RiskPortfolioChanged.from(portfolio),
        ),
        child: ColoredBox(
          color: context.cnt.card,
          child: _RiskCerradoView(allocation, openTargets: openTargets),
        ),
      ),
    );
  }
}

class _RiskCerradoView extends StatefulWidget {
  const _RiskCerradoView(this.allocation, {required this.openTargets});

  final RiskAllocationPanels allocation;
  final bool openTargets;

  @override
  State<_RiskCerradoView> createState() => _RiskCerradoViewState();
}

class _RiskCerradoViewState extends State<_RiskCerradoView> {
  void _updateView(VoidCallback update) {
    if (mounted) setState(update);
  }

  final TextEditingController _contributionCtrl = TextEditingController(
    text: '5.000,00',
  );

  late _Tab _tab = widget.openTargets ? _Tab.targets : _Tab.risk;
  late bool _goalsOpened = widget.openTargets;
  (int, int)? _pair;
  bool? _matrixOpen;
  bool _samplesOpen = false;
  final _tickerFilter = TextEditingController();
  final _scroll = ScrollController();

  void _selectTab(_Tab tab) => setState(() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _tab = tab;
    if (tab == _Tab.targets) _goalsOpened = true;
  });

  /// Drops `tab=metas` from the address, so the same link works again.
  void _chooseTab(_Tab tab) {
    _selectTab(tab);
    if (widget.openTargets && tab != _Tab.targets) {
      GoRouter.maybeOf(context)?.go(AppDestination.risco.path);
    }
  }

  @override
  void didUpdateWidget(covariant _RiskCerradoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.openTargets && !oldWidget.openTargets) _selectTab(_Tab.targets);
  }

  final _stress = ValueNotifier((
    scenario: _StressScenario.moderate,
    duration: 3.0,
  ));

  @override
  void dispose() {
    _stress.dispose();
    _scroll.dispose();
    _tickerFilter.dispose();
    _contributionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _content(context);
}
