import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/allocation_goals_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_targets.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';

import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:go_router/go_router.dart';

import '../../domain/services/management_volatility.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/cubit/risk_cerrado_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _Tab { risk, targets, notes, stress }

enum _StressScenario {
  mild('Queda -10%', -0.10),
  moderate('Queda -20%', -0.20),
  severe('Crise -30%', -0.30),
  selicShock('Selic +2 pp', 0);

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
      required String label,
      required String? value,
      required String caption,
      required Color valueColor,
      bool percentage = false,
      bool featured = false,
    }) => CntMetric(
      label: label,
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
        label: 'Índice de Sharpe',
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
        label: 'Volatilidade Anual',
        percentage: true,
        value: summary == null
            ? null
            : volatility == null
            ? '—'
            : CntFormat.percent(volatility, decimals: 1),
        caption: summary == null
            ? ''
            : fallback != null
            ? 'Estimado · TWR com RDB · ${fallback.months} meses'
            : summary.caption('volatility'),
        valueColor: c.textPrimary,
      ),
      metric(
        label: 'Beta vs IBOV',
        value: summary == null
            ? null
            : summary.weightedBeta == null
            ? '—'
            : CntFormat.decimal(summary.weightedBeta!, decimals: 2),
        caption: summary == null ? '' : summary.caption('beta'),
        valueColor: c.textPrimary,
      ),
      metric(
        label: 'Concentração Top 3',
        featured: true,
        percentage: true,
        value: summary == null
            ? null
            : CntFormat.percent(summary.top3ConcentrationPct, decimals: 1),
        caption: 'Peso das 3 maiores posições',
        valueColor: summary != null && summary.top3ConcentrationPct > 55
            ? c.warning
            : c.positive,
      ),
      metric(
        label: 'Índice HHI',
        value: summary == null
            ? null
            : summary.hhi > 0
            ? CntFormat.decimal(summary.hhi, decimals: 0)
            : '—',
        caption: 'Maior índice indica maior concentração',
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

class RiskCerradoPage extends StatelessWidget {
  const RiskCerradoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final riskBody = BlocListener<PortfolioBloc, PortfolioState>(
      listenWhen: (prev, curr) =>
          prev.snapshot.returnReport != curr.snapshot.returnReport ||
          prev.snapshot.assets != curr.snapshot.assets ||
          prev.ownerId != curr.ownerId ||
          prev.isAuthenticated != curr.isAuthenticated,
      listener: (context, pState) {
        context.read<RiskCerradoCubit>().syncPortfolio(
          assets: pState.snapshot.assets,
          report: pState.snapshot.returnReport?['risk'] as Map?,
          ownerId: pState.ownerId,
          isAuthenticated: pState.isAuthenticated,
        );
      },
      child: const _RiskCerradoView(),
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<RiskCerradoCubit>(
          create: (context) {
            final cubit = getIt<RiskCerradoCubit>();
            final pState = context.read<PortfolioBloc>().state;
            cubit.syncPortfolio(
              assets: pState.snapshot.assets,
              report: pState.snapshot.returnReport?['risk'] as Map?,
              ownerId: pState.ownerId,
              isAuthenticated: pState.isAuthenticated,
            );
            return cubit;
          },
        ),
      ],
      child: ColoredBox(color: context.cnt.card, child: riskBody),
    );
  }
}

class _RiskCerradoView extends StatefulWidget {
  const _RiskCerradoView();

  @override
  State<_RiskCerradoView> createState() => _RiskCerradoViewState();
}

class _RiskCerradoViewState extends State<_RiskCerradoView> {
  final TextEditingController _contributionCtrl = TextEditingController(
    text: '5.000,00',
  );

  Map<String, int>? _draftNotes;
  Map<String, int>? _syncedNotes;
  bool _savedToast = false, _saving = false, _saveFailed = false;
  _Tab _tab = _Tab.risk;
  bool _goalsOpened = false;
  String? _owner;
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
  double _duration = 3;
  _StressScenario _stressScenario = _StressScenario.moderate;

  @override
  void dispose() {
    _scroll.dispose();
    _tickerFilter.dispose();
    _contributionCtrl.dispose();
    super.dispose();
  }

  void _ensureNotesSynced(Map<String, int> persisted) {
    if (_draftNotes == null || _syncedNotes != persisted) {
      _syncedNotes = persisted;
      _draftNotes = Map<String, int>.from(persisted);
    }
  }

  bool _isDirty(List<CerradoAssetAllocation> rows, Map<String, int> persisted) {
    final draft = _draftNotes;
    if (draft == null) return false;
    for (final r in rows) {
      final key = r.ticker.toUpperCase();
      if ((draft[key] ?? r.score) != (persisted[key] ?? r.score)) return true;
    }
    return false;
  }

