import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

import '../services/explore_catalog_service.dart';
import '../services/explore_listings.dart';

typedef CatalogPage = ({
  List<ScreenerSecurityEntity> items,
  List<String> sectors,
  int total,
  int unknown,
  String status,
  String? next,
  int page,
});

/// A cursor is valid only for the original search. Legacy responses have
/// no status or cursor and use the original 25-page bound.
final class QueryExploreCatalog {
  const QueryExploreCatalog(this._market);
  final MarketQuotesRepository _market;

  Future<Result<CatalogPage>> call(
    MarketRead read, {
    required AssetClass? assetClass,
    required String query,
    int page = 1,
    String? cursor,
    int limit = 60,
  }) async {
    final items = <ScreenerSecurityEntity>[];
    List<String> sectors = const [];
    final market = ExploreListings.marketFor(assetClass);
    final search = query.trim();
    final size = limit.clamp(1, 60);
    final filtered = ExploreListings.filteredHere(assetClass);
    var reads = 0;
    while (!read.cancelled) {
      try {
        final result = await _market.fetchCatalog(
          market: market,
          search: search.isEmpty ? null : search,
          limit: size,
          page: page,
          cursor: cursor,
          read: read,
        );
        if (read.cancelled) break;
        final data = result.dataOrNull;
        if (data == null) return Err(result.failureOrNull!);
        final status = data.status ?? '';
        if (status == 'expired' ||
            status == 'interrupted' ||
            (status == 'continue' &&
                ((data.nextCursor?.isEmpty ?? true) ||
                    data.nextCursor == cursor))) {
          return Err(
            ServerFailure(
              message: 'Consulta interrompida',
              code: status == 'expired' ? 'expired' : 'interrupted',
            ),
          );
        }
        final now = DateTime.now().toUtc();
        items.addAll(
          data.items
              .map((item) => ExploreListings.fromCatalog(item, now))
              .where((item) => !filtered || item.assetClass == assetClass),
        );
        if (data.sectors.isNotEmpty) sectors = data.sectors;
        if (status.isEmpty &&
            cursor == null &&
            (data.items.isNotEmpty || assetClass == AssetClass.fiis) &&
            page < 25 &&
            page * size < data.totalCount) {
          page++;
          continue;
        }
        // Uma página inteira pode não ter nenhum ativo da classe.
        if (filtered &&
            status == 'continue' &&
            items.length < size &&
            ++reads < 25) {
          page++;
          cursor = data.nextCursor;
          continue;
        }
        return Success((
          items: List<ScreenerSecurityEntity>.unmodifiable(items),
          sectors: List<String>.unmodifiable(sectors),
          total: filtered ? items.length : data.totalCount,
          unknown: data.unknownCount,
          status: status.isEmpty && data.totalCount > 1500 ? 'partial' : status,
          next: status == 'continue' ? data.nextCursor : null,
          page: page,
        ));
      } on Exception {
        return const Err(NetworkFailure());
      }
    }
    return const Err(
      ServerFailure(message: 'Consulta substituída.', code: 'cancelled'),
    );
  }
}
