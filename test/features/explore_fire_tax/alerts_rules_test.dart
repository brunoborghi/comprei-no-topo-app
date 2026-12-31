import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Alerts extends Fake implements LiveMarketRepository {
  _Alerts(this.alerts);
  final List<PriceAlertEntity> alerts;
  final sent = <PriceAlertEntity>[];

  @override
  Stream<List<PriceAlertEntity>> watchPriceAlerts({
    required String ownerId,
    required bool isAuthenticated,
  }) => Stream.value(alerts);

  @override
  Future<Result<PriceAlertEntity>> upsertPriceAlert({
    required String ownerId,
    required bool isAuthenticated,
    required PriceAlertEntity alert,
  }) async {
    sent.add(alert);
    return Success(alert);
  }
}

final _day = DateTime.utc(2026, 12, 30);

PriceAlertEntity _alert(String id, {bool active = true}) => PriceAlertEntity(
  id: id,
  ownerId: 'dono',
  ticker: 'CNTA3',
  ruleType: AlertRuleType.belowPrice,
  targetValue: 10,
  note: '',
  active: active,
  createdAt: _day,
  updatedAt: _day,
  lastFiredAt: active ? null : _day,
);

void main() {
  Future<(PriceAlertsBloc, _Alerts)> opened(
    List<PriceAlertEntity> alerts,
  ) async {
    final repo = _Alerts(alerts);
    final bloc = PriceAlertsBloc(repo)
      ..add(
        const PriceAlertsSubscriptionRequested(
          ownerId: 'dono',
          isAuthenticated: true,
        ),
      );
    addTearDown(bloc.close);
    await pumpEventQueue();
    return (bloc, repo);
  }

  test('com 50 ativos, nem criar nem reativar passa', () async {
    final (bloc, repo) = await opened([
      for (var i = 0; i < PriceAlertEntity.maxActive; i++) _alert('$i'),
      _alert('disparado', active: false),
    ]);
    expect((bloc.state.full, bloc.state.firedCount), (true, 1));
    for (final alert in [
      _alert('novo'),
      _alert('disparado', active: false).copyWith(active: true),
    ]) {
      bloc.add(PriceAlertSaved(alert));
      await pumpEventQueue();
      expect(repo.sent, isEmpty);
      expect(bloc.state.saving, isFalse);
      expect(bloc.state.errorMessage, contains('50 alertas ativos'));
    }
    // Mudar um dos ativos não aumenta a conta.
    bloc.add(PriceAlertSaved(_alert('0').copyWith(targetValue: 11)));
    await pumpEventQueue();
    expect(repo.sent.single.targetValue, 11);
  });

  test('disparados e ativos vêm do que o servidor gravou', () async {
    final (bloc, _) = await opened([_alert('a'), _alert('b', active: false)]);
    expect(
      (bloc.state.activeCount, bloc.state.firedCount, bloc.state.full),
      (1, 1, false),
    );
  });
}