  Future<void> _saveAllNotes(
    RiskCerradoCubit cubit,
    List<CerradoAssetAllocation> rows,
  ) async {
    if (_saving) return;
    final owner = _owner;
    setState(() {
      _saving = true;
      _saveFailed = false;
      _savedToast = false;
    });
    final ok = await cubit.saveDraft(Map.of(_draftNotes!));
    if (!mounted || owner != _owner) return;
    setState(() {
      _saving = false;
      _saveFailed = !ok;
      _savedToast = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final portfolio = context.watch<PortfolioBloc>().state;
    final owner = '${portfolio.ownerId}:${portfolio.isAuthenticated}';
    if (_owner != owner) {
      _owner = owner;
      _draftNotes = null;
      _syncedNotes = null;
      _saving = false;
      _savedToast = false;
      _saveFailed = false;
      _contributionCtrl.text = '5.000,00';
      _tickerFilter.clear();
      _matrixOpen = null;
      _samplesOpen = false;
      _pair = null;
      _tab = _Tab.risk;
      _goalsOpened = false;
    }
    final failed =
        portfolio.readFailed || portfolio.status == PortfolioLoadStatus.failure;
    final loading =
        portfolio.readInProgress ||
        portfolio.status == PortfolioLoadStatus.loading ||
        portfolio.status == PortfolioLoadStatus.initial ||
        portfolio.status == PortfolioLoadStatus.refreshing;
    Widget recovery(bool stale) => CntLoadFailure(
      subject: 'a carteira',
      stale: stale,
      onRetry: () => context.read<PortfolioBloc>().add(
        PortfolioSubscriptionRequested(
          ownerId: portfolio.ownerId,
          isAuthenticated: portfolio.isAuthenticated,
        ),
      ),
    );
    return BlocBuilder<RiskCerradoCubit, RiskCerradoState>(
      builder: (context, state) {
        final summary = portfolio.snapshot.assets.isEmpty && (loading || failed)
            ? null
            : state.summary;
        if (summary == null && failed) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: recovery(false),
          );
        }
        final totalBalanceBrl =
            portfolio.summary?.totalBalanceBrl ??
            summary?.cerradoAllocations.fold<double>(
              0,
              (a, b) => a + b.currentBalanceBrl,
            ) ??
            0.0;
        _ensureNotesSynced(state.cerradoNotes);
        final masked = context.select<PrivacyCubit, bool>((c) => c.state);
        final cubit = context.read<RiskCerradoCubit>();
        final original =
            summary?.cerradoAllocations ?? const <CerradoAssetAllocation>[];
        final dirty = summary != null && _isDirty(original, state.cerradoNotes);
        final draftRows = dirty
            ? {for (final row in cubit.preview(_draftNotes!)) row.ticker: row}
            : null;
        final rows = [
          for (final row in original) draftRows?[row.ticker] ?? row,
        ];
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final pad = width >= 680 ? 24.0 : 16.0;
            final available =
                (width - 2 * pad) /
                MediaQuery.textScalerOf(context)
                    .scale(1)
                    .clamp(1, double.infinity);
            final isDesktopTable = available >= 900;
            final divider = Divider(
              height: 40,
              thickness: 1,
              color: c.borderSubtle,
            );
            final comparisons = [
              if (!masked && summary != null && rows.isNotEmpty) ...[
                _exposure(context, rows),
                if (portfolio.summary != null &&
                    portfolio.snapshot.classTargets.isNotEmpty)
                  AllocationGaps(
                    summary: portfolio.summary!,
                    targets: portfolio.snapshot.classTargets,
                    onOpen: () => _selectTab(_Tab.targets),
                  ),
              ],
            ];
            final query = _tickerFilter.text.trim().toLowerCase();
            final filtered = query.isEmpty
                ? rows
                : rows
                      .where(
                        (item) => '${item.ticker} ${item.name}'
                            .toLowerCase()
                            .contains(query),
                      )
                      .toList();

            return SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (GoRouter.maybeOf(context) != null &&
                      context.findAncestorWidgetOfExactType<AppShell>() == null)
                    const CntPortfolioBackLinks(),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 12,
                    spacing: 16,
                    children: [
                      CntUnderlineTabs<_Tab>(
                        wrap: true,
                        expand: false,
                        selected: _tab,
                        onChanged: _selectTab,
                        items: _riskTabs,
                      ),
                      if (summary != null)
                        Wrap(
                          spacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text('Patrimônio', style: t.label),
                            CntMaskedValue(
                              AppFormatters.brl(totalBalanceBrl),
                              placeholder: r'R$ •••',
                              style: t.bodySemiBold,
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (failed)
                    recovery(true)
                  else if (loading && summary != null)
                    const CntRefreshMark(),
                  if (_goalsOpened && portfolio.summary != null)
                    ExcludeFocus(
                      excluding: masked || _tab != _Tab.targets,
                      child: Offstage(
                        offstage: masked || _tab != _Tab.targets,
                        child: AllocationGoalsCard(
                          key: ValueKey(owner),
                          summary: portfolio.summary!,
                          serverTargets: portfolio.snapshot.classTargets,
                          embedded: true,
                          isDesktop: available >= 975,
                          isWideCards: width >= 1180,
                        ),
                      ),
                    ),
                  if (masked)
                    const CntNotice(
                      type: CntNoticeType.info,
                      message: 'Composição, metas, notas e simulações protegidas. Selecione “Mostrar valores” para consultar os detalhes.',
                    ),
                  if (_tab == _Tab.targets &&
                      portfolio.summary == null &&
                      summary != null)
                    const Text(
                      'O resumo da carteira ainda não está disponível.',
                    ),
                  if (_tab == _Tab.risk) ...[
                    if (!masked && summary != null && rows.isEmpty)
                      const Text(
                        'Adicione uma posição para avaliar concentração e risco.',
                      ),

                    RiskKpiStrip(
                      summary: summary,
                      estimate:
                          summary != null &&
                              summary.weightedVolatilityPct == null
                          ? estimateVolatility(portfolio.snapshot.returnReport)
                          : null,
                    ),
                    if (comparisons.isNotEmpty) ...[
                      divider,
                      if (isDesktopTable && comparisons.length == 2)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: comparisons.first),
                            const SizedBox(width: 48),
                            Expanded(child: comparisons.last),
                          ],
                        )
                      else ...[
                        comparisons.first,
                        if (comparisons.length > 1) ...[
                          divider,
                          comparisons.last,
                        ],
                      ],
                    ],
                    // The sections below keep their place while the reading
                    // loads, so the page does not grow when it arrives.
                    if (!masked && summary == null)
                      for (final title in const [
                        'Maiores exposições',
                        'Correlação entre classes',
                      ]) ...[
                        divider,
                        CntSectionCard(
                          embedded: true,
                          title: title,
                          loadingPlaceholder: const Column(
                            spacing: 12,
                            children: [
                              CntBone(1, 20),
                              CntBone(.8, 20),
                              CntBone(.6, 20),
                            ],
                          ),
                          child: const SizedBox.shrink(),
                        ),
                      ],
                    if (!masked && summary != null) ...[
                      divider,
                      _buildCorrelationMatrixCard(context, summary),
                      divider,
                      _observations(summary),
                    ],
                  ] else if (summary == null)
                    CntSectionCard(
                      embedded: true,
                      title: switch (_tab) {
                        _Tab.notes => 'Diagrama do Cerrado',
                        _Tab.stress => 'Simulador de estresse',
                        _ => 'Metas de alocação',
                      },
                      loadingPlaceholder: const CntBone(1, 48),
                      child: const SizedBox.shrink(),
                    )
                  else if (!masked && _tab == _Tab.stress)
                    _buildStressTestCard(
                      context,
                      summary: summary,
                      totalBalanceBrl: totalBalanceBrl,
                    )
                  else if (!masked && _tab == _Tab.notes)
                    AbsorbPointer(
                      absorbing: _saving,
                      child: CntSectionCard(
                        embedded: true,
                        title: 'Diagrama do Cerrado',
                        subtitle: switch (state.notesStatus) {
                          'offline' => 'Notas sem confirmação. Recarregue antes de editar.',
                          'loading' => 'Consultando notas da conta…',
                          'legacy' => 'Notas locais encontradas. Confirme a importação para enviá-las.',
                          'confirmed' => 'Notas de 1 a 10 definem os pesos ideais. As metas por classe são independentes.',
                          _ => 'Notas de 1 a 10 definem pesos proporcionais por ativo. A prévia não altera as metas por classe.',
                        },
                        action: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (state.notesStatus == 'offline')
                              TextButton(
                                onPressed: cubit.refreshNotes,
                                child: const Text('Recarregar notas'),
                              ),
                            if (state.notesStatus == 'legacy')
                              TextButton(
                                onPressed: () =>
                                    cubit.saveDraft(state.cerradoNotes),
                                child: const Text('Importar notas locais'),
                              ),
                            if (rows.any((row) => row.score != 5))
                              TextButton(
                                onPressed: () => setState(() {
                                  _savedToast = false;
                                  _saveFailed = false;
                                  _draftNotes = {
                                    for (final row in rows)
                                      row.ticker.toUpperCase(): 5,
                                  };
                                }),
                                child: const Text('Redefinir notas para 5'),
                              ),
                            if (dirty) ...[
                              CntCancelButton(
                                onPressed: () => setState(() {
                                  _saveFailed = false;
                                  _draftNotes = Map<String, int>.from(
                                    state.cerradoNotes,
                                  );
                                }),
                                label: 'Cancelar edição',
                              ),
                              FilledButton.icon(
                                icon: Icon(
                                  _saving
                                      ? LucideIcons.clock
                                      : LucideIcons.check,
                                ),
                                onPressed:
                                    failed ||
                                        loading ||
                                        _saving ||
                                        state.notesStatus == 'legacy'
                                    ? null
                                    : () => _saveAllNotes(
                                        cubit,
                                        summary.cerradoAllocations,
                                      ),
                                label: Text(
                                  _saving ? 'Salvando…' : 'Salvar notas',
                                ),
                              ),
                            ],
                            if (_saveFailed && dirty)
                              Text(
                                'Falha ao salvar. Revise e tente novamente.',
                                style: t.label.copyWith(color: c.negative),
                              ),
                            if (_savedToast && !dirty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.check,
                                    size: 14,
                                    color: c.positive,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Salvo',
                                    style: t.labelSemiBold.copyWith(
                                      color: c.positive,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: 16,
                              runSpacing: 12,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SizedBox(
                                  width: 230,
                                  child: CntFieldWell(
                                    label: 'Aporte simulado',
                                    prefixText: r'R$',
                                    errorText:
                                        parseContribution(
                                              _contributionCtrl.text,
                                            ) ==
                                            null
                                        ? 'Use 1.000,00 ou 0.'
                                        : null,
                                    child: TextField(
                                      controller: _contributionCtrl,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[0-9.,]'),
                                        ),
                                      ],
                                      onChanged: (raw) {
                                        cubit.setContribution(
                                          parseContribution(raw) ?? 0,
                                        );
                                        setState(() {});
                                      },
                                      style: t.tableValue,
                                      decoration: CntFieldWell.innerDecoration(
                                        context,
                                        hintText: "0,00",
                                      ),
                                    ),
                                  ),
                                ),
                                if (rows.length > 1)
                                  SizedBox(
                                    width: available < 550
                                        ? double.infinity
                                        : 290,
                                    child: TextField(
                                      controller: _tickerFilter,
                                      onChanged: (_) => setState(() {}),
                                      style: t.body,
                                      decoration: cntSearchDecoration(
                                        context,
                                        hintText: 'Buscar ativo ou empresa',
                                        suffixIcon: _tickerFilter.text.isEmpty
                                            ? null
                                            : IconButton(
                                                tooltip: 'Limpar busca',
                                                icon: const Icon(
                                                  LucideIcons.x,
                                                  size: 16,
                                                ),
                                                onPressed: () => setState(
                                                  _tickerFilter.clear,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'O aporte é distribuído entre os ativos abaixo do peso ideal, sem simular vendas. A busca só filtra a lista.',
                              style: t.label,
                            ),
                            const SizedBox(height: 16),
                            if (summary.cerradoAllocations.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                ),
                                child: Text(
                                  'Adicione ativos à carteira para calcular o Diagrama do Cerrado.',
                                  textAlign: TextAlign.center,
                                  style: t.label,
                                ),
                              )
                            else if (filtered.isEmpty)
                              const Text('Nenhum ativo encontrado.')
                            else if (isDesktopTable) ...[
                              CntTableHeader(
                                inset: 12,
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        'ATIVO',
                                        style: CntTableHeader.style(context),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        'NOTA (1–10)',
                                        style: CntTableHeader.style(context),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'PESO ATUAL',
                                        textAlign: TextAlign.right,
                                        style: CntTableHeader.style(context),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'PESO IDEAL',
                                        textAlign: TextAlign.right,
                                        style: CntTableHeader.style(context),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'DESVIO',
                                        textAlign: TextAlign.right,
                                        style: CntTableHeader.style(context),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'APORTE SUGERIDO',
                                        textAlign: TextAlign.right,
                                        style: CntTableHeader.style(context),
                                      ),
                                    ),
                                    const SizedBox(width: 56),
                                  ],
                                ),
                              ),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    Divider(height: 1, color: c.borderSubtle),
                                itemBuilder: (_, idx) {
                                  final row = filtered[idx];
                                  final key = row.ticker.toUpperCase();
                                  final note = _draftNotes?[key] ?? row.score;
                                  return _CerradoDesktopRow(
                                    item: row,
                                    note: note,
                                    onNoteChanged: (n) => setState(() {
                                      _savedToast = false;
                                      _saveFailed = false;
                                      _draftNotes = {...?_draftNotes, key: n};
                                    }),
                                  );
                                },
                              ),
                            ] else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    Divider(height: 16, color: c.borderSubtle),
                                itemBuilder: (_, idx) {
                                  final row = filtered[idx];
                                  final key = row.ticker.toUpperCase();
                                  final note = _draftNotes?[key] ?? row.score;
                                  return _CerradoMobileCard(
                                    item: row,
                                    note: note,
                                    onNoteChanged: (n) => setState(() {
                                      _savedToast = false;
                                      _saveFailed = false;
                                      _draftNotes = {...?_draftNotes, key: n};
                                    }),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _shortClassLabel(AssetClass cls) {
    return switch (cls) {
      AssetClass.etfs => 'ETFs',
      AssetClass.acoesBr => 'Ações',
      AssetClass.fiis => 'FIIs',
      AssetClass.bdrs => 'BDRs',
      AssetClass.stocksEua => 'EUA',
      AssetClass.cripto => 'Cripto',
      AssetClass.tesouro => 'Tesouro',
      AssetClass.rendaFixa => 'RF',
      AssetClass.previdenciaOutros => 'Prev.',
    };
  }

  Widget _exposure(BuildContext context, List<CerradoAssetAllocation> rows) {
    final largest = [...rows]
      ..sort((a, b) => b.currentBalanceBrl.compareTo(a.currentBalanceBrl));
    final c = context.cnt;
    final t = context.cntText;
    final maxWeight = largest.first.currentWeightPct;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Maiores exposições', style: t.sectionTitle),
          ),
        ),
        Text(
          'Peso na carteira · barras em relação à maior posição',
          style: t.label,
        ),
        const SizedBox(height: 12),
        for (final row in largest.take(5))
          Builder(
            builder: (context) {
              final color =
                  CntColors.assetClassColors[row.assetClass.label] ?? c.primary;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    CntAssetMonogram(
                      ticker: row.ticker,
                      accentColor: color,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(row.ticker, style: t.bodySemiBold),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                AppFormatters.brl(row.currentBalanceBrl),
                                style: t.label,
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Semantics(
                            label: row.assetClass.label,
                            excludeSemantics: true,
                            child: LinearProgressIndicator(
                              value: maxWeight > 0
                                  ? (row.currentWeightPct / maxWeight).clamp(
                                      0,
                                      1,
                                    )
                                  : 0,
                              color: color,
                              backgroundColor: c.elevated,
                              minHeight: 4,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.textScalerOf(context).scale(66),
                      child: Text(
                        CntFormat.percent(row.currentWeightPct, decimals: 1),
                        textAlign: TextAlign.end,
                        style: t.tableValue,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildCorrelationMatrixCard(
    BuildContext context,
    RiskMetricsSummary summary,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    final classes = summary.correlationClasses;
    final matrix = summary.correlationMatrix;
    final isMobile = MediaQuery.sizeOf(context).width < 768;

    final pairs = [
      for (var i = 0; i < classes.length; i++)
        for (var j = i + 1; j < classes.length; j++)
          if (matrix[i][j] != null) (i, j),
    ];
    final open = _matrixOpen ?? pairs.isNotEmpty;
    return _RiskDetails(
      title: 'Correlação entre classes',
      label: 'matriz',
      subtitle: pairs.isEmpty
          ? 'Sem correlações disponíveis entre classes diferentes. São necessários pelo menos 12 meses em comum.'
          : '${pairs.length} ${pairs.length == 1 ? "par disponível" : "pares disponíveis"} · Retornos mensais em reais pelo método Dietz modificado.',
      open: open,
      onToggle: classes.isEmpty
          ? null
          : () => setState(() => _matrixOpen = !open),
      child: !open || classes.isEmpty
          ? const SizedBox.shrink()
          : LayoutBuilder(
              builder: (context, constraints) {
                final minTableWidth =
                    (isMobile ? 64.0 : 120.0) + (classes.length * 70.0);
                final tableWidth = math.max(
                  constraints.maxWidth,
                  minTableWidth,
                );

                final pair =
                    _pair ??
                    pairs.firstOrNull ??
                    (0, classes.length > 1 ? 1 : 0);
                final coefficient = matrix[pair.$1][pair.$2];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${classes[pair.$1].label} × ${classes[pair.$2].label} · ${coefficient == null ? '—' : CntFormat.decimal(coefficient, decimals: 2)}',
                      style: t.bodySemiBold,
                    ),
                    Text(
                      RiskMetricsSummary.sampleCaption(
                        summary.pair(pair.$1, pair.$2),
                      ),
                    ),
                    Text(
                      'Selecione um par para ver a amostra de retornos mensais em reais (Dietz modificado).',
                      style: t.label,
                    ),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: tableWidth,
                        child: Table(
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          columnWidths: {
                            0: FlexColumnWidth(isMobile ? 1.35 : 1.8),
                            for (var i = 0; i < classes.length; i++)
                              i + 1: const FlexColumnWidth(1.0),
                          },
                          children: [
                            TableRow(
                              decoration: CntTableHeader.surface(context),
                              children: [
                                const SizedBox(height: 44),
                                for (final cls in classes)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      _shortClassLabel(cls),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.micro.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            for (var r = 0; r < classes.length; r++)
                              TableRow(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 2,
                                    ),
                                    child: Text(
                                      isMobile
                                          ? _shortClassLabel(classes[r])
                                          : classes[r].label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.labelSemiBold,
                                    ),
                                  ),
                                  for (var col = 0; col < classes.length; col++)
                                    () {
                                      final corr = matrix[r][col];
                                      final Color bg;
                                      final Color fg;
                                      if (corr == null || corr >= 0.99) {
                                        bg = c.elevated;
                                        fg = c.textSecondary;
                                      } else if (corr >= 0.70) {
                                        bg = c.warningSoft;
                                        fg = c.warning;
                                      } else if (corr >= 0.40) {
                                        bg = c.primarySoft;
                                        fg = c.textPrimary;
                                      } else if (corr >= 0.10) {
                                        bg = c.elevated.withValues(alpha: 0.5);
                                        fg = c.textSecondary;
                                      } else {
                                        bg = c.positiveSoft;
                                        fg = c.positive;
                                      }
                                      return CntPressable(
                                        onTap: () =>
                                            setState(() => _pair = (r, col)),
                                        child: Container(
                                          height: 42,
                                          margin: const EdgeInsets.all(2.5),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: bg,
                                            border: pair == (r, col)
                                                ? Border.all(
                                                    color: c.primary,
                                                    width: 2,
                                                  )
                                                : null,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            corr == null
                                                ? '—'
                                                : CntFormat.decimal(
                                                    corr,
                                                    decimals: 2,
                                                  ),
                                            style: t.micro.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: fg,
                                            ),
                                          ),
                                        ),
                                      );
                                    }(),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _observations(RiskMetricsSummary summary) {
    final report = summary.report;
    final rows = (report?['rows'] as List? ?? const []).whereType<Map>();
    String period(dynamic value) {
      final month = RegExp(r'^(\d{4})-(\d{2})$').firstMatch('$value');
      return month == null
          ? value?.toString() ?? '—'
          : '${month[2]}/${month[1]}';
    }

    String metric(dynamic m, {bool percent = false}) {
      final value = m?['value'];
      final text = value is! num
          ? '—'
          : percent
          ? CntFormat.percent(value.toDouble(), decimals: 2)
          : CntFormat.decimal(value.toDouble(), decimals: 2);
      final n = m?['n'] ?? 0;
      return '$text · $n ${n == 1 ? 'mês' : 'meses'}';
    }

    return _RiskDetails(
      title: 'Amostras por classe e ativo',
      label: 'amostras',
      subtitle: report == null
          ? 'Sem série mensal verificada.'
          : '${period(report['from'])} a ${period(report['through'])} · ${rows.length} ${rows.length == 1 ? 'série' : 'séries'}',
      onToggle: report == null
          ? null
          : () => setState(() => _samplesOpen = !_samplesOpen),
      open: _samplesOpen,
      child: !_samplesOpen
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Volatilidade anual em % · Sharpe com CDI · Beta com IBOV. Cada indicador exige pelo menos 12 meses comuns.',
                ),
                for (final row in rows)
                  CntDataRow(
                    onTap: () => showCntRightDrawer<void>(
                      context: context,
                      title: row['key'].toString(),
                      subtitle:
                          'Volatilidade · ${metric(row['volatility'], percent: true)}',
                      body: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final k in ['sharpe', 'beta'])
                            ListTile(
                              title: Text(
                                (k == 'beta' ? 'Beta · ' : 'Sharpe · ') +
                                    metric(row[k]),
                              ),
                              subtitle: Text(
                                RiskMetricsSummary.sampleCaption(row[k]),
                              ),
                            ),
                          if (row['scope'] == 'instrument')
                            for (final p
                                in (report?['pairs'] as List? ?? const [])
                                    .whereType<Map>()
                                    .where(
                                      (p) =>
                                          p['scope'] == 'instrument' &&
                                          p['left'] != p['right'] &&
                                          (p['left'] == row['key'] ||
                                              p['right'] == row['key']),
                                    ))
                              ListTile(
                                title: Text(
                                  'Correlação com ${p['left'] == row['key'] ? p['right'] : p['left']} · ${metric(p['correlation'])}',
                                ),
                                subtitle: Text(
                                  RiskMetricsSummary.sampleCaption(
                                    p['correlation'],
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row['key'].toString(),
                                style: context.cntText.labelSemiBold,
                              ),
                              Text(
                                'Volatilidade · ${metric(row['volatility'], percent: true)}',
                                style: context.cntText.label,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: context.cnt.textSecondary,
                        ),
                      ],
                    ),
                  ),
                if (report?['revision'] != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: SelectableText(
                      'Revisão · ${report!['revision']}',
                      style: context.cntText.micro,
                    ),
                  ),
                if ((report?['omittedInstruments'] ?? 0) > 0)
                  Text(
                    'Limite de 20 ativos. Fora da matriz · ${report!['omittedInstruments']}',
                  ),
              ],
            ),
    );
  }

  Widget _buildStressTestCard(
    BuildContext context, {
    required RiskMetricsSummary summary,
    required double totalBalanceBrl,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    final fixed = _stressScenario == _StressScenario.selicShock;
    final simulation = RiskCerradoService.simulate(
      rows: summary.cerradoAllocations,
      total: totalBalanceBrl,
      equityShock: _stressScenario.equityShock,
      duration: fixed ? _duration : null,
      rates: summary.report?['rates'] as List? ?? const [],
    );
    final fraction = totalBalanceBrl > 0
        ? simulation.projected / totalBalanceBrl
        : 0.0;
    Widget metric(String title, double amount, {Color? color}) => CntMetric(
      label: title,
      valueColor: color ?? c.textPrimary,
      value: CntMaskedValue(AppFormatters.brl(amount), placeholder: r'R$ •••'),
    );
    return CntSectionCard(
      embedded: true,
      title: 'Simulador de estresse',
      subtitle: 'Cenários hipotéticos sobre o saldo atual. As demais classes permanecem constantes.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final scenario in _StressScenario.values)
                CntFilterChip(
                  label: scenario.label,
                  selected: _stressScenario == scenario,
                  onTap: () => setState(() => _stressScenario = scenario),
                ),
            ],
          ),
          const SizedBox(height: 26),
          CntMetricGrid(
            minWidth: 220,
            children: [
              metric('Saldo exposto', simulation.exposed),
              metric(
                'Impacto estimado',
                simulation.impact,
                color: simulation.impact < 0 ? c.negative : null,
              ),
              metric(
                'Patrimônio pós-choque',
                simulation.projected,
                color: c.primary,
              ),
            ],
          ),
          if (totalBalanceBrl > 0) ...[
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Row(
                children: [
                  if (fraction > 0)
                    Expanded(
                      flex: (fraction * 10000).round().clamp(1, 10000),
                      child: ColoredBox(
                        color: c.primary,
                        child: const SizedBox(height: 10),
                      ),
                    ),
                  if (fraction < 1)
                    Expanded(
                      flex: ((1 - fraction) * 10000).round().clamp(1, 10000),
                      child: ColoredBox(
                        color: c.negative,
                        child: const SizedBox(height: 10),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Saldo restante · ${CntFormat.percent(fraction * 100, decimals: 2)}   /   Perda · ${CntFormat.percent((1 - fraction) * 100, decimals: 2)}',
              style: t.label,
            ),
          ],

          const SizedBox(height: 26),
          Text('Como o cenário é calculado', style: t.bodySemiBold),
          const SizedBox(height: 6),
          Text(
            fixed
                ? 'Alta de 2 pontos percentuais nas taxas de Tesouro e renda fixa. O preço varia aproximadamente −2% × duração modificada. A duração assumida só se aplica à parcela sem duração observada.'
                : 'A queda incide igualmente sobre ações brasileiras, ETFs, FIIs, BDRs, ações dos EUA e cripto. Sem ajuste por beta ou câmbio.',
            style: t.label,
          ),
          if (fixed) ...[
            const SizedBox(height: 14),
            Text(
              'Duração assumida · ${CntFormat.decimal(_duration, decimals: 1)} anos',
              style: t.labelSemiBold,
            ),
            CntSlider(
              min: 0,
              max: 10,
              divisions: 20,
              semanticFormatterCallback: (v) =>
                  '${CntFormat.decimal(v, decimals: 1)} anos',
              value: _duration,
              onChanged: (v) => setState(() => _duration = v),
            ),
            const SizedBox(height: 10),
            Text(
              simulation.exposed > 0
                  ? 'Cobertura de duração observada · ${CntFormat.percent(100 * simulation.covered / simulation.exposed, decimals: 1)}'
                  : 'Sem exposição a juros',
            ),
            if (simulation.covered > 0)
              Text(
                'Impacto na parcela coberta · ${AppFormatters.brl(simulation.observedImpact)}',
                style: t.labelSemiBold,
              ),
            for (final r
                in (summary.report?['rates'] as List? ?? const [])
                    .whereType<Map>())
              _RateExposure(rate: r),
          ],
          if (simulation.exposed == 0)
            const Text('Sem posições nas classes afetadas por este cenário.'),
        ],
      ),
    );
  }
}

class _RateExposure extends StatelessWidget {
  const _RateExposure({required this.rate});
  final Map rate;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final indexer = rate['indexer'];
    final curve = YieldCurveType.values
        .where((type) => type.contractValue == indexer)
        .firstOrNull;
    final duration = rate['duration'];
    final details = [
      curve?.label ?? indexer ?? 'Indexador não informado',
      if (rate['maturity'] != null)
        'Vencimento em ${CntFormat.dateBr(rate['maturity'])}'
      else
        'Vencimento não informado',
      if (duration is num)
        'Duração de ${CntFormat.decimal(duration.toDouble(), decimals: 2)} anos'
      else if (duration != null)
        '$duration anos'
      else
        'Sem duração observada',
      if (rate['vertex'] != null) rate['vertex'],
      if (rate['source'] != null) rate['source'],
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            children: [
              Text(rate['key'].toString(), style: t.bodySemiBold),
              if (duration is num && rate['impact200Bp'] != null)
                Text(
                  'Choque de +2 p.p. · ${CntFormat.percent(-2 * duration.toDouble(), decimals: 2)}',
                  style: t.labelSemiBold,
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(details.join(' · '), style: t.label),
        ],
      ),
    );
  }
}

class _RiskDetails extends StatelessWidget {
  const _RiskDetails({
    required this.title,
    required this.subtitle,
    required this.label,
    required this.open,
    required this.onToggle,
    required this.child,
  });
  final String title, subtitle, label;
  final bool open;
  final VoidCallback? onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final description = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: t.sectionTitle),
        const SizedBox(height: 5),
        Text(subtitle, style: t.label),
      ],
    );
    final toggle = TextButton.icon(
      onPressed: onToggle,
      icon: Icon(
        open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
        size: 16,
      ),
      label: Text('${open ? 'Ocultar' : 'Ver'} $label'),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            if (onToggle == null) return description;
            if (box.maxWidth < MediaQuery.textScalerOf(context).scale(620)) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [description, toggle],
              );
            }
            return Row(
              children: [
                Expanded(child: description),
                const SizedBox(width: 16),
                toggle,
              ],
            );
          },
        ),
        if (open) ...[const SizedBox(height: 16), child],
      ],
    );
  }
}

class _CerradoDesktopRow extends StatelessWidget {
  const _CerradoDesktopRow({
    required this.item,
    required this.note,
    required this.onNoteChanged,
  });

