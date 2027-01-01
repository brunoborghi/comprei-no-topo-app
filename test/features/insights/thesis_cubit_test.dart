import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/thesis_drafts.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/thesis_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/thesis_view.dart';
import 'package:comprei_no_topo_app/widgetbook/fake_insights_repository.dart';
import 'package:flutter_test/flutter_test.dart';

const _ticker = 'PETR4', _text = 'Paga proventos todo ano.';
final _day = DateTime(2026, 12, 20);

ThesisCheck _check(
  ThesisStatus status, {
  String? reason = 'Os proventos continuam.',
  String period = '3T26',
}) => ThesisCheck(
  status: status,
  checkedAt: _day,
  reason: reason,
  referencePeriod: period,
);

Thesis _thesis({String text = _text, int version = 3, ThesisCheck? check}) =>
    Thesis(
      ticker: _ticker,
      text: text,
      version: version,
      updatedAt: _day,
      check: check,
    );

void main() {
  late FakeInsightsRepository api;
  late ThesisCubit cubit;
  late ThesisDrafts drafts;
  var generation = 1;

  /// O Raio-X aberto de novo, na mesma sessão.
  void reopen({String ownerId = 'uid'}) {
    cubit = ThesisCubit(
      ownerId: ownerId,
      ticker: _ticker,
      load: LoadTheses(api),
      save: SaveThesis(api),
      delete: DeleteThesis(api),
      check: CheckThesis(api),
      drafts: drafts,
    );
    addTearDown(cubit.close);
  }

  void start({Iterable<Thesis> theses = const [], ThesisCheck? verdict}) {
    api = FakeInsightsRepository(
      theses: theses,
      verdict: verdict,
      now: () => _day,
    );
    generation = 1;
    drafts = ThesisDrafts(generation: () => generation);
    reopen();
  }

  Future<ThesisReady> open({bool aiEnabled = true}) async {
    await cubit.open(aiEnabled: aiEnabled);
    return cubit.state as ThesisReady;
  }

  ThesisReady ready() => cubit.state as ThesisReady;
  void refuse(InsightRefusal refusal) => api.failure = InsightFailure(refusal);

  group('Abrir', () {
    test('sem tese, não confere', () async {
      start();
      expect((await open()).thesis, isNull);
      expect(api.calls, ['loadTheses']);
    });

    test('com tese, confere sem forçar e mostra a situação nova', () async {
      final old = _check(ThesisStatus.standing, period: '2T26');
      final next = _check(ThesisStatus.broken, period: '4T26');
      start(
        theses: [_thesis(check: old)],
        verdict: next,
      );
      expect((await open()).thesis!.check, next);
      expect(api.calls, ['loadTheses', 'checkThesis $_ticker']);
    });

    test('sem dado novo, a mesma situação com a mesma data', () async {
      final same = _check(ThesisStatus.standing);
      start(
        theses: [_thesis(check: same)],
        verdict: same,
      );
      final state = await open();
      expect(state.thesis!.check, same);
      expect(state.ai.status, InsightAiStatus.ready);
    });

    test('classe sem dado público', () async {
      start(theses: [_thesis()]);
      final check = (await open()).thesis!.check!;
      expect(check.status, ThesisStatus.noData);
      expect(check.reason, isNull);
      expect(check.referencePeriod, isNull);
    });

    test('a leitura falha, e a nova tentativa traz a tese', () async {
      start(theses: [_thesis()]);
      api.failure = const NetworkFailure();
      await cubit.open(aiEnabled: true);
      expect(cubit.state, const ThesisFailure());
      api.failure = null;
      final states = <ThesisState>[];
      final sub = cubit.stream.listen(states.add);
      await open();
      await sub.cancel();
      expect(states.first, const ThesisFailure(retrying: true));
      expect(ready().thesis, isNotNull);
    });

    test('IA desligada: nada é pedido, e a situação guardada fica', () async {
      final check = _check(ThesisStatus.standing);
      start(theses: [_thesis(check: check)]);
      final state = await open(aiEnabled: false);
      expect(state.thesis!.check, check);
      expect(state.ai.status, InsightAiStatus.off);
      await cubit.checkAgain();
      expect(api.calls, ['loadTheses']);
      await cubit.allowAi(true);
      expect(api.calls.last, 'checkThesis $_ticker');
    });
  });

  group('Rascunho', () {
    Future<ThesisReady> back({String ownerId = 'uid'}) async {
      await cubit.close();
      reopen(ownerId: ownerId);
      return open();
    }

    test('continua ao voltar, sem nada ir à API', () async {
      start();
      await open();
      cubit.type('Pela metade');
      expect((await back()).save, ThesisSave.idle);
      expect(cubit.draft, 'Pela metade');
      expect(api.calls, ['loadTheses', 'loadTheses']);
    });

    test('gravado, descartado, vazio ou igual ao gravado, acaba', () async {
      start(theses: [_thesis()]);
      await open();
      cubit.type('Outra frase.');
      await cubit.save('Outra frase.');
      expect(cubit.draft, isNull);
      cubit
        ..type('Mais uma.')
        ..dismiss();
      expect(cubit.draft, isNull);
      cubit
        ..type('Mais uma.')
        ..type('  ');
      expect(cubit.draft, isNull);
      cubit
        ..type('Mais uma.')
        ..type('Outra  frase. ');
      expect(cubit.draft, isNull);
    });

    test('a falha ao gravar o mantém', () async {
      start();
      await open();
      cubit.type(_text);
      api.failure = const NetworkFailure();
      await cubit.save(_text);
      api.failure = null;
      await back();
      expect(cubit.draft, _text);
    });

    test('gravação que termina com a tela fechada o encerra', () async {
      start();
      await open();
      cubit.type(_text);
      final saving = cubit.save(_text);
      await cubit.close();
      await saving;
      expect(drafts.of('uid', _ticker), isNull);
    });

    test('a tese mudou em outro aparelho: avisa antes de gravar', () async {
      start(theses: [_thesis()]);
      await open();
      cubit.type('Da Web.');
      api.theses[_ticker] = _thesis(text: 'Do celular.', version: 9);
      final state = await back();
      expect(state.save, ThesisSave.conflict);
      expect(state.thesis!.text, 'Do celular.');
      expect(cubit.draft, 'Da Web.');
    });

    test('outro titular ou outra entrada não o recebe', () async {
      start();
      await open();
      cubit.type('Da primeira conta.');
      await back(ownerId: 'outro');
      expect(cubit.draft, isNull);
      await back();
      expect(cubit.draft, isNull);
      cubit.type('Antes de sair.');
      generation++;
      await back();
      expect(cubit.draft, isNull);
    });
  });

  group('Conferir', () {
    final before = _check(ThesisStatus.standing);

    test('"Conferir de novo" força', () async {
      start(theses: [_thesis()], verdict: before);
      await open();
      await cubit.checkAgain();
      expect(api.calls.last, 'checkThesis $_ticker force');
    });

    for (final (refusal, status) in [
      (InsightRefusal.dailyLimit, InsightAiStatus.dailyLimit),
      (InsightRefusal.textRejected, InsightAiStatus.failed),
      (InsightRefusal.unavailable, InsightAiStatus.failed),
      (InsightRefusal.notOwned, InsightAiStatus.failed),
      (InsightRefusal.portfolioConflict, InsightAiStatus.failed),
    ]) {
      test('${refusal.name}: a situação anterior continua', () async {
        start(
          theses: [_thesis(check: before)],
          verdict: before,
        );
        await open();
        refuse(refusal);
        await cubit.checkAgain();
        expect(ready().ai.status, status);
        expect(ready().thesis!.check, before);
      });
    }

    test('motivo reprovado: fica a situação anterior', () async {
      start(
        theses: [_thesis(check: before)],
        verdict: _check(ThesisStatus.broken, reason: 'Recomendo vender.'),
      );
      final state = await open();
      expect(state.thesis!.check, before);
      expect(state.ai.status, InsightAiStatus.failed);
    });

    test('apagada em outro aparelho', () async {
      start(
        theses: [_thesis(check: before)],
        verdict: before,
      );
      await open();
      api.theses.clear();
      await cubit.checkAgain();
      expect(ready(), const ThesisReady());
    });

    test('editada em outro aparelho: relê e confere uma vez só', () async {
      start(
        theses: [_thesis(check: before)],
        verdict: before,
      );
      await open();
      api.calls.clear();
      final stale = _StaleCheck(api, times: 9);
      final other = ThesisCubit(
        ownerId: 'uid',
        ticker: _ticker,
        load: LoadTheses(api),
        check: stale,
      );
      addTearDown(other.close);
      await other.open(aiEnabled: true);
      expect(stale.asked, 2);
      expect((other.state as ThesisReady).ai.status, InsightAiStatus.failed);
      expect(api.calls, ['loadTheses', 'loadTheses']);
    });

    test('gravar durante a conferência descarta a resposta dela', () async {
      start(theses: [_thesis()], verdict: before);
      await open();
      final gate = Completer<void>();
      api.hold = gate.future;
      final checking = cubit.checkAgain();
      final saving = cubit.save('Outra frase.');
      gate.complete();
      await Future.wait([checking, saving]);
      expect(ready().thesis!.text, 'Outra frase.');
      expect(ready().save, ThesisSave.idle);
      expect(ready().ai.status, InsightAiStatus.ready);
    });
  });

  group('Gravar', () {
    test('a primeira, sem versão de base, e a conferência dela', () async {
      start(verdict: _check(ThesisStatus.standing));
      await open();
      await cubit.save('  Paga proventos\ntodo ano.  ');
      expect(ready().thesis!.text, _text);
      expect(ready().thesis!.version, 1);
      expect(ready().thesis!.check!.status, ThesisStatus.standing);
      expect(api.calls, [
        'loadTheses',
        'saveThesis $_ticker',
        'checkThesis $_ticker',
      ]);
    });

    test('a edição parte da versão aberta', () async {
      start(theses: [_thesis()]);
      await open();
      await cubit.save('Outra frase.');
      expect(ready().thesis!.version, 4);
      expect(ready().save, ThesisSave.idle);
    });

    test('falha não é sucesso e mantém a tese anterior', () async {
      start(theses: [_thesis()]);
      final before = await open();
      api.failure = const NetworkFailure();
      await cubit.save('Outra frase.');
      expect(ready().save, ThesisSave.failed);
      expect(ready().thesis, before.thesis);
      api.failure = null;
      await cubit.save('Outra frase.');
      expect(ready().thesis!.text, 'Outra frase.');
    });

    test('conflito: mostra a versão atual, e a nova tentativa vale', () async {
      start(theses: [_thesis()]);
      await open();
      api.theses[_ticker] = _thesis(text: 'Do celular.', version: 4);
      await cubit.save('Da Web.');
      expect(ready().save, ThesisSave.conflict);
      expect(ready().thesis!.text, 'Do celular.');
      expect(api.theses[_ticker]!.text, 'Do celular.');
      await cubit.save('Da Web.');
      expect(ready().save, ThesisSave.idle);
      expect(api.theses[_ticker]!.text, 'Da Web.');
      expect(api.theses[_ticker]!.version, 5);
    });

    test('a resposta se perdeu, mas a API tinha gravado', () async {
      start(theses: [_thesis()]);
      await open();
      api.theses[_ticker] = _thesis(text: 'Da Web.', version: 4);
      await cubit.save('Da Web.');
      expect(ready().save, ThesisSave.idle);
      expect(ready().thesis!.version, 4);
    });

    test('limite de teses', () async {
      start();
      await open();
      refuse(InsightRefusal.tooMany);
      await cubit.save(_text);
      expect(ready().save, ThesisSave.tooMany);
      cubit.dismiss();
      expect(ready().save, ThesisSave.idle);
    });
  });

  test('apagar, com falha e depois sem', () async {
    start(theses: [_thesis()]);
    await open();
    api.failure = const NetworkFailure();
    await cubit.delete();
    expect(ready().save, ThesisSave.deleteFailed);
    expect(ready().thesis, isNotNull);
    api.failure = null;
    await cubit.delete();
    expect(ready(), const ThesisReady());
    expect(api.theses, isEmpty);
  });

  group('Troca de conta', () {
    for (final (name, run) in <(String, Future<void> Function())>[
      ('leitura', () => cubit.open(aiEnabled: true)),
      ('conferência', () => cubit.checkAgain()),
      ('gravação', () => cubit.save('Outra frase.')),
      ('exclusão', () => cubit.delete()),
    ]) {
      test('durante a $name, a resposta se perde', () async {
        start(theses: [_thesis()]);
        await open();
        final gate = Completer<void>();
        api.hold = gate.future;
        final states = <ThesisState>[];
        final pending = run();
        cubit.stream.listen(states.add);
        await cubit.close();
        gate.complete();
        await pending;
        expect(states, isEmpty);
      });
    }

    test('a conferência cancelada pela sessão não vira falha', () async {
      start(theses: [_thesis()]);
      await open();
      api.failure = const ServerFailure(message: '', code: 'cancelled');
      await cubit.checkAgain();
      expect(ready().ai.status, InsightAiStatus.ready);
    });
  });
}

/// A tese muda durante as [times] primeiras conferências.
class _StaleCheck extends CheckThesis {
  _StaleCheck(super.repository, {required this.times});

  final int times;
  int asked = 0;

  @override
  Future<Result<Thesis>> call(
    String ownerId,
    String ticker, {
    bool force = false,
    CancellationSignal? signal,
  }) async => asked++ < times
      ? Err(InsightFailure(InsightRefusal.staleVersion))
      : super(ownerId, ticker, force: force, signal: signal);
}
