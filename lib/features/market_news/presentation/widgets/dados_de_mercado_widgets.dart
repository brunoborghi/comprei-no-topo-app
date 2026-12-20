import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

String formatMarketSourceLabel(String source) {
  return switch (source) {
    'dump' => 'Snapshot Local (Dump .jsonl.zip)',
    'dadosdemercado_api' => 'Dados de Mercado API',
    'bcb_public' => 'Dados Abertos Gov.BR (BCB / Tesouro)',
    _ => 'Série de Referência Local',
  };
}

/// 4 taxas ao vivo BCB SGS + Curva de Juros ETTJ (`Pré`, `IPCA+`, `Inflação Implícita`)
/// para a aba Boletim Focus BCB.
class BcbMacroAndEttjSection extends StatelessWidget {
  const BcbMacroAndEttjSection({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;

    return BlocBuilder<MarketIntelligenceCubit, MarketIntelligenceState>(
      builder: (context, state) {
        final macro = state.macro;
        if (state.loading && macro == null) {
          return CntSectionCard(
            title: 'Taxas Oficiais BCB SGS & Curva ETTJ',
            subtitle: 'Carregando séries oficiais do Banco Central...',
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (macro == null) {
          return const SizedBox.shrink();
        }

        final rates = macro.currentRates;
        final rateCards = [
          _MacroRateTile(
            label: 'Meta Selic',
            value: '${rates.selicPct.toStringAsFixed(2).replaceAll('.', ',')}% a.a.',
            accent: c.primary,
          ),
          _MacroRateTile(
            label: 'CDI Anualizado',
            value: '${rates.cdiPct.toStringAsFixed(2).replaceAll('.', ',')}% a.a.',
            accent: c.benchmarkColor('cdi'),
          ),
          _MacroRateTile(
            label: 'IPCA 12 meses',
            value: '${rates.ipca12mPct.toStringAsFixed(2).replaceAll('.', ',')}%',
            accent: c.benchmarkColor('ipca'),
          ),
          _MacroRateTile(
            label: 'Dólar PTAX',
            value: AppFormatters.brl(rates.usdBrl),
            accent: c.benchmarkColor('sp500'),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntSectionCard(
              title: 'Taxas Oficiais BCB SGS',
              subtitle:
                  '${formatMarketSourceLabel(macro.source)}${macro.referenceDate.isNotEmpty ? ' · Ref. ${macro.referenceDate}' : ''}',
              action: OutlinedButton.icon(
                onPressed: state.loading
                    ? null
                    : () => context.read<MarketIntelligenceCubit>().loadAll(),
                icon: const Icon(LucideIcons.refreshCw, size: 14),
                label: const Text('Atualizar'),
              ),
              child: isDesktop
                  ? CntEqualHeightRow(gap: 12, children: rateCards)
                  : Column(
                      children: [
                        CntEqualHeightRow(
                          gap: 10,
                          children: [rateCards[0], rateCards[1]],
                        ),
                        const SizedBox(height: 10),
                        CntEqualHeightRow(
                          gap: 10,
                          children: [rateCards[2], rateCards[3]],
                        ),
                      ],
                    ),
            ),
            if (macro.yieldCurves.isNotEmpty) ...[
              const SizedBox(height: 16),
              CntSectionCard(
                title: 'Curva de Juros ETTJ',
                subtitle: 'Prefixado, Juro Real (IPCA+) e Inflação Implícita por vértice',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      children: [
                        _ChartLegendChip(
                          color: c.primary,
                          label: 'Pré (% a.a.)',
                        ),
                        _ChartLegendChip(
                          color: c.benchmarkColor('cdi'),
                          label: 'IPCA+ (% a.a.)',
                        ),
                        _ChartLegendChip(
                          color: c.benchmarkColor('ipca'),
                          label: 'Inflação Implícita (%)',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    RepaintBoundary(
                      child: SizedBox(
                        height: 230,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10, right: 12),
                          child: LineChart(
                            LineChartData(
                              borderData: FlBorderData(show: false),
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (_) => FlLine(
                                  color: c.borderSubtle,
                                  strokeWidth: 1,
                                  dashArray: const [3, 4],
                                ),
                              ),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 44,
                                    getTitlesWidget: (v, _) => Text(
                                      '${v.toStringAsFixed(1)}%',
                                      style: CntTheme.monoNum(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 1,
                                    reservedSize: 24,
                                    getTitlesWidget: (v, _) {
                                      final idx = v.round();
                                      if (idx < 0 ||
                                          idx >= macro.yieldCurves.length) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          macro.yieldCurves[idx].label,
                                          style: t.micro.copyWith(
                                            color: c.textSecondary,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              lineBarsData: [
                                LineChartBarData(
                                  isCurved: true,
                                  color: c.primary,
                                  barWidth: 2.3,
                                  dotData: const FlDotData(show: false),
                                  spots: [
                                    for (var i = 0;
                                        i < macro.yieldCurves.length;
                                        i++)
                                      FlSpot(
                                        i.toDouble(),
                                        macro.yieldCurves[i].preRatePct,
                                      ),
                                  ],
                                ),
                                LineChartBarData(
                                  isCurved: true,
                                  color: c.benchmarkColor('cdi'),
                                  barWidth: 2.2,
                                  dotData: const FlDotData(show: false),
                                  spots: [
                                    for (var i = 0;
                                        i < macro.yieldCurves.length;
                                        i++)
                                      FlSpot(
                                        i.toDouble(),
                                        macro.yieldCurves[i].ipcaRealRatePct,
                                      ),
                                  ],
                                ),
                                LineChartBarData(
                                  isCurved: true,
                                  color: c.benchmarkColor('ipca'),
                                  barWidth: 1.8,
                                  dashArray: const [5, 4],
                                  dotData: const FlDotData(show: false),
                                  spots: [
                                    for (var i = 0;
                                        i < macro.yieldCurves.length;
                                        i++)
                                      FlSpot(
                                        i.toDouble(),
                                        macro.yieldCurves[i]
                                            .impliedInflationPct,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            duration: Duration.zero,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Sub-aba `Tesouro & Fluxo B3` dentro de Notícias & Focus.
class TreasuryAndInvestorFlowTab extends StatefulWidget {
  const TreasuryAndInvestorFlowTab({super.key});

  @override
  State<TreasuryAndInvestorFlowTab> createState() =>
      _TreasuryAndInvestorFlowTabState();
}

class _TreasuryAndInvestorFlowTabState
    extends State<TreasuryAndInvestorFlowTab> {
  static const _categories = [
    'Todos',
    'Selic',
    'IPCA+',
    'Prefixado',
    'Renda+',
    'Educa+',
  ];

  String _selectedCategory = 'Todos';

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final isWide = MediaQuery.sizeOf(context).width >= 820;

    return BlocBuilder<MarketIntelligenceCubit, MarketIntelligenceState>(
      builder: (context, state) {
        final treasury = state.treasury;
        final flow = state.investorFlow;

        final filteredBonds = (treasury?.bonds ?? const <TreasuryBondEntity>[])
            .where(
              (b) =>
                  _selectedCategory == 'Todos' ||
                  b.category.toLowerCase() == _selectedCategory.toLowerCase(),
            )
            .toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // TESOURO DIRETO OFICIAL
            CntSectionCard(
              title: 'Tesouro Direto Oficial',
              subtitle: treasury != null
                  ? formatMarketSourceLabel(treasury.source)
                  : 'Taxas e preços unitários do Tesouro Transparente Gov.BR',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final cat in _categories) ...[
                          CntPressable(
                            borderRadius: BorderRadius.circular(999),
                            haptic: CntHapticLevel.selection,
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedCategory == cat
                                    ? c.primarySoft
                                    : c.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: _selectedCategory == cat
                                      ? c.primary.withValues(alpha: 0.45)
                                      : c.borderSubtle,
                                ),
                              ),
                              child: Text(
                                cat,
                                style: t.micro.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: _selectedCategory == cat
                                      ? c.accent
                                      : c.textSecondary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (state.loading && treasury == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (filteredBonds.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'Nenhum título disponível para a categoria $_selectedCategory.',
                        style: t.label.copyWith(color: c.textSecondary),
                      ),
                    )
                  else
                    Column(
                      children: [
                        for (var i = 0; i < filteredBonds.length; i++) ...[
                          _TreasuryBondRow(bond: filteredBonds[i]),
                          if (i < filteredBonds.length - 1)
                            Divider(height: 1, color: c.borderSubtle),
                        ],
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // FLUXO DE INVESTIDORES B3
            CntSectionCard(
              title: 'Fluxo de Investidores B3 (R\$ Milhões)',
              subtitle: flow != null
                  ? formatMarketSourceLabel(flow.source)
                  : 'Saldo líquido por perfil de investidor na B3',
              action: CntSegmentedTabs<String>(
                selected: state.flowRange,
                onChanged: (r) =>
                    context.read<MarketIntelligenceCubit>().changeFlowRange(r),
                items: const [
                  (id: '30d', label: '30D'),
                  (id: '12m', label: '12M'),
                  (id: '5y', label: '5A'),
                ],
              ),
              child: flow == null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: state.loading
                            ? const CircularProgressIndicator()
                            : Text(
                                'Dados de fluxo B3 indisponíveis no momento.',
                                style: t.label.copyWith(color: c.textSecondary),
                              ),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isWide)
                          CntEqualHeightRow(
                            gap: 12,
                            children: _buildFlowTotalTiles(context, flow),
                          )
                        else
                          Column(
                            children: [
                              for (final tile
                                  in _buildFlowTotalTiles(context, flow)) ...[
                                tile,
                                const SizedBox(height: 8),
                              ],
                            ],
                          ),
                        if (flow.series.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          RepaintBoundary(
                            child: SizedBox(
                              height: 220,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: 10,
                                  right: 8,
                                ),
                                child: BarChart(
                                  BarChartData(
                                    borderData: FlBorderData(show: false),
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                      getDrawingHorizontalLine: (_) => FlLine(
                                        color: c.borderSubtle,
                                        strokeWidth: 1,
                                        dashArray: const [3, 4],
                                      ),
                                    ),
                                    titlesData: FlTitlesData(
                                      topTitles: const AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false),
                                      ),
                                      rightTitles: const AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false),
                                      ),
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 46,
                                          getTitlesWidget: (v, _) => Text(
                                            v.toStringAsFixed(0),
                                            style: CntTheme.monoNum(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                              color: c.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 22,
                                          getTitlesWidget: (v, _) {
                                            final idx = v.round();
                                            final step =
                                                (flow.series.length / 5).ceil();
                                            if (idx < 0 ||
                                                idx >= flow.series.length ||
                                                (step > 1 && idx % step != 0)) {
                                              return const SizedBox.shrink();
                                            }
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 5),
                                              child: Text(
                                                flow.series[idx].date,
                                                style: t.micro.copyWith(
                                                  color: c.textSecondary,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    barGroups: [
                                      for (var i = 0;
                                          i < flow.series.length;
                                          i++)
                                        BarChartGroupData(
                                          x: i,
                                          barsSpace: 2,
                                          barRods: [
                                            BarChartRodData(
                                              toY: flow.series[i].foreignMn,
                                              color: c.primary,
                                              width: 6,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                            BarChartRodData(
                                              toY:
                                                  flow.series[i].institutionalMn,
                                              color: c.benchmarkColor('cdi'),
                                              width: 6,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                            BarChartRodData(
                                              toY: flow.series[i].individualMn,
                                              color: c.benchmarkColor('ipca'),
                                              width: 6,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                  duration: Duration.zero,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildFlowTotalTiles(
    BuildContext context,
    InvestorFlowEntity flow,
  ) {
    final c = context.cnt;
    String fmtMn(double v) {
      final sign = v >= 0 ? '+' : '';
      return '${sign}R\$ ${v.toStringAsFixed(0)} Mi';
    }

    return [
      _MacroRateTile(
        label: 'Estrangeiro',
        value: fmtMn(flow.totalsMn.foreignMn),
        accent: flow.totalsMn.foreignMn >= 0 ? c.positive : c.negative,
      ),
      _MacroRateTile(
        label: 'Institucional',
        value: fmtMn(flow.totalsMn.institutionalMn),
        accent: flow.totalsMn.institutionalMn >= 0 ? c.positive : c.negative,
      ),
      _MacroRateTile(
        label: 'Pessoa Física',
        value: fmtMn(flow.totalsMn.individualMn),
        accent: flow.totalsMn.individualMn >= 0 ? c.positive : c.negative,
      ),
    ];
  }
}

/// Sub-aba `Central de Dumps` (8 datasets `.jsonl.zip` + upload + Cloud Sync).
class DumpsHubTab extends StatelessWidget {
  const DumpsHubTab({super.key});

  Future<void> _pickAndUpload(
    BuildContext context, {
    String? datasetType,
  }) async {
    final cubit = context.read<MarketIntelligenceCubit>();
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip', 'jsonl'],
    );
    if (files.isEmpty) return;
    final file = files.first;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return;

    await cubit.uploadDump(
      fileName: file.name,
      bytes: bytes,
      datasetType: datasetType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final isAdmin = context.select<AuthBloc, bool>(
      (b) => b.state.isAdmin,
    );

    return BlocBuilder<MarketIntelligenceCubit, MarketIntelligenceState>(
      builder: (context, state) {
        final status = state.dumpStatus;

        return CntSectionCard(
          title: isAdmin
              ? 'Central de Dumps · ADMIN (.jsonl.zip)'
              : 'Central de Dumps (.jsonl.zip)',
          subtitle: status != null
              ? '${status.loadedCount} de ${status.totalSupported} datasets carregados · ${status.totalRecordsIndexed} registros indexados'
              : 'Dados compartilhados de mercado gerenciados pela API',
          action: isAdmin
              ? Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('admin_refresh_snapshots_button'),
                      onPressed: state.syncingCloud
                          ? null
                          : () => context
                              .read<MarketIntelligenceCubit>()
                              .refreshAdminSnapshots(),
                      icon: state.syncingCloud
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(LucideIcons.cloudUpload, size: 15),
                      label: const Text('Atualizar Snapshots Globais'),
                    ),
                    FilledButton.icon(
                      key: const Key('admin_upload_dump_button'),
                      onPressed: state.uploading
                          ? null
                          : () => _pickAndUpload(context),
                      icon: state.uploading
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(LucideIcons.upload, size: 15),
                      label: Text(
                        state.uploading ? 'Enviando...' : 'Enviar Dump (.zip)',
                      ),
                    ),
                  ],
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isAdmin) ...[
                Container(
                  key: const Key('admin_restricted_notice'),
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.borderSubtle),
                  ),
                  child: Text(
                    'A ingestão de dumps e atualização de snapshots globais é restrita a administradores.',
                    style: t.micro.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
              if (state.feedbackMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: c.positiveSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: c.positive.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    state.feedbackMessage!,
                    style: t.micro.copyWith(color: c.positive),
                  ),
                ),
              ],
              if (state.error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: c.negativeSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: c.negative.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    state.error!,
                    style: t.micro.copyWith(color: c.negative),
                  ),
                ),
              ],
              if (state.loading && status == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (status == null || status.datasets.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'Nenhum status de dump retornado pelo servidor.',
                    style: t.label.copyWith(color: c.textSecondary),
                  ),
                )
              else
                Column(
                  children: [
                    for (var i = 0; i < status.datasets.length; i++) ...[
                      _DumpDatasetRow(
                        meta: status.datasets[i],
                        uploading: state.uploading,
                        onUpload: isAdmin
                            ? () => _pickAndUpload(
                                  context,
                                  datasetType: status.datasets[i].key,
                                )
                            : null,
                      ),
                      if (i < status.datasets.length - 1)
                        Divider(height: 1, color: c.borderSubtle),
                    ],
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MacroRateTile extends StatelessWidget {
  const _MacroRateTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.micro.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: CntTheme.monoNum(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TreasuryBondRow extends StatelessWidget {
  const _TreasuryBondRow({required this.bond});

  final TreasuryBondEntity bond;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bond.name,
                  style: t.bodySemiBold.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  'Venc. ${bond.maturityDate} · Mín. ${AppFormatters.brl(bond.minInvestmentBrl)} · PU ${AppFormatters.brl(bond.unitPriceBrl)}',
                  style: t.micro.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                bond.annualRateLabel.isNotEmpty
                    ? bond.annualRateLabel
                    : '${bond.annualRatePct.toStringAsFixed(2)}% a.a.',
                style: CntTheme.monoNum(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.positive,
                ),
              ),
              const SizedBox(height: 4),
              CntPressable(
                borderRadius: BorderRadius.circular(8),
                haptic: CntHapticLevel.light,
                onTap: () => QuickComposerSheet.show(
                  context,
                  initialTicker: bond.id.toUpperCase(),
                  initialAssetClass: AssetClass.tesouro,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: c.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    '+ Aportar',
                    style: t.micro.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DumpDatasetRow extends StatelessWidget {
  const _DumpDatasetRow({
    required this.meta,
    required this.uploading,
    required this.onUpload,
  });

  final DumpDatasetMetaEntity meta;
  final bool uploading;
  final VoidCallback? onUpload;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: meta.loaded ? c.positive : c.borderStrong,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meta.label, style: t.bodySemiBold),
                const SizedBox(height: 2),
                Text(
                  meta.loaded
                      ? '${meta.recordCount} registros · ${meta.tickersIndexed} tickers · ${meta.fileName ?? meta.expectedFilePrefix}'
                      : meta.description.isNotEmpty
                          ? meta.description
                          : 'Aguardando ${meta.expectedFilePrefix}.jsonl.zip',
                  style: t.micro.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          if (onUpload != null) ...[
            const SizedBox(width: 10),
            OutlinedButton(
              onPressed: uploading ? null : onUpload,
              child: Text(meta.loaded ? 'Atualizar' : 'Importar'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChartLegendChip extends StatelessWidget {
  const _ChartLegendChip({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: t.micro),
      ],
    );
  }
}
