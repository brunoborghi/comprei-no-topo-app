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
  const NetworkFailure({
    super.message =
        'Não foi possível conectar ao servidor. Verifique sua conexão.',
    super.code,
  });
}

final class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    this.statusCode,
    super.code,
  });

  final int? statusCode;

  @override
  List<Object?> get props => [message, code, statusCode];
}

final class AiQuotaOrTimeoutFailure extends Failure {
  const AiQuotaOrTimeoutFailure({
    super.message =
        'A análise de IA demorou mais que o esperado ou atingiu a cota temporária.',
    super.code,
  });
}

final class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    this.isCancelled = false,
    super.code,
  });

  final bool isCancelled;

  @override
  List<Object?> get props => [message, code, isCancelled];
}

final class FirestoreFailure extends Failure {
  const FirestoreFailure({
    required super.message,
    super.code,
  });
}

final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.code,
  });
}

final class ImportParseFailure extends Failure {
  const ImportParseFailure({
    required super.message,
    super.code,
  });
}
