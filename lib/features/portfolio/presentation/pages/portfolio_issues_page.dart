import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/portfolio_issues.dart';
import '../../domain/entities/portfolio_snapshot.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_state.dart';
import '../widgets/management_returns_table.dart';
import '../widgets/portfolio_issue_details.dart';

import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart'
    show PortfolioRefresh;
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';

class IssuesLoading extends StatelessWidget {
  const IssuesLoading({super.key});
  @override
  Widget build(BuildContext context) => CntAreaSkeleton.custom(
    label: 'Consultando pendências',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.cntDensity.sectionGap,
      children: [
        // A frase de abertura.
        CntBone(.6, MediaQuery.textScalerOf(context).scale(CntSpace.x5)),
        const CntSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x3,
            children: [
              CntBone(.35, CntSpace.x4),
              CntBone(.72, CntSpace.x5),
              CntBone(1, CntSpace.x4),
              CntBone(.85, CntSpace.x4),
              CntBone(.4, CntSize.touch),
            ],
          ),
        ),
      ],
    ),
  );
}

class PortfolioIssuesPage extends StatelessWidget {
  const PortfolioIssuesPage({super.key});

  @override
  Widget build(BuildContext context) {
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
            data.returnReport == null &&
            data.dividendsSummary == null;
        final uncertain =
            state.transactionStatus == PortfolioTransactionStatus.uncertain;
        if (empty && state.pending && !uncertain) {
          return const CntPageScaffold(
            notice: CntOfflineNotice(),
            status: CntPageStatus.loading,
            loading: Align(
              alignment: Alignment.topCenter,
              child: IssuesLoading(),
            ),
            body: [],
          );
        }
        return IssuesView(
          key: ValueKey(state.ownerId),
          data: data,
          failed: state.unavailable,
          uncertain: uncertain,
        );
      },
    );
  }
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

  void _retry(BuildContext context) => context.read<PortfolioRefresh>().retry(
    context.read<PortfolioFeed>().state,
  );

  @override
  Widget build(BuildContext context) {
    final issues = PortfolioIssues(data, uncertain: uncertain);
    final groups = issues.groups;
    final daily = data.managementReturns.daily;
    final empty =
        data.transactions.isEmpty &&
        data.assets.isEmpty &&
        daily == null &&
        groups.isEmpty;
    if (failed && empty) {
      return CntPageScaffold(
        status: CntPageStatus.error,
        error: CntLoadFailure(
          subject: 'a carteira',
          cause: ConnectionScope.offlineOf(context)
              ? 'Você está sem conexão.'
              : null,
          size: CntStateSize.page,
          onRetry: () => _retry(context),
        ),
        body: const [],
      );
    }
    // Use the same first actionable issue as the overview link.
    final review = groups.keys.where((k) => !k.automatic).toList();
    final automatic = IssueKind.values
        .where((k) => k.automatic && groups.containsKey(k))
        .toList();
    final main = review.isNotEmpty
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: context.cntDensity.listGap,
            children: [
              Wrap(
                spacing: CntSpace.x2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'A conferir',
                      style: context.cntText.sectionTitle,
                    ),
                  ),
                  CntCount(issues.toCheck),
                ],
              ),
              for (final kind in review)
                CntCardSurface(
                  key: ValueKey(kind),
                  tone: kind == review.first
                      ? CntCardTone.featured
                      : CntCardTone.standard,
                  padding: const EdgeInsets.all(CntSpace.x5),
                  child: _review(
                    context,
                    kind,
                    groups[kind]!.toList(),
                    first: kind == review.first,
                  ),
                ),
            ],
          )
        : failed
        ? null
        : CntCardSurface(
            child: empty
                ? CntEmptyState(
                    title: 'Sua carteira ainda está vazia',
                    message: 'Depois do primeiro registro, você verá aqui o que precisa de conferência.',
                    actionLabel: 'Ir para Meus ativos',
                    onAction: () => context.go(AppDestination.ativos.path),
                  )
                : CntEmptyState(
                    kind: CntEmptyKind.done,
                    title: 'Tudo em dia',
                    message: automatic.isEmpty
                        ? 'Na última atualização, não encontramos pendências na carteira.'
                        : 'Os avisos desta tela dependem de dados externos. Você pode acompanhar as atualizações sem fazer novos registros.',
                  ),
          );
    final updates = automatic.isEmpty
        ? null
        : CntSectionCard(
            title: 'Atualizações automáticas',
            subtitle: 'Sem ação da sua parte',
            child: CntDisclosureGroup(
              children: [
                for (final kind in automatic)
                  _update(context, kind, groups[kind]!.toList()),
              ],
            ),
          );
    final beside =
        main != null &&
        updates != null &&
        MediaQuery.sizeOf(context).width >= CntBreakpoint.desktop.min &&
        MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    return CntPageScaffold(
      notice: PortfolioReadNotice(failed: failed),
      lead: [
        // Depois de uma falha, a falta de pendências não está confirmada.
        ?CntLeadLine.optional(
          empty || (failed && review.isEmpty)
              ? CntReadout.none
              : issuesLead(
                  toCheck: issues.toCheck,
                  automatic: issues.automatic,
                ),
        ),
      ],
      body: [?main, if (!beside) ?updates],
      aside: beside ? [updates] : const [],
      after: [
        if (daily != null && daily.months.isNotEmpty)
          CntSectionCard(
            title: 'Histórico de rentabilidade',
            collapsible: true,
            initiallyExpanded: false,
            // Só percentuais: continua à vista com os valores ocultos.
            child: ManagementReturnsTable(window: daily),
          ),
      ],
    );
  }
}

