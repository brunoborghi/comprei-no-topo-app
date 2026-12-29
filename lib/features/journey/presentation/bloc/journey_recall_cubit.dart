import 'dart:async';

import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_memory.dart';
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
/// dispensou. Não faz requisição.
@injectable
final class JourneyRecallCubit extends Cubit<JourneyRecallState> {
  JourneyRecallCubit(this._preferences) : super(const JourneyRecallNone());

  final DevicePreferences _preferences;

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
    final memory = !authenticated || input == null || _dismissedBy != null
        ? null
        : JourneyRecall.pick(
            input,
            pins: JourneyEngine.pins(input),
            assets: assets,
            seen: _preferences.journeySeen(ownerId),
          );
    emit(
      memory == null
          ? const JourneyRecallNone()
          : JourneyRecallShown(ownerId, memory),
    );
  }

  /// A lembrança [id] não volta neste aparelho.
  void dismiss(String id) {
    final current = state;
    if (current is! JourneyRecallShown || current.memory.id != id) return;
    _dismissedBy = current.ownerId;
    emit(const JourneyRecallNone());
    unawaited(_preferences.markJourneySeen(current.ownerId, id));
  }
}
