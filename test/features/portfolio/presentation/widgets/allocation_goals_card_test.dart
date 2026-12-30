import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/allocation_goals_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../support/cnt_app.dart';

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

const _summary = PortfolioSummaryEntity(
  totalBalanceBrl: 1000,
  totalInvestedBrl: 900,
  totalProfitBrl: 100,
  totalProfitPct: 11,
  weightedDy12mPct: 0,
  projectedAnnualDividendsBrl: 0,
  top3ConcentrationPct: 100,
  topGainers: [],
  topLosers: [],
  topPositions: [],
  allocations: [
    ClassAllocationEntry(
      assetClass: AssetClass.acoesBr,
      balanceBrl: 600,
      actualPct: 60,
      targetPct: 50,
      deviationPp: 10,
    ),
    ClassAllocationEntry(
      assetClass: AssetClass.fiis,
      balanceBrl: 400,
      actualPct: 40,
      targetPct: 50,
      deviationPp: -10,
    ),
  ],
);

void main() {
  late PrivacyCubit privacy;
  late _Portfolio bloc;
  setUpAll(() => registerFallbackValue(const PortfolioClassTargetsSaved({})));
  setUp(() async {
    privacy = await testPrivacy();
    bloc = _Portfolio();
    when(() => bloc.state)
        .thenReturn(const PortfolioState(status: PortfolioLoadStatus.ready));
  });
  tearDown(() => privacy.close());

  Future<void> show(
    WidgetTester tester,
    double width, {
    ValueNotifier<Widget?>? footer,
  }) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      cntApp(
        BlocProvider<PortfolioBloc>.value(
          value: bloc,
          child: Column(
            children: [
              AllocationGoalsCard(
                summary: _summary,
                serverTargets: const {
                  AssetClass.acoesBr: 50,
                  AssetClass.fiis: 50,
                },
                footer: footer,
              ),
              if (footer != null)
                ValueListenableBuilder(
                  valueListenable: footer,
                  builder: (_, value, _) => KeyedSubtree(
                    key: const Key('rodapé'),
                    child: value ?? const SizedBox.shrink(),
                  ),
                ),
            ],
          ),
        ),
        privacy: privacy,
        width: width,
        screen: Size(width, 2400),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder goal(AssetClass cls) => find.descendant(
    of: find.byKey(ValueKey(cls)),
    matching: find.byType(EditableText),
  );

  for (final width in [390.0, 1200.0]) {
    testWidgets('Edita, normaliza e salva as metas · $width', (tester) async {
      await show(tester, width);
      expect(
        find.byType(CntSliderField),
        findsNWidgets(AssetClass.values.length),
      );
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Salvar metas'), findsNothing);

      await tester.enterText(goal(AssetClass.acoesBr), '46');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Faltam 4 p.p.'), findsOneWidget);
      await tester.tap(find.text('Salvar metas'));
      verifyNever(() => bloc.add(any(that: isA<PortfolioClassTargetsSaved>())));

      await tester.tap(find.text('Normalizar para 100%'));
      await tester.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      await tester.tap(find.text('Cancelar edição'));
      await tester.pumpAndSettle();
      expect(find.text('Salvar metas'), findsNothing);

      // O número que ainda está no campo entra na meta ao salvar.
      await tester.enterText(goal(AssetClass.acoesBr), '40');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.enterText(goal(AssetClass.fiis), '60');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.enterText(goal(AssetClass.fiis), '60,03');
      await tester.tap(find.text('Salvar metas'));
      await tester.pumpAndSettle();
      final saved =
          verify(
                () => bloc.add(
                  captureAny(that: isA<PortfolioClassTargetsSaved>()),
                ),
              ).captured.single
              as PortfolioClassTargetsSaved;
      expect(saved.targets[AssetClass.acoesBr], 40);
      expect(saved.targets[AssetClass.fiis], 60.03);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Em edição, a soma e as ações vão para o rodapé · $width', (
      tester,
    ) async {
      final slot = ValueNotifier<Widget?>(null);
      addTearDown(slot.dispose);
      await show(tester, width, footer: slot);
      Finder pinned(String text) => find.descendant(
        of: find.byKey(const Key('rodapé')),
        matching: find.text(text),
      );
      expect(find.text('Soma das metas'), findsOneWidget);
      expect(pinned('Soma das metas'), findsNothing);

      await tester.enterText(goal(AssetClass.acoesBr), '46');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Soma das metas'), findsOneWidget);
      expect(pinned('Faltam 4 p.p.'), findsOneWidget);
      await tester.tap(pinned('Normalizar para 100%'));
      await tester.pumpAndSettle();
      expect(pinned('100%'), findsOneWidget);
      await tester.tap(pinned('Salvar metas'));
      verify(() => bloc.add(any(that: isA<PortfolioClassTargetsSaved>())))
          .called(1);
      await tester.tap(pinned('Cancelar edição'));
      await tester.pumpAndSettle();
      expect(slot.value, isNull);
      expect(find.text('Soma das metas'), findsOneWidget);
    });

    testWidgets('Com valores ocultos, só o dinheiro some · $width', (
      tester,
    ) async {
      await privacy.setMasked(true);
      await show(tester, width);
      expect(
        find.textContaining(RegExp(r'R\$ ?[0-9]'), findRichText: true),
        findsNothing,
      );
      expect(find.textContaining('60,0%'), findsWidgets);
      expect(find.textContaining('+10,0', findRichText: true), findsWidgets);
      expect(find.text('Aporte planejado'), findsOneWidget);
    });
  }
}
