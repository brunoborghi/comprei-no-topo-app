import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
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
      subtitle: 'Sincronização Firestore, tema visual, privacidade e atalhos',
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
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c.primarySoft,
                          border: Border.all(
                            color: c.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          profile.initials,
                          style: t.bodySemiBold.copyWith(color: c.accent),
                        ),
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
                                  color:
                                      isCloud ? c.positive : c.textSecondary,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    isCloud
                                        ? profile.email
                                        : 'Modo Visitante (armazenamento local)',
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
                              context
                                  .read<AuthBloc>()
                                  .add(const AuthSignOutRequested());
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
                              context
                                  .read<AuthBloc>()
                                  .add(const AuthSignInWithGoogleRequested());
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

            // 2. Appearance & Privacy Preferences
            Text('Preferências da Interface', style: t.labelSemiBold),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Tema Obsidian Escuro', style: t.bodySemiBold),
                    subtitle: Text(
                      isDark
                          ? 'Obsidian Violet Dark ativo'
                          : 'Editorial Light ativo',
                      style: t.micro,
                    ),
                    value: isDark,
                    onChanged: (_) =>
                        context.read<ThemeCubit>().toggleTheme(),
                  ),
                  Divider(height: 1, color: c.borderSubtle),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Modo Privacidade', style: t.bodySemiBold),
                    subtitle: Text(
                      'Oculta saldos pessoais mantendo cotações públicas visíveis',
                      style: t.micro,
                    ),
                    value: isMasked,
                    onChanged: (_) => context.read<PrivacyCubit>().toggle(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Infrastructure Status (Cloud Run API + Named Firestore)
            Text('Infraestrutura & Sincronização', style: t.labelSemiBold),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Backend Cloud Run API', style: t.label),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: apiOnline ? c.positive : c.warning,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            apiOnline ? 'Online' : 'Offline / Local',
                            style: t.micro.copyWith(
                              fontWeight: FontWeight.w600,
                              color: apiOnline ? c.positive : c.warning,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: c.borderSubtle),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Banco Firestore Nomeado', style: t.label),
                      Text(
                        isCloud ? 'Conectado' : 'Local (Guest)',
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
              label: const Text('Previdência / Produtos Customizados'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                context
                    .read<PortfolioBloc>()
                    .add(const PortfolioLiveQuotesRequested());
                Navigator.of(context).pop();
              },
              icon: const Icon(LucideIcons.refreshCw, size: 15),
              label: const Text('Forçar sincronização de cotações'),
            ),
          ],
        );
      },
    );
  }
}
