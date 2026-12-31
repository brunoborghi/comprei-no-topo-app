import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_access_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_history_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_settings_bloc.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_usage_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'support/admin_fixtures.dart';

void main() {
  late MockAdminRepository repository;
  setUp(() => repository = MockAdminRepository());

  group('Configuração', () {
    late AdminSettingsBloc bloc;
    late int saved;

    setUp(() {
      saved = 0;
      bloc = AdminSettingsBloc(
        load: LoadAdminSettings(repository),
        save: SaveAdminSettings(repository),
        onSaved: () => saved++,
      );
      when(repository.loadSettings)
          .thenAnswer((_) async => Success(settings()));
    });
    tearDown(() => bloc.close());

    void onSave(Future<Result<AdminSettings>> Function() answer) => when(
      () => repository.saveSettings(
        baseRevision: any(named: 'baseRevision'),
        changes: any(named: 'changes'),
      ),
    ).thenAnswer((_) => answer());

    AdminSettingsReady ready() => bloc.state as AdminSettingsReady;

    Future<void> send(AdminSettingsEvent event) async {
      bloc.add(event);
      await pumpEventQueue();
    }

    Future<void> open() => send(const AdminSettingsRequested());

    test('Começa carregando e mostra a falha da primeira leitura', () async {
      expect(bloc.state, const AdminSettingsLoading());
      when(repository.loadSettings)
          .thenAnswer((_) async => const Err(NetworkFailure()));
      await open();
      expect(bloc.state, const AdminSettingsFailed(NetworkFailure()));
      when(repository.loadSettings)
          .thenAnswer((_) async => Success(settings()));
      await open();
      expect(ready().data, settings());
    });

    test('Uma falha depois da primeira leitura mantém o que se via', () async {
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      when(repository.loadSettings)
          .thenAnswer((_) async => const Err(NetworkFailure()));
      await open();
      expect(ready().data, settings());
      expect(ready().staleFailure, const NetworkFailure());
      expect(ready().pending, {'market.quote.openSeconds': 180});
    });

    test('Edita, desfaz uma e descarta todas', () async {
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      await send(const AdminSettingEdited('flags.newsEnabled', false));
      expect(ready().pending, {
        'market.quote.openSeconds': 180,
        'flags.newsEnabled': false,
      });
      // De volta ao valor em uso não há o que gravar.
      await send(const AdminSettingEdited('flags.newsEnabled', true));
      expect(ready().pending.keys, ['market.quote.openSeconds']);
      await send(const AdminSettingsDiscarded());
      expect(ready().pending, isEmpty);
      verifyNever(
        () => repository.saveSettings(
          baseRevision: any(named: 'baseRevision'),
          changes: any(named: 'changes'),
        ),
      );
    });

    test('Voltar ao padrão só existe para o que veio da plataforma', () async {
      await open();
      await send(const AdminSettingReset('brapi.dailyBudget'));
      await send(const AdminSettingReset('market.quote.openSeconds'));
      expect(ready().pending, {'brapi.dailyBudget': null});
    });

    test('Grava uma vez, com a revisão lida, e avisa o app', () async {
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      await send(const AdminSettingReset('brapi.dailyBudget'));
      onSave(() async => Success(settings(revision: 8)));
      await send(const AdminSettingsSaveRequested());
      verify(
        () => repository.saveSettings(
          baseRevision: 7,
          changes: {'market.quote.openSeconds': 180, 'brapi.dailyBudget': null},
        ),
      ).called(1);
      expect(ready().data.revision, 8);
      expect(ready().pending, isEmpty);
      expect(ready().outcome, const AdminSaveDone());
      expect(saved, 1);
    });

    test('Um segundo toque durante a gravação não grava de novo', () async {
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      final answer = Completer<Result<AdminSettings>>();
      onSave(() => answer.future);
      await send(const AdminSettingsSaveRequested());
      expect(ready().saving, isTrue);
      await send(const AdminSettingsSaveRequested());
      // A edição durante a gravação não entra pela metade.
      await send(const AdminSettingEdited('flags.newsEnabled', false));
      answer.complete(Success(settings(revision: 8)));
      await pumpEventQueue();
      expect(ready().pending, isEmpty);
      expect(saved, 1);
    });

    test('Conflito de revisão recarrega e mantém as pendentes', () async {
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      await send(const AdminSettingEdited('flags.newsEnabled', false));
      onSave(
        () async => const Err(
          ConflictFailure(
            message: 'x',
            code: AdminConflict.revision,
            revision: 9,
          ),
        ),
      );
      // A outra pessoa já desligou as notícias.
      when(repository.loadSettings).thenAnswer(
        (_) async => Success(
          settings(
            revision: 9,
            all: [
              openQuote,
              setting(
                'flags.newsEnabled',
                group: 'chaves',
                type: SettingType.bool,
                value: false,
                standard: true,
                origin: SettingOrigin.platform,
              ),
            ],
          ),
        ),
      );
      await send(const AdminSettingsSaveRequested());
      expect(ready().data.revision, 9);
      expect(ready().pending, {'market.quote.openSeconds': 180});
      expect(ready().outcome, const AdminSaveConflict(reloaded: true));
      expect(saved, 0);

      onSave(() async => Success(settings(revision: 10)));
      await send(const AdminSettingsSaveRequested());
      verify(
        () => repository.saveSettings(
          baseRevision: 9,
          changes: {'market.quote.openSeconds': 180},
        ),
      ).called(1);
    });

    test('Conflito sem conseguir recarregar não diz que recarregou', () async {
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      onSave(
        () async => const Err(
          ConflictFailure(message: 'x', code: AdminConflict.revision),
        ),
      );
      when(repository.loadSettings)
          .thenAnswer((_) async => const Err(NetworkFailure()));
      await send(const AdminSettingsSaveRequested());
      expect(ready().outcome, const AdminSaveConflict(reloaded: false));
      expect(ready().pending, {'market.quote.openSeconds': 180});
    });

    test('O deploy no comando não é conflito de revisão', () async {
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      onSave(
        () async => const Err(
          ConflictFailure(message: 'x', code: AdminConflict.settingsFromDeploy),
        ),
      );
      await send(const AdminSettingsSaveRequested());
      expect(ready().outcome, const AdminSaveFromDeploy());
      expect(ready().data.fromDeploy, isTrue);
      expect(ready().pending, isEmpty);
    });

    test('O valor recusado marca a chave, e editar limpa a marca', () async {
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      const refused = RefusedField(
        key: 'market.quote.openSeconds',
        code: 'below_min',
        min: 200,
      );
      onSave(
        () async => const Err(RefusedFailure(message: 'x', fields: [refused])),
      );
      await send(const AdminSettingsSaveRequested());
      expect(ready().refused, {'market.quote.openSeconds': refused});
      expect(ready().pending, {'market.quote.openSeconds': 180});
      expect(ready().outcome, const AdminSaveRefused());
      await send(const AdminSettingEdited('market.quote.openSeconds', 240));
      expect(ready().refused, isEmpty);
    });

    test('Valores que se contradizem não saem do app', () async {
      await open();
      await send(const AdminSettingEdited('session.b3.close', '09:00'));
      expect(ready().refused.keys, ['session.b3.close']);
      await send(const AdminSettingsSaveRequested());
      expect(ready().outcome, const AdminSaveRefused());
      verifyNever(
        () => repository.saveSettings(
          baseRevision: any(named: 'baseRevision'),
          changes: any(named: 'changes'),
        ),
      );
      await send(const AdminSettingEdited('session.b3.open', '08:00'));
      expect(ready().refused, isEmpty);
    });

    test('Falha de rede mantém as pendentes para tentar de novo', () async {
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      onSave(() async => const Err(NetworkFailure()));
      await send(const AdminSettingsSaveRequested());
      expect(ready().outcome, const AdminSaveFailed(NetworkFailure()));
      expect(ready().pending, isNotEmpty);
      expect(saved, 0);
    });

    test('Com o deploy no comando nada se edita', () async {
      when(repository.loadSettings)
          .thenAnswer((_) async => Success(settings(fromDeploy: true)));
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      await send(const AdminSettingReset('brapi.dailyBudget'));
      expect(ready().pending, isEmpty);
    });

    test('Uma leitura antiga não desfaz o que acabou de gravar', () async {
      await open();
      await send(const AdminSettingEdited('market.quote.openSeconds', 180));
      final slow = Completer<Result<AdminSettings>>();
      when(repository.loadSettings).thenAnswer((_) => slow.future);
      await send(const AdminSettingsRequested());
      onSave(() async => Success(settings(revision: 8)));
      await send(const AdminSettingsSaveRequested());
      slow.complete(Success(settings()));
      await pumpEventQueue();
      expect(ready().data.revision, 8);
    });
  });

  group('Acesso', () {
    late AdminAccessCubit cubit;
    setUp(() {
      cubit = AdminAccessCubit(
        load: LoadAccessLists(repository),
        save: SaveAccessLists(repository),
        self: 'A@example.com',
      );
      when(repository.loadAccess).thenAnswer((_) async => Success(access()));
    });
    tearDown(() => cubit.close());

    void onSave(Result<AccessLists> answer) => when(
      () => repository.saveAccess(
        baseRevision: any(named: 'baseRevision'),
        allowed: any(named: 'allowed'),
        admins: any(named: 'admins'),
      ),
    ).thenAnswer((_) async => answer);

    AdminAccessReady ready() => cubit.state as AdminAccessReady;

    test('Trava o próprio e-mail e o que veio do deploy', () async {
      await cubit.load();
      AccessLock? lock(AccessRole role, String email) => ready().lockOf(
        role,
        (role == AccessRole.allowed
                ? ready().lists.allowed
                : ready().lists.admins)
            .firstWhere((entry) => entry.email == email),
      );
      expect(lock(AccessRole.allowed, 'a@example.com'), AccessLock.self);
      expect(lock(AccessRole.admins, 'a@example.com'), AccessLock.self);
      expect(lock(AccessRole.allowed, 'deploy@example.com'), AccessLock.deploy);
      expect(lock(AccessRole.allowed, 'b@example.com'), isNull);
    });

    test('Não retira a entrada de quem administra pelo deploy', () async {
      when(repository.loadAccess).thenAnswer(
        (_) async => Success(
          access(
            allowed: ['a@example.com', 'c@example.com'],
            deployAdmins: ['c@example.com'],
          ),
        ),
      );
      await cubit.load();
      final entry = ready().lists.allowed.last;
      expect(ready().lockOf(AccessRole.allowed, entry), AccessLock.deployAdmin);
    });

    test('Confere o e-mail antes de enviar', () async {
      await cubit.load();
      expect(
        cubit.problemOf(AccessRole.allowed, 'sem arroba'),
        AccessProblem.format,
      );
      expect(cubit.problemOf(AccessRole.allowed, ' '), AccessProblem.format);
      expect(
        cubit.problemOf(AccessRole.allowed, ' B@Example.com '),
        AccessProblem.repeated,
      );
      expect(cubit.problemOf(AccessRole.admins, 'b@example.com'), isNull);
    });

    test('Envia só as listas da plataforma, em minúsculas', () async {
      await cubit.load();
      onSave(Success(access(revision: 4)));
      await cubit.include(AccessRole.allowed, ' C@Example.com ');
      verify(
        () => repository.saveAccess(
          baseRevision: 3,
          allowed: ['a@example.com', 'b@example.com', 'c@example.com'],
          admins: ['a@example.com'],
        ),
      ).called(1);
      expect(ready().lists.revision, 4);
      expect(ready().outcome, const AccessSaved());
    });

    test('Quem passa a administrar também passa a entrar', () async {
      await cubit.load();
      onSave(Success(access(revision: 4)));
      await cubit.include(AccessRole.admins, 'c@example.com');
      verify(
        () => repository.saveAccess(
          baseRevision: 3,
          allowed: ['a@example.com', 'b@example.com', 'c@example.com'],
          admins: ['a@example.com', 'c@example.com'],
        ),
      ).called(1);
    });

    test('Quem deixa de entrar também deixa de administrar', () async {
      when(repository.loadAccess).thenAnswer(
        (_) async =>
            Success(access(admins: ['a@example.com', 'b@example.com'])),
      );
      await cubit.load();
      onSave(Success(access(revision: 4)));
      await cubit.remove(AccessRole.allowed, 'b@example.com');
      verify(
        () => repository.saveAccess(
          baseRevision: 3,
          allowed: ['a@example.com'],
          admins: ['a@example.com'],
        ),
      ).called(1);
    });

    test('Conflito mostra a lista nova e não repete o pedido', () async {
      await cubit.load();
      onSave(
        const Err(ConflictFailure(message: 'x', code: AdminConflict.revision)),
      );
      when(repository.loadAccess)
          .thenAnswer((_) async => Success(access(revision: 5)));
      await cubit.remove(AccessRole.allowed, 'b@example.com');
      expect(ready().lists.revision, 5);
      expect(ready().outcome, const AccessConflict(reloaded: true));
      verify(
        () => repository.saveAccess(
          baseRevision: any(named: 'baseRevision'),
          allowed: any(named: 'allowed'),
          admins: any(named: 'admins'),
        ),
      ).called(1);
    });

    test('As listas só do deploy ficam para leitura', () async {
      await cubit.load();
      onSave(
        const Err(
          ConflictFailure(message: 'x', code: AdminConflict.accessFromDeploy),
        ),
      );
      await cubit.include(AccessRole.allowed, 'c@example.com');
      expect(ready().outcome, const AccessFromDeploy());
      expect(ready().readOnly, isTrue);
    });

    test('Guarda o motivo da recusa do servidor', () async {
      await cubit.load();
      onSave(
        const Err(
          RefusedFailure(
            message: 'x',
            fields: [RefusedField(key: 'allowed', code: 'self_removal')],
          ),
        ),
      );
      await cubit.remove(AccessRole.allowed, 'b@example.com');
      expect(ready().outcome, const AccessRefused('self_removal'));
    });

    test('Primeira leitura com falha', () async {
      when(repository.loadAccess)
          .thenAnswer((_) async => const Err(NetworkFailure()));
      await cubit.load();
      expect(cubit.state, const AdminAccessFailed(NetworkFailure()));
    });
  });

  group('Consumo', () {
    late AdminUsageCubit cubit;
    setUp(
      () => cubit = AdminUsageCubit(
        brapi: LoadBrapiUsage(repository),
        ai: LoadAiUsage(repository),
      ),
    );
    tearDown(() => cubit.close());

    test('Uma fonte com falha não esconde a outra', () async {
      when(() => repository.loadBrapiUsage(days: 30))
          .thenAnswer((_) async => Success(brapiUsage(1)));
      when(() => repository.loadAiUsage(days: 30))
          .thenAnswer((_) async => const Err(NetworkFailure()));
      await cubit.load();
      expect(cubit.state.brapi, UsageReady(brapiUsage(1)));
      expect(cubit.state.ai, const UsageFailed<AiUsage>(NetworkFailure()));
    });

    test('A resposta do período anterior não entra no novo', () async {
      final slow = Completer<Result<BrapiUsage>>();
      when(() => repository.loadBrapiUsage(days: 30))
          .thenAnswer((_) => slow.future);
      when(() => repository.loadBrapiUsage(days: 7))
          .thenAnswer((_) async => Success(brapiUsage(2)));
      when(() => repository.loadAiUsage(days: any(named: 'days')))
          .thenAnswer((_) async => Success(aiUsage(1)));
      final first = cubit.load();
      await cubit.select(7);
      slow.complete(Success(brapiUsage(9)));
      await first;
      expect(cubit.state.days, 7);
      expect(cubit.state.brapi, UsageReady(brapiUsage(2)));
    });
  });

  group('Histórico', () {
    late AdminHistoryCubit cubit;
    setUp(() => cubit = AdminHistoryCubit(LoadSettingsHistory(repository)));
    tearDown(() => cubit.close());

    test('Carrega de 20 em 20 até 100', () async {
      when(() => repository.loadHistory(limit: any(named: 'limit'))).thenAnswer(
        (call) async => Success(revisions(call.namedArguments[#limit]! as int)),
      );
      await cubit.load();
      AdminHistoryReady ready() => cubit.state as AdminHistoryReady;
      expect(ready().revisions, hasLength(20));
      for (final size in [40, 60, 80, 100]) {
        expect(ready().hasMore, isTrue);
        await cubit.more();
        expect(ready().revisions, hasLength(size));
      }
      expect(ready().hasMore, isFalse);
      expect(ready().capped, isTrue);
    });

    test('Falha em carregar mais mantém o que já se via', () async {
      when(() => repository.loadHistory(limit: 20))
          .thenAnswer((_) async => Success(revisions(20)));
      when(() => repository.loadHistory(limit: 40))
          .thenAnswer((_) async => const Err(NetworkFailure()));
      await cubit.load();
      await cubit.more();
      final state = cubit.state as AdminHistoryReady;
      expect(state.revisions, hasLength(20));
      expect(state.failure, const NetworkFailure());
      expect(state.hasMore, isTrue);
    });
  });
}
