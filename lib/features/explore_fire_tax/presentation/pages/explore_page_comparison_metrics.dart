part of 'explore_page.dart';

/// `R$ 233,10 bi`, a partir de bilhões. Duas casas, e não a única de
/// [CntFormat.brlCompact]. Abaixo de um bilhão, em milhões.
String exploreMarketCap(double billions) {
  final (value, unit) = billions.abs() >= .999995
      ? (billions, 'bi')
      : (billions * 1000, 'mi');
  return '${CntFormat.brl(value)}\u00A0$unit';
}

class _CompareMetricSpec {
  const _CompareMetricSpec({
    required this.group,
    required this.label,
    this.term,
    this.higherIsBetter,
    required this.extract,
    required this.format,
  });

  final String group;
  final String label;
  final CntTerm? term;
  final bool? higherIsBetter;
  final double? Function(ScreenerSecurityEntity) extract;
  final String Function(double) format;
}

/// Builds the table, highlights and chart from one snapshot of the comparison.
class _ComparisonMetrics {
  const _ComparisonMetrics({
    required this.rows,
    required this.filled,
    required this.total,
    required this.sameCurrency,
    required this.wins,
    required this.hasHighlights,
    required this.chart,
    required this.lead,
  });

  final List<ComparisonRow> rows;
  final int filled, total;
  final bool sameCurrency, hasHighlights;
  final Map<String, int> wins;

  /// DY e ROE de cada ativo. Nulo é "s/d" no gráfico.
  final List<FundamentalIndicator> chart;

  /// A frase da aba. Sem o DY de todos os escolhidos, não há o que afirmar.
  final CntReadout lead;

