import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/core/widgets/charts/cnt_allocation_donut_chart.dart';

/// Data point for [CntWealthEvolutionChart].
class WealthPoint {
  const WealthPoint({
    required this.label,
    required this.wealth,
    required this.invested,
    this.contribution,
  });

  final String label;
  final double? wealth;
  final double invested;

  /// Aporte do mês. Só aparece com `showContributions`.
  final double? contribution;
}

/// Data point for [CntBenchmarkReturnChart] (cumulative % returns).
class BenchmarkReturnPoint {
  const BenchmarkReturnPoint({
    required this.label,
    required this.personalPct,
    required this.cdiPct,
    required this.ipcaPct,
    required this.ibovPct,
    required this.ifixPct,
    required this.sp500Pct,
    this.additional = const {},
  });

  final String label;
  final double personalPct;
  final double cdiPct;
  final double ipcaPct;
  final double ibovPct;
  final double ifixPct;
  final double sp500Pct;
  final Map<BenchmarkSeriesKey, double> additional;
}

/// Benchmark series keys matching `PulsoView.tsx`.
enum BenchmarkSeriesKey {
  cdi('CDI'),
  ipca('IPCA'),
  ibov('IBOV', '^BVSP', 'BRL'),
  ifix('IFIX', 'IFIX', 'BRL'),
  sp500('S&P 500', '^GSPC', 'USD'),
  nasdaq('Nasdaq Composite', '^IXIC', 'USD'),
  dow('Dow Jones', '^DJI', 'USD'),
  ftse('FTSE 100', '^FTSE', 'GBP'),
  nikkei('Nikkei 225', '^N225', 'JPY'),
  dax('DAX', '^GDAXI', 'EUR');

  const BenchmarkSeriesKey(this.label, [this.symbol, this.currency]);

  final String label;
  final String? symbol, currency;
  String get displayLabel => currency == null ? label : '$label · $currency';

  /// Com a preposição, para uma comparação: "acima do CDI".
  String get than => switch (this) {
    ftse ||
    cdi ||
    ipca ||
    ibov ||
    ifix ||
    sp500 ||
    dow ||
    nikkei ||
    dax => 'do $label',
    nasdaq => 'da $label',
  };

  Color colorFor(CntColors c) => c.benchmarkColor(name);

  /// O traço da série no gráfico e na legenda.
  List<int> get dash => CntChartTheme.benchmarkDash[name]!;

  double extract(BenchmarkReturnPoint p) => switch (this) {
    BenchmarkSeriesKey.cdi => p.cdiPct,
    BenchmarkSeriesKey.ipca => p.ipcaPct,
    BenchmarkSeriesKey.ibov => p.ibovPct,
    BenchmarkSeriesKey.ifix => p.ifixPct,
    BenchmarkSeriesKey.sp500 => p.sp500Pct,
    _ => p.additional[this] ?? double.nan,
  };
}

/// Quanto tenho e como cheguei até aqui. O maior valor ganha o nível do topo, e
/// mês sem saldo fica como lacuna.
class CntWealthEvolutionChart extends StatelessWidget {
  const CntWealthEvolutionChart({
    super.key,
    required this.data,
    required this.isMasked,
    this.height,
    this.showContributions = false,
    this.loading = false,
  });

  final List<WealthPoint> data;
  final bool isMasked;
  final double? height;

  /// Marca na base os meses com aporte, com o valor no tooltip.
  final bool showContributions;
  final bool loading;

  /// "2,7% abaixo do topo · R\$ 25,9 mil acima do investido".
  String? _note(CntHighWater? high, int i) {
    final wealth = data[i].wealth;
    if (wealth == null) return null;
    final below = high == null || i <= high.peak
        ? null
        : CntFormat.percent(high.below(wealth), decimals: 1);
    final gain = wealth - data[i].invested;
    final side = gain < 0 ? 'abaixo' : 'acima';
    return [
      if (below != null && below != '0,0%') '$below abaixo do topo',
      if (gain.abs() >= .005)
        isMasked
            ? 'Patrimônio $side do investido'
            : '${CntFormat.brlWords(gain.abs())} $side do investido',
    ].join(' · ');
  }

