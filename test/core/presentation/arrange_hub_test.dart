import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:flutter_test/flutter_test.dart';

class _Host implements ArrangeHost {
  _Host(this.hub, String id, {this.panel = false})
    : surface = CntArrangeSurface(
        id: id,
        title: id,
        specs: const [BlockSpec(id: 'a', title: 'A')],
        defaults: (_, _) => const ['a'],
      );

  final ArrangeHub hub;
  @override
  final CntArrangeSurface surface;
  @override
  final bool panel;
  @override
  bool arranging = false;

  /// A resposta a "Descartar organização?".
  bool discards = true;
  int asked = 0;
  final revealed = <String>[];

  @override
  void start() {
    arranging = true;
    hub.refresh();
  }

  @override
  Future<bool> leave() async {
    asked++;
    if (discards) cancel();
    return discards;
  }

  @override
  void cancel() {
    arranging = false;
    hub.refresh();
  }

  @override
  void reveal(String block) => revealed.add(block);
}

void main() {
  late ArrangeHub hub;
  late _Host page, pane;
  setUp(() {
    hub = ArrangeHub();
    addTearDown(hub.close);
    page = _Host(hub, 'tela');
    pane = _Host(hub, 'painel', panel: true);
  });

  test('sem painel, o estado é o de sempre', () async {
    final states = <ArrangeHubState>[];
    final sub = hub.stream.listen(states.add);
    addTearDown(sub.cancel);
    final next = _Host(hub, 'outra');
    hub
      ..show(page)
      ..show(next);
    next.start();
    expect(await hub.leave(), isTrue);
    hub.hide(next);
    await pumpEventQueue();
    expect(states, [
      ArrangeHubState(host: page),
      ArrangeHubState(host: next),
      ArrangeHubState(host: next, active: true),
      ArrangeHubState(host: next),
      ArrangeHubState(host: page),
    ]);
    expect(states.every((state) => state.panel == null), isTrue);
    expect([page.asked, next.asked], [0, 1]);
  });

  test('o painel não toma o lugar da tela de trás', () {
    hub
      ..show(page)
      ..show(pane);
    expect(hub.state, ArrangeHubState(host: page, panel: pane));
    hub.hide(pane);
    expect(hub.state, ArrangeHubState(host: page));
  });

  test('sem tela que se organize atrás, só o painel', () {
    hub.show(pane);
    expect(hub.state, ArrangeHubState(panel: pane));
  });

  test('o modo vale para os dois, e sair pergunta a quem o abriu', () async {
    hub
      ..show(page)
      ..show(pane);
    for (final (mine, other) in [(pane, page), (page, pane)]) {
      mine
        ..start()
        ..discards = false;
      expect(hub.state.active, isTrue);
      expect(await hub.leave(), isFalse);
      expect(hub.state.active, isTrue);
      mine.discards = true;
      expect(await hub.leave(), isTrue);
      expect(hub.state.active, isFalse);
      expect(mine.asked, 2);
      other.asked = 0;
    }
    // Sem ninguém no modo, ninguém é chamado.
    page.asked = pane.asked = 0;
    expect(await hub.leave(), isTrue);
    expect([page.asked, pane.asked], [0, 0]);
  });

  test('mostra um bloco em qualquer um dos que estão à vista', () {
    hub
      ..show(page)
      ..show(pane)
      ..want('tela', 'a')
      ..want('painel', 'b')
      ..want('depois', 'c');
    expect(page.revealed, ['a']);
    expect(pane.revealed, ['b']);
    final later = _Host(hub, 'depois');
    hub.show(later);
    expect(later.revealed, ['c']);
  });

  test('a saída da conta descarta os dois rascunhos', () {
    hub
      ..show(page)
      ..show(pane);
    pane.start();
    hub.signedOut();
    expect(hub.state, ArrangeHubState(host: page, panel: pane));
  });
}
