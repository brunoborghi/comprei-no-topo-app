import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/api_health_service.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApiHealthService extends Mock implements ApiHealthService {}

void main() {
  group('A11yCubit', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    blocTest<A11yCubit, A11yState>(
      'updates textScale, highContrast, reduceMotion, and density and persists them',
      build: () => A11yCubit(prefs),
      act: (cubit) async {
        await cubit.setTextScale(130);
        await cubit.setHighContrast(true);
        await cubit.setReduceMotion(true);
        await cubit.setDensity(AppDensityPreference.compacta);
      },
      expect: () => [
        const A11yState(textScale: 130),
        const A11yState(textScale: 130, highContrast: true),
        const A11yState(textScale: 130, highContrast: true, reduceMotion: true),
        const A11yState(
          textScale: 130,
          highContrast: true,
          reduceMotion: true,
          density: AppDensityPreference.compacta,
        ),
      ],
      verify: (_) {
        expect(prefs.getInt(A11yCubit.textScaleKey), 130);
        expect(prefs.getBool(A11yCubit.highContrastKey), isTrue);
        expect(prefs.getBool(A11yCubit.reduceMotionKey), isTrue);
        expect(
          prefs.getString(A11yCubit.densityKey),
          AppDensityPreference.compacta.value,
        );
      },
    );

    blocTest<A11yCubit, A11yState>(
      'clamps invalid textScale back to 100 and avoids duplicate emissions',
      build: () => A11yCubit(prefs),
      act: (cubit) async {
        await cubit.setTextScale(999);
        await cubit.setTextScale(115);
        await cubit.setTextScale(115);
      },
      expect: () => [const A11yState(textScale: 115)],
    );
  });

  group('PageSizeCubit', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    blocTest<PageSizeCubit, int>(
      'persists valid page sizes and falls back to 10 for unsupported values',
      build: () => PageSizeCubit(prefs),
      act: (cubit) async {
        await cubit.setPageSize(20);
        await cubit.setPageSize(20);
        await cubit.setPageSize(50);
        await cubit.setPageSize(99);
      },
      expect: () => [20, 50, 10],
      verify: (_) {
        expect(prefs.getInt(PageSizeCubit.prefsKey), 10);
      },
    );
  });

  group('ApiHealthCubit', () {
    late _MockApiHealthService service;

    setUp(() {
      service = _MockApiHealthService();
    });

    final healthy = ApiHealthStatus(
      status: 'ok',
      service: 'comprei-no-topo-api',
      version: '1.0.0',
      aiConfigured: true,
      timestamp: DateTime.utc(2026, 12, 25),
    );

    blocTest<ApiHealthCubit, ApiHealthState>(
      'emits loading then online when health service returns ok',
      build: () {
        when(
          () => service.checkHealth(cancelToken: any(named: 'cancelToken')),
        ).thenAnswer((_) async => Success(healthy));
        return ApiHealthCubit(service);
      },
      act: (cubit) => cubit.checkHealth(),
      expect: () => [
        const ApiHealthState(status: HealthLoadStatus.loading),
        ApiHealthState(status: HealthLoadStatus.online, health: healthy),
      ],
    );

    blocTest<ApiHealthCubit, ApiHealthState>(
      'emits loading then offline with failure message on error',
      build: () {
        when(
          () => service.checkHealth(cancelToken: any(named: 'cancelToken')),
        ).thenAnswer(
          (_) async => const Err(NetworkFailure(message: 'Sem conexão.')),
        );
        return ApiHealthCubit(service);
      },
      act: (cubit) => cubit.checkHealth(),
      expect: () => [
        const ApiHealthState(status: HealthLoadStatus.loading),
        const ApiHealthState(
          status: HealthLoadStatus.offline,
          errorMessage: 'Sem conexão.',
        ),
      ],
    );
  });
}
