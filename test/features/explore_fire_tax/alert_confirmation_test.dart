import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/technical_indicators_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repo extends Mock implements LiveMarketRepository {}

void main() {
  for (final fail in [false, true]) {
    test('Alerta aguarda a resposta com falha=$fail', () async {
      final repo = _Repo();
      final bloc = PriceAlertsBloc(repo, const PriceAlertEvaluatorService());
      addTearDown(bloc.close);
      final now = DateTime.utc(2026);
      final alert = PriceAlertEntity(
        id: 'sample',
        ownerId: 'guest',
        ticker: 'TEST3',
        ruleType: AlertRuleType.belowPrice,
        targetValue: 20,
        note: '',
        active: true,
        createdAt: now,
        updatedAt: now,
      );
      final pending = Completer<Result<PriceAlertEntity>>();
      when(
        () => repo.upsertPriceAlert(
          ownerId: 'guest',
          isAuthenticated: false,
          alert: alert,
        ),
      ).thenAnswer((_) => pending.future);
      final saving = bloc.stream.firstWhere((s) => s.saving);
      bloc.add(PriceAlertSaved(alert));
      expect((await saving).savedId, isNull);
      final done = bloc.stream.firstWhere((s) => !s.saving);
      pending.complete(fail ? const Err(NetworkFailure()) : Success(alert));
      final state = await done;
      expect(state.savedId, fail ? null : 'sample');
      expect(state.errorMessage, fail ? isNotNull : isNull);
    });
  }
}
