import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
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

import 'account_preference_status.dart';

/// Account, Cloud Firebase Sync, API Health & Preferences ControlSheet
/// Usa painel proporcional em tablet e desktop e folha inferior no celular.
/// aligned 1:1 with `ControlSheet.tsx` (Onda 5).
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

  static Future<void> show(BuildContext context) {
    return showCntRightDrawer<void>(
      context: context,
      title: 'Conta e preferências',
      subtitle: 'Conexão, carteira, tema, acessibilidade e privacidade',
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
    final health = context.watch<ApiHealthCubit>().state.status;
    final portfolio = context.watch<PortfolioBloc>().state;
    final checking =
        health == HealthLoadStatus.loading ||
        health == HealthLoadStatus.initial;
    final waiting =
        portfolio.readInProgress ||
        portfolio.status == PortfolioLoadStatus.loading ||
        portfolio.status == PortfolioLoadStatus.refreshing;
    final failed =
        portfolio.readFailed || portfolio.status == PortfolioLoadStatus.failure;
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final checkingAccount =
            state.status == AuthStatus.initial ||
            state.status == AuthStatus.loading;
        final profile = state.session.profile;
        final isCloud = state.isAuthenticated && !state.isForbidden;
        final matches =
            isCloud &&
            portfolio.isAuthenticated &&
            profile.ownerId == portfolio.ownerId;
        final blocked =
            state.isBusy ||
            state.isForbidden ||
            waiting ||
            (isCloud && !matches);
        final label = state.isForbidden
            ? 'Acesso restrito'
            : !isCloud
            ? 'Conta desconectada'
            : !matches || portfolio.status == PortfolioLoadStatus.initial
            ? 'Aguardando carteira'
            : waiting
            ? 'Atualizando…'
            : failed
            ? 'Falha na leitura'
            : portfolio.transactionStatus == PortfolioTransactionStatus.pending
            ? 'Salvando…'
            : portfolio.transactionStatus ==
                  PortfolioTransactionStatus.uncertain
            ? 'Confirmação pendente'
            : 'Dados carregados';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                      CntPending(
                        loading: checkingAccount,
                        label: 'Carregando foto',
                        placeholder: const CntSkeleton(
                          width: 42,
                          height: 42,
                          radius: 21,
                        ),
                        child: CntUserAvatar(
                          initials: isMasked ? "•" : profile.initials,
                          photoUrl: isMasked ? null : profile.photoUrl,
                          size: 42,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CntPending(
                          loading: checkingAccount,
                          label: 'Carregando conta',
                          placeholder: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CntBone(.58, 15),
                              SizedBox(height: 8),
                              CntBone(.82, 12),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isMasked
                                    ? "Conta protegida"
                                    : profile.displayName,
                                style: t.bodySemiBold,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    isCloud
                                        ? LucideIcons.userCheck
                                        : LucideIcons.user,
                                    size: 13,
                                    color: isCloud
                                        ? c.positive
                                        : c.textSecondary,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      isCloud
                                          ? isMasked
                                                ? "E-mail oculto"
                                                : profile.email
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
                      ),
                    ],
                  ),
                  if (!checkingAccount) ...[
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
                          state.isBusy ? 'Conectando...' : 'Entrar com Google',
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Appearance, accessibility & privacy
            if ((state.errorMessage != null &&
                    state.preferenceStatus != 'failed') ||
                state.isForbidden)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  state.isForbidden ? 'Conta sem permissão de acesso.' : 'Falha ao atualizar a conta. Confira sua conexão e tente novamente.',
                  style: t.label.copyWith(color: c.negative),
                ),
              ),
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
                    onChanged: (_) => AuthControlSheet.toggleTheme(context),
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
                    expand: false,
                    selected: a11y.textScale,
                    items: const [
                      (id: 100, label: '100%'),
                      (id: 115, label: '115%'),
                      (id: 130, label: '130%'),
                      (id: 150, label: '150%'),
                      (id: 200, label: '200%'),
                    ],
                    onChanged: (scale) {
                      context.read<A11yCubit>().setTextScale(scale);
                      context.read<AuthBloc>().add(
                        AuthPreferencesRequested(
                          ownerId: context
                              .read<AuthBloc>()
                              .state
                              .session
                              .profile
                              .ownerId,
                          textScale: scale,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _PreferenceToggleRow(
                    title: 'Alto contraste',
                    subtitle: 'Aumenta o contraste de textos, bordas e foco',
                    value: a11y.highContrast,
                    onChanged: (enabled) {
                      context.read<A11yCubit>().setHighContrast(enabled);
                      context.read<AuthBloc>().add(
                        AuthPreferencesRequested(
                          ownerId: context
                              .read<AuthBloc>()
                              .state
                              .session
                              .profile
                              .ownerId,
                          highContrast: enabled,
                        ),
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
                        AuthPreferencesRequested(
                          ownerId: context
                              .read<AuthBloc>()
                              .state
                              .session
                              .profile
                              .ownerId,
                          reduceMotion: enabled,
                        ),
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
                        AuthPreferencesRequested(
                          ownerId: context
                              .read<AuthBloc>()
                              .state
                              .session
                              .profile
                              .ownerId,
                          density: density,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text('Conexão e carteira', style: t.labelSemiBold),
            const SizedBox(height: 8),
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
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      Text('API da plataforma', style: t.label),
                      Text(
                        checking
                            ? 'Verificando…'
                            : health == HealthLoadStatus.online
                            ? 'Online'
                            : 'Indisponível',
                        style: t.labelSemiBold.copyWith(
                          color: checking
                              ? c.textSecondary
                              : health == HealthLoadStatus.online
                              ? c.positive
                              : c.warning,
                        ),
                      ),
                    ],
                  ),
                  if (health == HealthLoadStatus.offline)
                    TextButton(
                      onPressed: context.read<ApiHealthCubit>().checkHealth,
                      child: const Text('Verificar conexão'),
                    ),
                  Divider(height: 24, color: c.borderSubtle),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      Text('Carteira', style: t.label),
                      CntPending(
                        loading:
                            matches && waiting && portfolio.summary == null,
                        label: 'Carregando carteira',
                        placeholder: const CntSkeleton(
                          width: 96,
                          height: 14,
                          radius: 4,
                        ),
                        child: Text(
                          label,
                          style: t.labelSemiBold.copyWith(
                            color: failed ? c.warning : c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (matches && failed && !waiting)
                    TextButton(
                      onPressed: () => context.read<PortfolioBloc>().add(
                        PortfolioSubscriptionRequested(
                          ownerId: portfolio.ownerId,
                          isAuthenticated: true,
                        ),
                      ),
                      child: const Text('Tentar carregar novamente'),
                    ),
                  if (isCloud) ...[
                    Text('Conta conectada', style: t.labelSemiBold),
                    AccountPreferenceStatus(
                      preferenceStatus: state.preferenceStatus,
                    ),
                    if (state.lastPreferenceSync != null)
                      Text(
                        'Última gravação de preferências · ${CntFormat.dateTimeBr(state.lastPreferenceSync)}',
                      ),
                  ],
                  if (matches) ...[
                    Text(
                      'Livro · ${portfolio.snapshot.revision ?? "sem versão"}  ·  Projeção · ${portfolio.snapshot.projectionRevision ?? "pendente"}',
                    ),
                    if (portfolio.snapshot.lastProjectionAt != null)
                      Text(
                        'Projeção atualizada · ${portfolio.snapshot.lastProjectionAt}',
                      ),
                    Text(
                      'Metas · revisão ${portfolio.snapshot.targetRevision}${portfolio.savingTargets
                          ? " · salvando"
                          : portfolio.targetsError != null
                          ? " · falha"
                          : ""}',
                    ),
                  ],
                  if (portfolio.lastQuotesUpdatedAt != null && matches)
                    Text(
                      'Cotações atualizadas às ${portfolio.lastQuotesUpdatedAt!.toLocal().toString().substring(11, 16)}',
                      style: t.micro,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // 4. Quick Data Shortcuts
            Text('Ferramentas & Dados', style: t.labelSemiBold),
            const SizedBox(height: 6),
            Text(
              'Gerencie arquivos, backups e produtos personalizados da carteira.',
              style: t.micro,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: const ButtonStyle(alignment: Alignment.centerLeft),
              onPressed: blocked
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      SmartImportExportSheet.show(context);
                    },
              icon: const Icon(LucideIcons.fileSpreadsheet),
              label: const Text('Importar / Exportar (XLSX, CSV, JSON)'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: const ButtonStyle(alignment: Alignment.centerLeft),
              onPressed: blocked
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      CustomProductsOverlay.show(context);
                    },
              icon: const Icon(LucideIcons.landmark),
              label: const Text('Outros Ativos'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: const ButtonStyle(alignment: Alignment.centerLeft),
              onPressed: blocked
                  ? null
                  : () {
                      context.read<PortfolioBloc>().add(
                        const PortfolioLiveQuotesRequested(),
                      );
                      Navigator.of(context).pop();
                    },
              icon: const Icon(LucideIcons.refreshCw),
              label: const Text('Forçar sincronização de cotações'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: const ButtonStyle(alignment: Alignment.centerLeft),
              key: const Key('account_recalculate_portfolio_button'),
              onPressed: blocked
                  ? null
                  : () {
                      context.read<PortfolioBloc>().add(
                        const PortfolioReconcileRequested(),
                      );
                      Navigator.of(context).pop();
                    },
              icon: const Icon(LucideIcons.rotateCcw),
              label: const Text('Recalcular carteira'),
            ),
            const SizedBox(height: 8),
            Text(
              'O recálculo atualiza a consolidação com o histórico e as curvas de renda fixa. Não cria lançamentos.',
              style: t.micro,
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
