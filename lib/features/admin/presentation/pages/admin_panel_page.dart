import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_settings_bloc.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/admin_tabs.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/admin_access_tab.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/admin_history_tab.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/admin_settings_tab.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/admin_usage_tab.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum AdminAccess { checking, restricted, allowed }

/// A administração da plataforma (`/admin`), só para quem tem o perfil.
class AdminPanelPage extends StatelessWidget {
  const AdminPanelPage({super.key, required this.access, this.tab, this.onTab})
    : assert((tab == null) == (onTab == null));
  final AdminAccess access;

  /// Nula, a página tem só o estado da API, sem abas. Com ela, quem monta a
  /// página fornece os blocs das outras abas.
  final AdminTab? tab;
  final ValueChanged<AdminTab>? onTab;

  @override
  Widget build(BuildContext context) {
    final tab = access == AdminAccess.allowed ? this.tab : null;
    final pending =
        tab == AdminTab.settings &&
        context.select<AdminSettingsBloc, bool>(
          (bloc) => switch (bloc.state) {
            AdminSettingsReady(:final pending) => pending.isNotEmpty,
            _ => false,
          },
        );
    return CntPageScaffold(
      tabs: tab == null
          ? null
          : CntUnderlineTabs<AdminTab>.labels(
              items: [
                for (final tab in AdminTab.values) (id: tab, label: tab.label),
              ],
              selected: tab,
              onChanged: onTab!,
            ),
      controls: tab == AdminTab.usage ? const AdminUsagePeriod() : null,
      notice: CntOfflineNotice(
        onRetry: access == AdminAccess.allowed
            ? () => context.read<ApiHealthCubit>().checkHealth()
            : null,
      ),
      status: access == AdminAccess.restricted
          ? CntPageStatus.empty
          : CntPageStatus.ready,
      empty: const CntEmptyState(
        key: Key('admin_page_restricted'),
        kind: CntEmptyKind.unavailable,
        size: CntStateSize.page,
        title: 'Acesso restrito',
        message: 'Sua conta não tem permissão para acessar a administração da plataforma.',
      ),
      footer: pending ? const AdminSettingsBar() : null,
      body: [
        switch (tab) {
          null || AdminTab.status => AdminStatusCard(
            checkingAccess: access == AdminAccess.checking,
          ),
          AdminTab.settings => const AdminSettingsTab(),
          AdminTab.access => const AdminAccessTab(),
          AdminTab.usage => const AdminUsageTab(),
          AdminTab.history => const AdminHistoryTab(),
        },
      ],
    );
  }
}

class AdminStatusCard extends StatefulWidget {
  const AdminStatusCard({super.key, required this.checkingAccess});
  final bool checkingAccess;

  @override
  State<AdminStatusCard> createState() => _AdminStatusCardState();
}

class _AdminStatusCardState extends State<AdminStatusCard> {
  /// A última resposta foi uma falha. Vale também enquanto se verifica de novo,
  /// para o aviso e o botão em foco não sumirem durante a espera.
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    final checking = widget.checkingAccess;
    final health = checking
        ? HealthLoadStatus.initial
        : context.select<ApiHealthCubit, HealthLoadStatus>(
            (cubit) => cubit.state.status,
          );
    if (health != HealthLoadStatus.loading) {
      _failed = health == HealthLoadStatus.offline;
    }
    // Sem rede, o aviso do topo já diz o que houve e traz a ação.
    final failed = _failed && !ConnectionScope.offlineOf(context);
    CntButton verify(CntButtonKind kind, CntControlSize size) => CntButton(
      kind: kind,
      size: size,
      label: 'Verificar conexão',
      icon: CntIcons.refresh,
      loading: health == HealthLoadStatus.loading,
      loadingLabel: 'Verificando…',
      onPressed: context.read<ApiHealthCubit>().checkHealth,
    );
    return CntSectionCard(
      key: const Key('admin_api_health_card'),
      embedded: true,
      title: 'Administração da plataforma',
      subtitle: checking ? 'Verificando acesso à administração' : null,
      action: checking || failed
          ? null
          : verify(CntButtonKind.secondary, CntControlSize.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [
          if (failed)
            CntReadingWidth(
              child: CntNotice(
                type: CntNoticeType.warning,
                title: 'A API não respondeu',
                message: 'Cotações, proventos e análises podem não atualizar. Verifique de novo em alguns minutos.',
                action: verify(CntButtonKind.ghost, CntControlSize.sm),
              ),
            ),
          CntStatStrip(
            // "Dados compartilhados" cabe sem encolher.
            minItemWidth: 280,
            maxItemWidth: CntStatStrip.itemMax,
            children: [
              CntMetric(
                label: 'Estado da API',
                value: switch (health) {
                  HealthLoadStatus.online => const CntBadge(
                    'Online',
                    tone: CntTone.positive,
                  ),
                  HealthLoadStatus.offline => const CntBadge(
                    'Indisponível',
                    tone: CntTone.warning,
                  ),
                  _ => null,
                },
              ),
              const CntMetric(
                label: 'Escopo',
                value: Text('Dados compartilhados'),
              ),
              CntMetric(
                label: 'Perfil',
                value: checking ? null : const Text('Administrador'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
