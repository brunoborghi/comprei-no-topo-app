import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/cubit/risk_cerrado_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _StressScenario {
  mild('Queda -10%', -0.10),
  moderate('Queda -20%', -0.20),
  severe('Crise -30%', -0.30),
  selicShock('Selic +2 pp', -0.07);

  const _StressScenario(this.label, this.equityShock);
  final String label;
  final double equityShock;
}

/// Risco & Diagrama do Cerrado (`risco`) aligned 1:1 with
/// `openspec/_web_ref/src/views/RiskCerradoView.tsx` (Onda 3):
/// - 5 Quantitative KPIs full-width
/// - Full-width left-aligned Diagrama do Cerrado table with explicit column headers,
///   local draft notes, `Salvar notas`, `Resetar`, `Usar notas do Checklist`, `+ Aportar`
/// - Full-width proportional Correlation Matrix
/// - Interactive Stress Test Simulator
class RiskCerradoPage extends StatelessWidget {
  const RiskCerradoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final riskBody = BlocListener<PortfolioBloc, PortfolioState>(
      listenWhen: (prev, curr) =>
          prev.snapshot.assets != curr.snapshot.assets ||
          prev.ownerId != curr.ownerId,
      listener: (context, pState) {
        context.read<RiskCerradoCubit>().syncPortfolio(
              assets: pState.snapshot.assets,
              ownerId: pState.ownerId,
              isAuthenticated: pState.isAuthenticated,
            );
      },
      child: const _RiskSelicSync(child: _RiskCerradoView()),
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<RiskCerradoCubit>(
          create: (context) {
            final cubit = getIt<RiskCerradoCubit>();
            final pState = context.read<PortfolioBloc>().state;
            cubit.syncPortfolio(
              assets: pState.snapshot.assets,
              ownerId: pState.ownerId,
              isAuthenticated: pState.isAuthenticated,
            );
            return cubit;
          },
        ),
        if (getIt.isRegistered<MarketIntelligenceCubit>())
          BlocProvider<MarketIntelligenceCubit>(
            create: (_) => getIt<MarketIntelligenceCubit>()..loadAll(),
          ),
      ],
      child: riskBody,
    );
  }
}

class _RiskSelicSync extends StatefulWidget {
  const _RiskSelicSync({required this.child});

  final Widget child;

  @override
  State<_RiskSelicSync> createState() => _RiskSelicSyncState();
}

class _RiskSelicSyncState extends State<_RiskSelicSync> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final selic = macroSelicPctOf(context);
    context.read<RiskCerradoCubit>().setSelicRef(selic);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _RiskCerradoView extends StatefulWidget {
  const _RiskCerradoView();

  @override
  State<_RiskCerradoView> createState() => _RiskCerradoViewState();
}

class _RiskCerradoViewState extends State<_RiskCerradoView> {
  final TextEditingController _contributionCtrl =
      TextEditingController(text: '5000');

