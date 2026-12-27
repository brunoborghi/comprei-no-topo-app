import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
  Widget build(BuildContext context) => AdminPanelPage(
    access: context.select((AuthBloc bloc) => adminAccess(bloc.state)),
  );
}
