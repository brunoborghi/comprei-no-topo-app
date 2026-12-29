import 'dart:async';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_memory.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/repositories/journey_settings_repository.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_recall.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_engine.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_mapper.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class JourneyRecallState extends Equatable {
  const JourneyRecallState();

  @override
  List<Object?> get props => const [];
}

/// Nada a lembrar. A linha não ocupa altura.
final class JourneyRecallNone extends JourneyRecallState {
  const JourneyRecallNone();
}

final class JourneyRecallShown extends JourneyRecallState {
  const JourneyRecallShown(this.ownerId, this.memory);
  final String ownerId;
  final JourneyMemory memory;

  JourneyRecallView get view => journeyRecallView(memory);

  @override
  List<Object?> get props => [ownerId, memory];
}

/// A lembrança da Visão geral, da carteira em memória e do que este aparelho já
/// dispensou. Os fechamentos só são lidos quando o aviso do mês poderia aparecer:
/// do dia 1 ao dia 10, sem ter sido dispensado.
@injectable
final class JourneyRecallCubit extends Cubit<JourneyRecallState> {
  JourneyRecallCubit(this._preferences, this._repository)
    : super(const JourneyRecallNone()) {
    _changes = _repository.changes.listen(_accept);
  }

  final DevicePreferences _preferences;
  final JourneySettingsRepository _repository;
  late final StreamSubscription<JourneySettings> _changes;

  /// O que foi pedido por último, para refazer quando os fechamentos chegam.
  ({
    String ownerId,
    bool authenticated,
    JourneyInput? input,
    List<PortfolioAssetEntity> assets,
  })?
  _shown;

  /// Nulo antes da leitura e quando ela falha: sem ela não há aviso.
  JourneySettings? _settings;

  /// De quem a leitura já foi pedida, e se ela terminou.
  String? _asked;
  bool _settled = false;

  /// Quem já dispensou uma nesta visita: não aparece outra no lugar.
  String? _dismissedBy;

  /// Sem [input], a carteira ainda não chegou.
  void show({
    required String ownerId,
    required bool authenticated,
    required JourneyInput? input,
    required List<PortfolioAssetEntity> assets,
  }) {
    if (_dismissedBy != ownerId) _dismissedBy = null;
    if (_asked != ownerId) {
      _asked = null;
      _settled = false;
      _settings = null;
    }
    _shown = (
      ownerId: ownerId,
      authenticated: authenticated,
      input: input,
      assets: assets,
    );
    if (!authenticated || input == null || _dismissedBy != null) {
      return emit(const JourneyRecallNone());
    }
    final seen = _preferences.journeySeen(ownerId);
    if (!_settled && JourneyRecall.closing(input, seen) != null) {
      if (_asked == null) unawaited(_load(ownerId));
      // Outra lembrança seria trocada em seguida.
      return emit(const JourneyRecallNone());
    }
    final settings = _settings;
    final known = input.withClosings(settings?.closings ?? const []);
    final memory = JourneyRecall.pick(
      known,
      pins: JourneyEngine.pins(known),
      assets: assets,
      seen: seen,
      closingsKnown: settings != null,
    );
    emit(
      memory == null
          ? const JourneyRecallNone()
          : JourneyRecallShown(ownerId, memory),
    );
  }

  Future<void> _load(String owner) async {
    _asked = owner;
    final result = await _repository.read();
    if (isClosed || _asked != owner) return;
    if (result case Success(:final data) when data.ownerId == owner) {
      _settings = data;
    }
    _settled = true;
    _again();
  }

  /// A Travessia gravou: um mês que acabou de ser fechado sai daqui.
  void _accept(JourneySettings settings) {
    if (isClosed || settings.ownerId != _shown?.ownerId) return;
    _asked = settings.ownerId;
    _settings = settings;
    _settled = true;
    _again();
  }

  void _again() {
    if (_shown case final last?) {
      show(
        ownerId: last.ownerId,
        authenticated: last.authenticated,
        input: last.input,
        assets: last.assets,
      );
    }
  }

  /// A lembrança [id] não volta neste aparelho.
  void dismiss(String id) {
    final current = state;
    if (current is! JourneyRecallShown || current.memory.id != id) return;
    _dismissedBy = current.ownerId;
    emit(const JourneyRecallNone());
    unawaited(_preferences.markJourneySeen(current.ownerId, id));
  }

  @override
  Future<void> close() {
    unawaited(_changes.cancel());
    return super.close();
  }
}
