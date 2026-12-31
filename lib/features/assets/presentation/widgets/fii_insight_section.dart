import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/reading_reasons.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/fii_insight_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// O encaixe da seção de fundo imobiliário no Raio-X, logo depois de "Valuation".
/// O Raio-X só o chama quando a classe é FII. Nulo, não ocupa espaço.
Widget? fiiInsightSlot(String ticker) =>
    ScreenFactory.loadFiiInsight() == null ? null : const FiiInsightSection();

/// Envolve as abas do Raio-X. O bloco da leitura vive aqui, com a tela, e a volta
/// a uma aba não busca tudo de novo. [ticker] é nulo fora de FII.
Widget fiiInsightScope({required String? ticker, required Widget child}) {
  final load = ticker == null ? null : ScreenFactory.loadFiiInsight();
  return load == null
      ? child
      : FiiInsightScope(ticker: ticker!, load: load, child: child);
}

/// O dono do bloco. A leitura só começa quando a seção aparece.
class FiiInsightScope extends StatelessWidget {
  FiiInsightScope({
    required this.ticker,
    required this.load,
    required this.child,
  }) : super(key: ValueKey(ticker));

  final String ticker;
  final LoadFiiInsight load;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => FiiInsightBloc(load)..add(FiiInsightRequested(ticker)),
    child: child,
  );
}

/// Indicadores, P/VP e DY, vacância, imóveis e alocação de um fundo imobiliário.
/// Tudo é do fundo, e portanto público: nada some com os valores ocultos.
class FiiInsightSection extends StatelessWidget {
  const FiiInsightSection({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<FiiInsightBloc, FiiInsightState>(
    builder: (context, state) {
      final data = state.data;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x6,
        children: [
          if (state.failure != null)
            CntSectionCard(
              embedded: true,
              title: 'Indicadores',
              child: CntLoadFailure(
                subject: 'os dados do fundo',
                onRetry: () => context.read<FiiInsightBloc>().add(
                  FiiInsightRequested(state.ticker),
                ),
              ),
            )
          else if (state.gap case final gap?)
            CntSectionCard(
              embedded: true,
              title: 'Indicadores',
              child: CntEmptyState(
                kind: CntEmptyKind.unavailable,
                title: 'Sem indicadores deste fundo',
                message: switch (gap) {
                  ReadingGap.notAvailable =>
                    'A fonte não tem os dados deste fundo agora.',
                  ReadingGap.notApplicable =>
                    'Estes dados só existem para fundos imobiliários.',
                },
              ),
            )
          else ...[
            _Indicators(data),
            _History(data?.history),
            if (data != null) ...[
              // Quem decide é a lista de imóveis, e não o tipo do fundo.
              if (!data.hasNoProperties) ...[_Vacancy(data), _Properties(data)],
              _Allocation(data.allocations),
            ],
          ],
        ],
      );
    },
  );
}

String? _reference(DateTime? at) =>
    at == null ? null : 'Referência: ${CntFormat.month(at)}';

String _percent(double? value) =>
    value == null ? CntFormat.missing : CntFormat.percent(value, decimals: 1);

String _spoken(String text) => text == CntFormat.missing ? 'sem dado' : text;

bool _phone(BuildContext context) =>
    MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;

/// Indicador do fundo. Ausente é travessão, com o motivo na ajuda do termo.
CntMetric _metric(
  CntTerm term,
  double? value,
  Widget Function(double value) show, {
  String? label,
  String? caption,
  bool loading = false,
}) => CntMetric(
  label: label,
  term: term,
  value: loading
      ? null
      : value == null
      ? const Text(CntFormat.missing, semanticsLabel: 'sem dado')
      : show(value),
  helpDetail: loading || value != null
      ? null
      : readingReasonLabel('not_available'),
  caption: caption == null ? null : Text(caption),
);

class _Indicators extends StatelessWidget {
  const _Indicators(this.data);

