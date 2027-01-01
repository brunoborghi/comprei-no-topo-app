import 'package:comprei_no_topo_app/core/navigation/cnt_insight_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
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
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/risk_cerrado_surfaces.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'risk_cerrado_page_layout.dart';
part 'risk_cerrado_page_exposure.dart';
part 'risk_cerrado_page_stress.dart';
part 'risk_cerrado_page_holdings.dart';
part 'risk_cerrado_page_notes.dart';

enum _StressScenario {
  mild('Queda de 10%', -0.10),
  moderate('Queda de 20%', -0.20),
  severe('Crise de 30%', -0.30),
  selicShock('Selic +2 p.p.', 0);

  const _StressScenario(this.label, this.equityShock);
  final String label;
  final double equityShock;
}

class RiskKpiStrip extends StatelessWidget {
  const RiskKpiStrip({super.key, this.summary, this.estimate});

  final ManagementVolatility? estimate;
  final RiskMetricsSummary? summary;

  Widget _metric({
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

  String? _number(double? value, {bool percent = false}) => summary == null
      ? null
      : value == null
      ? CntFormat.missing
      : percent
      ? CntFormat.percent(value, decimals: 1)
      : CntFormat.decimal(value, decimals: 2);

  /// Os que mudam de ordem, por id. A concentração é fixa.
  Map<String, Widget> _metrics() {
    final summary = this.summary;
    final fallback = summary?.weightedVolatilityPct == null ? estimate : null;
    return {
      RiskKpi.volatility: _metric(
        term: CntTerm.oscilacao,
        value: _number(
          summary?.weightedVolatilityPct ?? fallback?.pct,
          percent: true,
        ),
        caption: summary == null
            ? ''
            : fallback != null
            ? 'Estimado · ${fallback.months} meses analisados'
            : summary.caption('volatility'),
      ),
      RiskKpi.beta: _metric(
        term: CntTerm.reacaoBolsa,
        value: _number(summary?.weightedBeta),
        reading: PortfolioRiskMetrics.betaReading(summary?.weightedBeta),
        caption: summary?.caption('beta') ?? '',
      ),
      RiskKpi.sharpe: _metric(
        term: CntTerm.retornoPeloRisco,
        value: _number(summary?.estimatedSharpe),
        reading: PortfolioRiskMetrics.sharpeReading(summary?.estimatedSharpe),
        caption: summary?.caption('sharpe') ?? '',
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    final metrics = _metrics();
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
    final top = _metric(
      term: CntTerm.pesoTresMaiores,
      value: _number(summary?.top3ConcentrationPct, percent: true),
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
    // A ordem da pessoa vale dentro de cada assunto.
    final layout = context.arranged(riskKpis);
    final groups = [
      for (final group in riskKpiGroups)
        (title: group.title, ids: layout.visible(group.ids)),
    ];
    final cards = [
      for (final group in groups)
        CntSectionCard(
          embedded: true,
          title: group.title,
          child: CntStatStrip(
            minItemWidth: 138,
            maxItemWidth: CntStatStrip.itemMax,
            children: [for (final id in group.ids) metrics[id]!],
          ),
        ),
    ];
    // Uma superfície só: os blocos são curtos ao lado do medidor.
    // Ao lado do medidor, que é alto, eles se empilham e ocupam a altura dele.
    Widget readings({required bool stacked}) => CntSectionCard(
      child: LayoutBuilder(
        builder: (context, box) =>
            !stacked &&
                box.maxWidth >= MediaQuery.textScalerOf(context).scale(660)
            ? CntEqualHeightRow(
                gap: CntSpace.x8,
                flexes: [for (final group in groups) group.ids.length],
                children: cards,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x5,
                children: [
                  for (final (i, card) in cards.indexed) ...[
                    if (i > 0) const CntDivider(),
                    card,
                  ],
                ],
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

/// A faixa de indicadores no modo Organizar. O bloco fica inerte e recortado: a
/// ordem muda aqui, no topo, dentro de cada assunto. Um assunto de um indicador
/// só não tem o que mover.
class _KpiOrder extends StatelessWidget {
  const _KpiOrder(this.strip);
  final RiskKpiStrip strip;

  @override
  Widget build(BuildContext context) {
    final metrics = strip._metrics();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        for (final group in riskKpiGroups)
          if (group.ids.length > 1) ...[
            Text(
              'Ordem dos indicadores · ${group.title}',
              style: context.cntText.labelStrong,
            ),
            CntArrangedStrip(
              key: ValueKey(group.title),
              surface: riskKpis,
              items: {for (final id in group.ids) id: metrics[id]!},
            ),
          ],
      ],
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

  /// `?tab=` do endereço. A busca o usa para mostrar um bloco oculto da aba
  /// Risco a quem abre a tela em outra.
  static String? _addressed(BuildContext context) =>
      GoRouter.maybeOf(context)
          ?.routerDelegate
          .currentConfiguration
          .uri
          .queryParameters['tab'];

  @override
  Widget build(BuildContext context) {
    final session = context.select<PortfolioFeed, (String, bool)>(
      (feed) => (feed.state.ownerId, feed.state.isAuthenticated),
    );
    final asked = openTargets
        ? RiskTab.targets
        : _addressed(context) == RiskTab.risk.query
        ? RiskTab.risk
        : null;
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
          child: _RiskCerradoView(allocation, asked: asked),
        ),
      ),
    );
  }
}

final CntTabOrder<RiskTab> _tabOrder = (
  surface: riskTabs,
  idOf: (tab) => tab.name,
);

class _RiskCerradoView extends StatefulWidget {
  const _RiskCerradoView(this.allocation, {required this.asked});

  final RiskAllocationPanels allocation;

  /// A aba do endereço. Nula, vale a ordem da pessoa.
  final RiskTab? asked;

  @override
  State<_RiskCerradoView> createState() => _RiskCerradoViewState();
}

class _RiskCerradoViewState extends State<_RiskCerradoView> {
  void _updateView(VoidCallback update) {
    if (mounted) setState(update);
  }

  /// Aporte das notas. Nulo com o campo vazio. Vale ao trocar de aba.
  double? _contribution = 5000;

  /// Nula até a primeira montagem: sem aba no endereço, abre a primeira da
  /// ordem da pessoa.
  RiskTab? _chosen;
  RiskTab get _tab => _chosen!;
  bool _goalsOpened = false;
  final _tickerFilter = TextEditingController();
  final _scroll = ScrollController();

  /// As metas mudam de lugar na árvore com a aba. Com a chave, a edição não se
  /// perde.
  final _goals = GlobalKey();

  /// A soma e as ações das metas em edição, presas ao pé da tela.
  final _goalsFooter = ValueNotifier<Widget?>(null);

  void _selectTab(RiskTab tab) => setState(() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _chosen = tab;
    if (tab == RiskTab.targets) _goalsOpened = true;
  });

  /// Drops the tab from the address, so the same link works again.
  void _chooseTab(RiskTab tab) {
    _selectTab(tab);
    if (widget.asked != null && tab != widget.asked) {
      GoRouter.maybeOf(context)?.go(AppDestination.risco.path);
    }
  }

  @override
  void didUpdateWidget(covariant _RiskCerradoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.asked case final tab? when tab != oldWidget.asked) {
      _selectTab(tab);
    }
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
  Widget build(BuildContext context) {
    if (_chosen == null) {
      _chosen =
          widget.asked ??
          firstArrangedTab<RiskTab>(context, _tabOrder, RiskTab.values);
      _goalsOpened = _tab == RiskTab.targets;
    }
    return _content(context);
  }
}
