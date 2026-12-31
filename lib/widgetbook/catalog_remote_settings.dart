import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/remote_settings_source.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class _Offline implements RemoteSettingsSource {
  const _Offline();

  @override
  Future<Result<SettingsRead>> read({
    String? etag,
    CancellationSignal? signal,
  }) async => const Err(NetworkFailure());
}

/// A configuração da plataforma no catálogo e nos testes, sem rede.
final class CatalogRemoteSettings extends SettingsCubit {
  CatalogRemoteSettings(RemoteSettings settings) : super(const _Offline()) {
    show(settings);
  }

  void show(RemoteSettings settings) =>
      emit(SettingsState(settings: settings, sessions: state.sessions));
}

/// [child] com [settings] em vigor.
class WithSettings extends StatelessWidget {
  const WithSettings(this.settings, {super.key, required this.child});

  final RemoteSettings settings;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider<SettingsCubit>(
    key: ValueKey(settings),
    create: (_) => CatalogRemoteSettings(settings),
    child: child,
  );
}
