import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/portfolio_issues.dart';
import '../../domain/entities/portfolio_snapshot.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_state.dart';
import '../widgets/management_returns_table.dart';
import '../widgets/portfolio_read_status.dart';

class IssuesLoading extends StatelessWidget {
  const IssuesLoading({super.key});
  @override
  Widget build(BuildContext context) => const CntAreaSkeleton.custom(
    label: 'Consultando pendências',
    child: CntSectionCard(
      child: Column(
        children: [
          CntBone(.5, 18),
          SizedBox(height: 16),
          CntBone(1, 14),
          SizedBox(height: 8),
          CntBone(.75, 14),
        ],
      ),
    ),
  );
}

class PortfolioIssuesPage extends StatelessWidget {
  const PortfolioIssuesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
    if (masked) {
      return const _HiddenIssues(
        'Pendências ocultas pelo modo de privacidade.',
      );
    }
    return BlocBuilder<PortfolioBloc, PortfolioState>(
      buildWhen: (a, b) =>
          a.snapshot != b.snapshot ||
          a.unavailable != b.unavailable ||
          a.pending != b.pending ||
          a.ownerId != b.ownerId ||
          a.transactionStatus != b.transactionStatus,
      builder: (context, state) {
        final data = state.snapshot;
        final empty =
            data.assets.isEmpty &&
            data.transactions.isEmpty &&
            data.returnReport == null;
        if (empty && state.pending) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: IssuesLoading(),
          );
        }
        return IssuesView(
          key: ValueKey(state.ownerId),
          data: data,
          failed: state.unavailable,
          uncertain:
              state.transactionStatus == PortfolioTransactionStatus.uncertain,
        );
      },
    );
  }
}

class _HiddenIssues extends StatelessWidget {
  const _HiddenIssues(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [CntNotice(type: CntNoticeType.info, message: message)],
  );
}

class IssuesView extends StatelessWidget {
  const IssuesView({
    super.key,
    required this.data,
    this.failed = false,
    this.uncertain = false,
  });
  final PortfolioSnapshot data;
  final bool failed, uncertain;
  @override
  Widget build(BuildContext context) {
    final issues = PortfolioIssues(data);
    final daily = data.managementReturns.daily;
    final empty =
        data.transactions.isEmpty && data.assets.isEmpty && daily == null;
    final t = context.cntText;
    final c = context.cnt;
    final groups = {
      for (final automatic in [false, true])
        automatic: IssueKind.values
            .where(
              (kind) =>
                  kind.automatic == automatic &&
                  issues.groups.containsKey(kind),
            )
            .toList(),
    };
    return ListView(
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 680 ? 16 : 24),
      children: [
        if (failed) PortfolioReadFailure(stale: !empty),
        if (uncertain)
          const _IssueMessage(
            icon: LucideIcons.triangleAlert,
            message: 'Confirme o último lançamento',
            detail: 'A gravação ainda não foi confirmada. Confira o extrato antes de enviar a operação novamente.',
          ),
        if (issues.groups.isEmpty && !failed && !uncertain)
          CntNotice(
            type: empty ? CntNoticeType.info : CntNoticeType.success,
            message: empty
                ? 'As pendências aparecerão aqui quando você adicionar investimentos.'
                : 'Nenhuma pendência identificada na última leitura.',
          ),
        for (final group in groups.entries)
          if (group.value.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Row(
                children: [
                  Icon(
                    group.key ? LucideIcons.clock : LucideIcons.listChecks,
                    size: 20,
                    color: group.key ? c.info : c.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        group.key
                            ? 'Aguardando atualização'
                            : 'Para você conferir',
                        style: t.sectionTitle,
                      ),
                    ),
                  ),
                  Text(
                    group.value.length == 1
                        ? '1 grupo'
                        : '${group.value.length} grupos',
                    style: t.label,
                  ),
                ],
              ),
            ),
            for (final kind in group.value) ...[
              if (kind != group.value.first)
                Divider(height: 1, color: c.borderSubtle),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: _IssueCard(
                  key: ValueKey(kind),
                  kind: kind,
                  details: issues.groups[kind]!.toList(),
                ),
              ),
            ],
            const SizedBox(height: 14),
          ],
        if (daily != null) ...[
          Divider(height: 20, color: c.borderSubtle),
          CntSectionCard(
            embedded: true,
            child: Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                shape: const Border(),
                collapsedShape: const Border(),
                title: Text(
                  'Histórico de rentabilidade',
                  style: t.sectionTitle,
                ),
                subtitle: Text(
                  'Consulte os meses e as estimativas da carteira.',
                  style: t.label,
                ),
                children: [
                  ManagementReturnsTable(window: daily, masked: false),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _IssueMessage extends StatelessWidget {
  const _IssueMessage({required this.icon, required this.message, this.detail});
  final IconData icon;
  final String message;
  final String? detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 23,
          color: detail == null ? context.cnt.primary : context.cnt.warning,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: context.cntText.bodySemiBold),
              if (detail case final text?) ...[
                const SizedBox(height: 6),
                Text(text, style: context.cntText.body),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _IssueCard extends StatefulWidget {
  const _IssueCard({super.key, required this.kind, required this.details});
  final IssueKind kind;
  final List<IssueDetail> details;
  @override
  State<_IssueCard> createState() => _IssueCardState();
}

class _IssueCardState extends State<_IssueCard> {
  int visible = 0;
  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final details = widget.details;
    final t = context.cntText;
    return CntSectionCard(
      embedded: true,
      title: kind.title,
      subtitle: kind.effect,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kind.step, style: t.body.copyWith(height: 1.4)),
          const SizedBox(height: 8),
          for (final item in details.take(visible)) ...[
            Divider(color: context.cnt.borderSubtle),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(item.label, style: t.bodySemiBold),
                if (kind.area != null)
                  TextButton(
                    onPressed: () {
                      final uri = switch (kind.area!) {
                        ReviewArea.position => Uri(
                          path: AppDestination.ativos.path,
                          queryParameters: {
                            if (item.ticker != null) 'ticker': item.ticker!,
                          },
                        ),
                        ReviewArea.ledger || ReviewArea.income => Uri(
                          path: kind.area == ReviewArea.ledger
                              ? AppDestination.extrato.path
                              : AppDestination.proventos.path,
                          queryParameters: {
                            if (item.month != null) 'month': item.month!,
                          },
                        ),
                      };
                      context.go(uri.toString());
                    },
                    child: Text(switch (kind.area!) {
                      ReviewArea.position => 'Ver posição',
                      ReviewArea.ledger => 'Ver extrato',
                      ReviewArea.income => 'Ver proventos',
                    }),
                  ),
              ],
            ),
          ],
          Wrap(
            children: [
              if (visible < details.length)
                TextButton(
                  onPressed: () => setState(() => visible += 8),
                  child: Text(
                    visible == 0
                        ? 'Ver detalhes (${details.length})'
                        : 'Ver mais (${details.length - visible})',
                  ),
                ),
              if (visible > 0)
                TextButton(
                  onPressed: () => setState(() => visible = 0),
                  child: const Text('Recolher'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
