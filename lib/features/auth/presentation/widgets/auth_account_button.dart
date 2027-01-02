import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/copy/measurement_copy.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'account_preference_status.dart';

part 'account_appearance.dart';
part 'account_arrangement.dart';
part 'account_portfolio.dart';

enum _AccountTab { preferences, security, portfolio }

enum AccountPanel { files, products }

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

  /// [security] é o conteúdo da aba Segurança. Vem de `lib/app`: esta feature
  /// não conhece a do modo rua. Com [onSecurity], o painel abre nela.
  static Future<AccountPanel?> show(
    BuildContext context, {
    Widget? security,
    bool onSecurity = false,
    bool useRootNavigator = true,
  }) => showCntRightDrawer<AccountPanel>(
    context: context,
    useRootNavigator: useRootNavigator,
    title: 'Minha conta',
    // Preferências e atalhos: metade de uma janela larga sobraria.
    maxWidth: CntPanelSize.sm.width,
    body: _ControlSheetBody(security: security, onSecurity: onSecurity),
    footer: _signedOut(context.read<AuthBloc>().state)
        ? null
        : const _SignOut(),
  );
}

bool _checking(AuthState auth) =>
    auth.status == AuthStatus.initial || auth.status == AuthStatus.loading;

bool _connected(AuthState auth) => auth.isAuthenticated && !auth.isForbidden;

bool _signedOut(AuthState auth) => !_checking(auth) && !_connected(auth);

class _ControlSheetBody extends StatefulWidget {
  const _ControlSheetBody({this.security, this.onSecurity = false});
  final Widget? security;
  final bool onSecurity;

  @override
  State<_ControlSheetBody> createState() => _ControlSheetBodyState();
}

class _ControlSheetBodyState extends State<_ControlSheetBody> {
  late _AccountTab _tab = widget.security != null && widget.onSecurity
      ? _AccountTab.security
      : _AccountTab.preferences;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final connected = _connected(auth);
    final security = widget.security;
    // Sem conta não há modo rua a configurar.
    final tab = _tab == _AccountTab.security && !connected
        ? _AccountTab.preferences
        : _tab;
    final preferences = tab == _AccountTab.preferences;
    final ownerId = connected ? auth.session.profile.ownerId : null;
    final failed = auth.preferenceStatus == 'failed';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        _Identity(
          profile: auth.session.profile,
          connected: connected,
          loading: _checking(auth),
        ),
        if (auth.isForbidden || (auth.errorMessage != null && !failed))
          CntNotice(
            type: CntNoticeType.error,
            message: auth.isForbidden ? 'Conta sem permissão de acesso.' : 'Falha ao atualizar a conta. Confira sua conexão e tente de novo.',
          ),
        if (_signedOut(auth))
          CntButton(
            label: 'Entrar com Google',
            icon: LucideIcons.logIn,
            expand: true,
            loading: auth.isBusy,
            loadingLabel: 'Conectando…',
            onPressed: () {
              context.read<AuthBloc>().add(
                const AuthSignInWithGoogleRequested(),
              );
              Navigator.of(context).pop();
            },
          ),
        CntUnderlineTabs<_AccountTab>.labels(
          expand: true,
          items: [
            (id: _AccountTab.preferences, label: 'Preferências'),
            if (security != null)
              (id: _AccountTab.security, label: 'Segurança'),
            (id: _AccountTab.portfolio, label: 'Carteira'),
          ],
          iconFor: (tab) => switch (tab) {
            _AccountTab.preferences => CntIcons.filter,
            _AccountTab.security => LucideIcons.shield,
            _AccountTab.portfolio => LucideIcons.wallet,
          },
          disabled: {if (!connected) _AccountTab.security},
          selected: tab,
          onChanged: (tab) => setState(() => _tab = tab),
        ),
        if (connected && failed)
          AccountPreferenceStatus(preferenceStatus: auth.preferenceStatus),
        // As falhas e as ações de recuperação ficam em todas as abas.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ConnectionStatus(ownerId: ownerId, alertsOnly: tab != _AccountTab.portfolio),
            if (preferences)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Appearance(
                    ownerId: auth.session.profile.ownerId,
                    measured: connected
                        ? auth.session.profile.analyticsEnabled
                        : null,
                  ),
                  const _Arrangement(),
                ],
              )
            else if (tab == _AccountTab.security)
              security!
            else
              _PortfolioTools(auth: auth),
          ],
        ),
        if (preferences)
          if (connected &&
              const {
                'saving',
                'confirmed',
                'local',
              }.contains(auth.preferenceStatus))
            AccountPreferenceStatus(preferenceStatus: auth.preferenceStatus),
      ],
    );
  }
}

/// Rodapé do painel.
class _SignOut extends StatelessWidget {
  const _SignOut();

  /// Com uma organização não concluída, pergunta antes: depois da saída não há
  /// conta onde gravar.
  static Future<void> _leave(BuildContext context) async {
    final hub = context.read<ArrangeHub?>();
    if (hub != null && hub.state.active && !await hub.leave()) return;
    if (!context.mounted) return;
    context.read<AuthBloc>().add(const AuthSignOutRequested());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    return Align(
      alignment: Alignment.centerLeft,
      child: CntButton(
        kind: CntButtonKind.dangerGhost,
        label: 'Sair da conta Google',
        icon: LucideIcons.logOut,
        onPressed: !_connected(auth) || _checking(auth) || auth.isBusy
            ? null
            : () => _leave(context),
      ),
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
    final masked = context.select((PrivacyCubit c) => c.state);
    final t = context.cntText;
    return Row(
      spacing: CntSpace.x3,
      children: [
        CntPending(
          loading: loading,
          label: 'Carregando foto',
          placeholder: const CntSkeleton(
            width: CntSize.avatarMd,
            height: CntSize.avatarMd,
            radius: CntRadius.pill,
          ),
          child: CntUserAvatar(
            initials: masked ? '' : profile.initials,
            photoUrl: masked ? null : profile.photoUrl,
          ),
        ),
        Expanded(
          child: CntPending(
            loading: loading,
            label: 'Carregando conta',
            placeholder: const Column(
              spacing: CntSpace.x2,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [CntBone(.58, CntSpace.x4), CntBone(.82, CntSpace.x3)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x0_5,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: CntSpace.x3,
                  runSpacing: CntSpace.x0_5,
                  children: [
                    Text(
                      masked ? 'Conta protegida' : profile.displayName,
                      style: t.sectionTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (connected)
                      const CntBadge(
                        'Conta conectada',
                        tone: CntTone.positive,
                        variant: CntBadgeVariant.dot,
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
