import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_number.dart';

/// Os textos da tese e do último balanço, no Raio-X.
abstract final class ThesisCopy {
  static const title = 'Tese';
  static const question = 'Por que você tem este ativo?';
  static const hint = 'Exemplo: paga proventos todo mês e a dívida está caindo';
  static const privacy =
      'Esta frase é enviada à IA junto com dados públicos do ativo.';
  static const save = 'Gravar tese';
  static const edit = 'Editar';
  static const delete = 'Apagar';
  static const deleteQuestion = 'Apagar a tese?';
  static const deleteMessage = 'A frase e a conferência saem da sua conta.';
  static const cancel = 'Cancelar';
  static const checkAgain = 'Conferir de novo';
  static const checking = 'Conferindo a tese';
  static const subject = 'a tese';
  static const checkSubject = 'a conferência';
  static const saveFailed =
      'Não foi possível gravar a tese. O texto continua aqui.';
  static const deleteFailed =
      'Não foi possível apagar a tese. Ela continua na sua conta.';
  static const conflict =
      'A tese mudou em outro aparelho. Confira a versão atual antes de gravar a '
      'sua.';
  static const currentVersion = 'Versão atual';
  static const tooMany =
      'A conta chegou a 60 teses. Apague uma para gravar esta.';
  static const empty = 'Escreva a tese antes de gravar.';
  static const tooLong =
      'A tese passa de ${Thesis.maxLength} caracteres. Encurte para gravar.';

  static String status(ThesisStatus status) => switch (status) {
    ThesisStatus.standing => 'De pé',
    ThesisStatus.doubtful => 'Em dúvida',
    ThesisStatus.broken => 'Quebrada',
    ThesisStatus.noData => 'Sem dado para conferir',
  };

  /// "Conferida em 20/12/2026 com o balanço de 3T26".
  static String checked(ThesisCheck check) =>
      'Conferida em ${CntFormat.dateBr(check.checkedAt)}'
      '${check.referencePeriod == null ? '' : ' com o balanço de ${check.referencePeriod}'}';
}

abstract final class EarningsCopy {
  static const title = 'Último balanço';
  static const ask = 'Resumir balanço';
  static const askMessage =
      'A IA resume o último demonstrativo trimestral em linguagem simples.';
  static const changes = 'O que mudou';
  static const attention = 'Ponto de atenção';
  static const loading = 'Resumindo o balanço';
  static const subject = 'o resumo do balanço';

  /// Nula sem peso conhecido. O peso que arredondaria para zero é dito como tal,
  /// e não como "0%".
  static String? weight(double? pct) => switch (pct) {
    null => null,
    _ when !pct.isFinite || pct <= 0 => null,
    < .05 => 'Pesa menos de 0,1% da sua carteira.',
    _ => 'Pesa ${insightPct(pct)} da sua carteira.',
  };
}
