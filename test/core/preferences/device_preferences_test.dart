import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.config.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

void expectPreferences(UserProfileEntity actual, UserProfileEntity expected) {
  expect(actual.theme, expected.theme);
  expect(actual.startMasked, expected.startMasked);
  expect(actual.textScale, expected.textScale);
  expect(actual.highContrast, expected.highContrast);
  expect(actual.reduceMotion, expected.reduceMotion);
  expect(actual.density, expected.density);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'legacy keys survive startup and guest edits across instances',
    () async {
      SharedPreferences.setMockInitialValues({
        'comprei_no_topo_theme_mode': 'light',
        'comprei_no_topo_privacy_masked': true,
        'comprei_no_topo_page_size': 20,
        'comprei_no_topo_text_scale': 130,
        'comprei_no_topo_high_contrast': true,
        'comprei_no_topo_reduce_motion': true,
        'comprei_no_topo_density_mode': 'compacta',
        'comprei_no_topo_playful_tone': false,
      });
      final services = await GetIt.asNewInstance().init();
      addTearDown(services.reset);
      final theme = services<ThemeCubit>();
      final privacy = services<PrivacyCubit>();
      final page = services<PageSizeCubit>();
      final a11y = services<A11yCubit>();
      final guest = services<AuthLocalDataSource>();
      final otherPage = services<PageSizeCubit>();
      for (final cubit in [theme, privacy, page, a11y, otherPage]) {
        addTearDown(cubit.close);
      }
      expect(otherPage, isNot(same(page)));
      expect(page.state, 20);
      expect(theme.isDark, isFalse);
      expect(privacy.isMasked, isTrue);
      expect(
        a11y.state,
        const A11yState(
          textScale: 130,
          highContrast: true,
          reduceMotion: true,
          density: AppDensityPreference.compacta,
          playfulTone: false,
        ),
      );
      expectPreferences(
        guest.readGuestProfile(),
        UserProfileEntity.guest(
          theme: AppThemePreference.light,
          startMasked: true,
          textScale: 130,
          highContrast: true,
          reduceMotion: true,
          density: AppDensityPreference.compacta,
        ),
      );
      await theme.toggleTheme();
      await privacy.toggle();
      await page.setPageSize(50);
      await a11y.syncFromProfile(
        textScale: 100,
        highContrast: false,
        reduceMotion: false,
        density: AppDensityPreference.confortavel,
      );
      expectPreferences(guest.readGuestProfile(), UserProfileEntity.guest());
      // O perfil da conta não conhece o tom: a escolha do aparelho fica.
      expect(a11y.state.playfulTone, isFalse);
      await a11y.setPlayfulTone(true);
      expect(services<DevicePreferences>().playfulTone, isTrue);
      final edited = await guest.savePreferences(
        theme: AppThemePreference.light,
        startMasked: true,
        textScale: 115,
        highContrast: true,
        reduceMotion: true,
        density: AppDensityPreference.compacta,
      );
      final store = services<SharedPreferences>();
      await store.reload();
      final next = SharedDevicePreferences(store);
      expect(next.pageSize, 50);
      expectPreferences(
        AuthLocalDataSourceImpl(next).readGuestProfile(),
        edited,
      );
      expect(edited.textScale, 115);
      expect(edited.startMasked, isTrue);
      expect(edited.theme, AppThemePreference.light);
      expect(edited.highContrast && edited.reduceMotion, isTrue);
      expect(edited.density, AppDensityPreference.compacta);
      expect(next.sidebarCollapsed, isFalse);
      await next.setSidebarCollapsed(true);
      expect(SharedDevicePreferences(store).sidebarCollapsed, isTrue);
      expect(next.returning, isFalse);
      await next.markReturning();
      expect(SharedDevicePreferences(store).returning, isTrue);
      await page.setPageSize(13);
      await guest.savePreferences(textScale: 500);
      expect(services<DevicePreferences>().pageSize, 10);
      expect(next.textScale, 100);
      expect(next.masked, isTrue);
    },
  );

  test('a lente nasce em Negócio e fica no aparelho', () async {
    SharedPreferences.setMockInitialValues({});
    final services = await GetIt.asNewInstance().init();
    addTearDown(services.reset);
    final lens = services<LensCubit>();
    addTearDown(lens.close);
    expect(lens.state, CntLens.business);
    expect(services<LensCubit>(), same(lens));
    await lens.setLens(CntLens.price);
    expect(lens.state, CntLens.price);
    final store = services<SharedPreferences>();
    expect(store.getString('comprei_no_topo_lens'), 'price');
    expect(SharedDevicePreferences(store).lens, CntLens.price);
    for (final broken in ['outra', '']) {
      await store.setString('comprei_no_topo_lens', broken);
      expect(SharedDevicePreferences(store).lens, CntLens.business);
    }
    await store.setInt('comprei_no_topo_lens', 1);
    expect(SharedDevicePreferences(store).lens, CntLens.business);
  });

  test('a bancada fica no aparelho, com colunas por lente', () async {
    SharedPreferences.setMockInitialValues({});
    final services = await GetIt.asNewInstance().init();
    addTearDown(services.reset);
    final bench = services<BenchCubit>();
    addTearDown(bench.close);
    expect(bench.state, const BenchState());
    await bench.setEnabled(true);
    await bench.setColumns(CntLens.price, ['quote', 'balance']);
    await bench.setColumns(CntLens.business, []);
    final store = services<SharedPreferences>();
    BenchState again() {
      final cubit = BenchCubit(SharedDevicePreferences(store));
      addTearDown(cubit.close);
      return cubit.state;
    }

    expect(again(), bench.state);
    expect(again().columns[CntLens.business], isEmpty);
    // As outras duas densidades não mudam.
    expect(
      services<DevicePreferences>().density,
      AppDensityPreference.confortavel,
    );
    await bench.setColumns(CntLens.price, null);
    expect(again().columns.keys, [CntLens.business]);
    // Um valor de outro tipo não derruba a abertura.
    await store.setString('comprei_no_topo_bench', 'sim');
    await store.setInt('comprei_no_topo_bench_columns_business', 1);
    expect(again(), const BenchState());
  });

  test(
    'tom e leitura nascem desligados e a escolha do aparelho fica',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = await SharedPreferences.getInstance();
      final prefs = SharedDevicePreferences(store);
      final a11y = A11yCubit(prefs);
      addTearDown(a11y.close);
      expect(a11y.state.playfulTone, isFalse);
      expect(a11y.state.chartReadings, isFalse);
      await a11y.setChartReadings(true);
      await a11y.setPlayfulTone(true);
      final next = A11yCubit(SharedDevicePreferences(store));
      addTearDown(next.close);
      expect(next.state.chartReadings, isTrue);
      expect(next.state.playfulTone, isTrue);
      // Como o tom, a leitura é do aparelho: o perfil da conta não a muda.
      await next.syncFromProfile(
        textScale: 100,
        highContrast: false,
        reduceMotion: false,
        density: AppDensityPreference.confortavel,
      );
      expect(next.state.chartReadings, isTrue);
    },
  );

  test('a visão gravada antes da troca de nome continua valendo', () async {
    for (final (stored, lens, label) in [
      ('price', CntLens.price, 'Técnica'),
      ('business', CntLens.business, 'Fundamentos'),
    ]) {
      SharedPreferences.setMockInitialValues({'comprei_no_topo_lens': stored});
      final cubit = LensCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
      addTearDown(cubit.close);
      expect(cubit.state, lens);
      expect(cubit.state.label, label);
    }
  });

  test('lembranças dispensadas reabrem, por titular, até 200', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await SharedPreferences.getInstance();
    final prefs = SharedDevicePreferences(store);
    await prefs.markJourneySeen('a', 'summit/2026-10');
    await prefs.markJourneySeen('b', 'start');
    final reopened = SharedDevicePreferences(store);
    expect(reopened.journeySeen('a'), {'summit/2026-10'});
    expect(reopened.journeySeen('b'), {'start'});
    expect(reopened.journeySeen('c'), isEmpty);
    for (var i = 0; i < 199; i++) {
      await prefs.markJourneySeen('b', '$i');
    }
    expect(store.getStringList('comprei_no_topo_journey_seen'), hasLength(200));
    expect(prefs.journeySeen('a'), isEmpty, reason: 'era a mais antiga');
    expect(prefs.journeySeen('b'), hasLength(200));
    await store.setString('comprei_no_topo_journey_seen', 'x');
    expect(prefs.journeySeen('b'), isEmpty);
  });

  test('absent privacy uses default, malformed privacy stays masked', () async {
    SharedPreferences.setMockInitialValues({});
    expect(
      SharedDevicePreferences(await SharedPreferences.getInstance()).masked,
      isFalse,
    );
    SharedPreferences.setMockInitialValues({
      'comprei_no_topo_privacy_masked': 'false',
      'comprei_no_topo_theme_mode': true,
      'comprei_no_topo_text_scale': -1,
      'comprei_no_topo_page_size': '20',
      'comprei_no_topo_density_mode': 'unknown',
      'comprei_no_topo_high_contrast': 1,
      'comprei_no_topo_reduce_motion': 1,
      'comprei_no_topo_playful_tone': 'false',
    });
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    expect(prefs.pageSize, 10);
    expect(prefs.playfulTone, isFalse);
    expect(prefs.chartReadings, isFalse);
    expectPreferences(
      AuthLocalDataSourceImpl(prefs).readGuestProfile(),
      UserProfileEntity.guest(startMasked: true),
    );
  });
}
