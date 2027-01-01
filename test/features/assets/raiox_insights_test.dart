import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_insights.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/raiox_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

/// Nenhum ativo tem demonstrativo na fonte.
class _NoStatements extends Fake implements MarketIntelligenceRepository {
  @override
  Future<Result<Reading<CvmFinancialsEntity>>> getFinancials(
    String ticker, {
    StatementPeriod period = StatementPeriod.annual,
    MarketRead? read,
  }) async => const Success(ReadingMissing(ReadingGap.notAvailable));
}

/// Onde o Raio-X encaixa a tese e o último balanço.
void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<List<String>> show(
    WidgetTester tester,
    PortfolioAssetEntity asset, {
    bool marketOnly = false,
    bool statements = true,
  }) async {
    tester.view
      ..physicalSize = const Size(900, 6000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final privacy = PrivacyCubit(prefs), lens = LensCubit(prefs);
    addTearDown(privacy.close);
    addTearDown(lens.close);
    registerRaioX();
    final portfolio = _Portfolio();
    when(() => portfolio.state).thenReturn(
      PortfolioState(
        ownerId: 'uid',
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
        snapshot: raioxSnapshot(),
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    final asked = <String>[];
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<LensCubit>.value(value: lens),
          Provider<AssetAnalysisBuilder>.value(
            value: ({required asset}) => const SizedBox.shrink(),
          ),
          Provider<AssetInsightBuilders>.value(
            value: AssetInsightBuilders(
              thesis: (_, {required asset}) {
                asked.add('tese ${asset.ticker}');
                return const Text('bloco da tese');
              },
              earningsNote: (_, {required asset}) {
                asked.add('balanço ${asset.ticker}');
                return const Text('bloco do balanço');
              },
              purchasePreview: (
                _, {
                required ticker,
                required assetClass,
                required quantity,
                required priceBrl,
                required price,
                required currency,
              }) => null,
            ),
          ),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: statements
                ? SecurityRaioXPane(asset: asset, marketOnly: marketOnly)
                : SecurityRaioXPane(
                    asset: asset,
                    marketOnly: marketOnly,
                    statements: () => CvmFinancialsBloc(_NoStatements()),
                  ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return asked;
  }

  final thesis = find.text('bloco da tese');
  final note = find.text('bloco do balanço');

  testWidgets('ação da carteira: a tese e o balanço antes dos documentos', (
    tester,
  ) async {
    await show(tester, raioxAsset(raioxStock));
    expect(thesis, findsOneWidget);
    expect(note, findsOneWidget);
    final top = tester.getTopLeft(note).dy;
    expect(top, greaterThan(tester.getTopLeft(find.text('Resultados')).dy));
    expect(top, lessThan(tester.getTopLeft(find.text('Documentos')).dy));
  });

  testWidgets('fora da carteira: só o balanço', (tester) async {
    final asked = await show(tester, raioxAsset(raioxStock), marketOnly: true);
    expect(thesis, findsNothing);
    expect(note, findsOneWidget);
    expect(asked, everyElement(startsWith('balanço')));
  });

  testWidgets('fundo: só a tese', (tester) async {
    final asked = await show(tester, raioxAsset(raioxFund));
    expect(thesis, findsOneWidget);
    expect(note, findsNothing);
    expect(asked, everyElement(startsWith('tese')));
  });

  testWidgets('sem demonstrativo na fonte, o balanço sai', (tester) async {
    await show(tester, raioxAsset(raioxStock), statements: false);
    expect(thesis, findsOneWidget);
    expect(note, findsNothing);
  });

  testWidgets('sem a aba Fundamentos, a tese fica acima das abas', (
    tester,
  ) async {
    for (final kind in [
      AssetClass.cripto,
      AssetClass.tesouro,
      AssetClass.rendaFixa,
      AssetClass.previdenciaOutros,
    ]) {
      final asset = raioxAsset(raioxStock).copyWith(
        assetClass: kind,
        displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(kind),
      );
      await show(tester, asset);
      expect(find.text('Fundamentos'), findsNothing, reason: kind.label);
      expect(thesis, findsOneWidget, reason: kind.label);
      expect(note, findsNothing, reason: kind.label);
      expect(
        tester.getTopLeft(thesis).dy,
        lessThan(tester.getTopLeft(find.text('Movimentações')).dy),
        reason: kind.label,
      );
      await show(tester, asset, marketOnly: true);
      expect(thesis, findsNothing, reason: kind.label);
    }
  });

  testWidgets('com a aba Fundamentos, a tese fica só nela', (tester) async {
    await show(tester, raioxAsset(raioxStock));
    expect(
      tester.getTopLeft(thesis).dy,
      greaterThan(tester.getTopLeft(find.text('Movimentações')).dy),
    );
    await tester.tap(find.text('Movimentações'));
    await tester.pumpAndSettle();
    expect(thesis, findsNothing);
  });

  testWidgets('sem fundamentos, a tese continua', (tester) async {
    await show(
      tester,
      raioxAsset(raioxStock).copyWith(
        assetClass: AssetClass.bdrs,
        displayProfile: const AssetDisplayProfileEntity(
          profileKind: 'other',
          hasUnitPrice: true,
          hasQuantity: true,
          hasAvgPrice: true,
          hasDailyChange: true,
          hasGrossAndNetYield: false,
          hasScore: false,
          hasValuation: false,
          hasMultiples: false,
          hasDividends: false,
          hasAiAnalysis: false,
          hasLiveChart: false,
          tabs: [],
        ),
      ),
    );
    expect(thesis, findsOneWidget);
    expect(find.text('Sem fundamentos deste ativo'), findsOneWidget);
  });
}