  bool _contributed(int i) => (data[i].contribution ?? 0) > 0;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final high = CntHighWater.of(data.length, (i) => data[i].wealth);
    return CntChartFrame(
      title: 'Evolução do patrimônio',
      change: CntReadingChange.neutral,
      height: height,
      loading: loading,
      labels: [for (final p in data) p.label],
      series: [
        CntSeries('Patrimônio', c.primary, (i) => data[i].wealth),
        CntSeries(
          'Valor investido',
          c.textTertiary,
          (i) => data[i].invested,
          legendLabel: 'Investido',
          dash: CntChartTheme.investedDash,
        ),
      ],
      note: (i) => i == null ? null : _note(high, i),
      marks: [
        if (high != null) CntTopMark(high),
        if (showContributions) CntBaseTicks(_contributed),
      ],
      details: !showContributions
          ? null
          : (i) => [
              if (_contributed(i))
                ('Aporte', AppFormatters.brl(data[i].contribution!)),
            ],
      missing: 'Indisponível',
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
    );
  }
}

/// Rentabilidade acumulada contra os índices escolhidos. A diferença para o
/// primeiro deles é a leitura principal. Até três índices têm cor distinta.
class CntBenchmarkReturnChart extends StatelessWidget {
  const CntBenchmarkReturnChart({
    super.key,
    required this.data,
    required this.activeBenchmarks,
    this.height,
    this.loading = false,
  });

  final List<BenchmarkReturnPoint> data;

  /// A ordem conta: a leitura compara com o primeiro.
  final Set<BenchmarkSeriesKey> activeBenchmarks;
  final double? height;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    bool known(BenchmarkSeriesKey key) =>
        data.any((point) => key.extract(point).isFinite);
    final base = activeBenchmarks.where(known).firstOrNull;
    return CntChartFrame(
      title: 'Rentabilidade da carteira',
      height: height,
      loading: loading,
      labels: [for (final p in data) p.label],
      series: [
        CntSeries(
          'Sua carteira',
          c.primary,
          (i) => data[i].personalPct,
          legendLabel: 'Carteira',
        ),
        for (final b in BenchmarkSeriesKey.values)
          if (activeBenchmarks.contains(b) && known(b))
            CntSeries(
              b.displayLabel,
              b.colorFor(c),
              (i) => b.extract(data[i]),
              legendLabel: b == BenchmarkSeriesKey.nasdaq
                  ? 'Nasdaq · USD'
                  : null,
              dash: b.dash,
            ),
      ],
      note: base == null
          ? null
          : (i) => i == null
                ? null
                : pointsApart(
                    data[i].personalPct,
                    base.extract(data[i]),
                    base.than,
                  ),
      readout: returnReadout(
        pct: data.lastOrNull?.personalPct,
        months: data.length,
        benchmarkPct: data.isEmpty ? null : base?.extract(data.last),
        than: base?.than ?? '',
      ),
      zeroBaseline: true,
      axisSuffix: '%',
      format: AppFormatters.percent,
      shortFormat: (v) => CntFormat.percent(v, decimals: 1, showPlusSign: true),
    );
  }
}

/// Asset Logo / Monogram Badge matching `CntAssetLogo` in `DesignSystem.tsx`.
/// Delegates to [CntAssetLogo] to display real company logos via `/api/market/logo/:ticker`
/// with automatic session caching and zero-flash styled monogram fallback.
/// Apelido de [CntAssetLogo], até a migração das telas.
class CntAssetMonogram extends StatelessWidget {
  const CntAssetMonogram({
    super.key,
    required this.ticker,
    this.brandCode = '',
    this.accentColor,
    this.size = CntSize.logoMd,
  });

  final String ticker;
  final String brandCode;
  final Color? accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CntAssetLogo(
      ticker: ticker,
      brandCode: brandCode,
      accentColor: accentColor,
      size: size,
    );
  }
}

// ---------------------------------------------------------------------------
// Bar & Stacked Bar Charts (Proventos & Meus ativos Raio-X)
// ---------------------------------------------------------------------------

/// Um mês de proventos.
class MonthlyDividendBarPoint {
  const MonthlyDividendBarPoint({
    required this.monthLabel,
    required this.received,
    required this.announced,
    required this.estimated,
    this.prevYear = 0,
    this.receivedByClass = const {},
    this.expectedByClass = const {},
  });

  final String monthLabel;
  final double received;
  final double announced;
  final double estimated;
  final double prevYear;

