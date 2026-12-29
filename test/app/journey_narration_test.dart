import 'dart:convert';

import 'package:comprei_no_topo_app/app/journey.dart';
import 'package:comprei_no_topo_app/app/journey_narration.dart';
import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/repositories/ai_import_export_repository_impl.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_note_header.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/briefing_fixture.dart';
import '../support/cnt_app.dart';
import '../support/journey_app.dart';
import '../support/journey_fixture.dart';
import '../support/journey_income_fixture.dart';
import '../support/journey_steps_fixture.dart';
import '../support/journey_tops_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
  void show(PortfolioState state) => emit(state);
}

const _guest = PortfolioState(ownerId: 'guest');
const _note = 'Onze meses em sequência.';

void main() {
  group('sessão', () {
    late _Portfolio portfolio;
    late JourneyNarration narration;
    setUp(() {
      portfolio = _Portfolio(journeyPortfolio(journeyStepsSnapshot()));
      narration = JourneyNarration(
        PortfolioFeed(portfolio),
        now: () => journeyNow,
      );
    });
    tearDown(() async {
      await narration.close();
      await portfolio.close();
    });
    JourneyNarrationRequest begin() =>
        narration.begin(const ['WEGE3'], playful: true);
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('sem a página aberta, conta só o que a carteira já diz', () {
      final digest = begin().digest!;
      expect(digest.pins, isNotEmpty);
      expect(digest.pins.length, lessThanOrEqualTo(JourneyDigest.maxPins));
      expect(digest.playful, isTrue);
      // Nada foi lido da rede nem da conta: o que falta não vira zero.
      expect([
        digest.crossing,
        digest.overcome,
        digest.streakMonths,
      ], everyElement(isNull));
      expect(digest.nextStepPct, isNull);
    });

    test(
      'carteira ausente ou com história incompleta omite o resumo',
      () async {
        portfolio.show(journeyPortfolio(journeySnapshot(revision: null)));
        expect(begin().digest, isNull);
        portfolio.show(_guest);
        expect(begin().digest, isNull);
        await settle();
      },
    );

    test('vale a nota do último boletim, e um sem nota a retira', () {
      begin().deliver(_note, journeyNow);
      expect(narration.state?.text, _note);
      begin().deliver(null, journeyNow);
      expect(narration.state, isNull);
    });

    test('trocar de conta descarta a nota e a resposta atrasada', () async {
      final late = begin();
      begin().deliver(_note, journeyNow);
      portfolio.show(journeyPortfolio(journeyStepsSnapshot(), ownerId: 'B'));
      await settle();
      expect(narration.state, isNull);
      late.deliver(_note, journeyNow);
      expect(narration.state, isNull);
    });

    test('o mesmo titular que entra de novo não recupera a nota', () async {
      final late = begin();
      begin().deliver(_note, journeyNow);
      portfolio
        ..show(_guest)
        ..show(journeyPortfolio(journeyStepsSnapshot()));
      await settle();
      late.deliver(_note, journeyNow);
      expect(narration.state, isNull);
    });

    test('atualizar a carteira mantém a nota', () async {
      begin().deliver(_note, journeyNow);
      portfolio.show(journeyPortfolio(journeySnapshot(revision: 8)));
      await settle();
      expect(narration.state?.text, _note);
    });
  });

  group('app', () {
    late HeldMarket market;
    late _Portfolio portfolio;
    late List<Map<String, dynamic>> sent;
    late Object? note;

    setUp(() async {
      await getIt.reset();
      addTearDown(getIt.reset);
      market = HeldMarket();
      sent = [];
      note = _note;
      SharedPreferences.setMockInitialValues({});
      registerJourney(
        market: market,
        settings: FakeJourneySettings()
          ..saved = JourneySettings(
            ownerId: 'uid',
            incomeSteps: [incomeStep('s1', 'Aluguel da Rua X', 260)],
          ),
        preferences: SharedDevicePreferences(
          await SharedPreferences.getInstance(),
        ),
      );
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              sent.add(request.data as Map<String, dynamic>);
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {'briefing': briefingJson(note: note)},
                ),
              );
            },
          ),
        );
      addTearDown(dio.close);
      getIt.registerFactory(
        () => AiAnalystBloc(
          AiImportExportRepositoryImpl(
            dio,
            LocalFileParserAndExporter(const PortfolioExportService()),
          ),
        ),
      );
    });

    Future<void> show(WidgetTester tester, {bool page = true}) async {
      tester.view
        ..physicalSize = const Size(2000, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final privacy = await testPrivacy();
      addTearDown(privacy.close);
      portfolio = _Portfolio(journeyPortfolio(journeyStepsSnapshot()));
      addTearDown(portfolio.close);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            BlocProvider<PrivacyCubit>.value(value: privacy),
            // Como em AppPortfolioScope: quem lê a carteira é refeito.
            InheritedProvider<PortfolioFeed>.value(
              value: PortfolioFeed(portfolio),
              startListening: (element, feed) => feed.stream
                  .listen((_) => element.markNeedsNotifyDependents())
                  .cancel,
            ),
          ],
          child: AppMarketActions(
            now: () => journeyNow,
            child: MaterialApp(
              theme: CntTheme.dark(),
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(2000, 3000),
                  disableAnimations: true,
                ),
                child: Scaffold(
                  body: Row(
                    children: [
                      Expanded(
                        child: Builder(
                          builder: (context) => SingleChildScrollView(
                            child: MarketActions.of(context).briefing(
                              headlines: const [],
                              focusIndicators: const [],
                            ),
                          ),
                        ),
                      ),
                      if (page)
                        Expanded(child: AppJourneyPage(now: () => journeyNow)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> brief(
      WidgetTester tester, [
      String label = 'Gerar resumo',
    ]) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    Finder inPage(String text) => find.descendant(
      of: find.byType(JourneyNoteHeader),
      matching: find.text(text),
    );
    Finder inCard(String text) => find.descendant(
      of: find.byType(AiMarketBriefingCard),
      matching: find.text(text),
    );

    testWidgets('o pedido leva o resumo, e a nota chega ao cartão e à página', (
      tester,
    ) async {
      await show(tester);
      market
        ..succeed(0, nearTopCloses)
        ..succeed(1);
      await tester.pumpAndSettle();
      expect(inPage(_note), findsNothing);
      // A página não pede o boletim.
      expect(sent, isEmpty);

      await brief(tester);
      final journey = sent.single['journey'] as Map<String, dynamic>;
      expect(journey['crossing'], 1);
      expect(journey['overcome'], 0);
      expect(journey['streakMonths'], greaterThan(0));
      expect(journey['nextStepPct'], 87);
      expect(journey['playful'], isFalse);
      expect({
        for (final pin in journey['pins'] as List) ...(pin as Map).keys,
      }, everyElement(isIn(['kind', 'date', 'ticker', 'pct', 'count'])));
      // Nem o nome nem o valor do degrau próprio.
      final body = jsonEncode(sent.single);
      expect(body, isNot(contains('Aluguel')));
      expect(body, isNot(contains('260')));

      expect(inCard('Sua travessia'), findsOneWidget);
      expect(inCard(_note), findsOneWidget);
      expect(inPage(_note), findsOneWidget);
      expect(inPage('Gerado por IA · 28/12/2026'), findsOneWidget);

      note = 'compre mais';
      await brief(tester, 'Atualizar');
      expect(sent, hasLength(2));
      expect(inCard('Resumo'), findsOneWidget);
      expect(find.text('Sua travessia'), findsNothing);
      expect(inPage(_note), findsNothing);
      expect(find.text('compre mais'), findsNothing);
    });

    testWidgets('o boletim não espera os preços nem os pede', (tester) async {
      await show(tester);
      final asked = market.requests.length;
      await brief(tester);
      final journey = sent.single['journey'] as Map<String, dynamic>;
      expect(journey, isNot(contains('crossing')));
      expect(journey, isNot(contains('overcome')));
      expect(inPage(_note), findsOneWidget);
      expect(market.requests, hasLength(asked));
    });

    testWidgets('sem a página, o pedido não faz outra leitura', (tester) async {
      await show(tester, page: false);
      await brief(tester);
      expect(sent.single['journey'], isNotNull);
      expect(market.requests, isEmpty);
      expect(inCard(_note), findsOneWidget);
    });

    testWidgets('a nota da conta A não aparece na B', (tester) async {
      await show(tester);
      await brief(tester);
      expect(find.text(_note), findsNWidgets(2));
      portfolio.show(journeyPortfolio(journeyStepsSnapshot(), ownerId: 'B'));
      await tester.pumpAndSettle();
      expect(find.text(_note), findsNothing);
      expect(sent, hasLength(1));
    });

    testWidgets('carteira incompleta: boletim sem resumo', (tester) async {
      await show(tester);
      portfolio.show(journeyPortfolio(journeySnapshot(revision: null)));
      await tester.pumpAndSettle();
      await brief(tester);
      expect(sent.single, isNot(contains('journey')));
      expect(inCard('Resumo'), findsOneWidget);
    });
  });
}
