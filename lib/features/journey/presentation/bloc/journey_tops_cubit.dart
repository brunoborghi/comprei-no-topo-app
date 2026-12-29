import 'dart:async';

import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_tops.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_year.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_mapper.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'journey_tops_state.dart';

/// Uma leitura da carteira para as abas Linha e Topos. Sem [input], ela ainda
/// não chegou.
typedef JourneyTopsReading = ({
  String ownerId,
  bool authenticated,
  int? revision,
  JourneyInput? input,
  List<PortfolioAssetEntity> assets,
});

/// Avalia as compras contra os preços e monta as abas Linha e Topos. Lê a rede só
/// com a página visível. Sair dela, trocar de titular ou fechar cancela o que
/// está pendente.
@injectable
final class JourneyTopsCubit extends Cubit<JourneyTopsState> {
  JourneyTopsCubit(this._build, this._load) : super(const JourneyTopsWaiting());

  final BuildJourney _build;
  final LoadJourneyCandles _load;

  StreamSubscription<JourneyEvaluation>? _evaluating;
  JourneyTopsReading? _reading;
  JourneyEvaluation? _evaluation;
  bool _visible = false;

  /// De onde saiu o conteúdo atual.
  ({JourneyInput input, List<TickerTops> tops, bool known, int notEvaluated})?
  _source;
  JourneyTopsContent? _content;

  /// O conteúdo saiu da revisão da carteira mostrada agora. Fora da tela, uma
  /// revisão nova espera a página voltar.
  bool get current => _evaluation != null;

  void show(JourneyTopsReading reading) {
    final before = _reading;
    final sameSession =
        before != null &&
        before.ownerId == reading.ownerId &&
        before.authenticated == reading.authenticated;
    _reading = reading;
    if (!sameSession ||
        before.revision != reading.revision ||
        !_ready(reading)) {
      _stop();
      _evaluation = null;
    }
    if (!sameSession || !_ready(reading)) {
      _source = null;
      _content = null;
      emit(const JourneyTopsWaiting());
    }
    if (!_ready(reading)) return;
    if (_evaluation == null) {
      _start();
    } else {
      _publish();
    }
  }

  /// A página apareceu ou saiu da tela.
  void setVisible(bool visible) {
    if (visible == _visible) return;
    _visible = visible;
    if (!visible) {
      _stop();
    } else if (_evaluation?.finished != true) {
      _start();
    }
  }

  /// Pede de novo só os ativos que falharam.
  void retryFailed() => _again(JourneyReload.failed);

  /// Pede de novo os preços de todos.
  void reevaluate() => _again(JourneyReload.all);

  void _again(JourneyReload reload) {
    // Um segundo toque durante a leitura não a recomeça.
    if (_evaluating == null && _evaluation?.finished == true) _start(reload);
  }

  static bool _ready(JourneyTopsReading reading) =>
      reading.authenticated &&
      reading.revision != null &&
      reading.input?.complete == true;

  void _start([JourneyReload reload = JourneyReload.missing]) {
    final reading = _reading;
    if (!_visible || isClosed || reading == null || !_ready(reading)) return;
    _stop();
    _evaluating =
        _load(
          reading.input!,
          ownerId: reading.ownerId,
          revision: reading.revision!,
          assets: reading.assets,
          reload: reload,
        ).listen((evaluation) {
          _evaluation = evaluation;
          _publish();
        }, onDone: () => _evaluating = null);
  }

  void _stop() {
    unawaited(_evaluating?.cancel());
    _evaluating = null;
  }

  void _publish() {
    final input = _reading?.input, evaluation = _evaluation;
    if (isClosed || input == null || evaluation == null) return;
    // Um ativo sem nada a contar não muda as listas.
    final tops = [
      for (final asset in evaluation.tops)
        if (asset.crossings.isNotEmpty || asset.drops.isNotEmpty) asset,
    ];
    final old = _source, known = evaluation.finished;
    if (_content == null ||
        old == null ||
        old.known != known ||
        old.notEvaluated != evaluation.notEvaluated ||
        !listEquals(old.tops, tops) ||
        old.input != input) {
      _source = (
        input: input,
        tops: tops,
        known: known,
        notEvaluated: evaluation.notEvaluated,
      );
      final journey = _build(input, tops: tops, topsKnown: known);
      _content = JourneyTopsContent(
        journey: journey,
        line: journeyLineView(input.balances, journey.pins),
        tops: journeyTopsView(
          tops,
          notEvaluated: evaluation.notEvaluated,
          settled: known,
        ),
      );
    }
    emit(
      known
          ? JourneyTopsEvaluated(_content!, failed: evaluation.failed.length)
          : JourneyTopsEvaluating(
              _content!,
              done: evaluation.done,
              total: evaluation.total,
            ),
    );
  }

  @override
  Future<void> close() async {
    await _evaluating?.cancel();
    return super.close();
  }
}
