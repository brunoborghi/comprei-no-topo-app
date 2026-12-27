import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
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
    return ListView(
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 680 ? 16 : 24),
      children: [
        if (failed) PortfolioReadFailure(stale: !empty),
        if (uncertain)
          const CntSectionCard(
            title: 'Confirme o último lançamento',
            child: Text(
              'A gravação ainda não foi confirmada. Confira o extrato antes de enviar a operação novamente.',
            ),
          ),
        if (issues.groups.isEmpty && !failed && !uncertain)
          CntNotice(
            type: empty ? CntNoticeType.info : CntNoticeType.success,
            message: empty
                ? 'As pendências aparecerão aqui quando você adicionar investimentos.'
                : 'Nenhuma pendência identificada na última leitura.',
          ),
        for (final automatic in [false, true])
          if (issues.groups.keys.any((k) => k.automatic == automatic)) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12, top: 8),
              child: Text(
                automatic ? 'Aguardando atualização' : 'Para você conferir',
                style: t.sectionTitle,
              ),
            ),
            for (final kind in IssueKind.values)
              if (kind.automatic == automatic &&
                  issues.groups.containsKey(kind))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _IssueCard(
                    key: ValueKey(kind),
                    kind: kind,
                    details: issues.groups[kind]!.toList(),
                  ),
                ),
          ],
        if (daily != null) ...[
          const SizedBox(height: 12),
          CntSectionCard(
            child: Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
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
      title: kind.title,
      subtitle: kind.effect,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kind.step, style: t.body),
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
                          path: AppDestination.proventos.path,
                          queryParameters: {
                            if (kind.area == ReviewArea.ledger)
                              'tab': 'extrato',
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
