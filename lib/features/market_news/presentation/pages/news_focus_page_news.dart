part of 'news_focus_page.dart';

List<NewsItemEntity> _matchingNews(NewsFocusState state, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return state.visibleNews;
  return state.visibleNews
      .where(
        (n) =>
            n.title.toLowerCase().contains(q) ||
            n.publisher.toLowerCase().contains(q) ||
            n.relatedTickers.any((t) => t.toLowerCase().contains(q)),
      )
      .toList();
}

/// A coleta mais recente entre as manchetes à vista.
String? _collectedAt(List<NewsItemEntity> news) {
  DateTime? last;
  for (final at in news.map((n) => n.collectedAt).nonNulls) {
    if (last == null || at.isAfter(last)) last = at;
  }
  return last == null ? null : CntFormat.dateTimeBr(last);
}

extension _News on _NewsFocusViewState {
  Widget _buildNewsTab(
    BuildContext context,
    NewsFocusState state,
    List<NewsItemEntity> items,
  ) {
    final bloc = context.read<NewsFocusBloc>();

    final notices = [
      if (state.allNews is FeedItems && (state.allNews as FeedItems).partial)
        'Cobertura parcial das manchetes disponíveis.',
      if (state.portfolioTickers.length > 105)
        'Cobertura personalizada limitada a 105 ativos.',
    ];
    return CntSectionCard(
      embedded: true,
      subtitle: notices.isEmpty ? null : notices.join(' '),
      child: CntSearchRegion(
        query: _newsQuery,
        children: [
          PortfolioFilters(
            area: FilterArea.news,
            controller: _newsSearchCtrl,
            applied: PortfolioCriteria(
              flags: {if (state.onlyPortfolio) PortfolioFlag.mine},
            ),
            onSearch: (q) => _update(() => _newsQuery = q),
            onApply: (next, q) {
              _update(() => _newsQuery = q);
              final mine = next.flags.contains(PortfolioFlag.mine);
              if (mine != state.onlyPortfolio) {
                bloc.add(NewsPortfolioOnlyToggled(mine));
              }
            },
          ),
          const SizedBox(height: CntSpace.x4),
          if (state.status == NewsFocusStatus.failure)
            CntLoadFailure(
              subject: 'as notícias',
              stale: state.allNews.isNotEmpty,
              staleSince: _collectedAt(state.allNews),
              onRetry: () =>
                  bloc.add(const NewsSectionRequested(NewsSection.feed)),
            ),
          if ((state.status == NewsFocusStatus.initial ||
                  state.status == NewsFocusStatus.loading) &&
              state.allNews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: CntSpace.x4),
              child: CntAreaSkeleton(
                area: SkeletonArea.news,
                label: 'Carregando notícias',
              ),
            )
          else if (items.isEmpty && state.status != NewsFocusStatus.failure)
            state.onlyPortfolio || _newsQuery.trim().isNotEmpty
                ? CntEmptyState(
                    kind: CntEmptyKind.filtered,
                    title: 'Nada nestes filtros',
                    message: 'Nenhuma notícia encontrada para os filtros selecionados.',
                    onAction: () {
                      _newsSearchCtrl.clear();
                      _update(() => _newsQuery = '');
                      if (state.onlyPortfolio) {
                        bloc.add(const NewsPortfolioOnlyToggled(false));
                      }
                    },
                  )
                : const CntEmptyState(
                    kind: CntEmptyKind.unavailable,
                    title: 'Sem notícias agora',
                    message: 'Nenhuma notícia disponível no momento.',
                  )
          else if (items.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.status == NewsFocusStatus.loading)
                  const CntRefreshMark(),
                CntPagedList<NewsItemEntity>(
                  items: items,
                  filterKey: '${state.onlyPortfolio}|$_newsQuery',
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (_, item, i) {
                    final news = _NewsItem(
                      item: item,
                      featured: i == 0,
                      owned: state.portfolioTickers,
                    );
                    return i == 0
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: CntSpace.x2),
                            child: CntCardSurface(child: news),
                          )
                        : CntDataRow(
                            divider: i < items.length - 1,
                            child: news,
                          );
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _NewsItem extends StatelessWidget {
  const _NewsItem({
    required this.item,
    required this.featured,
    required this.owned,
  });

  final NewsItemEntity item;

  /// A primeira da lista, em card e com título de página.
  final bool featured;

  /// Códigos da carteira, para destacar os que a notícia cita.
  final List<String> owned;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final link = item.link.trim();
    final hasLink = link.startsWith('http://') || link.startsWith('https://');
    final published = item.publishedAt == null
        ? null
        : CntFormat.dateTimeBr(item.publishedAt);

    final headline = CntPressable(
      borderRadius: CntRadius.controls,
      bleed: const EdgeInsets.symmetric(
        horizontal: CntSpace.x2,
        vertical: CntSpace.x0_5,
      ),
      onTap: () => _details(
        context,
        item.title,
        [
          ('Veículo', item.publisher),
          ('Publicação', published ?? 'Publicação sem data informada'),
          if (item.category.trim().isNotEmpty) ('Assunto', item.category),
          if (item.relatedTickers.isNotEmpty)
            (
              'Ativos relacionados',
              item.relatedTickers.map(CntFormat.friendlyTicker).join(', '),
            ),
          if (item.language != null) ('Idioma', item.language!),
          if (item.collectedAt != null)
            ('Coleta', CntFormat.dateTimeBr(item.collectedAt)),
        ],
        note: hasLink ? null : 'Link da publicação indisponível.',
        link: hasLink ? item.link : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: CntSpace.x1_5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x1,
          children: [
            featured
                ? MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: CntTextStyles.displayScaler(context),
                    ),
                    child: Text(
                      item.title,
                      style: t.pageTitle.atSize(CntSpace.x6),
                    ),
                  )
                : Text(item.title, style: t.bodyStrong),
            Text(
              [
                item.publisher,
                published ?? 'Data não informada',
                if (item.category.trim().isNotEmpty) item.category,
              ].join(' · '),
              style: t.caption.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
    final mine = {for (final ticker in owned) ticker.toUpperCase()};
    final tickers = item.relatedTickers.isEmpty
        ? null
        : Wrap(
            spacing: CntSpace.x2,
            children: [
              for (final ticker in item.relatedTickers.take(4))
                Semantics(
                  button: true,
                  child: CntTapTarget(
                    alignment: Alignment.centerLeft,
                    onTap: () => _openInMarket(context, ticker),
                    builder: (_, states) => CntFocusRing(
                      focused: states.contains(WidgetState.focused),
                      child: CntBadge(
                        CntFormat.friendlyTicker(ticker),
                        tone: mine.contains(ticker.toUpperCase())
                            ? CntTone.brand
                            : CntTone.neutral,
                      ),
                    ),
                  ),
                ),
            ],
          );
    return LayoutBuilder(
      builder: (context, box) {
        // Os ativos vão para o lado quando a manchete já tem a largura de
        // leitura e ainda cabe uma coluna de apoio.
        final beside =
            box.maxWidth >=
            MediaQuery.textScalerOf(context)
                .scale(CntSize.readingMax + CntPageScaffold.asideMax);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x2,
          children: [
            Expanded(
              flex: 2,
              child: CntReadingWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [headline, if (!beside) ?tickers],
                ),
              ),
            ),
            if (beside) Expanded(child: tickers ?? const SizedBox.shrink()),
            if (hasLink)
              CntIconButton(
                icon: CntIcons.openElsewhere,
                tooltip: 'Ler na fonte',
                onPressed: () => openExternalArticle(context, item.link),
              ),
          ],
        );
      },
    );
  }
}
