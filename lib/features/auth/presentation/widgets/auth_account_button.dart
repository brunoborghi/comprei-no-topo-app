import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/custom_products_overlay.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'account_preference_status.dart';

part 'account_appearance.dart';
part 'account_portfolio.dart';

enum _AccountTab { preferences, portfolio }

enum _AccountPanel { files, products }

final class AuthControlSheet {
  const AuthControlSheet._();

  static void toggleTheme(BuildContext context) {
    final theme = context.read<ThemeCubit>();
    theme.toggleTheme();
    final auth = context.read<AuthBloc?>();
    if (auth != null && auth.state.isAuthenticated) {
      auth.add(
        AuthPreferencesRequested(
          ownerId: auth.state.session.profile.ownerId,
          theme: AppThemePreference.fromContract(theme.contractValue),
        ),
      );
    }
  }

  static Future<void> show(BuildContext context) async {
    final next = await showCntRightDrawer<_AccountPanel>(
      context: context,
      title: 'Minha conta',
      maxWidth: 504,
      body: const _ControlSheetBody(),
    );
    // Open follow-up tools from the caller, after the account route closes.
    if (!context.mounted || next == null) return;
    switch (next) {
      case _AccountPanel.files:
        await SmartImportExportSheet.show(context);
      case _AccountPanel.products:
        await CustomProductsOverlay.show(context);
    }
  }
}

class _ControlSheetBody extends StatefulWidget {
  const _ControlSheetBody();

  @override
  State<_ControlSheetBody> createState() => _ControlSheetBodyState();
}

class _ControlSheetBodyState extends State<_ControlSheetBody> {
  _AccountTab _tab = _AccountTab.preferences;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final checking =
        auth.status == AuthStatus.initial || auth.status == AuthStatus.loading;
    final connected = auth.isAuthenticated && !auth.isForbidden;
    final c = context.cnt;
    final preferences = _tab == _AccountTab.preferences;
    final ownerId = connected ? auth.session.profile.ownerId : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Identity(
          profile: auth.session.profile,
          connected: connected,
          loading: checking,
        ),
        if (auth.isForbidden ||
            (auth.errorMessage != null &&
                auth.preferenceStatus != 'failed')) ...[
          const SizedBox(height: 12),
          CntNotice(
            type: CntNoticeType.error,
            message: auth.isForbidden ? 'Conta sem permissão de acesso.' : 'Falha ao atualizar a conta. Confira sua conexão e tente novamente.',
          ),
        ],
        if (!checking && !connected) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: auth.isBusy
                ? null
                : () {
                    context.read<AuthBloc>().add(
                      const AuthSignInWithGoogleRequested(),
                    );
                    Navigator.of(context).pop();
                  },
            icon: const Icon(LucideIcons.logIn, size: 16),
            label: Text(auth.isBusy ? 'Conectando…' : 'Entrar com Google'),
          ),
        ],
        const SizedBox(height: 14),
        CntUnderlineTabs<_AccountTab>.labels(
          expand: true,
          items: const [
            (id: _AccountTab.preferences, label: 'Preferências'),
            (id: _AccountTab.portfolio, label: 'Carteira'),
          ],
          iconFor: (tab) => tab == _AccountTab.preferences
              ? LucideIcons.slidersHorizontal
              : LucideIcons.wallet,
          selected: _tab,
          onChanged: (tab) => setState(() => _tab = tab),
        ),
        if (connected && auth.preferenceStatus == 'failed')
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: AccountPreferenceStatus(
              preferenceStatus: auth.preferenceStatus,
            ),
          ),
        // Loading and recovery actions remain accessible on both tabs.
        _ConnectionStatus(ownerId: ownerId, alertsOnly: preferences),
        if (preferences) ...[
          const SizedBox(height: 18),
          _Appearance(ownerId: auth.session.profile.ownerId),
          if (connected &&
              const {
                'saving',
                'confirmed',
                'local',
              }.contains(auth.preferenceStatus))
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: AccountPreferenceStatus(
                preferenceStatus: auth.preferenceStatus,
              ),
            ),
        ] else
          _PortfolioTools(auth: auth),
        if (connected && !checking) ...[
          Divider(
            height: 26,
            color: c.highContrast ? c.borderStrong : c.borderSubtle,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: c.textSecondary),
              onPressed: auth.isBusy
                  ? null
                  : () {
                      context.read<AuthBloc>().add(
                        const AuthSignOutRequested(),
                      );
                      Navigator.of(context).pop();
                    },
              icon: const Icon(LucideIcons.logOut, size: 17),
              label: const Text('Sair da conta Google'),
            ),
          ),
        ],
      ],
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({
    required this.profile,
    required this.connected,
    required this.loading,
  });
  final UserProfileEntity profile;
  final bool connected, loading;

  @override
  Widget build(BuildContext context) {
    final masked = context.watch<PrivacyCubit>().state;
    final c = context.cnt;
    final t = context.cntText;
    return Row(
      spacing: 14,
      children: [
        CntPending(
          loading: loading,
          label: 'Carregando foto',
          placeholder: const CntSkeleton(width: 48, height: 48, radius: 24),
          child: CntUserAvatar(
            initials: masked ? '' : profile.initials,
            photoUrl: masked ? null : profile.photoUrl,
            size: 48,
          ),
        ),
        Expanded(
          child: CntPending(
            loading: loading,
            label: 'Carregando conta',
            placeholder: const Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [CntBone(.58, 15), CntBone(.82, 12)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 3,
                  children: [
                    Text(
                      masked ? 'Conta protegida' : profile.displayName,
                      style: t.sectionTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (connected)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 5,
                        children: [
                          Icon(
                            LucideIcons.circleCheck,
                            size: 14,
                            color: c.positive,
                          ),
                          Flexible(
                            child: Text(
                              'Conta conectada',
                              style: t.micro.copyWith(color: c.positive),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Text(
                  !connected
                      ? 'Sessão não iniciada'
                      : masked
                      ? 'E-mail oculto'
                      : profile.email,
                  style: t.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
