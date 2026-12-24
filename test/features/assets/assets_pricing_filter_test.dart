import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

void main() {
  final now = DateTime.utc(2026, 12, 18);
  PortfolioAssetEntity asset({required String ticker, bool gap = false}) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'guest',
      ticker: ticker,
      name: ticker,
      assetClass: AssetClass.acoesBr,
      sector: 'Teste',
      currency: CurrencyCode.brl,
      quantity: 10,
      avgPrice: 10,
      currentPrice: 12,
      fxRate: 1,
      balanceBrl: 120,
      investedBrl: 100,
      pricing: gap
          ? const {'reason': 'missing_price', 'valueBrl': null, 'costBrl': 100}
          : null,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('Custo de referência não substitui a cotação de uma operação', () {
    final missing = asset(ticker: 'PETR4', gap: true);
    expect(missing.referenceBrl, 100);
    expect(missing.canSuggestQuote, isFalse);
    final quoted = asset(ticker: 'ITUB4');
    expect(quoted.referenceBrl, 120);
    expect(quoted.canSuggestQuote, isTrue);
  });

  for (final width in [360.0, 1200.0]) {
    testWidgets('Filtra e limpa posições sem avaliação · $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final privacy = PrivacyCubit(await SharedPreferences.getInstance());
      addTearDown(privacy.close);
      final bloc = _MockPortfolioBloc();
      when(() => bloc.state).thenReturn(
        PortfolioState(
          status: PortfolioLoadStatus.ready,
          isAuthenticated: true,
          snapshot: PortfolioSnapshot(
            assets: [
              asset(ticker: 'ITUB4'),
              asset(ticker: 'TAEE11', gap: true),
            ],
          ),
        ),
      );
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<PortfolioBloc>.value(value: bloc),
            BlocProvider<PrivacyCubit>.value(value: privacy),
          ],
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: const Scaffold(body: AssetsPage()),
          ),
        ),
      );
      await tester.tap(find.text('Lista (2)'));
      await tester.pumpAndSettle();

      Future<void> tap(String label) async {
        final button = find.text(label).first;
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await tap('Filtros');
      await tap('Dados de avaliação ausentes');
      await tap('Aplicar filtros');
      expect(find.text('Lista (1)'), findsOneWidget);
      expect(find.text('ITUB4'), findsNothing);
      expect(find.textContaining('Preço indisponível'), findsOneWidget);
      expect(find.textContaining('Custo R'), findsOneWidget);
      expect(find.textContaining('Var. 0,00%'), findsNothing);
      await tap('Dados de avaliação ausentes');
      expect(find.text('Lista (2)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
