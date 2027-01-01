import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/earnings_note_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/widgetbook/fake_insights_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final _note = EarningsNote(
  ticker: 'PETR4',
  quarter: '3T26',
  generatedAt: DateTime(2026, 12, 29),
  headline: 'Lucro maior com receita parada',
  changes: const ['O lucro subiu.', 'A receita parou.', 'A dívida caiu.'],
  attention: 'A margem subiu por corte de despesas.',
);

void main() {
  late FakeInsightsRepository api;
  late EarningsNoteCubit cubit;
  setUp(() {
    api = FakeInsightsRepository(note: _note);
    cubit = EarningsNoteCubit(
      ownerId: 'uid',
      ticker: 'PETR4',
      load: LoadEarningsNote(api),
    );
  });
  tearDown(() => cubit.close());

  test('nada é pedido antes do gesto', () {
    expect(cubit.state, const EarningsNoteIdle());
    expect(api.calls, isEmpty);
  });

  test('um pedido só, mesmo com toques seguidos', () async {
    await Future.wait([cubit.ask(), cubit.ask()]);
    await cubit.ask();
    expect(cubit.state, EarningsNoteReady(_note));
    expect(api.calls, ['loadEarningsNote PETR4']);
  });

  for (final refusal in [
    InsightRefusal.notAvailable,
    InsightRefusal.notApplicable,
    InsightRefusal.unsupported,
  ]) {
    test('${refusal.name}: não há bloco', () async {
      api.failure = InsightFailure(refusal);
      await cubit.ask();
      expect(cubit.state, const EarningsNoteAbsent());
    });
  }

  for (final (refusal, status) in [
    (InsightRefusal.dailyLimit, InsightAiStatus.dailyLimit),
    (InsightRefusal.textRejected, InsightAiStatus.failed),
    (InsightRefusal.unavailable, InsightAiStatus.failed),
  ]) {
    test('${refusal.name}: aviso, e pedir de novo funciona', () async {
      api.failure = InsightFailure(refusal);
      await cubit.ask();
      expect(cubit.state, EarningsNotePending(InsightAi(status: status)));
      api.failure = null;
      await cubit.ask();
      expect(cubit.state, EarningsNoteReady(_note));
    });
  }

  test('troca de conta: a resposta se perde', () async {
    final gate = Completer<void>();
    api.hold = gate.future;
    final pending = cubit.ask();
    await cubit.close();
    gate.complete();
    await pending;
    expect(
      cubit.state,
      const EarningsNotePending(InsightAi(status: InsightAiStatus.loading)),
    );
  });
}
