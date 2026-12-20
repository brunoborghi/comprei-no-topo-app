import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Architectural Guard Test — enforces Clean Architecture dependency boundaries
/// across all features on every CI run.
void main() {
  group('Clean Architecture Dependency Guard', () {
    final featuresDir = Directory('lib/features');

    List<File> dartFilesUnder(String segment) {
      if (!featuresDir.existsSync()) return const [];
      return featuresDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) {
            final normalized = f.path.replaceAll('\\', '/');
            return normalized.endsWith('.dart') &&
                normalized.contains('/$segment/');
          })
          .toList(growable: false);
    }

    test('domain/ layer has zero imports of Flutter, Firebase, Dio, data/, or presentation/', () {
      final forbidden = <String>[
        'package:flutter/',
        'package:material_ui/',
        'package:cloud_firestore/',
        'package:firebase_',
        'package:dio/',
        '/data/',
        '/presentation/',
      ];

      final violations = <String>[];
      for (final file in dartFilesUnder('domain')) {
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i].trim();
          if (!line.startsWith('import ')) continue;
          for (final bad in forbidden) {
            if (line.contains(bad)) {
              violations.add('${file.path}:${i + 1} -> $line');
            }
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason: 'Domain layer must remain pure Dart:\n${violations.join('\n')}',
      );
    });

    test('presentation/ layer has zero imports of data/, cloud_firestore, or firebase_auth', () {
      final forbidden = <String>[
        '/data/',
        'package:cloud_firestore/',
        'package:firebase_auth/',
      ];

      final violations = <String>[];
      for (final file in dartFilesUnder('presentation')) {
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i].trim();
          if (!line.startsWith('import ')) continue;
          for (final bad in forbidden) {
            if (line.contains(bad)) {
              violations.add('${file.path}:${i + 1} -> $line');
            }
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Presentation layer must depend on domain/ abstractions, not data/:\n${violations.join('\n')}',
      );
    });
  });
}
