import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class ExploreState extends Equatable {
  const ExploreState({
    this.selectedClass,
    this.query = '',
    this.minDy = 0.0,
    this.maxPvp = 50.0,
    this.filteredItems = ExploreCatalogService.catalog,
    this.compareTickers = const ['ITUB4', 'BBAS3'],
  });

  final AssetClass? selectedClass;
  final String query;
  final double minDy;
  final double maxPvp;
  final List<ScreenerSecurityEntity> filteredItems;
  final List<String> compareTickers;

  List<ScreenerSecurityEntity> get compareSecurities =>
      ExploreCatalogService.catalog
          .where((s) => compareTickers.contains(s.ticker))
          .toList(growable: false);

  @override
  List<Object?> get props => [
        selectedClass,
        query,
        minDy,
        maxPvp,
        filteredItems,
        compareTickers,
      ];
}

@injectable
class ExploreCubit extends Cubit<ExploreState> {
  ExploreCubit(this._catalogService) : super(const ExploreState());

  final ExploreCatalogService _catalogService;

  void setFilters({
    AssetClass? assetClass,
    bool clearClass = false,
    String? query,
    double? minDy,
    double? maxPvp,
  }) {
    final nextClass = clearClass ? null : (assetClass ?? state.selectedClass);
    final nextQuery = query ?? state.query;
    final nextMinDy = minDy ?? state.minDy;
    final nextMaxPvp = maxPvp ?? state.maxPvp;

    final items = _catalogService.filter(
      assetClass: nextClass,
      query: nextQuery,
      minDy: nextMinDy > 0 ? nextMinDy : null,
      maxPvp: nextMaxPvp < 50 ? nextMaxPvp : null,
    );

    emit(
      ExploreState(
        selectedClass: nextClass,
        query: nextQuery,
        minDy: nextMinDy,
        maxPvp: nextMaxPvp,
        filteredItems: items,
        compareTickers: state.compareTickers,
      ),
    );
  }

  void toggleCompareTicker(String ticker) {
    final upper = ticker.toUpperCase();
    final current = List<String>.from(state.compareTickers);
    if (current.contains(upper)) {
      if (current.length > 1) current.remove(upper);
    } else if (current.length < 4) {
      current.add(upper);
    }

    emit(
      ExploreState(
        selectedClass: state.selectedClass,
        query: state.query,
        minDy: state.minDy,
        maxPvp: state.maxPvp,
        filteredItems: state.filteredItems,
        compareTickers: current,
      ),
    );
  }

  void setCompareTickers(List<String> tickers) {
    final clean = tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .take(4)
        .toList(growable: false);
    if (clean.isEmpty) return;

    emit(
      ExploreState(
        selectedClass: state.selectedClass,
        query: state.query,
        minDy: state.minDy,
        maxPvp: state.maxPvp,
        filteredItems: state.filteredItems,
        compareTickers: clean,
      ),
    );
  }
}
