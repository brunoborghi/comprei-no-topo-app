// Capturas do PR 8.10 de `ds-cume`, com valores ocultos. Fora do conjunto
// padrão:
// flutter test --update-goldens test/widgetbook/onda8_ocultos_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/app/risk_cerrado.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_cerrado_notes_repository.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue:
      '../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda8/8.10',
);

class _Portfolio extends Mock implements PortfolioBloc {}

class _Financials extends Mock implements CvmFinancialsBloc {}

final _now = DateTime.now().toUtc();

final _assets = [
  for (final (ticker, name, kind, quantity, average, price, weight, target) in [
    ('VALE3', 'Vale', AssetClass.acoesBr, 300.0, 58.0, 62.18, 24.9, 0.0),
    ('ITUB4', 'Itaú', AssetClass.acoesBr, 600.0, 31.0, 38.05, 30.5, 0.0),
    ('HGLG11', 'CSHG', AssetClass.fiis, 120.0, 165.0, 158.2, 25.4, 0.0),
    ('IVVB11', 'iShares', AssetClass.etfs, 40.0, 310.0, 358.0, 19.2, 0.0),
  ])
    PortfolioAssetEntity(
      id: ticker,
      ownerId: 'uid',
      ticker: ticker,
      name: name,
      assetClass: kind,
      sector: 'Teste',
      currency: CurrencyCode.brl,
      quantity: quantity,
      avgPrice: average,
      currentPrice: price,
      fxRate: 1,
      balanceBrl: quantity * price,
      investedBrl: quantity * average,
      weightPct: weight,
      targetPct: target,
      dy12m: 7.2,
      yoc12m: 8.1,
      dailyChangePct: .8,
      variationPct: (price / average - 1) * 100,
      profitabilityPct: 14.2,
      profitabilityMethod: 'twr_daily',
      totalDividendsBrl: 1480,
      createdAt: _now,
      updatedAt: _now,
    ),
];

PortfolioBloc _portfolio() {
  PortfolioTransactionEntity entry(String ticker, int month, double total) =>
      PortfolioTransactionEntity(
        id: '$ticker-$month',
        ownerId: 'uid',
        date: '${_now.year}-${month.toString().padLeft(2, '0')}-15',
        group: TransactionGroup.renda,
        type: TransactionType.dividendo,
        ticker: ticker,
        assetClass: ticker == 'HGLG11' ? AssetClass.fiis : AssetClass.acoesBr,
        totalBrl: total,
        feesBrl: 0,
        status: 'Confirmado',
        notes: '',
        createdAt: _now,
        updatedAt: _now,
      );
  Map<String, Object?> pair(String left, String right, double value) => {
    'scope': 'class',
    'left': left,
    'right': right,
    'correlation': {'value': value, 'n': 24},
  };
  final snapshot = PortfolioSnapshot(
    assets: _assets,
    classTargets: const {
      AssetClass.acoesBr: 50,
      AssetClass.fiis: 30,
      AssetClass.etfs: 20,
    },
    transactions: [
      for (var month = 1; month <= 11; month++) entry('HGLG11', month, 132),
      for (final month in [3, 8]) entry('VALE3', month, 610),
      for (final month in [2, 5, 9]) entry('ITUB4', month, 240),
    ],
    returnReport: decodeReturnReport(
      const {'revision': 'rev-1'},
      risk: {
        'from': '2025-01',
        'through': '2026-11',
        'revision': 'rev-1',
        'rows': const <Object?>[],
        'pairs': [
          pair('Ações BR', 'Ações BR', 1),
          pair('FIIs', 'FIIs', 1),
          pair('ETFs', 'ETFs', 1),
          pair('Ações BR', 'FIIs', .42),
          pair('Ações BR', 'ETFs', -.18),
          pair('ETFs', 'FIIs', .07),
        ],
      },
    ),
  );
  final bloc = _Portfolio();
  when(() => bloc.state).thenReturn(
    PortfolioState(
      status: PortfolioLoadStatus.ready,
      snapshot: snapshot,
      summary: const PortfolioValuationService().computeSummary(snapshot),
    ),
  );
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(() => bloc.close()).thenAnswer((_) async {});
  return bloc;
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final (width, dark) in [(1440.0, true), (390.0, false)]) {
    for (final (name, page, height, tap)
        in <(String, Widget Function(), double, String?)>[
          (
            'ativos',
            () => const AssetsPage(),
            width > 800 ? 1000 : 1500,
            'Ações BR',
          ),
          (
            'raio-x',
            () => SecurityRaioXPane(asset: _assets.first),
            width > 800 ? 1100 : 1900,
            null,
          ),
          (
            'risco',
            () => const AppRiskCerradoPage(),
            width > 800 ? 1900 : 3200,
            null,
          ),
          (
            'metas',
            () => const AppRiskCerradoPage(openTargets: true),
            width > 800 ? 1500 : 2700,
            null,
          ),
          (
            'proventos',
            () => const DividendsLedgerPage(),
            width > 800 ? 2100 : 3400,
            null,
          ),
        ]) {
      testWidgets('$name ${width.toInt()}', (tester) async {
        tester.view
          ..physicalSize = Size(width, height)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({
          'comprei_no_topo_privacy_masked': true,
        });
        final prefs = await SharedPreferences.getInstance();
        await getIt.reset();
        final financials = _Financials();
        when(() => financials.state).thenReturn(const CvmFinancialsState());
        when(() => financials.stream).thenAnswer((_) => const Stream.empty());
        when(financials.close).thenAnswer((_) async {});
        getIt
          ..registerFactory<CvmFinancialsBloc>(() => financials)
          ..registerFactory<DividendsLedgerBloc>(
            () => DividendsLedgerBloc.withoutMarket(
              const DividendLedgerService(DividendsAnalyticsService()),
            ),
          )
          ..registerFactory<RiskCerradoBloc>(
            () => RiskCerradoBloc(
              const RiskCerradoService(),
              FakeCerradoNotesRepository(),
            ),
          );
        const capture = Key('capture');
        await tester.pumpWidget(
          RepaintBoundary(
            key: capture,
            child: MultiBlocProvider(
              providers: [
                AppPortfolioScope.value(value: _portfolio()),
                BlocProvider<PrivacyCubit>(
                  create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
                ),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: dark ? CntTheme.dark() : CntTheme.light(),
                home: Scaffold(body: page()),
              ),
            ),
          ),
        );
        Future<void> settle() async {
          for (var i = 0; i < 15; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        await settle();
        if (tap != null) {
          await tester.tap(find.text(tap).last);
          await settle();
        }
        expect(tester.takeException(), isNull);
        expect(
          find.textContaining(RegExp(r'R\$ ?[0-9]'), findRichText: true),
          name == 'raio-x' || name == 'ativos' ? anything : findsNothing,
        );
        await expectLater(
          find.byKey(capture),
          matchesGoldenFile(
            '$_folder/$name-oculto-${width.toInt()}-${dark ? 'escuro' : 'claro'}.png',
          ),
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
