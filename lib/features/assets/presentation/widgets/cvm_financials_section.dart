import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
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
import 'package:comprei_no_topo_app/features/assets/domain/services/business_years.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_small_multiples.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _CvmSubTab { dre, balanco, dfc }

/// O que a empresa entregou à CVM: o negócio em dez anos, a qualidade e os
/// documentos. Só para códigos da B3.
class CvmFinancialsSection extends StatefulWidget {
  const CvmFinancialsSection({
    super.key,
    required this.ticker,
    this.bloc,
    this.createBloc = ScreenFactory.cvmFinancialsBloc,
    this.beforeDocuments,
    this.dividends = const [],
  });

  /// De quem abriu a tela, para a volta a ela não pedir tudo de novo. Sem ele, a
  /// seção cria e fecha o próprio.
  final CvmFinancialsBloc? bloc;
  final CvmFinancialsBloc Function() createBloc;
  final String ticker;

  /// Entra entre a qualidade e os documentos, com ou sem demonstrativos.
  final Widget? beforeDocuments;

  /// Provento por ação de cada ano fechado, para comparar com o lucro por ação do
  /// mesmo exercício.
  final List<CntDividendYear> dividends;

  @override
  State<CvmFinancialsSection> createState() => _CvmFinancialsSectionState();
}

class _CvmFinancialsSectionState extends State<CvmFinancialsSection> {
  late final CvmFinancialsBloc _bloc = widget.bloc ?? widget.createBloc();
  _CvmSubTab _tab = _CvmSubTab.dre;

  @override
  void initState() {
    super.initState();
    final state = _bloc.state;
    if (widget.bloc == null ||
        state.failure != null ||
        state.ticker != CvmFinancialsBloc.normalize(widget.ticker)) {
      _bloc.add(CvmTickerChanged(widget.ticker));
    }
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
    if (widget.bloc == null) _bloc.close();
    super.dispose();
  }

  bool _isSafeHttpUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return false;
    final uri = Uri.tryParse(raw.trim());
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  @override
  Widget build(BuildContext context) {
    final before = widget.beforeDocuments;
    if (!CvmFinancialsBloc.isB3Ticker(widget.ticker)) {
      return before ?? const SizedBox.shrink();
    }
    return BlocBuilder<CvmFinancialsBloc, CvmFinancialsState>(
      bloc: _bloc,
      builder: (context, current) {
        final ticker = CvmFinancialsBloc.normalize(widget.ticker);
        final state = current.ticker == ticker
            ? current
            : CvmFinancialsState(ticker: ticker, loading: true);
        final data = state.data;
        final loading = state.loading && data == null;
        final reported = data != null && data.source != 'reference'
            ? data
            : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x6,
          children: [
            CntSectionCard(
              embedded: true,
              title: 'Resultados (10 anos)',
              subtitle: data == null
                  ? 'Demonstrativos anuais · CVM'
                  : '${data.companyName} · demonstrativos anuais · CVM',
              child: switch (state) {
                _ when loading => _business(context, null),
                _ when state.failure != null && data == null => CntLoadFailure(
                  subject: 'os demonstrativos',
                  onRetry: () => _bloc.add(CvmTickerChanged(widget.ticker)),
                ),
                _ when data == null => CntEmptyState(
                  kind: CntEmptyKind.unavailable,
                  title: 'Sem histórico de resultados de $ticker',
                  message: 'A CVM não tem dados publicados para este código.',
                ),
                _ when reported == null => const CntNotice(
                  type: CntNoticeType.info,
                  message: 'Referência ilustrativa. Indicadores observados indisponíveis.',
                ),
                _ => _business(context, reported),
              },
            ),
            if (loading || reported != null)
              CntSectionCard(
                embedded: true,
                title: 'Qualidade',
                subtitle: switch (reported?.ratios.fiscalYear) {
                  final year? => 'Exercício de $year',
                  _ => null,
                },
                child: _quality(context, reported),
              ),
            ?before,
            if (loading || reported != null)
              CntSectionCard(
                embedded: true,
                title: 'Documentos',
                subtitle: 'CVM · abrem fora do app',
                child: reported == null
                    ? CntAreaSkeleton.custom(
                        label: 'Carregando documentos',
                        child: CntShapedSkeleton.table(columns: const [3, 1]),
                      )
                    : _documents(context, reported.documents),
              ),
          ],
        );
      },
    );
  }

  static String _percent(double? v) =>
      v == null ? CntFormat.missing : CntFormat.percent(v, decimals: 1);
  static String _billions(double? v) =>
      v == null ? CntFormat.missing : CntFormat.decimal(v);

  /// A data da resposta da API, igual para todos os números.
  static CntFreshness? _collected(CvmFinancialsEntity? data) {
    final at = DateTime.tryParse(data?.updatedAt ?? '');
    return at == null
        ? null
        : CntFreshness.delayed('CVM · atualizado em ${CntFormat.dateBr(at)}');
  }

  /// Os números do relatório, sem limite de bom ou ruim.
  Widget _quality(BuildContext context, CvmFinancialsEntity? data) {
    final ratios = data?.ratios;
    CntMetric metric(CntTerm term, double? value, {bool multiple = false}) =>
        CntMetric(
          term: term,
          tone: CntCardTone.inset,
          value: data == null
              ? null
              : value == null
              ? const Text(CntFormat.missing, semanticsLabel: 'sem dado')
              : Text(multiple ? CntFormat.multiple(value) : _percent(value)),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        CntStatStrip(
          minItemWidth: 136,
          children: [
            metric(CntTerm.retornoPatrimonio, ratios?.roePct),
            metric(CntTerm.retornoCapital, ratios?.roicPct),
            metric(CntTerm.margemLiquida, ratios?.netMarginPct),
            metric(
              CntTerm.dividaSobreEbitda,
              ratios?.netDebtToEbitda,
              multiple: true,
            ),
            metric(
              CntTerm.liquidezCorrente,
              ratios?.currentLiquidity,
              multiple: true,
            ),
          ],
        ),
        ?_collected(data),
      ],
    );
  }

  /// Nulo durante a primeira carga: rótulos e abas já ficam no lugar.
  Widget _business(BuildContext context, CvmFinancialsEntity? data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x5,
      children: [
        CntSmallMultiples(
          years: data == null ? const [] : businessYears(data),
          loading: data == null,
          freshness: _collected(data),
        ),
        CntUnderlineTabs<_CvmSubTab>.labels(
          selected: _tab,
          expand: true,
          onChanged: (next) => setState(() => _tab = next),
          items: const [
            (id: _CvmSubTab.dre, label: 'DRE'),
            (id: _CvmSubTab.balanco, label: 'Balanço'),
            (id: _CvmSubTab.dfc, label: 'Caixa'),
          ],
        ),
        if (data == null)
          CntAreaSkeleton.custom(
            label: 'Carregando demonstrativos',
            child: CntShapedSkeleton.table(columns: const [1, 2, 2, 2, 2]),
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
    return CntPagedList<CvmDocumentItemEntity>(
      items: documents,
      filterKey: widget.ticker,
      pageSize: 5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, doc, i) {
        // Sem endereço seguro, a linha é só conteúdo.
        final linked = _isSafeHttpUrl(doc.url);
        return CntDataRow(
          divider: i < documents.length - 1,
          onTap: linked ? () => openExternalArticle(context, doc.url!) : null,
          arrow: false,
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
      },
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
                              style: t.bodyStrong,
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
                                  child: cells(row.values, t.bodyStrong),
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
