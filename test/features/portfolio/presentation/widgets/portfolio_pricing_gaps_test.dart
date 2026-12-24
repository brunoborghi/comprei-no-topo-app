import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_pricing_gaps.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

PortfolioAssetEntity _asset(String ticker, [String? reason]) =>
    PortfolioAssetEntity(
      id: ticker,
      ownerId: 'test',
      ticker: ticker,
      name: 'privado',
      assetClass: AssetClass.acoesBr,
      sector: '',
      currency: CurrencyCode.brl,
      quantity: 1,
      avgPrice: 92837,
      currentPrice: 92837,
      fxRate: 1,
      balanceBrl: 92837,
      investedBrl: 92837,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      pricing: {
        'costBrl': 92837,
        'valueBrl': reason == null ? 92837 : null,
        'reason': reason,
      },
    );

void main() {
  for (final width in [320.0, 768.0, 1440.0]) {
    testWidgets('Pendências, retorno à seleção e atualização em $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 740);
      addTearDown(tester.view.reset);
      final complete = _asset('OK');
      final first = _asset('AAA', 'missing_fx');
      final second = _asset('BBB', 'missing_rate');
      final bloc = _Portfolio();
      final updates = StreamController<PortfolioState>.broadcast();
      addTearDown(updates.close);
      final snapshot = PortfolioSnapshot(assets: [first, complete, second]);
      final state = PortfolioState(snapshot: snapshot);
      when(() => bloc.state).thenReturn(state);
      when(() => bloc.stream).thenAnswer((_) => updates.stream);
      PortfolioAssetEntity? opened;

      Future<void> render(List<PortfolioAssetEntity> assets) =>
          tester.pumpWidget(
            MaterialApp(
              theme: width < 768 ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: PortfolioPricingGaps(
                  assets: assets,
                  portfolio: bloc,
                  onOpenPosition: (context, asset) {
                    opened = asset;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const Scaffold(body: Text('Raio-X')),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
      await render([complete]);
      expect(find.text('Ver pendências'), findsNothing);
      await render([complete, first]);
      expect(find.text('Faltam dados para avaliar 1 posição.'), findsOneWidget);
      await render(snapshot.assets);
      expect(
        find.text('Faltam dados para avaliar 2 posições.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Ver pendências'));
      await tester.pumpAndSettle();
      expect(
        find.byType(BottomSheet),
        width < 768 ? findsOneWidget : findsNothing,
      );
      expect(find.text('OK'), findsNothing);
      expect(find.textContaining('Câmbio indisponível'), findsOneWidget);
      expect(find.textContaining('Série de taxas incompleta'), findsOneWidget);
      expect(find.textContaining('92837'), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp(r'privado|92837|92\.837')),
        findsNothing,
      );
      await tester.tap(find.text('BBB'));
      await tester.pumpAndSettle();
      expect(opened, same(second));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester.widget<CntPressable>(find.byKey(const ValueKey('BBB'))).selected,
        isTrue,
      );
      updates.add(state.copyWith(readFailed: true));
      await tester.pumpAndSettle();
      expect(find.textContaining('última carteira confirmada'), findsOneWidget);
      updates.add(
        PortfolioState(snapshot: PortfolioSnapshot(assets: [complete])),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nenhuma pendência de avaliação.'), findsOneWidget);
      expect(find.text('BBB'), findsNothing);
      await tester.tap(find.byTooltip('Fechar painel'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
