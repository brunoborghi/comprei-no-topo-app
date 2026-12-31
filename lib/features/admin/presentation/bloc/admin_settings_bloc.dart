import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/setting_rules.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class AdminSettingsEvent extends Equatable {
  const AdminSettingsEvent();
  @override
  List<Object?> get props => const [];
}

/// A aba abriu, ou a pessoa pediu de novo.
final class AdminSettingsRequested extends AdminSettingsEvent {
  const AdminSettingsRequested();
}

/// [value] fica pendente até salvar.
final class AdminSettingEdited extends AdminSettingsEvent {
  const AdminSettingEdited(this.key, this.value);
  final String key;
  final Object value;
  @override
  List<Object?> get props => [key, value];
}

/// Tirar o valor da plataforma. Também fica pendente.
final class AdminSettingReset extends AdminSettingsEvent {
  const AdminSettingReset(this.key);
  final String key;
  @override
  List<Object?> get props => [key];
}

final class AdminSettingsDiscarded extends AdminSettingsEvent {
  const AdminSettingsDiscarded();
}

final class AdminSettingsSaveRequested extends AdminSettingsEvent {
  const AdminSettingsSaveRequested();
}

/// Como terminou a última gravação.
sealed class AdminSaveOutcome extends Equatable {
  const AdminSaveOutcome();
  @override
  List<Object?> get props => const [];
}

final class AdminSaveDone extends AdminSaveOutcome {
  const AdminSaveDone();
}

/// Outra pessoa gravou antes. As pendentes continuam para nova revisão.
final class AdminSaveConflict extends AdminSaveOutcome {
  const AdminSaveConflict({required this.reloaded});

  /// Falso quando os valores atuais ainda não puderam ser lidos.
  final bool reloaded;
  @override
  List<Object?> get props => [reloaded];
}

/// O deploy passou a ignorar a plataforma.
final class AdminSaveFromDeploy extends AdminSaveOutcome {
  const AdminSaveFromDeploy();
}

/// O motivo de cada chave está em [AdminSettingsReady.refused].
final class AdminSaveRefused extends AdminSaveOutcome {
  const AdminSaveRefused();
}

final class AdminSaveFailed extends AdminSaveOutcome {
  const AdminSaveFailed(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure];
}

sealed class AdminSettingsState extends Equatable {
  const AdminSettingsState();
  @override
  List<Object?> get props => const [];
}

final class AdminSettingsLoading extends AdminSettingsState {
  const AdminSettingsLoading();
}

final class AdminSettingsFailed extends AdminSettingsState {
  const AdminSettingsFailed(this.failure, {this.retrying = false});
  final Failure failure;
  final bool retrying;
  @override
  List<Object?> get props => [failure, retrying];
}

final class AdminSettingsReady extends AdminSettingsState {
  const AdminSettingsReady(
    this.data, {
    this.pending = const {},
    this.refused = const {},
    this.saving = false,
    this.refreshing = false,
    this.staleFailure,
    this.outcome,
  });

  final AdminSettings data;

  /// Chave e valor novo. Nulo volta ao padrão.
  final Map<String, Object?> pending;

  /// Pendentes que o app ou o servidor recusou.
  final Map<String, RefusedField> refused;
  final bool saving, refreshing;

  /// A última releitura falhou e [data] é a anterior.
  final Failure? staleFailure;
  final AdminSaveOutcome? outcome;

  @override
  List<Object?> get props => [
    data,
    pending,
    refused,
    saving,
    refreshing,
    staleFailure,
    outcome,
  ];
}

/// A configuração da plataforma em edição. Nada vai ao servidor antes de
/// [AdminSettingsSaveRequested], e tudo vai em uma gravação só.
class AdminSettingsBloc extends Bloc<AdminSettingsEvent, AdminSettingsState> {
  AdminSettingsBloc({
    required this._load,
    required this._save,
    required this._onSaved,
  }) : super(const AdminSettingsLoading()) {
    on<AdminSettingsRequested>(_requested, transformer: restartable());
    on<AdminSettingEdited>(
      (event, emit) => _edit(event.key, event.value, emit),
    );
    on<AdminSettingReset>((event, emit) => _edit(event.key, null, emit));
    on<AdminSettingsDiscarded>(_discarded);
    on<AdminSettingsSaveRequested>(_saved, transformer: droppable());
  }

  final LoadAdminSettings _load;
  final SaveAdminSettings _save;

  /// O app relê a configuração que usa.
  final void Function() _onSaved;

  /// Cada gravação invalida as leituras que começaram antes dela.
  int _saves = 0;

