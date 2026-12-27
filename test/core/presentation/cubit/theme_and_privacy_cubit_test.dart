import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeCubit', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('defaults to Obsidian Dark when no preference is stored', () {
      final cubit = ThemeCubit(SharedDevicePreferences(prefs));
      expect(cubit.state, ThemeMode.dark);
      expect(cubit.isDark, isTrue);
      cubit.close();
    });

    blocTest<ThemeCubit, ThemeMode>(
      'toggles between dark and light and persists to SharedPreferences',
      build: () => ThemeCubit(SharedDevicePreferences(prefs)),
      act: (cubit) async {
        await cubit.toggleTheme();
        await cubit.toggleTheme();
      },
      expect: () => [ThemeMode.light, ThemeMode.dark],
      verify: (_) {
        expect(prefs.getString('comprei_no_topo_theme_mode'), 'dark');
      },
    );

    blocTest<ThemeCubit, ThemeMode>(
      'syncFromProfile applies light theme from Firestore contract value',
      build: () => ThemeCubit(SharedDevicePreferences(prefs)),
      act: (cubit) => cubit.syncFromProfile('light'),
      expect: () => [ThemeMode.light],
    );
  });

  group('PrivacyCubit', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('defaults to unmasked (false)', () {
      final cubit = PrivacyCubit(SharedDevicePreferences(prefs));
      expect(cubit.state, isFalse);
      cubit.close();
    });

    blocTest<PrivacyCubit, bool>(
      'toggles masking and persists to SharedPreferences',
      build: () => PrivacyCubit(SharedDevicePreferences(prefs)),
      act: (cubit) async {
        await cubit.toggle();
        await cubit.setMasked(false);
      },
      expect: () => [true, false],
      verify: (_) {
        expect(prefs.getBool('comprei_no_topo_privacy_masked'), isFalse);
      },
    );
  });
}
