import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_tops.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_tops_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';

/// O que pedir de novo.
enum JourneyReload {
  /// Só o que ainda não foi pedido nesta sessão.
  missing,

  /// Só os ativos que falharam.
  failed,

  /// Todos.
  all,
}

/// Lê as velas dos ativos comprados e avalia cada compra. Uma chamada por ativo,
/// no máximo [maxTickers], [_inFlight] por vez, sem timer nem repetição.
///
/// O resultado fica em memória para o mesmo titular, a mesma geração da sessão e
/// a mesma revisão do livro. Qualquer troca descarta o anterior.
final class LoadJourneyCandles {
  LoadJourneyCandles(this._candles, {required this.generation});

  final LoadMarketCandles _candles;

  /// Muda a cada entrada, mesmo a do mesmo titular.
  final int Function() generation;

  static const maxTickers = 40, _inFlight = 3;
  _Memo? _memo;

  /// Emite o que já se sabe e depois uma avaliação por resposta. Cancelar a
  /// assinatura cancela as requisições pendentes.
  Stream<JourneyEvaluation> call(
    JourneyInput input, {
    required String ownerId,
    required int revision,
    required Iterable<PortfolioAssetEntity> assets,
    JourneyReload reload = JourneyReload.missing,
  }) {
    final key = (ownerId, generation(), revision);
    final memo = _memo?.key == key ? _memo! : _memo = _Memo(key);
    final all = tickersWithPurchases([
      for (final (_, tx) in input.settled) tx,
    ], assets);
    final chosen = all.take(maxTickers).toList();
    final beyond = all
        .skip(maxTickers)
        .fold(0, (sum, asset) => sum + asset.purchases);
    final queue = Queue.of(
      chosen.where(
        (asset) => switch (reload) {
          JourneyReload.missing =>
            !memo.tops.containsKey(asset.ticker) &&
                !memo.failed.contains(asset.ticker),
          JourneyReload.failed => memo.failed.contains(asset.ticker),
          JourneyReload.all => true,
        },
      ),
    );
    memo.failed.removeAll(queue.map((asset) => asset.ticker));
    final read = MarketRead();
    var pending = queue.length;
    final updates = StreamController<JourneyEvaluation>(onCancel: read.cancel);

    void publish() {
      final finished = pending == 0;
      updates.add(
        JourneyEvaluation(
          tops: List.unmodifiable([
            for (final asset in chosen) ?memo.tops[asset.ticker],
          ]),
          failed: Set.unmodifiable(memo.failed),
          done: chosen.length - pending,
          total: chosen.length,
          notEvaluated: !finished
              ? 0
              : chosen.fold(
                  beyond,
                  (sum, asset) =>
                      sum +
                      (memo.tops[asset.ticker]?.notEvaluated ??
                          asset.purchases),
                ),
        ),
      );
    }

    Future<void> work() async {
      while (queue.isNotEmpty && !read.cancelled) {
        final asset = queue.removeFirst();
        final result = await _candles(
          read,
          symbol: asset.ticker,
          range: '5y',
          interval: '1d',
        );
        // A resposta de outra sessão não entra nem conta como falha.
        if (generation() != key.$2) read.cancel();
        if (read.cancelled) return;
        pending--;
        if (result.dataOrNull case final series?) {
          memo.tops[asset.ticker] = readTickerTops(asset, series);
        } else {
          memo.failed.add(asset.ticker);
        }
        publish();
      }
    }

    updates.onListen = () {
      publish();
      unawaited(
        Future.wait([
          for (var i = math.min(_inFlight, queue.length); i > 0; i--) work(),
        ]).whenComplete(updates.close),
      );
    };
    return updates.stream;
  }
}

final class _Memo {
  _Memo(this.key);
  final (String owner, int generation, int revision) key;
  final tops = <String, TickerTops>{};
  final failed = <String>{};
}
