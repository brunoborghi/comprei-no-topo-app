import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(
    this._authRepository,
    this._signInWithGoogle,
    this._continueAsGuest,
    this._signOut,
  ) : super(AuthState.initial()) {
    on<AuthStarted>(_onStarted, transformer: restartable());
    on<AuthSignInWithGoogleRequested>(
      _onSignInWithGoogle,
      transformer: droppable(),
    );
    on<AuthContinueAsGuestRequested>(
      _onContinueAsGuest,
      transformer: droppable(),
    );
    on<AuthSignOutRequested>(_onSignOut, transformer: droppable());
    on<AuthErrorDismissed>(_onErrorDismissed);
    on<AuthPreferencesRequested>(
      _onPreferencesRequested,
      transformer: sequential(),
    );
    on<AuthMeasurementChosen>(_onMeasurementChosen);
    on<AuthMeasurementNoticeSeen>(
      _onMeasurementNoticeSeen,
      transformer: droppable(),
    );
  }

  final AuthRepository _authRepository;
  final SignInWithGoogleUseCase _signInWithGoogle;
  final ContinueAsGuestUseCase _continueAsGuest;
  final SignOutUseCase _signOut;
  int _epoch = 0;

  /// A última escolha da pessoa, que uma gravação anterior não pode desfazer.
  bool? _measurement;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    await emit.forEach<AuthSessionEntity>(
      _authRepository.watchAuthSession(),
      onData: (session) {
        if (session.isForbidden) {
          return state.copyWith(
            status: AuthStatus.forbidden,
            session: session,
            errorMessage: session.forbiddenReason ?? CntFailureCopy.noAccess,
          );
        }
        return state.copyWith(
          status: session.isAuthenticated
              ? AuthStatus.authenticated
              : AuthStatus.guest,
          session: session,
          clearError: true,
        );
      },
      onError: (_, _) => state.copyWith(
        session: AuthSessionEntity.guest(),
        status: AuthStatus.guest,
        errorMessage: 'Não foi possível sincronizar a sessão. Entre com uma conta Google autorizada.',
      ),
    );
  }

  Future<void> _onSignInWithGoogle(
    AuthSignInWithGoogleRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.authenticating, clearError: true));

    final epoch = _epoch;
    final result = await _signInWithGoogle();
    if (epoch != _epoch || emit.isDone) return;
    result.fold(
      onSuccess: (session) {
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            session: session,
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        if (failure is AuthFailure && failure.isForbidden) {
          emit(
            state.copyWith(
              status: AuthStatus.forbidden,
              session: AuthSessionEntity.forbidden(
                email: failure.email,
                reason: failure.message,
              ),
              errorMessage: failure.message,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: state.isAuthenticated
                ? AuthStatus.authenticated
                : AuthStatus.guest,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  Future<void> _onContinueAsGuest(
    AuthContinueAsGuestRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _continueAsGuest();
    result.fold(
      onSuccess: (session) {
        emit(
          state.copyWith(
            status: AuthStatus.guest,
            session: session,
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: AuthStatus.guest,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    _epoch++;
    final ownerId = state.isAuthenticated
        ? state.session.profile.ownerId
        : null;
    emit(
      AuthState(status: AuthStatus.loading, session: AuthSessionEntity.guest()),
    );
    final result = await _signOut(ownerId: ownerId);
    result.fold(
      onSuccess: (_) {
        emit(
          state.copyWith(
            status: AuthStatus.guest,
            session: AuthSessionEntity.guest(),
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        if (failure is AuthFailure && failure.isForbidden) {
          emit(
            state.copyWith(
              status: AuthStatus.forbidden,
              session: AuthSessionEntity.forbidden(
                email: failure.email,
                reason: failure.message,
              ),
              errorMessage: failure.message,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: state.isAuthenticated
                ? AuthStatus.authenticated
                : AuthStatus.guest,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  void _onErrorDismissed(AuthErrorDismissed event, Emitter<AuthState> emit) {
    emit(state.copyWith(clearError: true));
  }

  Future<void> _onPreferencesRequested(
    AuthPreferencesRequested event,
    Emitter<AuthState> emit,
  ) async {
    final owner = state.session.profile.ownerId;
    final epoch = _epoch;
    if (event.ownerId != null && event.ownerId != owner) return;
    emit(state.copyWith(preferenceStatus: 'saving'));
    final result = await _authRepository.updatePreferences(
      theme: event.theme,
      density: event.density,
      startMasked: event.startMasked,
      textScale: event.textScale,
      highContrast: event.highContrast,
      reduceMotion: event.reduceMotion,
      analyticsEnabled: event.analyticsEnabled,
    );
    if (emit.isDone ||
        epoch != _epoch ||
        state.session.profile.ownerId != owner) {
      return;
    }
    result.fold(
      onSuccess: (profile) {
        emit(
          state.copyWith(
            preferenceStatus: state.isAuthenticated ? 'confirmed' : 'local',
            lastPreferenceSync: state.isAuthenticated ? DateTime.now() : null,
            session: AuthSessionEntity(
              mode: state.session.mode,
              profile: state.session.profile.copyWith(
                theme: event.theme == null ? null : profile.theme,
                density: event.density == null ? null : profile.density,
                textScale: event.textScale == null ? null : profile.textScale,
                startMasked: event.startMasked == null
                    ? null
                    : profile.startMasked,
                highContrast: event.highContrast == null
                    ? null
                    : profile.highContrast,
                reduceMotion: event.reduceMotion == null
                    ? null
                    : profile.reduceMotion,
                analyticsEnabled: event.analyticsEnabled == null
                    ? null
                    : profile.analyticsEnabled && (_measurement ?? true),
                ownerId: state.session.profile.ownerId,
                displayName: state.session.profile.displayName,
                email: state.session.profile.email,
                initials: state.session.profile.initials,
                photoUrl: state.session.profile.photoUrl,
                isGuest: state.session.profile.isGuest,
              ),
              hasExistingCloudProfile: state.session.hasExistingCloudProfile,
              backendAuth: state.session.backendAuth,
              forbiddenEmail: state.session.forbiddenEmail,
              forbiddenReason: state.session.forbiddenReason,
            ),
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            preferenceStatus: 'failed',
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  bool _owns(String ownerId) =>
      state.isAuthenticated && state.session.profile.ownerId == ownerId;

  AuthState _withProfile(UserProfileEntity profile) => state.copyWith(
    session: AuthSessionEntity(
      mode: state.session.mode,
      profile: profile,
      hasExistingCloudProfile: state.session.hasExistingCloudProfile,
      backendAuth: state.session.backendAuth,
      forbiddenEmail: state.session.forbiddenEmail,
      forbiddenReason: state.session.forbiddenReason,
    ),
  );

  /// Fora da fila das preferências, que pode estar à espera da rede. Se a
  /// gravação falhar, a medição continua desligada nesta sessão.
  void _onMeasurementChosen(
    AuthMeasurementChosen event,
    Emitter<AuthState> emit,
  ) {
    if (!_owns(event.ownerId)) return;
    _measurement = event.enabled;
    if (!event.enabled) {
      emit(
        _withProfile(state.session.profile.copyWith(analyticsEnabled: false)),
      );
    }
    add(
      AuthPreferencesRequested(
        ownerId: event.ownerId,
        analyticsEnabled: event.enabled,
      ),
    );
  }

  /// Em silêncio: a pessoa não pediu esta gravação. Sem ela, o aviso só volta
  /// em outro aparelho, e este tenta de novo na próxima entrada.
  Future<void> _onMeasurementNoticeSeen(
    AuthMeasurementNoticeSeen event,
    Emitter<AuthState> emit,
  ) async {
    if (!_owns(event.ownerId)) return;
    final result = await _authRepository.updatePreferences(
      analyticsNoticeSeen: true,
    );
    if (emit.isDone || !_owns(event.ownerId) || result is! Success) return;
    emit(
      _withProfile(state.session.profile.copyWith(analyticsNoticeSeen: true)),
    );
  }
}
