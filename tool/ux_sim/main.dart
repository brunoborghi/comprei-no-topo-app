// Simulação local para auditoria de UX. App real, sessão e dados fictícios.
// ignore_for_file: unawaited_futures
// Não usa Firebase nem a API publicada. Ver tool/ux_sim/README.md.
import 'dart:async';

import 'package:comprei_no_topo_app/app/app.dart';
import 'package:comprei_no_topo_app/core/analytics/analytics.dart';
import 'package:comprei_no_topo_app/core/analytics/noop_analytics.dart';
import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/auth/data/models/user_profile_model.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/journey/data/datasources/journey_settings_store.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/notices/data/repositories/notices_repository_impl.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/notices_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/data/datasources/cerrado_notes_store.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _uid = 'sim-user';

class _User implements User {
  @override
  String get uid => _uid;
  @override
  String? get email => 'marina.exemplo@example.com';
  @override
  String? get displayName => 'Marina Exemplo';
  @override
  String? get photoURL => null;
  @override
  bool get emailVerified => true;
  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'sim-token';
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Auth implements FirebaseAuth {
  final _changes = StreamController<User?>.broadcast();
  User? _user = _User();
  @override
  User? get currentUser => _user;
  @override
  Stream<User?> authStateChanges() async* {
    yield _user;
    yield* _changes.stream;
  }

  void signIn() => _changes.add(_user = _User());
  @override
  Future<void> signOut() async => _changes.add(_user = null);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Firestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AuthSource implements AuthRemoteDataSource {
  _AuthSource(this._auth);
  final _Auth _auth;
  UserProfileModel _profile = UserProfileModel(
    ownerId: _uid,
    displayName: 'Marina Exemplo',
    email: 'marina.exemplo@example.com',
    initials: 'ME',
    theme: Uri.base.queryParameters['theme'] ?? 'dark',
    density: 'confortavel',
    startMasked: false,
    textScale: int.tryParse(Uri.base.queryParameters['scale'] ?? '') ?? 100,
    createdAt: DateTime.utc(2025),
    updatedAt: DateTime.utc(2025),
  );
  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();
  @override
  User? get currentUser => _auth.currentUser;
  @override
  Future<User> signInWithGoogle() async {
    _auth.signIn();
    return _auth.currentUser!;
  }

  @override
  Future<void> signOut() => _auth.signOut();
  @override
  Future<CloudProfileResolution> fetchOrCreateUserProfile({
    required User user,
    required UserProfileEntity localFallback,
  }) async => CloudProfileResolution(profile: _profile, existedBefore: true);
  @override
  Future<UserProfileModel> updateUserPreferences({
    required String uid,
    AppThemePreference? theme,
    AppDensityPreference? density,
    bool? startMasked,
    int? textScale,
    bool? highContrast,
    bool? reduceMotion,
    bool? analyticsEnabled,
    bool? analyticsNoticeSeen,
  }) async => _profile = UserProfileModel(
    ownerId: _uid,
    displayName: _profile.displayName,
    email: _profile.email,
    initials: _profile.initials,
    theme: theme?.value ?? _profile.theme,
    density: density?.value ?? _profile.density,
    startMasked: startMasked ?? _profile.startMasked,
    textScale: textScale ?? _profile.textScale,
    highContrast: highContrast ?? _profile.highContrast,
    reduceMotion: reduceMotion ?? _profile.reduceMotion,
    analyticsEnabled: analyticsEnabled ?? _profile.analyticsEnabled,
    analyticsNoticeSeen: analyticsNoticeSeen ?? _profile.analyticsNoticeSeen,
    createdAt: _profile.createdAt,
    updatedAt: DateTime.now().toUtc(),
  );
}

class _Notes implements CerradoNotesStore {
  Map<String, dynamic> _doc = {
    'cerradoNotes': {'ITSA4': 8, 'WEGE3': 9, 'PETR4': 5, 'HGLG11': 7},
  };
  @override
  Future<Map<String, dynamic>?> read(String owner) async => _doc;
  @override
  Future<Result<Map<String, int>>> transact(
    String owner, {
    required void Function() verifySession,
    required DecideNotes decide,
  }) async {
    verifySession();
    final result = decide(_doc);
    if (result case Success(:final data)) _doc = {'cerradoNotes': data};
    return result;
  }
}

/// Modo rua desligado. As gravações falham: não há Firestore.
class _Street extends StreetRemoteDataSource {
  const _Street(super.firestore);
  @override
  Future<StreetAccount> read(String ownerId) async => StreetAccount();
  @override
  Future<StreetSettings> readSettings(String ownerId) async =>
      const StreetSettings();
}

/// Nenhum aviso.
class _Notices extends NoticesRepositoryImpl {
  const _Notices(super.firestore);
  @override
  Stream<Result<List<NoticeEntity>>> watch(String ownerId) =>
      Stream.value(const Success([]));
}

/// Conta sem degraus de renda nem fechamentos.
class _Journey extends JourneySettingsStore {
  const _Journey(super.firestore);
  @override
  Future<Map<String, dynamic>?> read(String owner) async => {'ownerId': owner};
}

/// Alertas de preço ficam no armazenamento local da simulação.
class _Market extends LiveMarketRepositoryImpl {
  _Market(super.dio, super.firestore, super.prefs);
  @override
  Stream<List<PriceAlertEntity>> watchPriceAlerts({
    required String ownerId,
    required bool isAuthenticated,
  }) => super.watchPriceAlerts(ownerId: 'guest', isAuthenticated: false);
  @override
  Future<Result<PriceAlertEntity>> upsertPriceAlert({
    required String ownerId,
    required bool isAuthenticated,
    required PriceAlertEntity alert,
  }) => super.upsertPriceAlert(
    ownerId: 'guest',
    isAuthenticated: false,
    alert: alert,
  );
  @override
  Future<Result<void>> deletePriceAlert({
    required String ownerId,
    required bool isAuthenticated,
    required String alertId,
  }) => super.deletePriceAlert(
    ownerId: 'guest',
    isAuthenticated: false,
    alertId: alertId,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final host = Uri.parse(EnvConfig.apiBaseUrl).host;
  if (host != 'localhost' && host != '127.0.0.1') {
    throw StateError('A simulação só aceita API local.');
  }
  LucideIcons.forceCompileTimeTreeShaking();
  await initializeDateFormatting('pt_BR');
  await configureDependencies();
  final auth = _Auth();
  final firestore = _Firestore();
  getIt
    // Nunca mede, nem compilada com ANALYTICS=on.
    ..unregister<Analytics>()
    ..registerSingleton<Analytics>(const NoopAnalytics())
    ..unregister<FirebaseAuth>()
    ..registerSingleton<FirebaseAuth>(auth)
    ..unregister<FirebaseFirestore>()
    ..registerSingleton<FirebaseFirestore>(firestore)
    ..unregister<AuthRemoteDataSource>()
    ..registerSingleton<AuthRemoteDataSource>(_AuthSource(auth))
    ..unregister<CerradoNotesStore>()
    ..registerSingleton<CerradoNotesStore>(_Notes())
    ..unregister<StreetRemoteDataSource>()
    ..registerSingleton<StreetRemoteDataSource>(_Street(firestore))
    ..unregister<NoticesRepository>()
    ..registerSingleton<NoticesRepository>(_Notices(firestore))
    ..unregister<JourneySettingsStore>()
    ..registerSingleton<JourneySettingsStore>(_Journey(firestore))
    ..unregister<LiveMarketRepository>()
    ..registerLazySingleton<LiveMarketRepository>(
      () => _Market(getIt<Dio>(), firestore, getIt<SharedPreferences>()),
    );
  runApp(const CompreiNoTopoApp());
}
