import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/app_semantic_colors.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/app_typography.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/privacy_mask_text.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Wave 0 Overview page validating:
/// - Named Firestore `/users/{uid}` real profile sync + Google Sign-In / Guest mode
/// - Cloud Run Express `GET /api/health` live connectivity
/// - Design tokens (Obsidian Dark / Editorial Light), tabular monospace, & selective PrivacyMaskText
class FoundationOverviewPage extends StatelessWidget {
  const FoundationOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<ApiHealthCubit>().checkHealth(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= AppLayoutTokens.tabletMinWidth;
          final horizontalPadding = isWide ? 24.0 : 16.0;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildAuthSyncCard(context),
                const SizedBox(height: 16),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildApiHealthCard(context)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildPrivacyAndTokensCard(context)),
                    ],
                  )
                else ...[
                  _buildApiHealthCard(context),
                  const SizedBox(height: 16),
                  _buildPrivacyAndTokensCard(context),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAuthSyncCard(BuildContext context) {
    final semantic = context.semanticColors;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final profile = state.session.profile;
        final isCloud = state.isAuthenticated;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: isCloud ? semantic.positive : semantic.warning,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isCloud
                            ? 'Sincronizado com Firestore Compartilhado'
                            : 'Sessão não iniciada',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  children: [
                    _KeyValueInfo(
                      label: 'CONTA',
                      value: isCloud
                          ? '${profile.displayName} (${profile.email})'
                          : 'Sessão não iniciada',
                    ),
                    _KeyValueInfo(
                      label: 'DOCUMENTO FIRESTORE',
                      value: isCloud ? '/users/${profile.ownerId}' : 'Local (SharedPreferences)',
                      mono: true,
                    ),
                    _KeyValueInfo(
                      label: 'DATABASE ID',
                      value: EnvConfig.firestoreDatabaseId,
                      mono: true,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    if (!isCloud)
                      FilledButton.icon(
                        onPressed: state.isBusy
                            ? null
                            : () => context
                                .read<AuthBloc>()
                                .add(const AuthSignInWithGoogleRequested()),
                        icon: const Icon(LucideIcons.logIn, size: 18),
                        label: Text(
                          state.isBusy
                              ? 'Conectando...'
                              : 'Entrar com Google e Sincronizar',
                        ),
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: state.isBusy
                            ? null
                            : () => context
                                .read<AuthBloc>()
                                .add(const AuthSignOutRequested()),
                        icon: const Icon(LucideIcons.logOut, size: 18),
                        label: const Text('Sair da conta Google'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildApiHealthCard(BuildContext context) {
    final semantic = context.semanticColors;

    return BlocBuilder<ApiHealthCubit, ApiHealthState>(
      builder: (context, state) {
        final isOnline = state.status == HealthLoadStatus.online;
        final isLoading = state.status == HealthLoadStatus.loading;
        final dotColor = isOnline
            ? semantic.positive
            : isLoading
                ? semantic.info
                : semantic.negative;
        final statusLabel = isOnline
            ? 'Operacional'
            : isLoading
                ? 'Verificando...'
                : 'Offline / Indisponível';

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Backend Cloud Run (/api/health)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Verificar novamente',
                      onPressed: isLoading
                          ? null
                          : () => context.read<ApiHealthCubit>().checkHealth(),
                      icon: const Icon(LucideIcons.refreshCw, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      statusLabel,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: dotColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _KeyValueInfo(
                  label: 'BASE URL',
                  value: EnvConfig.apiBaseUrl,
                  mono: true,
                ),
                const SizedBox(height: 8),
                if (state.health != null) ...[
                  _KeyValueInfo(
                    label: 'SERVIÇO / VERSÃO',
                    value: '${state.health!.service} v${state.health!.version}',
                    mono: true,
                  ),
                  const SizedBox(height: 8),
                  _KeyValueInfo(
                    label: 'IA SERVER-SIDE',
                    value: state.health!.aiConfigured
                        ? 'Configurada (Cloud Run)'
                        : 'Desativada',
                  ),
                ] else if (state.errorMessage != null) ...[
                  Text(
                    state.errorMessage!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: semantic.textSecondary,
                        ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrivacyAndTokensCard(BuildContext context) {
    final semantic = context.semanticColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacidade Seletiva & Tipografia Tabular',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Valores pessoais são mascarados ao ativar o modo privacidade no topo; indicadores públicos de mercado permanecem visíveis.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PATRIMÔNIO (PESSOAL)',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      PrivacyMaskText(
                        AppFormatters.brl(128450.90),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: semantic.textPrimary,
                            ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'IBOVESPA (PÚBLICO)',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      PrivacyMaskText(
                        '131.420 pts (${AppFormatters.percent(1.24)})',
                        isSensitive: false,
                        style: AppTypography.mono(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: semantic.positive,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyValueInfo extends StatelessWidget {
  const _KeyValueInfo({
    required this.label,
    required this.value,
    this.mono = false,
  });

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: semantic.textSecondary,
                letterSpacing: 0.6,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: mono
              ? AppTypography.mono(
                  fontSize: 12.5,
                  color: semantic.textPrimary,
                )
              : Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
