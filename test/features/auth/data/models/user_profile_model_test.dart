import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/auth/data/models/user_profile_model.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserProfileModel (firestore-contract.json)', () {
    test('parses complete Firestore document with Timestamp fields', () {
      final created = DateTime.utc(2026, 1, 10, 12, 0, 0);
      final updated = DateTime.utc(2026, 12, 18, 10, 0, 0);

      final model = UserProfileModel.fromFirestore({
        'ownerId': 'uid_123',
        'displayName': 'Bruno Investidor',
        'email': 'bruno@example.com',
        'initials': 'BI',
        'theme': 'light',
        'density': 'compacta',
        'startMasked': true,
        'classTargets': {'Ações BR': 40, 'FIIs': 30.5},
        'cerradoNotes': {'WEGE3': 14},
        'watchlistIds': ['ITUB4', 'NVDA'],
        'compareTickers': ['WEGE3', 'ITUB4'],
        'createdAt': Timestamp.fromDate(created),
        'updatedAt': Timestamp.fromDate(updated),
      }, documentId: 'uid_123');

      final entity = model.toEntity();
      expect(entity.ownerId, 'uid_123');
      expect(entity.displayName, 'Bruno Investidor');
      expect(entity.email, 'bruno@example.com');
      expect(entity.initials, 'BI');
      expect(entity.theme, AppThemePreference.light);
      expect(entity.density, AppDensityPreference.compacta);
      expect(entity.startMasked, isTrue);
      expect(entity.textScale, 100);
      expect(entity.highContrast, isFalse);
      expect(entity.reduceMotion, isFalse);
      expect(
        model.toFirestore(isCreate: false),
        isNot(contains('classTargets')),
      );
      expect(entity.cerradoNotes, {'WEGE3': 14});
      expect(entity.watchlistIds, ['ITUB4', 'NVDA']);
      expect(entity.compareTickers, ['WEGE3', 'ITUB4']);
      expect(entity.createdAt, created);
      expect(entity.updatedAt, updated);
      expect(entity.isGuest, isFalse);
    });

    test('a medição ausente vale ligada, com o aviso por ver', () {
      UserProfileEntity read(Map<String, dynamic> extra) =>
          UserProfileModel.fromFirestore({
            'email': 'a@example.com',
            ...extra,
          }, documentId: 'a').toEntity();
      expect(read({}).analyticsEnabled, isTrue);
      expect(read({}).analyticsNoticeSeen, isFalse);
      final chosen = read({
        'analyticsEnabled': false,
        'analyticsNoticeSeen': true,
      });
      expect(chosen.analyticsEnabled, isFalse);
      expect(chosen.analyticsNoticeSeen, isTrue);
      // As regras antigas do banco recusam o perfil que traz estes campos.
      for (final isCreate in [true, false]) {
        final written = UserProfileModel.fromEntity(chosen)
            .toFirestore(isCreate: isCreate);
        expect(
          written.keys.where((key) => key.startsWith('analytics')),
          isEmpty,
        );
      }
    });

    test(
      'tolerates legacy Firestore documents with missing optional fields',
      () {
        final model = UserProfileModel.fromFirestore(const <String, dynamic>{
          'email': 'legacy@example.com',
        }, documentId: 'uid_legacy');

        expect(model.ownerId, 'uid_legacy');
        expect(model.displayName, 'legacy');
        expect(model.initials, 'LE');
        expect(model.theme, 'dark');
        expect(model.density, 'confortavel');
        expect(model.startMasked, isFalse);
        expect(model.textScale, 100);
        expect(model.highContrast, isFalse);
        expect(model.reduceMotion, isFalse);
        expect(model.watchlistIds, isEmpty);

        final entity = model.toEntity();
        expect(entity.textScale, 100);
        expect(entity.highContrast, isFalse);
        expect(entity.reduceMotion, isFalse);
        expect(entity.theme, AppThemePreference.dark);
        expect(entity.density, AppDensityPreference.confortavel);
      },
    );

    test('hydrates accessibility fields from a complete profile document', () {
      final model = UserProfileModel.fromFirestore({
        'ownerId': 'uid_a11y',
        'displayName': 'Bruno',
        'email': 'bruno@example.com',
        'initials': 'BR',
        'theme': 'light',
        'density': 'compacta',
        'startMasked': true,
        'textScale': 150,
        'highContrast': true,
        'reduceMotion': true,
      }, documentId: 'uid_a11y');

      final entity = model.toEntity();
      expect(entity.theme, AppThemePreference.light);
      expect(entity.density, AppDensityPreference.compacta);
      expect(entity.startMasked, isTrue);
      expect(entity.textScale, 150);
      expect(entity.highContrast, isTrue);
      expect(entity.reduceMotion, isTrue);
    });

    test('toFirestore stamps serverTimestamp on create and omits createdAt on update', () {
      final entity = UserProfileEntity(
        ownerId: 'uid_abc',
        displayName: 'A' * 120, // exceeds 80 maxLength
        email: 'user@example.com',
        initials: 'ABCDEF', // exceeds 4 maxLength
        theme: AppThemePreference.dark,
        density: AppDensityPreference.confortavel,
        startMasked: false,
        compareTickers: List.generate(12, (i) => 'T$i'), // exceeds 8 maxItems
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 2),
      );

      final model = UserProfileModel.fromEntity(entity);
      final createMap = model.toFirestore(isCreate: true);
      final updateMap = model.toFirestore(isCreate: false);

      expect((createMap['displayName'] as String).length, 80);
      expect((createMap['initials'] as String).length, 4);
      expect((createMap['compareTickers'] as List).length, 8);
      expect(createMap['createdAt'], isA<FieldValue>());
      expect(createMap['updatedAt'], isA<FieldValue>());

      expect(updateMap.containsKey('createdAt'), isFalse);
      expect(updateMap['updatedAt'], isA<FieldValue>());
    });
  });
}
