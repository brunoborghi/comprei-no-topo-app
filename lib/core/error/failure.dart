import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:equatable/equatable.dart';

/// Base typed failure hierarchy shared across Domain, Data, and Presentation.
sealed class Failure extends Equatable {
  const Failure({required this.message, this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.message = CntFailureCopy.offline, super.code});
}

final class ServerFailure extends Failure {
  const ServerFailure({required super.message, this.statusCode, super.code});

  final int? statusCode;

  @override
  List<Object?> get props => [message, code, statusCode];
}

final class AiQuotaOrTimeoutFailure extends Failure {
  const AiQuotaOrTimeoutFailure({
    super.message = CntFailureCopy.aiLimit,
    super.code,
  });
}

final class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    this.isCancelled = false,
    this.isForbidden = false,
    this.email,
    super.code,
  });

  final bool isCancelled;
  final bool isForbidden;
  final String? email;

  @override
  List<Object?> get props => [message, code, isCancelled, isForbidden, email];
}

final class FirestoreFailure extends Failure {
  const FirestoreFailure({required super.message, super.code});
}

final class PreferencesFailure extends Failure {
  const PreferencesFailure({required super.message, super.code});
}

final class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

final class ImportParseFailure extends Failure {
  const ImportParseFailure({required super.message, super.code});
}

final class PermissionFailure extends Failure {
  const PermissionFailure({required super.message, super.code});
}

final class ConflictFailure extends Failure {
  const ConflictFailure({required super.message, super.code, this.revision});

  /// A revisão atual do servidor, quando ele a informa.
  final int? revision;

  @override
  List<Object?> get props => [message, code, revision];
}

/// Um valor que o servidor recusou, com os limites aceitos.
final class RefusedField extends Equatable {
  const RefusedField({
    required this.key,
    required this.code,
    this.min,
    this.max,
  });

  final String key;
  final String code;
  final double? min, max;

  @override
  List<Object?> get props => [key, code, min, max];
}

/// O envio foi recusado por inteiro, com o motivo de cada campo.
final class RefusedFailure extends Failure {
  const RefusedFailure({
    required super.message,
    required this.fields,
    super.code,
  });

  final List<RefusedField> fields;

  @override
  List<Object?> get props => [message, code, fields];
}

final class FileFailure extends Failure {
  const FileFailure({required super.message, super.code});
}

/// Por que a API não atendeu um pedido da Bússola.
enum InsightRefusal {
  noThesis('Não há tese gravada para este ativo.'),
  notOwned('Este ativo não está na carteira.'),
  notAvailable('Ainda não há balanço para este ativo.'),
  notApplicable('Este ativo não publica balanço trimestral.'),
  unsupported('O resumo do balanço só existe para ações brasileiras.'),
  staleRevision('A carteira mudou. Atualize e peça de novo.'),
  staleVersion(
    'A tese mudou desde que você a abriu. Atualize e tente de novo.',
  ),
  portfolioConflict(
    'A carteira não pôde ser lida inteira agora. Tente de novo.',
  ),
  unknownQuestion('Esta pergunta não tem explicação.'),
  noFacts('Faltam os números desta resposta.'),
  invalidTicker('O código do ativo não foi aceito.'),
  invalidText('Escreva de 1 a 240 caracteres, em uma linha só.'),
  tooMany('O limite é de 60 teses. Apague uma para gravar outra.'),

  /// O teto do dia, da conta ou da plataforma. Não é falha: o que é cálculo
  /// continua, e pedir de novo hoje não adianta.
  dailyLimit(CntFailureCopy.aiDailyLimit),

  /// Pedidos rápidos demais, na API ou no provedor. Passa em instantes.
  rateLimited(CntFailureCopy.tooFast),

  /// O texto reprovou na conferência, na API ou no app.
  textRejected(CntFailureCopy.aiRejected),

  /// A resposta do modelo veio fora do formato.
  invalidAnswer(CntFailureCopy.aiInvalidAnswer),

  /// IA desligada, provedor sem resposta ou banco fora do ar.
  unavailable(CntFailureCopy.unavailable);

  const InsightRefusal(this.message);
  final String message;
}

final class InsightFailure extends Failure {
  InsightFailure(this.refusal)
    : super(message: refusal.message, code: refusal.name);

  final InsightRefusal refusal;

  @override
  List<Object?> get props => [message, code, refusal];
}
