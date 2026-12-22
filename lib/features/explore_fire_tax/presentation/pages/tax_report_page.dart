import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_calculator_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _TaxSubTab { darf, anual }

/// Imposto de Renda & DARF (`ir`) aligned 1:1 with
/// `openspec/_web_ref/src/views/TaxIrView.tsx`.
class TaxReportPage extends StatelessWidget {
  const TaxReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TaxReportCubit>(
      create: (context) {
        final cubit = getIt<TaxReportCubit>();
        final snap = context.read<PortfolioBloc>().state.snapshot;
        cubit.syncPortfolio(
          assets: snap.assets,
          transactions: snap.transactions,
        );
        return cubit;
      },
      child: BlocListener<PortfolioBloc, PortfolioState>(
        listenWhen: (prev, curr) => prev.snapshot != curr.snapshot,
        listener: (context, state) {
          context.read<TaxReportCubit>().syncPortfolio(
                assets: state.snapshot.assets,
                transactions: state.snapshot.transactions,
              );
        },
        child: const _TaxReportView(),
      ),
    );
  }
}

class _TaxReportView extends StatefulWidget {
  const _TaxReportView();

  @override
  State<_TaxReportView> createState() => _TaxReportViewState();
}

class _TaxReportViewState extends State<_TaxReportView> {
  _TaxSubTab _subTab = _TaxSubTab.darf;
  String? _copiedTicker;

  List<String> _yearOptions(List<PortfolioTransactionEntity> transactions) {
    final years = <int>{DateTime.now().year};
    for (final tx in transactions) {
      if (tx.date.length < 4) continue;
      final year = int.tryParse(tx.date.substring(0, 4));
      if (year != null) years.add(year);
    }
    final sorted = years.toList()..sort((a, b) => b.compareTo(a));
    return [for (final year in sorted) '$year'];
  }

