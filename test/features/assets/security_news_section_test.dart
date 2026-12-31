import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/security_news_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_news_section.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_noticias.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/cume_widths.dart';

class _Market extends Mock implements LiveMarketRepository {}

const _section = Key('fora');

void main() {
  late _Market market;
  late Result<FeedItems<NewsItemEntity>> Function() answer;
  late List<MarketRead?> reads;

  setUpAll(() {
    registerFallbackValue(const NewsFeedQuery());
    return initializeDateFormatting('pt_BR');
  });
  setUp(() {
    market = _Market();
    reads = [];
    answer = () => Success(FeedItems(catalogSecurityNews(), partial: true));
    when(() => market.fetchNewsFeed(any(), read: any(named: 'read')))
        .thenAnswer((call) async {
          reads.add(call.namedArguments[#read] as MarketRead?);
          return answer();
        });
  });

  group('SecurityNewsBloc', () {
    Future<SecurityNewsState> read(String ticker) async {
      final bloc = SecurityNewsBloc(LoadNewsFeed(market), ticker)
        ..add(const SecurityNewsRequested());
      addTearDown(bloc.close);
      await pumpEventQueue();
      return bloc.state;
    }

    test('as 5 mais recentes do ativo, sem as gerais do mercado', () async {
      final state = await read('cnta3.sa');
      expect(state.items.map((n) => n.id), [
        'completa',
        for (var i = 1; i <= 4; i++) 'ativo-$i',
      ]);
      verify(
        () => market.fetchNewsFeed(
          const NewsFeedQuery(tickers: ['CNTA3']),
          read: any(named: 'read'),
        ),
      ).called(1);
    });

    test('nenhuma do ativo é lista vazia; falha é falha', () async {
      final none = await read('CNTX3');
      expect(none.items, isEmpty);
      expect((none.failure, none.loading), (null, false));
      answer = () => const Err(NetworkFailure());
      expect((await read('CNTA3')).failure, isA<NetworkFailure>());
    });

    test('fechar cancela a leitura', () async {
      final bloc = SecurityNewsBloc(LoadNewsFeed(market), 'CNTA3')
        ..add(const SecurityNewsRequested());
      await pumpEventQueue();
      await bloc.close();
      expect(reads.single!.cancelled, isTrue);
    });
  });

  for (final width in [375.0, 1024.0, 1440.0]) {
    for (final dark in [true, false]) {
      testWidgets('todos os estados cabem em $width, escuro=$dark', (
        tester,
      ) async {
        final at = (width: width, scale: 1.0, dark: dark, masked: false);
        for (final kind in SecurityNewsKind.values) {
          await showCume(
            tester,
            SecurityNewsPreview(kind, key: ValueKey(kind)),
            at,
            height: 2000,
          );
          await tester.pump(const Duration(seconds: 2));
          expect(tester.takeException(), isNull, reason: kind.name);
          expect(
            cumeProblems(tester, at).where((p) => p.startsWith('prosa')),
            isEmpty,
            reason: kind.name,
          );
          final title = find.text('Notícias');
          switch (kind) {
            case SecurityNewsKind.none:
              expect(title, findsNothing);
              expect(
                tester.getSize(find.byType(SecurityNewsSection)).height,
                0,
              );
            case SecurityNewsKind.ready:
              expect(find.byType(CntDataRow), findsNWidgets(5));
              expect(find.textContaining('Assunto geral'), findsNothing);
            case SecurityNewsKind.sourceDown:
              expect(
                find.textContaining('não respondeu por completo'),
                findsOneWidget,
              );
              expect(find.text('Ver todas'), findsOneWidget);
            case SecurityNewsKind.failed:
              expect(find.text('Tentar de novo'), findsOneWidget);
              expect(find.text('Ver todas'), findsNothing);
            case SecurityNewsKind.loading:
              expect(title, findsOneWidget);
          }
        }
      });
    }
  }

  test('sem o contêiner, o encaixe não ocupa espaço', () {
    expect(securityNewsSlot('CNTA3'), isNull);
  });

  testWidgets('Tentar de novo refaz a leitura', (tester) async {
    answer = () => const Err(NetworkFailure());
    await showCume(
      tester,
      SecurityNewsSection(ticker: 'CNTA3', load: LoadNewsFeed(market)),
      (width: 1440, scale: 1, dark: true, masked: false),
    );
    await tester.pumpAndSettle();
    answer = () => Success(FeedItems(catalogSecurityNews(), partial: true));
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.byType(CntDataRow), findsNWidgets(5));
    expect(reads, hasLength(2));
  });

  for (final inPanel in [true, false]) {
    testWidgets('Ver todas leva a Notícias do ativo, em painel=$inPanel', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      getIt.registerFactory<LoadNewsFeed>(() => LoadNewsFeed(market));
      addTearDown(getIt.reset);
      final router = GoRouter(
        initialLocation: '/ativos',
        routes: [
          GoRoute(
            path: '/ativos',
            builder: (context, _) => Scaffold(
              body: inPanel
                  ? TextButton(
                      key: _section,
                      onPressed: () => showCntRightDrawer<void>(
                        context: context,
                        title: 'Raio-X',
                        body: securityNewsSlot('CNTA3')!,
                      ),
                      child: const Text('Abrir'),
                    )
                  : SingleChildScrollView(child: securityNewsSlot('CNTA3')),
            ),
          ),
          GoRoute(
            path: '/noticias',
            builder: (_, state) => Text('${state.uri}'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
      );
      await tester.pumpAndSettle();
      if (inPanel) {
        await tester.tap(find.byKey(_section));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Ver todas'));
      await tester.pumpAndSettle();
      expect(find.text('/noticias?ticker=CNTA3'), findsOneWidget);
      expect(find.text('Raio-X'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
