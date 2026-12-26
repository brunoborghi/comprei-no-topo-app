import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Architectural Guard Test — enforces Clean Architecture dependency boundaries,
/// Design System token discipline, and security hygiene across the codebase.
void main() {
  group('Clean Architecture Dependency Guard', () {
    final featuresDir = Directory('lib/features');
    final libDir = Directory('lib');

    List<File> dartFilesUnderFeatureSegment(String segment) {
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

    List<File> allLibDartFiles() {
      if (!libDir.existsSync()) return const [];
      return libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) {
            final normalized = f.path.replaceAll('\\', '/');
            return normalized.endsWith('.dart') &&
                !normalized.endsWith('.g.dart') &&
                !normalized.endsWith('.config.dart');
          })
          .toList(growable: false);
    }

    test(
      'domain/ layer has zero imports of Flutter, Firebase, Dio, network, prefs, PDF, file_picker, data/, or presentation/',
      () {
        final forbidden = <String>[
          'package:flutter/',
          'package:material_ui/',
          'package:cloud_firestore/',
          'package:firebase_',
          'package:dio/',
          '/core/network/',
          'package:shared_preferences/',
          'package:pdf/',
          'package:file_picker/',
          '/data/',
          '/presentation/',
        ];

        final violations = <String>[];
        for (final file in dartFilesUnderFeatureSegment('domain')) {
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
              'Domain layer must remain pure Dart:\n${violations.join('\n')}',
        );
      },
    );

    test(
      'presentation/ layer has zero imports of data/, Firebase, Dio, SharedPreferences, PDF, or Excel',
      () {
        final forbidden = <String>[
          '/data/',
          'package:cloud_firestore/',
          'package:firebase_auth/',
          'package:dio/',
          'package:shared_preferences/',
          'package:pdf/',
          'package:excel/',
        ];

        final violations = <String>[];
        for (final file in dartFilesUnderFeatureSegment('presentation')) {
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
              'Presentation layer must depend on domain/ abstractions, not data/ or I/O packages:\n${violations.join('\n')}',
        );
      },
    );

    test('zero hardcoded Color(0x...) outside lib/core/theme/ and lib/widgetbook/', () {
      final violations = <String>[];
      for (final file in allLibDartFiles()) {
        final path = file.path.replaceAll('\\', '/');
        if (path.startsWith('lib/core/theme/') ||
            path.startsWith('lib/widgetbook/')) {
          continue;
        }
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.trimLeft().startsWith('//')) continue;
          if (line.contains('Color(0x')) {
            violations.add('$path:${i + 1} -> ${line.trim()}');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Use semantic CntColors tokens instead of hardcoded Color(0x...):\n${violations.join('\n')}',
      );
    });

    test('zero forbidden Material widgets or Material Icons in lib/', () {
      final rawMaterialPattern = RegExp(
        r'\b(FilterChip|ChoiceChip|SegmentedButton|AlertDialog)\s*\(',
      );
      final materialIconPattern = RegExp(r'\bIcons\.');
      final violations = <String>[];
      for (final file in allLibDartFiles()) {
        final path = file.path.replaceAll('\\', '/');
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.trimLeft().startsWith('//')) continue;
          if (rawMaterialPattern.hasMatch(line) ||
              materialIconPattern.hasMatch(line)) {
            violations.add('$path:${i + 1} -> ${line.trim()}');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Use Cnt design-system components and LucideIcons instead of raw Material primitives:\n${violations.join('\n')}',
      );
    });

    test('zero GoogleFonts calls in features/ or core/widgets/', () {
      final violations = <String>[];
      for (final file in allLibDartFiles()) {
        final path = file.path.replaceAll('\\', '/');
        if (!path.startsWith('lib/features/') &&
            !path.startsWith('lib/core/widgets/')) {
          continue;
        }
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.trimLeft().startsWith('//')) continue;
          if (line.contains('GoogleFonts.')) {
            violations.add('$path:${i + 1} -> ${line.trim()}');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Never invoke GoogleFonts.* inside widgets; use context.cntText:\n${violations.join('\n')}',
      );
    });

    test('zero FirebaseFirestore.instance without instanceFor and zero leaked API secrets in lib/', () {
      final defaultFirestore = RegExp(r'FirebaseFirestore\.instance\b(?!For)');
      final secrets = RegExp(r'\b(GEMINI_API_KEY|BRAPI_TOKEN)\b');
      final violations = <String>[];
      for (final file in allLibDartFiles()) {
        final path = file.path.replaceAll('\\', '/');
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.trimLeft().startsWith('//')) continue;
          if (defaultFirestore.hasMatch(line) || secrets.hasMatch(line)) {
            violations.add('$path:${i + 1} -> ${line.trim()}');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Security/Firestore hygiene violation in lib/:\n${violations.join('\n')}',
      );
    });
  });
}
