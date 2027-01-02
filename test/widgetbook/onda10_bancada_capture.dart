// Capturas do PR 10D de `ds-cume`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda10_bancada_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/bench_fixture.dart';
import '../support/raiox_fixture.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue:
      '../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda10/10d',
);

/// A área útil: a janela menos a barra lateral, o cabeçalho e as margens.
const _chrome = Size(252 + 48, 64 + 48);

class _Analyst extends Mock implements AiAnalystBloc {}

class _Portfolio extends Mock implements PortfolioBloc {}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final (name, lens, width, dark, masked, panel, key) in const [
    (
      'bancada-preco-1440-escuro',
      CntLens.price,
      1440.0,
      true,
      false,
      false,
      '',
    ),
    (
      'bancada-negocio-1440-claro',
      CntLens.business,
      1440.0,
      false,
      false,
      false,
      '',
    ),
    (
      'bancada-negocio-1440-escuro-oculto',
      CntLens.business,
      1440.0,
      true,
      true,
      false,
      '',
    ),
    ('painel-preco-1440-claro', CntLens.price, 1440.0, false, false, true, ''),
    (
      'painel-negocio-1920-escuro',
      CntLens.business,
      1920.0,
      true,
      false,
      true,
      '',
    ),
    ('colunas-1440-claro', CntLens.price, 1440.0, false, false, false, 'c'),
    ('atalhos-1440-escuro', CntLens.price, 1440.0, true, false, false, '?'),
  ]) {
    testWidgets(name, (tester) async {
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'comprei_no_topo_bench': true,
        'comprei_no_topo_privacy_masked': masked,
      });
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      registerRaioX();
      getIt.registerFactory<AiAnalystBloc>(() {
        final analyst = _Analyst();
        when(() => analyst.state).thenReturn(const AiAnalystState());
        when(() => analyst.stream).thenAnswer((_) => const Stream.empty());
        when(analyst.close).thenAnswer((_) async {});
        return analyst;
      });
      addTearDown(() => getIt.unregister<AiAnalystBloc>());
      final bloc = _Portfolio();
      when(() => bloc.state).thenReturn(benchState(24));
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      final lenses = LensCubit(prefs), bench = BenchCubit(prefs);
      await lenses.setLens(lens);
      addTearDown(lenses.close);
      addTearDown(bench.close);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('capture'),
          child: MultiBlocProvider(
            providers: [
              AppPortfolioScope.value(value: bloc),
              BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
              BlocProvider<LensCubit>.value(value: lenses),
              BlocProvider<BenchCubit>.value(value: bench),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: width - _chrome.width,
                    height: 900 - _chrome.height,
                    child: const AssetsPage(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      if (panel) await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      if (key == 'c') await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      if (key == '?') {
        await tester.sendKeyEvent(LogicalKeyboardKey.slash, character: '?');
      }
      await settle();
      await expectLater(
        find.byKey(const Key('capture')),
        matchesGoldenFile('$_folder/$name.png'),
      );
    });
  }
}
