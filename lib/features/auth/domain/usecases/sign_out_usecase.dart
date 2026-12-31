import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart';

class SignOutUseCase {
  const SignOutUseCase(this._repository, {this.beforeSignOut});

  final AuthRepository _repository;

  /// O que só dá para fazer com a sessão aberta. A falha não impede a saída.
  final Future<void> Function(String ownerId)? beforeSignOut;

  Future<Result<void>> call({String? ownerId}) async {
    if (ownerId != null) {
      try {
        await beforeSignOut?.call(ownerId);
      } catch (_) {
        // Sair vale mais do que limpar o aparelho.
      }
    }
    return _repository.signOut();
  }
}
