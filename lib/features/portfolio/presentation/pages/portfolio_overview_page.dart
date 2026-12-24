import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';

import 'package:intl/intl.dart' show DateFormat;

import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_history.dart';

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_quote_pulse.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum _ChartHorizon {
  m6('6M', 6),
  m12('1A', 12),
  m24('2A', 24),
  m60('5A', 60),
  all('Tudo', null);

  const _ChartHorizon(this.label, this.points);
  final String label;
  final int? points;
}

class PortfolioOverviewPage extends StatefulWidget {
  const PortfolioOverviewPage({super.key});

  @override
  State<PortfolioOverviewPage> createState() => _PortfolioOverviewPageState();
}

class _PortfolioOverviewPageState extends State<PortfolioOverviewPage> {
  _ChartHorizon _horizon = _ChartHorizon.all;

  @override
  Widget build(BuildContext context) {
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    return PortfolioQuotePulse(
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          final summary = state.snapshot.assets.isEmpty ? null : state.summary;
          final bloc = context.read<PortfolioBloc>();
          Future<void> refresh() async {
            final owner = bloc.state.ownerId;
            final authenticated = bloc.state.isAuthenticated;
            final complete = bloc.stream.firstWhere(
              (next) =>
                  next.ownerId != owner ||
                  next.isAuthenticated != authenticated ||
                  (!next.readInProgress &&
                      (next.status == PortfolioLoadStatus.ready ||
                          next.status == PortfolioLoadStatus.failure)),
            );
            bloc.add(
              PortfolioSubscriptionRequested(
                ownerId: owner,
                isAuthenticated: authenticated,
              ),
            );
            await complete;
          }

          Widget recovery({required bool stale}) => Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    stale
                        ? 'Dados desatualizados. Exibindo a última carteira confirmada.'
                        : 'Carteira indisponível. Não foi possível confirmar os dados.',
                  ),
                  OutlinedButton(
                    onPressed: refresh,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
          if (summary == null) {
            if (state.readFailed ||
                state.status == PortfolioLoadStatus.failure) {
              return recovery(stale: false);
            }
            if (state.summary != null &&
                state.snapshot.assets.isEmpty &&
                !state.readInProgress &&
                state.status == PortfolioLoadStatus.ready) {
              if (state.snapshot.transactions.isNotEmpty ||
                  state.snapshot.consolidatedHistory.isNotEmpty) {
                return const CntClosedPortfolioState();
              }
              return const CntEmptyPortfolioState.start(
                title: 'Sua carteira ainda está vazia',
              );
            }
          }

          return RefreshIndicator.noSpinner(
            onRefresh: refresh,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final isDesktop = width >= 1040;
                final isTablet = width >= 680;
                final primarySeries = state.snapshot.managementReturns.primary;
                final month = primarySeries?.months.lastOrNull;
                final report = state.snapshot.returnReport;
                final legacy =
                    report?['primaryManagement'] == null &&
                    report?['dailyTwr'] == null &&
                    report?['managementScope'] == null;
                final horizontalPadding = isTablet ? 24.0 : 16.0;

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: isTablet ? 20 : 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.readFailed) recovery(stale: true),
                      // 1. FAIXA EXECUTIVA DE 4 KPIs (sem toolbar duplicada abaixo do header)
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Resumo da carteira',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (summary == null)
                            const SizedBox(
                              width: 148,
                              child: CntAreaSkeleton.custom(
                                label: 'Carregando horário das cotações',
                                child: CntBone(1, 14),
                              ),
                            )
                          else
                            Text(
                              state.lastQuotesUpdatedAt == null
                                  ? 'Cotações sem horário informado'
                                  : 'Cotações · ${DateFormat('dd/MM/yyyy · HH:mm').format(state.lastQuotesUpdatedAt!.toLocal())}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ExecutiveKpiStrip(
                        estimated: state.snapshot.assets.any(
                          (asset) => asset.estimatedValuation,
                        ),
                        partial: state.snapshot.assets.any(
                          (asset) => asset.hasPricingGap,
                        ),
                        incomeComplete:
                            state
                                .snapshot
                                .dividendsSummary
                                ?.incomeBook?['complete'] ==
                            true,
                        summary: summary,
                        assetCount: state.snapshot.assets.length,

                        columns: isDesktop
                            ? 4
                            : width < 360
                            ? 1
                            : 2,
                        qualityLabel: primarySeries == null
                            ? 'Série de referência'
                            : '${primarySeries.label} · ${primarySeries.statusLabel}',
                        totalProfitabilityPct: legacy
                            ? state.snapshot.totalProfitabilityPct
                            : primarySeries?.accumulated.lastOrNull,
                        monthlyReturn: month != null && month.available
                            ? month.returnPct
                            : null,
                        monthLabel: month == null
                            ? null
                            : '${month.month.substring(5)}/${month.month.substring(0, 4)}',
                      ),
                      const SizedBox(height: 16),
                      _buildWealthEvolutionCard(
                        context,
                        summary,
                        consolidatedHistory: state.snapshot.consolidatedHistory,
                        isMasked: isMasked,
                      ),
                      if (!isMasked) ...[
                        const SizedBox(height: 16),
                        MoversAndTopPositionsGrid(
                          summary: summary,
                          isWide: isDesktop,
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildWealthEvolutionCard(
    BuildContext context,
    PortfolioSummaryEntity? summary, {
    required List<MonthlyWealthPointEntity> consolidatedHistory,
    required bool isMasked,
  }) {
    final history = OverviewHistory.select(
      consolidatedHistory,
      const [],
      limit: _horizon.points,
    );
    return CntSectionCard(
      title: 'Evolução Patrimonial',
      subtitle: summary == null || isMasked || history.wealth.length < 2
          ? null
          : history.coverage(performance: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary == null)
            const CntAreaSkeleton.custom(
              label: 'Carregando evolução patrimonial',
              child: CntBone(1, 256),
            )
          else if (isMasked)
            Text('Patrimônio oculto', style: context.cntText.body)
          else ...[
            Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: CntSegmentedTabs<_ChartHorizon>(
                  selected: _horizon,
                  items: [
                    for (final h in _ChartHorizon.values)
                      (id: h, label: h.label),
                  ],
                  onChanged: (h) => setState(() => _horizon = h),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (history.wealth.length < 2)
              Text(
                'O gráfico aparece após dois meses consecutivos de patrimônio.',
                style: context.cntText.body,
              )
            else
              CntWealthEvolutionChart(
                data: history.wealth,
                isMasked: false,
                height: 256,
              ),
          ],
        ],
      ),
    );
  }
}
