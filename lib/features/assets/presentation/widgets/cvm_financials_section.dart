import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _CvmSubTab { dre, balanco, dfc, docs }

/// Seção `Demonstrativos CVM 10 Anos` embutida no Raio-X do Ativo para tickers B3
/// (`^[A-Z]{4}\d{1,2}$`).
class CvmFinancialsSection extends StatefulWidget {
  const CvmFinancialsSection({
    super.key,
    required this.ticker,
    this.createBloc = ScreenFactory.cvmFinancialsBloc,
  });
  final CvmFinancialsBloc Function() createBloc;

  final String ticker;

  @override
  State<CvmFinancialsSection> createState() => _CvmFinancialsSectionState();
}

class _CvmFinancialsSectionState extends State<CvmFinancialsSection> {
  late final CvmFinancialsBloc _bloc;
  _CvmSubTab _tab = _CvmSubTab.dre;

  @override
  void initState() {
    super.initState();
    _bloc = widget.createBloc()..add(CvmTickerChanged(widget.ticker));
  }

  @override
  void didUpdateWidget(covariant CvmFinancialsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (CvmFinancialsBloc.normalize(oldWidget.ticker) !=
        CvmFinancialsBloc.normalize(widget.ticker)) {
      _bloc.add(CvmTickerChanged(widget.ticker));
    }
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  bool _isSafeHttpUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return false;
    final uri = Uri.tryParse(raw.trim());
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  @override
  Widget build(BuildContext context) {
    if (!CvmFinancialsBloc.isB3Ticker(widget.ticker)) {
      return const SizedBox.shrink();
    }

    final c = context.cnt;
    final t = context.cntText;
    final isWide = MediaQuery.sizeOf(context).width >= 768;

    return BlocBuilder<CvmFinancialsBloc, CvmFinancialsState>(
      bloc: _bloc,
      builder: (context, current) {
        final ticker = CvmFinancialsBloc.normalize(widget.ticker);
        final state = current.ticker == ticker
            ? current
            : CvmFinancialsState(ticker: ticker, loading: true);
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
                          state.failure?.message ??
                              'Demonstrativos CVM de ${widget.ticker.toUpperCase()} indisponíveis no momento.',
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
    CntUnderlineTabs<_CvmSubTab>.labels(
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

    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth >= 610 * MediaQuery.textScalerOf(context).scale(1);
        Widget line(List<String> values, {bool header = false}) => Row(
          spacing: 10,
          children: [
            for (final (i, value) in values.indexed)
              Expanded(
                flex: i == 0 ? 1 : 2,
                child: Text(
                  value,
                  textAlign: i == 0 ? TextAlign.start : TextAlign.end,
                  style: header
                      ? CntTableHeader.style(context)
                      : i == 0
                      ? t.labelSemiBold
                      : t.tableValue,
                ),
              ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              CntTableHeader(inset: 10, child: line(headers, header: true)),
            for (final (i, values) in rows.indexed)
              CntDataRow(
                index: i,
                inset: 10,
                child: wide
                    ? line(values)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          Text(
                            values.first,
                            style: t.tableValue.copyWith(color: c.accent),
                            semanticsLabel: '${headers.first} ${values.first}',
                          ),
                          CntMetricGrid(
                            minWidth: 122,
                            children: [
                              for (var j = 1; j < headers.length; j++)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 2,
                                  children: [
                                    Text(headers[j], style: t.micro),
                                    Text(values[j], style: t.tableValue),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
              ),
          ],
        );
      },
    );
  }
}

class _RatioMiniCard extends StatelessWidget {
  const _RatioMiniCard({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) => CntKpiCard(
    tone: CntCardTone.inset,
    label: label,
    value: value == null ? null : Text(value!),
  );
}