Widget _review(
  BuildContext context,
  IssueKind kind,
  List<IssueDetail> items, {
  required bool first,
}) {
  final c = context.cnt, t = context.cntText;
  final steps = [kind.step, ?kind.secondStep];
  final compact = MediaQuery.sizeOf(context).width < CntBreakpoint.medium.min;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        spacing: CntSpace.x2,
        children: [
          Icon(
            kind == IssueKind.unconfirmed
                ? LucideIcons.triangleAlert
                : items.length == 1 && items.single.month != null
                ? LucideIcons.calendarDays
                : LucideIcons.bookmark,
            size: CntSize.iconSm,
            color: kind == IssueKind.unconfirmed ? c.warning : c.primary,
          ),
          Expanded(
            child: Text(
              items.length == 1
                  ? items.single.label
                  : kind.quantity(items.length),
              style: t.labelStrong.copyWith(color: c.primary),
            ),
          ),
        ],
      ),
      const SizedBox(height: CntSpace.x2),
      Semantics(header: true, child: Text(kind.title, style: t.sectionTitle)),
      const SizedBox(height: CntSpace.x1),
      CntReadingWidth(
        child: Text(
          kind.effect,
          style: t.body.copyWith(color: c.textSecondary),
        ),
      ),
      const SizedBox(height: CntSpace.x3),
      CntDisclosure(
        title: 'Conferência',
        initiallyExpanded: first,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, step) in steps.indexed)
              CntStepHeading(
                number: i + 1,
                title: steps.length == 1
                    ? 'O que fazer'
                    : i == 0
                    ? 'Primeiro'
                    : 'Depois',
                state: CntStepState.pending,
                last: i == steps.length - 1,
                child: CntReadingWidth(child: Text(step, style: t.body)),
              ),
          ],
        ),
      ),
      const SizedBox(height: CntSpace.x3),
      if (items.length == 1)
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: compact ? double.infinity : null,
            child: IssueLink(kind: kind, item: items.single, primary: first),
          ),
        )
      else
        IssueDetails(kind: kind, items: items),
    ],
  );
}

Widget _update(BuildContext context, IssueKind kind, List<IssueDetail> items) {
  final t = context.cntText;
  final single = items.length == 1;
  return CntDisclosure(
    key: ValueKey(kind),
    title: kind.title,
    summary: Text(single ? items.single.label : kind.quantity(items.length)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        CntReadingWidth(
          child: Text(
            kind == IssueKind.sourceDivergence
                ? sourceDivergenceText(playful: CntVoice.of(context).playful)
                : kind.effect,
            style: t.body,
          ),
        ),
        CntReadingWidth(
          child: Text(
            kind.step,
            style: t.label.copyWith(color: context.cnt.textSecondary),
          ),
        ),
        if (!single)
          IssueDetails(kind: kind, items: items)
        else if (kind.area != null)
          Align(
            alignment: Alignment.centerLeft,
            child: IssueLink(kind: kind, item: items.single),
          ),
      ],
    ),
  );
}
