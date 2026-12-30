import 'dart:async';

import 'package:comprei_no_topo_app/app/journey.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/repositories/tax_report_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_tax_report.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_note_header.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/cnt_app.dart';
import '../support/journey_app.dart';
import '../support/journey_fixture.dart';
import '../support/journey_income_fixture.dart';
import '../support/journey_steps_fixture.dart';
import '../support/journey_tops_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
}

class _Quotes extends Mock implements MarketQuotesRepository {}

class _Entries extends Mock implements PortfolioEntries {}

class _Reports extends Mock implements TaxReportRepository {}

/// Os próximos passos ligados como no app, com os motores reais.
void main() {
  late HeldMarket market;
  late FakeJourneySettings settings;
  late GoRouter router;
  final opened = <String>[];
  const step = 'Faltam 13% para Conta de luz';
  const contribution = 'Este mês ainda sem aporte';
  const top = 'WEGE3 a 3,0% de superar o topo';

  setUp(() async {
    await getIt.reset();
    addTearDown(getIt.reset);
    market = HeldMarket();
    settings = FakeJourneySettings();
    SharedPreferences.setMockInitialValues({});
    registerJourney(
      market: market,
      settings: settings,
      preferences: SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      ),
    );
    getIt
      ..registerFactory(() => MarketSearchBloc(_Quotes()))
      ..registerFactory(() => QueryTaxReport(_Reports()));
    opened.clear();
  });

  void save({bool closed = false, double? stepBrl}) =>
      settings.saved = JourneySettings(
        ownerId: 'uid',
        incomeSteps: [
          if (stepBrl != null) incomeStep('s1', 'Conta de luz', stepBrl),
        ],
        closings: [
          if (closed) MonthClosing(month: '2026-11', closedAt: journeyNow),
        ],
      );

  Future<void> show(
    WidgetTester tester, {
    double width = 1440,
    bool playful = false,
    bool masked = false,
    DateTime? now,
  }) async {
    tester.view
      ..physicalSize = Size(width, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    final portfolio = _Portfolio(journeyPortfolio(journeyStepsSnapshot()));
    addTearDown(portfolio.close);
    router = GoRouter(
      initialLocation: '/travessia',
      routes: [
        GoRoute(
          path: '/travessia',
          builder: (_, state) => Scaffold(
            body: AppJourneyPage(
              tab: JourneyTab.parse(state.uri.queryParameters['tab']),
              now: () => now ?? journeyNow,
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          RepositoryProvider<PortfolioFeed>.value(
            value: PortfolioFeed(portfolio),
          ),
          RepositoryProvider<PortfolioEntries>.value(value: _Entries()),
          Provider<AssetDestinations>.value(
            value: AssetDestinations(
              amend: ({required transactionId}) => const SizedBox(),
              compose: (
                _, {
                required initialTicker,
                required initialAssetClass,
              }) async => fail('o passo de topo não registra compra'),
              details:
                  ({
                    required asset,
                    required marketOnly,
                    required embedInDrawer,
                    required showBackHeader,
                    required onAlert,
                    required onChart,
                  }) {
                    opened.add(asset.ticker);
                    return const Text('Raio-X');
                  },
            ),
          ),
        ],
        child: CntVoice(
          playful: playful,
          child: MaterialApp.router(
            theme: CntTheme.dark(),
            routerConfig: router,
            builder: (context, app) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: app!,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<String> shown(WidgetTester tester) {
    final header = find.byType(JourneyNoteHeader);
    if (header.evaluate().isEmpty) return const [];
    expect(find.text('Próximos passos'), findsOneWidget);
    return [
      for (final item in tester.widget<JourneyNoteHeader>(header).steps)
        item.text,
    ];
  }

  for (final width in [390.0, 1440.0]) {
    testWidgets('os dois primeiros, à esquerda e sem nota, em $width', (
      tester,
    ) async {
      save(stepBrl: 260);
      await show(tester, width: width, masked: true);
      market
        ..succeed(0, nearTopCloses)
        ..succeed(1);
      await tester.pumpAndSettle();
      expect(shown(tester), ['Fechar novembro', step]);
      expect(
        tester.getTopLeft(find.text('Próximos passos')).dx,
        tester.getTopLeft(find.text('Travessia').first).dx,
      );
      expect(find.textContaining('Gerado por IA'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('o fechamento abre o roteiro', (tester) async {
    await show(tester);
    await tester.tap(find.text('Fechar novembro'));
    await tester.pumpAndSettle();
    expect(find.text('3 pagamentos no mês.'), findsOneWidget);
  });

  testWidgets('o degrau leva à aba Renda', (tester) async {
    save(closed: true, stepBrl: 260);
    await show(tester);
    expect(shown(tester), [step, contribution]);
    await tester.tap(find.text(step));
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), '/travessia?tab=renda');
  });

  testWidgets('o aporte abre o registro, e o topo só o Raio-X', (tester) async {
    save(closed: true);
    await show(tester);
    // O passo de topo espera os preços e entra embaixo.
    expect(shown(tester), [contribution]);
    expect(market.symbols, ['WEGE3', 'ITSA4']);
    market.succeed(0, nearTopCloses);
    await tester.pumpAndSettle();
    // Falta um ativo: outra compra pode estar mais perto.
    expect(shown(tester), [contribution]);
    market.succeed(1);
    await tester.pumpAndSettle();
    expect(shown(tester), [contribution, top]);
    expect(market.requests, hasLength(2));
    await tester.tap(find.text(top));
    await tester.pumpAndSettle();
    expect(opened, isNotEmpty);
    expect(opened.toSet(), {'WEGE3'});
    expect(find.byType(QuickComposerSheet), findsNothing);
    Navigator.of(tester.element(find.text('Raio-X'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text(contribution));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<QuickComposerSheet>(find.byType(QuickComposerSheet))
          .initialTxType,
      TransactionType.aporte,
    );
  });

  testWidgets('até o dia 20, o mês sem aporte não vira passo', (tester) async {
    save(closed: true);
    await show(tester, now: DateTime.utc(2026, 12, 20, 15));
    expect(shown(tester), isEmpty);
  });

  testWidgets('no tom descontraído', (tester) async {
    save(stepBrl: 260);
    await show(tester, playful: true);
    expect(shown(tester), [
      'Novembro acabou. Dois minutos e fecha',
      '13% para se livrar de Conta de luz',
    ]);
  });

  testWidgets('nada aparece antes de se saber do fechamento', (tester) async {
    save(stepBrl: 260);
    settings.hold = Completer<void>();
    await show(tester);
    expect(shown(tester), isEmpty);
    settings.hold!.complete();
    settings.hold = null;
    await tester.pumpAndSettle();
    expect(shown(tester), ['Fechar novembro', step]);
  });

  testWidgets('sem a leitura da conta, nem fechamento nem degrau', (
    tester,
  ) async {
    settings.failRead = const NetworkFailure();
    await show(tester);
    expect(shown(tester), [contribution]);
  });
}
