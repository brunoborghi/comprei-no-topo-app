import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/asset_class_row.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/asset_perspectives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/assets_bench.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cume_widths.dart';

/// As telas do catálogo, com os mesmos dados fictícios.
final _list = ativosScreens.first, _table = ativosScreens.last;

ScreenState _named(ScreenStory story, String name) =>
    story.states.singleWhere((state) => state.name == name);

void main() {
  late BenchCubit bench;
  late LensCubit lens;

  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    bench = BenchCubit(prefs);
    lens = LensCubit(prefs);
  });
  tearDown(() async {
    await bench.close();
    await lens.close();
  });

  Widget page(ScreenState state) => MultiBlocProvider(
    providers: [
      BlocProvider<BenchCubit>.value(value: bench),
      BlocProvider<LensCubit>.value(value: lens),
    ],
    child: Builder(builder: state.builder),
  );

  Future<void> open(
    WidgetTester tester,
    ScreenState state, {
    double width = 1440,
    double height = 1000,
    double scale = 1,
    bool masked = false,
  }) async {
    await showCume(tester, page(state), (
      width: width,
      scale: scale,
      dark: true,
      masked: masked,
    ), height: height);
    await tester.pump(const Duration(seconds: 2));
  }

  // Os casos e as conferências de testCume. A lista é um sliver com o desenho de
  // card, que ele não enxerga: aqui a borda sai da linha da classe. Abaixo de
  // 1200 a Tabela não existe, e a lista toma o lugar dela.
  for (final (name, state) in [
    ('Meus ativos', _named(_list, 'Pronto')),
    ('Tabela', _named(_table, 'Pronta')),
  ]) {
    for (final at in cumeCases) {
      testWidgets(
        '$name · ${at.width.toInt()}, texto ${at.scale}, '
        '${at.dark ? 'escuro' : 'claro'}${at.masked ? ', valores ocultos' : ''}',
        (tester) async {
          await showCume(tester, page(state), at);
          await tester.pump(const Duration(seconds: 2));
          expect(tester.takeException(), isNull, reason: 'Sem estouro');
          final table = name == 'Tabela' && at.width >= 1200;
          expect(
            find.byType(AssetsBench),
            table ? findsOneWidget : findsNothing,
          );
          final problems = cumeProblems(tester, at);
          if (table) return expect(problems, isEmpty);
          expect(
            problems.where(
              (text) => text != 'nenhum card, grade ou tabela na tela',
            ),
            isEmpty,
          );
          final area = tester.getRect(find.byType(AssetsPage));
          final row = tester.getRect(find.byType(AssetClassRow).first);
          final margin =
              CntPageScaffold.marginFor(at.width) + CntStroke.hairline;
          expect(row.left, area.left + margin);
          expect(row.right, area.right - margin);
        },
      );
    }
  }

  for (final width in cumeWidths) {
    for (final story in ativosScreens) {
      for (final state in story.states) {
        testWidgets('${story.name}, ${state.name} · ${width.toInt()}', (
          tester,
        ) async {
          await open(tester, state, width: width, masked: state.masked);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final width in [1200.0, 1440.0, 1920.0, 2560.0]) {
    testWidgets('Tabela com o valor numa linha · ${width.toInt()}', (
      tester,
    ) async {
      await open(tester, _named(_table, 'Pronta'), width: width);
      final grid = find.byWidgetPredicate((w) => w is CntDataGrid);
      expect(grid, findsOneWidget);
      final top = find.byType(MarketSnapshotHeader);
      expect(tester.getSize(top).height, lessThan(CntSize.header));
      expect(
        find.descendant(of: top, matching: find.byType(CntCardSurface)),
        findsNothing,
      );
      expect(
        find.descendant(of: top, matching: find.byType(CntAmount)),
        findsOneWidget,
      );
      expect(find.text('Alocação por classe'), findsNothing);
    });
  }

  testWidgets('O valor principal vem uma vez, fora de card, antes da lista', (
    tester,
  ) async {
    await open(tester, _named(_list, 'Pronto'), width: 1920);
    final hero = find.byWidgetPredicate(
      (w) => w is CntAmount && w.size == CntAmountSize.hero,
    );
    expect(hero, findsOneWidget);
    expect(
      find.ancestor(of: hero, matching: find.byType(CntCardSurface)),
      findsNothing,
    );
    expect(
      tester.getRect(hero).bottom,
      lessThan(tester.getRect(find.byType(AssetClassRow).first).top),
    );
    // Com largura, valor e indicador na mesma linha.
    expect(
      tester.getRect(find.text('Distância do topo')).top,
      lessThan(tester.getRect(hero).bottom),
    );
  });

  testWidgets('O valor principal vem inteiro, sem abreviar', (tester) async {
    for (final width in cumeWidths) {
      await open(tester, _named(_list, 'Pronto'), width: width);
      expect(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is CntAmount && w.size == CntAmountSize.hero,
          ),
          matching: find.textContaining('mil', findRichText: true),
        ),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Classe e posição dividem as colunas, e o peso alinha', (
    tester,
  ) async {
    await open(tester, _named(_list, 'Pronto'), width: 1920);
    final title = tester.getRect(find.text('% da carteira')).right;
    final weights = find.byWidgetPredicate(
      (w) => w is Text && RegExp(r'^\d+,\d%$').hasMatch(w.data ?? ''),
    );
    var aligned = 0;
    for (final row in [
      find.byType(AssetClassRow).first,
      find.byType(AssetPositionRow).first,
    ]) {
      final weight = find.descendant(of: row, matching: weights);
      expect(tester.getRect(weight).right, closeTo(title, 1));
      aligned++;
    }
    expect(aligned, 2);
  });

  testWidgets('As classes abrem todas, e cada uma fecha', (tester) async {
    await open(tester, _named(_list, 'Pronto'), height: 1600);
    expect(find.byType(AssetPositionRow), findsNWidgets(9));
    await tester.tap(find.text('FIIs').last);
    await tester.pumpAndSettle();
    expect(find.byType(AssetPositionRow), findsNWidgets(6));
    expect(find.text('HGLG11'), findsNothing);
    await tester.tap(find.text('FIIs').last);
    await tester.pumpAndSettle();
    expect(find.text('HGLG11'), findsOneWidget);
  });

  testWidgets('Os nomes das colunas ficam presos ao rolar', (tester) async {
    await open(tester, _named(_list, 'Pronto'), height: 500);
    await tester.drag(find.byType(AssetClassRow).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('% da carteira').hitTestable(), findsOneWidget);
    expect(find.text('Filtros').hitTestable(), findsNothing);
  });

  testWidgets('A falha fica no meio, com título grande', (tester) async {
    for (final width in cumeWidths) {
      await open(tester, _named(_list, 'Falha'), width: width);
      expect(tester.takeException(), isNull);
      final title = find.text('Não foi possível carregar a carteira');
      expect(
        tester.widget<CntStateLayout>(find.byType(CntStateLayout)).size,
        CntStateSize.page,
      );
      final page = tester.getRect(find.byType(CntPageScaffold));
      final top = tester.getRect(title).top;
      final bottom = tester.getRect(find.text('Tentar de novo')).bottom;
      expect(top, greaterThan(page.height / 4), reason: '$width');
      expect(bottom, lessThan(page.height * 3 / 4), reason: '$width');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Dado antigo diz a hora, antes do valor, nas duas larguras', (
    tester,
  ) async {
    for (final width in [390.0, 1440.0]) {
      await open(tester, _named(_list, 'Dado antigo'), width: width);
      final notice = find.textContaining(
        RegExp(r'Exibindo os dados de \d\d/\d\d/\d{4} \d\d:\d\d'),
      );
      expect(notice, findsOneWidget);
      expect(
        tester.getRect(notice).bottom,
        lessThan(tester.getRect(find.text('Saldo em ativos')).top),
      );
    }
  });

  testWidgets('Dado antigo diz a hora da carteira, num aviso só', (
    tester,
  ) async {
    final since = CntFormat.dateTimeBr(DateTime.utc(2026, 12, 28, 18, 5));
    for (final (name, offline) in [
      ('Dado antigo', false),
      ('Dado antigo sem conexão', true),
    ]) {
      for (final story in [_list, _table]) {
        await open(tester, _named(story, name));
        expect(
          find.textContaining('Exibindo os dados de $since.'),
          findsOneWidget,
        );
        expect(
          find.text('Você está sem conexão'),
          offline ? findsOneWidget : findsNothing,
        );
        expect(find.text('Tentar de novo'), findsOneWidget);
      }
    }
  });

  testWidgets('Sem conexão, o aviso vem no topo e a lista continua', (
    tester,
  ) async {
    for (final state in [
      _named(_list, 'Sem conexão'),
      _named(_table, 'Sem conexão'),
    ]) {
      await open(tester, state);
      final notice = find.text('Você está sem conexão');
      expect(
        tester.getRect(notice).bottom,
        lessThan(tester.getRect(find.text('Saldo em ativos')).top),
      );
      expect(find.textContaining('ITUB4', findRichText: true), findsWidgets);
    }
  });

  testWidgets('Carregando desenha o valor, a alocação e o pregão', (
    tester,
  ) async {
    await open(tester, _named(_list, 'Carregando'));
    for (final label in [
      'Saldo em ativos',
      'Distância do topo',
      'Alocação por classe',
      'Último pregão',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Nenhuma posição na carteira'), findsNothing);
  });

  testWidgets('O detalhe ganha colunas em tela larga e mascara o dinheiro', (
    tester,
  ) async {
    for (final (width, columns) in [(1440.0, 2), (1920.0, 3), (2560.0, 3)]) {
      await open(tester, _named(_list, 'Pronto'), width: width, masked: true);
      await tester.tap(find.byTooltip('Detalhes · ITUB4'));
      await tester.pumpAndSettle();
      final details = find.byType(PositionDetails);
      expect(
        find.descendant(of: details, matching: find.byType(CntKeyValueList)),
        findsNWidgets(columns),
      );
      final cost = find.ancestor(
        of: find.descendant(of: details, matching: find.text('Custo')),
        matching: find.byType(CntKeyValue),
      );
      expect(
        find.descendant(
          of: cost,
          matching: find.textContaining('•', findRichText: true),
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Em janela baixa com texto a 200%, a Tabela rola com a página', (
    tester,
  ) async {
    await open(
      tester,
      _named(_table, 'Dado antigo'),
      width: 1440,
      height: 500,
      scale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(AssetsBench)).height,
      greaterThan(500 * .6 - CntSpace.x16),
    );
  });

  testWidgets('Os títulos de coluna não vêm em maiúsculas', (tester) async {
    await lens.setLens(CntLens.price);
    await open(tester, _named(_table, 'Pronta'), width: 1920);
    final grid = find.byWidgetPredicate((w) => w is CntDataGrid);
    expect(
      find.descendant(of: grid, matching: find.text('Do topo')),
      findsOneWidget,
    );
    for (final group in ['PREÇO', 'POSIÇÃO', 'NEGÓCIO']) {
      expect(find.text(group), findsNothing);
    }
  });
}
