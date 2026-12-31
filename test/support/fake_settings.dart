import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const marketOpen = MarketSession(open: true);

MarketSessions marketSessions({
  MarketSession b3 = marketOpen,
  MarketSession us = marketOpen,
  MarketSession fx = marketOpen,
}) => MarketSessions(b3: b3, us: us, fx: fx, crypto: marketOpen);

/// A configuração que a tela enxerga, trocada pelo teste.
class FakeSettings extends Cubit<SettingsState> implements SettingsCubit {
  FakeSettings({
    RemoteSettings settings = RemoteSettings.defaults,
    MarketSessions? sessions,
  }) : super(
         SettingsState(
           settings: settings,
           sessions: sessions ?? marketSessions(),
         ),
       );

  void change({RemoteSettings? settings, MarketSessions? sessions}) => emit(
    SettingsState(
      settings: settings ?? state.settings,
      sessions: sessions ?? state.sessions,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