  /// Recebido e previsto por classe, com o nome da tabela de classes. Quando
  /// existem, as barras se dividem por classe, e não por situação.
  final Map<String, double> receivedByClass, expectedByClass;

  double get expected => announced + estimated;
  double get totalStack => received + expected;
}

/// Quanto recebi em cada mês e quanto ainda vem.
class CntStackedDividendsChart extends StatelessWidget {
  const CntStackedDividendsChart({
    super.key,
    required this.data,
    required this.isMasked,
    this.selectedMonthIndex,
    this.onMonthTapped,
    this.tapLabel,
    this.totalLabel,
    this.averageBrl,
    this.currentMonthIndex,
    this.height,
    this.loading = false,
  });

  /// Leads with the year's total until a month is chosen.
  final String? totalLabel;
  final List<MonthlyDividendBarPoint> data;
  final bool isMasked;
  final int? selectedMonthIndex;
  final ValueChanged<int?>? onMonthTapped;

  /// O que o toque faz, no tooltip: "Abrir extrato de março".
  final String Function(int index)? tapLabel;

  /// Média mensal do período, já calculada por quem chama.
  final double? averageBrl;

  /// Mês corrente, quando está no período.
  final int? currentMonthIndex;
  final double? height;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    bool some(double Function(MonthlyDividendBarPoint) read) =>
        data.any((p) => read(p) != 0);
    final classes = [
      for (final name in c.assetClass.keys)
        if (data.any(
          (p) =>
              p.receivedByClass.containsKey(name) ||
              p.expectedByClass.containsKey(name),
        ))
          name,
    ];
    final announced = some((p) => p.announced);
    final both = announced && some((p) => p.estimated);
    double sum(double Function(MonthlyDividendBarPoint) read) =>
        data.fold(0, (total, p) => total + read(p));
    String split(double received, double expected) =>
        '${CntFormat.brl(received)} recebidos · '
        '${CntFormat.brl(expected)} previstos';
    final average = averageBrl;
    return CntChartFrame(
      title: 'Proventos por mês',
      height: height,
      loading: loading,
      labels: [for (final p in data) p.monthLabel],
      kind: CntPlotKind.stacked,
      series: [
        if (classes.isEmpty) ...[
          CntSeries('Recebido', c.primary, (i) => data[i].received),
          if (some((p) => p.expected))
            CntSeries(
              both
                  ? 'Previsto'
                  : announced
                  ? 'Anunciado'
                  : 'Estimado',
              c.primary,
              (i) => data[i].expected,
              hatched: true,
            ),
        ] else ...[
          for (final name in classes)
            CntSeries(
              name,
              c.assetClassColor(name),
              (i) => data[i].receivedByClass[name] ?? 0,
              pattern: CntChartTheme.classPattern[name]!,
            ),
          for (final name in classes)
            if (some((p) => p.expectedByClass[name] ?? 0))
              CntSeries(
                '$name, previsto',
                c.assetClassColor(name),
                (i) => data[i].expectedByClass[name] ?? 0,
                hatched: true,
              ),
        ],
      ],
      // Sem classes, a legenda já separa o recebido do previsto.
      note: classes.isEmpty || isMasked
          ? null
          : (i) => i == null
                ? split(sum((p) => p.received), sum((p) => p.expected))
                : split(data[i].received, data[i].expected),
      details: !both || classes.isNotEmpty
          ? null
          : (i) => [
              ('Anunciado', AppFormatters.brl(data[i].announced)),
              ('Estimado', AppFormatters.brl(data[i].estimated)),
            ],
      marks: [
        if (average != null && average > 0) CntLevelMark(average, 'Média'),
      ],
      currentIndex: currentMonthIndex,
      selected: selectedMonthIndex,
      totalLabel: totalLabel,
      onBarTap: onMonthTapped == null
          ? null
          : (i) => onMonthTapped!(selectedMonthIndex == i ? null : i),
      barTapLabel: tapLabel,
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
    );
  }
}

/// Um ano de proventos, recebido por classe.
class AnnualDividendBarPoint {
  const AnnualDividendBarPoint({
    required this.yearLabel,
    required this.acoesBr,
    required this.fiis,
    required this.stocksEua,
    this.expected = 0,
    this.partial = false,
  });

  final String yearLabel;
  final double acoesBr;
  final double fiis;
  final double stocksEua;

