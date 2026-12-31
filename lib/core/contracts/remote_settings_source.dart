import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';

abstract interface class RemoteSettingsSource {
  /// [etag] é o da última resposta desta conta.
  Future<Result<SettingsRead>> read({String? etag, CancellationSignal? signal});
}

sealed class SettingsRead {
  const SettingsRead();
}

/// Nem os valores nem o estado dos mercados mudaram.
final class SettingsUnchanged extends SettingsRead {
  const SettingsUnchanged();
}

final class SettingsChanged extends SettingsRead {
  const SettingsChanged(this.settings, {this.sessions, this.etag});

  final RemoteSettings settings;

  /// Nulo enquanto a API não informa o estado dos mercados.
  final MarketSessions? sessions;
  final String? etag;
}
