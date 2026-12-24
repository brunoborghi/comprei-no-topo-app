import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/allocation_goals_card.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_targets.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';

import 'dart:math' as math;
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
Widget _riskGrid(double width, List<Widget> cards) {
  final columns = width >= 1040
      ? 5
      : width >= 520
      ? 2
      : 1;
  const gap = 12.0;
  if (columns == 5) {
    return CntEqualHeightRow(
      gap: gap,
      children: [cards[3], cards[4], cards[0], cards[1], cards[2]],
    );
  }
  final cardWidth = (width - gap * (columns - 1)) / columns;

  return Wrap(
    spacing: gap,
    runSpacing: gap,
    children: [
      for (final idx in const [3, 4, 0, 1, 2])
        SizedBox(
          width: columns == 2 && idx == 2 ? width : cardWidth,
          child: cards[idx],
        ),
    ],
  );
}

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
    final cards = [
      _RiskKpiTile(
        label: 'Índice de Sharpe',
        value: summary == null
            ? null
            : summary.estimatedSharpe == null
            ? '—'
            : CntFormat.decimal(summary.estimatedSharpe!, decimals: 2),
        caption: summary == null
            ? ''
            : 'Excesso sobre CDI · ${summary.caption('sharpe')}',
        valueColor:
            summary != null &&
                summary.estimatedSharpe != null &&
                summary.estimatedSharpe! >= 0.8
            ? c.positive
            : c.textPrimary,
      ),
      _RiskKpiTile(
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
            : 'Carteira · ${summary.caption('volatility')}',
        valueColor: c.textPrimary,
      ),
      _RiskKpiTile(
        label: 'Beta vs IBOV',
        value: summary == null
            ? null
            : summary.weightedBeta == null
            ? '—'
            : CntFormat.decimal(summary.weightedBeta!, decimals: 2),
        caption: summary == null
            ? ''
            : summary.report?['benchmarkSource'] == null
            ? 'IBOV sem série · n=0'
            : summary.caption('beta'),
        valueColor: c.info,
      ),
      _RiskKpiTile(
        label: 'Concentração Top 3',
        percentage: true,
        value: summary == null
            ? null
            : CntFormat.percent(summary.top3ConcentrationPct, decimals: 1),
        caption: 'Peso das 3 maiores posições',
        valueColor: summary != null && summary.top3ConcentrationPct > 55
            ? c.warning
            : c.positive,
      ),
      _RiskKpiTile(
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

    return LayoutBuilder(builder: (_, box) => _riskGrid(box.maxWidth, cards));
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
      child: riskBody,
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
    text: '5000',
  );

  Map<String, int>? _draftNotes;
  Map<String, int>? _syncedNotes;
  bool _savedToast = false, _saving = false, _saveFailed = false;
  _Tab _tab = _Tab.risk;
  bool _goalsOpened = false;
  String? _owner;
  (int, int)? _pair;
  double _duration = 3;
  _StressScenario _stressScenario = _StressScenario.moderate;

  @override
  void dispose() {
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
      _contributionCtrl.text = '5000';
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
            final isDesktopTable = width >= 860;
            final pad = width >= 680 ? 24.0 : 16.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const CntPortfolioBackLinks(),
                  const SizedBox(height: 12),
                  CntUnderlineTabs<_Tab>(
                    wrap: width < 680,
                    selected: _tab,
                    onChanged: (tab) => setState(() {
                      _tab = tab;
                      if (tab == _Tab.targets) _goalsOpened = true;
                    }),
                    items: _riskTabs,
                  ),
                  const SizedBox(height: 16),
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
                          isDesktop: width >= 900,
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
                      estimate: summary != null && summary.weightedVolatilityPct == null
                          ? estimateVolatility(portfolio.snapshot.returnReport)
                          : null,
                    ),
                    const SizedBox(height: 16),

                    _exposure(
                      context,
                      rows,
                      summary == null ? null : totalBalanceBrl,
                    ),
                    const SizedBox(height: 16),
                    if (!masked && summary != null)
                      _buildCorrelationMatrixCard(context, summary),
                    const SizedBox(height: 16),
                    if (!masked && summary != null) _observations(summary),
                  ] else if (summary == null)
                    CntSectionCard(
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
                        title: 'Diagrama do Cerrado',
                        subtitle: switch (state.notesStatus) {
                          'offline' => 'Notas sem confirmação. Recarregue antes de editar.',
                          'loading' => 'Consultando notas da conta…',
                          'legacy' => 'Notas locais encontradas. Confirme a importação para enviá-las.',
                          'confirmed' => 'Notas da conta confirmadas. As metas por classe são independentes.',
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
                            if (rows.isNotEmpty)
                              OutlinedButton(
                                onPressed: () => setState(() {
                                  _savedToast = false;
                                  _saveFailed = false;
                                  _draftNotes = {
                                    for (final row in rows)
                                      row.ticker.toUpperCase(): 5,
                                  };
                                }),
                                child: const Text('Igualar notas'),
                              ),
                            if (dirty) ...[
                              OutlinedButton.icon(
                                onPressed: () => setState(() {
                                  _saveFailed = false;
                                  _draftNotes = Map<String, int>.from(
                                    state.cerradoNotes,
                                  );
                                }),
                                icon: const Icon(
                                  LucideIcons.rotateCcw,
                                  size: 14,
                                ),
                                label: const Text('Cancelar edição'),
                              ),
                              FilledButton(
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
                                child: Text(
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: c.elevated.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: c.borderSubtle),
                              ),
                              child: Wrap(
                                spacing: 16,
                                runSpacing: 10,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Wrap(
                                    runSpacing: 8,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'Valor do novo aporte (R\$):',
                                        style: t.label.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      SizedBox(
                                        width: 136,
                                        child:
                                            context.select<PrivacyCubit, bool>(
                                              (c) => c.state,
                                            )
                                            ? const Align(
                                                alignment: Alignment.centerLeft,
                                                child: CntMaskedValue(
                                                  'R\$ 0,00',
                                                  placeholder: 'R\$ •••',
                                                ),
                                              )
                                            : TextField(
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
                                                onChanged: (raw) =>
                                                    cubit.setContribution(
                                                      parseContribution(raw) ??
                                                          0,
                                                    ),
                                                style: t.tableValue.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                                decoration:
                                                    const InputDecoration(
                                                      isDense: true,
                                                    ),
                                              ),
                                      ),
                                    ],
                                  ),
                                  if (parseContribution(
                                        _contributionCtrl.text,
                                      ) ==
                                      null)
                                    Text(
                                      'Use 1.000,00 ou 0.',
                                      style: t.label.copyWith(
                                        color: c.negative,
                                      ),
                                    ),
                                  Text(
                                    'Distribuição proporcional ao valor que falta para cada peso ideal após o aporte. Nenhuma venda é simulada.',
                                    style: t.micro,
                                  ),
                                ],
                              ),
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
                            else if (isDesktopTable) ...[
                              // Explicit Full-Width Column Headers
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(color: c.borderSubtle),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        'ATIVO',
                                        style: _headerStyle(t),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        'NOTA (1–10)',
                                        style: _headerStyle(t),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'PESO ATUAL',
                                        textAlign: TextAlign.right,
                                        style: _headerStyle(t),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'PESO IDEAL',
                                        textAlign: TextAlign.right,
                                        style: _headerStyle(t),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'DESVIO',
                                        textAlign: TextAlign.right,
                                        style: _headerStyle(t),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'APORTE SUGERIDO',
                                        textAlign: TextAlign.right,
                                        style: _headerStyle(t),
                                      ),
                                    ),
                                    const SizedBox(width: 112),
                                  ],
                                ),
                              ),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: rows.length,
                                separatorBuilder: (_, _) =>
                                    Divider(height: 1, color: c.borderSubtle),
                                itemBuilder: (_, idx) {
                                  final row = rows[idx];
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
                                itemCount: rows.length,
                                separatorBuilder: (_, _) =>
                                    Divider(height: 16, color: c.borderSubtle),
                                itemBuilder: (_, idx) {
                                  final row = rows[idx];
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

  TextStyle _headerStyle(CntTextStyles t) =>
      t.micro.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.6);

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

  Widget _exposure(
    BuildContext context,
    List<CerradoAssetAllocation> rows,
    double? total,
  ) {
    final largest = [...rows]
      ..sort((a, b) => b.currentBalanceBrl.compareTo(a.currentBalanceBrl));
    final c = context.cnt;
    return CntSectionCard(
      title: 'Maiores exposições',
      loadingPlaceholder: total == null ? const CntBone(.35, 24) : null,
      subtitle: 'Peso no saldo investido. A maior posição define a escala das barras.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntMaskedValue(
            total == null ? '' : AppFormatters.brl(total),
            placeholder: 'R\$ •••',
            style: context.cntText.kpiValueSm,
          ),
          if (!context.watch<PrivacyCubit>().state)
            for (final row in largest.take(5))
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Row(
                  children: [
                    SizedBox(
                      width: 104,
                      child: Text(
                        row.ticker,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.cntText.labelSemiBold,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 12,
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          color: c.elevated,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: FractionallySizedBox(
                          heightFactor: 1,
                          widthFactor:
                              (row.currentWeightPct /
                                      math.max(
                                        1.0,
                                        largest.first.currentWeightPct,
                                      ))
                                  .clamp(0.0, 1.0),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: c.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 62,
                      child: Text(
                        CntFormat.percent(row.currentWeightPct, decimals: 1),
                        textAlign: TextAlign.end,
                        style: context.cntText.tableValue,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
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

    return CntSectionCard(
      title: 'Correlação entre classes',
      subtitle: 'Retornos mensais verificados em reais · Dietz modificado. Selecione um par para conferir a amostra.',
      child: classes.isEmpty
          ? Text(
              'Adicione ativos em diferentes classes para visualizar a matriz de correlação.',
              style: t.label,
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final minTableWidth =
                    (isMobile ? 64.0 : 120.0) + (classes.length * 70.0);
                final tableWidth = math.max(
                  constraints.maxWidth,
                  minTableWidth,
                );

                final pair = _pair ?? (0, 1);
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
                              children: [
                                const SizedBox(height: 28),
                                for (final cls in classes)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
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
    String metric(dynamic m) =>
        '${m?['value'] is num ? CntFormat.decimal((m['value'] as num).toDouble(), decimals: 2) : '—'} · ${m?['n'] ?? 0} meses';
    return CntSectionCard(
      title: 'Amostras por classe e ativo',
      subtitle: report == null
          ? 'Sem série mensal verificada.'
          : '${report['from']} a ${report['through']} · Revisão ${report['revision']}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Volatilidade anual em % · Sharpe com CDI · Beta com IBOV. Cada indicador exige pelo menos 12 meses comuns.',
          ),
          for (final row
              in (report?['rows'] as List? ?? const []).whereType<Map>())
            Builder(
              builder: (context) => Column(
                children: [
                  const Divider(),
                  TextButton(
                    onPressed: () => showCntRightDrawer<void>(
                      context: context,
                      title: row['key'].toString(),
                      subtitle: 'Volatilidade · ${metric(row['volatility'])}',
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
                                'Volatilidade · ${metric(row['volatility'])}',
                                style: context.cntText.label,
                              ),
                            ],
                          ),
                        ),
                        const Text('Detalhes'),
                      ],
                    ),
                  ),
                ],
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
    Widget line(String title, double amount, {bool loss = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Text(title, style: t.labelSemiBold),
          CntMaskedValue(
            AppFormatters.brl(amount),
            placeholder: 'R\$ •••',
            style: t.tableValue.copyWith(
              color: loss ? c.negative : c.textPrimary,
            ),
          ),
        ],
      ),
    );
    return CntSectionCard(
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
          const SizedBox(height: 16),
          Text(
            fixed
                ? 'Hipótese de alta paralela de 2 pontos percentuais nas taxas de Tesouro e renda fixa. Variação aproximada de preço = −2% × duração modificada. A hipótese manual só incide sobre a parcela sem duração observada.'
                : 'A queda selecionada incide igualmente sobre ações brasileiras, ETFs, FIIs, BDRs, ações dos EUA e cripto. Sem ajuste por beta ou câmbio.',
            style: t.label,
          ),
          if (fixed) ...[
            const SizedBox(height: 14),
            Text(
              'Duração assumida · ${CntFormat.decimal(_duration, decimals: 1)} anos',
              style: t.labelSemiBold,
            ),
            Slider(
              min: 0,
              max: 10,
              divisions: 20,
              value: _duration,
              onChanged: (v) => setState(() => _duration = v),
            ),
          ],
          const SizedBox(height: 10),
          line('Patrimônio atual', totalBalanceBrl),
          line('Saldo exposto', simulation.exposed),
          if (fixed) ...[
            Text(
              simulation.exposed > 0
                  ? 'Cobertura de duração observada · ${CntFormat.percent(100 * simulation.covered / simulation.exposed, decimals: 1)}'
                  : 'Sem exposição a juros',
            ),
            if (simulation.covered > 0)
              line('Impacto na parcela coberta', simulation.observedImpact),
            for (final r
                in (summary.report?['rates'] as List? ?? const [])
                    .whereType<Map>())
              Text(
                [
                  r['key'],
                  r['indexer'] ?? 'Indexador ausente',
                  r['maturity'] ?? 'Vencimento ausente',
                  r['duration'] == null
                      ? 'Sem duração observada'
                      : '${r['duration']} anos',
                  if (r['vertex'] != null) r['vertex'],
                  if (r['source'] != null) r['source'],
                  if (r['duration'] is num && r['impact200Bp'] != null)
                    'Choque de +2 pp · ${CntFormat.percent(-2 * (r['duration'] as num).toDouble(), decimals: 2)}',
                ].join(' · '),
              ),
          ],
          if (simulation.exposed == 0)
            const Text('Sem posições nas classes afetadas por este cenário.'),
          line(
            'Impacto estimado',
            simulation.impact,
            loss: simulation.impact < 0,
          ),
          Divider(color: c.borderSubtle),
          line('Patrimônio pós-choque', simulation.projected),
          if (totalBalanceBrl > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Row(
                children: [
                  Expanded(
                    flex: (fraction * 10000).round().clamp(0, 10000),
                    child: ColoredBox(
                      color: c.primary,
                      child: const SizedBox(height: 16),
                    ),
                  ),
                  if (fraction < 1)
                    Expanded(
                      flex: ((1 - fraction) * 10000).round().clamp(1, 10000),
                      child: ColoredBox(
                        color: c.negative,
                        child: const SizedBox(height: 16),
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
        ],
      ),
    );
  }
}

class _RiskKpiTile extends StatelessWidget {
  const _RiskKpiTile({
    this.percentage = false,
    required this.label,
    required this.value,
    required this.caption,
    required this.valueColor,
  });

  final String label;
  final String? value;
  final String caption;
  final Color valueColor;
  final bool percentage;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final value = this.value;
    final masked = value != null && context.watch<PrivacyCubit>().state;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.micro,
          ),
          const SizedBox(height: 6),
          if (value == null)
            CntAreaSkeleton.custom(label: label, child: const CntBone(.65, 28))
          else
            CntMaskedValue(
              value,
              placeholder: percentage ? '•••%' : '•••',
              style: t.kpiValue.copyWith(
                fontSize: 22,
                color: masked ? c.textSecondary : valueColor,
              ),
            ),
          const SizedBox(height: 4),
          if (value == null)
            const CntBone(.82, 16)
          else if (!masked)
            Text(caption, style: t.micro),
        ],
      ),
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
    final gapColor = item.gapPp < -0.5
        ? c.warning
        : item.gapPp > 0.5
        ? c.info
        : c.positive;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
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
                  child: Slider(
                    min: 1,
                    max: 10,
                    divisions: 9,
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
              '${item.gapPp > 0 ? '+' : ''}${CntFormat.decimal(item.gapPp, decimals: 1)} pp',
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
          SizedBox(
            width: 100,
            child: OutlinedButton.icon(
              onPressed: () => QuickComposerSheet.show(
                context,
                initialTicker: item.ticker,
                initialAssetClass: item.assetClass,
              ),
              icon: const Icon(LucideIcons.plus, size: 13),
              label: const Text('Aportar'),
            ),
          ),
        ],
      ),
    );
  }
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
            if (hasSuggestion) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CntMaskedValue(
                    AppFormatters.brl(item.suggestedContributionBrl),
                    placeholder: 'R\$ •••',
                    style: t.tableValue.copyWith(color: c.positive),
                  ),
                  const SizedBox(height: 2),
                  CntPressable(
                    borderRadius: BorderRadius.circular(8),
                    haptic: CntHapticLevel.light,
                    onTap: () => QuickComposerSheet.show(
                      context,
                      initialTicker: item.ticker,
                      initialAssetClass: item.assetClass,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: c.primarySoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: c.primary.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.plus, size: 12, color: c.primary),
                          const SizedBox(width: 4),
                          Text(
                            'Aportar',
                            style: t.micro.copyWith(
                              fontWeight: FontWeight.w600,
                              color: c.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ] else
              CntPressable(
                borderRadius: BorderRadius.circular(8),
                haptic: CntHapticLevel.selection,
                onTap: () => QuickComposerSheet.show(
                  context,
                  initialTicker: item.ticker,
                  initialAssetClass: item.assetClass,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Text(
                    '+ Aportar',
                    style: t.micro.copyWith(color: c.textSecondary),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text('Nota', style: t.micro),
            const SizedBox(width: 10),
            Expanded(
              child: Slider(
                padding: const EdgeInsets.symmetric(vertical: 8),
                min: 1,
                max: 10,
                divisions: 9,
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
