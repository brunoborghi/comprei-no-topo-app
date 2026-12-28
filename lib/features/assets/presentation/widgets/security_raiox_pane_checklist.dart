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
        label: 'Rendimento em 12 meses',
        why:
            'Rendeu ${CntFormat.percent(dy, decimals: 1)}. '
            'O critério pede 5% ou mais.',
        passed: checks.yieldOk,
      ),
      _ChecklistItem(
        label: 'Preço abaixo do teto de Bazin',
        why: 'Custa $price e o teto é ${money(valuation.bazinPrice)}.',
        passed: checks.bazinOk,
      ),
      _ChecklistItem(
        label: 'Preço abaixo do valor justo de Graham',
        why: 'Custa $price e o valor justo é ${money(valuation.grahamPrice)}.',
        passed: checks.grahamOk,
      ),
      _ChecklistItem(
        label: 'Resultado da posição',
        why:
            'A posição está em '
            '${CntFormat.percent(asset.profitPct, showPlusSign: true)} '
            'sobre o custo. O critério pede zero ou mais.',
        passed: checks.profitOk,
      ),
      _ChecklistItem(
        label: 'Peso na carteira',
        why:
            'Pesa ${CntFormat.percent(asset.weightPct, decimals: 1)}. '
            'O critério aceita até 15%.',
        passed: checks.concentrationOk,
      ),
    ],
  );
}
