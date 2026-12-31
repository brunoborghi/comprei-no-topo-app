import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';
import '../../support/tap_tab.dart';

Future<void> _show(
  WidgetTester tester,
  CatalogExposure exposure, {
  double width = 1440,
  double scale = 1,
  bool dark = true,
  bool masked = false,
}) async {
  await showCume(tester, CatalogRiskPage(exposure: exposure), (
    width: width,
    scale: scale,
    dark: dark,
    masked: masked,
  ), height: 5000);
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

final _card = find.byKey(const ValueKey('exposicao-real'));
Finder _in(Finder matching) => find.descendant(of: _card, matching: matching);
Finder _text(String text) => _in(find.text(text));
Finder _containing(String text) =>
    _in(find.textContaining(text, findRichText: true));

void main() {
  tearDown(() async {
    if (getIt.isRegistered<LoadPortfolioExposure>()) {
      await getIt.unregister<LoadPortfolioExposure>();
    }
  });

  testCume(
    'Exposição com fundos',
    build: (_) => const CatalogRiskPage(exposure: CatalogExposure.funds),
    height: 5000,
  );
  testCume(
    'Exposição sem fundos',
    build: (_) => const CatalogRiskPage(exposure: CatalogExposure.direct),
    height: 5000,
  );
  for (final width in [375.0, 1024.0, 1440.0, 1920.0]) {
    for (final dark in [true, false]) {
      for (final exposure in CatalogExposure.values) {
        testWidgets('${exposure.name} · $width · escuro=$dark', (tester) async {
          await _show(tester, exposure, width: width, dark: dark);
          expect(tester.takeException(), isNull);
          expect(
            _card,
            exposure == CatalogExposure.none ? findsNothing : findsOneWidget,
          );
        });
      }
    }
  }

  for (final width in [1440.0, 1920.0]) {
    testWidgets('$width: a exposição toma a linha, sem vazio ao lado', (
      tester,
    ) async {
      await _show(tester, CatalogExposure.funds, width: width);
      Rect at(String key) => tester.getRect(find.byKey(ValueKey(key)));
      final real = at('exposicao-real');
      expect(at('exposicoes').top, at('desvio').top);
      expect(real.top, greaterThan(at('desvio').bottom));
      expect(real.left, at('exposicoes').left);
      expect(real.right, at('desvio').right);
      expect(at('correlacao').top, greaterThan(real.bottom));
      expect(at('amostras').top, at('correlacao').top);
    });
  }

  testWidgets('direta e por fundo, com a cobertura e o rodapé', (tester) async {
    final handle = tester.ensureSemantics();
    await _show(tester, CatalogExposure.funds);
    expect(_text('Exposição'), findsOneWidget);
    expect(_text('Cobre 82% da carteira'), findsOneWidget);
    expect(_text('11,0%'), findsOneWidget);
    expect(_text('Direto'), findsOneWidget);
    expect(_text('Por fundos'), findsOneWidget);
    expect(_containing('Décima primeira'), findsNothing);
    expect(_text('Sem composição: CNTZ11.'), findsOneWidget);
    expect(
      _text('Referência: nov/2026 (CNTE11, CNTX11) · out/2026 (CNTF11).'),
      findsOneWidget,
    );
    expect(_text('Há posição sem preço, fora da conta.'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        RegExp('Mineração Serra Clara.*10,0% direto e 1,0% por fundos'),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('tocar na empresa abre os fundos de origem', (tester) async {
    await _show(tester, CatalogExposure.funds);
    await tester.tap(_containing('Banco Horizonte'));
    await tester.pumpAndSettle();
    expect(find.text('Fundos de origem'), findsOneWidget);
    expect(find.text('8,1% da carteira'), findsOneWidget);
    expect(find.text('CNTF11'), findsOneWidget);
    expect(find.text('Referência: out/2026'), findsOneWidget);
  });

  testWidgets('a empresa só direta não abre nada', (tester) async {
    await _show(tester, CatalogExposure.funds);
    await tester.tap(_containing('Energia do Planalto'));
    await tester.pumpAndSettle();
    expect(find.text('Fundos de origem'), findsNothing);
  });

  testWidgets('os setores além dos cinco ficam no painel', (tester) async {
    await _show(tester, CatalogExposure.funds);
    expect(_text('Caixa'), findsNothing);
    await tester.tap(_text('Ver todos (7)'));
    await tester.pumpAndSettle();
    expect(find.text('Caixa'), findsOneWidget);
    expect(find.text('−1,2%'), findsOneWidget);
    expect(find.textContaining('O valor negativo é'), findsOneWidget);
  });

  testWidgets('sem fundos: só as diretas, sem cobertura nem legenda', (
    tester,
  ) async {
    await _show(tester, CatalogExposure.direct);
    expect(_text('Só posições diretas'), findsOneWidget);
    expect(_containing('Cobre'), findsNothing);
    expect(_containing('obertura'), findsNothing);
    expect(_text('Por fundos'), findsNothing);
    expect(_containing('Referência'), findsNothing);
    await tester.tap(_in(find.byTooltip('Entenda Exposição')));
    await tester.pumpAndSettle();
    expect(find.text('Cobertura'), findsNothing);
  });

  testWidgets('fundos sem composição: vazio com os nomes', (tester) async {
    await _show(tester, CatalogExposure.closed);
    expect(_text('Cobre 0% da carteira'), findsOneWidget);
    expect(_text('Nenhuma posição com composição conhecida'), findsOneWidget);
    expect(_text('Sem composição: CNTZ11, CNTY11.'), findsOneWidget);
  });

  testWidgets('valores ocultos: percentuais à vista e nenhum dinheiro', (
    tester,
  ) async {
    for (final masked in [false, true]) {
      await _show(tester, CatalogExposure.funds, masked: masked);
      expect(_text('11,0%'), findsOneWidget);
      expect(_text('Cobre 82% da carteira'), findsOneWidget);
      expect(_containing('•'), findsNothing);
      expect(_containing(r'R$'), findsNothing);
      final semantics = [
        for (final node in _in(find.byType(Semantics)).evaluate())
          (node.widget as Semantics).properties.label ?? '',
      ];
      expect(semantics.where((label) => label.contains(r'R$')), isEmpty);
      expect(semantics.where((label) => label.contains('reais')), isEmpty);
    }
  });

  testWidgets('sem dado, carregando e falha', (tester) async {
    await _show(tester, CatalogExposure.missing);
    expect(_text('Dado ausente na fonte'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _show(tester, CatalogExposure.loading);
    expect(_in(find.byType(CntAreaSkeleton)), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _show(tester, CatalogExposure.failure);
    expect(_text('Não foi possível carregar a exposição'), findsOneWidget);
    await tester.tap(_text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('voltar à aba e mudar a largura não carregam de novo', (
    tester,
  ) async {
    await _show(tester, CatalogExposure.funds);
    await tapTab(tester, find.text('Simulações'));
    await tester.pump(const Duration(seconds: 1));
    expect(_card, findsNothing);
    await tapTab(tester, find.text('Risco'));
    await tester.pump();
    expect(_text('Cobre 82% da carteira'), findsOneWidget);
    tester.view.physicalSize = const Size(2560, 5000);
    await tester.pump();
    expect(_text('Cobre 82% da carteira'), findsOneWidget);
    expect(_in(find.byType(CntSectionCard)), findsOneWidget);
  });
}
