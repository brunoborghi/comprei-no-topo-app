import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart';

/// Legacy guest use case disabled by the mandatory Login Gate contract
/// (`openspec/specs/auth-and-security/spec.md`: Zero Acesso Visitante).
class ContinueAsGuestUseCase {
  const ContinueAsGuestUseCase(this._repository);

  // Kept for DI constructor compatibility while guest access is disabled.
  // ignore: unused_field
  final AuthRepository _repository;

  Future<Result<AuthSessionEntity>> call() async {
    return const Err(
      AuthFailure(
        message:
            'Acesso visitante desativado. Entre com uma conta Google autorizada.',
        code: 'GUEST_DISABLED',
      ),
    );
  }
}
