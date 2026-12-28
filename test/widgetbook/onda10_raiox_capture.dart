// Capturas da tarefa 10.18 de `ds-cume`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda10_raiox_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/raiox_fixture.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue: '../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda10/10c-raiox',
);

class _Portfolio extends Mock implements PortfolioBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final (ticker, lens, width, height, masked) in const [
    (raioxStock, CntLens.price, 390.0, 4300.0, false),
    (raioxStock, CntLens.price, 1440.0, 3500.0, false),
    (raioxStock, CntLens.business, 390.0, 5800.0, false),
    (raioxStock, CntLens.business, 1440.0, 4400.0, false),
    (raioxFund, CntLens.price, 390.0, 4300.0, false),
    (raioxFund, CntLens.price, 1440.0, 3500.0, false),
    (raioxFund, CntLens.business, 390.0, 2700.0, false),
    (raioxFund, CntLens.business, 1440.0, 2100.0, false),
    (raioxStock, CntLens.price, 390.0, 4300.0, true),
    (raioxFund, CntLens.business, 1440.0, 2100.0, true),
  ]) {
    final dark = width > 800;
    final name = [
      ticker == raioxFund ? 'fundo' : 'acao',
      lens == CntLens.price ? 'preco' : 'negocio',
      '${width.toInt()}',
      dark ? 'escuro' : 'claro',
      if (masked) 'oculto',
    ].join('-');
    testWidgets(name, (tester) async {
      tester.view
        ..physicalSize = Size(width, height)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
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
      when(() => bloc.state).thenReturn(
        PortfolioState(
          ownerId: 'uid',
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
          snapshot: raioxSnapshot(),
        ),
      );
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      final cubit = LensCubit(prefs);
      await cubit.setLens(lens);
      addTearDown(cubit.close);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('capture'),
          child: MultiBlocProvider(
            providers: [
              AppPortfolioScope.value(value: bloc),
              BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
              BlocProvider<LensCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: SecurityRaioXPane(asset: raioxAsset(ticker)),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(
        find.byKey(const Key('capture')),
        matchesGoldenFile('$_folder/$name.png'),
      );
    });
  }
}
