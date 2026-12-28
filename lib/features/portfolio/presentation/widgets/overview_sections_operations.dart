part of 'overview_sections.dart';

/// Keep the investor's next actions close to the portfolio chart.
class OperationalTriad extends StatelessWidget {
  final FireReference? fire;
  const OperationalTriad({
    this.fire,
    this.dividends,
    super.key,
    required this.summary,
    required this.activeAlertTickers,
    this.isWide = false,
  });

  final PortfolioSummaryEntity? summary;
  final DividendsConsolidatedSummaryEntity? dividends;
  final List<String> activeAlertTickers;

  /// Three side by side. Otherwise, one below the other.
  final bool isWide;

  /// Show a single scheduled credit, without treating the agenda total as
  /// a payment from one issuer. Undated and settled entries stay in the ledger.
  ConsolidatedDividendEntryEntity? _nextCredit() {
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    ConsolidatedDividendEntryEntity? first;
    DateTime? firstDay;
    for (final entry in dividends!.entries) {
      if (entry.status.trim().toLowerCase() != 'a receber' ||
          entry.netTotalBrl <= 0 ||
          entry.ticker.trim().isEmpty) {
        continue;
      }
      final date = DateTime.tryParse(entry.date);
      if (date == null) continue;
      final day = DateTime.utc(date.year, date.month, date.day);
      if (day.isBefore(today) || firstDay != null && !day.isBefore(firstDay)) {
        continue;
      }
      first = entry;
      firstDay = day;
    }
    return first;
  }

  @override
  Widget build(BuildContext context) {
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);

    final summary = this.summary;
    final goal = fire.effectiveGoal;
    final progress = summary == null
        ? null
        : goal.progress(summary.totalBalanceBrl);
    // The valuation summary may use a monthly average as a fallback.
    // Only the consolidated agenda identifies announced payments.
    final announced = (dividends?.upcomingTotalBrl ?? 0) > 0;
    final hasAverage = (dividends?.monthlyAverage12mBrl ?? 0) > 0;
    final income = announced
        ? dividends!.upcomingTotalBrl
        : hasAverage
        ? dividends!.monthlyAverage12mBrl
        : summary?.upcomingDividendsBrl;
    final known = income != null && income > 0;
    final partial = dividends?.incomeBook?.complete == false;
    final credit = announced && !isMasked ? _nextCredit() : null;
    final tickers = activeAlertTickers.toSet();
    final rate = CntFormat.decimal(goal.swr, decimals: 2);

    Widget loading(String label) => CntAreaSkeleton.custom(
      label: label,
      child: const SizedBox(
        width: CntSpace.x16,
        child: CntBone(1, CntSpace.x5),
      ),
    );

    final next = CntLinkCard(
      icon: LucideIcons.calendarClock,
      title: announced || summary == null
          ? 'Próximos proventos'
          : 'Renda mensal',
      subtitle: summary == null
          ? null
          : credit != null
          ? '${credit.ticker} paga ${AppFormatters.brl(credit.netTotalBrl)} em ${CntFormat.dateBr(credit.date)}${partial ? ' · Dados parciais' : ''}'
          : announced
          ? (partial
                ? 'Total anunciado · dados parciais'
                : 'Total anunciado a receber')
          : hasAverage
          ? 'Média recebida nos últimos 12 meses'
          : known
          ? 'Estimativa mensal com base nos proventos dos últimos 12 meses'
          : 'Sem previsão de recebimentos',
      value: summary == null
          ? loading('Carregando próximos proventos')
          : CntAmount(known ? income : null, size: CntAmountSize.kpiSm),
      onTap: () => context.go(AppDestination.proventos.path),
    );

    final independence = CntCardSurface(
      // The flat link brings its own space above and below.
      padding: const EdgeInsets.fromLTRB(
        CntSpace.x3,
        CntSpace.x1,
        CntSpace.x3,
        CntSpace.x3,
      ),
      onTap: () => context.go(AppDestination.fire.path),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntLinkCard(
            flat: true,
            icon: LucideIcons.flame,
            title: 'Progresso FIRE',
            subtitle: progress == null
                ? null
                : isMasked
                ? 'Regra dos $rate% a.a.'
                : 'Meta de ${CntFormat.brlWords(goal.capital)}, para ${CntFormat.brlWords(goal.income)} por mês com retirada de $rate% a.a.',
            value: progress == null
                ? loading('Carregando progresso FIRE')
                : CntMaskedValue(
                    CntFormat.percent(progress, decimals: 1),
                    placeholder: '•••••%',
                    style: context.cntText.kpiSm,
                  ),
            onTap: null,
          ),
          const SizedBox(height: CntSpace.x1),
          // The progress is a personal figure: with hidden values the bar goes
          // and its place stays.
          if (progress == null || isMasked)
            const CntProgress.weight(0, max: 1, text: 'Progresso FIRE')
          else
            CntProgress(progress / 100, label: 'Progresso FIRE', target: 1),
        ],
      ),
    );

    final alerts = CntLinkCard(
      icon: LucideIcons.bellRing,
      title: 'Alertas monitorados',
      subtitle: tickers.isEmpty
          ? 'Defina um preço-alvo em Explorar ativos'
          : tickers.length > 3
          ? '${tickers.take(3).join(', ')} e mais ${tickers.length - 3}'
          : tickers.join(', '),
      value: Text(
        activeAlertTickers.isEmpty
            ? 'Nenhum ativo'
            : CntFormat.plural(activeAlertTickers.length, 'ativo', 'ativos'),
        style: context.cntText.labelStrong,
      ),
      onTap: () => context.go(AppDestination.explorar.path),
    );

    final cards = [next, independence, alerts];
    if (isWide) {
      return CntEqualHeightRow(gap: CntSpace.x4, children: cards);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.cntDensity.listGap,
      children: cards,
    );
  }
}
