import 'dart:async';

import 'package:comprei_no_topo_app/app/insights/questions.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/question_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/questions_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/pages/compass_page.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_ai_text.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/fake_insights_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import '../support/cnt_app.dart';
import '../support/journey_fixture.dart' show journeyPortfolio;
import '../support/questions_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
  void show(PortfolioState state) => emit(state);
}

class _Refresh extends Mock implements PortfolioRefresh {}

void main() {
  late _Portfolio portfolio;
  late _Refresh refresh;
  late List<QuestionCubit> created;
  late ValueNotifier<InsightTab> tab;

  setUpAll(() {
    registerFallbackValue(const PortfolioState());
    return initializeDateFormatting('pt_BR');
  });
  setUp(() {
    portfolio = _Portfolio(journeyPortfolio(questionSnapshot()));
    refresh = _Refresh();
    created = [];
    tab = ValueNotifier(InsightTab.perguntas);
    getIt.registerFactory<QuestionCubit>(() {
      created.add(QuestionCubit());
      return created.last;
    });
  });
  tearDown(() async {
    await getIt.reset();
    await portfolio.close();
    tab.dispose();
  });

  Future<void> show(WidgetTester tester, {bool masked = false}) async {
    tester.view
      ..physicalSize = const Size(1440, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await privacy.setMasked(masked);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          InheritedProvider<PortfolioFeed>.value(
            value: PortfolioFeed(portfolio),
            startListening: (element, feed) => feed.stream
                .listen((_) => element.markNeedsNotifyDependents())
                .cancel,
          ),
          RepositoryProvider<PortfolioRefresh>.value(value: refresh),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: ValueListenableBuilder(
              valueListenable: tab,
              builder: (_, tab, _) => questionsHost(
                CompassPage(
                  tab: tab,
                  onTabChanged: (_) {},
                  sources: const InsightSources(
                    questions: questionsSource,
                    onExplain: explainAnswer,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('as contas só nascem quando a aba abre', (tester) async {
    tab.value = InsightTab.carta;
    await show(tester);
    expect(created, isEmpty);
    tab.value = InsightTab.perguntas;
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(created, hasLength(1));
    expect(find.text('Maior pagador'), findsOneWidget);
    tab.value = InsightTab.carta;
    await tester.pump();
    tab.value = InsightTab.perguntas;
    await tester.pump(const Duration(seconds: 2));
    expect(created, hasLength(1));
  });

  testWidgets('sem proventos, a pergunta fica desligada com o motivo', (
    tester,
  ) async {
    portfolio.show(journeyPortfolio(questionSnapshot(withIncome: false)));
    await show(tester);
    expect(find.text(QuestionsCopy.gap(QuestionGap.noIncome)), findsOneWidget);
    // A lista e o título da resposta que abriu no lugar dela.
    expect(
      find.text(QuestionsCopy.text(QuestionId.concentration)),
      findsNWidgets(2),
    );
  });

  testWidgets('cada pergunta abre a sua resposta, sem estouro', (tester) async {
    await show(tester);
    for (final id in QuestionId.values) {
      await tester.tap(find.text(QuestionsCopy.text(id)).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text(QuestionsCopy.text(id)), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('com valores ocultos, somem os reais e ficam os percentuais', (
    tester,
  ) async {
    await show(tester, masked: true);
    await tester.tap(find.text(QuestionsCopy.text(QuestionId.marketDrop)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('−17%'), findsOneWidget);
    expect(find.textContaining('8.300'), findsNothing);
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel(RegExp(r'8[.,]3')), findsNothing);
    handle.dispose();
  });

  testWidgets('a falha oferece ler a carteira de novo', (tester) async {
    portfolio.show(
      const PortfolioState(
        ownerId: 'uid',
        isAuthenticated: true,
        status: PortfolioLoadStatus.failure,
        readFailed: true,
      ),
    );
    await show(tester);
    await tester.tap(find.text('Tentar de novo'));
    verify(() => refresh.retry(any())).called(1);
  });

  testWidgets('Explicar mostra o texto rotulado, abaixo da resposta', (
    tester,
  ) async {
    final api = FakeInsightsRepository(
      explanation: 'A renda vem de poucos pagadores.',
    );
    getIt.registerFactory(() => ExplainAnswer(api));
    await show(tester);
    expect(api.calls, isEmpty);
    await tester.tap(find.text(QuestionsCopy.explain));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(api.calls, ['explain income_sources']);
    expect(find.text(api.explanation!), findsOneWidget);
    expect(find.byType(InsightAiText), findsOneWidget);
    expect(find.text('Maior pagador'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(api.explanation!)).dy,
      greaterThan(tester.getTopLeft(find.text('Maior pagador')).dy),
    );
  });

  testWidgets('a explicação pedida por uma conta não aparece na outra', (
    tester,
  ) async {
    final held = Completer<void>();
    final api = FakeInsightsRepository(
      explanation: 'A renda vem de poucos pagadores.',
    )..hold = held.future;
    getIt.registerFactory(() => ExplainAnswer(api));
    await show(tester);
    await tester.tap(find.text(QuestionsCopy.explain));
    await tester.pump();
    portfolio.show(
      journeyPortfolio(questionSnapshot()).copyWith(ownerId: 'outra'),
    );
    await tester.pump();
    held.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Maior pagador'), findsOneWidget);
    expect(find.text(api.explanation!), findsNothing);
  });

  testWidgets('outra conta começa do zero', (tester) async {
    await show(tester);
    portfolio.show(const PortfolioState(ownerId: 'outra'));
    await tester.pump();
    await tester.pump();
    expect(created, hasLength(2));
    expect(created.first.isClosed, isTrue);
    expect(find.text('Maior pagador'), findsNothing);
    expect(find.byType(CntAreaSkeleton), findsWidgets);
  });
}