  final CerradoAssetAllocation item;
  final int note;
  final ValueChanged<int> onNoteChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final classColor =
        CntColors.assetClassColors[item.assetClass.label] ?? c.primary;
    final gap = item.gapPp.abs() < .05 ? 0.0 : item.gapPp;
    final gapColor = gap > .5
        ? c.warning
        : gap < -.5
        ? c.primary
        : c.textSecondary;

    return CntDataRow(
      inset: 12,
      divider: false,
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CntAssetMonogram(
                  ticker: item.ticker,
                  accentColor: classColor,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.ticker, style: t.bodySemiBold),
                      Text(
                        item.assetClass.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.micro,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Expanded(
                  child: CntSlider(
                    min: 1,
                    max: 10,
                    divisions: 9,
                    semanticFormatterCallback: (v) => 'Nota ${v.round()} de 10',
                    value: note.toDouble().clamp(1, 10),
                    onChanged: (v) => onNoteChanged(v.round()),
                  ),
                ),
                SizedBox(
                  width: 26,
                  child: Text(
                    '$note',
                    textAlign: TextAlign.right,
                    style: t.tableValue,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${CntFormat.decimal(item.currentWeightPct, decimals: 1)}%',
              textAlign: TextAlign.right,
              style: t.label.copyWith(fontFeatures: CntTheme.tabular),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${CntFormat.decimal(item.idealWeightPct, decimals: 1)}%',
              textAlign: TextAlign.right,
              style: t.tableValue,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${gap > 0 ? '+' : ''}${CntFormat.decimal(gap, decimals: 1)} p.p.',
              textAlign: TextAlign.right,
              style: t.labelSemiBold.copyWith(color: gapColor),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: item.suggestedContributionBrl > 0
                  ? CntMaskedValue(
                      AppFormatters.brl(item.suggestedContributionBrl),
                      placeholder: 'R\$ •••',
                      style: t.tableValue.copyWith(color: c.positive),
                    )
                  : Text('Sem aporte', style: t.micro),
            ),
          ),
          const SizedBox(width: 12),
          _ContributeButton(item: item),
        ],
      ),
    );
  }
}

