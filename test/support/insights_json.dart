/// Respostas fictícias de `/api/v1/ai/*`, no formato da captura da API.
Map<String, Object?> budgetJson() => {
  'day': '2027-01-01',
  'used': 10,
  'limit': 12,
  'remaining': 2,
  'totalExhausted': false,
};

Map<String, Object?> letterJson() => {
  'week': '2026-S53',
  'opening': 'A carteira mudou pouco.',
  'items': [
    {
      'findingId': 'asset_weight:CNTA3:2026T4',
      'text': 'CNTA3 chegou a 31% da carteira.',
    },
  ],
  'closing': 'Até a próxima semana.',
  'findingIds': ['asset_weight:CNTA3:2026T4', 'below_peak:carteira:2026T4'],
  'model': 'modelo',
  'usedFallback': false,
  'generatedAt': '2026-12-29T12:00:00+00:00',
};

Map<String, Object?> letterAnswerJson({bool stored = false}) => {
  'letter': letterJson(),
  'stored': stored,
};

Map<String, Object?> explanationJson({bool stored = false}) => {
  'text': 'A maior posição tem 31% da carteira.',
  'stored': stored,
  'model': 'modelo',
  'generatedAt': '2026-12-29T12:00:00Z',
};

Map<String, Object?> thesisJson() => {
  'ticker': 'CNTA3',
  'text': 'Paga bem e cresce.',
  'version': 2,
  'updatedAt': '2026-12-01T12:00:00Z',
  'verdict': 'doubt',
  'reason': 'A margem caiu de 20% para 15%.',
  'reference': '2026-09-30',
  'checkedAt': '2026-12-02T12:00:00Z',
  'model': 'modelo',
};

Map<String, Object?> noteJson() => {
  'note': {
    'ticker': 'CNTA3',
    'endDate': '2026-09-30',
    'headline': 'Lucro maior no trimestre',
    'changes': ['A receita cresceu 8%.', 'A margem subiu.', 'A dívida caiu.'],
    'watch': 'O custo também cresceu.',
    'model': 'modelo',
    'generatedAt': '2026-12-01T12:00:00Z',
  },
  'stored': true,
};
