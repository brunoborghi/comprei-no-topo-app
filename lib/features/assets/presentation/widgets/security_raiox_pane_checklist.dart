part of 'security_raiox_pane.dart';

class _ChecklistItem {
  const _ChecklistItem({
    required this.label,
    required this.why,
    required this.passed,
  });

  final String label;

  /// O dado do ativo e o que o critério pede.
  final String why;
  final bool passed;
}

class _ChecklistResult {
  const _ChecklistResult({
    required this.score,
    required this.passed,
    required this.items,
  });

  static const _balanced = 62, _solid = 82;
  static const bands = <CntMeterBand>[
    (label: 'Atenção', end: _balanced + 0.0),
    (label: 'Equilibrado', end: _solid + 0.0),
    (label: 'Sólido', end: 100),
  ];

  final int score;
  final int passed;
  final List<_ChecklistItem> items;

  String get label => score >= _solid
      ? 'Sólido'
      : score >= _balanced
      ? 'Equilibrado'
      : 'Atenção';

  CntTone get tone => score >= _solid
      ? CntTone.positive
      : score >= _balanced
      ? CntTone.info
      : CntTone.warning;
}

_ChecklistResult _buildChecklist(
  PortfolioAssetEntity asset,
  SecurityValuationResult valuation,
  double dy,
  SecurityChecklist checks,
) {
  String money(double? value) => value == null
      ? CntFormat.missing
      : asset.currency == CurrencyCode.usd
      ? CntFormat.usd(value)
      : CntFormat.brl(value);
  final price = money(valuation.currentPrice);
  return _ChecklistResult(
    score: checks.score,
    passed: checks.passed,
    items: [
      _ChecklistItem(
        label: 'Dividend Yield (12m)',
        why: '${CntFormat.percent(dy, decimals: 1)} · mínimo 5%',
        passed: checks.yieldOk,
      ),
      _ChecklistItem(
        label: 'Preço abaixo do teto (Bazin)',
        why: 'Preço $price · teto ${money(valuation.bazinPrice)}',
        passed: checks.bazinOk,
      ),
      _ChecklistItem(
        label: 'Preço abaixo do valor justo (Graham)',
        why: 'Preço $price · valor justo ${money(valuation.grahamPrice)}',
        passed: checks.grahamOk,
      ),
      _ChecklistItem(
        label: 'Resultado da posição',
        why:
            '${CntFormat.percent(asset.profitPct, showPlusSign: true)} · mínimo 0%',
        passed: checks.profitOk,
      ),
      _ChecklistItem(
        label: '% da carteira',
        why: '${CntFormat.percent(asset.weightPct, decimals: 1)} · máximo 15%',
        passed: checks.concentrationOk,
      ),
    ],
  );
}
