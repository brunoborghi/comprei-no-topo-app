import 'rapid_search_checks.dart';

import '../../widgetbook/main.dart' show CatalogApp;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_screener.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/explore_pilot.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/lead_finder.dart';
import '../support/pump_loading.dart';

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });
  Future<void> show(
    WidgetTester tester,
    double width,
    bool dark,
    PilotMode mode, {
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, width < 700 ? 844 : 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: dark ? CntTheme.dark() : CntTheme.light(),
        home: CatalogScope(
          textScale: scale,
          child: ExplorePilot(key: ValueKey(mode), mode: mode),
        ),
      ),
    );
    if (mode == PilotMode.refresh) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    } else {
      await pumpLoading(tester);
    }
    expect(tester.takeException(), isNull);
  }

  testWidgets('Widgetbook abre Indicadores com localizações do produto', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1800, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const CatalogApp());
    await tester.pumpAndSettle();
    for (final folder in ['Padrões', 'Tabela que vira lista']) {
      await tester.tap(find.text(folder).first);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Tabela e cartões').first);
    await tester.pumpAndSettle();
    expect(find.text('ALFA3'), findsOneWidget);
  });
  for (final dark in [false, true]) {
    for (final width in [390.0, 1200.0]) {
      testWidgets('Piloto $width dark=$dark · valores, ordem e comparação', (
        tester,
      ) async {
        await show(tester, width, dark, PilotMode.loaded);
        // DELT3 não tem indicador.
        expect(find.text('—'), findsNWidgets(5));
        expect(find.text('0,00%'), findsOneWidget);
        expect(find.text('−3,8%'), findsOneWidget);
        // Na tabela, o menu alcança as colunas que não couberam.
        expect(find.text('Ordenar por'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('ALFA3')).dy,
          lessThan(tester.getTopLeft(find.text('BRAV4')).dy),
        );
        await tester.tap(find.text('Comparar').first);
        await tester.pumpAndSettle();
        expect(find.text('Remover'), findsOneWidget);
        await tester.tap(
          width < 700
              ? find.byTooltip('Decrescente · inverter')
              : find.text('DY'),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.text('BRAV4')).dy,
          lessThan(tester.getTopLeft(find.text('DELT3')).dy),
        );
        expect(
          tester.getTopLeft(find.text('BRAV4')).dy,
          lessThan(tester.getTopLeft(find.text('ALFA3')).dy),
        );
        await tester.enterText(find.byType(TextField), 'XYZ');
        await tester.pump(const Duration(milliseconds: 310));
        await tester.pumpAndSettle();
        expect(
          find.text('Nenhum ativo atende a esses critérios'),
          findsOneWidget,
        );
        await tester.tap(find.text('Limpar filtros').last);
        await tester.pumpAndSettle();
        expect(find.text('ALFA3'), findsOneWidget);
      });

      testWidgets('Filtros e cabeçalhos $width dark=$dark', (tester) async {
        await show(tester, width, dark, PilotMode.filters);
        Future<void> tap(String text) async {
          final target = find.text(text).first;
          await tester.ensureVisible(target);
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        expect(
          findLead('19 ativos encontrados, ordenados por DY.'),
          findsOneWidget,
        );
        await tap('Cancelar');
        // A classe consulta na hora, sem passar pelo painel, e volta à ordem
        // de costume do mercado.
        await tap('FIIs');
        expect(
          findLead('14 ativos encontrados, ordenados por liquidez diária.'),
          findsOneWidget,
        );
        // A história abre o painel em cada mercado.
        await tap('Cancelar');
        await checkRapidClear(
          tester,
          findLead('14 ativos encontrados, ordenados por liquidez diária.'),
          findLead('Nenhum ativo neste filtro.'),
        );
        await tester.enterText(find.byType(TextField), 'SIM103');
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        expect(
          findLead('1 ativo encontrado, ordenado por liquidez diária.'),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip('Limpar busca'));
        await tester.pumpAndSettle();
        expect(
          findLead('14 ativos encontrados, ordenados por liquidez diária.'),
          findsOneWidget,
        );
        await tap('Ações BR');
        expect(
          findLead('19 ativos encontrados, ordenados por valor de mercado.'),
          findsOneWidget,
        );
        await tap('Cancelar');
        if (width > 700) {
          await tap('Variação');
          final button = find.widgetWithText(CntPressable, 'Variação');
          final rect = tester.getRect(button);
          final label = tester.getRect(
            find.descendant(of: button, matching: find.text('Variação')),
          );
          expect(rect.right - label.right, greaterThanOrEqualTo(7.9));
          final adjacent = tester.getRect(
            find.widgetWithText(CntPressable, 'Val. mercado'),
          );
          expect(rect.height, greaterThanOrEqualTo(36));
          final help = tester.getRect(
            find.byTooltip('Entenda Valor de mercado'),
          );
          expect(help.left, greaterThanOrEqualTo(rect.right - 0.1));
          expect(help.right, lessThanOrEqualTo(adjacent.left + 0.1));
          await tester.tapAt(Offset(rect.left + 2, rect.center.dy));
          await tester.pumpAndSettle();
          expect(tester.getRect(button), rect);
          final first = tester.getRect(
            find.widgetWithText(CntButton, 'Comparar').first,
          );
          final last = tester.getRect(
            find.byTooltip(RegExp('^Mais ações de')).first,
          );
          expect(
            tester.getCenter(find.text('Ações')).dx,
            closeTo((first.left + last.right) / 2, 2),
          );
        }
        expect(tester.takeException(), isNull);
      });
      testWidgets('Piloto $width dark=$dark · consulta e recuperação', (
        tester,
      ) async {
        for (final mode in PilotMode.values.skip(1)) {
          await show(tester, width, dark, mode);
          if (mode == PilotMode.loading) {
            expect(find.byKey(const Key('cnt-list-skeleton')), findsOneWidget);
            expect(findLead('Nenhum ativo neste filtro.'), findsNothing);
          }
          if (mode == PilotMode.stale || mode == PilotMode.refresh) {
            expect(find.text('ALFA3'), findsOneWidget);
          }
          if (mode == PilotMode.failed || mode == PilotMode.stale) {
            await tester.tap(find.text('Tentar de novo'));
            await tester.pumpAndSettle();
            expect(
              findLead('5 ativos encontrados, ordenados por DY.'),
              findsOneWidget,
            );
          }
        }
      });
    }
  }
  testWidgets('320 com texto ampliado', (tester) async {
    await show(tester, 320, true, PilotMode.loaded, scale: 2);
    await tester.tap(find.text('Filtros'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  test('ausência no fim e desempate estável nas duas direções', () {
    Security asset(String ticker, double dy, {bool missing = false}) =>
        ScreenerSecurityEntity(
          ticker: ticker,
          name: ticker,
          assetClass: AssetClass.acoesBr,
          sector: '',
          price: 20,
          pl: 0,
          pvp: 0,
          dyPct: 0,
          roePct: 0,
          indicators: {if (!missing) ScreenerKey.dividendYieldPct: dy},
        );
    for (final asc in [false, true]) {
      final items = [
        asset('X', 0, missing: true),
        asset('B', 0),
        asset('A', 0),
        asset('Z', -1),
      ]..sort((a, b) => MarketColumn.dy.compare(a, b, asc));
      expect(items.map((x) => x.ticker).join(), asc ? 'ZABX' : 'ABZX');
    }
  });
}
