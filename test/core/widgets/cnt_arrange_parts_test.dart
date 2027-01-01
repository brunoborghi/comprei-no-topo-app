import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tabs = ['Preço', 'Negócio', 'Proventos'];
String _id(String tab) => ['preco', 'negocio', 'proventos'][_tabs.indexOf(tab)];

final _tabOrder = CntArrangeSurface(
  id: 'exemplo.abas',
  title: 'Exemplo',
  specs: [
    for (final tab in _tabs)
      BlockSpec(id: _id(tab), title: tab, hideable: false),
  ],
  defaults: (_, _) => [for (final tab in _tabs) _id(tab)],
);
final _surface = CntArrangeSurface(
  id: 'exemplo',
  title: 'Exemplo',
  specs: const [
    BlockSpec(id: 'um', title: 'Um'),
    BlockSpec(id: 'dois', title: 'Dois'),
  ],
  defaults: (_, _) => const ['um', 'dois'],
  parts: [_tabOrder],
);

class _Screen extends StatefulWidget {
  const _Screen(this.hub, {this.segmented = false});
  final ArrangeHub hub;
  final bool segmented;
  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  String? _tab;
  int taps = 0;

  @override
  Widget build(BuildContext context) => BlocProvider<ArrangeHub>.value(
    value: widget.hub,
    child: MaterialApp(
      theme: CntTheme.light(),
      home: Scaffold(
        body: CntPageScaffold(
          arrange: _surface,
          lead: [
            CntArrangeLive(
              child: Builder(
                builder: (context) {
                  final CntTabOrder<String> order = (
                    surface: _tabOrder,
                    idOf: _id,
                  );
                  final selected =
                      _tab ?? firstArrangedTab<String>(context, order, _tabs);
                  void change(String tab) => setState(() => _tab = tab);
                  return widget.segmented
                      ? CntSegmentedTabs<String>(
                          items: [
                            for (final tab in _tabs) (id: tab, label: tab),
                          ],
                          selected: selected,
                          onChanged: change,
                          order: order,
                        )
                      : CntUnderlineTabs<String>(
                          items: [
                            for (final tab in _tabs)
                              (id: tab, label: tab, count: null),
                          ],
                          selected: selected,
                          onChanged: change,
                          order: order,
                        );
                },
              ),
            ),
            TextButton(
              onPressed: () => setState(() => taps++),
              child: const Text('Ação do topo'),
            ),
          ],
          blocks: const {'um': Text('Bloco um'), 'dois': Text('Bloco dois')},
          tail: SliverToBoxAdapter(
            child: TextButton(
              onPressed: () => setState(() => taps++),
              child: const Text('Linha da lista'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  Future<(ArrangeHub, _ScreenState)> open(
    WidgetTester tester, {
    bool segmented = false,
  }) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final hub = ArrangeHub();
    addTearDown(hub.close);
    await tester.pumpWidget(_Screen(hub, segmented: segmented));
    await tester.pumpAndSettle();
    return (hub, tester.state<_ScreenState>(find.byType(_Screen)));
  }

  double x(WidgetTester tester, String tab) =>
      tester.getCenter(find.text(tab).first).dx;

  for (final segmented in [false, true]) {
    testWidgets(
      'abas · ${segmented ? 'segmentadas' : 'sublinhadas'} mudam de lugar pelo '
      'teclado e não abrem no modo',
      (tester) async {
        final (hub, state) = await open(tester, segmented: segmented);
        await tester.tap(find.text('Negócio'));
        await tester.pumpAndSettle();
        expect(state._tab, 'Negócio');
        hub.state.host!.start();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Preço'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(state._tab, 'Negócio');
        // Erguer, andar e soltar.
        final handle = find.bySemanticsLabel('Mover Proventos');
        Focus.of(
          tester.element(
            find.descendant(of: handle, matching: find.byType(Icon)),
          ),
        ).requestFocus();
        await tester.pump();
        for (final key in [
          LogicalKeyboardKey.space,
          LogicalKeyboardKey.arrowLeft,
          LogicalKeyboardKey.arrowLeft,
          LogicalKeyboardKey.space,
        ]) {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
        }
        expect(x(tester, 'Proventos'), lessThan(x(tester, 'Preço')));
        expect(x(tester, 'Preço'), lessThan(x(tester, 'Negócio')));
      },
    );
  }

  testWidgets('no modo, o topo e a cauda não recebem toque nem foco', (
    tester,
  ) async {
    final (hub, state) = await open(tester);
    await tester.tap(find.text('Ação do topo'));
    await tester.tap(find.text('Linha da lista'));
    expect(state.taps, 2);
    hub.state.host!.start();
    await tester.pumpAndSettle();
    for (final text in ['Ação do topo', 'Linha da lista']) {
      await tester.tap(find.text(text), warnIfMissed: false);
      expect(
        Focus.of(tester.element(find.text(text))).canRequestFocus,
        isFalse,
      );
    }
    expect(state.taps, 2);
    expect(find.byType(CntArrangeBar), findsOneWidget);
  });

  testWidgets('a cauda vem depois dos blocos', (tester) async {
    await open(tester);
    final tops = [
      for (final text in ['Bloco um', 'Bloco dois', 'Linha da lista'])
        tester.getTopLeft(find.text(text)).dy,
    ];
    expect(tops, [...tops]..sort());
  });

  for (final width in [320.0, 390.0, 767.0, 768.0, 1440.0]) {
    final phone = width < 768;
    testWidgets(
      phone
          ? 'em $width o cabeçalho é o de sempre, sem o botão'
          : 'em $width o botão fica na linha do título',
      (tester) async {
        tester.view
          ..physicalSize = Size(width, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final preferences = SharedDevicePreferences(
          await SharedPreferences.getInstance(),
        );
        final header = find.byType(CntTopHeader);
        final button = find.byTooltip('Organizar esta tela');

        Future<Map<String, Rect>> lay(
          AppDestination at,
          double scale,
          VoidCallback? onArrange,
        ) async {
          await tester.pumpWidget(
            BlocProvider(
              create: (_) => PrivacyCubit(preferences),
              child: MaterialApp(
                theme: CntTheme.light(),
                home: MediaQuery(
                  data: MediaQueryData(
                    size: Size(width, 800),
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: Scaffold(
                    body: CntTopHeader(
                      destination: at,
                      isMobile: phone,
                      liveQuotesCount: 0,
                      quotesLoading: false,
                      unreadNotices: 3,
                      onOpenNotices: () {},
                      onOpenComposer: () {},
                      onOpenCommandSearch: () {},
                      onArrange: onArrange,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$at · $scale');
          return {
            'cabeçalho': tester.getRect(header),
            for (final part in [find.byType(Text), find.byType(Icon)])
              for (final found
                  in find.descendant(of: header, matching: part).evaluate())
                '${found.widget} ${found.hashCode}': tester.getRect(
                  find.byElementPredicate((e) => e == found),
                ),
          };
        }

        for (final at in [AppDestination.visaoGeral, AppDestination.extrato]) {
          for (final scale in [1.0, 1.5, 2.0]) {
            final today = await lay(at, scale, null);
            expect(button, findsNothing);
            final now = await lay(at, scale, () {});
            if (phone) {
              expect(button, findsNothing);
              expect(now.values.toList(), today.values.toList());
            } else {
              expect(button, findsOneWidget);
              expect(tester.getSize(button).shortestSide, CntSize.touch);
              expect(now['cabeçalho'], today['cabeçalho']);
            }
          }
        }
      },
    );
  }
}