  /// Nulo durante a carga: os nomes já ficam no lugar.
  final FiiInsight? data;

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    CntMetric metric(
      CntTerm term,
      FiiIndicator key,
      Widget Function(double value) show,
    ) => _metric(term, data?.indicators[key], show, loading: data == null);
    return CntSectionCard(
      embedded: true,
      title: 'Indicadores',
      subtitle: _reference(data?.asOfDate),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          CntStatStrip(
            minItemWidth: 140,
            maxItemWidth: CntStatStrip.itemMax,
            children: [
              metric(
                CntTerm.precoPatrimonio,
                FiiIndicator.pvp,
                (value) => Text(CntFormat.multiple(value)),
              ),
              metric(
                CntTerm.rendimento12m,
                FiiIndicator.dividendYield12mPct,
                (value) => Text(_percent(value)),
              ),
              metric(
                CntTerm.patrimonioPorCota,
                FiiIndicator.navPerShare,
                (value) => CntAmount(value, masked: false),
              ),
              metric(
                CntTerm.patrimonioFundo,
                FiiIndicator.equityBn,
                (value) => CntAmount(value * 1e9, compact: true, masked: false),
              ),
              metric(
                CntTerm.cotistas,
                FiiIndicator.totalInvestors,
                (value) => Text(CntFormat.decimal(value, decimals: 0)),
              ),
            ],
          ),
          if (data != null)
            CntFreshness.delayed(
              'Coletado em ${CntFormat.dateBr(data.fetchedAt)} · ${data.source}',
            ),
        ],
      ),
    );
  }
}

/// Um ponto da linha do tempo. Sem valor, é lacuna.
typedef FiiTick<T> = ({String label, T? value});

/// Os pontos em intervalos iguais de [step] meses. O período que a fonte pulou
/// entra vazio, para a linha se interromper em vez de encurtar o tempo.
List<FiiTick<T>> fiiTimeline<T>(
  List<({DateTime at, T value})> points, {
  int step = 1,
}) {
  int slot(DateTime at) => (at.year * 12 + at.month - 1) ~/ step;
  final known = {for (final point in points) slot(point.at): point};
  if (known.isEmpty) return const [];
  return [
    for (var at = slot(points.first.at); at <= slot(points.last.at); at++)
      (
        label: CntFormat.month(known[at]?.at ?? DateTime(0, at * step + step)),
        value: known[at]?.value,
      ),
  ];
}

enum _Period {
  year(12, '1 ano'),
  threeYears(36, '3 anos'),
  fiveYears(60, '5 anos');

  const _Period(this.months, this.label);
  final int months;
  final String label;
}

class _History extends StatefulWidget {
  const _History(this.months);

  /// Nulo durante a carga.
  final List<FiiMonth>? months;

  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> {
  _Period _period = _Period.fiveYears;

  @override
  Widget build(BuildContext context) {
    final months = widget.months;
    final empty = months != null && months.isEmpty;
    final all = fiiTimeline([
      for (final month in months ?? const <FiiMonth>[])
        (at: month.referenceDate, value: month),
    ]);
    final shown = all.length <= _period.months
        ? all
        : all.sublist(all.length - _period.months);
    // Unidades diferentes não dividem o eixo: são duas linhas alinhadas.
    Widget chart(CntTerm term, double? Function(FiiMonth month) read) => _Line(
      name: term.label,
      by: 'mês',
      labels: [for (final tick in shown) tick.label],
      value: (i) => switch (shown[i].value) {
        final month? => read(month),
        null => null,
      },
      suffix: term == CntTerm.rendimento12m ? '%' : 'x',
      format: term == CntTerm.rendimento12m ? _percent : CntFormat.multiple,
      loading: months == null,
    );
    return CntSectionCard(
      embedded: true,
      title: 'P/VP e DY',
      subtitle: _reference(months?.lastOrNull?.referenceDate),
      minInlineWidth: 420,
      action: empty
          ? null
          : CntChartTabs<_Period>(
              items: [
                for (final period in _Period.values)
                  (id: period, label: period.label),
              ],
              selected: _period,
              onChanged: (period) => setState(() => _period = period),
            ),
      child: empty
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem histórico de P/VP e DY',
            )
          : CntFlowGrid(
              minItemWidth: 300,
              maxColumns: 2,
              children: [
                chart(CntTerm.precoPatrimonio, (month) => month.pvp),
                chart(
                  CntTerm.rendimento12m,
                  (month) => month.dividendYield12mPct,
                ),
              ],
            ),
    );
  }
}

/// Uma linha do fundo. O nome, o último valor e a leitura em frase são do próprio
/// gráfico.
class _Line extends StatelessWidget {
  const _Line({
    required this.name,
    required this.by,
    required this.labels,
    required this.value,
    required this.suffix,
    required this.format,
    this.loading = false,
  });

  /// [by] é o intervalo entre os pontos: mês ou trimestre.
  final String name, by, suffix;
  final List<String> labels;
  final double? Function(int index) value;
  final String Function(double value) format;
  final bool loading;