class _ContributeButton extends StatelessWidget {
  const _ContributeButton({required this.item});
  final CerradoAssetAllocation item;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 44,
    child: IconButton(
      tooltip: 'Aportar em ${item.ticker}',
      icon: Icon(LucideIcons.plus, size: 18, color: context.cnt.primary),
      onPressed: () => QuickComposerSheet.show(
        context,
        initialTicker: item.ticker,
        initialAssetClass: item.assetClass,
      ),
    ),
  );
}

class _CerradoMobileCard extends StatelessWidget {
  const _CerradoMobileCard({
    required this.item,
    required this.note,
    required this.onNoteChanged,
  });

  final CerradoAssetAllocation item;
  final int note;
  final ValueChanged<int> onNoteChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final classColor =
        CntColors.assetClassColors[item.assetClass.label] ?? c.primary;
    final hasSuggestion = item.suggestedContributionBrl > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CntAssetMonogram(
              ticker: item.ticker,
              accentColor: classColor,
              size: 32,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.ticker, style: t.bodySemiBold),
                  Text(
                    '${CntFormat.percent(item.currentWeightPct, decimals: 1)} → ${CntFormat.percent(item.idealWeightPct, decimals: 1)}',
                    style: t.micro,
                  ),
                ],
              ),
            ),
            if (hasSuggestion)
              Flexible(
                child: CntMaskedValue(
                  AppFormatters.brl(item.suggestedContributionBrl),
                  placeholder: r'R$ •••',
                  style: t.tableValue.copyWith(color: c.positive),
                ),
              ),
            _ContributeButton(item: item),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text('Nota', style: t.micro),
            const SizedBox(width: 10),
            Expanded(
              child: CntSlider(
                padding: const EdgeInsets.symmetric(vertical: 8),
                min: 1,
                max: 10,
                divisions: 9,
                semanticFormatterCallback: (v) => 'Nota ${v.round()} de 10',
                value: note.toDouble().clamp(1, 10),
                onChanged: (v) => onNoteChanged(v.round()),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 56,
              child: Text(
                '$note/10',
                textAlign: TextAlign.right,
                style: t.tableValue,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
