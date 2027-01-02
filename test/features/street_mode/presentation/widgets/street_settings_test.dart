import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_repository.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/services/network_fingerprint.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_points.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../street_fixture.dart';

/// A conta em memória. A hora do servidor é [now].
class _Repository implements StreetRepository {
  _Repository(this.data);
  StreetAccount data;
  var fails = false;
  DateTime now = DateTime.utc(2027, 1, 1, 12);
  final writes = <String>[];

  Future<Result<StreetAccount>> _put(String name, StreetAccount next) async {
    writes.add(name);
    return Success(data = next);
  }

  @override
  StreetAccount? copy(String ownerId) => null;
  @override
  Future<Result<StreetAccount>> load(String ownerId) async =>
      fails ? const Err(FirestoreFailure(message: 'x')) : Success(data);
  @override
  Future<Result<DateTime>> serverTime(String ownerId) async => Success(now);
  @override
  Future<Result<StreetAccount>> enable(
    String ownerId,
    StreetAccount account, {
    required String salt,
    NetworkMark? mark,
    String? label,
  }) => _put(
    'enable:$label',
    StreetAccount(
      settings: StreetSettings(enabled: true, salt: salt),
      networks: [
        ...account.networks,
        if (mark != null)
          TrustedNetwork(
            id: 'nova',
            label: label!,
            nameHash: mark.nameHash,
            points: [mark.pointHash],
          ),
      ],
    ),
  );
  @override
  Future<Result<StreetAccount>> disable(String o, StreetAccount account) =>
      _put('disable', account.disabled());
  @override
  Future<Result<StreetAccount>> requestDisable(String o, StreetAccount a) =>
      _put('requestDisable', a.withPending(StreetRequest.disable(at: now)));
  @override
  Future<Result<StreetAccount>> requestNetwork(
    String ownerId,
    StreetAccount account, {
    required NetworkMark mark,
    required String label,
    String? networkId,
  }) => _put(
    'requestNetwork:$label:$networkId',
    account.withPending(
      StreetRequest.network(
        at: now,
        mark: mark,
        label: label,
        networkId: networkId,
      ),
    ),
  );
  @override
  Future<Result<StreetAccount>> confirm(String o, StreetAccount account) =>
      _put('confirm', account.confirmed('nova'));
  @override
  Future<Result<StreetAccount>> cancelRequest(String o, StreetAccount a) =>
      _put('cancel', a.withPending(null));
  @override
  Future<Result<StreetAccount>> rename(
    String o,
    StreetAccount a,
    String id,
    String label,
  ) => _put(
    'rename:$label',
    a.withNetwork(a.network(id)!.copyWith(label: label)),
  );
  @override
  Future<Result<StreetAccount>> removeNetwork(
    String o,
    StreetAccount a,
    String id,
  ) => _put(
    'remove:$id',
    a.withNetworks([...a.networks.where((n) => n.id != id)]),
  );
  @override
  Future<Result<StreetAccount>> renamePoint(
    String o,
    StreetAccount a,
    String id,
    String hash,
    String label,
  ) => _put(
    'renamePoint:$id:$label',
    a.withNetwork(a.network(id)!.withPointLabel(hash, label)),
  );
  @override
  Future<Result<StreetAccount>> removePoint(
    String o,
    StreetAccount a,
    String id,
    String hash,
  ) {
    final network = a.network(id)!;
    return _put(
      'removePoint:$id',
      a.withNetwork(
        network.copyWith(points: [...network.points]..remove(hash)),
      ),
    );
  }
}

class _Reader implements NetworkReader {
  NetworkReading now = reading();
  var grants = true;
  var reads = 0, asks = 0;
  final system = StreamController<void>.broadcast(sync: true);

  @override
  Stream<void> get changes => system.stream;
  @override
  Future<Result<NetworkReading>> read() async {
    reads++;
    return Success(now);
  }