  /// O que ainda deve entrar no ano corrente.
  final double expected;

  /// Ano em andamento.
  final bool partial;

  double get total => acoesBr + fiis + stocksEua;

  /// Crescimento sobre [previous], em porcento. O ano em andamento não se
  /// compara: mesmo com o anunciado, faltam meses, e pareceria uma queda.
  double? growthOver(AnnualDividendBarPoint previous) =>
      previous.partial || partial
      ? null
      : chartChange(previous.total, total)?.percent;
}

/// Proventos de cada ano, com o crescimento sobre o anterior. A divisão por
/// classe fica na frase da leitura.
class CntAnnualDividendsChart extends StatelessWidget {
  const CntAnnualDividendsChart({
    super.key,
    required this.data,
    required this.isMasked,
    this.height,
    this.otherLabel = 'Stocks EUA',
    this.loading = false,
  });

  final List<AnnualDividendBarPoint> data;
  final bool isMasked;
  final double? height;
  final String otherLabel;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: 'Proventos por ano',
      height: height,
      loading: loading,
      labels: [for (final p in data) p.yearLabel],
      kind: CntPlotKind.stacked,
      series: [
        CntSeries('Recebido', c.primary, (i) => data[i].total),
        if (data.any((p) => p.expected != 0))
          CntSeries(
            'Previsto',
            c.primary,
            (i) => data[i].expected,
            hatched: true,
          ),
      ],
      growth: (i) => i == 0 ? null : data[i].growthOver(data[i - 1]),
      note: isMasked
          ? null
          : (i) => i == null
                ? null
                : [
                    for (final (name, value) in [
                      ('Ações BR', data[i].acoesBr),
                      ('FIIs', data[i].fiis),
                      (otherLabel, data[i].stocksEua),
                    ])
                      if (value != 0) '$name ${CntFormat.brl(value)}',
                  ].join(' · '),
      currentIndex: switch (data.indexWhere((p) => p.partial)) {
        -1 => null,
        final i => i,
      },
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
    );
  }
}

/// O mesmo mês em dois anos. O de comparação tem a mesma cor, vazada.
class CntMonthlyComparisonBarChart extends StatelessWidget {
  final String previousLabel, currentLabel;
  const CntMonthlyComparisonBarChart({
    this.previousLabel = "Período anterior",
    this.currentLabel = "Período atual",
    super.key,
    required this.data,
    required this.isMasked,
    this.height,
    this.loading = false,
  });

  final List<MonthlyDividendBarPoint> data;
  final bool isMasked;
  final double? height;
  final bool loading;

  /// "R\$ 120,00 acima de 2025".
  String? _note(int i) {
    final gap = data[i].received - data[i].prevYear;
    if (gap.abs() < .005) return 'Igual a $previousLabel';
    return '${CntFormat.brl(gap.abs())} ${gap > 0 ? 'acima' : 'abaixo'} '
        'de $previousLabel';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: 'Proventos por mês, em dois períodos',
      height: height,
      loading: loading,
      labels: [for (final p in data) p.monthLabel],
      kind: CntPlotKind.columns,
      primaryIndex: 1,
      barMaxWidth: CntChartTheme.barMaxWidthPaired,
      series: [
        CntSeries(
          previousLabel,
          c.primary,
          (i) => data[i].prevYear,
          fill: CntChartTheme.comparedFill,
        ),
        CntSeries(currentLabel, c.primary, (i) => data[i].received),
      ],
      note: isMasked ? null : (i) => i == null ? null : _note(i),
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
    );
  }
}

/// Cor de uma série sem significado próprio, como um ativo comparado: a ordem é
/// a da tabela de classes e começa na cor da marca.
Color _ordered(CntColors c, int i) =>
    i == 0 ? c.primary : c.assetClass.values.elementAt(i);

CntAreaPattern _orderedPattern(int i) =>
    CntChartTheme.classPattern.values.elementAt(i);

/// Bar item for [CntFundamentalsBarChart] (DRE 5y / DPA 5y in Raio-X).
class FundamentalBarItem {
  const FundamentalBarItem({
    required this.label,
    required this.primaryValue,
    this.secondaryValue,
  });

  final String label;
  final double primaryValue;
  final double? secondaryValue;
}

/// Um indicador em vários ativos, na ordem deles. Nulo é "sem dado".
typedef FundamentalIndicator = ({String label, List<double?> values});

