/// Reader text for the reason codes of the return reports.
String returnReasonLabel(String code) => switch (code) {
  'missing_price' || 'missing_close' => 'Sem preço de fechamento',
  'missing_open' || 'missing_opening' => 'Sem saldo inicial',
  'missing_cost' => 'Custo indisponível',
  'missing_flow' => 'Movimentação sem conversão',
  'missing_fx' => 'Cotação de câmbio indisponível',
  'unpaired_conversion' => 'Troca de ativos incompleta',
  'missing_month' => 'Competência ausente',
  'carried_cdi' => 'Estimativa com o último CDI disponível',
  'missing_cdi' => 'CDI indisponível por aplicação e dia',
  'estimated_cdi' => 'CDI diário estimado pela taxa anual',
  'bank_statement' => 'Saldo bruto do extrato bancário',
  'payment_date_evidence' => 'Data de pagamento do comunicado da empresa',
  'reference_payment_date' => 'Data de pagamento do seu arquivo importado',
  'income_conflict' => 'Registros de proventos divergentes',
  'missing_symbol' => 'Ativo sem código',
  'invalid_event' => 'Evento sem posição correspondente',
  'unsupported_flow' => 'Tipo de movimentação sem cálculo',
  'unsupported_currency' => 'Moeda sem conversão disponível',
  'rdb_curve' => 'Taxa do RDB indisponível',
  'missing_units' => 'Quantidade do ativo indisponível',
  'oversold' => 'Venda acima da quantidade em carteira',
  'invalid_snapshot' => 'Saldo informado inválido',
  'negative_nav' => 'Patrimônio negativo',
  'missing_basis' => 'Sem saldo de referência',
  'investidor10_balance' => 'Saldo informado pelo arquivo importado',
  'investidor10_payments' => 'Pagamentos do arquivo importado',
  'conversion_mark' => 'Valor estimado na conversão',
  'price_basis' => 'Primeiro preço depois do custo',
  'price_older_than_week' => 'Cotação com mais de uma semana',
  'rdb_gross_cdi' => 'RDB estimado pelo CDI bruto',
  'rdb_excess_redemption' => 'Resgate acima do saldo de RDB',
  'no_exposure' => 'Sem posição no período',
  'invalid_opening' => 'Saldo inicial inválido',
  'ptax' => 'Conversão pelo dólar oficial',
  'nonpositive_base' => 'Base nula ou negativa',
  'income_coverage' || 'income_review' => 'Proventos pendentes de revisão',
  'known_payments_only' => 'Apenas proventos conhecidos',
  'ex_date_income' => 'Provento estimado pela data-ex',
  'ptax_cost' => 'Custo convertido pelo dólar oficial',
  'asset_curve' => 'Curva do cadastro',
  'daily_curve' => 'Rendimento diário da curva',
  'predecessor' => 'Inclui o código anterior',
  'ledger_cost' || 'split_cost' => 'Custo remanescente',
  'estimated_opening' => 'Abertura estimada',
  'carried_price' || 'repeated_price' => 'Última cotação disponível',
  'rounded_exit' => 'Arredondamento na saída',
  'paired_conversion' => 'Conversão vinculada',
  'position_mark' => 'Saldo atual da posição',
  'split_adjusted' => 'Quantidade ajustada pelo desdobramento',
  'invalid_rate' => 'Variação mensal fora do intervalo calculável',
  'unsupported_book' => 'Posição sem movimentações registradas',
  'split_basis' => 'Desdobramento sem preço comparável',
  'unknown_basis' || 'conversion_basis' => 'Posição sem base de cálculo',
  sourceDivergence => 'Histórico diferente do publicado pela fonte',
  _ => 'Outros dados do cálculo',
};

/// Código da API para um provento guardado que difere do publicado pela fonte.
const sourceDivergence = 'source_divergence';

const sourceDivergenceDry =
    'O histórico conferido difere do publicado pela fonte. O valor mostrado é o conferido.';

/// Sem número, para valer também com os valores ocultos.
String sourceDivergenceText({bool playful = false}) => playful
    ? 'A fonte conta outra história. Ficamos com o histórico conferido.'
    : sourceDivergenceDry;

/// Line under a class name about its declared cumulative return. Null when the rate is
/// verified or the API gave no reason.
String? classReturnNote({
  required String? quality,
  required int blockedMonths,
  String? blocker,
}) => switch (quality) {
  'estimated' => 'Rentabilidade estimada',
  'partial' =>
    'Rentabilidade com $blockedMonths ${blockedMonths == 1 ? 'mês' : 'meses'} sem dado',
  'unavailable' when blocker != null && blocker.isNotEmpty =>
    'Sem rentabilidade: ${returnReasonLabel(blocker)}',
  _ => null,
};

/// Qualifier after an asset's cumulative return: the estimate mark, or why it is missing.
/// Empty when the API declared neither.
String returnNote({
  required bool missing,
  required bool estimated,
  String? blocker,
}) {
  if (!missing) return estimated ? ' · Estimada' : '';
  return blocker == null || blocker.isEmpty
      ? ''
      : ' · ${returnReasonLabel(blocker)}';
}
