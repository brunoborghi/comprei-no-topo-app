import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum AdminAccess { checking, restricted, allowed }

/// Dedicated administrative console (`/admin`), accessible exclusively to
/// users with `isAdmin == true` (RBAC).
class AdminPanelPage extends StatelessWidget {
  const AdminPanelPage({super.key, required this.access});
  final AdminAccess access;

  @override
  Widget build(BuildContext context) => CntPageScaffold(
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
    body: [AdminStatusCard(checkingAccess: access == AdminAccess.checking)],
  );
}

class AdminStatusCard extends StatelessWidget {
  const AdminStatusCard({super.key, required this.checkingAccess});
  final bool checkingAccess;

  @override
  Widget build(BuildContext context) {
    final health = checkingAccess
        ? HealthLoadStatus.initial
        : context.select<ApiHealthCubit, HealthLoadStatus>(
            (cubit) => cubit.state.status,
          );
    return CntSectionCard(
      key: const Key('admin_api_health_card'),
      embedded: true,
      title: 'Administração da plataforma',
      subtitle: checkingAccess
          ? 'Verificando acesso à administração'
          : 'Acompanhe a disponibilidade da API e confira seu acesso.',
      action: checkingAccess
          ? null
          : CntButton.secondary(
              label: 'Verificar conexão',
              icon: CntIcons.refresh,
              loading: health == HealthLoadStatus.loading,
              loadingLabel: 'Verificando…',
              onPressed: context.read<ApiHealthCubit>().checkHealth,
            ),
      child: CntStatStrip(
        // "Dados compartilhados" cabe sem encolher.
        minItemWidth: 280,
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
          const CntMetric(label: 'Escopo', value: Text('Dados compartilhados')),
          CntMetric(
            label: 'Perfil',
            value: checkingAccess ? null : const Text('Administrador'),
          ),
        ],
      ),
    );
  }
}