  @override
  Widget build(BuildContext context) => CntChartFrame(
    title: '$name por $by',
    labels: labels,
    series: [CntSeries(name, context.cnt.primary, value)],
    axisSuffix: suffix,
    format: format,
    onePointMessage: 'O gráfico aparece a partir do segundo $by',
    loading: loading,
  );
}

class _Vacancy extends StatelessWidget {
  const _Vacancy(this.data);

  final FiiInsight data;

  @override
  Widget build(BuildContext context) {
    final vacancy = data.vacancy;
    final quarters = fiiTimeline([
      for (final point in data.vacancyHistory)
        (at: point.referenceDate, value: point.vacancyPct),
    ], step: 3);
    return CntSectionCard(
      embedded: true,
      title: CntTerm.vacanciaFisica.label,
      subtitle: _reference(vacancy?.referenceDate),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x5,
        children: [
          CntStatStrip(
            maxItemWidth: CntStatStrip.itemMax,
            children: [
              _metric(
                CntTerm.vacanciaFisica,
                vacancy?.vacancyPct,
                (value) => Text(_percent(value)),
                label: 'Atual',
                caption: 'Ponderada pela área',
              ),
              _metric(
                CntTerm.vacanciaFisica,
                vacancy?.averageVacancyPct,
                (value) => Text(_percent(value)),
                label: 'Média',
                caption: 'Média simples dos imóveis',
              ),
            ],
          ),
          if (quarters.every((quarter) => quarter.value == null))
            const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem histórico de vacância',
            )
          else
            _Line(
              name: CntTerm.vacanciaFisica.label,
              by: 'trimestre',
              labels: [for (final quarter in quarters) quarter.label],
              value: (i) => quarters[i].value,
              suffix: '%',
              format: _percent,
            ),
        ],
      ),
    );
  }
}

class _Properties extends StatelessWidget {
  const _Properties(this.data);

  final FiiInsight data;

  static const _preview = 10;

  void _all(BuildContext context) {
    final rows = data.properties, total = data.vacancy?.propertyCount ?? 0;
    showCntRightDrawer<void>(
      context: context,
      title: 'Imóveis de ${data.ticker}',
      subtitle: [
        total > rows.length
            ? '${rows.length} de $total imóveis'
            : CntFormat.plural(rows.length, 'imóvel', 'imóveis'),
        ?_reference(data.vacancy?.referenceDate),
      ].join(' · '),
      closeLabel: 'Fechar imóveis',
      size: CntPanelSize.lg,
      // A API entrega no máximo 50.
      body: _PropertyTable(rows),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = data.properties, phone = _phone(context);
    return CntSectionCard(
      embedded: true,
      title: 'Imóveis',
      subtitle: _reference(data.vacancy?.referenceDate),
      collapsible: phone,
      initiallyExpanded: !phone,
      rememberAs: 'fii-imoveis',
      minInlineWidth: 280,
      action: rows.isEmpty
          ? null
          : CntIconButton(
              tooltip: 'Entenda as colunas',
              icon: LucideIcons.circleQuestionMark,
              onPressed: () => showCntTermsHelp(context, 'Imóveis', const [
                CntTerm.vacanciaFisica,
                CntTerm.inadimplencia,
                CntTerm.pesoNaReceita,
              ]),
            ),
      footer: rows.length > _preview
          ? CntActionLink(label: 'Ver todos', onTap: () => _all(context))
          : null,
      child: rows.isEmpty
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem lista de imóveis na fonte',
            )
          : _PropertyTable(rows.take(_preview).toList(growable: false)),
    );
  }
}

/// Tabela onde as seis colunas cabem, e lista onde não cabem.
class _PropertyTable extends StatelessWidget {
  const _PropertyTable(this.rows);

  final List<FiiProperty> rows;

  static const _roomy = 600.0;

  static String _area(double? value) => value == null
      ? CntFormat.missing
      : '${CntFormat.decimal(value, decimals: 0)} m²';

  static Widget _cells(Widget name, Widget kind, List<Widget> numbers) => Row(
    spacing: CntSpace.x3,
    children: [
      Expanded(flex: 4, child: name),
      Expanded(flex: 3, child: kind),
      for (final number in numbers) Expanded(flex: 2, child: number),
    ],
  );

