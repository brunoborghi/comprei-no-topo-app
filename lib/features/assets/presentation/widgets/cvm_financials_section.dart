import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_sticky_edges.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'asset_metric_tiles.dart';

enum _CvmSubTab { dre, balanco, dfc, docs }

/// Resultados e documentos que a empresa entregou à CVM. Só para códigos da B3.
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
    return BlocBuilder<CvmFinancialsBloc, CvmFinancialsState>(
      bloc: _bloc,
      builder: (context, current) {
        final ticker = CvmFinancialsBloc.normalize(widget.ticker);
        final state = current.ticker == ticker
            ? current
            : CvmFinancialsState(ticker: ticker, loading: true);
        final data = state.data;
        return CntSectionCard(
          embedded: true,
          title: 'Resultados dos demonstrativos da CVM',
          subtitle: data == null
              ? 'DRE, balanço patrimonial, fluxo de caixa e documentos'
              : [
                  data.companyName,
                  if (data.ratios.fiscalYear case final year?)
                    'exercício de $year',
                  if (data.source != 'reference') 'fonte ${data.source}',
                ].join(' · '),
          child: switch (state) {
            _ when state.loading && data == null => _report(context, null),
            _ when state.failure != null && data == null => CntLoadFailure(
              subject: 'os demonstrativos',
              onRetry: () => _bloc.add(CvmTickerChanged(widget.ticker)),
            ),
            _ when data == null => CntEmptyState(
              kind: CntEmptyKind.unavailable,
              title: 'Sem histórico de resultados de $ticker',
              message: 'A CVM não tem dados publicados para este código.',
            ),
            _ when data.source == 'reference' => const CntNotice(
              type: CntNoticeType.info,
              message: 'Referência ilustrativa. Indicadores observados indisponíveis.',
            ),
            _ => _report(context, data),
          },
        );
      },
    );
  }

  static String _percent(double? v) =>
      v == null ? CntFormat.missing : CntFormat.percent(v, decimals: 1);
  static String _billions(double? v) =>
      v == null ? CntFormat.missing : CntFormat.decimal(v);

  /// Nulo durante a primeira carga: rótulos e abas já ficam no lugar.
  Widget _report(BuildContext context, CvmFinancialsEntity? data) {
    final ratios = data?.ratios;
    final years = [...?data?.incomes]..sort((a, b) => a.year.compareTo(b.year));
    final recent = years.length > 5 ? years.sublist(years.length - 5) : years;
    final leverage = ratios?.netDebtToEbitda;
    final metrics = {
      'ROE': _percent(ratios?.roePct),
      'Margem líquida': _percent(ratios?.netMarginPct),
      'Dívida líquida / EBITDA': leverage == null
          ? CntFormat.missing
          : CntFormat.multiple(leverage),
      'Receita ao ano em 5 anos': _percent(ratios?.cagrRevenue5yPct),
    };
    final gaps = ratios?.reasons.keys ?? const <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        if (data == null || recent.isNotEmpty)
          CntFundamentalsBarChart(
            data: [
              for (final row in recent)
                FundamentalBarItem(
                  label: '${row.year}',
                  primaryValue: row.revenueBn,
                  secondaryValue: row.netIncomeBn,
                ),
            ],
            loading: data == null,
            primaryLabel: 'Receita',
            secondaryLabel: 'Lucro',
            valueSuffix: ' bi',
          ),
        AssetMetricTiles({
          for (final MapEntry(:key, :value) in metrics.entries)
            key: data == null ? null : value,
        }),
        if (gaps.contains('cagrRevenue5yPct') ||
            gaps.contains('cagrNetIncome5yPct'))
          const CntNotice(
            type: CntNoticeType.info,
            size: CntNoticeSize.sm,
            message: 'O crescimento em 5 anos exige seis exercícios seguidos, com valores positivos e sem conflito de versão.',
          ),
        CntUnderlineTabs<_CvmSubTab>.labels(
          selected: _tab,
          expand: true,
          onChanged: (next) => setState(() => _tab = next),
          items: const [
            (id: _CvmSubTab.dre, label: 'DRE'),
            (id: _CvmSubTab.balanco, label: 'Balanço'),
            (id: _CvmSubTab.dfc, label: 'Caixa'),
            (id: _CvmSubTab.docs, label: 'Documentos'),
          ],
        ),
        if (data == null)
          CntAreaSkeleton.custom(
            label: 'Carregando demonstrativos',
            child: CntShapedSkeleton.table(
              columns: _tab == _CvmSubTab.docs
                  ? const [3, 1]
                  : const [1, 2, 2, 2, 2],
            ),
          )
        else
          switch (_tab) {
            _CvmSubTab.dre => _YearTable(
              columns: const [
                'Receita',
                'EBITDA',
                'Lucro líquido',
                'Margem líquida',
              ],
              rows: [
                for (final row in data.incomes)
                  (
                    year: row.year,
                    values: [
                      _billions(row.revenueBn),
                      _billions(row.ebitdaBn),
                      _billions(row.netIncomeBn),
                      _percent(row.netMarginPct),
                    ],
                  ),
              ],
            ),
            _CvmSubTab.balanco => _YearTable(
              columns: const [
                'Ativo total',
                'Caixa',
                'Dívida líquida',
                'Patrimônio',
              ],
              rows: [
                for (final row in data.balances)
                  (
                    year: row.year,
                    values: [
                      _billions(row.totalAssetsBn),
                      _billions(row.cashAndEquivalentsBn),
                      _billions(row.netDebtBn),
                      _billions(row.equityBn),
                    ],
                  ),
              ],
            ),
            _CvmSubTab.dfc => _YearTable(
              columns: const [
                'Operacional',
                'Investimento',
                'Financiamento',
                'Caixa livre',
              ],
              rows: [
                for (final row in data.cashFlows)
                  (
                    year: row.year,
                    values: [
                      _billions(row.operatingCfBn),
                      _billions(row.investingCfBn),
                      _billions(row.financingCfBn),
                      _billions(row.freeCashFlowBn),
                    ],
                  ),
              ],
            ),
            _CvmSubTab.docs => _documents(context, data.documents),
          },
      ],
    );
  }

  Widget _documents(
    BuildContext context,
    List<CvmDocumentItemEntity> documents,
  ) {
    if (documents.isEmpty) {
      return const CntEmptyState(
        kind: CntEmptyKind.unavailable,
        size: CntStateSize.inline,
        title: 'Nenhum documento da CVM',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, doc) in documents.indexed)
          () {
            // Sem endereço seguro, a linha é só conteúdo.
            final linked = _isSafeHttpUrl(doc.url);
            return CntDataRow(
              divider: i < documents.length - 1,
              onTap: linked
                  ? () => openExternalArticle(context, doc.url!)
                  : null,
              child: Row(
                spacing: CntSpace.x3,
                children: [
                  const CntIcon(
                    LucideIcons.fileText,
                    size: CntIconSize.sm,
                    tone: CntTone.neutral,
                  ),
                  Expanded(
                    child: CntRecord(
                      title: Text(doc.title),
                      subtitle: Text(
                        [
                          doc.category,
                          CntFormat.dateBr(doc.date),
                          if (!linked) 'sem arquivo para abrir',
                        ].join(' · '),
                      ),
                    ),
                  ),
                  if (linked)
                    const CntIcon(
                      CntIcons.openElsewhere,
                      size: CntIconSize.sm,
                      tone: CntTone.neutral,
                      label: 'Abre fora do app',
                    ),
                ],
              ),
            );
          }(),
      ],
    );
  }
}

