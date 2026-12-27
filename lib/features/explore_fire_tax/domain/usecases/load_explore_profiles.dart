import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';

import '../services/explore_catalog_service.dart';
import '../services/explore_listings.dart';

final class LoadExploreProfiles {
  const LoadExploreProfiles(this._market);
  final MarketQuotesRepository _market;

  Future<Map<String, ScreenerSecurityEntity>> call(
    MarketRead read,
    Iterable<ScreenerSecurityEntity> listings, {
    bool force = false,
  }) async {
    final updates = <String, ScreenerSecurityEntity>{};
    final pending = listings
        .where((item) => force || item.unavailable.isNotEmpty)
        .toList();
    Future<void> fetch(ScreenerSecurityEntity item) async {
      try {
        final result = await _market.fetchAssetProfile(item.ticker, read: read);
        final profile = result.dataOrNull;
        if (read.cancelled ||
            profile == null ||
            profile.ticker.trim().toUpperCase() != item.ticker) {
          return;
        }
        updates[item.identityKey] = ExploreListings.mergeProfile(item, profile);
      } on Exception {
        // Optional fundamentals must not discard the catalog quote.
      }
    }

    for (var i = 0; i < pending.length && !read.cancelled; i += 4) {
      await Future.wait(pending.skip(i).take(4).map(fetch));
    }
    return Map.unmodifiable(updates);
  }
}
