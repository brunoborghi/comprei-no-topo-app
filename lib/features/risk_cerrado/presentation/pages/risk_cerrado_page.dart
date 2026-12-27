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
      String? reading,
      String? detail,
      bool percentage = false,
      Color? color,
    }) => CntMetric(
      term: term,
      helpDetail: masked ? null : detail,
      valueColor: masked ? c.textSecondary : color,
      value: value == null
          ? null
          : CntMaskedValue(
              value,
              overflow: TextOverflow.visible,
              placeholder: percentage ? '•••%' : '•••',
            ),
      caption: masked
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (reading != null)
                  Text(
                    reading,
                    style: CntMetric.captionStyle(context).copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(caption),
              ],
            ),
    );
    String? number(double? value, {bool percent = false}) => summary == null
        ? null
        : value == null
        ? '—'
        : percent
        ? CntFormat.percent(value, decimals: 1)
        : CntFormat.decimal(value, decimals: 2);
    final hhi = summary?.hhi ?? 0;
    final groups = [
      (
        question: 'Onde está o risco?',
        metrics: [
          metric(
            term: CntTerm.diversificacao,
            value: summary == null
                ? null
                : PortfolioRiskMetrics.diversification(hhi),
            detail: PortfolioRiskMetrics.diversificationDetail(hhi),
            caption: hhi <= 0
                ? 'Sem saldo para calcular'
                : 'Conforme o peso de cada posição',
            color: hhi >= 2500 ? c.warning : null,
          ),
          metric(
            term: CntTerm.pesoTresMaiores,
            percentage: true,
            value: number(summary?.top3ConcentrationPct, percent: true),
            caption: 'Soma das três maiores posições',
          ),
        ],
      ),
      (
        question: 'Quanto oscila?',
        metrics: [
          metric(
            term: CntTerm.oscilacao,
            percentage: true,
            value: number(volatility, percent: true),
            caption: summary == null
                ? ''
                : fallback != null
                ? 'Estimado · ${fallback.months} meses analisados'
                : summary.caption('volatility'),
          ),
          metric(
            term: CntTerm.reacaoBolsa,
            value: number(summary?.weightedBeta),
            reading: PortfolioRiskMetrics.betaReading(summary?.weightedBeta),
            caption: summary?.caption('beta') ?? '',
          ),
        ],
      ),
      (
        question: 'Compensa?',
        metrics: [
          metric(
            term: CntTerm.retornoPeloRisco,
            value: number(summary?.estimatedSharpe),
            reading: PortfolioRiskMetrics.sharpeReading(
              summary?.estimatedSharpe,
            ),
            caption: summary?.caption('sharpe') ?? '',
          ),
        ],
      ),
    ];
    Widget group(int index) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            groups[index].question,
            style: context.cntText.bodySemiBold,
          ),
        ),
        const SizedBox(height: 12),
        CntMetricGrid(minWidth: 138, children: groups[index].metrics),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        if (width >= 900) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 32,
            children: [
              Expanded(flex: 2, child: group(0)),
              Expanded(flex: 2, child: group(1)),
              // Same width as the metrics beside it, so the numbers match.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: group(2),
                ),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 28,
          children: [
            group(0),
            if (width >= 620)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  Expanded(flex: 2, child: group(1)),
                  Expanded(child: group(2)),
                ],
              )
            else ...[
              group(1),
              group(2),
            ],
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
  bool _matrixOpen = false;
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
