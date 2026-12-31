import 'dart:async';

import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements LiveMarketRepository {}

void main() {
  test('logout cancela alertas e B não herda os alertas de A', () async {
    final repo = _Repository();
    final a = StreamController<List<PriceAlertEntity>>();
    final b = StreamController<List<PriceAlertEntity>>();
    when(() => repo.watchPriceAlerts(ownerId: 'A', isAuthenticated: true))
        .thenAnswer((_) => a.stream);
    when(() => repo.watchPriceAlerts(ownerId: 'B', isAuthenticated: true))
        .thenAnswer((_) => b.stream);
    final bloc = PriceAlertsBloc(repo);
    addTearDown(() async {
      if (!bloc.isClosed) await bloc.close();
      await a.close();
      await b.close();
    });
    final loaded = bloc.stream.firstWhere((state) => state.ownerId == 'A');
    bloc.add(
      const PriceAlertsSubscriptionRequested(
        ownerId: 'A',
        isAuthenticated: true,
      ),
    );
    await loaded;
    final filled = bloc.stream.firstWhere((state) => state.alerts.isNotEmpty);
    final now = DateTime.utc(2026);
    a.add([
      PriceAlertEntity(
        id: 'a1',
        ownerId: 'A',
        ticker: 'TEST3',
        ruleType: AlertRuleType.belowPrice,
        targetValue: 12,
        note: '',
        active: true,
        createdAt: now,
        updatedAt: now,
      ),
    ]);
    await filled;
    expect(a.hasListener, isTrue);
    final cleared = bloc.stream.firstWhere((state) => !state.isAuthenticated);
    bloc.add(
      const PriceAlertsSubscriptionRequested(
        ownerId: 'guest',
        isAuthenticated: false,
      ),
    );
    expect((await cleared).alerts, isEmpty);
    expect(a.hasListener, isFalse);
    final switched = bloc.stream.firstWhere((state) => state.ownerId == 'B');
    bloc.add(
      const PriceAlertsSubscriptionRequested(
        ownerId: 'B',
        isAuthenticated: true,
      ),
    );
    expect((await switched).alerts, isEmpty);
    expect(b.hasListener, isTrue);
    await bloc.close();
    expect(b.hasListener, isFalse);
    verifyNever(
      () => repo.watchPriceAlerts(ownerId: 'guest', isAuthenticated: false),
    );
  });
}
