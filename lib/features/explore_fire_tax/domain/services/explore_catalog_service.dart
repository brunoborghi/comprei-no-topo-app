import 'package:comprei_no_topo_app/features/assets/domain/entities/reference_securities.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

export 'package:comprei_no_topo_app/features/assets/domain/entities/reference_securities.dart'
    show ScreenerMetric, ScreenerSecurityEntity;

final class ExploreCatalogService {
  const ExploreCatalogService();

  static const catalog = referenceSecurities;

  List<ScreenerSecurityEntity> filter({
    AssetClass? assetClass,
    double? maxPl,
    double? maxPvp,
    double? minDy,
    double? minRoe,
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    return catalog
        .where((item) {
          if (assetClass != null && item.assetClass != assetClass) return false;
          if (maxPl != null && item.pl > 0 && item.pl > maxPl) return false;
          if (maxPvp != null && item.pvp > maxPvp) return false;
          if (minDy != null && item.dyPct < minDy) return false;
          if (minRoe != null && item.roePct < minRoe) return false;
          if (q.isNotEmpty) {
            final match =
                item.ticker.toLowerCase().contains(q) ||
                item.name.toLowerCase().contains(q) ||
                item.sector.toLowerCase().contains(q);
            if (!match) return false;
          }
          return true;
        })
        .toList(growable: false);
  }
}
