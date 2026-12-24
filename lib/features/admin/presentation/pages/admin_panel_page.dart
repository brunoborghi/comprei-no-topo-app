import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_dividend_repository.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/cubit/dividend_reconciliation_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/dividend_reconciliation_panel.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Dedicated administrative console (`/admin`), accessible exclusively to
/// users with `isAdmin == true` (RBAC).
class AdminPanelPage extends StatelessWidget {
  const AdminPanelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthBloc>().state;
    if (account.status == AuthStatus.initial ||
        account.status == AuthStatus.loading) {
      return const SingleChildScrollView(
        child: CntAreaSkeleton.compact(
          metrics: 3,
          label: 'Verificando acesso à administração',
        ),
      );
    }
    final isAdmin =
        account.isAdmin && account.isAuthenticated && !account.isForbidden;
    if (!isAdmin) {
      return _AdminRestrictedView();
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<MarketIntelligenceCubit>(
          create: (_) => getIt<MarketIntelligenceCubit>()..loadDumps(),
        ),
        BlocProvider<DividendReconciliationCubit>(
          create: (_) =>
              DividendReconciliationCubit(getIt<AdminDividendRepository>()),
        ),
      ],
      child: const _AdminPanelContent(),
    );
  }
}

class _AdminRestrictedView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: CntSectionCard(
            key: const Key('admin_page_restricted'),
            title: 'Acesso Restrito',
            subtitle: 'Área exclusiva para administradores da plataforma',
            child: Row(
              children: [
                Icon(LucideIcons.shieldAlert, color: c.negative, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Sua conta não possui permissão de administrador para gerenciar dumps e snapshots globais.',
                    style: t.body.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminPanelContent extends StatelessWidget {
  const _AdminPanelContent();

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 768;
    final c = context.cnt;
    final t = context.cntText;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isWide ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BlocBuilder<ApiHealthCubit, ApiHealthState>(
            builder: (context, health) {
              final online = health.status == HealthLoadStatus.online;
              return CntSectionCard(
                key: const Key('admin_api_health_card'),
                title: 'Administração da plataforma',
                subtitle: 'Alterações em fontes, arquivos e snapshots afetam todos os investidores.',
                child: Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    if (health.status == HealthLoadStatus.offline)
                      OutlinedButton(
                        onPressed: context.read<ApiHealthCubit>().checkHealth,
                        child: const Text('Verificar conexão'),
                      ),
                    _AdminMetricPill(
                      icon: LucideIcons.server,
                      label: 'Status da API',
                      value: online
                          ? 'Online'
                          : health.status == HealthLoadStatus.offline
                          ? 'Indisponível'
                          : 'Verificando…',
                      color: online ? c.positive : c.warning,
                    ),
                    _AdminMetricPill(
                      icon: LucideIcons.database,
                      label: 'Escopo',
                      value: 'Dados compartilhados',
                      color: c.primary,
                    ),
                    _AdminMetricPill(
                      icon: LucideIcons.shieldCheck,
                      label: 'Perfil',
                      value: 'Administrador',
                      color: c.info,
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          const DividendReconciliationPanel(),
          const SizedBox(height: 16),
          const DumpsHubTab(),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderSubtle),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.info, size: 16, color: c.textSecondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Dados ingeridos nesta área alimentam os snapshots compartilhados de mercado e proventos para todos os investidores da plataforma.',
                    style: t.micro.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _AdminMetricPill extends StatelessWidget {
  const _AdminMetricPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