  Map<String, int>? _draftNotes;
  Map<String, int>? _syncedNotes;
  bool _savedToast = false;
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
    final draft = _draftNotes;
    if (draft == null) return;
    CntHaptics.medium();
    for (final r in rows) {
      final key = r.ticker.toUpperCase();
      final val = draft[key];
      if (val != null) {
        await cubit.updateNote(r.ticker, val);
      }
    }
    if (!mounted) return;
    setState(() => _savedToast = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _savedToast = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final totalBalanceBrl = context.select<PortfolioBloc, double>(
      (b) => b.state.summary?.totalBalanceBrl ?? 0.0,
    );

    return BlocBuilder<RiskCerradoCubit, RiskCerradoState>(
      builder: (context, state) {
        final summary = state.summary;
        if (summary == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: CntListSkeleton(label: 'Carregando risco e metas'),
          );
        }

        _ensureNotesSynced(state.cerradoNotes);
        final cubit = context.read<RiskCerradoCubit>();
        final dirty = _isDirty(summary.cerradoAllocations, state.cerradoNotes);
        final diversificationScore =
            (100 - summary.top3ConcentrationPct * 0.65).round().clamp(35, 96);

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
                  // 1. QUANTITATIVE RISK STRIP (5 KPIs full-width)
                  _buildRiskKpiStrip(
                    context,
                    summary: summary,
                    diversificationScore: diversificationScore,
                    width: width - pad * 2,
                  ),
                  const SizedBox(height: 16),

                  // 2. DIAGRAMA DO CERRADO — FULL-WIDTH ALIGNED-LEFT TABLE
                  CntSectionCard(
                    title: 'Rebalanceamento por Nota — Diagrama do Cerrado',
                    subtitle:
                        'Atribua notas de convicção de 1 a 10 para cada ativo e descubra exatamente onde direcionar o próximo aporte.',
                    action: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            final next = Map<String, int>.from(_draftNotes ?? {});
                            for (final row in summary.cerradoAllocations) {
                              final autoScore = (6 +
                                      (row.currentWeightPct <= 15 ? 2 : 0) +
                                      (row.gapPp < 0 ? 1 : 0))
                                  .clamp(1, 10);
                              next[row.ticker.toUpperCase()] = autoScore;
                            }
                            setState(() => _draftNotes = next);
                          },
                          icon: Icon(
                            LucideIcons.sparkles,
                            size: 14,
                            color: c.accent,
                          ),
                          label: const Text('Usar notas do Checklist'),
                        ),
                        if (dirty) ...[
                          OutlinedButton.icon(
                            onPressed: () => setState(() {
                              _draftNotes = Map<String, int>.from(
                                state.cerradoNotes,
                              );
                            }),
                            icon: const Icon(LucideIcons.rotateCcw, size: 14),
                            label: const Text('Resetar'),
                          ),
                          FilledButton(
                            onPressed: () => _saveAllNotes(
                              cubit,
                              summary.cerradoAllocations,
                            ),
                            child: const Text('Salvar notas'),
                          ),
                        ],
                        if (_savedToast)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.check,
                                  size: 14, color: c.positive),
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
                              Row(
                                mainAxisSize: MainAxisSize.min,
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
                                    child: context.select<PrivacyCubit, bool>(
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
                                      onChanged: (raw) {
                                        final parsed = double.tryParse(
                                              raw.replaceAll(',', '.'),
                                            ) ??
                                            0;
                                        cubit.setContribution(parsed);
                                      },
                                      style: t.tableValue.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                      decoration: const InputDecoration(
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'O algoritmo prioriza exclusivamente ativos abaixo do peso ideal pela nota (sem vender posições).',
                                style: t.micro,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (summary.cerradoAllocations.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              'Adicione ativos à carteira para calcular o Diagrama do Cerrado.',
                              textAlign: TextAlign.center,
                              style: t.label,
                            ),
                          )
                        else if (isDesktopTable) ...[
                          // Explicit Full-Width Column Headers
                          Container(
                            padding: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: c.borderSubtle),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Text('ATIVO', style: _headerStyle(t)),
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
                            itemCount: summary.cerradoAllocations.length,
                            separatorBuilder: (_, _) =>
                                Divider(height: 1, color: c.borderSubtle),
                            itemBuilder: (_, idx) {
                              final row = summary.cerradoAllocations[idx];
                              final key = row.ticker.toUpperCase();
                              final note = _draftNotes?[key] ?? row.score;
                              return _CerradoDesktopRow(
                                item: row,
                                note: note,
                                onNoteChanged: (n) => setState(() {
                                  _draftNotes = {
                                    ...?_draftNotes,
                                    key: n,
                                  };
                                }),
                              );
                            },
                          ),
                        ] else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: summary.cerradoAllocations.length,
                            separatorBuilder: (_, _) =>
                                Divider(height: 16, color: c.borderSubtle),
                            itemBuilder: (_, idx) {
                              final row = summary.cerradoAllocations[idx];
                              final key = row.ticker.toUpperCase();
                              final note = _draftNotes?[key] ?? row.score;
                              return _CerradoMobileCard(
                                item: row,
                                note: note,
                                onNoteChanged: (n) => setState(() {
                                  _draftNotes = {
                                    ...?_draftNotes,
                                    key: n,
                                  };
                                }),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. PROPORTIONAL FULL-WIDTH CORRELATION MATRIX + STRESS TEST
                  if (width >= 1140)
                    CntEqualHeightRow(
                      flexes: const [7, 5],
                      children: [
                        _buildCorrelationMatrixCard(context, summary),
                        _buildStressTestCard(
                          context,
                          summary: summary,
                          totalBalanceBrl: totalBalanceBrl,
                        ),
                      ],
                    )
                  else ...[
                    _buildCorrelationMatrixCard(context, summary),
                    const SizedBox(height: 16),
                    _buildStressTestCard(
                      context,
                      summary: summary,
                      totalBalanceBrl: totalBalanceBrl,
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  TextStyle _headerStyle(CntTextStyles t) => t.micro.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      );

  String summarySelicCaption(BuildContext context) {
    final selic = context.read<RiskCerradoCubit>().state.selicRefPct;
    if (selic == null) return 'Base Selic —';
    return 'Base Selic ${CntFormat.percent(selic, decimals: 2)} a.a.';
  }

  Widget _buildRiskKpiStrip(
    BuildContext context, {
    required RiskMetricsSummary summary,
    required int diversificationScore,
    required double width,
  }) {
    final c = context.cnt;
    final cards = [
      _RiskKpiTile(
        label: 'Índice de Sharpe',
        value: summary.estimatedSharpe == null
            ? '—'
            : CntFormat.decimal(summary.estimatedSharpe!, decimals: 2),
        caption: summarySelicCaption(context),
        valueColor: summary.estimatedSharpe != null &&
                summary.estimatedSharpe! >= 0.8
            ? c.positive
            : c.textPrimary,
      ),
      _RiskKpiTile(
        label: 'Volatilidade Anual',
        value: summary.weightedVolatilityPct == null
            ? '—'
            : CntFormat.percent(summary.weightedVolatilityPct!, decimals: 1),
        caption: summary.weightedVolatilityPct == null
            ? 'Série de preços insuficiente'
            : summary.weightedVolatilityPct! <= 16
                ? 'Risco moderado-equilibrado'
                : 'Volatilidade elevada',
        valueColor: c.textPrimary,
      ),
      _RiskKpiTile(
        label: 'Beta vs IBOV',
        value: summary.weightedBeta == null
            ? '—'
            : CntFormat.decimal(summary.weightedBeta!, decimals: 2),
        caption: summary.weightedBeta == null
            ? 'Série do índice indisponível'
            : summary.weightedBeta! < 0.85
                ? 'Mais defensiva que o índice'
                : 'Sensibilidade próxima ao IBOV',
        valueColor: c.info,
      ),
      _RiskKpiTile(
        label: 'Concentração Top 3',
        value: CntFormat.percent(summary.top3ConcentrationPct, decimals: 1),
        caption: 'Peso das 3 maiores posições',
        valueColor: summary.top3ConcentrationPct > 55 ? c.warning : c.positive,
      ),
      _RiskKpiTile(
        label: 'Diversificação',
        value: '$diversificationScore/100',
        caption: 'Baixa correlação média',
        valueColor: c.positive,
      ),
    ];

    final columns = width >= 1040
        ? 5
        : width >= 520
            ? 2
            : 1;
    const gap = 12.0;
    final cardWidth = (width - gap * (columns - 1)) / columns;

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final card in cards)
          SizedBox(
            width: cardWidth,
            child: card,
          ),
      ],
    );
  }

  String _shortClassLabel(AssetClass cls) {
    return switch (cls) {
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
      title: 'Matriz de Correlação entre Classes',
      subtitle:
          'Correlações baixas ou negativas amortecem quedas em cenários de estresse de mercado.',
      child: classes.isEmpty
          ? Text(
              'Adicione ativos em diferentes classes para visualizar a matriz de correlação.',
              style: t.label,
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final minTableWidth =
                    (isMobile ? 64.0 : 120.0) + (classes.length * 48.0);
                final tableWidth = math.max(constraints.maxWidth, minTableWidth);

                return SingleChildScrollView(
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
                                  final corr = (r < matrix.length &&
                                          col < matrix[r].length)
                                      ? matrix[r][col]
                                      : 0.0;
                                  final Color bg;
                                  final Color fg;
                                  if (corr >= 0.99) {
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
                                  return Container(
                                    height: 36,
                                    margin: const EdgeInsets.all(2.5),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      CntFormat.decimal(corr, decimals: 2),
                                      style: t.micro.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: fg,
                                      ),
                                    ),
                                  );
                                }(),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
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
    final beta = summary.weightedBeta;
    final portfolioShockPct =
        beta == null ? null : _stressScenario.equityShock * beta.clamp(0.15, 1.8) * 100;
    final impactBrl = portfolioShockPct == null
        ? null
        : totalBalanceBrl * (portfolioShockPct / 100);
    final projectedBrl = impactBrl == null
        ? null
        : math.max(0.0, totalBalanceBrl + impactBrl);

    return CntSectionCard(
      title: 'Simulador de Estresse (Stress Test)',
      subtitle: 'Impacto estimado na carteira usando o Beta ponderado atual',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntSegmentedTabs<_StressScenario>(
            selected: _stressScenario,
            onChanged: (s) => setState(() => _stressScenario = s),
            items: [
              for (final s in _StressScenario.values) (id: s, label: s.label),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.48),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderSubtle),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Choque estimado na carteira', style: t.label),
                    Text(
                      portfolioShockPct == null
                          ? '—'
                          : AppFormatters.percent(portfolioShockPct),
                      style: t.tableValue.copyWith(color: c.negative),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: c.borderSubtle),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Impacto financeiro', style: t.label),
                    CntMaskedValue(
                      impactBrl == null ? '—' : AppFormatters.brl(impactBrl),
                      placeholder: 'R\$ •••',
                      style: t.tableValue.copyWith(color: c.negative),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: c.borderSubtle),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Patrimônio pós-choque',
                        style: t.labelSemiBold,
                      ),
                    ),
                    CntMaskedValue(
                      projectedBrl == null
                          ? '—'
                          : AppFormatters.brl(projectedBrl),
                      placeholder: 'R\$ •••••',
                      style: t.kpiValueSm,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RiskKpiTile extends StatelessWidget {
  const _RiskKpiTile({
    required this.label,
    required this.value,
    required this.caption,
    required this.valueColor,
  });

  final String label;
  final String value;
  final String caption;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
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
          Text(
            value,
            style: t.kpiValue.copyWith(fontSize: 22, color: valueColor),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.micro,
          ),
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
      padding: const EdgeInsets.symmetric(vertical: 10),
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
              '${item.currentWeightPct.toStringAsFixed(1)}%',
              textAlign: TextAlign.right,
              style: t.label.copyWith(fontFeatures: CntTheme.tabular),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${item.idealWeightPct.toStringAsFixed(1)}%',
              textAlign: TextAlign.right,
              style: t.tableValue,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${item.gapPp > 0 ? '+' : ''}${item.gapPp.toStringAsFixed(1)} pp',
              textAlign: TextAlign.right,
              style: t.labelSemiBold.copyWith(color: gapColor),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: item.suggestedContributionBrl > 1
                  ? CntMaskedValue(
                      AppFormatters.brl(item.suggestedContributionBrl),
                      placeholder: 'R\$ •••',
                      style: t.tableValue.copyWith(color: c.positive),
                    )
                  : Text('Na meta', style: t.micro),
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
    final hasSuggestion = item.suggestedContributionBrl > 1;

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
                    'Na meta · + Aportar',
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
              width: 34,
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
