import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/portfolio_issues.dart';

extension IssueSummary on IssueKind {
  String quantity(int count) => switch (this) {
    IssueKind.incomeDate ||
    IssueKind.paymentReview => CntFormat.plural(count, 'provento', 'proventos'),
    IssueKind.pricesHistory ||
    IssueKind.payments => CntFormat.plural(count, 'mês', 'meses'),
    IssueKind.sourceDivergence => CntFormat.plural(count, 'ativo', 'ativos'),
    IssueKind.cdi => CntFormat.plural(count, 'data', 'datas'),
    IssueKind.price ||
    IssueKind.review ||
    IssueKind.contract ||
    IssueKind.terms ||
    IssueKind.maturity ||
    IssueKind.planQuote ||
    IssueKind.rdb => CntFormat.plural(count, 'posição', 'posições'),
    _ => CntFormat.plural(count, 'registro', 'registros'),
  };
}

/// The ledger treats a month and ticker together as an income-only filter.
/// A record date alone is not a payment month.
class IssueLink extends StatelessWidget {
  const IssueLink({
    super.key,
    required this.kind,
    required this.item,
    this.primary = false,
    this.row = false,
  });
  final IssueKind kind;
  final IssueDetail item;
  final bool primary, row;

  @override
  Widget build(BuildContext context) {
    final area = kind.area;
    if (area == null) return const SizedBox.shrink();
    final ticker = item.ticker;
    final month = item.month;
    final ledger =
        area == ReviewArea.ledger ||
        (area == ReviewArea.income &&
            month != null &&
            kind != IssueKind.incomeDate);
    final target = ledger
        ? AppDestination.extrato
        : area == ReviewArea.position
        ? AppDestination.ativos
        : AppDestination.proventos;
    final params = <String, String>{
      if (ledger) 'month': ?month,
      if (target == AppDestination.proventos && ticker != null) 'tab': 'mapa',
      if (area == ReviewArea.ledger) 'q': ?ticker else 'ticker': ?ticker,
    };
    final label = switch (target) {
      AppDestination.ativos => 'Abrir posição',
      AppDestination.extrato =>
        month == null ? 'Abrir extrato' : 'Ver extrato do mês',
      _ => 'Ver proventos',
    };
    void open() => context.go(
      Uri(
        path: target.path,
        queryParameters: params.isEmpty ? null : params,
      ).toString(),
    );

    if (row) {
      return Semantics(
        button: true,
        hint: label,
        child: CntPressable(
          onTap: open,
          pressedScale: CntPressable.pressScale,
          bleed: const EdgeInsets.symmetric(horizontal: CntSpace.x2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: CntSize.touch),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: CntSpace.x2,
                horizontal: CntSpace.x1,
              ),
              child: Row(
                spacing: CntSpace.x3,
                children: [
                  Expanded(
                    child: Text(item.label, style: context.cntText.labelStrong),
                  ),
                  Icon(
                    LucideIcons.arrowRight,
                    size: CntSize.iconSm,
                    color: context.cnt.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      hint: item.label,
      child: primary
          ? CntButton(
              label: label,
              trailingIcon: LucideIcons.arrowRight,
              onPressed: open,
            )
          : CntActionLink(label: label, onTap: open),
    );
  }
}

/// Keep long histories bounded without adding a second vertical scroll area.
class IssueDetails extends StatefulWidget {
  const IssueDetails({super.key, required this.kind, required this.items});
  final IssueKind kind;
  final List<IssueDetail> items;
  @override
  State<IssueDetails> createState() => _IssueDetailsState();
}

class _IssueDetailsState extends State<IssueDetails> {
  static const pageSize = 6;
  final _search = TextEditingController();
  int _page = 1;

  @override
  void didUpdateWidget(IssueDetails oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.length <= pageSize) {
      _search.clear();
      _page = 1;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final kind = widget.kind;
    final query = _search.text.trim().toLowerCase();
    final items = query.isEmpty
        ? widget.items
        : widget.items
              .where((item) => item.label.toLowerCase().contains(query))
              .toList();
    final pages = (items.length / pageSize).ceil();
    final page = _page.clamp(1, pages == 0 ? 1 : pages);
    final visible = items.skip((page - 1) * pageSize).take(pageSize);
    final periods =
        kind == IssueKind.payments || kind == IssueKind.pricesHistory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.items.length > pageSize)
          Padding(
            padding: const EdgeInsets.only(bottom: CntSpace.x3),
            child: CntSearchField(
              controller: _search,
              onChanged: (_) => setState(() => _page = 1),
              hint: periods
                  ? 'Buscar mês ou ano'
                  : kind == IssueKind.cdi
                  ? 'Buscar data'
                  : 'Buscar ativo ou data',
            ),
          ),
        if (items.isEmpty)
          CntEmptyState(
            kind: CntEmptyKind.filtered,
            size: CntStateSize.inline,
            title: 'Nenhum resultado para "${_search.text.trim()}"',
            actionLabel: 'Limpar busca',
            onAction: () => setState(() {
              _search.clear();
              _page = 1;
            }),
          ),
        for (final item in visible) ...[
          const CntDivider(),
          if (kind.automatic && kind.area != null)
            IssueLink(kind: kind, item: item, row: true)
          else
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: kind.area == null ? CntSpace.x3 : CntSpace.x1,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: CntSpace.x2,
                children: [
                  Text(item.label, style: t.labelStrong),
                  if (kind.area != null) IssueLink(kind: kind, item: item),
                ],
              ),
            ),
        ],
        if (pages > 1)
          CntPager(
            page: page,
            totalPages: pages,
            totalItems: items.length,
            onPageChanged: (next) {
              setState(() => _page = next);
              Scrollable.ensureVisible(context, alignment: .06);
            },
          ),
      ],
    );
  }
}
