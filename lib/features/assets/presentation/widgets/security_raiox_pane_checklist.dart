part of 'security_raiox_pane.dart';

class _ChecklistItem {
  const _ChecklistItem({
    required this.label,
    required this.metric,
    required this.passed,
  });

  final String label;
  final String metric;
  final bool passed;
}

class _ChecklistResult {
  const _ChecklistResult({
    required this.score,
    required this.label,
    required this.passed,
    required this.items,
  });

  final int score;
  final String label;
  final int passed;
  final List<_ChecklistItem> items;
}

_ChecklistResult _buildChecklist(
  PortfolioAssetEntity asset,
  SecurityValuationResult valuation,
  double dy,
  SecurityChecklist checks,
) {
  final items = <_ChecklistItem>[
    _ChecklistItem(
      label: 'Rendimento em 12 meses de 5% ou mais',
      metric: CntFormat.percent(dy, decimals: 1),
      passed: checks.yieldOk,
    ),
    _ChecklistItem(
      label: 'Margem de segurança Bazin positiva',
      metric: valuation.bazinMarginPct != null
          ? AppFormatters.percent(valuation.bazinMarginPct!)
          : '—',
      passed: checks.bazinOk,
    ),
    _ChecklistItem(
      label: 'Preço abaixo do valor intrínseco Graham',
      metric: valuation.grahamMarginPct != null
          ? AppFormatters.percent(valuation.grahamMarginPct!)
          : '—',
      passed: checks.grahamOk,
    ),
    _ChecklistItem(
      label: 'Rentabilidade acumulada positiva',
      metric: AppFormatters.percent(asset.profitPct),
      passed: checks.profitOk,
    ),
    _ChecklistItem(
      label: 'Concentração controlada (peso <= 15%)',
      metric: CntFormat.percent(asset.weightPct, decimals: 1),
      passed: checks.concentrationOk,
    ),
  ];

  final passed = checks.passed, score = checks.score;
  final label = score >= 82
      ? 'Sólido'
      : score >= 62
      ? 'Equilibrado'
      : 'Atenção';
  return _ChecklistResult(
    score: score,
    label: label,
    passed: passed,
    items: items,
  );
}
