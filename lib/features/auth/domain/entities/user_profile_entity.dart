import 'package:comprei_no_topo_app/core/preferences/app_density_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:equatable/equatable.dart';

export 'package:comprei_no_topo_app/core/preferences/app_density_preference.dart';

/// Theme preference enum matching `openspec/contracts/firestore-contract.json`.
enum AppThemePreference {
  dark('dark'),
  light('light');

  const AppThemePreference(this.value);
  final String value;

  static AppThemePreference fromContract(String? raw) {
    return raw == 'light' ? AppThemePreference.light : AppThemePreference.dark;
  }
}

/// Domain representation of `/users/{userId}` from `openspec/contracts/firestore-contract.json`.
final class UserProfileEntity extends Equatable {
  const UserProfileEntity({
    required this.ownerId,
    required this.displayName,
    required this.email,
    required this.initials,
    this.photoUrl,
    required this.theme,
    required this.density,
    required this.startMasked,
    this.textScale = 100,
    this.highContrast = false,
    this.reduceMotion = false,
    required this.createdAt,
    required this.updatedAt,
    this.cerradoNotes = const {},
    this.watchlistIds = const [],
    this.compareTickers = const [],
    this.layout = const LayoutDocument(),
    this.analyticsEnabled = true,
    this.analyticsNoticeSeen = false,
    this.isGuest = false,
  });

  factory UserProfileEntity.guest({
    AppThemePreference theme = AppThemePreference.dark,
    AppDensityPreference density = AppDensityPreference.confortavel,
    bool startMasked = false,
    int textScale = 100,
    bool highContrast = false,
    bool reduceMotion = false,
  }) {
    final now = DateTime.now().toUtc();
    return UserProfileEntity(
      ownerId: 'guest',
      displayName: 'Conta',
      email: '',
      initials: 'CT',
      theme: theme,
      density: density,
      startMasked: startMasked,
      textScale: textScale,
      highContrast: highContrast,
      reduceMotion: reduceMotion,
      createdAt: now,
      updatedAt: now,
      isGuest: true,
    );
  }

  final String ownerId;
  final String displayName;
  final String email;
  final String initials;
  final String? photoUrl;
  final AppThemePreference theme;
  final AppDensityPreference density;
  final bool startMasked;
  final int textScale;
  final bool highContrast;
  final bool reduceMotion;
  final Map<String, int> cerradoNotes;
  final List<String> watchlistIds;
  final List<String> compareTickers;

  /// A organização das telas.
  final LayoutDocument layout;

  /// "Ajudar a melhorar o app". Vale pela conta, em todos os aparelhos.
  final bool analyticsEnabled;

  /// A conta já viu o aviso único de medição.
  final bool analyticsNoticeSeen;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isGuest;

  UserProfileEntity copyWith({
    String? ownerId,
    String? displayName,
    String? email,
    String? initials,
    String? photoUrl,
    AppThemePreference? theme,
    AppDensityPreference? density,
    bool? startMasked,
    int? textScale,
    bool? highContrast,
    bool? reduceMotion,
    Map<String, int>? cerradoNotes,
    List<String>? watchlistIds,
    List<String>? compareTickers,
    LayoutDocument? layout,
    bool? analyticsEnabled,
    bool? analyticsNoticeSeen,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isGuest,
  }) {
    return UserProfileEntity(
      ownerId: ownerId ?? this.ownerId,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      initials: initials ?? this.initials,
      photoUrl: photoUrl ?? this.photoUrl,
      theme: theme ?? this.theme,
      density: density ?? this.density,
      startMasked: startMasked ?? this.startMasked,
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      cerradoNotes: cerradoNotes ?? this.cerradoNotes,
      watchlistIds: watchlistIds ?? this.watchlistIds,
      compareTickers: compareTickers ?? this.compareTickers,
      layout: layout ?? this.layout,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      analyticsNoticeSeen: analyticsNoticeSeen ?? this.analyticsNoticeSeen,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  @override
  List<Object?> get props => [
    ownerId,
    displayName,
    email,
    initials,
    photoUrl,
    theme,
    density,
    startMasked,
    textScale,
    highContrast,
    reduceMotion,
    cerradoNotes,
    watchlistIds,
    compareTickers,
    layout,
    analyticsEnabled,
    analyticsNoticeSeen,
    createdAt,
    updatedAt,
    isGuest,
  ];
}
