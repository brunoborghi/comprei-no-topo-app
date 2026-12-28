// Capturas da tarefa 10.19 de `ds-cume`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda10_visao_geral_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'package:comprei_no_topo_app/app/overview_income.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_indices_and_news_row.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_overview_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/overview_lens_fixture.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue:
      '../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda10/10c-visao-geral',
);

class _Portfolio extends Mock implements PortfolioBloc {}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final (width, height, lens, dark, masked) in [
    (390.0, 7000.0, CntLens.price, true, false),
    (390.0, 7000.0, CntLens.business, false, false),
    (800.0, 6400.0, CntLens.price, false, false),
    (800.0, 6400.0, CntLens.business, true, false),
    (1440.0, 5400.0, CntLens.price, true, false),
    (1440.0, 5400.0, CntLens.business, false, false),
    (1440.0, 5400.0, CntLens.price, false, true),
    (390.0, 7000.0, CntLens.business, true, true),
  ]) {
    final name =
        '${lens == CntLens.price ? 'preco' : 'negocio'}-${width.toInt()}'
        '-${dark ? 'escuro' : 'claro'}${masked ? '-oculto' : ''}';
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
      await prefs.setLens(lens);
      final snapshot = overviewLensSnapshot();
      final bloc = _Portfolio();
      when(() => bloc.state).thenReturn(
        PortfolioState(
          ownerId: 'uid',
          status: PortfolioLoadStatus.ready,
          quotesSettled: true,
          snapshot: snapshot,
          summary: const PortfolioValuationService().computeSummary(snapshot),
        ),
      );
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      when(bloc.close).thenAnswer((_) async {});
      final income = OverviewIncomeReader();
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('capture'),
          child: MultiBlocProvider(
            providers: [
              AppPortfolioScope.value(value: bloc),
              BlocProvider(create: (_) => PrivacyCubit(prefs)),
              BlocProvider(create: (_) => LensCubit(prefs)),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: PortfolioOverviewPage(
                  activeAlertTickersFor: (_) => const ['ITUB4'],
                  incomeFor: (state) => income.read(
                    state.snapshot,
                    state.ownerId,
                    now: DateTime(2026, 12, 28),
                  ),
                  marketPanel:
                      ({
                        required state,
                        required pendingPortfolio,
                        required isWide,
                      }) => MarketIndicesAndNewsRow(
                        pendingPortfolio: pendingPortfolio,
                        quotesPending: false,
                        liveQuotes: state.liveQuotes,
                        portfolioTickers: const ['ITUB4'],
                        isWide: isWide,
                        repository: null,
                      ),
                ),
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
