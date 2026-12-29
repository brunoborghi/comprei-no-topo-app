/// Um boletim completo, como a API o devolve. Sem [note], o campo não vem.
Map<String, dynamic> briefingJson({Object? note}) => {
  'summary': 'Resumo',
  'headline': 'Mercado',
  'sentiment': 'Neutro',
  'macroHighlights': ['IPCA'],
  'portfolioImpact': 'Impacto',
  'watchToday': ['Selic'],
  'generatedAt': '2026-12-28T15:00:00Z',
  'model': 'stub',
  'journeyNote': ?note,
};
