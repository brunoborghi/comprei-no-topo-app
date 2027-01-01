import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/services/explore_catalog_service.dart';
import '../../domain/services/explore_listings.dart';
import '../../domain/usecases/compare_securities.dart';

sealed class ComparisonEvent {
  const ComparisonEvent();
}

final class ComparisonCatalogChanged extends ComparisonEvent {
  ComparisonCatalogChanged(
    Iterable<ScreenerSecurityEntity> items, {
    Iterable<ScreenerSecurityEntity> listed = const [],
  }) : items = List.unmodifiable(items),
       listed = List.unmodifiable(listed);
  final List<ScreenerSecurityEntity> items;

  /// As linhas à vista nas listas. O catálogo tem os mesmos ativos, mas sem os
  /// indicadores do buscador.
  final List<ScreenerSecurityEntity> listed;
}

final class ComparisonToggled extends ComparisonEvent {
  const ComparisonToggled(this.ticker);
  final String ticker;
}

final class ComparisonSelectionChanged extends ComparisonEvent {
  ComparisonSelectionChanged(Iterable<String> tickers)
    : tickers = List.unmodifiable(tickers);
  final List<String> tickers;
}

final class ComparisonRefreshed extends ComparisonEvent {
  const ComparisonRefreshed();
}

final class ComparisonState extends Equatable {
  const ComparisonState({
    this.compareTickers = const [],
    this.compareSecurities = const [],
    this.ratios = const {},
    this.comparing = false,
  });
  final List<String> compareTickers;
  final List<ScreenerSecurityEntity> compareSecurities;
  final Map<String, CvmRatiosEntity> ratios;
  final bool comparing;

  @override
  List<Object?> get props => [
    compareTickers,
    compareSecurities,
    ratios,
    comparing,
  ];
}

@injectable
class ExploreComparisonBloc extends Bloc<ComparisonEvent, ComparisonState> {
  ExploreComparisonBloc(this._compare) : super(const ComparisonState()) {
    on<ComparisonEvent>(_handle);
  }
  final CompareSecurities _compare;
  final _reads = LatestMarketRead();
  Map<String, ScreenerSecurityEntity> _listings = const {};

  /// O que o buscador já informou de cada ativo, em qualquer página.
  final _indicators = <String, Map<ScreenerKey, double>>{};

  Future<void> _handle(
    ComparisonEvent event,
    Emitter<ComparisonState> emit,
  ) async {
    if (isClosed) return;
    var selection = state.compareTickers;
    switch (event) {
      case ComparisonCatalogChanged():
        _listings = ExploreListings.unique(event.items);
        for (final s in event.listed) {
          if (s.indicators.isNotEmpty) _indicators[s.ticker] = s.indicators;
        }
      case ComparisonToggled():
        final ticker = event.ticker.trim().toUpperCase();
        if (ticker.isEmpty) return;
        final next = selection.toList();
        if (!next.remove(ticker)) {
          if (next.length >= CompareSecurities.maximum) return;
          next.add(ticker);
        }
        selection = List.unmodifiable(next);
      case ComparisonSelectionChanged():
        selection = List.unmodifiable(
          event.tickers
              .map((e) => e.trim().toUpperCase())
              .where((e) => e.isNotEmpty)
              .toSet()
              .take(CompareSecurities.maximum),
        );
      case ComparisonRefreshed():
        break;
    }
    final resolved = [
      for (final ticker in selection)
        if (_listings[ticker] case final listing?)
          ExploreListings.withIndicators(
            listing,
            _indicators[ticker] ?? const {},
          ),
    ];
    final force = event is ComparisonRefreshed;
    // A different page or a visible profile alone must not restart the comparison.
    if (!force &&
        listEquals(selection, state.compareTickers) &&
        listEquals(
          resolved.map((s) => s.identityKey).toList(),
          state.compareSecurities.map((s) => s.identityKey).toList(),
        )) {
      return;
    }

    final read = _reads.start(fresh: force);
    final retained = {
      if (!state.comparing && !force)
        for (final s in state.compareSecurities) s.identityKey: s,
    };
    final pending = resolved
        .where((s) => !retained.containsKey(s.identityKey))
        .toList();
    final ratios = <String, CvmRatiosEntity>{
      for (final s in resolved)
        if (retained.containsKey(s.identityKey) &&
            state.ratios.containsKey(s.ticker))
          s.ticker: state.ratios[s.ticker]!,
    };
    ComparisonState snapshot(bool busy) => ComparisonState(
      compareTickers: selection,
      comparing: busy,
      compareSecurities: List.unmodifiable(
        resolved.map((s) => retained[s.identityKey] ?? s),
      ),
      ratios: Map.unmodifiable(ratios),
    );
    emit(snapshot(pending.isNotEmpty));
    if (pending.isEmpty) return;
    final result = await _compare(read, pending, force: force);
    if (read.cancelled || emit.isDone || isClosed) return;
    retained.addEntries(result.items.map((s) => MapEntry(s.identityKey, s)));
    ratios.addAll(result.ratios);
    emit(snapshot(false));
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}
