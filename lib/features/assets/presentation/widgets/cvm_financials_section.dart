import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/reading_reasons.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_payout_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_provenance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_sticky_edges.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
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

/// Os resultados da empresa, por exercício ou por trimestre, a qualidade e os
/// documentos. Só para códigos da B3.
class CvmFinancialsSection extends StatefulWidget {
  const CvmFinancialsSection({
    super.key,
    required this.ticker,
    this.bloc,
    this.createBloc = ScreenFactory.cvmFinancialsBloc,
    this.beforeDocuments,
    this.dividends = const [],
    this.builder,
  });

  /// Recebe as partes que a empresa tem agora, com os ids de [RaioXBlock], para
  /// quem as mostra entre outros blocos. Nulo, ficam uma sobre a outra.
  final Widget Function(Map<String, Widget> parts)? builder;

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
      return widget.builder?.call(const {}) ??
          before ??
          const SizedBox.shrink();
    }
    return BlocBuilder<CvmFinancialsBloc, CvmFinancialsState>(
      bloc: _bloc,
      builder: (context, current) {
        final ticker = CvmFinancialsBloc.normalize(widget.ticker);
        final state = current.ticker == ticker
            ? current
            : CvmFinancialsState(
                ticker: ticker,
                period: current.period,
                loading: true,
              );
        final data = state.data, period = state.period;
        final quarterly = period == StatementPeriod.quarterly;
        final loading = state.loading && data == null;
        final reported = data != null && data.source != 'reference'
            ? data
            : null;
        final documents = reported?.documents ?? const [];
        final parts = <String, Widget>{
          RaioXBlock.results: CntSectionCard(
            embedded: true,
            title: 'Resultados',
            subtitle: [
              if (data != null && data.companyName.isNotEmpty) data.companyName,
              quarterly
                  ? 'demonstrativos trimestrais'
                  : 'demonstrativos anuais',
              if (reported != null) _source(reported),
            ].join(' · '),
            minInlineWidth: 440,
            action: CntSegmentedTabs<StatementPeriod>(
              items: const [
                (id: StatementPeriod.annual, label: 'Anual'),
                (id: StatementPeriod.quarterly, label: 'Trimestral'),
              ],
              selected: period,
              onChanged: (next) => _bloc.add(CvmPeriodChanged(next)),
            ),
            child: switch (state) {
              _ when loading => _business(context, null, period),
              _ when state.failure != null && data == null => CntLoadFailure(
                subject: 'os demonstrativos',
                onRetry: () => _bloc.add(CvmTickerChanged(widget.ticker)),
              ),
              _ when data == null => CntEmptyState(
                kind: CntEmptyKind.unavailable,
                title: quarterly
                    ? 'Sem resultados trimestrais de $ticker'
                    : 'Sem histórico de resultados de $ticker',
                message: 'A fonte não tem demonstrações deste ativo.',
              ),
              _ when reported == null => const CntNotice(
                type: CntNoticeType.info,
                message: 'Referência ilustrativa. Indicadores observados indisponíveis.',
              ),
              _ => _business(context, reported, period),
            },
          ),
          if (loading || reported != null)
            RaioXBlock.quality: CntSectionCard(
              embedded: true,
              title: 'Qualidade',
              subtitle: switch (reported?.ratios) {
                CvmRatiosEntity(:final asOf?) =>
                  'Referência: ${CntFormat.month(asOf)}'
                      '${quarterly ? ' · 12 meses' : ''}',
                CvmRatiosEntity(:final fiscalYear?) =>
                  'Exercício de $fiscalYear',
                _ => null,
              },
              child: _quality(context, reported),
            ),
          // A fonte nova não traz documentos.
          if (documents.isNotEmpty)
            RaioXBlock.documents: CntSectionCard(
              embedded: true,
              title: 'Documentos',
              subtitle: 'CVM · abrem fora do app',
              child: _documents(context, documents),
            ),
        };
        final builder = widget.builder;
        if (builder != null) return builder(parts);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x6,
          children: [
            ?parts[RaioXBlock.results],
            ?parts[RaioXBlock.quality],
            ?before,
            ?parts[RaioXBlock.documents],
          ],
        );
      },
    );
  }

  static String _source(CvmFinancialsEntity data) =>
      data.source == 'brapi' ? 'BRAPI' : 'CVM';

  static String _percent(double? v) =>
      v == null ? CntFormat.missing : CntFormat.percent(v, decimals: 1);

  /// A data da resposta da API, igual para todos os números.
  static CntFreshness? _collected(
    CvmFinancialsEntity? data, {
    bool reference = false,
  }) {
    if (data == null) return null;
    final at = data.fetchedAt ?? DateTime.tryParse(data.updatedAt);
    final text = [
      if (reference)
        if (data.referenceDate case final end?)
          'Referência: ${CntFormat.month(end)}',
      if (at != null) ...[
        _source(data),
        'atualizado em ${CntFormat.dateBr(at)}',
      ],
    ].join(' · ');
    return text.isEmpty ? null : CntFreshness.delayed(text);
  }

  /// Os números do relatório, sem limite de bom ou ruim.
  Widget _quality(BuildContext context, CvmFinancialsEntity? data) {
    final ratios = data?.ratios;
    CntMetric metric(
      CntTerm term,
      String key,
      double? value, {
      bool multiple = false,
    }) => data != null && value == null
        ? CntMetric.withProvenance(
            term: term,
            tone: CntCardTone.inset,
            value: const Text(CntFormat.missing),
            origin: CntOrigin(
              status: CntOriginStatus.unavailable,
              reason: readingReasonLabel(
                data.ratios.reasons[key] ?? 'not_available',
              ),
              source: _source(data),
            ),
          )
        : CntMetric(
            term: term,
            tone: CntCardTone.inset,
            value: value == null
                ? null
                : Text(multiple ? CntFormat.multiple(value) : _percent(value)),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        CntStatStrip(
          minItemWidth: 136,
          children: [
            metric(CntTerm.retornoPatrimonio, 'roePct', ratios?.roePct),
            metric(CntTerm.retornoCapital, 'roicPct', ratios?.roicPct),
            metric(CntTerm.margemLiquida, 'netMarginPct', ratios?.netMarginPct),
            metric(
              CntTerm.margemEbitda,
              'ebitdaMarginPct',
              ratios?.ebitdaMarginPct,
            ),
            metric(
              CntTerm.dividaSobreEbitda,
              'netDebtToEbitda',
              ratios?.netDebtToEbitda,
              multiple: true,
            ),
            metric(
              CntTerm.liquidezCorrente,
              'currentLiquidity',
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
  Widget _business(
    BuildContext context,
    CvmFinancialsEntity? data,
    StatementPeriod period,
  ) {
    if (data?.ratios.reasons['amounts'] case final reason?) {
      return CntEmptyState(
        kind: CntEmptyKind.unavailable,
        title: 'Sem valores em reais',
        message: '${readingReasonLabel(reason)}.',
      );
    }
    final annual = period == StatementPeriod.annual;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x5,
      children: [
        _ResultsChart(
          points: data == null ? const [] : resultPoints(data, period),
          loading: data == null,
          freshness: _collected(data, reference: true),
        ),
        if (annual)
          CntSmallMultiples(
            years: data == null ? const [] : businessYears(data),
            loading: data == null,
          ),
        if (annual && data != null) ?_payout(data),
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
          _statement(data, period),
      ],
    );
  }

  /// Só no anual: o lucro por ação é o do exercício.
  Widget? _payout(CvmFinancialsEntity data) {
    final year = payoutYear(data, widget.dividends);
    if (year == null) return null;
    final reason = switch (year.gap) {
      null => null,
      PayoutGap.withheld => readingReasonLabel(data.ratios.reasons['epsBrl']!),
      PayoutGap.fiscalYear => 'O exercício não termina em dezembro, e o provento é somado por ano civil.',
      PayoutGap.noEarnings => 'Falta o lucro por ação do exercício.',
      PayoutGap.noDividends => 'Falta o provento por ação do mesmo ano.',
    };
    return CntPayoutBar(
      dividendsPerShare: year.dividends,
      earningsPerShare: year.earnings,
      origin: CntOrigin(
        status: reason == null
            ? CntOriginStatus.current
            : CntOriginStatus.unavailable,
        reason: reason,
        source: '${_source(data)} e perfil de mercado',
        period: 'Exercício de ${year.year}',
        formula: 'Proventos por ação ÷ lucro por ação',
      ),
    );
  }

  Widget _statement(CvmFinancialsEntity data, StatementPeriod period) {
    _Period at(int year, DateTime? end, DateTime? filed, String? kind) => (
      label: statementLabel(year, end, period),
      end: end,
      filed: filed,
      consolidation: kind,
    );
    switch (_tab) {
      case _CvmSubTab.dre:
        final rows = statementIncomes(data, period).reversed.toList();
        return _StatementTable(
          periods: [
            for (final r in rows)
              at(r.year, r.endDate, r.filingDate, r.consolidation),
          ],
          amounts: [
            ('Receita', [for (final r in rows) r.revenueBn]),
            ('EBITDA', [for (final r in rows) r.ebitdaBn]),
            ('Lucro líquido', [for (final r in rows) r.netIncomeBn]),
          ],
          rates: [
            (
              CntTerm.margemLiquida.label,
              [for (final r in rows) r.netMarginPct],
            ),
          ],
        );
      case _CvmSubTab.balanco:
        final rows = data.balances.reversed.toList();
        return _StatementTable(
          periods: [
            for (final r in rows)
              at(r.year, r.endDate, r.filingDate, r.consolidation),
          ],
          amounts: [
            ('Ativo total', [for (final r in rows) r.totalAssetsBn]),
            ('Caixa', [for (final r in rows) r.cashAndEquivalentsBn]),
            ('Dívida líquida', [for (final r in rows) r.netDebtBn]),
            ('Patrimônio', [for (final r in rows) r.equityBn]),
          ],
        );
      case _CvmSubTab.dfc:
        final rows = data.cashFlows.reversed.toList();
        return _StatementTable(
          periods: [
            for (final r in rows)
              at(r.year, r.endDate, r.filingDate, r.consolidation),
          ],
          amounts: [
            ('Operacional', [for (final r in rows) r.operatingCfBn]),
            ('Investimento', [for (final r in rows) r.investingCfBn]),
            ('Financiamento', [for (final r in rows) r.financingCfBn]),
            ('Caixa livre', [for (final r in rows) r.freeCashFlowBn]),
          ],
        );
    }
  }

  Widget _documents(
    BuildContext context,
    List<CvmDocumentItemEntity> documents,
  ) {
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

/// Receita e lucro por período, em barras. Sem entrada nem troca animada.
class _ResultsChart extends StatelessWidget {
  const _ResultsChart({
    required this.points,
    required this.loading,
    required this.freshness,
  });

  final List<ResultPoint> points;
  final bool loading;
  final Widget? freshness;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final last = points.lastOrNull;
    String say(double? value) =>
        value == null ? 'sem dado' : CntFormat.brlWords(value);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: RepaintBoundary(
        child: CntChartFrame(
          title: 'Receita e lucro líquido por período',
          kind: CntPlotKind.columns,
          loading: loading,
          labels: [for (final point in points) point.label],
          series: [
            CntSeries('Receita', c.primary, (i) => points[i].revenue),
            CntSeries(
              'Lucro líquido',
              c.info,
              (i) => points[i].netIncome,
              pattern: CntAreaPattern.diagonal,
            ),
          ],
          axisPrefix: r'R$ ',
          format: _rounded,
          shortFormat: CntFormat.brlCompact,
          missingMark: CntFormat.missing,
          readout: last == null
              ? null
              : CntReadout(
                  'Em ${last.label}, receita de ${say(last.revenue)} e lucro '
                  'líquido de ${say(last.netIncome)}.',
                ),
          showReadout: false,
          freshness: freshness,
        ),
      ),
    );
  }
}

/// O valor arredondado, como a fonte publica: "R\$ 76 bilhões". Sem centavos, o
/// quadro não o trata como quantia exata.
String _rounded(double value) => value.abs() < 1000
    ? 'R\$ ${CntFormat.decimal(value, decimals: 0)}'
    : CntFormat.brlWords(value);

typedef _Period = ({
  String label,
  DateTime? end,
  DateTime? filed,
  String? consolidation,
});
typedef _Line = (String name, List<double?> values);

/// Um período por coluna, do mais novo ao mais antigo. As contas ficam presas à
/// esquerda, os períodos ficam presos no alto e os números rolam de lado quando
/// não cabem.
class _StatementTable extends StatelessWidget {
  const _StatementTable({
    required this.periods,
    required this.amounts,
    this.rates = const [],
  });

  final List<_Period> periods;

  /// Em bilhões, como a API manda.
  final List<_Line> amounts;

  /// Em porcento.
  final List<_Line> rates;

  static const _name = 116.0, _column = 88.0;

  @override
  Widget build(BuildContext context) {
    if (periods.isEmpty) {
      return const CntEmptyState(
        kind: CntEmptyKind.unavailable,
        size: CntStateSize.inline,
        title: 'Sem registros para esta visão',
      );
    }
    final c = context.cnt, t = context.cntText;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    // Em bilhões, a empresa menor mostraria "0,00" onde há valor.
    final millions = amounts.every(
      (line) => line.$2.every((value) => (value ?? 0).abs() < 10),
    );
    String amount(double? value) => value == null
        ? CntFormat.missing
        : millions
        ? CntFormat.decimal(value * 1000, decimals: 1)
        : CntFormat.decimal(value);
    final lines = [
      for (final (name, values) in amounts)
        (name, [for (final value in values) amount(value)]),
      for (final (name, values) in rates)
        (
          name,
          [
            for (final value in values)
              _CvmFinancialsSectionState._percent(value),
          ],
        ),
    ];
    // A folga à direita é o lugar do realce do último período.
    Widget cells(List<Widget> children) => Padding(
      padding: const EdgeInsets.only(right: CntSpace.x2),
      child: Row(
        spacing: CntSpace.x2,
        children: [for (final child in children) Expanded(child: child)],
      ),
    );
    final heading = CntTableHeader.style(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Text(
          millions
              ? 'Valores em milhões de reais'
              : 'Valores em bilhões de reais',
          style: t.caption.copyWith(color: c.textSecondary),
        ),
        LayoutBuilder(
          builder: (context, box) {
            final names = (_name * scale).clamp(0.0, box.maxWidth / 2);
            final numbers = box.maxWidth - names;
            final needed = _column * scale * periods.length + CntSpace.x2;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: names,
                  child: CntStickyEdges(
                    background: c.card,
                    header: CntTableHeader(
                      child: Text('Período', style: heading, maxLines: 1),
                    ),
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (name, _) in lines)
                          CntDataRow(
                            child: Text(
                              name,
                              style: t.body,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                        header: CntTableHeader(
                          child: cells([
                            for (final period in periods)
                              _PeriodHeading(period),
                          ]),
                        ),
                        body: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (name, values) in lines)
                              CntDataRow(
                                child: cells([
                                  for (final (i, value) in values.indexed)
                                    Text(
                                      value,
                                      semanticsLabel:
                                          '$name, ${periods[i].label}: '
                                          '${value == CntFormat.missing ? 'sem dado' : value}',
                                      textAlign: TextAlign.end,
                                      style: t.bodyStrong,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ]),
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

/// O período no alto da coluna. Ao tocar, diz quando ele acabou e quando a
/// empresa o entregou. Sem as datas, é só texto.
class _PeriodHeading extends StatelessWidget {
  const _PeriodHeading(this.period);

  final _Period period;

  Widget _dates(BuildContext context, {bool title = false}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x2,
    children: [
      if (title)
        Semantics(
          header: true,
          child: Text(period.label, style: context.cntText.bodyStrong),
        ),
      if (period.end case final end?)
        CntKeyValue(label: 'Encerrado em', value: Text(CntFormat.dateBr(end))),
      CntKeyValue(
        label: 'Entregue em',
        value: Text(switch (period.filed) {
          final filed? => CntFormat.dateBr(filed),
          _ => 'Não informado',
        }),
      ),
      if (period.consolidation case final kind?)
        CntKeyValue(
          label: 'Demonstração',
          value: Text(kind == 'individual' ? 'Individual' : 'Consolidada'),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final text = Text(
      period.label,
      textAlign: TextAlign.end,
      style: CntTableHeader.style(context),
      maxLines: 1,
    );
    if (period.end == null && period.filed == null) return text;
    final compact = MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;
    return CntPopover(
      announce: true,
      content: (context) => _dates(context, title: true),
      builder: (context, node, toggle, _) => Semantics(
        button: true,
        hint: 'Mostra a data de entrega',
        child: CntPressable(
          haptic: CntHapticLevel.light,
          focusNode: node,
          focusInset: true,
          borderRadius: CntRadius.tags,
          bleed: const EdgeInsets.symmetric(horizontal: CntSpace.x2),
          onTap: () => compact
              ? showCntRightDrawer<void>(
                  context: context,
                  title: 'Período ${period.label}',
                  closeLabel: 'Fechar período',
                  body: Builder(builder: _dates),
                )
              : toggle(),
          child: SizedBox(
            height: CntTableHeader.heightOf(context),
            child: Align(alignment: Alignment.centerRight, child: text),
          ),
        ),
      ),
    );
  }
}