/// Indicadores de empresa. O construtor comum mostra uma série por período, com
/// a segunda, da mesma unidade, em linha. [CntFundamentalsBarChart.compare]
/// agrupa por indicador, com uma cor por ativo.
class CntFundamentalsBarChart extends StatelessWidget {
  const CntFundamentalsBarChart({
    super.key,
    required this.data,
    required this.primaryLabel,
    this.secondaryLabel,
    this.valueSuffix = '',
    this.height,
    this.loading = false,
  }) : assets = const [],
       indicators = const [];

  const CntFundamentalsBarChart.compare({
    super.key,
    required this.assets,
    required this.indicators,
    this.valueSuffix = '',
    this.height,
    this.loading = false,
  }) : data = const [],
       primaryLabel = '',
       secondaryLabel = null;

  static const maxAssets = 4;

  final List<FundamentalBarItem> data;
  final String primaryLabel;
  final String? secondaryLabel;
  final List<String> assets;
  final List<FundamentalIndicator> indicators;
  final String valueSuffix;
  final double? height;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final compare = assets.isNotEmpty;
    assert(assets.length <= maxAssets, 'até $maxAssets ativos');
    return CntChartFrame(
      title: compare ? 'Indicadores comparados' : '$primaryLabel por período',
      height: height,
      loading: loading,
      labels: compare
          ? [for (final item in indicators) item.label]
          : [for (final p in data) p.label],
      kind: CntPlotKind.columns,
      series: compare
          ? [
              for (final (j, asset) in assets.indexed)
                CntSeries(
                  asset,
                  _ordered(c, j),
                  (i) => indicators[i].values.elementAtOrNull(j),
                  pattern: _orderedPattern(j),
                ),
            ]
          : [
              CntSeries(primaryLabel, c.primary, (i) => data[i].primaryValue),
              if (secondaryLabel != null)
                CntSeries(
                  secondaryLabel!,
                  _ordered(c, 1),
                  (i) => data[i].secondaryValue,
                  form: CntSeriesForm.line,
                ),
            ],
      missingMark: 's/d',
      axisSuffix: valueSuffix,
      format: (v) => _reading(v, valueSuffix),
    );
  }
}

// ---------------------------------------------------------------------------
// Focus BCB Curve & FIRE Projection Charts
// ---------------------------------------------------------------------------

/// Point for [CntFocusHistoryChart] (Focus BCB weekly expectations).
class FocusHistoryPoint {
  const FocusHistoryPoint({
    required this.label,
    required this.value2026,
    required this.value2027,
    this.value2028,
    this.value2029,
  });

  final String label;
  final double value2026;
  final double value2027;
  final double? value2028;
  final double? value2029;
}

/// Faixa aceita de um indicador, como a meta de inflação.
typedef CntTargetRange = ({double low, double high});

/// Como a mediana do Focus mudou, semana a semana. O ano em foco tem a cor da
/// marca.
class CntFocusHistoryChart extends StatelessWidget {
  const CntFocusHistoryChart({
    super.key,
    required this.data,
    required this.unitSuffix,
    this.height = defaultHeight,
    this.focusYear = 2026,
    this.target,
    this.loading = false,
  });

  static const defaultHeight = 240.0;

  final List<FocusHistoryPoint> data;
  final String unitSuffix;
  final double height;
  final int focusYear;

  /// Só quando o indicador tem meta, como o IPCA.
  final CntTargetRange? target;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final years = [
      (2026, (FocusHistoryPoint p) => p.value2026 as double?),
      (2027, (FocusHistoryPoint p) => p.value2027 as double?),
      if (data.any((p) => p.value2028 != null))
        (2028, (FocusHistoryPoint p) => p.value2028),
      if (data.any((p) => p.value2029 != null))
        (2029, (FocusHistoryPoint p) => p.value2029),
    ];
    final lead = years.indexWhere((year) => year.$1 == focusYear);
    final primary = lead < 0 ? 0 : lead;
    // O ano em foco fica com a marca. Os outros seguem a ordem das classes.
    int rank(int i) => i == primary
        ? 0
        : i < primary
        ? i + 1
        : i;
    return CntChartFrame(
      title: 'Expectativas do Focus',
      onePointMessage: 'O gráfico aparece a partir da segunda semana',
      height: height,
      loading: loading,
      labels: [for (final p in data) p.label],
      primaryIndex: primary,
      series: [
        for (final (i, (year, read)) in years.indexed)
          CntSeries(
            '$year',
            _ordered(c, rank(i)),
            (at) => read(data[at]),
            showPoints: i == primary,
            dash: i == primary
                ? null
                : CntChartTheme.classDash.values.elementAt(rank(i) - 1),
          ),
      ],
      marks: [
        if (target case (:final low, :final high))
          CntZoneMark(low: low, high: high, label: 'Meta'),
      ],
      axisSuffix: unitSuffix,
      format: (v) => _reading(v, unitSuffix),
    );
  }
}

