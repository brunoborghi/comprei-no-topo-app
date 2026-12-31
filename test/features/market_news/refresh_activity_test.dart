import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/brazil_market_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_quote_pulse.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_settings.dart';

class _Store extends Mock implements FirebaseFirestore {}

class _Portfolio extends Mock implements PortfolioBloc {}

class _LocalHttp extends HttpOverrides {}

const _network = bool.fromEnvironment('E06_LOOPBACK');
const _baseline = bool.fromEnvironment('E06_BEFORE');

void main() {
  setUpAll(() => registerFallbackValue(const PortfolioLiveQuotesRequested()));
  runMarketActivity();
}

/// Two independent test workers can emulate different tab lifecycles.
/// The regular suite exercises the complete sequence in one worker.
void runMarketActivity({bool? visibleTab}) {
  for (final open in [true, false]) {
    testWidgets('E06 atividade de mercado ${open ? "aberto" : "fechado"}', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final portfolio = _Portfolio();
      when(() => portfolio.state).thenReturn(const PortfolioState());
      when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
      // Um ritmo só para as três fontes, com os mercados abertos: aqui se mede
      // a visibilidade. O pregão está em visible_refresh_market_test.dart.
      final settings = FakeSettings(
        settings: const RemoteSettings(
          b3Refresh: Duration(seconds: 15),
          usRefresh: Duration(seconds: 15),
          continuousRefresh: Duration(seconds: 15),
          cardsRefresh: Duration(seconds: 15),
        ),
      );
      final start = tester.binding.clock.now();
      int elapsed() => tester.binding.clock.now().difference(start).inSeconds;
      const base = 1800000000;
      int stamp() => open ? base + elapsed() : base - 3600;
      int quoteAt = stamp(), chartAt = stamp();
      int quotes = 0, chart = 0, refs = 0, bytes = 0, pending = 0;
      String reply(Uri uri) {
        final symbol = uri.queryParameters['symbol'];
        if (symbol == null) {
          if (uri.path != '/api/market/quotes') {
            throw StateError('Resposta inesperada');
          }
          quotes++;
        } else {
          if (uri.path != '/api/market/candles') {
            throw StateError('Resposta inesperada');
          }
          if (symbol == 'ITUB4') {
            chart++;
          } else {
            refs++;
          }
        }
        final time = stamp();
        final result = jsonEncode(
          symbol == null
              ? {
                  'quotes': {
                    'ITUB4': {
                      'ticker': 'ITUB4',
                      'price': 42.25,
                      'updatedAt': DateTime.fromMillisecondsSinceEpoch(
                        time * 1000,
                        isUtc: true,
                      ).toIso8601String(),
                      'clock': {'operational': open},
                    },
                  },
                }
              : {
                  'symbol': symbol,
                  'range': uri.queryParameters['range'],
                  'interval': uri.queryParameters['interval'],
                  'bars': [
                    {'time': time, 'close': 42.25},
                  ],
                },
        );
        bytes += utf8.encode(result).length;
        return result;
      }

      final dio = Dio();
      HttpServer? server;
      final wire = Dio();
      late Zone real;
      int inFlight = 0;
      if (_network) {
        await tester.runAsync(() async {
          real = Zone.current;
          final local = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
          server = local;
          local.listen((request) async {
            final response = request.response;
            response.headers.contentType = ContentType.json;
            response.write(reply(request.uri));
            await response.close();
          });
          dio.options.baseUrl = 'http://127.0.0.1:${local.port}';
          wire.httpClientAdapter = IOHttpClientAdapter(
            createHttpClient: () =>
                _LocalHttp().createHttpClient(null)
                  ..findProxy = (_) => 'DIRECT',
          );
        });
      }
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (_network) {
              inFlight++;
              real.run(() async {
                try {
                  final response = await wire.getUri<Map<String, dynamic>>(
                    options.uri,
                  );
                  handler.resolve(
                    Response<Object>(
                      requestOptions: options,
                      statusCode: response.statusCode,
                      data: response.data,
                    ),
                  );
                } on DioException catch (e) {
                  handler.reject(e);
                } finally {
                  inFlight--;
                }
              });
            } else {
              handler.resolve(
                Response<Object>(
                  requestOptions: options,
                  statusCode: 200,
                  data: jsonDecode(reply(options.uri)),
                ),
              );
            }
          },
        ),
      );
      final remote = MarketRemoteDataSourceImpl(dio);
      final repo = LiveMarketRepositoryImpl(dio, _Store(), prefs);
      Future<void> pulse() async {
        pending++;
        final batch = await remote.fetchQuotes([
          'ITUB4',
          '^BVSP',
          'USDBRL=X',
          '^GSPC',
          'IFIX.SA',
        ]);
        final price = batch.quotes['ITUB4']!;
        if (price.price != 42.25) throw StateError('Resposta inesperada');
        quoteAt = price.updatedAt.millisecondsSinceEpoch ~/ 1000;
        pending--;
      }

      Future<void> refreshChart() async {
        pending++;
        final result = await repo.fetchCandles(
          symbol: 'ITUB4',
          // Como o gráfico aberto: a recarga ignora a guarda.
          read: MarketRead(fresh: true),
        );
        final bar = result.dataOrNull!.bars.single;
        if (bar.close != 42.25) throw StateError('Resposta inesperada');
        chartAt = bar.time;
        pending--;
      }

      when(() => portfolio.add(any(that: isA<PortfolioLiveQuotesRequested>())))
          .thenAnswer((_) {
            unawaited(pulse());
          });
      Widget screen({
        bool visible = true,
        bool paused = false,
        int seconds = 15,
      }) => MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              AppPortfolioScope.value(value: portfolio),
              BlocProvider<SettingsCubit>.value(value: settings),
            ],
            child: TickerMode(
              enabled: visible,
              child: PortfolioQuotePulse(
                child: Column(
                  children: [
                    CntIsolatedLiveCountdown(
                      intervalSeconds: seconds,
                      isPaused: paused || (_baseline && !visible),
                      onTogglePause: () {},
                      onRefreshTick: () => unawaited(refreshChart()),
                    ),
                    BrazilMarketStrip(
                      createReference: () =>
                          MarketReferenceBloc(LoadMarketCandles(repo)),
                      selected: 'ITUB4',
                      onSelect: (_) {},
                      paused: paused,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      Future<void> flush() async {
        await tester.pump(Duration.zero);
        // A restored route can mount its references in the first frame.
        if (!_network && pending > 0) await tester.pump(Duration.zero);
        if (_network) {
          for (int i = 0; i < 100; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 5)),
            );
            await tester.pump(Duration.zero);
            if (pending == 0 && inFlight == 0) break;
          }
        }
        expect(pending, 0);
        expect(inFlight, 0);
      }

      Future<void> measure(
        String label,
        int seconds,
        List<int> expected, [
        FutureOr<void> Function()? change,
      ]) async {
        quotes = chart = refs = bytes = 0;
        final from = DateTime.now().millisecondsSinceEpoch;
        final watch = Stopwatch()..start();
        if (change != null) await change();
        await flush();
        for (int i = 0; i < seconds; i++) {
          await tester.pump(const Duration(seconds: 1));
          if (pending > 0) await flush();
        }
        await flush();
        final counts = [quotes, chart, refs];
        final age = [base + elapsed() - quoteAt, base + elapsed() - chartAt];
        if (_network) {
          // ignore: avoid_print
          print(
            'E06 ${open ? "open" : "closed"} $label $seconds $counts $bytes $age ${watch.elapsedMilliseconds}ms $pid $from ${DateTime.now().millisecondsSinceEpoch}',
          );
        }
        if (!_baseline) expect(counts, expected, reason: label);
      }

      void lifecycle(AppLifecycleState state) =>
          tester.binding.handleAppLifecycleStateChanged(state);
      lifecycle(AppLifecycleState.resumed);
      await measure('mount', 0, [0, 0, 4], () => tester.pumpWidget(screen()));
      if (visibleTab != null) {
        if (!visibleTab) lifecycle(AppLifecycleState.hidden);
        await measure(
          visibleTab ? 'tabA' : 'tabB',
          60,
          visibleTab ? [4, 4, 16] : [0, 0, 0],
        );
        if (!visibleTab) {
          await measure('tabBReturn', 0, [
            1,
            1,
            4,
          ], () => lifecycle(AppLifecycleState.resumed));
        }
        await tester.pumpWidget(const SizedBox.shrink());
      } else {
        await measure('visible', 60, [4, 4, 16]);
        expect(quoteAt, stamp());
        expect(chartAt, stamp());
        await measure('inactive', 1, [
          0,
          0,
          0,
        ], () => lifecycle(AppLifecycleState.inactive));
        await measure('early', 0, [
          0,
          0,
          0,
        ], () => lifecycle(AppLifecycleState.resumed));
        await measure('hidden', 60, [
          0,
          0,
          0,
        ], () => lifecycle(AppLifecycleState.hidden));
        await measure('return', 0, [
          1,
          1,
          4,
        ], () => lifecycle(AppLifecycleState.resumed));
        if (!_baseline) {
          expect(chartAt, stamp());
          expect(quoteAt, stamp());
        }
        await measure('paused', 60, [
          0,
          0,
          0,
        ], () => lifecycle(AppLifecycleState.paused));
        await measure('resume', 0, [
          1,
          1,
          4,
        ], () => lifecycle(AppLifecycleState.resumed));
        await measure('other', 60, [
          0,
          0,
          0,
        ], () => tester.pumpWidget(screen(visible: false)));
        await measure('back', 0, [1, 1, 4], () => tester.pumpWidget(screen()));
        await measure('manualPause', 60, [
          4,
          0,
          0,
        ], () => tester.pumpWidget(screen(paused: true)));
        await measure('manual', 0, [0, 1, 0], () {
          unawaited(refreshChart());
        });
        await measure('interval30', 60, [
          4,
          2,
          16,
        ], () => tester.pumpWidget(screen(seconds: 30)));
        await measure('logout', 60, [
          0,
          0,
          0,
        ], () => tester.pumpWidget(const SizedBox.shrink()));
        if (!_baseline) {
          lifecycle(AppLifecycleState.hidden);
          await measure('mountedHidden', 60, [
            0,
            0,
            0,
          ], () => tester.pumpWidget(screen()));
          await measure('firstVisible', 0, [
            0,
            0,
            4,
          ], () => lifecycle(AppLifecycleState.resumed));
          await measure('short', 14, [0, 0, 0]);
          expect(find.text('Atualiza a cada 15 s'), findsOneWidget);
          await measure('due', 1, [1, 1, 4]);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
      dio.close(force: true);
      if (server != null) {
        await tester.runAsync(() async {
          wire.close(force: true);
          await server!.close(force: true).timeout(const Duration(seconds: 2));
        });
      }
    });
  }
}
