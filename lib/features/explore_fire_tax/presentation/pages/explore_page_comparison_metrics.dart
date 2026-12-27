part of 'explore_page.dart';

class _CompareMetricSpec {
  const _CompareMetricSpec({
    required this.group,
    required this.label,
    this.higherIsBetter,
    required this.extract,
    required this.format,
  });

  final String group;
  final String label;
  final bool? higherIsBetter;
  final double? Function(ScreenerSecurityEntity) extract;
  final String Function(double) format;
}

/// Builds the table, highlights and chart from one snapshot of the comparison.
class _ComparisonMetrics {
  const _ComparisonMetrics({
    required this.rows,
    required this.available,
    required this.total,
    required this.sameCurrency,
    required this.wins,
    required this.hasHighlights,
    required this.chart,
  });

  final List<ComparisonRow> rows;
  final int available, total;
  final bool sameCurrency, hasHighlights;
  final Map<String, int> wins;
  final List<FundamentalBarItem> chart;

  factory _ComparisonMetrics.from(
    ComparisonState comparison, {
    required bool showMissing,
  }) {
    final items = comparison.compareSecurities;
    double? roe(ScreenerSecurityEntity s) =>
        comparison.ratios[s.ticker]?.roePct ?? s.metric(ScreenerMetric.roe);
    final sameCurrency =
        items.map((s) => s.assetClass == AssetClass.stocksEua).toSet().length ==
        1;
    String money(double v) => items.first.assetClass == AssetClass.stocksEua
        ? AppFormatters.usd(v)
        : AppFormatters.brl(v);
    final chartItems = items
        .where((s) => s.metric(ScreenerMetric.dy) != null && roe(s) != null)
        .toList();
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
              s.assetClass == AssetClass.fiis,
        )) ...[
          _CompareMetricSpec(
            group: 'Mercado',
            label: 'Valor de mercado',
            extract: (s) => s.marketCapBi,
            format: (v) => 'R\$ ${CntFormat.decimal(v)} bi',
          ),
          _CompareMetricSpec(
            group: 'Mercado',
            label: 'Liquidez média financeira',
            extract: (s) => s.dailyLiquidityM,
            format: (v) => CntFormat.brlCompact(v * 1e6),
          ),
          _CompareMetricSpec(
            group: 'Proventos',
            label: 'Último provento por papel',
            extract: (s) => s.lastDividendBrl,
            format: (v) => AppFormatters.brl(v),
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
          group: 'Fundamentos',
          label: 'Lucro por ação',
          extract: (s) => s.lpa,
          format: money,
        ),
        _CompareMetricSpec(
          group: 'Fundamentos',
          label: 'Valor patrimonial por ação',
          extract: (s) => s.vpa,
          format: money,
        ),
      ],
      _CompareMetricSpec(
        group: 'CVM',
        label: 'Margem EBITDA',
        extract: (s) => comparison.ratios[s.ticker]?.ebitdaMarginPct,
        format: (v) => CntFormat.percent(v, showPlusSign: false),
      ),
      _CompareMetricSpec(
        group: 'CVM',
        label: 'Liquidez corrente',
        extract: (s) => comparison.ratios[s.ticker]?.currentLiquidity,
        format: (v) => CntFormat.decimal(v),
      ),
      _CompareMetricSpec(
        group: 'Qualidade & Valuation',
        label: 'Score Fundamentalista (0–100)',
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
        format: (v) => '${v.round()} pts',
      ),
      _CompareMetricSpec(
        group: 'Qualidade & Valuation',
        label: 'Margem Preço Teto Bazin (6%)',
        higherIsBetter: true,
        extract: (s) => s.bazinMarginPct,
        format: (v) =>
            '${v > 0 ? '+' : ''}${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Qualidade & Valuation',
        label: 'Margem Valor Justo Graham',
        higherIsBetter: true,
        extract: (s) => s.grahamMarginPct,
        format: (v) =>
            '${v > 0 ? '+' : ''}${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Múltiplos',
        label: 'P/L',
        higherIsBetter: false,
        extract: (s) => s.metric(ScreenerMetric.pl),
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}x',
      ),
      _CompareMetricSpec(
        group: 'Múltiplos',
        label: 'P/VP',
        higherIsBetter: false,
        extract: (s) => s.metric(ScreenerMetric.pvp),
        format: (v) => '${CntFormat.decimal(v, decimals: 2)}x',
      ),
      _CompareMetricSpec(
        group: 'Múltiplos',
        label: 'EV / EBITDA',
        higherIsBetter: false,
        extract: (s) => s.evEbitda,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}x',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'Dividend Yield (12m)',
        higherIsBetter: true,
        extract: (s) => s.metric(ScreenerMetric.dy),
        format: (v) => '${CntFormat.decimal(v, decimals: 2)}%',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'ROE',
        higherIsBetter: true,
        extract: roe,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'ROIC',
        higherIsBetter: true,
        extract: (s) => s.roicPct ?? comparison.ratios[s.ticker]?.roicPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Proventos & Rentabilidade',
        label: 'Margem Líquida',
        higherIsBetter: true,
        extract: (s) =>
            s.netMarginPct ?? comparison.ratios[s.ticker]?.netMarginPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'Dívida Líq. / EBITDA',
        higherIsBetter: false,
        extract: (s) =>
            s.debtEbitda ?? comparison.ratios[s.ticker]?.netDebtToEbitda,
        format: (v) => '${CntFormat.decimal(v, decimals: 2)}x',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'CAGR Receitas (5a)',
        higherIsBetter: true,
        extract: (s) =>
            s.cagrRev5yPct ?? comparison.ratios[s.ticker]?.cagrRevenue5yPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Endividamento & Crescimento',
        label: 'CAGR Lucros (5a)',
        higherIsBetter: true,
        extract: (s) =>
            s.cagrNet5yPct ?? comparison.ratios[s.ticker]?.cagrNetIncome5yPct,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Risco',
        label: 'Volatilidade Anualizada',
        higherIsBetter: false,
        extract: (s) => null,
        format: (v) => '${CntFormat.decimal(v, decimals: 1)}%',
      ),
      _CompareMetricSpec(
        group: 'Risco',
        label: 'Beta vs IBOV',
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
      'Margem Líquida',
      'Dívida Líq. / EBITDA',
      'CAGR Receitas (5a)',
      'CAGR Lucros (5a)',
      'Margem EBITDA',
      'Liquidez corrente',
    };
    String? fiscalPeriod(String label, ScreenerSecurityEntity item) {
      final ratios = comparison.ratios[item.ticker];
      // A fiscal year from CVM does not date a separate catalog value.
      final fromCvm = switch (label) {
        'ROE' => ratios?.roePct != null,
        'ROIC' => item.roicPct == null && ratios?.roicPct != null,
        'Margem Líquida' =>
          item.netMarginPct == null && ratios?.netMarginPct != null,
        'Dívida Líq. / EBITDA' =>
          item.debtEbitda == null && ratios?.netDebtToEbitda != null,
        'CAGR Receitas (5a)' =>
          item.cagrRev5yPct == null && ratios?.cagrRevenue5yPct != null,
        'CAGR Lucros (5a)' =>
          item.cagrNet5yPct == null && ratios?.cagrNetIncome5yPct != null,
        'Margem EBITDA' => ratios?.ebitdaMarginPct != null,
        'Liquidez corrente' => ratios?.currentLiquidity != null,
        _ => false,
      };
      return fromCvm && ratios?.fiscalYear != null
          ? 'Exercício ${ratios!.fiscalYear}'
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
        values: [
          for (final raw in values) raw == null ? 'N/D' : metric.format(raw),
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
      available: available.length,
      total: allMetrics.length,
      sameCurrency: sameCurrency,
      wins: winCounts,
      hasHighlights: metricBestVal.values.any((v) => v != null),
      chart: [
        for (final s in chartItems)
          FundamentalBarItem(
            label: s.ticker,
            primaryValue: s.dyPct,
            secondaryValue: roe(s)!,
          ),
      ],
    );
  }
}
