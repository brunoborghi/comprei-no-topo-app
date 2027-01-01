import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/ai_budget.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/letter_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/widgetbook/fake_insights_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final _weightId = insightId(
  InsightKind.assetWeight,
  subject: 'CNTA3',
  period: '2027T1',
);
final _weight = InsightDigestItem(
  id: _weightId,
  kind: InsightKind.assetWeight,
  subject: 'CNTA3',
  metrics: const {InsightMetric.pct: 31, InsightMetric.limit: 25},
);
const _journey = JourneyDigest(pins: [], playful: false, streakMonths: 6);

Letter _letter(
  String week, {
  List<LetterItem>? items,
  List<String>? findingIds,
}) => Letter(
  week: week,
  weekStart: DateTime(2026, 12, 28),
  generatedAt: DateTime(2026, 12, 29),
  opening: 'A carteira mudou pouco.',
  items:
      items ??
      [
        LetterItem(
          findingId: _weightId,
          text: 'CNTA3 chegou a 31% da carteira.',
        ),
      ],
  findingIds: findingIds ?? [_weightId],
  closing: 'Até a próxima semana.',
);

void main() {
  // Sexta-feira da semana 2026-S53.
  late DateTime now;
  late FakeInsightsRepository api;
  late LetterCubit cubit;

  setUp(() {
    now = DateTime.utc(2027, 1, 1, 15);
    api = FakeInsightsRepository(newLetter: _letter('2026-S53'));
    cubit = LetterCubit(
      load: LoadLetters(api),
      write: WriteLetter(api),
      budget: LoadAiBudget(api),
      now: () => now,
    );
    addTearDown(cubit.close);
  });

  LetterWallet wallet({
    String owner = 'a',
    bool authenticated = true,
    bool aiEnabled = true,
    LetterBasis basis = LetterBasis.ready,
    List<InsightDigestItem>? findings,
    JourneyDigest? journey,
    bool playful = false,
  }) => (
    ownerId: owner,
    authenticated: authenticated,
    aiEnabled: aiEnabled,
    basis: basis,
    findings: findings ?? [_weight],
    playful: playful,
    journey: () => journey,
  );

  Future<void> settle() => pumpEventQueue();

  Future<void> open([LetterWallet? of]) async {
    cubit
      ..show(of ?? wallet())
      ..setVisible(true);
    await settle();
  }

  Future<void> revisit() async {
    cubit
      ..setVisible(false)
      ..setVisible(true);
    await settle();
  }

  LetterReady ready() => cubit.state as LetterReady;
  int count(String call) => api.calls.where((c) => c == call).length;

  test('a carta guardada aparece sem novo pedido', () async {
    api.letters = [_letter('2026-S53'), _letter('2026-S52')];
    await open();
    expect(ready().current?.week, '2026-S53');
    expect([for (final old in ready().archive) old.week], ['2026-S52']);
    expect(ready().ai.status, InsightAiStatus.ready);
    expect(count('writeLetter'), 0);
    await revisit();
    expect(count('writeLetter'), 0);
    expect(count('loadLetters'), 1);
  });

  test('fora da aba, nada é lido nem pedido', () async {
    cubit.show(wallet());
    await settle();
    expect(api.calls, isEmpty);
    expect(cubit.state, const LetterLoading());
  });

  test('a semana sem carta, com achados, pede uma vez', () async {
    api.letters = [_letter('2026-S52')];
    final states = <LetterState>[];
    final listening = cubit.stream.listen(states.add);
    await open(wallet(journey: _journey, playful: true));
    expect(
      states.whereType<LetterReady>().first,
      isA<LetterReady>()
          .having((s) => s.ai.status, 'IA', InsightAiStatus.loading)
          .having((s) => s.archive, 'arquivo', hasLength(1)),
    );
    expect(api.sentFindings, [_weight]);
    expect(api.sentJourney, _journey);
    expect(api.sentPlayful, isTrue);
    expect(ready().current?.week, '2026-S53');
    expect(ready().archive, hasLength(1));
    await revisit();
    expect(count('writeLetter'), 1);
    await listening.cancel();
  });

  test('sem a Travessia, o pedido segue sem ela', () async {
    await open();
    expect(api.sentJourney, isNull);
    expect(ready().current, isNotNull);
  });

  test('uma carta só com a Travessia vale sem item', () async {
    api.newLetter = _letter('2026-S53', items: [], findingIds: []);
    await open(wallet(findings: [], journey: _journey));
    expect(api.sentFindings, isEmpty);
    expect(ready().current?.items, isEmpty);
    expect(ready().ai.status, InsightAiStatus.ready);
  });

  test('sem nada a dizer, não pede; um achado novo depois pede', () async {
    api.letters = [_letter('2026-S52')];
    await open(wallet(findings: []));
    expect(count('writeLetter'), 0);
    expect(ready().nothingNew, isTrue);
    expect(ready().archive, hasLength(1));
    cubit.show(wallet());
    await settle();
    expect(count('writeLetter'), 1);
    expect(ready().nothingNew, isFalse);
    expect(ready().current, isNotNull);
  });

  test('a API sem nada a dizer não é falha nem se repete', () async {
    api.newLetter = null;
    await open();
    expect(ready().nothingNew, isTrue);
    expect(ready().ai.status, InsightAiStatus.ready);
    cubit.show(wallet());
    await settle();
    expect(count('writeLetter'), 1);
  });

  test('a falha mantém o arquivo e só repete por toque', () async {
    api.letters = [_letter('2026-S52')];
    cubit.show(wallet(basis: LetterBasis.waiting));
    cubit.setVisible(true);
    await settle();
    api.failure = InsightFailure(InsightRefusal.textRejected);
    cubit.show(wallet());
    await settle();
    expect(ready().ai.status, InsightAiStatus.failed);
    expect(ready().archive, hasLength(1));
    api.failure = null;
    await revisit();
    expect(count('writeLetter'), 1);
    expect(ready().ai.status, InsightAiStatus.failed);
    cubit.write();
    await settle();
    expect(count('writeLetter'), 2);
    expect(ready().current, isNotNull);
  });

  test('dois toques fazem um pedido', () async {
    api.newLetter = null;
    await open();
    api.newLetter = _letter('2026-S53');
    cubit
      ..write()
      ..write();
    await settle();
    expect(count('writeLetter'), 2);
  });

  test('a IA desligada não pede e mantém as cartas', () async {
    api.letters = [_letter('2026-S52')];
    await open(wallet(aiEnabled: false, basis: LetterBasis.waiting));
    expect(ready().ai.status, InsightAiStatus.off);
    expect(ready().archive, hasLength(1));
    cubit.write();
    await settle();
    expect(count('writeLetter'), 0);
    // Religada, a carta é pedida.
    cubit.show(wallet());
    await settle();
    expect(ready().current, isNotNull);
  });

  test('com a carta guardada, a IA desligada não tem o que explicar', () async {
    api.letters = [_letter('2026-S53')];
    await open(wallet(aiEnabled: false));
    expect(ready().ai.status, InsightAiStatus.ready);
  });

  test('o teto já atingido não gasta um pedido', () async {
    api.budget = const AiBudget(used: 12, limit: 12);
    await open();
    expect(count('writeLetter'), 0);
    expect(ready().ai.status, InsightAiStatus.dailyLimit);
    // No dia seguinte a aba volta a pedir.
    api.budget = const AiBudget(used: 0, limit: 12);
    await revisit();
    expect(ready().current, isNotNull);
  });

  test('o teto recusado pela API não é falha', () async {
    cubit.show(wallet(basis: LetterBasis.waiting));
    cubit.setVisible(true);
    await settle();
    api.failure = InsightFailure(InsightRefusal.dailyLimit);
    cubit.show(wallet());
    await settle();
    expect(ready().ai.status, InsightAiStatus.dailyLimit);
    cubit.show(wallet());
    await settle();
    expect(count('writeLetter'), 1);
  });

  test('as chamadas restantes acompanham o pedido', () async {
    api.budget = const AiBudget(used: 8, limit: 12);
    final gate = Completer<void>();
    cubit.show(wallet(basis: LetterBasis.waiting));
    cubit.setVisible(true);
    await settle();
    api.hold = gate.future;
    cubit.show(wallet());
    await settle();
    api.budget = const AiBudget(used: 9, limit: 12);
    gate.complete();
    await settle();
    expect(ready().current, isNotNull);
    expect(ready().ai.fewRemaining, 3);
  });

  test('sem o teto, a carta é pedida e nada é dito sobre ele', () async {
    final failing = _NoBudget()..newLetter = _letter('2026-S53');
    final other = LetterCubit(
      load: LoadLetters(failing),
      write: WriteLetter(failing),
      budget: LoadAiBudget(failing),
      now: () => now,
    );
    addTearDown(other.close);
    other
      ..show(wallet())
      ..setVisible(true);
    await settle();
    final shown = other.state as LetterReady;
    expect(shown.current, isNotNull);
    expect(shown.ai.remaining, isNull);
  });

  test('a troca de conta descarta a carta pedida', () async {
    final gate = Completer<void>();
    cubit.show(wallet(basis: LetterBasis.waiting));
    cubit.setVisible(true);
    await settle();
    api.hold = gate.future;
    cubit.show(wallet());
    await settle();
    expect(count('writeLetter'), 1);
    api
      ..hold = null
      ..newLetter = null;
    cubit.show(wallet(owner: 'b', findings: []));
    await settle();
    expect(ready().nothingNew, isTrue);
    api.newLetter = _letter('2026-S53');
    gate.complete();
    await settle();
    expect(ready().current, isNull);
    expect(ready().nothingNew, isTrue);
  });

  test('a troca de conta descarta as cartas lidas', () async {
    final gate = Completer<void>();
    api
      ..hold = gate.future
      ..letters = [_letter('2026-S53')];
    await open();
    cubit.show(wallet(owner: 'b', basis: LetterBasis.waiting));
    expect(cubit.state, const LetterLoading());
    gate.complete();
    await settle();
    expect(count('loadLetters'), 2);
  });

  test('sair da conta apaga as cartas da tela', () async {
    api.letters = [_letter('2026-S53')];
    await open();
    cubit.show(wallet(authenticated: false));
    await settle();
    expect(cubit.state, const LetterLoading());
    expect(count('loadLetters'), 1);
  });

  test('o item de achado desconhecido some', () async {
    api.newLetter = _letter(
      '2026-S53',
      items: [
        LetterItem(
          findingId: _weightId,
          text: 'CNTA3 chegou a 31% da carteira.',
        ),
        const LetterItem(
          findingId: 'asset_weight:OUTRO3:2027T1',
          text: 'Outro ativo mudou.',
        ),
      ],
    );
    await open();
    expect([for (final i in ready().current!.items) i.findingId], [_weightId]);
  });

  test('uma carta só com achado desconhecido não aparece', () async {
    api.newLetter = _letter(
      '2026-S53',
      items: const [
        LetterItem(
          findingId: 'asset_weight:OUTRO3:2027T1',
          text: 'Outro ativo mudou.',
        ),
      ],
    );
    await open();
    expect(ready().current, isNull);
    expect(ready().ai.status, InsightAiStatus.failed);
  });

  test('a primeira leitura que falha oferece tentar de novo', () async {
    api.failure = InsightFailure(InsightRefusal.unavailable);
    await open();
    expect(cubit.state, const LetterFailure());
    expect(count('writeLetter'), 0);
    api.failure = null;
    cubit.reload();
    expect(cubit.state, const LetterFailure(retrying: true));
    await settle();
    expect(ready().current, isNotNull);
  });

  test('a releitura que falha mantém o arquivo e não pede carta', () async {
    api.letters = [_letter('2026-S52')];
    await open(wallet(findings: []));
    api.failure = InsightFailure(InsightRefusal.unavailable);
    await revisit();
    expect(ready().stale, isTrue);
    expect(ready().archive, hasLength(1));
    cubit.show(wallet());
    await settle();
    expect(count('writeLetter'), 0);
  });

  test('a carteira que ainda não chegou segura o pedido', () async {
    await open(wallet(basis: LetterBasis.waiting, findings: []));
    expect(cubit.state, const LetterLoading());
    expect(count('writeLetter'), 0);
    cubit.show(wallet());
    await settle();
    expect(ready().current, isNotNull);
  });

  test('sem a carteira inteira, nada é afirmado', () async {
    await open(wallet(basis: LetterBasis.partial, findings: []));
    expect(cubit.state, const LetterPartial());
    cubit.show(wallet(basis: LetterBasis.failed, findings: []));
    expect(cubit.state, const LetterFailure());
    expect(count('writeLetter'), 0);
  });

  test('sem a carteira inteira, as cartas guardadas ficam', () async {
    api.letters = [_letter('2026-S52')];
    await open(wallet(basis: LetterBasis.partial, findings: []));
    expect(ready().archive, hasLength(1));
    expect(ready().stale, isTrue);
    expect(ready().nothingNew, isFalse);
  });

  test(
    'na semana seguinte, a carta vai para o arquivo e outra é pedida',
    () async {
      await open();
      expect(ready().current?.week, '2026-S53');
      api.letters = [_letter('2026-S53')];
    // Meia-noite de segunda-feira em Brasília.
      now = DateTime.utc(2027, 1, 4, 3);
      api.newLetter = _letter('2027-S01');
      await revisit();
      expect(count('writeLetter'), 2);
      expect(ready().current?.week, '2027-S01');
      expect([for (final old in ready().archive) old.week], ['2026-S53']);
    },
  );

  test('sair da aba não perde a carta já pedida', () async {
    final gate = Completer<void>();
    cubit.show(wallet(basis: LetterBasis.waiting));
    cubit.setVisible(true);
    await settle();
    api.hold = gate.future;
    cubit.show(wallet());
    await settle();
    cubit.setVisible(false);
    gate.complete();
    await settle();
    expect(ready().current, isNotNull);
    expect(count('writeLetter'), 1);
  });

  test('o arquivo para em 26 cartas', () async {
    api.letters = [
      _letter('2026-S53'),
      for (var week = 52; week > 20; week--) _letter('2026-S$week'),
    ];
    await open();
    expect(ready().archive, hasLength(26));
    expect(ready().archive.first.week, '2026-S52');
  });
}

class _NoBudget extends FakeInsightsRepository {
  @override
  Future<Result<AiBudget>> loadBudget(
    String ownerId, {
    CancellationSignal? signal,
  }) async => Err(InsightFailure(InsightRefusal.unavailable));
}
