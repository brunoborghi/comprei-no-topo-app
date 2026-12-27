import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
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
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';

class IssuesLoading extends StatelessWidget {
  const IssuesLoading({super.key});
  @override
  Widget build(BuildContext context) => const CntAreaSkeleton.custom(
    label: 'Consultando pendências',
    child: CntSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          CntBone(.35, 14),
          CntBone(.72, 20),
          CntBone(1, 14),
          CntBone(.85, 14),
          CntBone(.4, 44),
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
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatusCard(
            icon: LucideIcons.eyeOff,
            title: 'Pendências ocultas',
            detail: 'Para consultar sua carteira, desative o modo de privacidade pelo ícone de olho no topo da tela.',
            color: context.cnt.primary,
          ),
        ],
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
            data.returnReport == null &&
            data.dividendsSummary == null;
        final uncertain =
            state.transactionStatus == PortfolioTransactionStatus.uncertain;
        if (empty && state.pending && !uncertain) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: const [IssuesLoading()],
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

  @override
  Widget build(BuildContext context) {
    final groups = PortfolioIssues(data, uncertain: uncertain).groups;
    final daily = data.managementReturns.daily;
    final empty =
        data.transactions.isEmpty &&
        data.assets.isEmpty &&
        daily == null &&
        groups.isEmpty;
    final c = context.cnt;
    // Use the same first actionable issue as the overview link.
    final review = groups.keys.where((k) => !k.automatic).toList();
    final automatic = IssueKind.values
        .where((k) => k.automatic && groups.containsKey(k))
        .toList();
    final count = review.fold<int>(0, (n, k) => n + groups[k]!.length);
    final main = review.isNotEmpty
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              _SectionHeading(
                title: 'Para você conferir',
                icon: LucideIcons.listChecks,
                color: c.primary,
                count: CntFormat.plural(count, 'item', 'itens'),
              ),
              for (final kind in review)
                _ReviewCard(
                  key: ValueKey(kind),
                  kind: kind,
                  items: groups[kind]!.toList(),
                  first: kind == review.first,
                ),
            ],
          )
        : failed
        ? null
        : empty
        ? _StatusCard(
            title: 'Sua carteira ainda está vazia',
            detail: 'Depois do primeiro lançamento, você verá aqui o que precisa de conferência.',
            icon: LucideIcons.wallet,
            color: c.primary,
            action: OutlinedButton.icon(
              onPressed: () => context.go(AppDestination.ativos.path),
              icon: const Icon(LucideIcons.layers),
              label: const Text('Ir para Meus Ativos'),
            ),
          )
        : _StatusCard(
            title: 'Nada para conferir agora',
            detail: automatic.isEmpty
                ? 'Na última atualização, não encontramos pendências na carteira.'
                : 'Os avisos desta tela dependem de dados externos. Você pode acompanhar as atualizações sem fazer novos lançamentos.',
            icon: LucideIcons.circleCheck,
            color: c.positive,
          );
    final updates = automatic.isEmpty
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              _SectionHeading(
                title: 'Atualizações automáticas',
                icon: LucideIcons.refreshCw,
                color: c.info,
              ),
              CntCardSurface(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (review.isNotEmpty || failed)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                        child: Text(
                          'Estes avisos não exigem nenhuma ação da sua parte.',
                          style: context.cntText.label.copyWith(height: 1.4),
                        ),
                      ),
                    for (final kind in automatic) ...[
                      if (kind != automatic.first)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: c.borderSubtle,
                        ),
                      _UpdateRow(
                        key: ValueKey(kind),
                        kind: kind,
                        items: groups[kind]!.toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
    return LayoutBuilder(
      builder: (context, box) {
        final inset = box.maxWidth < 680 ? 14.0 : 24.0;
        final sideBySide =
            box.maxWidth - 2 * inset >=
            MediaQuery.textScalerOf(context).scale(880);
        return ListView(
          padding: EdgeInsets.all(inset),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            if (failed) ...[
              PortfolioReadFailure(stale: !empty),
              const SizedBox(height: 16),
            ],
            if (sideBySide && main != null && updates != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 20,
                children: [
                  Expanded(flex: 55, child: main),
                  Expanded(flex: 45, child: updates),
                ],
              )
            else ...[
              ?main,
              if (main != null && updates != null) const SizedBox(height: 24),
              ?updates,
            ],
            if (daily != null && daily.months.isNotEmpty) ...[
              const SizedBox(height: 20),
              CntCardSurface(
                padding: EdgeInsets.zero,
                child: _Disclosure(
                  icon: LucideIcons.chartNoAxesCombined,
                  title: 'Histórico de rentabilidade',
                  subtitle: 'Veja o retorno por mês ou ano e quais valores são estimativas.',
                  body: ManagementReturnsTable(window: daily, masked: false),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.icon,
    required this.color,
    this.count,
  });
  final String title;
  final IconData icon;
  final Color color;
  final String? count;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Row(
      spacing: 10,
      children: [
        CntCardIcon(icon, color: color),
        Expanded(child: Text(title, style: context.cntText.sectionTitle)),
        if (count != null) Text(count!, style: context.cntText.label),
      ],
    ),
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    super.key,
    required this.kind,
    required this.items,
    required this.first,
  });
  final IssueKind kind;
  final List<IssueDetail> items;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final compact = MediaQuery.sizeOf(context).width < 680;
    final steps = [kind.step, ?kind.secondStep];
    return CntCardSurface(
      tone: first ? CntCardTone.featured : CntCardTone.standard,
      padding: EdgeInsets.all(compact ? 16 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(
                kind == IssueKind.unconfirmed
                    ? LucideIcons.triangleAlert
                    : items.length == 1 && items.single.month != null
                    ? LucideIcons.calendarDays
                    : LucideIcons.bookmark,
                size: 16,
                color: kind == IssueKind.unconfirmed ? c.warning : c.primary,
              ),
              Expanded(
                child: Text(
                  items.length == 1
                      ? items.single.label
                      : kind.quantity(items.length),
                  style: t.labelSemiBold.copyWith(color: c.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Semantics(
            header: true,
            child: Text(
              kind.title,
              style: t.headerTitle.copyWith(height: 1.18),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            kind.effect,
            style: t.body.copyWith(color: c.textSecondary, height: 1.4),
          ),
          Divider(height: 32, color: c.borderSubtle),
          Text('Como conferir', style: t.bodySemiBold),
          for (final (i, text) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Container(
                    constraints: const BoxConstraints(
                      minHeight: 22,
                      minWidth: 22,
                    ),
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${i + 1}',
                      style: t.labelSemiBold.copyWith(color: c.primary),
                    ),
                  ),
                  Expanded(
                    child: Text(text, style: t.body.copyWith(height: 1.4)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          if (items.length == 1)
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: compact ? double.infinity : null,
                child: IssueLink(
                  kind: kind,
                  item: items.single,
                  primary: first,
                ),
              ),
            )
          else
            IssueDetails(kind: kind, items: items),
        ],
      ),
    );
  }
}

class _UpdateRow extends StatelessWidget {
  const _UpdateRow({super.key, required this.kind, required this.items});
  final IssueKind kind;
  final List<IssueDetail> items;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final single = items.length == 1;
    return _Disclosure(
      icon: switch (kind) {
        IssueKind.incomeDate ||
        IssueKind.book ||
        IssueKind.payments => LucideIcons.coins,
        IssueKind.cdi || IssueKind.fx => LucideIcons.percent,
        IssueKind.pricesHistory => LucideIcons.history,
        IssueKind.returnGap => LucideIcons.chartNoAxesCombined,
        _ => LucideIcons.chartCandlestick,
      },
      title: kind.title,
      subtitle: single ? items.single.label : kind.quantity(items.length),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(kind.effect, style: t.body.copyWith(height: 1.4)),
          Text(kind.step, style: t.label.copyWith(height: 1.4)),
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
}

class _Disclosure extends StatefulWidget {
  const _Disclosure({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.body,
  });
  final IconData icon;
  final String title, subtitle;
  final Widget body;

  @override
  State<_Disclosure> createState() => _DisclosureState();
}

class _DisclosureState extends State<_Disclosure> {
  bool open = false;

  void _toggle() {
    setState(() => open = !open);
    if (!open) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !open) return;
      final scroll = Scrollable.maybeOf(context);
      final box = context.findRenderObject();
      if (scroll == null || box is! RenderBox || !box.hasSize) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: box.size.height > scroll.position.viewportDimension
            ? ScrollPositionAlignmentPolicy.explicit
            : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: open,
          child: CntPressable(
            pressedScale: 1,
            borderRadius: CntRadius.panels,
            haptic: CntHapticLevel.selection,
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                spacing: 12,
                children: [
                  Icon(
                    widget.icon,
                    size: 18,
                    color: open ? c.primary : c.textSecondary,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Text(
                          widget.title,
                          style: t.bodySemiBold.copyWith(
                            color: open ? c.primary : c.textPrimary,
                          ),
                        ),
                        Text(widget.subtitle, style: t.label),
                      ],
                    ),
                  ),
                  Icon(
                    open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    size: 18,
                    color: open ? c.primary : c.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: widget.body,
          ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.title,
    required this.detail,
    required this.icon,
    required this.color,
    this.action,
  });
  final String title, detail;
  final IconData icon;
  final Color color;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Semantics(
      container: true,
      liveRegion: true,
      child: CntCardSurface(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            CntCardIcon(icon, color: color),
            Text(title, style: t.sectionTitle),
            Text(detail, style: t.body.copyWith(height: 1.4)),
            ?action,
          ],
        ),
      ),
    );
  }
}
