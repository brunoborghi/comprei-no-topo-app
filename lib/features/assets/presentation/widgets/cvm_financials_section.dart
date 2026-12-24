import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _CvmSubTab { dre, balanco, dfc, docs }

/// Seção `Demonstrativos CVM 10 Anos` embutida no Raio-X do Ativo para tickers B3
/// (`^[A-Z]{4}\d{1,2}$`).
class CvmFinancialsSection extends StatefulWidget {
  const CvmFinancialsSection({super.key, required this.ticker});

  final String ticker;

  @override
  State<CvmFinancialsSection> createState() => _CvmFinancialsSectionState();
}

class _CvmFinancialsSectionState extends State<CvmFinancialsSection> {
  late final CvmFinancialsCubit _cubit;
  _CvmSubTab _tab = _CvmSubTab.dre;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<CvmFinancialsCubit>();
    if (CvmFinancialsCubit.isB3Ticker(widget.ticker)) {
      _cubit.loadForTicker(widget.ticker);
    }
  }

  @override
  void didUpdateWidget(covariant CvmFinancialsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ticker != widget.ticker &&
        CvmFinancialsCubit.isB3Ticker(widget.ticker)) {
      _cubit.loadForTicker(widget.ticker);
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  bool _isSafeHttpUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return false;
    final uri = Uri.tryParse(raw.trim());
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  @override
  Widget build(BuildContext context) {
    if (!CvmFinancialsCubit.isB3Ticker(widget.ticker)) {
      return const SizedBox.shrink();
    }

    final c = context.cnt;
    final t = context.cntText;
    final isWide = MediaQuery.sizeOf(context).width >= 768;

    return BlocBuilder<CvmFinancialsCubit, CvmFinancialsState>(
      bloc: _cubit,
      builder: (context, state) {
        return CntSectionCard(
          title: 'Demonstrativos CVM 10 Anos',
          subtitle: state.data != null
              ? '${state.data!.companyName} · Série histórica contábil CVM'
              : 'DRE, Balanço Patrimonial, Fluxo de Caixa e documentos CVM',
          child: state.loading && state.data == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._metricsAndTabs([
                      for (final label in [
                        'ROE',
                        'Margem Líq.',
                        'Dív. Líq./EBITDA',
                        'CAGR Rec. 5a',
                      ])
                        _RatioMiniCard(label: label, value: null),
                    ], isWide),
                    CntAreaSkeleton.custom(
                      label: 'Carregando demonstrativos CVM',
                      child: Column(
                        spacing: 16,
                        children: [
                          for (int row = 0; row < 5; row++)
                            Row(
                              children: [
                                for (
                                  int col = 0;
                                  col < (_tab == _CvmSubTab.docs ? 2 : 5);
                                  col++
                                )
                                  const Expanded(child: CntBone(.75, 14)),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                )
              : state.notFound || state.data == null
              ? Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.borderSubtle),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(LucideIcons.database, size: 18, color: c.accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.error ??
                              'Demonstrativos CVM de ${widget.ticker.toUpperCase()} ainda não carregados. Importe o arquivo financial-statements-10y.jsonl.zip na Central de Dumps em Notícias & Focus.',
                          style: t.label.copyWith(
                            color: c.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : _buildFinancialsBody(context, state.data!, isWide),
        );
      },
    );
  }

  Widget _buildFinancialsBody(
    BuildContext context,
    CvmFinancialsEntity data,
    bool isWide,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    if (data.source == 'reference') {
      return const Text(
        'Referência ilustrativa. Indicadores observados indisponíveis.',
      );
    }
    final r = data.ratios;

    String fmtPct(double? v) =>
        v == null ? '—' : '${v.toStringAsFixed(1).replaceAll('.', ',')}%';
    String fmtX(double? v) =>
        v == null ? '—' : '${v.toStringAsFixed(2).replaceAll('.', ',')}x';
    String fmtBn(double? v) =>
        v == null ? '—' : 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')} Bi';

    final ratioCards = [
      _RatioMiniCard(label: 'ROE', value: fmtPct(r.roePct)),
      _RatioMiniCard(label: 'Margem Líq.', value: fmtPct(r.netMarginPct)),
      _RatioMiniCard(label: 'Dív. Líq./EBITDA', value: fmtX(r.netDebtToEbitda)),
      _RatioMiniCard(label: 'CAGR Rec. 5a', value: fmtPct(r.cagrRevenue5yPct)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.fiscalYear != null)
          Text('Exercício ${r.fiscalYear} · ${data.source}'),
        if (r.reasons.containsKey('cagrRevenue5yPct') ||
            r.reasons.containsKey('cagrNetIncome5yPct'))
          const Text(
            'CAGR de 5 anos exige seis exercícios consecutivos, sem conflito de versão e com valores positivos.',
          ),
        ..._metricsAndTabs(ratioCards, isWide),
        if (_tab == _CvmSubTab.dre)
          _buildTable(
            context,
            headers: const ['Ano', 'Receita', 'EBITDA', 'Lucro Líq.', 'Margem'],
            rows: [
              for (final row in data.incomes)
                [
                  '${row.year}',
                  fmtBn(row.revenueBn),
                  fmtBn(row.ebitdaBn),
                  fmtBn(row.netIncomeBn),
                  fmtPct(row.netMarginPct),
                ],
            ],
          )
        else if (_tab == _CvmSubTab.balanco)
          _buildTable(
            context,
            headers: const ['Ano', 'Ativo Total', 'Caixa', 'Dív. Líq.', 'PL'],
            rows: [
              for (final row in data.balances)
                [
                  '${row.year}',
                  fmtBn(row.totalAssetsBn),
                  fmtBn(row.cashAndEquivalentsBn),
                  fmtBn(row.netDebtBn),
                  fmtBn(row.equityBn),
                ],
            ],
          )
        else if (_tab == _CvmSubTab.dfc)
          _buildTable(
            context,
            headers: const ['Ano', 'FCO', 'FCI', 'FCF', 'FCL'],
            rows: [
              for (final row in data.cashFlows)
                [
                  '${row.year}',
                  fmtBn(row.operatingCfBn),
                  fmtBn(row.investingCfBn),
                  fmtBn(row.financingCfBn),
                  fmtBn(row.freeCashFlowBn),
                ],
            ],
          )
        else if (data.documents.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Nenhum documento CVM listado.',
              style: t.label.copyWith(color: c.textSecondary),
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < data.documents.length; i++) ...[
                () {
                  final doc = data.documents[i];
                  final canOpen = _isSafeHttpUrl(doc.url);
                  return CntPressable(
                    onTap: canOpen
                        ? () => openExternalArticle(context, doc.url!)
                        : null,
                    enabled: canOpen,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 4,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.fileText,
                            size: 16,
                            color: canOpen ? c.accent : c.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(doc.title, style: t.bodySemiBold),
                                Text(
                                  '${doc.category} · ${doc.date}',
                                  style: t.micro.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (canOpen)
                            Icon(
                              LucideIcons.externalLink,
                              size: 15,
                              color: c.textSecondary,
                            ),
                        ],
                      ),
                    ),
                  );
                }(),
                if (i < data.documents.length - 1)
                  Divider(height: 1, color: c.borderSubtle),
              ],
            ],
          ),
      ],
    );
  }

  List<Widget> _metricsAndTabs(List<Widget> ratioCards, bool isWide) => [
    if (isWide)
      CntEqualHeightRow(gap: 10, children: ratioCards)
    else
      Column(
        children: [
          CntEqualHeightRow(gap: 10, children: [ratioCards[0], ratioCards[1]]),
          const SizedBox(height: 10),
          CntEqualHeightRow(gap: 10, children: [ratioCards[2], ratioCards[3]]),
        ],
      ),
    const SizedBox(height: 14),
    CntSegmentedTabs<_CvmSubTab>(
      selected: _tab,
      expand: true,
      onChanged: (next) => setState(() => _tab = next),
      items: const [
        (id: _CvmSubTab.dre, label: 'DRE 10a'),
        (id: _CvmSubTab.balanco, label: 'Balanço'),
        (id: _CvmSubTab.dfc, label: 'Fluxo de Caixa'),
        (id: _CvmSubTab.docs, label: 'Docs CVM'),
      ],
    ),
    const SizedBox(height: 12),
  ];

  Widget _buildTable(
    BuildContext context, {
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Sem registros disponíveis para esta visão.',
          style: t.label.copyWith(color: c.textSecondary),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 36,
        dataRowMinHeight: 34,
        dataRowMaxHeight: 40,
        columnSpacing: 24,
        horizontalMargin: 12,
        columns: [
          for (final h in headers)
            DataColumn(
              label: Text(
                h,
                style: t.micro.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
            ),
        ],
        rows: [
          for (final row in rows)
            DataRow(
              cells: [
                for (var i = 0; i < row.length; i++)
                  DataCell(
                    Text(
                      row[i],
                      style: i == 0
                          ? t.labelSemiBold
                          : CntTheme.monoNum(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: c.textPrimary,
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

class _RatioMiniCard extends StatelessWidget {
  const _RatioMiniCard({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.micro.copyWith(color: c.textSecondary)),
          const SizedBox(height: 4),
          if (value == null)
            const CntBone(.65, 20)
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value!,
                style: CntTheme.monoNum(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
