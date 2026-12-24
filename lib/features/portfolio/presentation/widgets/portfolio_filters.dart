import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum FilterArea {
  assets('Meus Ativos', 'Ticker, empresa ou setor'),
  ledger('Proventos e Extrato', 'Ticker, tipo ou observação'),
  news('Notícias', 'Manchete, veículo ou ticker'),
  calendar('Calendário', 'Evento, categoria ou ticker');

  const FilterArea(this.title, this.hint);
  final String title, hint;
}

enum PortfolioFlag {
  margin('Resultado sobre custo até +12%'),
  payers('Pagadores de proventos'),
  pricingGap('Dados de avaliação ausentes'),
  mine('Somente minha carteira');

  const PortfolioFlag(this.label);
  final String label;
}

/// The option is mutually exclusive. Flags are independent of it.
class PortfolioCriteria {
  const PortfolioCriteria({
    this.assetClass,
    this.group,
    this.category,
    this.month,
    this.flags = const {},
  });
  final AssetClass? assetClass;
  final TransactionGroup? group;
  final String? category, month;
  final Set<PortfolioFlag> flags;
  PortfolioCriteria select({
    AssetClass? assetClass,
    TransactionGroup? group,
    String? category,
  }) => PortfolioCriteria(
    assetClass: assetClass,
    group: group,
    category: category,
    month: month,
    flags: flags,
  );
  PortfolioCriteria toggle(PortfolioFlag flag) {
    final next = {...flags};
    if (!next.remove(flag)) next.add(flag);
    return PortfolioCriteria(
      assetClass: assetClass,
      group: group,
      category: category,
      month: month,
      flags: next,
    );
  }

  PortfolioCriteria withMonth(String? value) =>
      PortfolioCriteria(group: group, month: value);
  Map<String, PortfolioCriteria> get tags => {
    if (assetClass != null) assetClass!.label: select(),
    if (group != null) group!.label: select(),
    ?category: select(),
    if (month != null) 'Mês: $month': withMonth(null),
    for (final flag in flags) flag.label: toggle(flag),
  };
}

class PortfolioFilters extends StatelessWidget {
  const PortfolioFilters({
    super.key,
    required this.area,
    required this.controller,
    required this.applied,
    required this.onSearch,
    required this.onApply,
    this.initiallyOpen = false,
  });
  final FilterArea area;
  final TextEditingController controller;
  final PortfolioCriteria applied;
  final ValueChanged<String> onSearch;
  final void Function(PortfolioCriteria, String) onApply;
  final bool initiallyOpen;
  static const categories = ['Balanços', 'Copom', 'Fed', 'Datas-Com'];

  @override
  Widget build(BuildContext context) => CntFilterBar<PortfolioCriteria>(
    key: ValueKey(area),
    controller: controller,
    placeholder: area.hint,
    applied: applied,
    empty: const PortfolioCriteria(),
    tags: applied.tags,
    onSearch: onSearch,
    onApply: onApply,
    initiallyOpen: initiallyOpen,
    builder: _options,
  );

  Widget _options(
    BuildContext context,
    PortfolioCriteria draft,
    ValueChanged<PortfolioCriteria> edit,
    bool wide,
  ) {
    final c = context.cnt;
    Widget choice(
      String label,
      bool selected,
      PortfolioCriteria next, {
      bool multi = false,
    }) => Semantics(
      selected: selected,
      child: TextButton(
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.standard,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          foregroundColor: selected ? c.primary : c.textPrimary,
          backgroundColor: selected ? c.primarySoft : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        onPressed: () => edit(next),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (multi) ...[
              Icon(
                selected ? LucideIcons.checkSquare : LucideIcons.square,
                size: 17,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(child: Text(label)),
          ],
        ),
      ),
    );
    Widget flag(PortfolioFlag f) =>
        choice(f.label, draft.flags.contains(f), draft.toggle(f), multi: true);
    Widget group(String title, List<Widget> options) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.cntText.labelSemiBold),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 8, children: options),
      ],
    );
    final groups = switch (area) {
      FilterArea.assets => [
        group('Classe de ativo', [
          choice('Todas as classes', draft.assetClass == null, draft.select()),
          for (final cls in AssetClass.values)
            choice(
              cls.label,
              draft.assetClass == cls,
              draft.select(assetClass: cls),
            ),
        ]),
        group('Características', [
          flag(PortfolioFlag.margin),
          flag(PortfolioFlag.payers),
          flag(PortfolioFlag.pricingGap),
        ]),
      ],
      FilterArea.ledger => [
        group('Grupo do lançamento', [
          choice('Todos', draft.group == null, draft.select()),
          for (final g in TransactionGroup.values)
            choice(g.label, draft.group == g, draft.select(group: g)),
        ]),
        if (applied.month != null)
          group('Período do gráfico', [
            choice(
              applied.month!,
              draft.month != null,
              draft.withMonth(draft.month == null ? applied.month : null),
              multi: true,
            ),
          ]),
      ],
      FilterArea.news => [
        group('Cobertura', [flag(PortfolioFlag.mine)]),
      ],
      FilterArea.calendar => [
        group('Tipo de evento', [
          choice('Todos', draft.category == null, draft.select()),
          for (final cat in categories)
            choice(cat, draft.category == cat, draft.select(category: cat)),
        ]),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            group('Cobertura', [flag(PortfolioFlag.mine)]),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Text(
                'Eventos macroeconômicos continuam visíveis.',
                style: context.cntText.micro.copyWith(height: 1.5),
              ),
            ),
          ],
        ),
      ],
    };
    if (wide && groups.length == 2) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: groups.first),
          const SizedBox(width: 32),
          Expanded(flex: 2, child: groups.last),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        groups.first,
        if (groups.length > 1) ...[const SizedBox(height: 20), groups.last],
      ],
    );
  }
}