  @override
  Future<Result<bool>> requestPermission() async {
    asks++;
    if (grants) now = reading();
    return Success(grants);
  }
}

class _Gate implements UnlockGate {
  UnlockAvailability available = UnlockAvailability.ready;
  UnlockOutcome outcome = UnlockOutcome.ok;
  var prompts = 0;

  @override
  Future<Result<UnlockAvailability>> availability() async => Success(available);
  @override
  Future<Result<UnlockOutcome>> unlock(String reason) async {
    prompts++;
    return Success(outcome);
  }
}

class _Passkey extends _Gate implements PasskeyEnrollment {
  _Passkey() {
    available = UnlockAvailability.noneEnrolled;
  }
  UnlockOutcome created = UnlockOutcome.ok;

  @override
  Future<Result<UnlockOutcome>> create() async {
    if (created == UnlockOutcome.ok) available = UnlockAvailability.ready;
    return Success(created);
  }

  @override
  Future<Result<void>> remove() async {
    available = UnlockAvailability.noneEnrolled;
    return const Success(null);
  }
}

void main() {
  late _Repository repository;
  late _Reader reader;
  late _Gate gate;
  late StreetCubit cubit;
  late bool renames;

  setUp(() {
    renames = true;
    repository = _Repository(account());
    reader = _Reader();
    gate = _Gate();
  });

  Future<void> open(
    WidgetTester tester, {
    StreetPlatform platform = StreetPlatform.android,
    bool unlocked = false,
    bool dark = true,
    bool naming = false,
    Size size = const Size(460, 900),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    cubit = StreetCubit(repository, reader, gate, platform);
    addTearDown(cubit.close);
    await cubit.sessionStarted('A');
    if (unlocked) await cubit.unlock();
    gate.prompts = 0;
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: StreetSettingsPanel(
                platform: platform,
                reader: reader,
                gate: gate,
                onRenamePoint: naming
                    ? (id, hash, label) async {
                        final saved = await repository.renamePoint(
                          'A',
                          repository.data,
                          id,
                          hash,
                          label,
                        );
                        await cubit.retry();
                        return renames ? saved : const Err(NetworkFailure());
                      }
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  bool isOn(WidgetTester tester) => tester
      .widget<CntPreferenceSwitch>(find.byType(CntPreferenceSwitch))
      .value;

  Future<void> menu(WidgetTester tester, String action) async {
    await tester.tap(find.byTooltip('Ações de Casa'));
    await tester.pumpAndSettle();
    await tap(tester, action);
  }

  const outside = 'Você está fora de uma rede segura';
  final newPoint = reading(point: otherPoint);
  const denied = NetworkReading(
    name: null,
    point: null,
    allowed: false,
    locationOn: true,
  );

  group('lista e estado', () {
    testWidgets('em casa: estado, rede, pontos e a frase das faixas', (
      tester,
    ) async {
      await open(tester);
      expect(isOn(tester), isTrue);
      expect(find.text('Você está em: Casa'), findsOneWidget);
      expect(find.text('1 ponto de acesso'), findsOneWidget);
      expect(
        find.text(
          'Se o seu roteador tem um nome para cada faixa, cadastre as duas.',
        ),
        findsOneWidget,
      );
      expect(find.text('Cadastrar esta rede'), findsNothing);
      // O nome do Wi-Fi nunca aparece.
      expect(find.textContaining(homeName), findsNothing);
    });

    testWidgets('renomear é imediato e não aceita apelido vazio', (
      tester,
    ) async {
      await open(tester);
      await menu(tester, 'Renomear');
      await tester.enterText(find.byType(EditableText), '  ');
      await tap(tester, 'Salvar');
      expect(find.text('Escreva um apelido, como Casa.'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Apartamento');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(repository.writes, ['rename:Apartamento']);
      expect(find.text('Você está em: Apartamento'), findsOneWidget);
      expect(gate.prompts, 0);
    });

    testWidgets('remover pergunta, avisa do bloqueio e não espera', (
      tester,
    ) async {
      await open(tester);
      await menu(tester, 'Remover');
      expect(find.textContaining('o app bloqueia agora'), findsOneWidget);
      await tap(tester, 'Cancelar');
      expect(repository.writes, isEmpty);
      await menu(tester, 'Remover');
      await tap(tester, 'Remover');
      expect(repository.writes, ['remove:casa']);
      expect(gate.prompts, 0);
      expect(find.text('Nenhuma rede cadastrada.'), findsOneWidget);
      expect(find.text(outside), findsOneWidget);
    });

    testWidgets('a conta que não foi lida oferece nova tentativa', (
      tester,
    ) async {
      repository.fails = true;
      await open(tester);
      expect(find.byType(CntPreferenceSwitch), findsNothing);
      repository.fails = false;
      await tap(tester, 'Tentar de novo');
      expect(find.text('Você está em: Casa'), findsOneWidget);
    });
  });

  group('pontos de acesso', () {
    const here = 'Você está neste ponto';
    final second = NetworkFingerprint.mark(salt, newPoint)!.pointHash;
    setUp(() {
      repository.data = account(
        networks: [
          TrustedNetwork(
            id: 'casa',
            label: 'Casa',
            nameHash: homeMark.nameHash,
            points: [homeMark.pointHash, second],
            pointLabels: {second: 'Sala'},
          ),
        ],
      );
    });

    Future<void> point(WidgetTester tester, String name, String action) async {
      await tester.tap(find.byTooltip('Ações de $name em Casa'));
      await tester.pumpAndSettle();
      await tap(tester, action);
    }

    testWidgets('a rede abre a lista, com nome, número e o ponto atual', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, naming: true);
      expect(find.text('2 pontos de acesso'), findsOneWidget);
      expect(find.text('Pontos de acesso'), findsNothing);
      await tap(tester, 'Casa');
      expect(find.text('Pontos de acesso'), findsOneWidget);
      expect(find.bySemanticsLabel('Ponto 1\n$here'), findsOneWidget);
      expect(find.text('Sala'), findsOneWidget);
      expect(find.text('Ponto 2'), findsNothing);
      // Nem o identificador nem o hash aparecem.
      expect(find.textContaining(homePoint), findsNothing);
      expect(find.textContaining(homeMark.pointHash), findsNothing);
      semantics.dispose();
    });

    testWidgets('trocar de ponto na mesma rede muda a marca', (tester) async {
      await open(tester);
      await tap(tester, 'Casa');
      final mark = find.text(here);
      expect(
        tester.getCenter(mark).dy,
        lessThan(tester.getCenter(find.text('Sala')).dy),
      );
      reader.now = newPoint;
      reader.system.add(null);
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(mark).dy,
        greaterThan(tester.getCenter(find.text('Sala')).dy),
      );
    });

    testWidgets('renomear é imediato, e em branco volta ao número', (
      tester,
    ) async {
      await open(tester, naming: true);
      await tap(tester, 'Casa');
      await point(tester, 'Sala', 'Renomear');
      expect(find.text('Em branco, fica Ponto 2.'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), ' Quarto ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(repository.writes, ['renamePoint:casa:Quarto']);
      expect(find.text('Quarto'), findsOneWidget);
      await point(tester, 'Quarto', 'Renomear');
      await tester.enterText(find.byType(EditableText), '');
      await tap(tester, 'Salvar');
      expect(find.text('Ponto 2'), findsOneWidget);
      expect(gate.prompts, 0);
    });

    testWidgets('o campo aceita até 40 letras', (tester) async {
      await open(tester, naming: true);
      await tap(tester, 'Casa');
      await point(tester, 'Ponto 1', 'Renomear');
      await tester.enterText(find.byType(EditableText), 'a' * 60);
      await tap(tester, 'Salvar');
      expect(repository.writes, ['renamePoint:casa:${'a' * 40}']);
    });

    testWidgets('remover pergunta, é imediato e renumera', (tester) async {
      reader.now = newPoint;
      await open(tester, naming: true);
      await tap(tester, 'Casa');
      await point(tester, 'Ponto 1', 'Remover');
      expect(find.text('Remover Ponto 1?'), findsOneWidget);
      expect(find.textContaining('abrir só com biometria'), findsOneWidget);
      await tap(tester, 'Cancelar');
      expect(repository.writes, isEmpty);
      await point(tester, 'Ponto 1', 'Remover');
      await tap(tester, 'Remover');
      expect(repository.writes, ['removePoint:casa']);
      expect(gate.prompts, 0);
      // Ficou um ponto só.
      expect(
        find.text('Para tirar o último ponto, remova a rede.'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Ações de Sala em Casa'));
      await tester.pumpAndSettle();
      expect(find.text('Renomear'), findsOneWidget);
      expect(find.text('Remover'), findsNothing);
    });

    testWidgets('remover o ponto atual avisa do bloqueio', (tester) async {
      await open(tester);
      await tap(tester, 'Casa');
      await point(tester, 'Ponto 1', 'Remover');
      expect(find.textContaining('o app bloqueia agora'), findsOneWidget);
      await tap(tester, 'Remover');
      expect(find.text(outside), findsOneWidget);
      expect(find.text(here), findsNothing);
    });

    testWidgets('sem a ligação de renomear, não a oferece', (tester) async {
      repository.data = account();
      await open(tester);
      await tap(tester, 'Casa');
      expect(find.text('Ponto 1'), findsOneWidget);
      expect(find.byTooltip('Ações de Ponto 1 em Casa'), findsNothing);
    });

    testWidgets('teclado: abre a rede e o menu do ponto', (tester) async {
      await open(tester, naming: true);
      Future<void> until(String label) async {
        for (var i = 0; i < 12; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          final at = FocusManager.instance.primaryFocus!.context!;
          final target = find.byElementPredicate((e) => e == at);
          final named = label.startsWith('Ações')
              ? find.ancestor(of: target, matching: find.byTooltip(label))
              : find.descendant(of: target, matching: find.text(label));
          if (named.evaluate().isNotEmpty) return;
        }
        fail('o foco não chega a "$label"');
      }

      await until('Casa');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Sala'), findsOneWidget);
      await until('Ações de Sala em Casa');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Renomear'), findsOneWidget);
    });

    Future<void> confirm(WidgetTester tester, String network) async {
      reader.now = network == 'casa'
          ? reading(point: '0a:00:00:00:00:03')
          : awayReading;
      await open(tester, unlocked: true, naming: true);
      await tap(
        tester,
        network == 'casa'
            ? 'Incluir este ponto em Casa'
            : 'Cadastrar esta rede',
      );
      if (network != 'casa') {
        // Na rua, o nome do ponto só é pedido na confirmação.
        expect(find.text('Nome deste ponto'), findsNothing);
        await tester.enterText(find.byType(EditableText), 'Trabalho');
        await tap(tester, 'Pedir cadastro');
      }
      repository.now = repository.now.add(const Duration(hours: 1));
      await cubit.returnedToScreen();
      await tester.pump(const Duration(seconds: 1));
      await tap(tester, 'Confirmar');
    }

    testWidgets('confirmar um ponto pede o nome, depois da biometria', (
      tester,
    ) async {
      await confirm(tester, 'casa');
      expect(gate.prompts, 2);
      expect(repository.writes.last, 'confirm');
      expect(find.textContaining('O ponto entrou em Casa'), findsOneWidget);
      expect(find.text('Em branco, fica Ponto 3.'), findsOneWidget);
      tester.testTextInput.enterText('Varanda');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(repository.writes.last, 'renamePoint:casa:Varanda');
      expect(find.byType(EditableText), findsNothing);
      expect(find.text('3 pontos de acesso'), findsOneWidget);
    });

    testWidgets('confirmar uma rede pede o nome, que pode ficar em branco', (
      tester,
    ) async {
      await confirm(tester, 'nova');
      expect(find.text('Em branco, fica Ponto 1.'), findsOneWidget);
      await tap(tester, 'Salvar nome');
      expect(repository.writes.last, 'confirm');
      expect(find.byType(EditableText), findsNothing);
      expect(find.text('Você está em: Trabalho'), findsOneWidget);
    });

    testWidgets('confirmar o desligamento não pede nome', (tester) async {
      reader.now = awayReading;
      await open(tester, unlocked: true, naming: true);
      await tap(tester, 'Modo rua');
      repository.now = repository.now.add(const Duration(hours: 1));
      await cubit.returnedToScreen();
      await tester.pump(const Duration(seconds: 1));
      await tap(tester, 'Confirmar');
      expect(repository.writes.last, 'confirm');
      expect(find.byType(EditableText), findsNothing);
    });

    testWidgets('na primeira ativação, o nome vem junto do apelido', (
      tester,
    ) async {
      repository.data = StreetAccount();
      await open(tester, naming: true);
      await tap(tester, 'Modo rua');
      expect(find.byType(EditableText), findsNWidgets(2));
      await tester.enterText(find.byType(EditableText).first, 'Casa');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(repository.writes, isEmpty);
      tester.testTextInput.enterText('Sala');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(repository.writes, ['enable:Casa', 'renamePoint:nova:Sala']);
      expect(gate.prompts, 1);
      await tap(tester, 'Casa');
      expect(find.text('Sala'), findsOneWidget);
    });

    testWidgets('o nome que não salva não desfaz o cadastro', (tester) async {
      repository.data = StreetAccount();
      renames = false;
      await open(tester, naming: true);
      await tap(tester, 'Modo rua');
      await tester.enterText(find.byType(EditableText).first, 'Casa');
      await tester.enterText(find.byType(EditableText).last, 'Sala');
      await tap(tester, 'Ligar modo rua');
      expect(isOn(tester), isTrue);
      expect(find.textContaining('o nome não foi salvo'), findsOneWidget);
    });

    for (final (size, scale) in const [
      (Size(320, 800), 2.0),
      (Size(390, 844), 1.0),
      (Size(768, 1024), 1.3),
      (Size(1440, 900), 1.0),
    ]) {
      for (final dark in [true, false]) {
        testWidgets('a lista cabe em ${size.width.toInt()} a $scale, '
            '${dark ? 'escuro' : 'claro'}', (tester) async {
          await open(
            tester,
            naming: true,
            dark: dark,
            size: size,
            scale: scale,
          );
          await tap(tester, 'Casa');
          expect(find.text(here), findsOneWidget);
          expect(tester.takeException(), isNull);
          // Pela cor de cada texto: em nomes curtos, a amostragem de pixels do
          // textContrastGuideline acha a borda suavizada da letra, não a tinta.
          final texts = find.descendant(
            of: find.byType(StreetPoints),
            matching: find.byType(RichText),
          );
          final colors = tester.element(find.byType(StreetPoints)).cnt;
          final checked = <String>{};
          for (final text in tester.widgetList<RichText>(texts)) {
            final ink = text.text.style!.color!;
            expect(ink.a, 1);
            for (final ground in [colors.canvas, colors.card]) {
              expect(
                _contrast(ink, ground),
                greaterThanOrEqualTo(4.5),
                reason: text.text.toPlainText(),
              );
            }
            checked.add(text.text.toPlainText());
          }
          expect(checked, containsAll(['Ponto 1', 'Sala', here]));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        });
      }
    }
  });

  group('ligar', () {
    setUp(() => repository.data = StreetAccount());

    testWidgets('explica, pede a permissão, o apelido e a biometria', (
      tester,
    ) async {
      reader.now = denied;
      await open(tester);
      expect(reader.reads, 0, reason: 'desligado, a aba não lê a rede');
      expect(find.text('Redes seguras'), findsNothing);
      await tap(tester, 'Modo rua');
      expect(find.text('Por que a localização'), findsOneWidget);
      expect(reader.asks, 0);
      await tap(tester, 'Continuar');
      expect(reader.asks, 1);
      expect(find.text('Por que a localização'), findsNothing);
      await tap(tester, 'Ligar modo rua');
      expect(find.text('Escreva um apelido, como Casa.'), findsOneWidget);
      expect(gate.prompts, 0);
      await tester.enterText(find.byType(EditableText), 'Casa');
      await tap(tester, 'Ligar modo rua');
      expect(gate.prompts, 1);
      expect(repository.writes, ['enable:Casa']);
      expect(isOn(tester), isTrue);
      expect(find.text('Você está em: Casa'), findsOneWidget);
      expect(find.byType(EditableText), findsNothing);
    });

    testWidgets('permissão negada: continua desligado e diz o que falta', (
      tester,
    ) async {
      reader
        ..now = denied
        ..grants = false;
      await open(tester);
      await tap(tester, 'Modo rua');
      await tap(tester, 'Continuar');
      expect(isOn(tester), isFalse);
      expect(
        find.textContaining('O modo rua continua desligado'),
        findsOneWidget,
      );
      expect(repository.writes, isEmpty);
    });

    testWidgets('com a permissão já dada, não a explica de novo', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, 'Modo rua');
      expect(find.text('Por que a localização'), findsNothing);
      expect(find.byType(EditableText), findsOneWidget);
      await tap(tester, 'Agora não');
      expect(find.byType(EditableText), findsNothing);
      expect(isOn(tester), isFalse);
    });

    testWidgets('com redes na conta, só a biometria', (tester) async {
      repository.data = account(enabled: false);
      await open(tester);
      await tap(tester, 'Modo rua');
      expect(gate.prompts, 1);
      expect(repository.writes, ['enable:null']);
    });

    testWidgets('biometria cancelada não liga nem mostra erro', (tester) async {
      gate.outcome = UnlockOutcome.canceled;
      await open(tester);
      await tap(tester, 'Modo rua');
      await tester.enterText(find.byType(EditableText), 'Casa');
      await tap(tester, 'Ligar modo rua');
      expect(isOn(tester), isFalse);
      expect(find.text('Verificação cancelada.'), findsNothing);
      // O apelido digitado continua lá.
      expect(find.text('Casa'), findsWidgets);
    });

    for (final (name, prepare, message) in [
      (
        'sem biometria cadastrada',
        () => gate.available = UnlockAvailability.noneEnrolled,
        'Cadastre a biometria',
      ),
      (
        'sem sensor forte',
        () => gate.available = UnlockAvailability.noHardware,
        'não tem a biometria',
      ),
      (
        'localização desligada',
        () => reader.now = reading(name: null, point: null, locationOn: false),
        'Ligue a localização',
      ),
      (
        'sem Wi-Fi',
        () => reader.now = reading(name: null, point: null),
        'Conecte-se ao Wi-Fi',
      ),
    ]) {
      testWidgets('$name: diz o que falta', (tester) async {
        prepare();
        await open(tester);
        await tap(tester, 'Modo rua');
        expect(find.textContaining(message), findsOneWidget);
        expect(isOn(tester), isFalse);
        expect(repository.writes, isEmpty);
      });
    }
  });

  group('afrouxar', () {
    testWidgets('em casa, desliga depois da biometria', (tester) async {
      await open(tester);
      await tap(tester, 'Modo rua');
      expect(gate.prompts, 1);
      expect(repository.writes, ['disable']);
      expect(isOn(tester), isFalse);
    });

    testWidgets('na rua, desligar vira pedido, espera e pede biometria outra '
        'vez', (tester) async {
      reader.now = awayReading;
      await open(tester, unlocked: true);
      await tap(tester, 'Modo rua');
      expect(repository.writes, ['requestDisable']);
      expect(isOn(tester), isTrue);
      expect(find.textContaining('Pronto em '), findsOneWidget);
      expect(find.text('Confirmar'), findsNothing);

      repository.now = repository.now.add(const Duration(hours: 1));
      await cubit.returnedToScreen();
      await tester.pump(const Duration(seconds: 1));
      await tap(tester, 'Confirmar');
      expect(gate.prompts, 2);
      expect(repository.writes.last, 'confirm');
      expect(isOn(tester), isFalse);
      expect(find.text('Pedido pendente'), findsNothing);
    });

    testWidgets('cadastrar esta rede: apelido, biometria e pedido', (
      tester,
    ) async {
      reader.now = awayReading;
      await open(tester, unlocked: true);
      expect(find.text(outside), findsOneWidget);
      await tap(tester, 'Cadastrar esta rede');
      await tester.enterText(find.byType(EditableText), 'Trabalho');
      await tap(tester, 'Pedir cadastro');
      expect(gate.prompts, 1);
      expect(repository.writes, ['requestNetwork:Trabalho:null']);
      expect(find.text('Cadastrar a rede Trabalho'), findsOneWidget);
      // A rede ainda não entrou na lista.
      expect(find.text(outside), findsOneWidget);
      await tap(tester, 'Cancelar');
      expect(repository.writes.last, 'cancel');
      expect(find.text('Pedido pendente'), findsNothing);
    });

    testWidgets('incluir este ponto não pede apelido', (tester) async {
      reader.now = newPoint;
      await open(tester, unlocked: true);
      await tap(tester, 'Incluir este ponto em Casa');
      expect(repository.writes, ['requestNetwork:Casa:casa']);
      expect(find.text('Incluir um ponto em Casa'), findsOneWidget);
    });

    testWidgets('um pedido novo pergunta antes de apagar o atual', (
      tester,
    ) async {
      reader.now = awayReading;
      await open(tester, unlocked: true);
      await tap(tester, 'Modo rua');
      await tap(tester, 'Modo rua');
      expect(find.text('Substituir o pedido pendente?'), findsOneWidget);
      await tester.tap(find.text('Cancelar').last);
      await tester.pumpAndSettle();
      expect(repository.writes, ['requestDisable']);
      expect(gate.prompts, 1);
    });

    testWidgets('no limite de redes, diz para remover uma', (tester) async {
      reader.now = awayReading;
      repository.data = account(
        networks: [
          for (var i = 0; i < StreetAccount.maxNetworks; i++)
            TrustedNetwork(
              id: '$i',
              label: 'Rede $i',
              nameHash: homeMark.nameHash,
              points: const ['x'],
            ),
        ],
      );
      await open(tester, unlocked: true);
      await tap(tester, 'Cadastrar esta rede');
      expect(find.textContaining('O limite é de 10 redes'), findsOneWidget);
      expect(find.byType(EditableText), findsNothing);
    });

    testWidgets('ligado em outro aparelho: pede a permissão aqui', (
      tester,
    ) async {
      reader.now = denied;
      await open(tester, unlocked: true);
      expect(find.text('Cadastrar esta rede'), findsNothing);
      await tap(tester, 'Permitir localização');
      await tap(tester, 'Continuar');
      expect(reader.asks, 1);
      expect(find.text('Você está em: Casa'), findsOneWidget);
    });
  });

  group('Web', () {
    late _Passkey passkey;
    setUp(() {
      gate = passkey = _Passkey();
      repository.data = StreetAccount();
    });
    Future<void> web(WidgetTester tester, {bool unlocked = false}) =>
        open(tester, platform: StreetPlatform.web, unlocked: unlocked);

    testWidgets('cria a passkey, liga e não mostra redes', (tester) async {
      await web(tester);
      expect(
        find.textContaining('ou com o PIN deste aparelho'),
        findsOneWidget,
      );
      await tap(tester, 'Modo rua');
      expect(find.textContaining('Crie a passkey'), findsOneWidget);
      expect(repository.writes, isEmpty);
      await tap(tester, 'Criar');
      expect(find.text('Criada'), findsOneWidget);
      await tap(tester, 'Modo rua');
      expect(repository.writes, ['enable:null']);
      expect(isOn(tester), isTrue);
      expect(find.text('Redes seguras'), findsNothing);
      expect(reader.asks, 0);
    });

    testWidgets('desligar sempre vira pedido', (tester) async {
      repository.data = account();
      passkey.available = UnlockAvailability.ready;
      await web(tester, unlocked: true);
      await tap(tester, 'Modo rua');
      expect(repository.writes, ['requestDisable']);
      expect(find.text('Pedido pendente'), findsOneWidget);
    });

    testWidgets('remover pergunta antes', (tester) async {
      passkey.available = UnlockAvailability.ready;
      await web(tester);
      await tap(tester, 'Remover');
      expect(find.textContaining('depois de criar outra'), findsOneWidget);
      await tap(tester, 'Remover');
      expect(find.text('Não criada'), findsOneWidget);
    });

    testWidgets('falha ao criar aparece; cancelar, não', (tester) async {
      passkey.created = UnlockOutcome.canceled;
      await web(tester);
      await tap(tester, 'Criar');
      expect(
        find.textContaining('Não foi possível criar a passkey'),
        findsNothing,
      );
      passkey.created = UnlockOutcome.failed;
      await tap(tester, 'Criar');
      expect(
        find.textContaining('Não foi possível criar a passkey'),
        findsOneWidget,
      );
    });

    testWidgets('sem suporte, não oferece criar', (tester) async {
      passkey.available = UnlockAvailability.noHardware;
      await web(tester);
      expect(find.text('Este navegador não aceita passkey'), findsOneWidget);
      expect(find.text('Criar'), findsNothing);
    });
  });

  testWidgets('iPhone: só informa', (tester) async {
    await open(tester, platform: StreetPlatform.other);
    expect(
      find.text('O modo rua ainda não funciona no iPhone.'),
      findsOneWidget,
    );
    expect(find.text('Ligado nos seus outros aparelhos'), findsOneWidget);
    expect(find.byType(CntPreferenceSwitch), findsNothing);
    repository.data = StreetAccount();
    await tester.pumpWidget(const SizedBox.shrink());
    await open(tester, platform: StreetPlatform.other);
    expect(find.text('Ligado nos seus outros aparelhos'), findsNothing);
  });

  testWidgets('teclado: liga o modo sem o mouse', (tester) async {
    repository.data = StreetAccount();
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    // O campo recebe o foco ao abrir, e Enter envia.
    tester.testTextInput.enterText('Casa');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(repository.writes, ['enable:Casa']);
  });

  for (final (size, scale) in const [
    (Size(320, 800), 2.0),
    (Size(390, 844), 1.0),
    (Size(768, 1024), 1.3),
    (Size(1440, 900), 1.0),
  ]) {
    for (final dark in [true, false]) {
      testWidgets(
        'cabe em ${size.width.toInt()} a $scale, ${dark ? 'escuro' : 'claro'}',
        (tester) async {
          reader.now = newPoint;
          repository.data = account(
            pending: StreetRequest.disable(at: repository.now),
          );
          await open(
            tester,
            unlocked: true,
            dark: dark,
            size: size,
            scale: scale,
          );
          expect(find.text('Pedido pendente'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        },
      );
    }
  }
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + .05, y = b.computeLuminance() + .05;
  return x > y ? x / y : y / x;
}
