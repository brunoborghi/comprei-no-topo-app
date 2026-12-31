/// Textos do extrato da previdência.
abstract final class PlanStatementCopy {
  static const invalidFile =
      'O arquivo precisa ser um PDF de até 5 MB. Escolha outro arquivo.';
  static const emptyPreview =
      'Não encontramos competências do plano neste arquivo.';
  static const unreadablePreview =
      'Não conseguimos ler a resposta da prévia. Nada foi gravado.';
  static const bookNotReady =
      'A carteira ainda está em atualização. Aguarde um pouco e peça a prévia de novo.';

  static const outdated =
      'A carteira mudou depois da prévia. Nada foi gravado. Peça uma nova prévia e confira de novo.';
  static const precondition =
      'A gravação não foi aceita porque faltou a confirmação da carteira conferida. Nada foi gravado. Peça uma nova prévia.';
  static const expired =
      'O prazo para confirmar esta gravação terminou. Atualize a carteira e confira o extrato antes de continuar.';
  static const earlierOperation =
      'Há outra operação da carteira em confirmação. Nada foi gravado. Atualize a carteira e peça uma nova prévia.';
  static const unavailable =
      'As gravações estão pausadas ou o serviço está indisponível. A prévia continua aberta. Tente de novo em alguns minutos.';
  static const uncertain =
      'Não recebemos a confirmação. Repita o envio: a mesma operação não entra duas vezes.';

  static const nothingToRevert =
      'Não há migração a desfazer nesta conta. Nada mudou na carteira.';
  static const alreadyReverted =
      'Esta migração já foi desfeita ou as movimentações dela saíram da carteira. Nada mudou agora.';
  static const revertOutdated =
      'A carteira mudou. Nada foi desfeito. Atualize a carteira e confirme de novo.';
  static const revertUnavailable =
      'As gravações estão pausadas ou o serviço está indisponível. Tente de novo em alguns minutos.';

  /// O que o aviso significa e o que fazer. Nulo quando o código é novo.
  static ({String title, String step})? issue(String code) => switch (code) {
    'legacy_rows' => (
      title: 'O plano está registrado em reais',
      step: 'As movimentações registradas à mão contariam duas vezes ao lado do extrato. Veja a prévia da migração para trocá-las pelas cotas oficiais.',
    ),
    'unrecognized_layout' => (
      title: 'Arquivo não reconhecido',
      step: 'Baixe no portal do plano o Histórico de Movimentações em PDF, sem imprimir nem digitalizar.',
    ),
    'unparsed_lines' => (
      title: 'Há linhas que não conseguimos ler',
      step: 'Baixe o extrato de novo no portal do plano. Se o aviso continuar, o formato mudou.',
    ),
    'missing_plan' => (
      title: 'O plano não foi identificado',
      step: 'Confira se o PDF é o extrato completo, com o cabeçalho do plano.',
    ),
    'missing_month' => (
      title: 'Falta uma competência',
      step: 'Baixe o extrato com todos os meses, desde o primeiro aporte.',
    ),
    'unsupported_movement' => (
      title: 'Movimentação ainda não suportada',
      step: 'O extrato traz um resgate, uma portabilidade ou outro movimento que o app ainda não grava.',
    ),
    'unknown_profile' => (
      title: 'Perfil de investimento desconhecido',
      step: 'O app ainda não acompanha este perfil do plano.',
    ),
    'total_mismatch' => (
      title: 'As partes não somam o total',
      step: 'Participante e patrocinadora diferem do total do mês no extrato.',
    ),
    'quote_mismatch' => (
      title: 'A cota não acompanha a rentabilidade',
      step: 'A variação da cota difere da rentabilidade informada no extrato.',
    ),
    'yield_mismatch' => (
      title: 'O rendimento não fecha',
      step: 'O rendimento do mês difere da variação da cota sobre o saldo anterior.',
    ),
    'balance_mismatch' => (
      title: 'O saldo não fecha',
      step: 'Saldo anterior, aportes e rendimento não chegam ao saldo do mês.',
    ),
    'units_mismatch' => (
      title: 'As cotas não fecham com o saldo',
      step: 'A soma das cotas, pelo valor da cota, difere do saldo do mês.',
    ),
    'legacy_unsupported' => (
      title: 'Há movimentações que não são aporte',
      step: 'A migração só troca aportes. Confira as vendas e as conversões do plano na carteira.',
    ),
    'migration_mismatch' => (
      title: 'Os aportes do ano não batem',
      step: 'A soma registrada na carteira difere da soma do extrato. Confira os aportes deste ano e corrija os que estiverem diferentes.',
    ),
    'recorded_conflict' => (
      title: 'Mês já gravado com outro valor',
      step: 'A carteira guarda valores diferentes dos deste extrato. O app não substitui um mês já gravado.',
    ),
    'quote_conflict' => (
      title: 'Cota já gravada com outro valor',
      step: 'Uma cota publicada não muda. Confira se o PDF é o oficial e o mais recente.',
    ),
    'stale_rows' => (
      title: 'O plano está gravado em outro formato',
      step: 'A carteira guarda este plano dividido por perfil. Desfaça a migração em "Desfazer migração" e migre de novo com este extrato: o plano passa a ser um ativo só.',
    ),
    'other_assets_changed' => (
      title: 'A troca mudaria outros ativos',
      step: 'Nada foi gravado. Atualize a carteira e peça uma nova prévia.',
    ),
    _ => null,
  };
}
