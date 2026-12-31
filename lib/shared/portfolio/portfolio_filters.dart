import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/shared/portfolio/calendar_categories.dart';
import 'package:comprei_no_topo_app/shared/portfolio/news_topics.dart';
import 'package:material_ui/material_ui.dart';

enum FilterArea {
  assets('Meus ativos', 'Ticker, empresa ou setor'),
  ledger('Extrato', 'Ticker, tipo ou observação'),
  news('Notícias', 'Manchete, veículo ou ticker'),
  calendar('Calendário', 'Evento, categoria ou ticker');

  const FilterArea(this.title, this.hint);
  final String title, hint;
}

enum PortfolioFlag {
  margin('Resultado sobre custo até +12%'),
  payers('Pagadores de proventos'),
  pricingGap('Dados de avaliação ausentes'),
  mine('Somente minha carteira'),
  relevant('Relevantes');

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
    this.topics = const {},
  });
  final AssetClass? assetClass;
  final TransactionGroup? group;
  final String? category, month;
  final Set<PortfolioFlag> flags;

  /// Tipos de notícia, pela chave de [newsTopics]. Vale qualquer um deles.
  final Set<String> topics;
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
    topics: topics,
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
      topics: topics,
    );
  }

  PortfolioCriteria withTopics(Set<String> value) =>
      PortfolioCriteria(flags: flags, topics: value);
  PortfolioCriteria toggleTopic(String topic) => withTopics(
    topics.contains(topic) ? ({...topics}..remove(topic)) : {...topics, topic},
  );

  PortfolioCriteria withMonth(String? value) =>
      PortfolioCriteria(group: group, month: value);
  Map<String, PortfolioCriteria> get tags => {
    if (assetClass != null) assetClass!.label: select(),
    if (group != null) group!.label: select(),
    if (category case final key?) calendarCategoryLabel(key): select(),
    if (month != null) 'Mês: $month': withMonth(null),
    for (final flag in flags) flag.label: toggle(flag),
    for (final topic in topics) newsTopics[topic] ?? topic: toggleTopic(topic),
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
    this.searchFocus,
  });
  final FocusNode? searchFocus;
  final FilterArea area;
  final TextEditingController controller;
  final PortfolioCriteria applied;
  final ValueChanged<String> onSearch;
  final void Function(PortfolioCriteria, String) onApply;
  final bool initiallyOpen;

  @override
  Widget build(BuildContext context) => CntFilterBar<PortfolioCriteria>(
    key: ValueKey(area),
    controller: controller,
    placeholder: area.hint,
    compactSearch: area == FilterArea.assets,
    applied: applied,
    empty: const PortfolioCriteria(),
    tags: applied.tags,
    onSearch: onSearch,
    onApply: onApply,
    initiallyOpen: initiallyOpen,
    searchFocus: searchFocus,
    builder: _options,
  );

  Widget _options(
    BuildContext context,
    PortfolioCriteria draft,
    ValueChanged<PortfolioCriteria> edit,
    bool wide,
  ) {
    Widget choice(
      String label,
      bool selected,
      PortfolioCriteria next, {
      bool multi = false,
    }) => CntFilterChip(
      label: label,
      selected: selected,
      multi: multi,
      onTap: () => edit(next),
    );
    Widget flag(PortfolioFlag f) => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: SizedBox(
        width: double.infinity,
        child: choice(
          f.label,
          draft.flags.contains(f),
          draft.toggle(f),
          multi: true,
        ),
      ),
    );
    Widget group(String title, List<Widget> options) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.cntText.labelStrong),
        const SizedBox(height: CntSpace.x1_5),
        Wrap(spacing: 8, runSpacing: 2, children: options),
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
        group('Grupo da movimentação', [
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
        group('Tipo de notícia', [
          choice('Todos', draft.topics.isEmpty, draft.withTopics(const {})),
          for (final MapEntry(key: topic, value: label) in newsTopics.entries)
            choice(
              label,
              draft.topics.contains(topic),
              draft.toggleTopic(topic),
              multi: true,
            ),
        ]),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x1,
          children: [
            group('Cobertura', [
              flag(PortfolioFlag.mine),
              flag(PortfolioFlag.relevant),
            ]),
            Padding(
              padding: const EdgeInsets.only(left: CntSpace.x2),
              child: Text(
                'Manchete sem tipo ou relevância na fonte sai da lista com '
                'estes filtros.',
                style: context.cntText.caption,
              ),
            ),
          ],
        ),
      ],
      FilterArea.calendar => [
        group('Tipo de evento', [
          choice('Todos', draft.category == null, draft.select()),
          for (final cat in calendarCategories)
            choice(
              calendarCategoryLabel(cat),
              draft.category == cat,
              draft.select(category: cat),
            ),
        ]),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            group('Cobertura', [flag(PortfolioFlag.mine)]),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: CntSpace.x2),
              child: Text(
                'Eventos macroeconômicos continuam visíveis.',
                style: context.cntText.caption.copyWith(height: 1.5),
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
        if (groups.length > 1) ...[const SizedBox(height: 16), groups.last],
      ],
    );
  }
}
