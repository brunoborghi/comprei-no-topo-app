/// The only place that turns a technical failure into text for the person.
/// Server text can name infrastructure, so it never reaches the screen as is.
abstract final class CntFailureCopy {
  static const offline =
      'Não conseguimos conectar. Verifique sua internet e tente de novo.';
  static const timeout = 'A resposta demorou mais que o normal. Tente de novo.';
  static const unavailable =
      'O serviço está indisponível agora. Tente em alguns minutos.';
  static const sessionEnded =
      'Sua sessão terminou. Entre de novo para continuar.';
  static const noAccess =
      'Esta conta Google não tem acesso ao Comprei no Topo.';
  static const noPermission = 'Sua conta não pode fazer esta alteração.';
  static const aiLimit =
      'O resumo por IA atingiu o limite por enquanto. Tente mais tarde.';
  static const aiDailyLimit =
      'O limite de leituras com IA de hoje foi atingido. Amanhã ele recomeça.';
  static const aiRejected =
      'O texto da IA não passou na conferência e não foi exibido.';
  static const aiInvalidAnswer =
      'A IA não respondeu como esperado. Tente de novo.';
  static const tooFast =
      'Muitas tentativas seguidas. Aguarde um pouco e tente de novo.';
  static const aiTimeout =
      'O resumo por IA demorou mais que o normal. Tente de novo.';
  static const changed =
      'Os dados mudaram desde que você abriu esta tela. Atualize e revise antes de continuar.';
  static const uncertain =
      'Não recebemos a confirmação. Confira o extrato antes de registrar de novo.';
  static const reviewAgain =
      'A carteira mudou e já foi atualizada. Revise e confirme de novo.';
  static const uncertainAmendment =
      'Não recebemos a confirmação. Atualize a carteira e confira a movimentação.';
  static const transactionGone =
      'Esta movimentação não está mais na carteira. Atualize para conferir.';
  static const invalid = 'Os dados não foram aceitos. Revise e tente de novo.';
  static const notFound = 'Não encontramos esta informação.';
  static const unknown = 'Algo não saiu como esperado. Tente de novo.';
  static const notEnoughToSell =
      'Você não tem quantidade suficiente para esta venda.';
  static const cannotAmortize =
      'Amortização só entra em título de renda fixa cujo contrato amortiza.';

  /// Why a transaction cannot be corrected by hand.
  static String locked(Object? reason) => switch (reason) {
    'plan_statement' => 'Esta movimentação veio do extrato da previdência. Só um novo extrato pode mudá-la.',
    'plan_pending' => 'Esta contribuição aguarda a cota do plano. O próximo extrato vai substituí-la.',
    'conversion' => 'Esta movimentação faz parte de uma conversão. As duas pontas só mudam juntas.',
    _ => 'Esta movimentação foi importada. Ela só muda na origem, com um novo arquivo ou extrato.',
  };

  /// A correction or removal the ledger refused. Null when the code is new.
  static String? amendment(Object? code, Object? reason) => switch (code) {
    'transaction_locked' => locked(reason),
    'position_oversold' => 'A mudança deixaria uma venda maior do que a quantidade que você tinha no dia.',
    'conversion_broken' => 'A mudança desfaria uma conversão da carteira.',
    'plan_units' => 'Este plano é controlado em cotas. Use a data e o valor de uma cota do extrato.',
    'amortization_unmatched' => cannotAmortize,
    'product_missing' =>
      'O produto desta movimentação não está mais cadastrado.',
    _ => null,
  };

  static String access(String? code) => switch (code) {
    'EMAIL_NOT_VERIFIED' =>
      'Confirme o e-mail da sua conta Google e entre de novo.',
    'ACCESS_REVOKED' => 'O acesso desta conta foi encerrado.',
    _ => noAccess,
  };

  static String response(int? status, {Object? serverText}) {
    // The API sends this rejection with the same code as an outdated wallet.
    if (serverText == 'Quantidade disponível insuficiente para a venda.') {
      return notEnoughToSell;
    }
    // On a file, the API puts the line number before the same sentence.
    if (serverText is String &&
        serverText.contains(
          'Amortização exige uma posição de renda fixa com contrato que amortiza.',
        )) {
      return cannotAmortize;
    }
    return switch (status) {
      400 || 413 || 422 => invalid,
      401 => sessionEnded,
      403 => noPermission,
      404 => notFound,
      409 || 410 || 412 || 428 => changed,
      408 || 504 => timeout,
      429 => tooFast,
      != null && >= 500 => unavailable,
      _ => unknown,
    };
  }
}
