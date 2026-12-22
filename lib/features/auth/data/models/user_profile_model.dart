import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';

/// Firestore DTO for `/users/{userId}` mapped 1:1 to
/// `openspec/contracts/firestore-contract.json`.
final class UserProfileModel {
  const UserProfileModel({
    required this.ownerId,
    required this.displayName,
    required this.email,
    required this.initials,
    required this.theme,
    required this.density,
    required this.startMasked,
    this.textScale = 100,
    this.highContrast = false,
    this.reduceMotion = false,
    required this.createdAt,
    required this.updatedAt,
    this.classTargets = const {},
    this.cerradoNotes = const {},
    this.watchlistIds = const [],
    this.compareTickers = const [],
  });

  final String ownerId;
  final String displayName;
  final String email;
  final String initials;
  final String theme;
  final String density;
  final bool startMasked;
  final int textScale;
  final bool highContrast;
  final bool reduceMotion;
  final Map<String, double> classTargets;
  final Map<String, int> cerradoNotes;
  final List<String> watchlistIds;
  final List<String> compareTickers;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory UserProfileModel.fromEntity(UserProfileEntity entity) {
    return UserProfileModel(
      ownerId: _clamp(entity.ownerId, 128),
      displayName: _clamp(entity.displayName, 80),
      email: _clamp(entity.email, 160),
      initials: _clamp(entity.initials, 4),
      theme: entity.theme.value,
      density: entity.density.value,
      startMasked: entity.startMasked,
      textScale: _parseTextScale(entity.textScale),
      highContrast: entity.highContrast,
      reduceMotion: entity.reduceMotion,
      classTargets: Map<String, double>.from(entity.classTargets),
      cerradoNotes: Map<String, int>.from(entity.cerradoNotes),
      watchlistIds: entity.watchlistIds.take(100).toList(growable: false),
      compareTickers: entity.compareTickers.take(8).toList(growable: false),
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Tolerant parser for Firestore documents (including legacy Web prototype docs).
  factory UserProfileModel.fromFirestore(
    Map<String, dynamic> map, {
    required String documentId,
  }) {
    final ownerId = _readString(map['ownerId'], fallback: documentId);
    final email = _readString(map['email'], fallback: '');
    final displayName = _readString(
      map['displayName'],
      fallback: email.isNotEmpty ? email.split('@').first : 'Investidor',
    );
    final initials = _readString(
      map['initials'],
      fallback: AppFormatters.computeInitials(displayName),
    );

    return UserProfileModel(
      ownerId: _clamp(ownerId, 128),
      displayName: _clamp(displayName, 80),
      email: _clamp(email, 160),
      initials: _clamp(initials, 4),
      theme: AppThemePreference.fromContract(map['theme'] as String?).value,
      density: AppDensityPreference.fromContract(map['density'] as String?)
          .value,
      startMasked: map['startMasked'] is bool
          ? map['startMasked'] as bool
          : false,
      textScale: _parseTextScale(map['textScale']),
      highContrast: map['highContrast'] is bool
          ? map['highContrast'] as bool
          : false,
      reduceMotion: map['reduceMotion'] is bool
          ? map['reduceMotion'] as bool
          : false,
      classTargets: _parseDoubleMap(map['classTargets']),
      cerradoNotes: _parseIntMap(map['cerradoNotes']),
      watchlistIds: _parseStringList(map['watchlistIds'], maxItems: 100),
      compareTickers: _parseStringList(map['compareTickers'], maxItems: 8),
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
    );
  }

  /// Serializes to Firestore map adhering strictly to contract limits and server timestamps.
  Map<String, dynamic> toFirestore({required bool isCreate}) {
    return <String, dynamic>{
      'ownerId': _clamp(ownerId, 128),
      'displayName': _clamp(displayName, 80),
      'email': _clamp(email, 160),
      'initials': _clamp(initials, 4),
      'theme': AppThemePreference.fromContract(theme).value,
      'density': AppDensityPreference.fromContract(density).value,
      'startMasked': startMasked,
      'textScale': _parseTextScale(textScale),
      'highContrast': highContrast,
      'reduceMotion': reduceMotion,
      if (classTargets.isNotEmpty) 'classTargets': classTargets,
      if (cerradoNotes.isNotEmpty) 'cerradoNotes': cerradoNotes,
      if (watchlistIds.isNotEmpty)
        'watchlistIds': watchlistIds.take(100).toList(growable: false),
      if (compareTickers.isNotEmpty)
        'compareTickers': compareTickers.take(8).toList(growable: false),
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserProfileEntity toEntity() {
    return UserProfileEntity(
      ownerId: ownerId,
      displayName: displayName,
      email: email,
      initials: initials,
      theme: AppThemePreference.fromContract(theme),
      density: AppDensityPreference.fromContract(density),
      startMasked: startMasked,
      textScale: _parseTextScale(textScale),
      highContrast: highContrast,
      reduceMotion: reduceMotion,
      classTargets: classTargets,
      cerradoNotes: cerradoNotes,
      watchlistIds: watchlistIds,
      compareTickers: compareTickers,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isGuest: false,
    );
  }

  static int _parseTextScale(Object? raw) {
    final value = raw is int
        ? raw
        : raw is num
        ? raw.toInt()
        : 100;
    const steps = {100, 115, 130, 150, 200};
    return steps.contains(value) ? value : 100;
  }

  static String _clamp(String value, int maxLength) {
    final trimmed = value.trim();
    return trimmed.length > maxLength
        ? trimmed.substring(0, maxLength)
        : trimmed;
  }

  static String _readString(Object? raw, {required String fallback}) {
    if (raw is String && raw.trim().isNotEmpty) return raw.trim();
    return fallback;
  }

  static DateTime _parseDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate().toUtc();
    if (raw is DateTime) return raw.toUtc();
    if (raw is String) {
      return DateTime.tryParse(raw)?.toUtc() ?? DateTime.now().toUtc();
    }
    return DateTime.now().toUtc();
  }

  static Map<String, double> _parseDoubleMap(Object? raw) {
    if (raw is! Map) return const {};
    final result = <String, double>{};
    for (final entry in raw.entries) {
      final key = entry.key;
      final value = entry.value;
      if (key is String && value is num) {
        result[key] = value.toDouble();
      }
    }
    return result;
  }

  static Map<String, int> _parseIntMap(Object? raw) {
    if (raw is! Map) return const {};
    final result = <String, int>{};
    for (final entry in raw.entries) {
      final key = entry.key;
      final value = entry.value;
      if (key is String && value is num) {
        result[key] = value.toInt();
      }
    }
    return result;
  }

  static List<String> _parseStringList(Object? raw, {required int maxItems}) {
    if (raw is! List) return const [];
    return raw
        .whereType<String>()
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .take(maxItems)
        .toList(growable: false);
  }
}
