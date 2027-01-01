import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/auth/data/models/user_profile_model.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';

final class CloudProfileResolution {
  const CloudProfileResolution({
    required this.profile,
    required this.existedBefore,
  });

  final UserProfileModel profile;
  final bool existedBefore;
}

abstract interface class AuthRemoteDataSource {
  Stream<User?> authStateChanges();
  User? get currentUser;

  /// Performs Google Sign-In on Web (popup) or Android/iOS (`google_sign_in` v7).
  Future<User> signInWithGoogle();

  Future<void> signOut();

  /// Reads `/users/{uid}` from the named Firestore database. If missing, atomically
  /// creates it using a [WriteBatch] stamped with `ownerId`, `createdAt`, `updatedAt`.
  Future<CloudProfileResolution> fetchOrCreateUserProfile({
    required User user,
    required UserProfileEntity localFallback,
  });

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
  });
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._firebaseAuth, this._firestore);

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  bool _googleSignInInitialized = false;

  @override
  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  @override
  User? get currentUser => _firebaseAuth.currentUser;

  @override
  Future<User> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider()..addScope('email');
      final credential = await _firebaseAuth.signInWithPopup(provider);
      final user = credential.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'null-user',
          message: 'Não foi possível obter os dados da conta Google.',
        );
      }
      return user;
    }

    if (!_googleSignInInitialized) {
      await GoogleSignIn.instance.initialize(
        serverClientId: EnvConfig.googleServerClientId,
      );
      _googleSignInInitialized = true;
    }

    final googleAccount = await GoogleSignIn.instance.authenticate();
    final idToken = googleAccount.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'Não foi possível entrar com o Google. Tente novamente.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final user = userCredential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'null-user',
        message: 'Não foi possível entrar com o Google. Tente novamente.',
      );
    }
    return user;
  }

  @override
  Future<void> signOut() async {
    if (!kIsWeb && _googleSignInInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Ignore platform sign-out errors and proceed with Firebase sign-out.
      }
    }
    await _firebaseAuth.signOut();
  }

  @override
  Future<CloudProfileResolution> fetchOrCreateUserProfile({
    required User user,
    required UserProfileEntity localFallback,
  }) async {
    final access = SessionAccess.forAuth(_firebaseAuth);
    final generation = access.generation;
    void check() {
      if (!access.allows(user.uid, generation) ||
          currentUser?.uid != user.uid) {
        throw StateError('Sessão alterada');
      }
    }

    check();
    final docRef = _firestore.collection('users').doc(user.uid);
    final snapshot = await docRef.get();
    check();

    if (snapshot.exists && snapshot.data() != null) {
      return CloudProfileResolution(
        profile: UserProfileModel.fromFirestore(
          snapshot.data()!,
          documentId: user.uid,
        ),
        existedBefore: true,
      );
    }

    final email = user.email ?? '';
    final displayName =
        (user.displayName != null && user.displayName!.trim().isNotEmpty)
        ? user.displayName!.trim()
        : (email.isNotEmpty ? email.split('@').first : 'Investidor');

    final now = DateTime.now().toUtc();
    final newModel = UserProfileModel(
      ownerId: user.uid,
      displayName: displayName,
      email: email,
      initials: AppFormatters.computeInitials(displayName),
      theme: localFallback.theme.value,
      density: localFallback.density.value,
      startMasked: localFallback.startMasked,
      textScale: localFallback.textScale,
      highContrast: localFallback.highContrast,
      reduceMotion: localFallback.reduceMotion,
      createdAt: now,
      updatedAt: now,
    );

    final batch = _firestore.batch();
    batch.set(docRef, newModel.toFirestore(isCreate: true));
    await batch.commit();
    check();

    return CloudProfileResolution(profile: newModel, existedBefore: false);
  }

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
  }) async {
    final access = SessionAccess.forAuth(_firebaseAuth);
    final generation = access.generation;
    void check() {
      if (!access.allows(uid, generation) || currentUser?.uid != uid) {
        throw StateError('Sessão alterada');
      }
    }

    check();
    final docRef = _firestore.collection('users').doc(uid);
    final updates = <String, dynamic>{
      'ownerId': uid,
      'updatedAt': FieldValue.serverTimestamp(),
      if (theme != null) 'theme': theme.value,
      if (density != null) 'density': density.value,
      'startMasked': ?startMasked,
      'textScale': ?textScale,
      'highContrast': ?highContrast,
      'reduceMotion': ?reduceMotion,
      'analyticsEnabled': ?analyticsEnabled,
      'analyticsNoticeSeen': ?analyticsNoticeSeen,
    };

    await docRef.set(updates, SetOptions(merge: true));
    check();
    final updatedSnap = await docRef.get();
    check();
    return UserProfileModel.fromFirestore(
      updatedSnap.data() ?? <String, dynamic>{},
      documentId: uid,
    );
  }
}
