import 'dart:async';

import 'package:comprei_no_topo_app/app/insights/findings.dart';
import 'package:comprei_no_topo_app/app/insights/letter.dart';
import 'package:comprei_no_topo_app/app/journey_narration.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/ai_budget.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/findings_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/letter_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/letter_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/pages/compass_page.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/finding_card.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/fake_insights_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cnt_app.dart';
import '../support/findings_fixture.dart';
import '../support/journey_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
  void set(PortfolioState state) => emit(state);
}

final _id = insightId(
  InsightKind.assetWeight,
  subject: 'ITSA4',
  period: '2026T4',
);
final _finding = FindingView(
  Insight(
    id: _id,
    kind: InsightKind.assetWeight,
    level: InsightLevel.attention,
    subject: 'ITSA4',
    metrics: const {InsightMetric.pct: 31, InsightMetric.limit: 25},
    target: InsightTarget.asset,
  ),
);

List<InsightDigestItem> _digest(List<Insight> findings) => [
  for (final finding in findings)
    InsightDigestItem(
      id: finding.id,
      kind: finding.kind,
      subject: finding.subject,
      metrics: finding.metrics,
    ),
];

Letter _letter(String week, DateTime monday) => Letter(
  week: week,
  weekStart: monday,
  generatedAt: monday,
  opening: 'A carteira mudou pouco.',
  items: [LetterItem(findingId: _id, text: 'ITSA4 chegou a 31% da carteira.')],
  findingIds: [_id],
  closing: 'Até a próxima semana.',
);

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  late FakeInsightsRepository api;
  late _Portfolio portfolio;
  late GoRouter router;
  late ValueNotifier<List<FindingView>?> findings;

  setUp(() {
    api = FakeInsightsRepository(
      newLetter: _letter('2026-S53', DateTime(2026, 12, 28)),
    )..letters = [_letter('2026-S52', DateTime(2026, 12, 21))];
    findings = ValueNotifier([_finding]);
    addTearDown(findings.dispose);
  });

  PortfolioState wallet({String owner = 'uid', int? revision = 1}) =>
      journeyPortfolio(
        ownerId: owner,
        PortfolioSnapshot(
          revision: revision,
          transactions: [journeyTx('2026-12-10')],
        ),
      );

  Future<void> open(
    WidgetTester tester, {
    InsightTab tab = InsightTab.carta,
    PortfolioState? state,
    LetterFindings? link,
  }) async {
    tester.view
      ..physicalSize = const Size(1440, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    portfolio = _Portfolio(state ?? wallet());
    addTearDown(portfolio.close);
    final feed = PortfolioFeed(portfolio);
    final narration = JourneyNarration(feed, now: () => journeyNow);
    addTearDown(narration.close);
    final scope = FindingsCubit();
    addTearDown(scope.close);
    router = GoRouter(
      initialLocation: tab.path,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('outra página')),
        GoRoute(
          path: '/bussola',
          builder: (context, state) => LetterHost(
            create: () => LetterCubit(
              load: LoadLetters(api),
              write: WriteLetter(api),
              budget: LoadAiBudget(api),
              now: () => journeyNow,
            ),
            findings:
                link ??
                LetterFindings(
                  read: (context, {required listen}) =>
                      (listen
                              ? context
                                    .dependOnInheritedWidgetOfExactType<
                                      _Findings
                                    >()
                              : context
                                    .getInheritedWidgetOfExactType<
                                      _Findings
                                    >())!
                          .notifier!
                          .value,
                  digest: _digest,
                ),
            child: CompassPage(
              tab:
                  InsightTab.parse(state.uri.queryParameters['tab']) ??
                  InsightTab.achados,
              onTabChanged: (tab) => context.go(tab.path),
              sources: const InsightSources(
                letter: letterSource,
                onWriteLetter: writeLetter,
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<JourneyNarration>.value(value: narration),
          RepositoryProvider<PortfolioFeed>.value(value: feed),
          AppFindingsScope(cubit: scope, now: () => journeyNow),
        ],
        child: _Findings(
          notifier: findings,
          child: MaterialApp.router(
            theme: CntTheme.dark(),
            routerConfig: router,
            builder: (context, app) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: Scaffold(body: app),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  int count(String call) => api.calls.where((c) => c == call).length;

  testWidgets('a carta da semana, com o cartão do achado e o arquivo', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Carta desta semana'), findsOneWidget);
    expect(find.text('ITSA4 chegou a 31% da carteira.'), findsOneWidget);
    expect(find.byType(FindingCard), findsOneWidget);
    expect(find.text('Semana de 21/12/2026'), findsOneWidget);
    expect([for (final item in api.sentFindings!) item.id], [_id]);
    // A Travessia vai com o que já tem, e só com o código que o pedido cita.
    expect(api.sentJourney, isNotNull);
    expect(
      api.sentJourney!.pins.map((pin) => pin.ticker).nonNulls.toSet(),
      everyElement('ITSA4'),
    );
  });

  testWidgets('sem o achado, o texto fica e o cartão some', (tester) async {
    await open(tester);
    findings.value = const [];
    await tester.pumpAndSettle();
    expect(find.text('ITSA4 chegou a 31% da carteira.'), findsOneWidget);
    expect(find.byType(FindingCard), findsNothing);
    expect(count('writeLetter'), 1);
  });

  testWidgets('a carta espera os achados', (tester) async {
    findings.value = null;
    await open(tester);
    expect(count('writeLetter'), 0);
    findings.value = [_finding];
    await tester.pumpAndSettle();
    expect(count('writeLetter'), 1);
    expect(api.sentFindings, hasLength(1));
  });

  group('com os achados do app', () {
    /// Dois fundos acima do limite de peso, pelo motor.
    PortfolioState funds(Map<String, double> balances, {String owner = 'uid'}) {
      final base = findingsPortfolio(balances, ownerId: owner);
      return journeyPortfolio(
        ownerId: owner,
        PortfolioSnapshot(
          revision: base.snapshot.revision,
          classTargets: const {},
          assets: base.snapshot.assets,
          transactions: [journeyTx('2026-12-10', ticker: 'AAAA11')],
        ),
      );
    }

    String weightId(String ticker) =>
        insightId(InsightKind.assetWeight, subject: ticker, period: '2026T4');

    Letter about(List<String> tickers) => Letter(
      week: '2026-S53',
      weekStart: DateTime(2026, 12, 28),
      generatedAt: DateTime(2026, 12, 28),
      opening: 'A carteira mudou pouco.',
      items: [
        for (final ticker in tickers)
          LetterItem(
            findingId: weightId(ticker),
            text: '$ticker pede atenção pelo peso.',
          ),
      ],
      findingIds: [for (final ticker in tickers) weightId(ticker)],
      closing: 'Até a próxima semana.',
    );

    testWidgets('o resumo leva os achados, e cada item mostra o seu cartão', (
      tester,
    ) async {
      api.newLetter = about(['BBBB11', 'AAAA11']);
      await open(
        tester,
        state: funds({'AAAA11': 60, 'BBBB11': 40}),
        link: letterFindings,
      );
      expect(
        [for (final item in api.sentFindings!) item.id],
        [weightId('AAAA11'), weightId('BBBB11')],
      );
      expect(api.sentFindings!.first.metrics, {
        InsightMetric.pct: 60,
        InsightMetric.limit: 25,
      });
      expect(
        [
          for (final card in tester.widgetList<FindingCard>(
            find.byType(FindingCard),
          ))
            card.finding.insight.subject,
        ],
        ['BBBB11', 'AAAA11'],
      );
    });

    for (final fails in [false, true]) {
      testWidgets(
        'aberta pelo link, a carta espera as teses${fails ? ', e a falha delas não a impede' : ''}',
        (tester) async {
          final gate = Completer<void>();
          final account =
              FakeInsightsRepository(
                  theses: [
                    Thesis(
                      ticker: 'AAAA11',
                      text: 'Paga bem.',
                      version: 1,
                      updatedAt: journeyNow,
                      check: ThesisCheck(
                        status: ThesisStatus.broken,
                        checkedAt: journeyNow,
                      ),
                    ),
                  ],
                )
                ..hold = gate.future
                ..failure = fails ? const NetworkFailure() : null;
          getIt.registerSingleton(LoadTheses(account));
          addTearDown(() => getIt.unregister<LoadTheses>());
          api.newLetter = about(['AAAA11']);
          await open(
            tester,
            state: funds({'AAAA11': 100}),
            link: letterFindings,
          );
          expect(count('writeLetter'), 0);
          gate.complete();
          await tester.pumpAndSettle();
          expect(count('writeLetter'), 1);
          expect(
            {for (final item in api.sentFindings!) item.kind},
            {InsightKind.assetWeight, if (!fails) InsightKind.thesisChanged},
          );
        },
      );
    }

    testWidgets('sem achados, sai só com a Travessia', (tester) async {
      api.newLetter = about(const []);
      await open(
        tester,
        state: funds({
          for (final ticker in [
            'AAAA11',
            'BBBB11',
            'CCCC11',
            'DDDD11',
            'EEEE11',
          ])
            ticker: 20,
        }),
        link: letterFindings,
      );
      expect(api.sentFindings, isEmpty);
      expect(api.sentJourney, isNotNull);
      expect(find.text('A carteira mudou pouco.'), findsOneWidget);
      expect(find.byType(FindingCard), findsNothing);
    });

    testWidgets('a outra conta nunca leva os achados desta', (tester) async {
      api.newLetter = about(['AAAA11']);
      await open(tester, state: funds({'AAAA11': 100}), link: letterFindings);
      expect(count('writeLetter'), 1);
      api.newLetter = about(['BBBB11']);
      portfolio.set(funds({'BBBB11': 100}, owner: 'outro'));
      await tester.pumpAndSettle();
      expect(count('writeLetter'), 2);
      expect([for (final item in api.sentFindings!) item.subject], ['BBBB11']);
      expect(find.text('AAAA11 pede atenção pelo peso.'), findsNothing);
      expect(find.text('BBBB11 pede atenção pelo peso.'), findsOneWidget);
    });
  });

  testWidgets('só a aba Carta lê e pede', (tester) async {
    await open(tester, tab: InsightTab.achados);
    expect(api.calls, isEmpty);
    router.go(InsightTab.carta.path);
    await tester.pumpAndSettle();
    expect(count('writeLetter'), 1);
    router.go(InsightTab.achados.path);
    await tester.pumpAndSettle();
    router.go(InsightTab.carta.path);
    await tester.pumpAndSettle();
    expect(count('writeLetter'), 1);
    expect(count('loadLetters'), 1);
  });

  testWidgets('poucas chamadas restantes aparecem', (tester) async {
    api.budget = const AiBudget(used: 10, limit: 12);
    await open(tester);
    expect(find.textContaining('Restam 2 leituras'), findsOneWidget);
  });

  testWidgets('a troca de conta tira a carta da tela', (tester) async {
    await open(tester);
    api
      ..letters = const []
      ..newLetter = null;
    portfolio.set(wallet(owner: 'outro'));
    await tester.pumpAndSettle();
    expect(find.text('ITSA4 chegou a 31% da carteira.'), findsNothing);
    expect(find.text('Semana de 21/12/2026'), findsNothing);
    expect(find.text(LetterCopy.nothingNew), findsOneWidget);
  });

  testWidgets('sem a releitura, "Escrever agora" lê as cartas e pede', (
    tester,
  ) async {
    // No teto, a carta não sai. No dia seguinte a releitura falha.
    api.budget = const AiBudget(used: 12, limit: 12);
    await open(tester);
    expect(count('writeLetter'), 0);
    router.go(InsightTab.achados.path);
    await tester.pumpAndSettle();
    api
      ..budget = const AiBudget(used: 0, limit: 12)
      ..failure = InsightFailure(InsightRefusal.unavailable);
    router.go(InsightTab.carta.path);
    await tester.pumpAndSettle();
    expect(find.text('Semana de 21/12/2026'), findsOneWidget);
    expect(count('writeLetter'), 0);
    api.failure = null;
    await tester.tap(find.text(LetterCopy.write));
    await tester.pumpAndSettle();
    expect(count('writeLetter'), 1);
    expect(find.text('Carta desta semana'), findsOneWidget);
  });

  testWidgets('sem a história inteira, nenhum pedido', (tester) async {
    await open(tester, state: wallet(revision: null));
    expect(count('writeLetter'), 0);
    expect(find.text('Tentar de novo'), findsOneWidget);
    expect(find.text('Semana de 21/12/2026'), findsOneWidget);
  });
}

class _Findings extends InheritedNotifier<ValueNotifier<List<FindingView>?>> {
  const _Findings({required super.notifier, required super.child});
}
