part of 'news_focus_page.dart';

List<MarketEventEntity> _matchingEvents(NewsFocusState state, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return state.visibleEvents;
  return state.visibleEvents
      .where(
        (e) =>
            _calendarTitle(e.title).toLowerCase().contains(q) ||
            _eventDate(e.date).contains(q) ||
            e.title.toLowerCase().contains(q) ||
            e.category.toLowerCase().contains(q) ||
            calendarCategoryLabel(e.category).toLowerCase().contains(q) ||
            (e.ticker ?? '').toLowerCase().contains(q),
      )
      .toList();
}

extension _Calendar on _NewsFocusViewState {
  Widget _buildCalendarTab(
    BuildContext context,
    NewsFocusState state,
    List<MarketEventEntity> events,
  ) {
    final c = context.cnt, t = context.cntText;
    final bloc = context.read<NewsFocusBloc>();

    final calendarFiltered =
        state.calendarOnlyPortfolio ||
        state.selectedEventCategory != null ||
        _calQuery.trim().isNotEmpty;
    return CntSectionCard(
      embedded: true,
      subtitle: [
        'Do mês anterior aos próximos 3 meses',
        if (state.allEvents is FeedItems &&
            (state.allEvents as FeedItems).partial)
          'Cobertura parcial por fonte',
        if (state.portfolioTickers.length > 105) 'Até 105 ativos consultados',
      ].join(' · '),
      child: CntSearchRegion(
        query: _calQuery,
        children: [
          PortfolioFilters(
            area: FilterArea.calendar,
            controller: _calSearchCtrl,
            applied: PortfolioCriteria(
              category: state.selectedEventCategory,
              flags: {if (state.calendarOnlyPortfolio) PortfolioFlag.mine},
            ),
            onSearch: (q) => _update(() => _calQuery = q),
            onApply: (next, q) {
              _update(() => _calQuery = q);
              final mine = next.flags.contains(PortfolioFlag.mine);
              if (mine != state.calendarOnlyPortfolio) {
                bloc.add(NewsCalendarPortfolioOnlyToggled(mine));
              }
              if (next.category != state.selectedEventCategory) {
                bloc.add(NewsCalendarCategoryChanged(next.category));
              }
            },
          ),
          const SizedBox(height: CntSpace.x4),
          if (state.calendarFailed)
            CntLoadFailure(
              subject: 'o calendário',
              stale: state.allEvents.isNotEmpty,
              onRetry: () =>
                  bloc.add(const NewsSectionRequested(NewsSection.calendar)),
            ),
          if (state.calendarPending && state.allEvents.isNotEmpty)
            const CntRefreshMark(),
          if ((state.calendarPending ||
                  state.status == NewsFocusStatus.initial) &&
              state.allEvents.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: CntSpace.x4),
              child: CntAreaSkeleton(
                area: SkeletonArea.calendar,
                label: 'Carregando calendário',
              ),
            )
          else if (events.isEmpty && !state.calendarFailed)
            calendarFiltered
                ? CntEmptyState(
                    kind: CntEmptyKind.filtered,
                    title: 'Nada nestes filtros',
                    message: 'Nenhum evento encontrado.',
                    onAction: () {
                      _calSearchCtrl.clear();
                      _update(() => _calQuery = '');
                      if (state.calendarOnlyPortfolio) {
                        bloc.add(const NewsCalendarPortfolioOnlyToggled(false));
                      }
                      if (state.selectedEventCategory != null) {
                        bloc.add(const NewsCalendarCategoryChanged(null));
                      }
                    },
                  )
                : const CntEmptyState(
                    kind: CntEmptyKind.unavailable,
                    title: 'Agenda vazia',
                    message: 'Nenhum evento encontrado.',
                  )
          else if (events.isNotEmpty)
            CntPagedList<MarketEventEntity>(
              items: events,
              filterKey:
                  '${state.calendarOnlyPortfolio}|${state.selectedEventCategory}|$_calQuery',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, e, i) {
                final (:title, :before) = rescheduledTitle(
                  _calendarTitle(e.title),
                );
                return CntDataRow(
                  inset: CntSpace.x3,
                  arrow: false,
                  divider: i < events.length - 1,
                  onTap: () => _details(
                    context,
                    title,
                    [
                      ('Data', _eventDate(e.date)),
                      if (before != null) ('Data anterior', before),
                      ('Tipo', calendarCategoryLabel(e.category)),
                      if (fiscalPeriodLabel(e.fiscalPeriod) case final period?)
                        ('Período', period),
                      if (e.source != null)
                        ('Fonte', formatMarketSourceLabel(e.source!)),
                      if (eventSituation(e) case final situation
                          when situation.isNotEmpty)
                        ('Situação', situation.join(' · ')),
                      if (e.callDate != null)
                        ('Teleconferência', _eventDate(e.callDate!)),
                      if (e.tradingStart != null)
                        ('Início da negociação', _eventDate(e.tradingStart!)),
                      if (e.tradingEnd != null)
                        ('Fim da negociação', _eventDate(e.tradingEnd!)),
                      if (e.priceUnit != null)
                        ('Preço por unidade', CntFormat.brl(e.priceUnit!)),
                      if (e.recordDate != null)
                        (
                          e.category == 'Subscrições' ? 'Data-com' : 'Direito',
                          _eventDate(e.recordDate!),
                        ),
                      if (e.exDate != null) ('Data ex', _eventDate(e.exDate!)),
                      if (e.paymentDate != null)
                        ('Pagamento', _eventDate(e.paymentDate!)),
                      if (e.ticker?.isNotEmpty == true)
                        ('Ativo', CntFormat.friendlyTicker(e.ticker!)),
                    ],
                    note: switch (e.category) {
                      'Datas-Com' => 'A data-com indica a data de referência do direito ao provento. O pagamento pode ocorrer em outro dia.',
                      'Copom' => 'Reunião de política monetária do Banco Central do Brasil.',
                      'Fed' =>
                        'Agenda de política monetária dos Estados Unidos.',
                      'Balanços' when e.status == EarningsStatus.published =>
                        'Resultado já divulgado pela empresa.',
                      'Balanços' => 'Previsão de divulgação de resultados. A empresa pode alterar a data.',
                      'Subscrições' => 'Período em que o direito de subscrição é negociado na bolsa. O prazo para exercer o direito pode ser outro: confira o aviso da empresa.',
                      _ => 'Consulte a fonte oficial para confirmar a programação.',
                    },
                    ticker: e.ticker,
                  ),
                  child: Row(
                    spacing: CntSpace.x3,
                    children: [
                      _CalendarDate(e.date),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: CntSpace.x0_5,
                          children: [
                            Text(title, style: t.bodyStrong),
                            CntReadingWidth(
                              child: Text(
                                [
                                  if (_parseDate(e.date) == null)
                                    'Data a confirmar',
                                  if (e.ticker?.isNotEmpty == true)
                                    CntFormat.friendlyTicker(e.ticker!),
                                  calendarCategoryLabel(e.category),
                                  ...eventSituation(e),
                                  if (before != null) 'Antes em $before',
                                  ?_tradingPeriod(e),
                                  if (e.priceUnit != null)
                                    CntFormat.brl(e.priceUnit!),
                                ].join(' · '),
                                style: t.caption.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        CntIcons.expand,
                        size: CntSize.iconSm,
                        color: c.textSecondary,
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// O dia e o mês num quadrado. O ano, a leitura de tela e os detalhes dizem.
class _CalendarDate extends StatelessWidget {
  const _CalendarDate(this.date);
  final String date;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final day = _parseDate(date);
    final side = MediaQuery.textScalerOf(context).scale(CntSize.touch);
    return Semantics(
      label: _eventDate(date),
      excludeSemantics: true,
      child: Container(
        width: side,
        height: side,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.elevated,
          borderRadius: CntRadius.controls,
          border: c.highContrast ? Border.all(color: c.borderStrong) : null,
        ),
        child: day == null
            ? Icon(CntIcons.date, size: CntSize.iconMd, color: c.textSecondary)
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${day.day}'.padLeft(2, '0'),
                      style: t.kpiSm.copyWith(height: 1.1),
                    ),
                    Text(
                      CntFormat.month(day).split('/').first,
                      style: t.overline.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

DateTime? _parseDate(String input) {
  final value = input.trim();
  final parsed = DateTime.tryParse(value);
  return parsed == null ||
          value.length < 10 ||
          parsed.toIso8601String().substring(0, 10) != value.substring(0, 10)
      ? null
      : parsed;
}

String _eventDate(String input) => _parseDate(input) == null
    ? 'Data a confirmar'
    : CntFormat.dateBr(input.trim());

/// O período de negociação de um direito de subscrição, com o que a fonte tiver.
String? _tradingPeriod(MarketEventEntity e) => switch ((
  e.tradingStart,
  e.tradingEnd,
)) {
  (final start?, final end?) =>
    'Negociação do direito de ${_eventDate(start)} a ${_eventDate(end)}',
  (final start?, null) => 'Negociação do direito desde ${_eventDate(start)}',
  (null, final end?) => 'Negociação do direito até ${_eventDate(end)}',
  _ => null,
};

String _calendarTitle(String title) {
  return title.replaceAll(
    RegExp(r'\bDividend\b', caseSensitive: false),
    'Dividendo',
  );
}