  Widget _row(BuildContext context, FiiProperty row, {required bool table}) {
    final t = context.cntText;
    final kind = row.propertyClass ?? CntFormat.missing;
    final numbers = [
      _area(row.areaM2),
      _percent(row.vacancyPct),
      _percent(row.delinquencyPct),
      _percent(row.revenueSharePct),
    ];
    final [area, vacancy, delinquency, share] = numbers;
    return Semantics(
      label: [
        row.name,
        'classe: ${_spoken(kind)}',
        'área: ${_spoken(area)}',
        '${CntTerm.vacanciaFisica.label}: ${_spoken(vacancy)}',
        '${CntTerm.inadimplencia.label}: ${_spoken(delinquency)}',
        '${CntTerm.pesoNaReceita.label}: ${_spoken(share)}',
      ].join(', '),
      excludeSemantics: true,
      child: CntDataRow(
        child: table
            ? _cells(
                Text(
                  row.name,
                  style: t.bodyStrong,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  kind,
                  style: t.caption.copyWith(color: context.cnt.textSecondary),
                ),
                [
                  for (final number in numbers)
                    Text(number, style: t.body, textAlign: TextAlign.end),
                ],
              )
            : CntRecord(
                title: Text(row.name),
                subtitle: Text(
                  [
                    if (row.propertyClass != null) kind,
                    if (row.areaM2 != null) area,
                    '${CntTerm.vacanciaFisica.label} $vacancy',
                    '${CntTerm.inadimplencia.label} $delinquency',
                  ].join(' · '),
                ),
                trailing: Text(share),
                minInlineWidth: 0,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final table =
          box.maxWidth >= MediaQuery.textScalerOf(context).scale(_roomy);
      Widget number(String text) => Text(text, textAlign: TextAlign.end);
      final header = CntTableHeader(
        child: table
            ? _cells(const Text('Imóvel'), const Text('Classe'), [
                number('Área'),
                number(CntTerm.vacanciaFisica.shortLabel),
                number(CntTerm.inadimplencia.shortLabel),
                number(CntTerm.pesoNaReceita.shortLabel),
              ])
            : Row(
                spacing: CntSpace.x3,
                children: [
                  const Expanded(child: Text('Imóvel')),
                  Expanded(child: number(CntTerm.pesoNaReceita.label)),
                ],
              ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          for (final row in rows) _row(context, row, table: table),
        ],
      );
    },
  );
}

/// O nome de cada classe. Um código novo da fonte não aparece na tela.
String _className(String code) => switch (code) {
  'real_estate' => 'Imóveis',
  'real_estate_company' => 'Sociedades imobiliárias',
  'cri' => 'CRI',
  'fii' => 'Cotas de FII',
  'equity' => 'Ações',
  'receivable' => 'Recebíveis',
  'repo' => 'Operações compromissadas',
  _ => 'Outros ativos',
};

class _Allocation extends StatelessWidget {
  const _Allocation(this.allocations);

  final FiiAllocations? allocations;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, phone = _phone(context);
    final items = [...?allocations?.items]
      ..sort((a, b) => (b.sharePct ?? -1).compareTo(a.sharePct ?? -1));
    final valued = items.any((item) => item.sharePct != null);
    final buildings = items.any(
      (item) => item.assetClass == 'real_estate' && item.sharePct == null,
    );
    return CntSectionCard(
      embedded: true,
      title: 'Alocação',
      subtitle: _reference(allocations?.referenceDate),
      collapsible: phone,
      initiallyExpanded: !phone,
      rememberAs: 'fii-alocacao',
      child: items.isEmpty
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem alocação na fonte',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x4,
              children: [
                for (final item in items)
                  Semantics(
                    label:
                        '${_className(item.assetClass)}: '
                        '${_spoken(_percent(item.sharePct))}',
                    excludeSemantics: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CntSpace.x1_5,
                      children: [
                        Row(
                          spacing: CntSpace.x3,
                          children: [
                            Expanded(
                              child: Text(
                                _className(item.assetClass),
                                style: t.body,
                              ),
                            ),
                            Text(_percent(item.sharePct), style: t.bodyStrong),
                          ],
                        ),
                        if (item.sharePct case final share?)
                          CntProgress.weight(
                            share,
                            max: 100,
                            text: _percent(share),
                          ),
                      ],
                    ),
                  ),
                if (valued || buildings)
                  CntReadingWidth(
                    child: Text(
                      [
                        if (valued)
                          'Percentual sobre os ativos com valor informado.',
                        if (buildings)
                          'A fonte não informa o valor dos imóveis.',
                      ].join(' '),
                      style: t.caption.copyWith(
                        color: context.cnt.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
