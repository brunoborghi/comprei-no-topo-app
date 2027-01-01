import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

final _standard = ScreenLayout(order: const ['a', 'b', 'c']);
final _mine = ScreenLayout(order: const ['b', 'a', 'c']);
final _next = ScreenLayout(order: const ['c', 'b', 'a']);
final ArrangeOrigin _from = (base: _mine, standard: _standard);

void main() {
  late ArrangeCubit cubit;

  setUp(() => cubit = ArrangeCubit()..start(CntLayoutForm.large));
  tearDown(() => cubit.close());

  test('concluir devolve só o que mudou', () {
    cubit
      ..change('tela', _next, _from)
      ..change('tela.kpis', _next, _from)
      ..change('tela.kpis', _mine, _from);
    expect(cubit.conclude(), {'tela': _next});
    expect(cubit.state.active, isFalse);
  });

  test('igual ao padrão, apaga a chave', () {
    cubit.change('tela', _standard, _from);
    expect(cubit.conclude(), {'tela': null});
  });

  test('cancelar descarta, e sem mudança não há o que perguntar', () {
    expect(cubit.changed, isFalse);
    cubit.change('tela', _next, _from);
    expect(cubit.changed, isTrue);
    cubit
      ..cancel()
      ..start(CntLayoutForm.phone);
    expect(cubit.changed, isFalse);
    expect(cubit.state.draft('tela'), isNull);
    expect(cubit.conclude(), isEmpty);
  });

  test('desfazer volta uma mudança por vez, até 20', () {
    for (var i = 0; i < 25; i++) {
      cubit.change('tela', i.isEven ? _next : _standard, _from);
    }
    expect(cubit.state.past, hasLength(ArrangeCubit.maxPast));
    cubit.undo();
    expect(cubit.state.draft('tela'), _standard);
    for (var i = 0; i < 30; i++) {
      cubit.undo();
    }
    expect(cubit.state.canUndo, isFalse);
  });

  test('restaurar vale para a tela toda e se desfaz', () {
    cubit
      ..change('tela', _next, _from)
      ..restore({'tela': _from, 'tela.kpis': _from});
    expect(cubit.state.drafts.values, everyElement(_standard));
    cubit.undo();
    expect(cubit.state.drafts, {'tela': _next});
  });

  test('o mesmo arranjo não entra na pilha', () {
    cubit
      ..change('tela', _mine, _from)
      ..restore({'outra': (base: _standard, standard: _standard)});
    expect(cubit.state.canUndo, isFalse);
  });

  test('o bloco mostrado por um caminho vale só na visita', () {
    cubit.cancel();
    cubit.reveal('a');
    expect(cubit.state.revealed, {'a'});
    cubit.forget();
    expect(cubit.state.revealed, isEmpty);
  });
}
