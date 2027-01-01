import 'package:comprei_no_topo_app/core/navigation/cnt_insight_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_meter.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_correlation_matrix.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';

import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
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
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/portfolio_exposure_bloc.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/models/risk_drawdown_view.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/models/risk_reading.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/widgets/portfolio_exposure_section.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/widgets/risk_drawdown_card.dart';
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
  mild('Queda de 10%', -0.10),
  moderate('Queda de 20%', -0.20),
  severe('Crise de 30%', -0.30),
  selicShock('Selic +2 p.p.', 0);

  const _StressScenario(this.label, this.equityShock);
  final String label;
  final double equityShock;
}

const _riskTabs = [
  (id: _Tab.risk, label: 'Risco'),
  (id: _Tab.targets, label: 'Metas'),
  (id: _Tab.notes, label: 'Notas por ativo'),
  (id: _Tab.stress, label: 'Simulações'),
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
    Widget metric({
      required CntTerm term,
      required String? value,
      required String caption,
      String? reading,
    }) => CntMetric(
      term: term,
      value: value == null ? null : Text(value),
      helpDetail: reading,
      caption: Text(caption),
    );
    String? number(double? value, {bool percent = false}) => summary == null
        ? null
        : value == null
        ? CntFormat.missing
        : percent
        ? CntFormat.percent(value, decimals: 1)
        : CntFormat.decimal(value, decimals: 2);
    final hhi = summary?.hhi ?? 0;
    final t = context.cntText;
    final meter = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(CntTerm.diversificacao.label, style: t.label)),
            const CntTermHelpButton(CntTerm.diversificacao),
          ],
        ),
        CntMeter(
          hhi <= 0 ? null : hhi,
          label: CntTerm.diversificacao.label,
          loading: summary == null,
          private: false,
          size: 176,
          bands: const [
            (label: 'Diversificada', end: 1500),
            (label: 'Moderada', end: 2500),
            (label: 'Concentrada', end: 10000),
          ],
        ),
        Text(
          hhi <= 0
              ? summary == null
                    ? ''
                    : 'Sem saldo para calcular'
              : 'Índice pelo peso das posições, de 0 a 10.000',
          style: t.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
    final top = metric(
      term: CntTerm.pesoTresMaiores,
      value: number(summary?.top3ConcentrationPct, percent: true),
      caption: 'Três maiores posições',
    );
    // Largura do card em que o medidor e as três maiores ficam lado a lado.
    const beside = 480.0;
    // A resposta da aba: o único destaque.
    final where = CntSectionCard(
      tone: CntCardTone.featured,
      title: 'Concentração',
      child: LayoutBuilder(
        builder: (context, box) =>
            box.maxWidth >= MediaQuery.textScalerOf(context).scale(beside)
            ? Row(
                spacing: CntSpace.x6,
                children: [
                  Expanded(flex: 3, child: meter),
                  Expanded(flex: 2, child: top),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x5,
                children: [meter, const CntDivider(), top],
              ),
      ),
    );
    final swings = CntSectionCard(
      embedded: true,
      title: 'Volatilidade',
      child: CntStatStrip(
        minItemWidth: 138,
        maxItemWidth: CntStatStrip.itemMax,
        children: [
          metric(
            term: CntTerm.oscilacao,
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
    );
    final worth = CntSectionCard(
      embedded: true,
      title: 'Retorno ajustado ao risco',
      child: CntStatStrip(
        minItemWidth: 138,
        maxItemWidth: CntStatStrip.itemMax,
        children: [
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
    );
    // Uma superfície só: os dois blocos são curtos ao lado do medidor.
    // Ao lado do medidor, que é alto, eles se empilham e ocupam a altura dele.
    Widget readings({required bool stacked}) => CntSectionCard(
      child: LayoutBuilder(
        builder: (context, box) =>
            !stacked &&
                box.maxWidth >= MediaQuery.textScalerOf(context).scale(660)
            ? CntEqualHeightRow(
                gap: CntSpace.x8,
                flexes: const [2, 1],
                children: [swings, worth],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x5,
                children: [swings, const CntDivider(), worth],
              ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final scaler = MediaQuery.textScalerOf(context);
        if (box.maxWidth < scaler.scale(1040)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: context.cntDensity.sectionGap,
            children: [where, readings(stacked: false)],
          );
        }
        return CntEqualHeightRow(
          gap: CntSpace.x6,
          flexes: const [1, 2],
          children: [where, readings(stacked: true)],
        );
      },
    );
  }
}

/// Portfolio-owned panels supplied by the app. Risk retains its tabs,
/// focus and privacy controls without taking ownership of target writes.
typedef RiskAllocationPanels = ({
  Widget Function({
    required Key key,
    required PortfolioSummaryEntity summary,
    required Map<AssetClass, double> serverTargets,
    ValueNotifier<Widget?>? footer,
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
    return MultiBlocProvider(
      key: ValueKey(session),
      providers: [
        BlocProvider<RiskCerradoBloc>(
          create: (context) => ScreenFactory.riskCerradoBloc()
            ..add(
              RiskPortfolioChanged.from(context.read<PortfolioFeed>().state),
            ),
        ),
        // Acima das abas: voltar à de risco não lê de novo. Só nasce quando o
        // bloco "Exposição" aparece, e ele pede o caso de uso.
        BlocProvider<PortfolioExposureBloc>(
          create: (_) =>
              PortfolioExposureBloc(ScreenFactory.loadPortfolioExposure()!),
        ),
        // Os achados citam o peso por setor que esta tela já leu.
        if (ScreenFactory.loadPortfolioExposure() != null)
          BlocListener<PortfolioExposureBloc, PortfolioExposureState>(
            listenWhen: (_, now) => !now.loading && now.failure == null,
            listener: (context, now) =>
                CntInsightSignals.reportSectors(context, (
                  ownerId: now.request!.$1,
                  revision: now.request!.$2,
                  sectors: [
                    for (final sector in now.data?.sectors ?? const [])
                      (name: sector.name, weightPct: sector.weightPct),
                  ],
                )),
          ),
      ],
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
        child: BlocListener<RiskCerradoBloc, RiskCerradoState>(
          listenWhen: (before, now) => before.saving && !now.saving,
          listener: (_, now) => now.writeStatus == CerradoWriteStatus.saved
              ? CntHaptics.medium()
              : CntHaptics.heavy(),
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

  /// Aporte das notas. Nulo com o campo vazio. Vale ao trocar de aba.
  double? _contribution = 5000;

  late _Tab _tab = widget.openTargets ? _Tab.targets : _Tab.risk;
  late bool _goalsOpened = widget.openTargets;
  final _tickerFilter = TextEditingController();
  final _scroll = ScrollController();

  /// A frase entra e sai da lista com a aba e muda o índice do conteúdo. Com a
  /// chave, a edição das metas não se perde.
  final _body = GlobalKey();

  /// A soma e as ações das metas em edição, presas ao pé da tela.
  final _goalsFooter = ValueNotifier<Widget?>(null);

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
    _goalsFooter.dispose();
    _tickerFilter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _content(context);
}