/// Anos nas linhas. O ano fica preso à esquerda, os nomes das colunas ficam
/// presos no alto e os números rolam de lado quando não cabem.
class _YearTable extends StatelessWidget {
  const _YearTable({required this.columns, required this.rows});

  final List<String> columns;
  final List<({int year, List<String> values})> rows;

  static const _year = 56.0, _column = 116.0;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const CntEmptyState(
        kind: CntEmptyKind.unavailable,
        size: CntStateSize.inline,
        title: 'Sem registros para esta visão',
      );
    }
    final c = context.cnt, t = context.cntText;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Widget cells(List<String> values, TextStyle style) => Row(
      spacing: CntSpace.x2,
      children: [
        for (final value in values)
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
    final heading = CntTableHeader.style(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Text(
          'Valores em bilhões de reais',
          style: t.caption.copyWith(color: c.textSecondary),
        ),
        LayoutBuilder(
          builder: (context, box) {
            final numbers = box.maxWidth - _year * scale;
            final needed = _column * scale * columns.length;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _year * scale,
                  child: CntStickyEdges(
                    background: c.card,
                    header: CntTableHeader(
                      child: Text('Ano', style: heading, maxLines: 1),
                    ),
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final row in rows)
                          CntDataRow(
                            child: Text(
                              '${row.year}',
                              style: t.tableValue,
                              maxLines: 1,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: numbers > needed ? numbers : needed,
                      child: CntStickyEdges(
                        background: c.card,
                        header: CntTableHeader(child: cells(columns, heading)),
                        body: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final row in rows)
                              CntDataRow(
                                child: Semantics(
                                  label: 'Ano ${row.year}',
                                  child: cells(row.values, t.tableValue),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
