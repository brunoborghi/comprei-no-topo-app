// Capturas do PR 8.6 de `ds-cume`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda8_planejamento_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue: '../../openspec/changes/ds-cume/evidencias/onda8/8.6',
);

class _Portfolio extends Mock implements PortfolioBloc {}

void _swap<T extends Object>(T Function() create) {
  if (getIt.isRegistered<T>()) getIt.unregister<T>();
  getIt.registerFactory<T>(create);
}

final _now = DateTime.now().toUtc();

PortfolioBloc _portfolio() {
  PortfolioAssetEntity asset(
    String ticker,
    String name,
    AssetClass kind,
    double quantity,
    double price,
    double? yield,
  ) => PortfolioAssetEntity(
    id: ticker,
    ownerId: 'uid',
    ticker: ticker,
    name: name,
    assetClass: kind,
    sector: 'Teste',
    currency: CurrencyCode.brl,
    quantity: quantity,
    avgPrice: price,
    currentPrice: price,
    fxRate: 1,
    balanceBrl: quantity * price,
    investedBrl: quantity * price,
    dy12m: yield,
    createdAt: _now,
    updatedAt: _now,
  );
  final bloc = _Portfolio();
  when(() => bloc.state).thenReturn(
    PortfolioState(
      status: PortfolioLoadStatus.ready,
      snapshot: PortfolioSnapshot(
        fire: decodeFireReference(const {
          'goal': {'monthlyIncomeBrl': 5000, 'swrPct': 5, 'revision': 7},
          'income': {
            'receivedBrl': 9840.5,
            'announcedBrl': 712.3,
            'complete': true,
            'fromExclusive': '2025-12-28',
            'through': '2026-12-28',
            'origins': ['B3'],
            'fxReferences': <Object?>[],
            'estimatedTaxCount': 2,
          },
        }),
        assets: [
          asset('VALE3', 'Vale', AssetClass.acoesBr, 900, 62, 9.4),
          asset('HGLG11', 'CSHG Logística', AssetClass.fiis, 97, 158, 8.9),
          asset('ITUB4', 'Itaú Unibanco', AssetClass.acoesBr, 2400, 38, 7.1),
        ],
      ),
    ),
  );
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(() => bloc.close()).thenAnswer((_) async {});
  when(() => bloc.add(any())).thenReturn(null);
  return bloc;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  Future<void> shoot(
    WidgetTester tester,
    Widget page, {
    required Size size,
    required bool dark,
    required String name,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await SharedPreferences.getInstance();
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
            home: Scaffold(body: page),
          ),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(capture),
      matchesGoldenFile('$_folder/$name.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final (width, dark) in [
    (1440.0, true),
    (1440.0, false),
    (800.0, true),
    (800.0, false),
    (390.0, true),
    (390.0, false),
  ]) {
    final tone = '${width.toInt()}-${dark ? 'escuro' : 'claro'}';
    testWidgets('independência $tone', (tester) async {
      SharedPreferences.setMockInitialValues({});
      const service = FireProjectionService();
      _swap<FireProjectionService>(() => service);
      _swap(() => FireSimulatorCubit(service));
      await shoot(
        tester,
        const FireSimulatorPage(),
        size: Size(width, width < 700 ? 4000 : 2500),
        dark: dark,
        name: 'independencia-$tone',
      );
    });
  }
}
