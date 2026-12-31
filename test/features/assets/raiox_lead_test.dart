import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/cnt_app.dart';
import '../../support/journey_tops_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Statements extends Mock implements MarketIntelligenceRepository {}

ReturnSeries _series(String ticker, double last) => ReturnSeries(
  scope: 'instrument',
  key: ticker,
  points: [
    for (final (month, balance) in [
      ('2026-08', 900.0),
      ('2026-09', 1000.0),
      ('2026-12', last),
    ])
      ReturnPoint(
        returnPct: 1,
        input: ReturnInput(
          month: month,
          balance: balance,
          capital: 900,
          cdiPct: 1,
        ),
      ),
  ],
);

void main() {
  setUpAll(() {
    registerFallbackValue(StatementPeriod.annual);
    return initializeDateFormatting('pt_BR');
  });

  late PrivacyCubit privacy;
  late HeldMarket market;
  setUp(() async {
    privacy = await testPrivacy();
    addTearDown(privacy.close);
    market = HeldMarket();
  });

  Future<void> show(
    WidgetTester tester,
    PortfolioAssetEntity asset, {
    bool marketOnly = false,
    bool report = true,
    bool playful = false,
    bool pending = false,
  }) async {
    tester.view
      ..physicalSize = const Size(900, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = _Portfolio(), statements = _Statements();
    when(
      () => statements.getFinancials(
        any(),
        period: any(named: 'period'),
        read: any(named: 'read'),
      ),
    ).thenAnswer((_) => Completer<Never>().future);
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.state).thenReturn(
      PortfolioState(
        ownerId: 'uid',
        isAuthenticated: true,
        status: pending
            ? PortfolioLoadStatus.loading
            : PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(
          assets: pending ? const [] : [topsAsset('WEGE3'), topsAsset('ITUB4')],
          transactions: [topsBuy('2025-07-10'), topsBuy('2026-12-01')],
          returnReport: report
              ? ReturnReport(
                  through: '2026-12-28',
                  instruments: [_series('WEGE3', 921), _series('ITUB4', 1100)],
                  management: const ManagementReport.empty(),
                  legacy: false,
                )
              : null,
        ),
      ),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: CntVoice(
          playful: playful,
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: SecurityRaioXPane(
                asset: asset,
                marketOnly: marketOnly,
                profile: () => null,
                benchmark: () => null,
                candles: () => LoadMarketCandles(market),
                statements: () => CvmFinancialsBloc(statements),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  final line = find.byType(CntLeadLine);
  String said(WidgetTester tester) =>
      tester.widget<CntLeadLine>(line).readout.text;

  testWidgets('a distância primeiro e a travessia quando as velas chegam', (
    tester,
  ) async {
    await show(tester, topsAsset('WEGE3'));
    expect(
      said(tester),
      startsWith('Sua posição está 7,9% abaixo do topo, há '),
    );
    expect(said(tester), isNot(contains('travessia')));
    market.succeed(0, crossingCloses);
    await tester.pump();
    await tester.pump();
    expect(said(tester), endsWith('. Em travessia há 17 meses.'));
    // Entre o nome do ativo e o preço.
    expect(
      tester.getTopLeft(line).dy,
      lessThan(tester.getTopLeft(find.byType(CntAmount).first).dy),
    );
  });

  testWidgets('valores ocultos: a mesma frase; tom descontraído: o dele', (
    tester,
  ) async {
    await privacy.toggle();
    await show(tester, topsAsset('WEGE3'), playful: true);
    market.succeed(0, crossingCloses);
    await tester.pump();
    await tester.pump();
    expect(
      said(tester),
      startsWith('Sua posição está 7,9% abaixo do topo, há '),
    );
    expect(said(tester), endsWith('17 meses e contando. Segura.'));
    expect(said(tester), isNot(contains('R\$')));
  });

  testWidgets('compra superada não entra na frase', (tester) async {
    await show(tester, topsAsset('WEGE3'));
    market.succeed(0, overcomeCloses);
    await tester.pump();
    await tester.pump();
    expect(said(tester), isNot(contains('ravessia')));
  });

  testWidgets('sem posição ou sem série, sem frase', (tester) async {
    await show(tester, topsAsset('WEGE3', quantity: 0), marketOnly: true);
    expect(line, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await show(tester, topsAsset('WEGE3', quantity: 0));
    expect(line, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await show(tester, topsAsset('WEGE3'), report: false);
    expect(line, findsNothing);
  });

  testWidgets('com a carteira a caminho, a linha fica reservada', (
    tester,
  ) async {
    final waiting = find.byWidgetPredicate(
      (w) => w is CntAreaSkeleton && w.label == 'Carregando a leitura',
    );
    await show(tester, topsAsset('WEGE3'), report: false, pending: true);
    expect(waiting, findsOneWidget);
    expect(line, findsNothing);
    await tester.pumpWidget(const SizedBox());
    // Fora da carteira nunca há frase, nem espera.
    await show(
      tester,
      topsAsset('WEGE3', quantity: 0),
      marketOnly: true,
      report: false,
      pending: true,
    );
    expect(waiting, findsNothing);
  });

  testWidgets('trocar de ativo troca a frase de uma vez', (tester) async {
    await show(tester, topsAsset('WEGE3'));
    market.succeed(0, crossingCloses);
    await tester.pump();
    await show(tester, topsAsset('ITUB4'));
    expect(line, findsOneWidget);
    expect(said(tester), startsWith('Sua posição está no topo'));
    expect(find.textContaining('abaixo do topo, há'), findsNothing);
  });
}
