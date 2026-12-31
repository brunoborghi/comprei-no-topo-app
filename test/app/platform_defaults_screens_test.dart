import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/brazil_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/fire_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_remote_settings.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cume_widths.dart';

/// Os padrões financeiros e as listas da configuração.
void main() {
  Future<void> show(
    WidgetTester tester,
    Widget screen,
    RemoteSettings? settings,
  ) async {
    await showCume(
      tester,
      settings == null ? screen : WithSettings(settings, child: screen),
      (width: 1440, scale: 1, dark: false, masked: false),
      height: 4000,
    );
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  }

  Widget story(String name, String state) => Builder(
    builder: screenStories
        .singleWhere((story) => story.name == name)
        .states
        .singleWhere((item) => item.name == state)
        .builder,
  );

  double slider(WidgetTester tester, String label) => tester
      .widget<CntSliderField>(
        find.byWidgetPredicate((w) => w is CntSliderField && w.label == label),
      )
      .value;

  group('CDI e IPCA de referência', () {
    for (final settings in [
      null,
      const RemoteSettings(cdiFallbackPct: 10.4, ipcaFallbackPct: 3.9),
    ]) {
      final used = settings ?? RemoteSettings.defaults;
      testWidgets('o texto mostra o número da conta: ${used.cdiFallbackPct}', (
        tester,
      ) async {
        await show(
          tester,
          story('Produtos sem código', 'Com produtos'),
          settings,
        );
        final rate = const CustomCurveEngine().effectiveAnnualRateDecimal(
          YieldCurveConfig(
            curveType: YieldCurveType.pctCdi,
            rateValue: 100,
            cdiReferencePct: used.cdiFallbackPct,
            ipcaReferencePct: used.ipcaFallbackPct,
          ),
        );
        expect(
          find.text(
            'Simulação com referências fixas de CDI '
            '(${CntFormat.percent(rate * 100)}) e IPCA '
            '(${CntFormat.percent(used.ipcaFallbackPct)}).',
          ),
          findsOneWidget,
        );
      });
    }
  });

  group('Independência financeira', () {
    const other = RemoteSettings(
      fireMonthlyIncome: 12000,
      fireWithdrawalPct: 5,
      fireContribution: 1500,
      fireRealReturnPct: 4,
    );

    test(
      'a meta gravada não muda com outro padrão; sem ela, vale o padrão',
      () {
        const saved = FireReference(goal: FireGoal(9000, 3.5, 4));
        final initial = FireGoal.initial(other);
        expect(saved.goalOr(initial), saved.goal);
        expect(const FireReference().goalOr(initial), initial);
        expect(null.goalOr(initial), const FireGoal(12000, 5, null));
        expect(FireGoal.initial(RemoteSettings.defaults), FireGoal.defaults);
      },
    );

    testWidgets('com meta gravada, só aporte e retorno seguem o padrão', (
      tester,
    ) async {
      final page = story('Independência financeira', 'Pronto');
      await show(tester, page, null);
      final income = slider(tester, 'Renda mensal desejada');
      expect(slider(tester, 'Aporte mensal'), 3000);
      await show(tester, page, other);
      expect(slider(tester, 'Renda mensal desejada'), income);
      expect(slider(tester, 'Aporte mensal'), 1500);
      expect(
        tester
            .widgetList<CntSliderField>(find.byType(CntSliderField))
            .map((field) => field.value),
        contains(4),
      );
    });

    testWidgets('sem meta gravada, a tela começa na da configuração', (
      tester,
    ) async {
      await show(
        tester,
        story('Independência financeira', 'Sem ativos com proventos'),
        other,
      );
      expect(slider(tester, 'Renda mensal desejada'), 12000);
    });
  });

  group('Preço-teto', () {
    test('o multiplicador entra na conta e no resultado', () {
      final result = const SecurityValuationService().compute(
        currentPrice: 10,
        lpa: 2,
        vpa: 10,
        grahamFactor: 20,
      );
      expect(result.grahamPrice, 20);
      expect(result.grahamFactor, 20);
    });

    testWidgets('ausente: 6% e 22,5', (tester) async {
      await show(tester, const RaioXPreview(), null);
      expect(find.text('Raiz de 22,5 × LPA × VPA'), findsOneWidget);
      expect(find.text('6%'), findsOneWidget);
    });

    testWidgets('da configuração: a opção entra, e a escolha da pessoa vale', (
      tester,
    ) async {
      await show(
        tester,
        const RaioXPreview(),
        const RemoteSettings(desiredDyPct: 6.5, grahamFactor: 20),
      );
      expect(find.text('Raiz de 20 × LPA × VPA'), findsOneWidget);
      double? chosen() => tester
          .widget<CntChoiceChips<double>>(find.byType(CntChoiceChips<double>))
          .value;
      expect(chosen(), 6.5);
      await tester.ensureVisible(find.text('8%'));
      await tester.tap(find.text('8%'));
      await tester.pump(const Duration(seconds: 1));
      expect(chosen(), 8);
      expect(find.text('6,5%'), findsOneWidget);
    });
  });

  group('Destaques', () {
    test('seguem a lista e ignoram um símbolo desconhecido', () {
      final sections = BrazilReference.sectionsOf(['EWZ', 'NADA', '^BR20']);
      expect(sections.keys.first, 'Destaques');
      expect(sections['Destaques']!.map((item) => item.symbol), [
        'EWZ',
        '^BR20',
      ]);
    });

    test('sem nenhum conhecido, a seção some e as demais ficam', () {
      expect(
        BrazilReference.sectionsOf(['NADA']).keys,
        BrazilReference.groups.keys,
      );
    });

    test('o padrão é a lista de sempre', () {
      expect(
        BrazilReference.sections['Destaques']!.map((item) => item.symbol),
        RemoteSettings.defaults.highlights,
      );
    });
  });
}
