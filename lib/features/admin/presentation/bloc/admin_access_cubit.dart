import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AccessRole { allowed, admins }

/// Por que um e-mail não pode sair da lista.
enum AccessLock { self, deploy, deployAdmin }

/// O que o app recusa antes de enviar.
enum AccessProblem { format, repeated }

sealed class AccessOutcome extends Equatable {
  const AccessOutcome();
  @override
  List<Object?> get props => const [];
}

final class AccessSaved extends AccessOutcome {
  const AccessSaved();
}

/// Outra pessoa mudou as listas antes. Nada foi gravado.
final class AccessConflict extends AccessOutcome {
  const AccessConflict({required this.reloaded});
  final bool reloaded;
  @override
  List<Object?> get props => [reloaded];
}

/// O deploy ignora as listas da plataforma.
final class AccessFromDeploy extends AccessOutcome {
  const AccessFromDeploy();
}

final class AccessRefused extends AccessOutcome {
  const AccessRefused(this.code);
  final String? code;
  @override
  List<Object?> get props => [code];
}

final class AccessSaveFailed extends AccessOutcome {
  const AccessSaveFailed(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure];
}

sealed class AdminAccessState extends Equatable {
  const AdminAccessState();
  @override
  List<Object?> get props => const [];
}

final class AdminAccessLoading extends AdminAccessState {
  const AdminAccessLoading();
}

final class AdminAccessFailed extends AdminAccessState {
  const AdminAccessFailed(this.failure, {this.retrying = false});
  final Failure failure;
  final bool retrying;
  @override
  List<Object?> get props => [failure, retrying];
}

final class AdminAccessReady extends AdminAccessState {
  const AdminAccessReady(
    this.lists, {
    required this.self,
    this.saving = false,
    this.readOnly = false,
    this.staleFailure,
    this.outcome,
  });

  final AccessLists lists;

  /// O e-mail de quem está na tela, em minúsculas. Vazio, não se sabe.
  final String self;
  final bool saving;

  /// O servidor disse que as listas são só as do deploy.
  final bool readOnly;
  final Failure? staleFailure;
  final AccessOutcome? outcome;

  /// Nulo quando [entry] pode sair da lista.
  AccessLock? lockOf(AccessRole role, AccessEntry entry) {
    if (entry.fromDeploy) return AccessLock.deploy;
    if (entry.email.toLowerCase() == self) return AccessLock.self;
    // Quem administra precisa poder entrar.
    final administers =
        role == AccessRole.allowed &&
        lists.admins.any((a) => a.fromDeploy && a.email == entry.email);
    return administers ? AccessLock.deployAdmin : null;
  }

  bool administers(String email) =>
      lists.admins.any((entry) => entry.email == email);

  @override
  List<Object?> get props => [
    lists,
    self,
    saving,
    readOnly,
    staleFailure,
    outcome,
  ];
}

/// Quem entra e quem administra. Cada mudança é gravada na hora.
class AdminAccessCubit extends Cubit<AdminAccessState> {
  AdminAccessCubit({
    required this._load,
    required this._save,
    required String self,
  }) : _self = self.trim().toLowerCase(),
       super(const AdminAccessLoading());

  final LoadAccessLists _load;
  final SaveAccessLists _save;
  final String _self;
  int _turn = 0;

  // A mesma forma que o servidor confere.
  static final _email = RegExp(
    r"^[a-z0-9_.+%'-]{1,64}@(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$",
  );

  Future<void> load() async {
    final now = state;
    if (now is AdminAccessReady && now.saving) return;
    if (now is AdminAccessFailed) {
      emit(AdminAccessFailed(now.failure, retrying: true));
    }
    final turn = ++_turn;
    final result = await _load();
    if (isClosed || turn != _turn) return;
    final kept = state;
    emit(switch (result) {
      Success(:final data) => AdminAccessReady(
        data,
        self: _self,
        readOnly: kept is AdminAccessReady && kept.readOnly,
      ),
      Err(:final failure) when kept is AdminAccessReady => AdminAccessReady(
        kept.lists,
        self: _self,
        readOnly: kept.readOnly,
        staleFailure: failure,
      ),
      Err(:final failure) => AdminAccessFailed(failure),
    });
  }

  AccessProblem? problemOf(AccessRole role, String email) {
    final clean = email.trim().toLowerCase();
    if (clean.length > 254 || !_email.hasMatch(clean)) {
      return AccessProblem.format;
    }
    final now = state;
    if (now is! AdminAccessReady) return null;
    final list = role == AccessRole.allowed
        ? now.lists.allowed
        : now.lists.admins;
    return list.any((entry) => entry.email == clean)
        ? AccessProblem.repeated
        : null;
  }

  /// Quem passa a administrar também passa a entrar.
  Future<void> include(AccessRole role, String email) async {
    final now = state;
    final clean = email.trim().toLowerCase();
    if (now is! AdminAccessReady || problemOf(role, clean) != null) return;
    final known = now.lists.allowed.any((entry) => entry.email == clean);
    await _send(
      now,
      allowed: [..._own(now.lists.allowed), if (!known) clean],
      admins: [..._own(now.lists.admins), if (role == AccessRole.admins) clean],
    );
  }

  /// Quem deixa de entrar também deixa de administrar.
  Future<void> remove(AccessRole role, String email) async {
    final now = state;
    if (now is! AdminAccessReady) return;
    List<String> without(List<AccessEntry> list) => [
      for (final other in _own(list))
        if (other != email) other,
    ];
    await _send(
      now,
      allowed: role == AccessRole.allowed
          ? without(now.lists.allowed)
          : _own(now.lists.allowed),
      admins: without(now.lists.admins),
    );
  }

  /// O que é da plataforma. O servidor já conhece as do deploy.
  static List<String> _own(List<AccessEntry> list) => [
    for (final entry in list)
      if (!entry.fromDeploy) entry.email,
  ];

  Future<void> _send(
    AdminAccessReady now, {
    required List<String> allowed,
    required List<String> admins,
  }) async {
    if (now.saving || now.readOnly) return;
    // Uma leitura que começou antes não desfaz esta gravação.
    _turn++;
    emit(AdminAccessReady(now.lists, self: _self, saving: true));
    final result = await _save(
      baseRevision: now.lists.revision,
      allowed: allowed,
      admins: admins,
    );
    if (isClosed) return;
    AdminAccessReady ended(
      AccessOutcome outcome, {
      AccessLists? lists,
      bool readOnly = false,
    }) => AdminAccessReady(
      lists ?? now.lists,
      self: _self,
      readOnly: readOnly,
      outcome: outcome,
    );
    if (result case Success(:final data)) {
      return emit(ended(const AccessSaved(), lists: data));
    }
    final failure = result.failureOrNull!;
    if (failure is ConflictFailure) {
      final AccessLists? current = (await _load()).dataOrNull;
      if (isClosed) return;
      final fromDeploy = failure.code == AdminConflict.accessFromDeploy;
      return emit(
        ended(
          fromDeploy
              ? const AccessFromDeploy()
              : AccessConflict(reloaded: current != null),
          lists: current,
          readOnly: fromDeploy,
        ),
      );
    }
    emit(
      ended(
        failure is RefusedFailure
            ? AccessRefused(failure.fields.firstOrNull?.code)
            : AccessSaveFailed(failure),
      ),
    );
  }
}
