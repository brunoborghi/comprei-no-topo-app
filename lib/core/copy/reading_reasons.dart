/// Texto dos motivos que as leituras de fundamentos mandam em `reasons`. Um
/// código novo da API cai no texto geral, sem expor o código.
String readingReasonLabel(String code) => switch (code) {
  'not_available' => 'Dado ausente na fonte',
  'not_applicable' => 'Não se aplica a este ativo',
  'financial_institution' => 'Não se aplica a bancos e seguradoras',
  'missing_input' => 'Falta um dos números da conta',
  'six_consecutive_years_required' => 'Precisa de seis exercícios seguidos',
  'non_positive_series' => 'Há exercício com valor zero ou negativo',
  'restricted' => 'Indicador em revisão',
  'disabled' => 'Indicador temporariamente indisponível',
  'currency_unverified' => 'A fonte não informa a moeda dos valores',
  'brapi_not_collected' => 'A coleta da BRAPI não está disponível agora',
  'brapi_not_listed' => 'A BRAPI não informa os indicadores deste ativo',
  'brapi_stale' => 'A última coleta da BRAPI tem mais de um dia',
  'no_properties' => 'O fundo não informa imóveis',
  'holdings_unavailable' => 'Há fundo sem composição publicada',
  'holdings_partial' => 'Há fundo com composição incompleta',
  'holdings_stale' => 'Há composição de fundo com mais de 180 dias',
  'positions_unpriced' => 'Há posição sem preço, fora da conta',
  'no_options' => 'O ativo não tem opções na B3',
  'insiders_partial' => 'O mês mais antigo das negociações ficou de fora',
  _ => 'Dado indisponível',
};
