import 'dart:async';

import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/notifications/push_service.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/notices_bloc.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/push_cubit.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/widgets/notices_inbox.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/widgets/push_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'notices_support.dart';

void main() {
  late FakeNotices repository;
  late NoticesBloc bloc;
  late List<CntPathTarget> opened;

  setUp(() {
    repository = FakeNotices();
    opened = [];
  });

  Future<void> open(
    WidgetTester tester, {
    double width = 1440,
    bool dark = false,
    bool playful = false,
    List<NoticeEntity>? notices,
  }) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    bloc = repository.bloc()..add(const NoticesRequested('dono'));
    // A assinatura nasce no relógio do teste: esperar o fim dela trava.
    addTearDown(() => unawaited(bloc.close()));
    await tester.pump();
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: CntPathOpener(
          onOpen: opened.add,
          child: CntVoice(
            playful: playful,
            child: MaterialApp(
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showNoticesInbox(context),
                    child: const Text('abrir'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (notices != null) repository.send('dono', notices);
    await tester.pump();
    await tester.tap(find.text('abrir'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  for (final dark in [false, true]) {
    for (final width in [375.0, 1024.0, 1440.0]) {
      testWidgets('lista, lê e apaga em $width dark=$dark', (tester) async {
        final list = [notice('1'), notice('2', ticker: null)];
        await open(tester, width: width, dark: dark, notices: list);
        expect(tester.takeException(), isNull);
        expect(find.text('Aviso 1'), findsOneWidget);
        await tester.tap(find.text('Marcar todos como lidos'));
        await tester.pump();
        await tester.tap(find.byTooltip('Apagar aviso: Aviso 2'));
        await tester.pump();
        expect(repository.read, [
          ['1', '2'],
        ]);
        expect(repository.deleted, ['2']);
        // Sem ativo, o toque só marca como lido.
        await tester.tap(find.text('Aviso 2'));
        await tester.pumpAndSettle();
        expect(repository.read.last, ['2']);
        expect(opened, isEmpty);
        expect(find.text('Aviso 1'), findsOneWidget);
        await tester.tap(find.text('Aviso 1'));
        await tester.pumpAndSettle();
        expect(repository.read.last, ['1']);
        expect(opened, [const CntPathTarget.asset('CNTA3')]);
        expect(find.text('Aviso 1'), findsNothing);
      });
    }
  }

  testWidgets('tudo lido não oferece marcar', (tester) async {
    await open(tester, notices: [notice('1', read: true)]);
    expect(find.text('Marcar todos como lidos'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Não lido')), findsNothing);
  });

  testWidgets('falha, tenta de novo e chega ao vazio', (tester) async {
    await open(tester);
    repository.streams['dono']!.add(const Err(FakeNotices.failure));
    await tester.pumpAndSettle();
    expect(find.textContaining('os avisos'), findsWidgets);
    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();

    repository.send('dono', const []);
    await tester.pumpAndSettle();
    expect(find.text('Nenhum aviso.'), findsOneWidget);
  });

  testWidgets('o vazio descontraído', (tester) async {
    await open(tester, playful: true, notices: const []);
    await tester.pumpAndSettle();
    expect(find.text('Nenhum aviso. Aproveite o silêncio.'), findsOneWidget);
  });

  test('o dia do aviso', () {
    final now = DateTime(2027, 1, 1, 0, 5);
    expect(NoticesInbox.dayLabel(DateTime(2027), now), 'Hoje');
    expect(NoticesInbox.dayLabel(DateTime(2026, 12, 31, 23, 59), now), 'Ontem');
    expect(NoticesInbox.dayLabel(DateTime(2026, 12, 30), now), '30/12/2026');
  });

  group('notificações do aparelho', () {
    Future<PushCubit> card(
      WidgetTester tester,
      FakePush push, [
      FakeDevices? devices,
    ]) async {
      final cubit = pushCubit(push, devices ?? FakeDevices());
      addTearDown(cubit.close);
      await cubit.sessionStarted('dono');
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: const Scaffold(body: PushCard()),
          ),
        ),
      );
      return cubit;
    }

    testWidgets('só o toque pede a permissão', (tester) async {
      final push = FakePush();
      await card(tester, push);
      expect(push.calls, isEmpty);
      await tester.tap(find.text('Ativar notificações'));
      await tester.pumpAndSettle();
      expect(push.calls, ['request', 'token']);
      expect(find.text('Desativar'), findsOneWidget);
    });

    testWidgets('bloqueada ensina o caminho de cada sistema', (tester) async {
      for (final (web, where) in [(true, 'navegador'), (false, 'Android')]) {
        final push = FakePush(now: PushPermission.denied)..isWeb = web;
        await card(tester, push);
        expect(find.textContaining('configurações do $where'), findsOneWidget);
        expect(find.text('Ativar notificações'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('sem suporte aponta a caixa de avisos', (tester) async {
      await card(tester, FakePush(supported: false));
      expect(find.textContaining('ficam em Avisos'), findsOneWidget);
      expect(find.text('Ativar notificações'), findsNothing);
    });
  });
}
