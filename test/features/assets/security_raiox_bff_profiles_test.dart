import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/load_security_profile.dart';

import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockAiAnalystBloc extends Mock implements AiAnalystBloc {}

class _MockMarketQuotesRepository extends Mock
    implements MarketQuotesRepository {}

class _MockCvmFinancialsBloc extends Mock implements CvmFinancialsBloc {}

void main() {
  late _MockPortfolioBloc portfolioBloc;
  late PrivacyCubit privacyCubit;

  setUpAll(() {
    if (!getIt.isRegistered<ComputeValuationUseCase>()) {
      getIt.registerLazySingleton<ComputeValuationUseCase>(
        () => ComputeValuationUseCase(const SecurityValuationService()),
      );
    }
    if (!getIt.isRegistered<AiAnalystBloc>()) {
      final mockAi = _MockAiAnalystBloc();
      when(() => mockAi.state).thenReturn(const AiAnalystState());
      when(() => mockAi.stream)
          .thenAnswer((_) => const Stream<AiAnalystState>.empty());
      when(() => mockAi.close()).thenAnswer((_) async {});
      getIt.registerLazySingleton<AiAnalystBloc>(() => mockAi);
    }
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    privacyCubit = PrivacyCubit(prefs);
    portfolioBloc = _MockPortfolioBloc();
    when(() => portfolioBloc.state).thenReturn(
      const PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(),
      ),
    );
    when(() => portfolioBloc.stream)
        .thenAnswer((_) => const Stream<PortfolioState>.empty());
  });

  Widget wrap(Widget child, {bool dark = false}) {
    return MultiBlocProvider(
      providers: [
        AppPortfolioScope.value(value: portfolioBloc),
        BlocProvider<PrivacyCubit>.value(value: privacyCubit),
      ],
      child: MaterialApp(
        theme: dark ? CntTheme.dark() : CntTheme.light(),
        home: Scaffold(body: child),
      ),
    );
  }

  group('PortfolioAssetModel BFF contract serialization', () {
    test('roundtrips displayProfile, native USD, dailyChangePct, and gross/net IR fields', () {
      final raw = <String, dynamic>{
        'id': 'RDB-NU-FII',
        'ownerId': 'uid-1',
        'ticker': 'RDB-NU-FII',
        'name': 'RDB Nubank FII',
        'assetClass': 'Renda Fixa',
        'sector': 'Outros',
        'currency': 'BRL',
        'quantity': 10000.0,
        'avgPrice': 1.0,
        'currentPrice': 1.08,
        'fxRate': 1.0,
        'balanceBrl': 10800.0,
        'investedBrl': 10000.0,
        'grossProfitBrl': 800.0,
        'grossProfitPct': 8.0,
        'estimatedIrRatePct': 17.5,
        'estimatedIrBrl': 140.0,
        'netBalanceBrl': 10660.0,
        'netProfitBrl': 660.0,
        'netProfitPct': 6.6,
        'displayProfile': AssetDisplayProfileEntity.fallbackForAssetClass(
          AssetClass.rendaFixa,
        ).toJson(),
      };

      final entity = PortfolioAssetModel.fromJson(raw).toEntity();
      expect(entity.effectiveDisplayProfile.profileKind, 'fixed_income');
      expect(entity.effectiveDisplayProfile.hasQuantity, isFalse);
      expect(entity.effectiveDisplayProfile.hasAvgPrice, isFalse);
      expect(entity.effectiveDisplayProfile.hasGrossAndNetYield, isTrue);
      expect(entity.grossProfitBrl, 800.0);
      expect(entity.netBalanceBrl, 10660.0);
      expect(entity.estimatedIrRatePct, 17.5);
    });
  });

  group('SecurityRaioXPane declarative BFF profiles', () {
    final now = DateTime.utc(2026, 12, 21);

    testWidgets(
      'Renda Fixa hides Qtd, PM, Valuation, DRE, Score and shows gross + net yield',
      (tester) async {
        final rdb = PortfolioAssetEntity(
          id: 'RDB-NU-FII',
          ownerId: 'uid-1',
          ticker: 'RDB-NU-FII',
          name: 'RDB Nubank FII',
          assetClass: AssetClass.rendaFixa,
          sector: 'Outros',
          currency: CurrencyCode.brl,
          quantity: 91492.33,
          avgPrice: 1.0,
          currentPrice: 1.01,
          fxRate: 1.0,
          balanceBrl: 92598.94,
          investedBrl: 91492.33,
          weightPct: 11.2,
          yieldCurve: const YieldCurveConfig(
            curveType: YieldCurveType.pctCdi,
            rateValue: 100,
            cdiReferencePct: 11.25,
            ipcaReferencePct: 4.5,
          ),
          grossProfitBrl: 1106.61,
          grossProfitPct: 1.21,
          variationPct: 1.21,
          profitabilityPct: 68.42,
          profitabilityMethod: 'twr_daily',
          estimatedIrRatePct: 15.0,
          estimatedIrBrl: 165.99,
          netBalanceBrl: 92432.95,
          netProfitBrl: 940.62,
          netProfitPct: 1.03,
          displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(
            AssetClass.rendaFixa,
          ),
          createdAt: now,
          updatedAt: now,
        );

        await tester.pumpWidget(wrap(SecurityRaioXPane(asset: rdb)));
        await tester.pumpAndSettle();

        expect(find.text('Saldo bruto'), findsOneWidget);
        expect(find.text('Valor investido'), findsOneWidget);
        expect(find.text('Rentabilidade'), findsOneWidget);
        expect(
          find.byKey(const Key('raiox_twr_profitability')),
          findsOneWidget,
        );
        expect(find.textContaining('+68,42%'), findsOneWidget);
        expect(find.text('Rendimento líquido'), findsOneWidget);
        expect(find.text('Movimentações'), findsOneWidget);
        expect(find.text('Análise'), findsNothing);
        expect(find.text('Resultados'), findsNothing);
        expect(find.textContaining('Score '), findsNothing);
        expect(find.textContaining('Qtd.'), findsNothing);
        expect(find.text('Preço médio'), findsNothing);
      },
    );

    testWidgets('rentabilidade declara estimativa e motivo da ausência', (
      tester,
    ) async {
      PortfolioAssetEntity asset(
        AssetClass assetClass, {
        double? pct,
        String? quality,
        String? blocker,
      }) => PortfolioAssetEntity(
        id: 'ABC3',
        ownerId: 'uid-1',
        ticker: 'ABC3',
        name: 'ABC',
        assetClass: assetClass,
        sector: 'Outros',
        currency: CurrencyCode.brl,
        quantity: 10,
        avgPrice: 10,
        currentPrice: 12,
        fxRate: 1,
        balanceBrl: 120,
        investedBrl: 100,
        weightPct: 10,
        variationPct: 20,
        profitabilityPct: pct,
        profitabilityMethod: 'management_instrument',
        profitabilityQuality: quality,
        profitabilityBlocker: blocker,
        displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(
          assetClass,
        ),
        createdAt: now,
        updatedAt: now,
      );
      Future<String> shown(PortfolioAssetEntity asset) async {
        await tester.pumpWidget(wrap(SecurityRaioXPane(asset: asset)));
        await tester.pumpAndSettle();
        final widget = tester.widget(
          find.byKey(const Key('raiox_twr_profitability')),
        );
        final text = widget is Text
            ? widget
            : tester.widget<Text>(
                find.descendant(
                  of: find.byWidget(widget),
                  matching: find.byType(Text),
                ),
              );
        return text.textSpan!.toPlainText();
      }

      final invalid = returnReasonLabel('invalid_rate');
      for (final (assetClass, suffix, missing) in [
        (AssetClass.cripto, ' de rentabilidade', 'Rentabilidade indisponível'),
        (AssetClass.rendaFixa, '', 'Indisponível'),
      ]) {
        expect(
          await shown(asset(assetClass, pct: 12.34, quality: 'estimated')),
          '+12,34%$suffix · Estimada',
        );
        for (final quality in ['verified', null]) {
          expect(
            await shown(asset(assetClass, pct: 12.34, quality: quality)),
            '+12,34%$suffix',
          );
        }
        expect(
          await shown(
            asset(assetClass, quality: 'unavailable', blocker: 'invalid_rate'),
          ),
          '$missing · $invalid',
        );
        expect(await shown(asset(assetClass)), missing);
      }
    });

    testWidgets(
      'Tesouro Direto shows PU médio and PU atual and hides equity valuation tabs',
      (tester) async {
        final ipca45 = PortfolioAssetEntity(
          id: 'TESOURO-IPCA45',
          ownerId: 'uid-1',
          ticker: 'TESOURO-IPCA45',
          name: 'Tesouro IPCA+ 2045',
          assetClass: AssetClass.tesouro,
          sector: 'Outros',
          currency: CurrencyCode.brl,
          quantity: 11.87,
          avgPrice: 1263.16,
          currentPrice: 1342.85,
          fxRate: 1.0,
          balanceBrl: 15939.63,
          investedBrl: 14993.71,
          weightPct: 1.8,
          grossProfitBrl: 945.92,
          grossProfitPct: 6.31,
          estimatedIrRatePct: 15.0,
          netBalanceBrl: 15797.74,
          netProfitBrl: 804.03,
          displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(
            AssetClass.tesouro,
          ),
          createdAt: now,
          updatedAt: now,
        );

        await tester.pumpWidget(wrap(SecurityRaioXPane(asset: ipca45)));
        await tester.pumpAndSettle();

        expect(find.text('PU médio'), findsOneWidget);
        expect(find.text('PU atual'), findsOneWidget);
        expect(find.text('Movimentações'), findsOneWidget);
        expect(find.text('Análise'), findsNothing);
        expect(find.textContaining('Score '), findsNothing);
      },
    );

    for (final width in [390.0, 1366.0]) {
      for (final dark in [false, true]) {
        testWidgets(
          'Raio-X protege posição e histórico, preserva cotação $width dark=$dark',
          (tester) async {
            await tester.binding.setSurfaceSize(Size(width, 844));
            addTearDown(() => tester.binding.setSurfaceSize(null));
            final btc = PortfolioAssetEntity(
              id: 'BTC',
              ownerId: 'uid-1',
              ticker: 'BTC',
              name: 'Bitcoin',
              assetClass: AssetClass.cripto,
              sector: 'Cripto',
              currency: CurrencyCode.brl,
              quantity: 0.05,
              avgPrice: 400000,
              currentPrice: 520000,
              fxRate: 1.0,
              balanceBrl: 26000,
              investedBrl: 20000,
              dailyChangePct: 2.15,
              displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(
                AssetClass.cripto,
              ),
              createdAt: now,
              updatedAt: now,
            );

            await tester.pumpWidget(
              wrap(SecurityRaioXPane(asset: btc), dark: dark),
            );
            await tester.pumpAndSettle();
            final average = find.textContaining(
              RegExp('400'),
              findRichText: true,
            );
            expect(average, findsWidgets);
            await privacyCubit.toggle();
            await tester.pumpAndSettle();
            expect(average, findsNothing);
            expect(find.textContaining('Var.'), findsNothing);
            expect(find.textContaining('Histórico oculto'), findsNothing);
            expect(find.text('Movimentações em BTC (0)'), findsOneWidget);
            expect(
              find.byKey(const Key('raiox_header_daily_change')),
              findsOneWidget,
            );
            await privacyCubit.toggle();
            await tester.pumpAndSettle();
            expect(average, findsWidgets);
          },
        );
      }
    }

    testWidgets('a lente aparece só onde há negócio a analisar', (
      tester,
    ) async {
      final lens = LensCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
      addTearDown(lens.close);
      final cvm = _MockCvmFinancialsBloc();
      when(() => cvm.state).thenReturn(const CvmFinancialsState());
      when(() => cvm.stream)
          .thenAnswer((_) => const Stream<CvmFinancialsState>.empty());
      when(() => cvm.close()).thenAnswer((_) async {});
      getIt.registerFactory<CvmFinancialsBloc>(() => cvm);
      addTearDown(() => getIt.unregister<CvmFinancialsBloc>());
      for (final (kind, width, shown) in [
        (AssetClass.acoesBr, 900.0, true),
        (AssetClass.acoesBr, 360.0, true),
        (AssetClass.fiis, 900.0, true),
        (AssetClass.rendaFixa, 900.0, false),
        (AssetClass.tesouro, 900.0, false),
        (AssetClass.cripto, 900.0, false),
      ]) {
        await tester.binding.setSurfaceSize(Size(width, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final asset = PortfolioAssetEntity(
          id: kind.name,
          ownerId: 'uid-1',
          ticker: 'ATIVO',
          name: 'Ativo',
          assetClass: kind,
          sector: 'Outros',
          currency: CurrencyCode.brl,
          quantity: 1,
          avgPrice: 10,
          currentPrice: 12,
          fxRate: 1,
          balanceBrl: 12,
          investedBrl: 10,
          displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(kind),
          createdAt: now,
          updatedAt: now,
        );
        await tester.pumpWidget(
          BlocProvider<LensCubit>.value(
            value: lens,
            child: wrap(SecurityRaioXPane(key: UniqueKey(), asset: asset)),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(CntLensSwitch),
          shown ? findsOneWidget : findsNothing,
          reason: '$kind $width',
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Cripto and ETF use lean profiles without Score or Valuation', (
      tester,
    ) async {
      final btc = PortfolioAssetEntity(
        id: 'BTC',
        ownerId: 'uid-1',
        ticker: 'BTC',
        name: 'Bitcoin',
        assetClass: AssetClass.cripto,
        sector: 'Cripto',
        currency: CurrencyCode.brl,
        quantity: 0.05,
        avgPrice: 400000,
        currentPrice: 520000,
        fxRate: 1.0,
        balanceBrl: 26000,
        investedBrl: 20000,
        dailyChangePct: 2.15,
        displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(
          AssetClass.cripto,
        ),
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(wrap(SecurityRaioXPane(asset: btc)));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('raiox_header_daily_change')),
        findsOneWidget,
      );
      expect(find.text('Movimentações'), findsOneWidget);
      expect(find.text('Análise'), findsNothing);
      expect(find.textContaining('Score '), findsNothing);
    });

    testWidgets(
      'Stocks EUA formats PM and Atual in USD and puts daily change in header',
      (tester) async {
        final irs = PortfolioAssetEntity(
          id: 'IRS',
          ownerId: 'uid-1',
          ticker: 'IRS',
          name: 'IRSA Inversiones',
          assetClass: AssetClass.stocksEua,
          sector: 'Outros',
          currency: CurrencyCode.usd,
          quantity: 184.39,
          avgPrice: 8.31,
          currentPrice: 11.76,
          fxRate: 5.65,
          balanceBrl: 12251.61,
          investedBrl: 8660.93,
          balanceNative: 2168.43,
          investedNative: 1532.91,
          dailyChangePct: -2.60,
          displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(
            AssetClass.stocksEua,
          ),
          createdAt: now,
          updatedAt: now,
        );

        await tester.pumpWidget(wrap(SecurityRaioXPane(asset: irs)));
        await tester.pumpAndSettle();

        // Daily change is in the header
        expect(
          find.byKey(const Key('raiox_header_daily_change')),
          findsOneWidget,
        );
        expect(find.textContaining('−2,60%'), findsOneWidget);
        // Native USD formatting in PM/Atual (never R$ 8,31 or R$ 11,76)
        expect(find.textContaining('US\$'), findsWidgets);
        expect(find.textContaining('R\$ 8,31'), findsNothing);
        expect(find.textContaining('R\$ 11,76'), findsNothing);
      },
    );

    testWidgets('configurar curva pergunta antes de descartar o que mudou', (
      tester,
    ) async {
      final rdb = PortfolioAssetEntity(
        id: 'RDB',
        ownerId: 'uid-1',
        ticker: 'RDB',
        name: 'RDB',
        assetClass: AssetClass.rendaFixa,
        sector: 'Outros',
        currency: CurrencyCode.brl,
        quantity: 1,
        avgPrice: 1000,
        currentPrice: 1000,
        fxRate: 1,
        balanceBrl: 1000,
        investedBrl: 1000,
        yieldCurve: const YieldCurveConfig(
          curveType: YieldCurveType.pctCdi,
          rateValue: 100,
          cdiReferencePct: 11.25,
          ipcaReferencePct: 4.5,
        ),
        createdAt: now,
        updatedAt: now,
      );
      await tester.pumpWidget(wrap(SecurityRaioXPane(asset: rdb)));
      await tester.pumpAndSettle();
      Future<void> open() async {
        await tester.tap(find.byKey(const Key('configure_valuation_button')));
        await tester.pumpAndSettle();
      }

      await open();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Taxa da curva'), findsNothing);

      await open();
      await tester.tap(find.text('Prefixado'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Descartar alterações?'), findsOneWidget);
      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();
      expect(find.text('Taxa da curva'), findsNothing);
    });

    testWidgets('BBAS3 sem perfil não inventa DY, P/L, Graham ou Bazin', (
      tester,
    ) async {
      final market = _MockMarketQuotesRepository();
      final pending = Completer<Result<DynamicAssetProfileEntity>>();
      when(() => market.fetchAssetProfile('BBAS3'))
          .thenAnswer((_) => pending.future);
      getIt.registerSingleton<LoadSecurityProfile>(LoadSecurityProfile(market));
      addTearDown(() => getIt.unregister<LoadSecurityProfile>());

      final cvm = _MockCvmFinancialsBloc();
      when(
        () => cvm.state,
      ).thenReturn(const CvmFinancialsState(notFound: true, ticker: 'BBAS3'));
      when(() => cvm.stream)
          .thenAnswer((_) => const Stream<CvmFinancialsState>.empty());
      when(() => cvm.close()).thenAnswer((_) async {});
      if (getIt.isRegistered<CvmFinancialsBloc>()) {
        await getIt.unregister<CvmFinancialsBloc>();
      }
      getIt.registerFactory<CvmFinancialsBloc>(() => cvm);

      addTearDown(() {
        if (getIt.isRegistered<CvmFinancialsBloc>()) {
          getIt.unregister<CvmFinancialsBloc>();
        }
      });

      final bbas = PortfolioAssetEntity(
        id: 'BBAS3',
        ownerId: 'uid-1',
        ticker: 'BBAS3',
        name: 'Banco do Brasil',
        assetClass: AssetClass.acoesBr,
        sector: 'Financeiro',
        currency: CurrencyCode.brl,
        quantity: 100,
        avgPrice: 14,
        currentPrice: 15.02,
        fxRate: 1,
        balanceBrl: 1502,
        investedBrl: 1400,
        displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(
          AssetClass.acoesBr,
        ),
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(wrap(SecurityRaioXPane(asset: bbas)));
      await tester.pump(const Duration(seconds: 6));
      for (final title in ['Bazin', 'Graham']) {
        expect(
          find.descendant(
            of: find
                .ancestor(
                  of: find.textContaining('($title)'),
                  matching: find.byType(CntCardSurface),
                )
                .first,
            matching: find.byType(CntBone),
          ),
          findsOneWidget,
        );
      }
      expect(find.text('Preço-teto (Bazin)'), findsOneWidget);
      expect(find.text('Valor justo (Graham)'), findsOneWidget);
      expect(find.textContaining('Análise indisponível'), findsNothing);
      pending.complete(const Err(NetworkFailure(message: 'perfil ausente')));
      await tester.pumpAndSettle();
      expect(find.byType(CntBone), findsNothing);
      await tester.ensureVisible(find.text('Tentar de novo'));
      await tester.tap(find.text('Tentar de novo'));
      await tester.pumpAndSettle();
      verify(() => market.fetchAssetProfile('BBAS3')).called(2);
      await tester.pumpAndSettle();

      expect(find.textContaining('5,5'), findsNothing);
      expect(find.textContaining('5.5'), findsNothing);
      expect(find.textContaining('9,2'), findsNothing);
      expect(find.textContaining('1,38'), findsNothing);
      expect(find.textContaining('1.38'), findsNothing);
      // Os blocos ficam no lugar, e cada um diz que falhou. O que falta na
      // fonte só se sabe quando ela responde.
      for (final subject in ['os indicadores', 'o preço-teto']) {
        expect(find.text('Não foi possível carregar $subject'), findsOneWidget);
      }
      expect(find.textContaining('Análise indisponível'), findsNothing);
      expect(find.textContaining('8,5x'), findsNothing);
      expect(
        find.textContaining('Sem histórico de resultados'),
        findsOneWidget,
      );
      expect(
        find.textContaining('lucro por ação, patrimônio por ação'),
        findsNothing,
      );
      expect(find.textContaining(RegExp('LPA|VPA|DPA')), findsNothing);
    });
  });
}