  Future<void> _requested(
    AdminSettingsRequested _,
    Emitter<AdminSettingsState> emit,
  ) async {
    final before = state;
    if (before is AdminSettingsReady) {
      if (before.saving) return;
      emit(_copy(before, refreshing: true));
    } else if (before is AdminSettingsFailed) {
      emit(AdminSettingsFailed(before.failure, retrying: true));
    }
    final saves = _saves;
    final result = await _load();
    if (emit.isDone || saves != _saves) return;
    final now = state;
    final kept = now is AdminSettingsReady ? now : null;
    emit(switch (result) {
      Success(:final data) => _on(
        data,
        kept?.pending ?? const {},
        kept?.outcome,
      ),
      Err(:final failure) when kept != null => _copy(
        kept,
        staleFailure: failure,
      ),
      Err(:final failure) => AdminSettingsFailed(failure),
    });
  }

  void _edit(String key, Object? value, Emitter<AdminSettingsState> emit) {
    final now = state;
    if (now is! AdminSettingsReady || now.saving || now.data.fromDeploy) return;
    emit(
      _on(
        now.data,
        {...now.pending, key: value},
        null,
        refused: {...now.refused}..remove(key),
        refreshing: now.refreshing,
        staleFailure: now.staleFailure,
      ),
    );
  }

  void _discarded(AdminSettingsDiscarded _, Emitter<AdminSettingsState> emit) {
    final now = state;
    if (now is! AdminSettingsReady || now.saving) return;
    emit(_copy(now, pending: const {}, refused: const {}));
  }

  Future<void> _saved(
    AdminSettingsSaveRequested _,
    Emitter<AdminSettingsState> emit,
  ) async {
    final now = state;
    if (now is! AdminSettingsReady || now.pending.isEmpty) return;
    if (crossProblems(now.data, now.pending).isNotEmpty) {
      return emit(_copy(now, outcome: const AdminSaveRefused()));
    }
    _saves++;
    emit(AdminSettingsReady(now.data, pending: now.pending, saving: true));
    final result = await _save(
      baseRevision: now.data.revision,
      changes: now.pending,
    );
    if (result case Success(:final data)) {
      // Vale mesmo com a tela já fechada.
      _onSaved();
      if (!emit.isDone) {
        emit(AdminSettingsReady(data, outcome: const AdminSaveDone()));
      }
      return;
    }
    final failure = result.failureOrNull!;
    if (failure is ConflictFailure) {
      final AdminSettings? current = (await _load()).dataOrNull;
      if (emit.isDone) return;
      if (failure.code == AdminConflict.settingsFromDeploy) {
        final data = current ?? now.data;
        return emit(
          AdminSettingsReady(
            AdminSettings(
              revision: data.revision,
              settings: data.settings,
              fromDeploy: true,
            ),
            outcome: const AdminSaveFromDeploy(),
          ),
        );
      }
      return emit(
        _on(
          current ?? now.data,
          now.pending,
          AdminSaveConflict(reloaded: current != null),
        ),
      );
    }
    if (emit.isDone) return;
    emit(
      AdminSettingsReady(
        now.data,
        pending: now.pending,
        refused: {
          if (failure is RefusedFailure)
            for (final field in failure.fields) field.key: field,
        },
        outcome: failure is RefusedFailure
            ? const AdminSaveRefused()
            : AdminSaveFailed(failure),
      ),
    );
  }

  /// [data] com as pendentes que ainda mudam alguma coisa.
  static AdminSettingsReady _on(
    AdminSettings data,
    Map<String, Object?> pending,
    AdminSaveOutcome? outcome, {
    Map<String, RefusedField> refused = const {},
    bool refreshing = false,
    Failure? staleFailure,
  }) {
    final kept = {
      if (!data.fromDeploy)
        for (final setting in data.settings)
          if (pending.containsKey(setting.key) &&
              (pending[setting.key] == null
                  ? setting.origin == SettingOrigin.platform
                  : !sameSetting(pending[setting.key], setting.value)))
            setting.key: pending[setting.key],
    };
    return AdminSettingsReady(
      data,
      pending: kept,
      refused: {
        for (final MapEntry(:key, :value) in refused.entries)
          // As contradições são sempre conferidas de novo.
          if (kept.containsKey(key) && value.code != 'cross_check') key: value,
        ...crossProblems(data, kept),
      },
      refreshing: refreshing,
      staleFailure: staleFailure,
      outcome: outcome,
    );
  }

  static AdminSettingsReady _copy(
    AdminSettingsReady from, {
    Map<String, Object?>? pending,
    Map<String, RefusedField>? refused,
    bool refreshing = false,
    Failure? staleFailure,
    AdminSaveOutcome? outcome,
  }) => AdminSettingsReady(
    from.data,
    pending: pending ?? from.pending,
    refused: refused ?? from.refused,
    refreshing: refreshing,
    staleFailure: staleFailure,
    outcome: outcome,
  );
}
