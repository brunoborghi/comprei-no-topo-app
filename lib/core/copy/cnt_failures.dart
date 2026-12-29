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
  static const aiTimeout =
      'O resumo por IA demorou mais que o normal. Tente de novo.';
  static const changed =
      'Os dados mudaram desde que você abriu esta tela. Atualize e revise antes de continuar.';
  static const uncertain =
      'Não recebemos a confirmação. Confira o extrato antes de registrar de novo.';
  static const invalid = 'Os dados não foram aceitos. Revise e tente de novo.';
  static const notFound = 'Não encontramos esta informação.';
  static const unknown = 'Algo não saiu como esperado. Tente de novo.';
  static const notEnoughToSell =
      'Você não tem quantidade suficiente para esta venda.';
  static const cannotAmortize =
      'Amortização só entra em título de renda fixa cujo contrato amortiza.';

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
      429 => 'Muitas tentativas seguidas. Aguarde um pouco e tente de novo.',
      != null && >= 500 => unavailable,
      _ => unknown,
    };
  }
}
