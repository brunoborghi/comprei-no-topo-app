import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_access_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_history_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_settings_bloc.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_usage_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/admin_tabs.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'support/admin_fixtures.dart';

class _Health extends MockCubit<ApiHealthState> implements ApiHealthCubit {}

void main() {
  late MockAdminRepository repository;

  setUpAll(() => initializeDateFormatting('pt_BR'));

  setUp(() {
    repository = MockAdminRepository();
    when(repository.loadSettings).thenAnswer((_) async => Success(settings()));
    when(repository.loadAccess).thenAnswer((_) async => Success(access()));
    when(() => repository.loadBrapiUsage(days: any(named: 'days')))
        .thenAnswer((_) async => Success(brapiUsage(3)));
    when(() => repository.loadAiUsage(days: any(named: 'days')))
        .thenAnswer((_) async => Success(aiUsage(3)));
    when(() => repository.loadHistory(limit: any(named: 'limit')))
        .thenAnswer((_) async => Success(revisions(2)));
  });

  void onSave(Result<AdminSettings> answer) => when(
    () => repository.saveSettings(
      baseRevision: any(named: 'baseRevision'),
      changes: any(named: 'changes'),
    ),
  ).thenAnswer((_) async => answer);

  Future<void> open(
    WidgetTester tester,
    AdminTab tab, {
    Size size = const Size(1200, 6000),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final health = _Health();
    when(() => health.state)
        .thenReturn(const ApiHealthState(status: HealthLoadStatus.online));
    var at = tab;
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ApiHealthCubit>.value(value: health),
          BlocProvider(
            create: (_) => AdminSettingsBloc(
              load: LoadAdminSettings(repository),
              save: SaveAdminSettings(repository),
              onSaved: () {},
            ),
          ),
          BlocProvider(
            create: (_) => AdminAccessCubit(
              load: LoadAccessLists(repository),
              save: SaveAccessLists(repository),
              self: 'a@example.com',
            ),
          ),
          BlocProvider(
            create: (_) => AdminUsageCubit(
              brapi: LoadBrapiUsage(repository),
              ai: LoadAiUsage(repository),
            ),
          ),
          BlocProvider(
            create: (_) => AdminHistoryCubit(LoadSettingsHistory(repository)),
          ),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => AdminPanelPage(
                access: AdminAccess.allowed,
                tab: at,
                onTab: (tab) => setState(() => at = tab),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Finder row(String key) => find.byKey(ValueKey(key));
  Finder inRow(String key, String text) =>
      find.descendant(of: row(key), matching: find.textContaining(text));

  Future<void> edit(WidgetTester tester, String key, String text) async {
    await tester.tap(row(key));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), text);
    await tester.tap(find.text('Incluir alteração'));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Revisar e salvar'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(RegExp('^Salvar ')));
    await tester.pumpAndSettle();
  }

  testWidgets('Cada aba só lê o que mostra', (tester) async {
    await open(tester, AdminTab.status);
    expect(find.byType(AdminStatusCard), findsOneWidget);
    verifyZeroInteractions(repository);
    await tester.tap(find.text('Histórico'));
    await tester.pumpAndSettle();
    verify(() => repository.loadHistory(limit: 20)).called(1);
    verifyNever(repository.loadSettings);
    verifyNever(repository.loadAccess);
  });

  test('A aba do endereço', () {
    for (final tab in AdminTab.values) {
      expect(AdminTab.parse(tab.id), tab);
      expect(tab.path, '/admin?tab=${tab.id}');
    }
    expect(AdminTab.parse(null), AdminTab.status);
    expect(AdminTab.parse('outra'), AdminTab.status);
  });

  group('Configuração', () {
    testWidgets('Grupos na ordem, com valor e origem', (tester) async {
      await open(tester, AdminTab.settings);
      double top(String group) =>
          tester.getTopLeft(find.byKey(ValueKey('admin-grupo-$group'))).dy;
      final order = ['tempos', 'pregao', 'brapi', 'chaves', 'novidade'];
      for (var i = 1; i < order.length; i++) {
        expect(top(order[i - 1]), lessThan(top(order[i])));
      }
      expect(inRow('brapi.dailyBudget', '9.000 por dia'), findsOneWidget);
      expect(inRow('brapi.dailyBudget', 'Plataforma'), findsOneWidget);
      expect(inRow('brapi.quoteDailyBudget', 'Deploy'), findsOneWidget);
      expect(inRow('market.quote.openSeconds', 'Padrão'), findsOneWidget);
      // A chave que o app não conhece aparece com o nome técnico.
      expect(inRow('novidade.semNome', 'novidade.semNome'), findsOneWidget);
    });

    testWidgets('O painel mostra os limites e recusa o valor de fora', (
      tester,
    ) async {
      await open(tester, AdminTab.settings);
      await edit(tester, 'market.quote.openSeconds', '30');
      expect(find.text('Mínimo'), findsOneWidget);
      expect(find.text('Máximo'), findsOneWidget);
      expect(find.text('Use no mínimo 60 s (1 min)'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '180');
      await tester.tap(find.text('Incluir alteração'));
      await tester.pumpAndSettle();
      expect(
        inRow('market.quote.openSeconds', 'Novo: 180 s (3 min)'),
        findsOneWidget,
      );
      expect(find.text('1 alteração pendente'), findsOneWidget);
    });

    testWidgets('Trocar de aba mantém as pendentes, descartar limpa', (
      tester,
    ) async {
      await open(tester, AdminTab.settings);
      await edit(tester, 'market.quote.openSeconds', '180');
      await tester.tap(find.text('Estado'));
      await tester.pumpAndSettle();
      expect(find.text('Revisar e salvar'), findsNothing);
      await tester.tap(find.text('Configuração'));
      await tester.pumpAndSettle();
      expect(find.text('1 alteração pendente'), findsOneWidget);
      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descartar').last);
      await tester.pumpAndSettle();
      expect(find.text('Revisar e salvar'), findsNothing);
      expect(find.textContaining('Novo:'), findsNothing);
    });

    testWidgets('A revisão mostra atual e novo, e grava uma vez', (
      tester,
    ) async {
      await open(tester, AdminTab.settings);
      await edit(tester, 'market.quote.openSeconds', '180');
      onSave(Success(settings(revision: 8)));
      await tester.tap(find.text('Revisar e salvar'));
      await tester.pumpAndSettle();
      expect(find.text('Atual: 120 s (2 min)'), findsOneWidget);
      expect(find.text('Novo: 180 s (3 min)'), findsWidgets);
      await tester.tap(find.text('Salvar 1 alteração'));
      await tester.pumpAndSettle();
      final sent = verify(
        () => repository.saveSettings(
          baseRevision: 7,
          changes: captureAny(named: 'changes'),
        ),
      )..called(1);
      // Inteiro de verdade: o servidor recusa 180.0.
      expect((sent.captured.single as Map).values.single, isA<int>());
      expect(find.textContaining('Configuração salva'), findsOneWidget);
      expect(find.text('Revisar e salvar'), findsNothing);
    });

    testWidgets('Voltar ao padrão entra como pendente', (tester) async {
      await open(tester, AdminTab.settings);
      await tester.tap(row('market.quote.openSeconds'));
      await tester.pumpAndSettle();
      expect(find.text('Voltar ao padrão'), findsNothing);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await tester.tap(row('brapi.dailyBudget'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Voltar ao padrão'));
      await tester.pumpAndSettle();
      expect(
        inRow('brapi.dailyBudget', 'Novo: padrão, 12.000 por dia'),
        findsOneWidget,
      );
    });

    testWidgets('O valor recusado pelo servidor aparece na linha certa', (
      tester,
    ) async {
      await open(tester, AdminTab.settings);
      await edit(tester, 'market.quote.openSeconds', '180');
      onSave(
        const Err(
          RefusedFailure(
            message: 'x',
            fields: [
              RefusedField(
                key: 'market.quote.openSeconds',
                code: 'above_max',
                max: 150,
              ),
            ],
          ),
        ),
      );
      await save(tester);
      expect(
        inRow('market.quote.openSeconds', 'Use no máximo 150 s'),
        findsOneWidget,
      );
      expect(find.text('Use no máximo 150 s'), findsOneWidget);
      expect(find.text('1 alteração pendente'), findsOneWidget);
    });

    testWidgets('Conflito recarrega, avisa e mantém as pendentes', (
      tester,
    ) async {
      await open(tester, AdminTab.settings);
      await edit(tester, 'market.quote.openSeconds', '180');
      onSave(
        const Err(ConflictFailure(message: 'x', code: AdminConflict.revision)),
      );
      await save(tester);
      expect(find.text('A configuração mudou'), findsOneWidget);
      expect(find.text('1 alteração pendente'), findsOneWidget);
      verify(repository.loadSettings).called(2);
    });

    testWidgets('Com o deploy no comando não há edição', (tester) async {
      when(repository.loadSettings)
          .thenAnswer((_) async => Success(settings(fromDeploy: true)));
      await open(tester, AdminTab.settings);
      expect(find.text('O deploy está no comando'), findsOneWidget);
      await tester.tap(row('market.quote.openSeconds'));
      await tester.pumpAndSettle();
      expect(find.text('Incluir alteração'), findsNothing);
    });

    testWidgets('Valores que se contradizem não podem ser salvos', (
      tester,
    ) async {
      await open(tester, AdminTab.settings);
      await edit(tester, 'session.b3.close', '09:00');
      expect(
        inRow('session.b3.close', 'O fechamento precisa ser depois'),
        findsOneWidget,
      );
      await tester.tap(find.text('Revisar e salvar'));
      await tester.pumpAndSettle();
      final button = tester.widget<CntButton>(
        find.widgetWithText(CntButton, 'Salvar 1 alteração'),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('Cada tipo tem o próprio campo', (tester) async {
      final all = [
        news,
        setting(
          'market.b3Primary',
          group: 'brapi',
          type: SettingType.choice,
          value: 'brapi',
          choices: const ['brapi', 'yahoo'],
        ),
        setting(
          'session.b3.extraClosedDates',
          group: 'pregao',
          type: SettingType.list,
          value: const ['2027-12-24'],
          min: 0,
          max: 40,
        ),
        setting(
          'market.disabledAdapters',
          group: 'chaves',
          type: SettingType.list,
          value: const <String>[],
          choices: const ['focus', 'flow'],
          min: 0,
          max: 5,
        ),
        setting('x.y', group: 'chaves', type: SettingType.unknown, value: '?'),
      ];
      when(repository.loadSettings)
          .thenAnswer((_) async => Success(settings(all: all)));
      await open(tester, AdminTab.settings);
      Future<void> change(String key, Finder tap) async {
        await tester.tap(row(key));
        await tester.pumpAndSettle();
        await tester.tap(tap);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Incluir alteração'));
        await tester.pumpAndSettle();
      }

      await change('flags.newsEnabled', find.byType(CntPreferenceSwitch));
      await change('market.b3Primary', find.text('Yahoo'));
      await change('market.disabledAdapters', find.text('Boletim Focus'));
      await edit(
        tester,
        'session.b3.extraClosedDates',
        '24/12/2027\n31/12/2027',
      );
      await tester.tap(row('x.y'));
      await tester.pumpAndSettle();
      expect(find.text('Incluir alteração'), findsNothing);
      onSave(Success(settings(revision: 8, all: all)));
      await save(tester);
      verify(
        () => repository.saveSettings(
          baseRevision: 7,
          changes: {
            'flags.newsEnabled': false,
            'market.b3Primary': 'yahoo',
            'market.disabledAdapters': ['focus'],
            'session.b3.extraClosedDates': ['2027-12-24', '2027-12-31'],
          },
        ),
      ).called(1);
    });

    testWidgets('Fechar o painel com texto novo pergunta antes', (
      tester,
    ) async {
      await open(tester, AdminTab.settings);
      await tester.tap(row('market.quote.openSeconds'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), '200');
      await tester.pump();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Incluir alteração'), findsOneWidget);
      expect(find.textContaining('Novo: 200'), findsNothing);
    });
  });

  group('Acesso', () {
    void onAccess(Result<AccessLists> answer) => when(
      () => repository.saveAccess(
        baseRevision: any(named: 'baseRevision'),
        allowed: any(named: 'allowed'),
        admins: any(named: 'admins'),
      ),
    ).thenAnswer((_) async => answer);

    final allowedCard = find.byKey(const ValueKey('admin-liberados'));
    Finder inAllowed(Finder what) =>
        find.descendant(of: allowedCard, matching: what);

    testWidgets('Trava com motivo e avisa sobre prazo e banco', (tester) async {
      await open(tester, AdminTab.access);
      expect(
        inAllowed(find.textContaining('Definido no deploy')),
        findsOneWidget,
      );
      expect(inAllowed(find.textContaining('É o seu e-mail')), findsOneWidget);
      // Só b@example.com pode sair.
      expect(find.byType(CntIconButton), findsOneWidget);
      expect(find.byTooltip('Retirar b@example.com'), findsOneWidget);
      expect(find.textContaining('até 1 minuto'), findsOneWidget);
      expect(find.textContaining('até 1 hora'), findsOneWidget);
      expect(find.textContaining('regras do banco'), findsOneWidget);
    });

    testWidgets('Recusa o e-mail malformado e limpa o campo ao incluir', (
      tester,
    ) async {
      await open(tester, AdminTab.access);
      final field = inAllowed(find.byType(EditableText));
      await tester.enterText(field, 'sem arroba');
      await tester.tap(inAllowed(find.text('Incluir')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Informe um e-mail completo'), findsOneWidget);
      onAccess(
        Success(
          access(
            revision: 4,
            allowed: ['a@example.com', 'b@example.com', 'c@example.com'],
          ),
        ),
      );
      await tester.enterText(field, 'C@example.com');
      await tester.tap(inAllowed(find.text('Incluir')));
      await tester.pumpAndSettle();
      expect(find.text('c@example.com'), findsOneWidget);
      expect(tester.widget<EditableText>(field).controller.text, isEmpty);
      expect(find.text('Acesso atualizado.'), findsOneWidget);
    });

    testWidgets('Retirar pede confirmação', (tester) async {
      await open(tester, AdminTab.access);
      onAccess(Success(access(revision: 4, allowed: ['a@example.com'])));
      await tester.tap(find.byTooltip('Retirar b@example.com'));
      await tester.pumpAndSettle();
      verifyNever(
        () => repository.saveAccess(
          baseRevision: any(named: 'baseRevision'),
          allowed: any(named: 'allowed'),
          admins: any(named: 'admins'),
        ),
      );
      await tester.tap(find.text('Retirar'));
      await tester.pumpAndSettle();
      expect(find.text('b@example.com'), findsNothing);
    });

    testWidgets('As duas recusas por conflito dizem coisas diferentes', (
      tester,
    ) async {
      await open(tester, AdminTab.access);
      Future<void> remove() async {
        await tester.tap(find.byTooltip('Retirar b@example.com'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Retirar'));
        await tester.pumpAndSettle();
      }

      onAccess(
        const Err(ConflictFailure(message: 'x', code: AdminConflict.revision)),
      );
      await remove();
      expect(find.textContaining('As listas mudaram antes'), findsOneWidget);
      onAccess(
        const Err(
          ConflictFailure(message: 'x', code: AdminConflict.accessFromDeploy),
        ),
      );
      await remove();
      expect(find.text('O deploy está no comando'), findsOneWidget);
      expect(find.byTooltip('Retirar b@example.com'), findsNothing);
      expect(find.text('Incluir'), findsNothing);
    });
  });

  group('Consumo', () {
    Future<void> usage(WidgetTester tester, int days, {bool bare = false}) {
      when(() => repository.loadBrapiUsage(days: any(named: 'days')))
          .thenAnswer((_) async => Success(brapiUsage(days, detailed: !bare)));
      when(() => repository.loadAiUsage(days: any(named: 'days')))
          .thenAnswer((_) async => Success(aiUsage(days)));
      return open(tester, AdminTab.usage);
    }

    testWidgets('Sem dias, diz que não há registro', (tester) async {
      await usage(tester, 0);
      expect(find.text('Nenhuma requisição registrada'), findsOneWidget);
      expect(find.text('Nenhuma chamada no período'), findsOneWidget);
      expect(find.byType(CntChartFrame), findsNothing);
    });

    testWidgets('Com um dia, diz que o registro começa nele', (tester) async {
      await usage(tester, 1);
      expect(
        find.textContaining('O registro por dia começa neste dia'),
        findsNWidgets(2),
      );
      expect(find.textContaining('UTC'), findsNWidgets(2));
    });

    testWidgets('Com 90 dias, a tabela abre o resto a pedido', (tester) async {
      await usage(tester, 90);
      expect(find.byType(CntChartFrame), findsNWidgets(2));
      expect(find.text('01/01/2027'), findsNothing);
      await tester.tap(find.text('Mostrar os 90 dias').first);
      await tester.pumpAndSettle();
      expect(find.text('01/01/2027'), findsOneWidget);
    });

    testWidgets('O dia sem quebra por classe não vira zero', (tester) async {
      await usage(tester, 1, bare: true);
      // Uma por classe e a pausa, na linha do dia, e a série do gráfico.
      expect(find.text('Sem detalhe'), findsAtLeastNWidgets(6));
      final series = tester
          .widget<CntChartFrame>(find.byType(CntChartFrame).first)
          .series;
      expect(series.last.label, 'Sem detalhe');
      // Classe que nenhum dia informa não entra na legenda como zero.
      expect(series.map((item) => item.label), ['Sem detalhe']);
      expect(series.last.hatched, isTrue);
    });

    testWidgets('O período pede de novo', (tester) async {
      await usage(tester, 3);
      await tester.tap(find.text('90 dias'));
      await tester.pumpAndSettle();
      verify(() => repository.loadBrapiUsage(days: 90)).called(1);
      verify(() => repository.loadAiUsage(days: 90)).called(1);
    });

    testWidgets('A linha da tabela é uma frase para o leitor de tela', (
      tester,
    ) async {
      final handle = SemanticsBinding.instance.ensureSemantics();
      await usage(tester, 1);
      expect(
        find.bySemanticsLabel(RegExp('01/01/2027, Enviadas 18, Cotação 10')),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('Histórico', () {
    testWidgets('Quem, quando, de que valor para qual', (tester) async {
      await open(tester, AdminTab.history);
      expect(find.textContaining('a@example.com'), findsNWidgets(2));
      expect(
        find.textContaining(
          'de sem valor da plataforma para 180 s (3 min)',
          findRichText: true,
        ),
        findsNWidgets(2),
      );
      expect(find.text('Carregar mais'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Revisão 2')).dy,
        lessThan(tester.getTopLeft(find.text('Revisão 1')).dy),
      );
    });

    testWidgets('Vazio', (tester) async {
      when(() => repository.loadHistory(limit: any(named: 'limit')))
          .thenAnswer((_) async => const Success([]));
      await open(tester, AdminTab.history);
      expect(find.text('Nenhuma alteração'), findsOneWidget);
    });
  });

  testWidgets('Toda aba com leitura mostra a falha e tenta de novo', (
    tester,
  ) async {
    const failed = NetworkFailure();
    when(repository.loadSettings).thenAnswer((_) async => const Err(failed));
    when(repository.loadAccess).thenAnswer((_) async => const Err(failed));
    when(() => repository.loadBrapiUsage(days: any(named: 'days')))
        .thenAnswer((_) async => const Err(failed));
    when(() => repository.loadAiUsage(days: any(named: 'days')))
        .thenAnswer((_) async => const Err(failed));
    when(() => repository.loadHistory(limit: any(named: 'limit')))
        .thenAnswer((_) async => const Err(failed));
    for (final (tab, count) in [
      (AdminTab.settings, 1),
      (AdminTab.access, 1),
      (AdminTab.usage, 2),
      (AdminTab.history, 1),
    ]) {
      await open(tester, tab);
      expect(find.text('Tentar de novo'), findsNWidgets(count), reason: tab.id);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
