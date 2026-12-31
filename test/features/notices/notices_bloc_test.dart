import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/notices_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notices_support.dart';

void main() {
  late FakeNotices repository;
  late NoticesBloc bloc;

  Future<void> settle() => pumpEventQueue();

  setUp(() async {
    repository = FakeNotices();
    bloc = repository.bloc()..add(const NoticesRequested('dono'));
    await settle();
  });
  tearDown(() => bloc.close());

  test('conta os não lidos e aceita qualquer kind', () async {
    expect(bloc.state.loading, isTrue);
    repository.send('dono', [
      notice('1', kind: ''),
      notice('2', read: true),
      notice('3', kind: 'novo_tipo'),
    ]);
    await settle();
    expect((bloc.state.loading, bloc.state.unread), (false, 2));
  });

  test('marca só os não lidos', () async {
    final list = [notice('1'), notice('2', read: true)];
    repository.send('dono', list);
    await settle();
    bloc.add(NoticesMarkedRead(list));
    await settle();
    expect(repository.read, [
      ['1'],
    ]);
  });

  test('a falha ao apagar guarda a lista, e a próxima ação a limpa', () async {
    repository.send('dono', [notice('1')]);
    await settle();
    repository.answer = const Err(FakeNotices.failure);
    bloc.add(const NoticeDeleted('1'));
    await settle();
    expect((bloc.state.actionError, bloc.state.unread), ('Falhou.', 1));
    repository.answer = const Success(null);
    bloc.add(const NoticeDeleted('1'));
    await settle();
    expect(bloc.state.actionError, isNull);
    expect(repository.deleted, ['1', '1']);
  });

  test('a falha de leitura guarda o que já veio e tenta de novo', () async {
    repository.send('dono', [notice('1')]);
    await settle();
    repository.streams['dono']!.add(const Err(FakeNotices.failure));
    await settle();
    expect((bloc.state.loadError, bloc.state.unread), ('Falhou.', 1));
    bloc.add(const NoticesRetried());
    await settle();
    expect((bloc.state.loading, bloc.state.loadError), (true, null));
    repository.send('dono', const []);
    await settle();
    expect(bloc.state.notices, isEmpty);
  });

  test('outra conta não vê os avisos da anterior, e a saída limpa', () async {
    repository.send('dono', [notice('1')]);
    await settle();
    bloc.add(const NoticesRequested('outra'));
    await settle();
    expect(bloc.state.ownerId, 'outra');
    expect(bloc.state.notices, isEmpty);
    expect(repository.streams['dono']!.hasListener, isFalse);
    bloc.add(const NoticesRequested(null));
    await settle();
    expect(bloc.state, const NoticesState());
    expect(repository.streams['outra']!.hasListener, isFalse);
  });
}
