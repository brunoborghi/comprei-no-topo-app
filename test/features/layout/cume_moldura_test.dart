import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_achados.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/explorar.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/imposto.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/independencia.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/mercado.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/moldura.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/proventos_extrato.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/travessia.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/visao_geral.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cume_widths.dart';

/// A tela de cada rota no catálogo, sem conexão. Rota nova não compila sem a
/// sua.
WidgetBuilder _offlineStory(AppDestination at) {
  final (List<ScreenStory> area, String title) = switch (at) {
    AppDestination.visaoGeral => (visaoGeralScreens, 'Visão geral'),
    AppDestination.bussola => (bussolaAchadosScreens, 'Bússola'),
    AppDestination.ativos => (ativosScreens, 'Meus ativos'),
    AppDestination.proventos => (proventosExtratoScreens, 'Proventos'),
    AppDestination.extrato => (proventosExtratoScreens, 'Extrato'),
    AppDestination.risco => (riscoScreens, 'Risco'),
    AppDestination.mercado => (mercadoScreens, 'Mercado'),
    AppDestination.noticias => (panoramaScreens, 'Panorama'),
    AppDestination.explorar => (explorarScreens, 'Explorar'),
    AppDestination.fire => (independenciaScreens, ''),
    AppDestination.travessia => (travessiaScreens, 'Travessia'),
    AppDestination.ir => (impostoScreens, ''),
    AppDestination.pendencias => (visaoGeralScreens, 'Pendências'),
    AppDestination.administracao => (molduraScreens, 'Administração'),
  };
  return area
      .firstWhere((story) => story.name.startsWith(title))
      .states
      .singleWhere((state) => state.name == 'Sem conexão')
      .builder;
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final at in AppDestination.values) {
    for (final width in [390.0, 1440.0]) {
      testWidgets('Sem conexão, ${at.path} mostra um aviso · $width', (
        tester,
      ) async {
        await showCume(tester, Builder(builder: _offlineStory(at)), (
          width: width,
          scale: 1,
          dark: true,
          masked: false,
        ));
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('Você está sem conexão'), findsOneWidget);
        // À vista, sem rolar.
        expect(
          tester.getRect(find.text('Você está sem conexão')).bottom,
          lessThan(1000),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testCume('Textos da IA', build: (_) => CatalogAi(catalogAiState()));
  testCume(
    'Textos da IA, dado antigo',
    build: (_) => CatalogAi(catalogAiState(failed: true)),
  );

  // A Administração não tem card nem tabela: quem vai de margem a margem é a
  // própria seção.
  for (final at in cumeCases) {
    testWidgets('Administração na largura toda · $at', (tester) async {
      await showCume(
        tester,
        const CatalogAdmin(health: HealthLoadStatus.offline),
        at,
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(cumeProblems(tester, at), [
        'nenhum card, grade ou tabela na tela',
      ]);
      final page = tester.getRect(find.byType(CntPageScaffold));
      final section = tester.getRect(find.byType(AdminStatusCard));
      final margin = CntPageScaffold.marginFor(at.width);
      expect(section.left, closeTo(page.left + margin, 1));
      expect(section.right, closeTo(page.right - margin, 1));
      expect(find.text('A API não respondeu'), findsOneWidget);
      expect(find.text('Verificar conexão'), findsOneWidget);
    });
  }

  for (final screen in molduraScreens) {
    for (final state in screen.states) {
      testWidgets('${screen.name}, ${state.name}: seis larguras sem estouro', (
        tester,
      ) async {
        for (final at in cumeCases) {
          if (at.masked != state.masked) continue;
          await showCume(tester, Builder(builder: state.builder), at);
          await tester.pump(const Duration(seconds: 2));
          expect(tester.takeException(), isNull, reason: '$at');
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    }
  }

  Future<void> showShell(
    WidgetTester tester,
    double width, {
    AppDestination at = AppDestination.administracao,
    bool collapsed = false,
  }) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        key: UniqueKey(),
        providers: [
          BlocProvider(create: (_) => ThemeCubit(prefs)),
          BlocProvider(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: AppShell(
            currentIndex: at.index,
            isAdmin: true,
            sidebarCollapsed: collapsed,
            onSelectDestination: (_) {},
            body: const CntPageScaffold(
              body: [
                CntCardSurface(key: Key('bloco'), child: SizedBox(height: 40)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final width in [768.0, 1024.0, 1200.0, 1439.0, 1440.0, 2560.0]) {
    for (final collapsed in [false, true]) {
      testWidgets('Cabeçalho na coluna da página · $width, $collapsed', (
        tester,
      ) async {
        for (final at in AppDestination.values) {
          if (at.titleInPage) continue;
          await showShell(tester, width, at: at, collapsed: collapsed);
          final title = find.descendant(
            of: find.byType(CntTopHeader),
            matching: find.text(at.label),
          );
          expect(
            tester.getRect(title).left,
            closeTo(tester.getRect(find.byKey(const Key('bloco'))).left, .5),
            reason: at.label,
          );
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets('O divisor do trilho mantém a cor e o espaço da moldura', (
    tester,
  ) async {
    await showShell(tester, 1440, collapsed: true);
    final divider = find.descendant(
      of: find.byType(CntDesktopSidebar),
      matching: find.byType(CntDivider),
    );
    expect(divider, findsWidgets);
    final line = tester.widget<Container>(
      find.descendant(of: divider.first, matching: find.byType(Container)),
    );
    expect(line.color, CntColors.dark.chromeBorder);
    expect(
      tester
          .getSize(
            find
                .ancestor(of: divider.first, matching: find.byType(Padding))
                .first,
          )
          .height,
      CntSpace.x5,
    );
  });

  testWidgets('Falha ao atualizar mantém a análise e oferece nova tentativa', (
    tester,
  ) async {
    await showCume(tester, CatalogAi(catalogAiState(failed: true)), (
      width: 1440,
      scale: 1,
      dark: true,
      masked: false,
    ), height: 1600);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Resultados estáveis'), findsOneWidget);
    expect(
      find.textContaining('Falha ao atualizar a análise.'),
      findsOneWidget,
    );
    expect(find.textContaining('28/12/2026'), findsWidgets);
    expect(find.text('Tentar de novo'), findsNWidgets(2));
  });

  testWidgets('Sem conexão, a Administração mostra um só aviso', (
    tester,
  ) async {
    final story = molduraScreens.first.states.singleWhere(
      (state) => state.name == 'Sem conexão',
    );
    await showCume(tester, Builder(builder: story.builder), (
      width: 1200,
      scale: 1,
      dark: false,
      masked: false,
    ));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Você está sem conexão'), findsOneWidget);
    expect(find.text('A API não respondeu'), findsNothing);
    expect(find.text('Tentar de novo'), findsOneWidget);
  });
}