/// Point for [CntFireProjectionChart].
class FireChartPoint {
  const FireChartPoint({
    required this.yearLabel,
    required this.baseBrl,
    required this.conservativeBrl,
    required this.optimisticBrl,
  });

  final String yearLabel;
  final double baseBrl;
  final double conservativeBrl;
  final double optimisticBrl;
}

/// Quando chego lá. Tudo é projeção: a base é tracejada, e os outros cenários
/// formam uma faixa em volta dela.
class CntFireProjectionChart extends StatelessWidget {
  const CntFireProjectionChart({
    super.key,
    required this.data,
    required this.fireTargetBrl,
    required this.isMasked,
    required this.showScenarios,
    this.currentAge,
    this.height,
    this.loading = false,
  });

  final List<FireChartPoint> data;
  final double fireTargetBrl;
  final bool isMasked;
  final bool showScenarios;

  /// Idade no primeiro ponto, com um ponto por ano. Completa o rótulo da
  /// chegada: "2041 · aos 52 anos".
  final int? currentAge;
  final double? height;
  final bool loading;

  ({int index, double at})? _reach() =>
      chartCrossing(data.length, (i) => data[i].baseBrl, fireTargetBrl);

  CntReadout? _readout() {
    final reach = _reach();
    final last = int.tryParse(data.lastOrNull?.yearLabel ?? '');
    if (last == null) return null;
    return projectionReadout(
      year: reach == null ? null : int.tryParse(data[reach.index].yearLabel),
      lastYear: last,
      age: switch (currentAge) {
        final age? when reach != null => age + reach.index,
        _ => null,
      },
      reached: reach?.index == 0,
      masked: isMasked,
    );
  }

  /// Onde a base alcança a meta e o que se lê ali.
  CntArrivalMark _arrival() {
    final reach = _reach();
    final age = currentAge;
    return CntArrivalMark(
      // Quem já passou da meta parte de onde está.
      value: reach?.index == 0 ? data.first.baseBrl : fireTargetBrl,
      at: reach?.at,
      label: reach == null
          ? 'Depois de ${data.last.yearLabel}'
          : reach.index == 0
          ? 'Meta já alcançada'
          : [
              data[reach.index].yearLabel,
              if (age != null) 'aos ${age + reach.index} anos',
            ].join(' · '),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: 'Projeção do patrimônio',
      onePointMessage: 'O gráfico aparece a partir do segundo ano',
      height: height,
      loading: loading,
      labels: [for (final p in data) p.yearLabel],
      series: [
        CntSeries(
          'Base',
          c.primary,
          (i) => data[i].baseBrl,
          dash: CntChartTheme.projectionDash,
        ),
        if (showScenarios) ...[
          CntSeries(
            'Otimista',
            c.primary,
            (i) => data[i].optimisticBrl,
            form: CntSeriesForm.band,
          ),
          CntSeries(
            'Conservador',
            c.primary,
            (i) => data[i].conservativeBrl,
            form: CntSeriesForm.band,
          ),
        ],
        CntSeries(
          'Valor necessário',
          c.textSecondary,
          (_) => fireTargetBrl,
          legendLabel: 'Meta',
          dash: const [9, 4],
          reference: true,
        ),
      ],
      readout: _readout(),
      // A tela da projeção já abre com a chegada em destaque.
      showReadout: false,
      marks: [const CntStartMark('Hoje'), if (data.length > 1) _arrival()],
      zeroBaseline: true,
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
    );
  }
}

String _reading(double value, String unit) =>
    '${CntFormat.decimal(value)}$unit';

/// Annualized spot rates by term. Labels are supplied by the market feed.
typedef CntYieldPoint = ({
  String label,
  double pre,
  double real,
  double implied,
});

