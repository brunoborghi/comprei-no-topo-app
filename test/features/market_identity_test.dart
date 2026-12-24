import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/explore_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('comparador não escolhe entre praças homônimas', () {
    ScreenerSecurityEntity listing(String venue) => ScreenerSecurityEntity(
      ticker: 'NOV3',
      listingKey: venue,
      name: 'A',
      assetClass: AssetClass.acoesBr,
      sector: 's',
      price: 1,
      pl: 1,
      pvp: 1,
      dyPct: 0,
      roePct: 0,
    );
    final state = ExploreState(
      allCatalogItems: [listing('B3'), listing('NYSE')],
      compareTickers: const ['NOV3'],
    );
    expect(state.compareSecurities, isEmpty);
  });
  const field = {
    'value': 0,
    'unit': 'percent',
    'nature': 'observed',
    'asOf': '2026-12-23T11:00:00Z',
    'validUntil': '2026-12-23T13:00:00Z',
    'coverage': 'complete',
  };
  final now = DateTime.utc(2026, 12, 23, 12);
  for (final state in ['observed', 'missing', 'stale', 'illustrative']) {
    test('catálogo preserva $state', () {
      final entry = MarketSearchItemModel.fromJson({
        'symbol': 'PETR4',
        'price': 999,
        'trace': {
          'identity': {
            'match': {'id': 'cnt:br:002'},
          },
          'fields': {
            'price': {
              ...field,
              if (state == 'missing') 'value': null,
              if (state == 'stale') 'validUntil': now.toIso8601String(),
              if (state == 'illustrative') 'nature': state,
            },
          },
        },
      }).toEntity();
      expect(entry.trace!.instrumentId, 'cnt:br:002');
      expect(entry.trace!.state('price', now), state);
      expect(entry.trace!.value('price', now), state == 'observed' ? 0 : null);
    });
  }
  test('leitor legado', () {
    final entry = MarketSearchItemModel.fromJson({'symbol': 'X', 'price': 0})
        .toEntity();
    expect(entry.trace, isNull);
    expect(entry.price, 0);
  });
}
