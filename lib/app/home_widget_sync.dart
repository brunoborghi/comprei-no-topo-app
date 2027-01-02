import 'dart:async';

import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Avisa o widget da tela inicial do Android (`HomeWidgetChannel.kt`). Quem lê a
/// carteira e desenha é o Kotlin: daqui só saem a aparência, os valores ocultos,
/// o modo rua, o pedido de atualização e a saída da conta. Nas outras plataformas não faz nada.
class AppHomeWidgetSync extends StatefulWidget {
  const AppHomeWidgetSync({
    super.key,
    required this.onOpenOverview,
    required this.child,
  });

  /// Toque no widget com o app já aberto, em qualquer tela.
  final VoidCallback onOpenOverview;
  final Widget child;

  static const channel = MethodChannel('comprei_no_topo/home_widget');

  @override
  State<AppHomeWidgetSync> createState() => _AppHomeWidgetSyncState();
}

class _AppHomeWidgetSyncState extends State<AppHomeWidgetSync> {
  final bool _supported =
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    if (!_supported) return;
    AppHomeWidgetSync.channel.setMethodCallHandler((call) async {
      if (call.method == 'openOverview' && mounted) widget.onOpenOverview();
    });
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // O widget pode ter sido bloqueado pela rota, e bloqueado ele não lê. O
        // modo vai de novo, e a leitura seguinte confirma.
        _sendLook();
        _refresh();
      },
    );
    _sendLook();
    _refresh();
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    if (_supported) AppHomeWidgetSync.channel.setMethodCallHandler(null);
    super.dispose();
  }

  void _send(String method, [Map<String, bool>? arguments]) {
    if (!_supported) return;
    unawaited(
      AppHomeWidgetSync.channel
          .invokeMethod<void>(method, arguments)
          .then(
            (_) {},
            // O widget é um extra: a falha dele nunca chega à tela do app.
            onError: (Object error) => debugPrint('home_widget: $error'),
          ),
    );
  }

  /// Nulo enquanto a conta não respondeu: o widget mantém o que tem. Uma cópia
  /// deste aparelho basta para bloquear, nunca para desbloquear.
  static bool? _locked(StreetStateView street) =>
      switch (street.account?.settings.enabled) {
        true => true,
        false when !street.loadFailed => false,
        _ => null,
      };

  void _sendLook() => _send('look', {
    'light': context.read<ThemeCubit>().state == ThemeMode.light,
    'highContrast': context.read<A11yCubit>().state.highContrast,
    'masked': context.read<PrivacyCubit>().state,
    'locked': ?_locked(context.read<StreetCubit>().state),
  });

  void _refresh() {
    if (context.read<AuthBloc>().state.isAuthenticated) _send('refresh');
  }

  @override
  Widget build(BuildContext context) {
    if (!_supported) return widget.child;
    return MultiBlocListener(
      listeners: [
        BlocListener<ThemeCubit, ThemeMode>(listener: (_, _) => _sendLook()),
        BlocListener<PrivacyCubit, bool>(listener: (_, _) => _sendLook()),
        BlocListener<A11yCubit, A11yState>(
          listenWhen: (previous, current) =>
              previous.highContrast != current.highContrast,
          listener: (_, _) => _sendLook(),
        ),
        BlocListener<StreetCubit, StreetStateView>(
          listenWhen: (previous, current) =>
              _locked(previous) != _locked(current),
          listener: (_, _) => _sendLook(),
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.isAuthenticated != current.isAuthenticated,
          listener: (_, state) =>
              state.isAuthenticated ? _refresh() : _send('clear'),
        ),
      ],
      child: widget.child,
    );
  }
}
