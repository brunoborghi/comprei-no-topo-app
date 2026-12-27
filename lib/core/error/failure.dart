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
  const ConflictFailure({required super.message, super.code});
}

final class FileFailure extends Failure {
  const FileFailure({required super.message, super.code});
}
