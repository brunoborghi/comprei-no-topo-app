import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/custom_products_overlay.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Account, Cloud Firebase Sync, API Health & Preferences ControlSheet
/// using `showCntRightDrawer` (`460px` desktop/tablet, `24px` bottom sheet mobile)
/// aligned 1:1 with `ControlSheet.tsx` (Onda 5).
final class AuthControlSheet {
  const AuthControlSheet._();

  static Future<void> show(BuildContext context) {
    return showCntRightDrawer<void>(
      context: context,
      title: 'Conta, Nuvem & Preferências',
      subtitle: 'Sincronização na nuvem, tema visual, acessibilidade, privacidade e atalhos',
      body: const _ControlSheetBody(),
    );
  }
}

class _ControlSheetBody extends StatelessWidget {
  const _ControlSheetBody();

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final isDark = context.watch<ThemeCubit>().isDark;
    final isMasked = context.watch<PrivacyCubit>().state;
    final a11y = context.watch<A11yCubit>().state;
    final apiOnline =
        context.watch<ApiHealthCubit>().state.status == HealthLoadStatus.online;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final profile = state.session.profile;
        final isCloud = state.isAuthenticated;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Account Identity Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CntUserAvatar(
                        initials: profile.initials,
                        photoUrl: profile.photoUrl,
                        size: 42,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(profile.displayName, style: t.bodySemiBold),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  isCloud
                                      ? LucideIcons.cloud
                                      : LucideIcons.cloudOff,
                                  size: 13,
                                  color: isCloud ? c.positive : c.textSecondary,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    isCloud
                                        ? profile.email
                                        : 'Sessão não iniciada',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.micro.copyWith(
                                      color: isCloud
                                          ? c.positive
                                          : c.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (isCloud)
                    OutlinedButton.icon(
                      onPressed: state.isBusy
                          ? null
                          : () {
                              context.read<AuthBloc>().add(
                                const AuthSignOutRequested(),
                              );
                              Navigator.of(context).pop();
                            },
                      icon: const Icon(LucideIcons.logOut, size: 15),
                      label: const Text('Sair da conta Google'),
                    )
                  else
                    FilledButton.icon(
                      onPressed: state.isBusy
                          ? null
                          : () {
                              context.read<AuthBloc>().add(
                                const AuthSignInWithGoogleRequested(),
                              );
                              Navigator.of(context).pop();
                            },
                      icon: const Icon(LucideIcons.cloud, size: 15),
                      label: Text(
                        state.isBusy
                            ? 'Conectando...'
                            : 'Entrar com Google e Sincronizar',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Appearance, accessibility & privacy
            Text('Preferências da Interface', style: t.labelSemiBold),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PreferenceToggleRow(
                    title: 'Tema grafite sóbrio',
                    subtitle: isDark
                        ? 'Grafite sóbrio ativo'
                        : 'Papel quente ativo',
                    value: isDark,
                    onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                  ),
                  Divider(height: 16, color: c.borderSubtle),
                  _PreferenceToggleRow(
                    title: 'Modo Privacidade',
                    subtitle: 'Oculta saldos pessoais mantendo cotações públicas visíveis',
                    value: isMasked,
                    onChanged: (_) => context.read<PrivacyCubit>().toggle(),
                  ),
                  Divider(height: 16, color: c.borderSubtle),
                  Text('Tamanho de texto', style: t.bodySemiBold),
                  const SizedBox(height: 8),
                  CntSegmentedTabs<int>(
                    expand: true,
                    selected: a11y.textScale,
                    items: const [
                      (id: 100, label: '100'),
                      (id: 115, label: '115'),
                      (id: 130, label: '130'),
                      (id: 150, label: '150'),
                      (id: 200, label: '200'),
                    ],
                    onChanged: (scale) {
                      context.read<A11yCubit>().setTextScale(scale);
                      context.read<AuthBloc>().add(
                        AuthPreferencesRequested(textScale: scale),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _PreferenceToggleRow(
                    title: 'Alto contraste',
                    subtitle: 'Reforça muted, bordas e foco no tema ativo',
                    value: a11y.highContrast,
                    onChanged: (enabled) {
                      context.read<A11yCubit>().setHighContrast(enabled);
                      context.read<AuthBloc>().add(
                        AuthPreferencesRequested(highContrast: enabled),
                      );
                    },
                  ),
                  Divider(height: 16, color: c.borderSubtle),
                  _PreferenceToggleRow(
                    title: 'Reduzir movimento',
                    subtitle: 'Desliga animações contínuas e transições longas',
                    value: a11y.reduceMotion,
                    onChanged: (enabled) {
                      context.read<A11yCubit>().setReduceMotion(enabled);
                      context.read<AuthBloc>().add(
                        AuthPreferencesRequested(reduceMotion: enabled),
                      );
                    },
                  ),
                  Divider(height: 16, color: c.borderSubtle),
                  Text('Densidade', style: t.bodySemiBold),
                  const SizedBox(height: 8),
                  CntSegmentedTabs<AppDensityPreference>(
                    expand: true,
                    selected: a11y.density,
                    items: const [
                      (
                        id: AppDensityPreference.confortavel,
                        label: 'Confortável',
                      ),
                      (id: AppDensityPreference.compacta, label: 'Compacta'),
                    ],
                    onChanged: (density) {
                      context.read<A11yCubit>().setDensity(density);
                      context.read<AuthBloc>().add(
                        AuthPreferencesRequested(density: density),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Cloud & Services Status
            Text('Conexão & Nuvem', style: t.labelSemiBold),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Cotações e IA', style: t.label)),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: apiOnline ? c.positive : c.warning,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          apiOnline ? 'Online' : 'Offline / Local',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.micro.copyWith(
                            fontWeight: FontWeight.w600,
                            color: apiOnline ? c.positive : c.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: c.borderSubtle),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Carteira na Nuvem', style: t.label),
                      ),
                      Text(
                        isCloud ? 'Sincronizada' : 'Local',
                        style: t.micro.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isCloud ? c.positive : c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Quick Data Shortcuts
            Text('Ferramentas & Dados', style: t.labelSemiBold),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                SmartImportExportSheet.show(context);
              },
              icon: const Icon(LucideIcons.fileSpreadsheet, size: 15),
              label: const Text('Importar / Exportar (XLSX, CSV, JSON)'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                CustomProductsOverlay.show(context);
              },
              icon: const Icon(LucideIcons.landmark, size: 15),
              label: const Text('Outros Ativos'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                context.read<PortfolioBloc>().add(
                  const PortfolioLiveQuotesRequested(),
                );
                Navigator.of(context).pop();
              },
              icon: const Icon(LucideIcons.refreshCw, size: 15),
              label: const Text('Forçar sincronização de cotações'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('account_recalculate_portfolio_button'),
              onPressed: () {
                context.read<PortfolioBloc>().add(
                  const PortfolioReconcileRequested(),
                );
                Navigator.of(context).pop();
              },
              icon: const Icon(LucideIcons.rotateCcw, size: 15),
              label: const Text('Recalcular carteira'),
            ),
          ],
        );
      },
    );
  }
}

class _PreferenceToggleRow extends StatelessWidget {
  const _PreferenceToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Semantics(
      toggled: value,
      label: title,
      child: CntPressable(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.bodySemiBold),
                    const SizedBox(height: 2),
                    Text(subtitle, style: t.label),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeThumbColor: c.primaryButtonFg,
                activeTrackColor: c.primaryButtonBg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