/// Taxa por prazo. Com [weekAgo] ou [monthAgo], a curva prefixada de hoje contra
/// as anteriores. Sem elas, prefixado, juro real e inflação implícita.
class CntYieldCurveChart extends StatelessWidget {
  const CntYieldCurveChart({
    super.key,
    required this.data,
    this.weekAgo,
    this.monthAgo,
    this.height,
    this.loading = false,
  });
  final List<CntYieldPoint> data;

  /// Taxas prefixadas de antes, uma por prazo de [data].
  final List<double?>? weekAgo, monthAgo;
  final double? height;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final past = [
      (weekAgo, 'Há 1 semana', 'de 1 semana atrás', CntChartTheme.weekAgoDash),
      (monthAgo, 'Há 1 mês', 'de 1 mês atrás', CntChartTheme.monthAgoDash),
    ].where((curve) => curve.$1 != null).toList();
    return CntChartFrame(
      title: 'Curva de juros',
      height: height,
      loading: loading,
      onePointMessage: 'A curva precisa de pelo menos dois prazos',
      labels: [
        for (final row in data)
          switch (row.label.split(' · ')) {
            [final term, ...final rest] => [
              tenorLabel(term),
              ...rest,
            ].join(' · '),
            _ => row.label,
          },
      ],
      series: [
        CntSeries(
          past.isEmpty ? 'Pré · % a.a.' : 'Hoje',
          c.primary,
          (i) => data[i].pre,
          showPoints: true,
        ),
        for (final (rates, name, _, dash) in past)
          CntSeries(
            name,
            c.textSecondary,
            (i) => rates!.elementAtOrNull(i),
            dash: dash,
          ),
        if (past.isEmpty) ...[
          CntSeries(
            'IPCA+ · % a.a.',
            _ordered(c, 1),
            (i) => data[i].real,
            legendLabel: 'IPCA+',
            dash: CntChartTheme.weekAgoDash,
          ),
          CntSeries(
            'Inflação implícita',
            _ordered(c, 2),
            (i) => data[i].implied,
            legendLabel: 'Implícita',
            dash: CntChartTheme.monthAgoDash,
          ),
        ],
      ],
      note: past.isEmpty
          ? null
          : (i) => i == null
                ? null
                : pointsApart(
                    data[i].pre,
                    past.first.$1!.elementAtOrNull(i),
                    past.first.$3,
                  ),
      axisSuffix: '%',
      format: (v) => _reading(v, '%'),
    );
  }
}

typedef CntFlowPoint = ({
  String date,
  double foreign,
  double institutional,
  double individual,
});

/// Entrada e saída por tipo de investidor, em milhões de reais. Entrar não é
/// ganho: a cor diz quem, e a posição, a direção.
class CntInvestorFlowChart extends StatelessWidget {
  const CntInvestorFlowChart({
    required this.data,
    this.showAccumulated = false,
    this.height,
    this.loading = false,
    super.key,
  });
  final List<CntFlowPoint> data;

  /// Soma corrente dos estrangeiros, em linha sobre as barras.
  final bool showAccumulated;
  final double? height;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final total = showAccumulated
        ? runningTotal([for (final row in data) row.foreign])
        : const <double>[];
    return CntChartFrame(
      title: 'Fluxo de investidores',
      height: height,
      loading: loading,
      labels: [for (final row in data) row.date],
      kind: CntPlotKind.columns,
      series: [
        for (final (i, (name, read)) in [
          ('Estrangeiros', (CntFlowPoint row) => row.foreign),
          ('Institucionais', (CntFlowPoint row) => row.institutional),
          ('Pessoas físicas', (CntFlowPoint row) => row.individual),
        ].indexed)
          CntSeries(
            name,
            _ordered(c, i),
            (at) => read(data[at]),
            pattern: _orderedPattern(i),
          ),
        if (showAccumulated)
          CntSeries(
            'Acumulado dos estrangeiros',
            c.textSecondary,
            (i) => total[i],
            legendLabel: 'Acumulado',
            form: CntSeriesForm.line,
          ),
      ],
      format: (v) => _money(v),
    );
  }

  static String _money(double value) =>
      '${value < 0 ? CntFormat.minus : ''}R\$ '
      '${CntFormat.decimal(value.abs())} mi';
}
