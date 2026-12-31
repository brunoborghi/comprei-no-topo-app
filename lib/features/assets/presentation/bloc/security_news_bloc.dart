import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:comprei_no_topo_app/shared/news/news_labels.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class SecurityNewsRequested {
  const SecurityNewsRequested();
}

final class SecurityNewsState extends Equatable {
  const SecurityNewsState({
    this.loading = true,
    this.items = const [],
    this.sourceDown = false,
    this.failure,
  });

  final bool loading;
  final List<NewsItemEntity> items;

  /// A fonte dos resumos falhou, e a lista pode estar incompleta.
  final bool sourceDown;
  final Failure? failure;

  @override
  List<Object?> get props => [loading, items, sourceDown, failure];
}

/// As notícias de um ativo no Raio-X. Outro pedido ou o fechamento cancela o que
/// está pendente.
final class SecurityNewsBloc
    extends Bloc<SecurityNewsRequested, SecurityNewsState> {
  SecurityNewsBloc(this._load, String ticker)
    : _ticker = _symbol(ticker),
      super(const SecurityNewsState()) {
    on<SecurityNewsRequested>(_request, transformer: restartable());
  }

  static const max = 5;

  final LoadNewsFeed _load;
  final String _ticker;
  final _reads = LatestMarketRead();

  static String _symbol(String raw) =>
      raw.trim().toUpperCase().replaceFirst(RegExp(r'\.SA$'), '');

  Future<void> _request(
    SecurityNewsRequested event,
    Emitter<SecurityNewsState> emit,
  ) async {
    final read = _reads.start();
    emit(const SecurityNewsState());
    // O pedido de um ativo traz também as manchetes gerais do mercado. Com
    // `maxItems`, elas ocupariam o lugar das dele: o corte vem depois.
    final result = await _load(NewsFeedQuery(tickers: [_ticker]), read: read);
    if (emit.isDone || read.cancelled) return;
    emit(
      result.fold(
        onSuccess: (feed) => SecurityNewsState(
          loading: false,
          items: feed
              .where((n) => n.relatedTickers.any((t) => _symbol(t) == _ticker))
              .take(max)
              .toList(growable: false),
          sourceDown: newsSourceDown(feed),
        ),
        onFailure: (failure) =>
            SecurityNewsState(loading: false, failure: failure),
      ),
    );
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}
