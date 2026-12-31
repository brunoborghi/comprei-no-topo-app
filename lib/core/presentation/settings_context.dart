import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/copy/platform_copy.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A configuração da plataforma, na tela. Sem o [SettingsCubit] acima, valem os
/// padrões do código.
extension SettingsContext on BuildContext {
  /// Na montagem: a tela acompanha a mudança.
  RemoteSettings get settings =>
      watch<SettingsCubit?>()?.state.settings ?? RemoteSettings.defaults;

  /// Num gesto ou no começo da tela: só o valor de agora.
  RemoteSettings get settingsNow =>
      read<SettingsCubit?>()?.state.settings ?? RemoteSettings.defaults;

  /// Por que não dá para importar agora. Nulo quando dá. Com o registro
  /// pausado, a API também recusa a importação.
  String? get importPause {
    final now = settings;
    return now.pauseImports || now.pauseTransactions
        ? PlatformCopy.importsPaused
        : null;
  }

  /// Por que não dá para registrar agora. Nulo quando dá.
  String? get entryPause =>
      settings.pauseTransactions ? PlatformCopy.entriesPaused : null;
}
