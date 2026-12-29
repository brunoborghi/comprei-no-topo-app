import 'dart:async';

import 'package:comprei_no_topo_app/app/journey.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/repositories/tax_report_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_tax_report.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/journey_app.dart';
import '../support/journey_closing_fixture.dart';
import '../support/journey_fixture.dart';
import '../support/journey_income_fixture.dart';
import '../support/journey_tops_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
}

class _Reports extends Mock implements TaxReportRepository {}

/// A aba Hábitos e o fechamento ligados como no app, com a conta e o relatório
/// fiscal nas mãos do teste.
void main() {
  late FakeJourneySettings settings;
  late _Reports reports;
  late GoRouter router;
  late SharedDevicePreferences preferences;

  setUp(() async {
    await getIt.reset();
    addTearDown(getIt.reset);
    SharedPreferences.setMockInitialValues({});
    preferences = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    settings = FakeJourneySettings();
    registerJourney(
      market: HeldMarket(),
      settings: settings,
      preferences: preferences,
    );
    reports = _Reports();
    when(() => reports.isCurrent).thenReturn(true);
    when(() => reports.read(2026))
        .thenAnswer((_) async => Success(closingTaxReport({'principal': 0})));
    getIt.registerFactory(() => QueryTaxReport(reports));
  });

  Future<void> show(
    WidgetTester tester, {
    double width = 1440,
    bool dark = true,
    bool masked = false,
    PortfolioSnapshot? snapshot,
  }) async {
    tester.view
      ..physicalSize = Size(width, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = PrivacyCubit(preferences);
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    final portfolio = _Portfolio(
      journeyPortfolio(snapshot ?? journeySnapshot()),
    );
    addTearDown(portfolio.close);
    router = GoRouter(
      initialLocation: JourneyTab.habits.path,
      routes: [
        GoRoute(
          path: '/travessia',
          builder: (_, state) => Scaffold(
            body: AppJourneyPage(
              tab: JourneyTab.parse(state.uri.queryParameters['tab']),
              now: () => journeyNow,
            ),
          ),
        ),
        GoRoute(path: '/proventos', builder: (_, _) => const Text('P')),
        GoRoute(path: '/ir', builder: (_, _) => const Text('IR')),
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
        ],
        child: MaterialApp.router(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          routerConfig: router,
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: app!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).last);
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> toSummary(WidgetTester tester) async {
    await tap(tester, 'Fechar novembro');
    for (var i = 0; i < 4; i++) {
      await tap(tester, 'Continuar');
    }
  }

  for (final width in [390.0, 768.0, 1200.0, 1440.0]) {
    for (final dark in [true, false]) {
      testWidgets('fecha novembro em $width, escuro $dark', (tester) async {
        await show(tester, width: width, dark: dark);
        expect(find.text('16 meses seguidos com aporte'), findsOneWidget);
        expect(find.text('Novembro está disponível'), findsOneWidget);
        expect(find.text('Fechar outubro'), findsOneWidget);
        await tap(tester, 'Fechar novembro');
        expect(find.text('3 pagamentos no mês.'), findsOneWidget);
        await tap(tester, 'Continuar');
        expect(find.text('Com aporte'), findsOneWidget);
        await tap(tester, 'Continuar');
        verifyNever(() => reports.read(any()));
        await tap(tester, 'Continuar');
        expect(find.text('Sem DARF'), findsOneWidget);
        await tap(tester, 'Continuar');
        expect(tester.takeException(), isNull);
        await tap(tester, 'Fechar novembro');
        expect(find.text('Novembro fechado'), findsOneWidget);
        expect(find.text('Fechar novembro'), findsNothing);
        expect(find.text('Fechar outubro'), findsOneWidget);
        expect(tester.takeException(), isNull);
        final closing = settings.saved.closings.single;
        expect(closing.month, '2026-11');
        expect(closing.record.tax, ClosingTax.none);
        // Sem metas próprias, as sugeridas não valem.
        expect(closing.record.balanced, isNull);
        verify(() => reports.read(2026)).called(1);
        verify(reports.dispose).called(1);
      });
    }
  }

  testWidgets('falha do relatório: a conferir, e o mês fecha', (tester) async {
    when(() => reports.read(2026))
        .thenAnswer((_) async => const Err(NetworkFailure()));
    await show(tester);
    await toSummary(tester);
    expect(find.text('A conferir'), findsOneWidget);
    await tap(tester, 'Fechar novembro');
    expect(find.text('Novembro fechado'), findsOneWidget);
    expect(settings.saved.closings.single.record.tax, isNull);
  });

  testWidgets('sair do passo do imposto cancela a leitura', (tester) async {
    when(() => reports.read(2026))
        .thenAnswer((_) => Completer<Result<TaxReport>>().future);
    await show(tester);
    await tap(tester, 'Fechar novembro');
    for (var i = 0; i < 3; i++) {
      await tap(tester, 'Continuar');
    }
    expect(find.text('Conferindo'), findsOneWidget);
    await tap(tester, 'Voltar');
    verify(reports.cancelRead).called(1);
  });

  testWidgets('gravando e falha: o mês continua aberto', (tester) async {
    await show(tester);
    await toSummary(tester);
    settings
      ..hold = Completer<void>()
      ..failSave = const PermissionFailure(message: 'Sem permissão.');
    await tester.tap(find.text('Fechar novembro').last);
    await tester.pump();
    // Um segundo toque não grava de novo.
    await tester.tap(find.text('Voltar'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('Resumo de novembro'), findsOneWidget);
    settings.hold!.complete();
    settings.hold = null;
    await tester.pumpAndSettle();
    expect(settings.writes, 1);
    expect(find.text('Novembro continua aberto'), findsOneWidget);
    expect(find.text('Sem permissão.'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Novembro está disponível'), findsOneWidget);
    expect(find.text('Novembro fechado'), findsNothing);
  });

  testWidgets('fechado em outro aparelho: recarrega e avisa', (tester) async {
    await show(tester);
    await toSummary(tester);
    settings.saved = JourneySettings(
      ownerId: 'uid',
      closings: [MonthClosing(month: '2026-11', closedAt: journeyNow)],
    );
    await tester.tap(find.text('Fechar novembro').last);
    await tester.pump();
    await tester.pump(CntMotion.regular.deliberate);
    await tester.pump(CntMotion.regular.deliberate);
    expect(find.text('Novembro fechado'), findsOneWidget);
    expect(
      find.text('O mês de novembro já foi fechado em outro aparelho.'),
      findsOneWidget,
    );
    expect(settings.saved.closings, hasLength(1));
  });

  testWidgets('sem os fechamentos, a constância fica e dá para tentar', (
    tester,
  ) async {
    settings.failRead = const NetworkFailure();
    await show(tester);
    expect(find.text('16 meses seguidos com aporte'), findsOneWidget);
    expect(find.text('Fechamentos indisponíveis'), findsOneWidget);
    expect(find.text('Fechar novembro'), findsNothing);
    settings.failRead = null;
    await tap(tester, 'Tentar de novo');
    expect(find.text('Fechamentos indisponíveis'), findsNothing);
    // Na aba e nos próximos passos do alto da página.
    expect(find.text('Fechar novembro'), findsNWidgets(2));
  });

  testWidgets('os atalhos levam às telas, sem fechar', (tester) async {
    await show(tester);
    await tap(tester, 'Fechar novembro');
    await tap(tester, 'Ver proventos');
    expect(router.state.uri.path, '/proventos');
    router.go(JourneyTab.habits.path);
    await tester.pumpAndSettle();
    await tap(tester, 'Fechar novembro');
    for (var i = 0; i < 3; i++) {
      await tap(tester, 'Continuar');
    }
    await tap(tester, 'Ver Imposto de Renda');
    expect(router.state.uri.path, '/ir');
    expect(settings.writes, 0);
  });

  testWidgets('o teclado fecha o mês', (tester) async {
    await show(tester);
    await tap(tester, 'Fechar novembro');
    Focus.of(tester.element(find.text('Continuar'))).requestFocus();
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }
    expect(find.text('Novembro fechado'), findsOneWidget);
  });

  testWidgets('valores ocultos: nenhum real no roteiro', (tester) async {
    await show(tester, masked: true);
    await toSummary(tester);
    expect(find.textContaining('236', findRichText: true), findsNothing);
  });

  testWidgets('três fechamentos viram marco na Linha, no filtro Hábitos', (
    tester,
  ) async {
    settings.saved = JourneySettings(
      ownerId: 'uid',
      closings: [
        for (final month in ['2026-09', '2026-10', '2026-11'])
          MonthClosing(month: month, closedAt: DateTime.utc(2026, 12, 3)),
      ],
    );
    await show(tester);
    router.go(JourneyTab.line.path);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hábitos').last);
    await tester.pumpAndSettle();
    expect(find.text('3 meses fechados em sequência'), findsWidgets);
    expect(find.text('Primeira compra'), findsNothing);
  });
}
