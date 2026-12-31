import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Liga a leitura da configuração à conta validada e ao primeiro plano.
class AppSettingsSync extends StatefulWidget {
  const AppSettingsSync({super.key, required this.child});

  final Widget child;

  @override
  State<AppSettingsSync> createState() => _AppSettingsSyncState();
}

class _AppSettingsSyncState extends State<AppSettingsSync> {
  late final AppLifecycleListener _lifecycle;

  static String? _owner(AuthState state) =>
      state.isAuthenticated ? state.session.profile.ownerId : null;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsCubit>();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) =>
          settings.setForeground(state == AppLifecycleState.resumed),
    );
    _follow(context.read<AuthBloc>().state);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _follow(AuthState state) {
    final settings = context.read<SettingsCubit>();
    final owner = _owner(state);
    owner == null ? settings.signedOut() : settings.signedIn(owner);
  }

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
    listenWhen: (previous, current) => _owner(previous) != _owner(current),
    listener: (_, state) => _follow(state),
    child: widget.child,
  );
}