  void _copyDiscrimination(String ticker, String text) {
    CntHaptics.medium();
    Clipboard.setData(ClipboardData(text: text));
    setState(() => _copiedTicker = ticker);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Texto de Bens & Direitos ($ticker) copiado!')),
    );
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted && _copiedTicker == ticker) {
        setState(() => _copiedTicker = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final isWide = MediaQuery.sizeOf(context).width >= 768;

    return BlocBuilder<TaxReportCubit, TaxReportResult>(
      builder: (context, report) {
        final cubit = context.read<TaxReportCubit>();
        final selectedYear = '${cubit.selectedYear}';
        final transactions =
            context.read<PortfolioBloc>().state.snapshot.transactions;
        final yearItems = [
          for (final year in _yearOptions(transactions))
            (id: year, label: year),
        ];
        final now = DateTime.now();
        final referenceMonth = cubit.selectedYear == now.year
            ? '${now.year}-${now.month.toString().padLeft(2, '0')}'
            : '${cubit.selectedYear}-12';
        final currentAcoesSales = report.monthlyRows
            .where(
              (r) =>
                  r.assetClass == AssetClass.acoesBr &&
                  r.monthKey == referenceMonth,
            )
            .fold<double>(0, (sum, row) => sum + row.grossSalesBrl);
        final exemptionUsedPct = (currentAcoesSales / 20000.0).clamp(0.0, 1.0);
        final exemptionRemaining = math.max(0.0, 20000.0 - currentAcoesSales);
        final isExempt = currentAcoesSales <= 20000.0;

        final lossAcoes = report.accumulatedLossByClass[AssetClass.acoesBr] ?? 0;
        final lossFiis = report.accumulatedLossByClass[AssetClass.fiis] ?? 0;

        return SingleChildScrollView(
          padding: EdgeInsets.all(isWide ? 24 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CntSectionCard(
                title: 'Premissas da simulação de Imposto de Renda',
                subtitle:
                    'Este resultado é um cálculo/simulação com premissas visíveis. Não é parecer fiscal nem substitui a declaração oficial.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ações BR: isenção de R\$ 20.000 em vendas no mês (swing trade) e alíquota de 15% acima desse teto, após compensação de prejuízo da mesma classe.',
                      style: TextStyle(fontSize: 12, color: c.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'FIIs: alíquota de 20% sobre o lucro realizado, sem isenção de R\$ 20 mil. Exterior, BDRs e cripto: 15%. Prejuízos da mesma classe compensam lucros posteriores, inclusive os carregados de anos anteriores.',
                      style: TextStyle(fontSize: 12, color: c.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'A apuração e Bens e Direitos consideram o ano $selectedYear. O custo médio usa o histórico completo até 31/12, inclusive compras de anos anteriores.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // 1. 20K MONTHLY EXEMPTION METER + CARRIED LOSSES
              CntSectionCard(
                title: 'Controle Mensal de Isenção — Ações BR (R\$ 20.000/mês)',
                subtitle:
                    'Vendas em Swing Trade de Ações BR até R\$ 20.000 no mês têm ganho de capital isento. FIIs (20%) e Exterior (15% Lei 14.754) não possuem essa isenção.',
                action: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CntSegmentedTabs<String>(
                      selected: selectedYear,
                      onChanged: (y) {
                        final snap = context.read<PortfolioBloc>().state.snapshot;
                        cubit.syncPortfolio(
                          assets: snap.assets,
                          transactions: snap.transactions,
                          year: int.parse(y),
                        );
                        setState(() {});
                      },
                      items: yearItems,
                    ),
                    FilledButton.icon(
                      onPressed: () => QuickComposerSheet.show(
                        context,
                        initialTxType: TransactionType.venda,
                      ),
                      icon: const Icon(LucideIcons.plus, size: 15),
                      label: const Text('Simular / Lançar venda'),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(
                          'Vendas de Ações BR em $referenceMonth',
                          style: TextStyle(fontSize: 12, color: c.textSecondary),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CntMaskedValue(
                              AppFormatters.brl(currentAcoesSales),
                              style: CntTheme.monoNum(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              ' / R\$ 20.000,00',
                              style: CntTheme.monoNum(
                                fontSize: 12,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: math.max(0.02, exemptionUsedPct),
                        minHeight: 10,
                        backgroundColor: c.elevated,
                        valueColor: AlwaysStoppedAnimation(
                          exemptionUsedPct >= 1.0
                              ? c.negative
                              : exemptionUsedPct >= 0.75
                                  ? c.warning
                                  : c.positive,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(
                          isExempt
                              ? 'Dentro da faixa de isenção mensal'
                              : 'Limite de R\$ 20.000 ultrapassado — lucro tributado em 15%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isExempt ? c.positive : c.negative,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Margem livre: ',
                              style: TextStyle(
                                fontSize: 12,
                                color: c.textSecondary,
                              ),
                            ),
                            CntMaskedValue(
                              AppFormatters.brl(exemptionRemaining),
                              placeholder: 'R\$ •••',
                              style: CntTheme.monoNum(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (isWide)
                      Row(
                        children: [
                          Expanded(
                            child: _TaxMiniStat(
                              label: 'DARF Total Apurado ($selectedYear)',
                              value: AppFormatters.brl(report.totalDarfYearBrl),
                              color: report.totalDarfYearBrl > 0
                                  ? c.warning
                                  : c.positive,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TaxMiniStat(
                              label: 'Prejuízo Compensável Ações',
                              value: AppFormatters.brl(lossAcoes),
                              color: c.info,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TaxMiniStat(
                              label: 'Prejuízo Compensável FIIs',
                              value: AppFormatters.brl(lossFiis),
                              color: c.info,
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _TaxMiniStat(
                            label: 'DARF Total Apurado ($selectedYear)',
                            value: AppFormatters.brl(report.totalDarfYearBrl),
                            color: report.totalDarfYearBrl > 0
                                ? c.warning
                                : c.positive,
                          ),
                          const SizedBox(height: 10),
                          _TaxMiniStat(
                            label: 'Prejuízo Compensável Ações',
                            value: AppFormatters.brl(lossAcoes),
                            color: c.info,
                          ),
                          const SizedBox(height: 10),
                          _TaxMiniStat(
                            label: 'Prejuízo Compensável FIIs',
                            value: AppFormatters.brl(lossFiis),
                            color: c.info,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2. SUB-TABS: APURAÇÃO MENSAL & DARF vs DECLARAÇÃO ANUAL
              CntUnderlineTabs<_TaxSubTab>(
                selected: _subTab,
                onChanged: (t) => setState(() => _subTab = t),
                items: [
                  (
                    id: _TaxSubTab.darf,
                    label: 'Apuração Mensal & DARF',
                    count: report.monthlyRows.length,
                  ),
                  (
                    id: _TaxSubTab.anual,
                    label: 'Declaração Anual (Bens & Direitos)',
                    count: report.bensEDireitos.length,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_subTab == _TaxSubTab.darf)
                _buildDarfTab(context, report)
              else
                _buildBensEDireitosTab(context, report),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDarfTab(BuildContext context, TaxReportResult report) {
    final c = context.cnt;

    return CntSectionCard(
      title: 'Apuração Mensal de Ganho de Capital & DARF (6015)',
      subtitle:
          'Custo médio histórico, isenção de 20k e compensação de prejuízos da mesma classe',
      child: report.monthlyRows.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Text(
                'Nenhuma venda registrada para apuração de DARF.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (MediaQuery.sizeOf(context).width >= 980)
                  const _DarfHeader(),
                CntPagedList<MonthlyTaxSummary>(
                  items: report.monthlyRows,
                  filterKey:
                      'darf-${report.monthlyRows.length}-${report.totalDarfYearBrl}',
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, row, i) {
                    return Column(
                      children: [
                        _DarfRow(row: row),
                        if (i < report.monthlyRows.length - 1)
                          Divider(height: 18, color: c.borderSubtle),
                      ],
                    );
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildBensEDireitosTab(BuildContext context, TaxReportResult report) {
    final c = context.cnt;

    return CntSectionCard(
      title: 'Declaração Anual — Bens e Direitos (IRPF)',
      subtitle:
          'Discriminação por classe, com grupo/código da Receita e PTAX nas aquisições em dólar.',
      child: report.bensEDireitos.isEmpty
          ? Text(
              'Nenhum ativo em custódia para declaração anual.',
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            )
          : CntPagedList<BensEDireitosEntry>(
              items: report.bensEDireitos,
              filterKey: 'bens-${report.bensEDireitos.length}',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, item, i) {
                final discrimination = item.discriminacao;
                final copied = _copiedTicker == item.ticker;
                final classColor =
                    CntColors.assetClassColors[item.assetClass.label] ??
                        c.primary;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                              Text(
                                '${item.ticker} · ${item.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                              Text(
                                'Grupo/Cód. ${item.grupoCodigo} · ${item.localizacao} · Custo ${AppFormatters.brl(item.totalCostBrl)}',
                                style: CntTheme.monoNum(
                                  fontSize: 11,
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _copyDiscrimination(item.ticker, discrimination),
                          icon: Icon(
                            copied ? LucideIcons.check : LucideIcons.copy,
                            size: 13,
                            color: copied ? c.positive : c.textSecondary,
                          ),
                          label: Text(copied ? 'Copiado' : 'Copiar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.elevated.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: c.borderSubtle),
                      ),
                      child: Text(
                        discrimination,
                        style: TextStyle(
                          fontSize: 11,
                          color: c.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                    if (i < report.bensEDireitos.length - 1)
                      Divider(height: 20, color: c.borderSubtle),
                  ],
                );
              },
            ),
    );
  }
}

class _DarfHeader extends StatelessWidget {
  const _DarfHeader();

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    Text label(String text, {TextAlign align = TextAlign.left}) {
      return Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: c.textSecondary,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(flex: 3, child: label('Competência')),
          Expanded(flex: 2, child: label('Status')),
          Expanded(flex: 2, child: label('Vendas', align: TextAlign.right)),
          Expanded(flex: 2, child: label('Resultado', align: TextAlign.right)),
          Expanded(flex: 2, child: label('Compensado', align: TextAlign.right)),
          Expanded(child: label('Alíquota', align: TextAlign.right)),
          Expanded(flex: 2, child: label('DARF', align: TextAlign.right)),
        ],
      ),
    );
  }
}

class _DarfRow extends StatelessWidget {
  const _DarfRow({required this.row});

  final MonthlyTaxSummary row;

  Color _statusColor(CntColors c) {
    return switch (row.statusLabel) {
      'DARF a pagar' => c.warning,
      'Prejuízo acumulado' => c.negative,
      _ => c.positive,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final statusColor = _statusColor(c);
    final resultColor =
        row.realizedProfitBrl < 0 ? c.negative : c.textPrimary;
    final hasDarf = row.darfDueBrl > 0;
    final title = '${row.monthKey} · ${row.assetClass.label}';

    Widget money(String value, {Color? color, TextAlign align = TextAlign.right}) {
      return Align(
        alignment: align == TextAlign.right
            ? Alignment.centerRight
            : Alignment.centerLeft,
        child: CntMaskedValue(
          value,
          placeholder: 'R\$ •••',
          style: CntTheme.monoNum(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color ?? c.textPrimary,
          ),
        ),
      );
    }

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ),
              Text(
                row.statusLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _TaxColValue(
                label: 'Vendas',
                value: AppFormatters.brl(row.grossSalesBrl),
              ),
              _TaxColValue(
                label: 'Resultado',
                value: AppFormatters.brl(row.realizedProfitBrl),
                color: resultColor,
              ),
              _TaxColValue(
                label: 'Compensado',
                value: AppFormatters.brl(row.compensatedLossBrl),
              ),
              _TaxColValue(
                label: 'Alíquota',
                value: '${row.taxRatePct.toStringAsFixed(0)}%',
                isSensitive: false,
              ),
              _TaxColValue(
                label: 'DARF',
                value: AppFormatters.brl(row.darfDueBrl),
                color: hasDarf ? c.warning : c.positive,
              ),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            row.statusLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: statusColor,
            ),
          ),
        ),
        Expanded(flex: 2, child: money(AppFormatters.brl(row.grossSalesBrl))),
        Expanded(
          flex: 2,
          child: money(
            AppFormatters.brl(row.realizedProfitBrl),
            color: resultColor,
          ),
        ),
        Expanded(
          flex: 2,
          child: money(AppFormatters.brl(row.compensatedLossBrl)),
        ),
        Expanded(
          child: Text(
            '${row.taxRatePct.toStringAsFixed(0)}%',
            textAlign: TextAlign.right,
            style: CntTheme.monoNum(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (hasDarf) ...[
                Icon(LucideIcons.receipt, size: 14, color: c.warning),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: money(
                  AppFormatters.brl(row.darfDueBrl),
                  color: hasDarf ? c.warning : c.positive,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TaxMiniStat extends StatelessWidget {
  const _TaxMiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.elevated.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
          const SizedBox(height: 4),
          CntMaskedValue(
            value,
            style: CntTheme.monoNum(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaxColValue extends StatelessWidget {
  const _TaxColValue({
    required this.label,
    required this.value,
    this.isSensitive = true,
    this.color,
  });

  final String label;
  final String value;
  final bool isSensitive;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: c.textSecondary)),
        if (isSensitive)
          CntMaskedValue(
            value,
            placeholder: 'R\$ •••',
            style: CntTheme.monoNum(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color ?? c.textPrimary,
            ),
          )
        else
          Text(
            value,
            style: CntTheme.monoNum(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color ?? c.textPrimary,
            ),
          ),
      ],
    );
  }
}
