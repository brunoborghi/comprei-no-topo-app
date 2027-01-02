// Capturas do PR 10A de `ds-cume`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda10_topo_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_overview_page.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/cvm_stub.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue:
      '../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda10/10a',
);

class _Portfolio extends Mock implements PortfolioBloc {}

class _Live extends Mock implements LiveMarketRepository {}

final _now = DateTime.utc(2026, 12, 28);
double _price(DateTime at) {
  final day = at.difference(DateTime.utc(2024)).inDays;
  return 24 + day / 80 + math.sin(day / 70) * 5;
}

PortfolioTransactionEntity _buy(int year, int month, int day, double units) {
  final at = DateTime.utc(year, month, day);
  final price = _price(at);
  return PortfolioTransactionEntity(
    id: '$at',
    ownerId: 'uid',
    date: at.toIso8601String().substring(0, 10),
    group: TransactionGroup.negociacao,
    type: TransactionType.compra,
    ticker: 'ITUB4',
    assetClass: AssetClass.acoesBr,
    quantity: units,
    unitPrice: price,
    totalBrl: price * units,
    feesBrl: 0,
    status: 'Confirmado',
    notes: '',
    createdAt: at,
    updatedAt: at,
  );
}

final _buys = [
  _buy(2025, 2, 10, 200),
  _buy(2025, 6, 5, 100),
  _buy(2025, 6, 20, 100),
  _buy(2025, 11, 4, 150),
  _buy(2026, 5, 12, 100),
  _buy(2026, 9, 15, 120),
];

PortfolioSnapshot _snapshot() {
  final position = [for (var i = 0; i < 23; i++) DateTime.utc(2025, 2 + i)];
  double units(DateTime end) => _buys
      .where((b) => b.parsedDate!.isBefore(end))
      .fold(0, (sum, b) => sum + b.quantity!);
  double cost(DateTime end) => _buys
      .where((b) => b.parsedDate!.isBefore(end))
      .fold(0, (sum, b) => sum + b.totalBrl);
  ReturnSeries series(String? key, double scale, double base) => ReturnSeries(
    key: key,
    points: [
      for (final month in position)
        ReturnPoint(
          input: ReturnInput(
            month: month.toIso8601String().substring(0, 7),
            balance:
                base +
                scale *
                    units(DateTime.utc(month.year, month.month + 1)) *
                    _price(DateTime.utc(month.year, month.month, 27)),
            capital:
                base * .9 +
                scale * cost(DateTime.utc(month.year, month.month + 1)),
          ),
        ),
    ],
  );
  final held = units(_now), price = _price(_now);
  PortfolioAssetEntity asset(String ticker, AssetClass kind, double weight) =>
      PortfolioAssetEntity(
        id: ticker,
        ownerId: 'uid',
        ticker: ticker,
        name: ticker == 'ITUB4' ? 'Itaú Unibanco' : ticker,
        assetClass: kind,
        sector: 'Teste',
        currency: CurrencyCode.brl,
        quantity: held,
        avgPrice: cost(_now) / held,
        currentPrice: price,
        fxRate: 1,
        balanceBrl: held * price,
        investedBrl: cost(_now),
        weightPct: weight,
        createdAt: _now,
        updatedAt: _now,
      );
  return PortfolioSnapshot(
    assets: [
      asset('ITUB4', AssetClass.acoesBr, 50),
      asset('HGLG11', AssetClass.fiis, 50),
    ],
    transactions: _buys,
    returnReport: ReturnReport(
      through: '2026-12-28',
      management: const ManagementReport.empty(),
      legacy: false,
      portfolio: series(null, 2, 0),
      instruments: [series('ITUB4', 1, 0)],
    ),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final (width, dark, masked) in [
    (1440.0, true, false),
    (1440.0, false, false),
    (390.0, false, false),
    (390.0, true, true),
  ]) {
    testWidgets('topo $width $dark $masked', (tester) async {
      tester.view
        ..physicalSize = Size(width, width < 600 ? 1900 : 1500)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'comprei_no_topo_privacy_masked': masked,
      });
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      if (!getIt.isRegistered<ComputeValuationUseCase>()) {
        getIt.registerLazySingleton<ComputeValuationUseCase>(
          () => ComputeValuationUseCase(const SecurityValuationService()),
        );
      }
      registerEmptyCvm();
      final live = _Live();
      when(
        () => live.fetchCandles(
          read: any(named: 'read'),
          symbol: any(named: 'symbol'),
          range: any(named: 'range'),
          interval: any(named: 'interval'),
        ),
      ).thenAnswer(
        (call) async => Success(
          CandleSeriesEntity(
            symbol: call.namedArguments[#symbol] as String,
            resolvedSymbol: 'ITUB4',
            name: 'Itaú',
            exchange: 'B3',
            currency: 'BRL',
            range: '5y',
            interval: '1d',
            isIntraday: false,
            fetchedAt: _now,
            bars: [
              for (
                var at = DateTime.utc(2024);
                at.isBefore(_now);
                at = at.add(const Duration(days: 1))
              )
                CandleBarEntity(
                  time: at.millisecondsSinceEpoch ~/ 1000,
                  open: _price(at),
                  high: _price(at) * 1.01,
                  low: _price(at) * .99,
                  close: _price(at),
                  volume: 1,
                ),
            ],
          ),
        ),
      );
      if (getIt.isRegistered<LoadMarketCandles>()) {
        await getIt.unregister<LoadMarketCandles>();
      }
      getIt.registerFactory(() => LoadMarketCandles(live));
      final snapshot = _snapshot();
      final bloc = _Portfolio();
      when(() => bloc.state).thenReturn(
        PortfolioState(
          status: PortfolioLoadStatus.ready,
          snapshot: snapshot,
          summary: const PortfolioValuationService().computeSummary(snapshot),
        ),
      );
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      when(bloc.close).thenAnswer((_) async {});

      const capture = Key('capture');
      final tone =
          '${width.toInt()}-${dark ? 'escuro' : 'claro'}${masked ? '-oculto' : ''}';
      Future<void> pump(Widget page) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          RepaintBoundary(
            key: capture,
            child: MultiBlocProvider(
              providers: [
                AppPortfolioScope.value(value: bloc),
                BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: dark ? CntTheme.dark() : CntTheme.light(),
                home: Scaffold(body: page),
              ),
            ),
          ),
        );
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> shoot(String name) => expectLater(
        find.byKey(capture),
        matchesGoldenFile('$_folder/$name-$tone.png'),
      );

      await pump(
        PortfolioOverviewPage(
          activeAlertTickersFor: (_) => const [],
          marketPanel: ({
            required state,
            required pendingPortfolio,
            required isWide,
          }) => const SizedBox.shrink(),
        ),
      );
      await shoot('visao-geral');
      await pump(const AssetsPage());
      await shoot('ativos');
      await tester.tap(find.text(AssetClass.acoesBr.label).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ITUB4').last);
      await tester.pumpAndSettle();
      await shoot('raiox');
    });
  }
}
