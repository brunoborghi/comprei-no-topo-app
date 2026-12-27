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
    required this.isWide,
  });

  final PortfolioSummaryEntity? summary;
  final DividendsConsolidatedSummaryEntity? dividends;
  final List<String> activeAlertTickers;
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
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);

    final summary = this.summary;
    final goal = fire.effectiveGoal;
    final monthlyFireTargetBrl = goal.income;
    final fireCapitalTargetBrl = goal.capital;
    final fireProgressPct = summary == null
        ? null
        : goal.progress(summary.totalBalanceBrl);
    final fireProgress = fireProgressPct == null
        ? null
        : fireProgressPct / 100.0;
    // The valuation summary may use a monthly average as a fallback.
    // Only the consolidated agenda identifies announced payments.
    final announced = (dividends?.upcomingTotalBrl ?? 0) > 0;
    final hasAverage = (dividends?.monthlyAverage12mBrl ?? 0) > 0;
    final income = announced
        ? dividends!.upcomingTotalBrl
        : hasAverage
        ? dividends!.monthlyAverage12mBrl
        : summary?.upcomingDividendsBrl;
    final partial = dividends?.incomeBook?.complete == false;
    final credit = announced && !isMasked ? _nextCredit() : null;

    final tickersPreview = activeAlertTickers.toSet().take(3).join(', ');

    final cards = [
      _TriadCard(
        icon: LucideIcons.flame,
        iconColor: c.warning,
        title: 'Progresso FIRE',
        actionLabel: 'Simular',
        onTap: () => context.go(AppDestination.fire.path),
        child: fireProgressPct == null
            ? const CntAreaSkeleton.custom(
                label: 'Carregando progresso FIRE',
                child: Column(
                  spacing: 10,
                  children: [CntBone(.6, 18), CntBone(1, 7), CntBone(.9, 14)],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      CntMaskedValue(
                        CntFormat.percent(fireProgressPct, decimals: 1),
                        placeholder: '•••%',
                        style: CntTheme.monoNum(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      CntMaskedValue(
                        '${CntFormat.brlCompact(monthlyFireTargetBrl)}/mês',
                        placeholder: 'R\$ •••/mês',
                        style: context.cntText.label,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: isMasked ? 0 : fireProgress,
                      minHeight: 5,
                      backgroundColor: c.elevated,
                      valueColor: AlwaysStoppedAnimation<Color>(c.primary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isMasked
                        ? 'Regra dos ${CntFormat.decimal(goal.swr, decimals: 2)}% a.a. · Patrimônio alvo R\$ •••'
                        : 'Meta de ${CntFormat.brlCompact(fireCapitalTargetBrl)} · retirada de ${CntFormat.decimal(goal.swr, decimals: 2)}% a.a.',
                    style: context.cntText.label,
                  ),
                ],
              ),
      ),
      _TriadCard(
        icon: LucideIcons.calendarClock,
        iconColor: c.positive,
        title: announced || summary == null
            ? 'Próximos proventos'
            : 'Renda mensal',
        actionLabel: 'Agenda',
        onTap: () => context.go(AppDestination.proventos.path),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (summary == null)
              const CntAreaSkeleton.custom(
                label: 'Carregando próximos proventos',
                child: CntBone(.5, 22),
              )
            else if (income == null || income <= 0)
              Text('—', style: context.cntText.kpiValueSm)
            else
              FittedBox(
                fit: BoxFit.scaleDown,
                child: CntMaskedValue(
                  AppFormatters.brl(income),
                  overflow: TextOverflow.visible,
                  placeholder: 'R\$ ••••',
                  style: context.cntText.kpiValue.copyWith(
                    fontSize: 23,
                    color: c.positive,
                  ),
                ),
              ),
            const SizedBox(height: 6),
            if (summary != null)
              Text(
                announced
                    ? (partial
                          ? 'Total anunciado · dados parciais'
                          : 'Total anunciado a receber')
                    : hasAverage
                    ? 'Média recebida nos últimos 12 meses'
                    : income == null || income <= 0
                    ? 'Sem previsão de recebimentos'
                    : 'Estimativa mensal com base nos proventos dos últimos 12 meses',
                style: context.cntText.label,
              ),
            if (credit != null) ...[
              const SizedBox(height: 10),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    CntFormat.dateBr(credit.date),
                    style: context.cntText.micro,
                  ),
                  Text(credit.ticker, style: context.cntText.labelSemiBold),
                  CntMaskedValue(
                    AppFormatters.brl(credit.netTotalBrl),
                    style: context.cntText.labelSemiBold,
                    overflow: TextOverflow.visible,
                    maxLines: null,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      _TriadCard(
        icon: LucideIcons.bellRing,
        iconColor: c.info,
        title: 'Alertas monitorados',
        actionLabel: 'Gerenciar',
        onTap: () => context.go(AppDestination.explorar.path),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activeAlertTickers.isEmpty
                  ? 'Nenhum alerta ativo'
                  : CntFormat.plural(
                      activeAlertTickers.length,
                      'alerta ativo',
                      'alertas ativos',
                    ),
              style: CntTheme.monoNum(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              activeAlertTickers.isEmpty
                  ? 'Defina um preço-alvo em Explorar ativos'
                  : tickersPreview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: c.textSecondary,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    ];

    if (isWide) {
      return CntEqualHeightRow(
        gap: 24,
        children: [cards[1], cards[0], cards[2]],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cards[1],
        Divider(height: 30, color: c.borderSubtle),
        cards[0],
        Divider(height: 30, color: c.borderSubtle),
        cards[2],
      ],
    );
  }
}

class _TriadCard extends StatelessWidget {
  const _TriadCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.actionLabel,
    required this.onTap,
    required this.child,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String actionLabel;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return CntPressable(
      borderRadius: CntRadius.cards,
      haptic: CntHapticLevel.light,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CntCardIcon(icon, color: iconColor),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(title, style: context.cntText.bodySemiBold),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        actionLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(LucideIcons.chevronRight, size: 14, color: c.primary),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
