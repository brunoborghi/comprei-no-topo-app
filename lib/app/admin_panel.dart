import 'dart:async';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_access_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_history_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_settings_bloc.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_usage_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/admin_tabs.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

AdminAccess adminAccess(AuthState account) {
  if (account.status == AuthStatus.initial ||
      account.status == AuthStatus.loading) {
    return AdminAccess.checking;
  }
  return account.isAdmin && account.isAuthenticated && !account.isForbidden
      ? AdminAccess.allowed
      : AdminAccess.restricted;
}

class AppAdminPanelPage extends StatelessWidget {
  const AppAdminPanelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final (access, self) = context.select(
      (AuthBloc bloc) => (
        adminAccess(bloc.state),
        bloc.state.session.backendAuth?.email ?? '',
      ),
    );
    final loadSettings = ScreenFactory.loadAdminSettings();
    final saveSettings = ScreenFactory.saveAdminSettings();
    final history = ScreenFactory.loadSettingsHistory();
    final brapi = ScreenFactory.loadBrapiUsage();
    final ai = ScreenFactory.loadAiUsage();
    final loadAccess = ScreenFactory.loadAccessLists();
    final saveAccess = ScreenFactory.saveAccessLists();
    if (access != AdminAccess.allowed ||
        GoRouter.maybeOf(context) == null ||
        loadSettings == null ||
        saveSettings == null ||
        history == null ||
        brapi == null ||
        ai == null ||
        loadAccess == null ||
        saveAccess == null) {
      return AdminPanelPage(access: access);
    }
    // Os blocs vivem acima das abas: trocar de aba não perde o que está
    // pendente. Trocar de conta começa tudo de novo.
    return MultiBlocProvider(
      key: ValueKey(self),
      providers: [
        BlocProvider(
          create: (context) {
            final app = context.read<SettingsCubit?>();
            return AdminSettingsBloc(
              load: loadSettings,
              save: saveSettings,
              onSaved: () {
                if (app != null) unawaited(app.refresh());
              },
            );
          },
        ),
        BlocProvider(
          create: (_) =>
              AdminAccessCubit(load: loadAccess, save: saveAccess, self: self),
        ),
        BlocProvider(
          create: (_) => AdminUsageCubit(brapi: brapi, ai: ai),
        ),
        BlocProvider(create: (_) => AdminHistoryCubit(history)),
      ],
      child: AdminPanelPage(
        access: access,
        tab: AdminTab.parse(
          GoRouterState.of(context).uri.queryParameters['tab'],
        ),
        onTab: (tab) => context.go(tab.path),
      ),
    );
  }
}
