import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:comprei_no_topo_app/core/contracts/screen_reload.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> page(
    WidgetTester tester,
    Future<void> Function() refresh, {
    double width = 390,
    bool web = true,
    Widget? content,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: CntWebRefresh(
            web: web,
            onRefresh: refresh,
            child:
                content ??
                SingleChildScrollView(
                  primary: false,
                  child: const Text('Lista curta'),
                ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pull(
    WidgetTester tester, {
    Offset start = const Offset(120, 220),
    Offset delta = const Offset(0, 240),
    PointerDeviceKind kind = PointerDeviceKind.touch,
  }) async {
    await tester.dragFrom(start, delta, kind: kind);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }

  for (final width in [390.0, 768.0, 1199.0, 1200.0]) {
    testWidgets('Web · gesto em conteúdo curto na largura $width', (
      tester,
    ) async {
      var calls = 0;
      await page(tester, () async {
        calls++;
      }, width: width);
      await pull(tester);
      await tester.pumpAndSettle();
      expect(calls, width < 1200 ? 1 : 0);
    });
  }

  testWidgets(
    'Redimensionar preserva o filtro e ativa o gesto só no responsivo',
    (tester) async {
      var calls = 0;
      await page(
        tester,
        () async {
          calls++;
        },
        width: 1280,
        content: ListView(children: const [TextField(), SizedBox(height: 860)]),
      );
      await tester.enterText(find.byType(TextField), 'PETR4');
      tester.testTextInput.hide();
      tester.view.physicalSize = const Size(850, 740);
      await tester.pumpAndSettle();
      await pull(tester);
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(find.text('PETR4'), findsOneWidget);
      tester.view.physicalSize = const Size(1280, 740);
      await tester.pumpAndSettle();
      await pull(tester);
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(find.text('PETR4'), findsOneWidget);
    },
  );

  testWidgets('A tela ativa no navegador interno encaminha o gesto uma vez', (
    tester,
  ) async {
    var calls = 0;
    await page(
      tester,
      () async {
        calls++;
      },
      content: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (context) =>
              ListView(children: const [SizedBox(height: 1300)]),
        ),
      ),
    );
    await pull(tester);
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('Sem alteração no app nativo', (tester) async {
    var calls = 0;
    await page(tester, () async {
      calls++;
    }, web: false);
    await pull(tester);
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(find.byType(RefreshIndicator), findsNothing);
  });

  testWidgets('Soltar antes do limite ou arrastar na horizontal não atualiza', (
    tester,
  ) async {
    var calls = 0;
    await page(tester, () async {
      calls++;
    });
    await pull(tester, delta: const Offset(0, 45));
    await tester.pumpAndSettle();
    await pull(tester, delta: const Offset(210, 5));
    await tester.pumpAndSettle();
    expect(calls, 0);
  });

  testWidgets('Voltar ao início da lista não dispara até o próximo gesto', (
    tester,
  ) async {
    var calls = 0;
    final scroll = ScrollController(initialScrollOffset: 80);
    addTearDown(scroll.dispose);
    await page(
      tester,
      () async {
        calls++;
      },
      content: ListView(
        controller: scroll,
        children: const [SizedBox(height: 1800)],
      ),
    );
    await pull(tester, delta: const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
    expect(calls, 0);
    await pull(tester);
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('Lista interna e carrossel não atualizam a página', (
    tester,
  ) async {
    var calls = 0;
    await page(
      tester,
      () async {
        calls++;
      },
      content: ListView(
        children: [
          SizedBox(
            height: 240,
            child: ListView(children: const [SizedBox(height: 800)]),
          ),
          SizedBox(
            height: 180,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [SizedBox(width: 940)],
            ),
          ),
          const SizedBox(height: 400),
        ],
      ),
    );
    await pull(tester, start: const Offset(60, 80));
    await tester.pumpAndSettle();
    await pull(
      tester,
      start: const Offset(70, 300),
      delta: const Offset(270, 0),
    );
    await tester.pumpAndSettle();
    expect(calls, 0);
    await pull(tester, start: const Offset(90, 440));
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('Atualização única até concluir e arrasto por mouse na web', (
    tester,
  ) async {
    var calls = 0;
    final pending = Completer<void>();
    await page(tester, () {
      calls++;
      return pending.future;
    });
    await pull(tester, kind: PointerDeviceKind.mouse);
    expect(calls, 1);
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    await pull(tester);
    expect(calls, 1);
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.byType(RefreshProgressIndicator), findsNothing);
    await pull(tester);
    await tester.pumpAndSettle();
    expect(calls, 2);
  });

  testWidgets('sem ação própria, puxar relê a carteira e avisa a tela', (
    tester,
  ) async {
    final reload = _Reload();
    var screen = 0;
    void listen() => screen++;
    ScreenRefresh.instance.addListener(listen);
    addTearDown(() => ScreenRefresh.instance.removeListener(listen));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 740);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepositoryProvider<ScreenReload>.value(
        value: reload,
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: const Scaffold(
            body: CntWebRefresh(
              web: true,
              child: SingleChildScrollView(
                primary: false,
                child: Text('Lista curta'),
              ),
            ),
          ),
        ),
      ),
    );
    await pull(tester);
    await tester.pumpAndSettle();
    // `reloadPage` lança fora do navegador: aqui ele não pode ser chamado.
    expect(tester.takeException(), isNull);
    expect((reload.calls, screen), (1, 1));
    expect(find.text('Lista curta'), findsOneWidget);
  });
}

class _Reload implements ScreenReload {
  int calls = 0;
  @override
  Future<void> reload() async => calls++;
}