  factory _ComparisonMetrics.from(
    ComparisonState comparison, {
    required bool showMissing,
    required RemoteSettings settings,
  }) {
    final items = comparison.compareSecurities;
    double? roe(ScreenerSecurityEntity s) =>
        comparison.ratios[s.ticker]?.roePct ?? s.metric(ScreenerMetric.roe);
    final sameCurrency = items.map((s) => s.inDollar).toSet().length == 1;
    String money(double v) =>
        items.first.inDollar ? CntFormat.usd(v) : CntFormat.brl(v);
    final allMetrics = <_CompareMetricSpec>[
      _CompareMetricSpec(
        group: 'Mercado',
        label: 'Variação diária',
        extract: (s) => s.change,
        format: (v) => CntFormat.percent(v, showPlusSign: true),
      ),
      if (sameCurrency) ...[
        if (items.every(
          (s) =>
              s.assetClass == AssetClass.acoesBr ||
              s.assetClass == AssetClass.fiis ||
              s.assetClass == AssetClass.fundosListados,
        )) ...[
          _CompareMetricSpec(
            group: 'Mercado',
            label: 'Valor de mercado',
            term: CntTerm.valorMercado,
            extract: (s) => s.marketCapBi,
            format: exploreMarketCap,
          ),
          _CompareMetricSpec(
            group: 'Mercado',
            label: 'Liquidez',
            extract: (s) => s.dailyLiquidityM,
            format: (v) => CntFormat.brlCompact(v * 1e6),
          ),
          _CompareMetricSpec(
            group: 'Proventos',
            label: 'Último provento por papel',
            extract: (s) => s.lastDividendBrl,
            format: (v) => CntFormat.brl(v),
          ),
        ],
        _CompareMetricSpec(
          group: 'Mercado',
          label: 'Mínima em 52 semanas',
          extract: (s) => s.low52,
          format: money,
        ),
        _CompareMetricSpec(
          group: 'Mercado',
          label: 'Máxima em 52 semanas',
          extract: (s) => s.high52,
          format: money,
        ),
        _CompareMetricSpec(
          group: 'Valuation',
          label: 'LPA',
          extract: (s) => s.lpa,
          format: money,
        ),
        _CompareMetricSpec(
          group: 'Valuation',
          label: 'VPA',
          extract: (s) => s.vpa,
          format: money,
        ),
      ],
      _CompareMetricSpec(
        group: 'Eficiência',
        label: 'Margem EBITDA',
        extract: (s) => comparison.ratios[s.ticker]?.ebitdaMarginPct,
        format: CntFormat.percent,
      ),
      _CompareMetricSpec(
        group: 'Endividamento',
        label: 'Liquidez corrente',
        term: CntTerm.liquidezCorrente,
        extract: (s) => comparison.ratios[s.ticker]?.currentLiquidity,
        format: (v) => CntFormat.decimal(v),
      ),
      _CompareMetricSpec(
        group: 'Qualidade',
        label: 'Nota fundamentalista (0–100)',
        higherIsBetter: true,
        extract: (s) =>
            [
              ScreenerMetric.pl,
              ScreenerMetric.pvp,
              ScreenerMetric.dy,
              ScreenerMetric.roe,
            ].every((m) => s.metric(m) != null)
            ? s.fundamentalScore?.toDouble()
            : null,
        format: (v) => CntFormat.points(v),
      ),
      _CompareMetricSpec(
        group: 'Valuation',
        label:
            'Margem do preço-teto (Bazin, '
            '${CntFormat.quantity(settings.desiredDyPct)}%)',
        higherIsBetter: true,
        extract: (s) => s.bazinMarginPct(settings.desiredDyPct),
        format: (v) => CntFormat.percent(v, decimals: 1, showPlusSign: true),
      ),
      _CompareMetricSpec(
        group: 'Valuation',
        label: 'Margem do valor justo (Graham)',
        higherIsBetter: true,
        extract: (s) => s.grahamMarginPct(settings.grahamFactor),
        format: (v) => CntFormat.percent(v, decimals: 1, showPlusSign: true),
      ),
      _CompareMetricSpec(
        group: 'Valuation',
        label: 'P/L',
        term: CntTerm.precoLucro,
        higherIsBetter: false,
        extract: (s) => s.metric(ScreenerMetric.pl),
        format: (v) => CntFormat.multiple(v, decimals: 1),
      ),
      _CompareMetricSpec(
        group: 'Valuation',
        label: 'P/VP',
        term: CntTerm.precoPatrimonio,
        higherIsBetter: false,
        extract: (s) => s.metric(ScreenerMetric.pvp),
        format: (v) => CntFormat.multiple(v),
      ),
      _CompareMetricSpec(
        group: 'Valuation',
        label: 'EV/EBITDA',
        term: CntTerm.valorSobreEbitda,
        higherIsBetter: false,
        extract: (s) => s.evEbitda,
        format: (v) => CntFormat.multiple(v, decimals: 1),
      ),
      _CompareMetricSpec(
        group: 'Proventos',
        label: 'Dividend Yield (12m)',
        term: CntTerm.rendimento12m,
        higherIsBetter: true,
        extract: (s) => s.metric(ScreenerMetric.dy),
        format: CntFormat.percent,
      ),
      _CompareMetricSpec(
        group: 'Rentabilidade',
        label: 'ROE',
        term: CntTerm.retornoPatrimonio,
        higherIsBetter: true,
        extract: roe,
        format: (v) => CntFormat.percent(v, decimals: 1),
      ),
      _CompareMetricSpec(
        group: 'Rentabilidade',
        label: 'ROIC',
        term: CntTerm.retornoCapital,
        higherIsBetter: true,
        extract: (s) => s.roicPct ?? comparison.ratios[s.ticker]?.roicPct,
        format: (v) => CntFormat.percent(v, decimals: 1),
      ),
      _CompareMetricSpec(
        group: 'Eficiência',
        label: 'Margem líquida',
        term: CntTerm.margemLiquida,
        higherIsBetter: true,
        extract: (s) =>
            s.netMarginPct ?? comparison.ratios[s.ticker]?.netMarginPct,
        format: (v) => CntFormat.percent(v, decimals: 1),
      ),
      _CompareMetricSpec(
        group: 'Endividamento',
        label: 'Dív. líq./EBITDA',
        term: CntTerm.dividaSobreEbitda,
        higherIsBetter: false,
        extract: (s) =>
            s.debtEbitda ?? comparison.ratios[s.ticker]?.netDebtToEbitda,
        format: (v) => CntFormat.multiple(v),
      ),
      _CompareMetricSpec(
        group: 'Crescimento',
        label: 'CAGR receitas (5a)',
        higherIsBetter: true,
        extract: (s) =>
            s.cagrRev5yPct ?? comparison.ratios[s.ticker]?.cagrRevenue5yPct,
        format: (v) => CntFormat.percent(v, decimals: 1),
      ),
      _CompareMetricSpec(
        group: 'Crescimento',
        label: 'CAGR lucros (5a)',
        higherIsBetter: true,
        extract: (s) =>
            s.cagrNet5yPct ?? comparison.ratios[s.ticker]?.cagrNetIncome5yPct,
        format: (v) => CntFormat.percent(v, decimals: 1),
      ),
      _CompareMetricSpec(
        group: 'Risco',
        label: 'Volatilidade anual',
        higherIsBetter: false,
        extract: (s) => null,
        format: (v) => CntFormat.percent(v, decimals: 1),
      ),
      _CompareMetricSpec(
        group: 'Risco',
        label: 'Beta',
        higherIsBetter: false,
        extract: (s) => null,
        format: (v) => CntFormat.decimal(v, decimals: 2),
      ),
    ];

    final available = allMetrics
        .where((m) => items.any((item) => m.extract(item) != null))
        .toSet();
    final metrics = [
      ...available,
      if (showMissing) ...allMetrics.where((m) => !available.contains(m)),
    ];

    const fiscalLabels = {
      'ROE',
      'ROIC',
      'Margem líquida',
      'Dív. líq./EBITDA',
      'CAGR receitas (5a)',
      'CAGR lucros (5a)',
      'Margem EBITDA',
      'Liquidez corrente',
    };
    String? fiscalPeriod(String label, ScreenerSecurityEntity item) {
      final ratios = comparison.ratios[item.ticker];
      // A fiscal year from CVM does not date a separate catalog value.
      final fromCvm = switch (label) {
        'ROE' => ratios?.roePct != null,
        'ROIC' => item.roicPct == null && ratios?.roicPct != null,
        'Margem líquida' =>
          item.netMarginPct == null && ratios?.netMarginPct != null,
        'Dív. líq./EBITDA' =>
          item.debtEbitda == null && ratios?.netDebtToEbitda != null,
        'CAGR receitas (5a)' =>
          item.cagrRev5yPct == null && ratios?.cagrRevenue5yPct != null,
        'CAGR lucros (5a)' =>
          item.cagrNet5yPct == null && ratios?.cagrNetIncome5yPct != null,
        'Margem EBITDA' => ratios?.ebitdaMarginPct != null,
        'Liquidez corrente' => ratios?.currentLiquidity != null,
        _ => false,
      };
      return fromCvm && ratios?.fiscalYear != null
          ? 'Balanço de ${ratios!.fiscalYear}'
          : null;
    }

    // Automatic win tally per ticker across all metrics
    final winCounts = <String, int>{for (final s in items) s.ticker: 0};
    final metricBestVal = <int, double?>{};
    if (items.length >= 2) {
      for (var mIdx = 0; mIdx < metrics.length; mIdx++) {
        final metric = metrics[mIdx];
        final valid = <({String ticker, double val})>[];
        for (final s in items) {
          final v = metric.extract(s);
          if (v != null &&
              (!(metric.label == "P/L" || metric.label == "P/VP") || v > 0)) {
            valid.add((ticker: s.ticker, val: v));
          }
        }
        final years = items
            .where((item) => metric.extract(item) != null)
            .map((item) => fiscalPeriod(metric.label, item))
            .toSet();
        if (metric.higherIsBetter == null ||
            valid.length < 2 ||
            items.map((e) => e.assetClass).toSet().length != 1 ||
            fiscalLabels.contains(metric.label) &&
                (years.length != 1 || years.contains(null))) {
          metricBestVal[mIdx] = null;
          continue;
        }
        double best = valid.first.val;
        for (final entry in valid.skip(1)) {
          if (metric.higherIsBetter! ? entry.val > best : entry.val < best) {
            best = entry.val;
          }
        }
        metricBestVal[mIdx] = best;
        for (final entry in valid) {
          if (entry.val == best) {
            winCounts[entry.ticker] = (winCounts[entry.ticker] ?? 0) + 1;
          }
        }
      }
    }

    ComparisonRow comparisonRow(int index) {
      final metric = metrics[index];
      final values = items.map(metric.extract).toList();
      return ComparisonRow(
        group: metric.group,
        label: metric.label,
        term: metric.term,
        values: [
          for (final raw in values) raw == null ? null : metric.format(raw),
        ],
        highlights: [
          for (final raw in values) raw != null && raw == metricBestVal[index],
        ],
        highlightLabel: metric.higherIsBetter == true ? 'Maior' : 'Menor',
        periods: [for (final item in items) fiscalPeriod(metric.label, item)],
      );
    }

    return _ComparisonMetrics(
      rows: [for (var i = 0; i < metrics.length; i++) comparisonRow(i)],
      filled: available.length,
      total: allMetrics.length,
      sameCurrency: sameCurrency,
      wins: winCounts,
      hasHighlights: metricBestVal.values.any((v) => v != null),
      chart: [
        (
          label: 'DY',
          values: [for (final s in items) s.metric(ScreenerMetric.dy)],
        ),
        (label: 'ROE', values: [for (final s in items) roe(s)]),
      ],
      lead: comparisonLead([
        for (final ticker in comparison.compareTickers)
          (
            ticker: ticker,
            yieldPct: items
                .where((s) => s.ticker == ticker)
                .firstOrNull
                ?.metric(ScreenerMetric.dy),
          ),
      ]),
    );
  }
}
