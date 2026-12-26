import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/cubit/overview_market_pulse_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Section 4: Pulso de Mercado & Focus BCB (5 cols) + Últimas Notícias e Fatos Relevantes (7 cols)
/// (1:1 with `MarketIndicesAndNewsRow` in `OverviewWidgets.tsx`).
class MarketIndicesAndNewsRow extends StatefulWidget {
  const MarketIndicesAndNewsRow({
    super.key,
    required this.liveQuotes,
    required this.isWide,
    this.news,
    this.pendingPortfolio = false,
    this.focusIndicators,
  });

  final Map<String, LiveQuoteEntity> liveQuotes;
  final bool isWide, pendingPortfolio;
  final List<NewsItemEntity>? news;
  final List<FocusIndicatorEntity>? focusIndicators;

  @override
  State<MarketIndicesAndNewsRow> createState() =>
      _MarketIndicesAndNewsRowState();
}

class _MarketIndicesAndNewsRowState extends State<MarketIndicesAndNewsRow> {
  OverviewMarketPulseCubit? _cubit;
  bool _newsTriggered = false;

  @override
  void initState() {
    super.initState();
    final needsFocus = widget.focusIndicators == null;
    final needsNews = widget.news == null;
    if (needsFocus || needsNews) {
      _cubit = _resolveCubit();
      if (needsFocus) _cubit?.loadFocus();
      if (needsNews && !widget.pendingPortfolio) {
        _triggerNews();
      }
    }
  }

  OverviewMarketPulseCubit? _resolveCubit() {
    if (getIt.isRegistered<OverviewMarketPulseCubit>()) {
      return getIt<OverviewMarketPulseCubit>();
    }
    if (getIt.isRegistered<LiveMarketRepository>()) {
      return OverviewMarketPulseCubit(getIt<LiveMarketRepository>());
    }
    return null;
  }

  void _triggerNews() {
    if (_newsTriggered) return;
    _newsTriggered = true;
    final tickers =
        context
            .read<PortfolioBloc?>()
            ?.state
            .snapshot
            .assets
            .map((a) => a.ticker)
            .toList(growable: false) ??
        const <String>[];
    _cubit?.loadNews(portfolioTickers: tickers);
  }

  @override
  void dispose() {
    _cubit?.close();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MarketIndicesAndNewsRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pendingPortfolio &&
        !widget.pendingPortfolio &&
        widget.news == null &&
        !_newsTriggered) {
      _triggerNews();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    if (cubit == null) {
      return _buildRow(
        context,
        OverviewMarketPulseState(
          loadingFocus: false,
          loadingNews: false,
          focusIndicators: widget.focusIndicators ?? const [],
          news: widget.news ?? const [],
        ),
      );
    }
    return BlocBuilder<OverviewMarketPulseCubit, OverviewMarketPulseState>(
      bloc: cubit,
      builder: _buildRow,
    );
  }

  Widget _buildRow(BuildContext context, OverviewMarketPulseState pulse) {
    final focus = widget.focusIndicators ?? pulse.focusIndicators;
    final news = widget.news ?? pulse.news;
    final loadingFocus =
        widget.focusIndicators == null && pulse.loadingFocus;
    final loadingNews = widget.news == null && pulse.loadingNews;
    final indicesCard = _MarketPulseFocusCard(
      liveQuotes: widget.liveQuotes,
      focusIndicators: focus,
      loadingFocus: loadingFocus,
      loadingQuotes: widget.pendingPortfolio,
    );
    final newsCard = _RecentNewsPreviewCard(news: news, loading: loadingNews);
    final isWide = widget.isWide;

    if (isWide) {
      return CntEqualHeightRow(
        gap: 32,
        flexes: const [5, 7],
        children: [indicesCard, newsCard],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        indicesCard,
        Divider(height: 40, color: context.cnt.borderSubtle),
        newsCard,
      ],
    );
  }
}

class _MarketPulseFocusCard extends StatelessWidget {
  const _MarketPulseFocusCard({
    required this.liveQuotes,
    required this.focusIndicators,
    required this.loadingFocus,
    required this.loadingQuotes,
  });

  final Map<String, LiveQuoteEntity> liveQuotes;
  final List<FocusIndicatorEntity> focusIndicators;
  final bool loadingFocus, loadingQuotes;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    final ibov = liveQuotes['^BVSP'];
    final usd = liveQuotes['USDBRL=X'];
    final sp500 = liveQuotes['^GSPC'];
    final ifix =
        liveQuotes['IFIX.SA'] ?? liveQuotes['IFIX'] ?? liveQuotes['^IFIX'];

    final indices = [
      (
        label: 'IBOVESPA',
        value: ibov != null ? CntFormat.points(ibov.price) : '—',
        change: ibov?.changePct,
      ),
      (
        label: 'Dólar (USD/BRL)',
        value: usd != null ? AppFormatters.brl(usd.price) : '—',
        change: usd?.changePct,
      ),
      (
        label: 'S&P 500',
        value: sp500 != null ? CntFormat.points(sp500.price) : '—',
        change: sp500?.changePct,
      ),
      (
        label: 'IFIX',
        value:
            ifix != null && CntFormat.isPlausibleMarketPrice('IFIX', ifix.price)
            ? CntFormat.points(ifix.price)
            : '—',
        change:
            ifix != null && CntFormat.isPlausibleMarketPrice('IFIX', ifix.price)
            ? ifix.changePct
            : null,
      ),
    ];

    return CntSectionCard(
      embedded: true,
      title: 'Pulso de Mercado & Focus BCB',
      subtitle: 'Referências macro e índices globais',
      action: CntActionLink(
        label: 'Gráficos',
        onTap: () => context.go(AppDestination.mercado.path),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntEqualHeightRow(
            gap: 10,
            children: [
              _IndexMiniTile(loading: loadingQuotes, item: indices[0]),
              _IndexMiniTile(loading: loadingQuotes, item: indices[1]),
            ],
          ),
          const SizedBox(height: 10),
          CntEqualHeightRow(
            gap: 10,
            children: [
              _IndexMiniTile(loading: loadingQuotes, item: indices[2]),
              _IndexMiniTile(loading: loadingQuotes, item: indices[3]),
            ],
          ),
          const SizedBox(height: 14),
          CntPressable(
            onTap: () => context.go(PanoramaSection.focus.path),
            borderRadius: CntRadius.panels,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: c.elevated.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.landmark, size: 15, color: c.primary),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Boletim Focus BCB',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (loadingFocus)
                    const SizedBox(
                      width: 160,
                      child: CntAreaSkeleton.custom(
                        label: 'Carregando Focus',
                        child: CntBone(1, 14),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        Text(
                          _focusLabel('Selic'),
                          style: CntTheme.monoNum(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.info,
                          ),
                        ),
                        Text(
                          _focusLabel('IPCA'),
                          style: CntTheme.monoNum(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.warning,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _focusLabel(String needle) {
    for (final row in focusIndicators) {
      if (row.name.toLowerCase().contains(needle.toLowerCase()) &&
          row.visibleHorizons.isNotEmpty) {
        return '$needle ${row.visibleHorizons.first.year}: ${CntFormat.percent(row.visibleHorizons.first.value)}';
      }
    }
    return '$needle —';
  }
}

class _IndexMiniTile extends StatelessWidget {
  const _IndexMiniTile({required this.item, required this.loading});
  final bool loading;

  final ({String label, String value, double? change}) item;

  @override
  Widget build(BuildContext context) {
    final change = item.change;

    final symbol = switch (item.label.toUpperCase()) {
      'IBOV' || 'IBOVESPA' => '^BVSP',
      'S&P 500' => '^GSPC',
      'DÓLAR' || 'USD/BRL' || 'DÓLAR (USD/BRL)' => 'USDBRL=X',
      'IFIX' => 'IFIX.SA',
      'BTC' || 'BITCOIN' => 'BTC-USD',
      _ => item.label,
    };

    return CntPressable(
      borderRadius: CntRadius.panels,
      haptic: CntHapticLevel.light,
      onTap: () => context.go(
        '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(symbol)}',
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: CntMetric(
          tone: CntCardTone.inset,
          label: item.label,
          value: loading && item.value == '—' ? null : Text(item.value),
          caption: change == null
              ? const Text('—')
              : CntMetricChange(
                  change: change,
                  child: Text(AppFormatters.percent(change)),
                ),
        ),
      ),
    );
  }
}

class _RecentNewsPreviewCard extends StatelessWidget {
  const _RecentNewsPreviewCard({required this.news, required this.loading});

  final List<NewsItemEntity> news;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    final t = context.cntText;
    final isMobile = MediaQuery.sizeOf(context).width < 768;
    final headlines = news.take(4).toList(growable: false);

    return CntSectionCard(
      embedded: true,
      title: 'Últimas Notícias e Fatos Relevantes',
      subtitle: 'Monitoramento contínuo da sua carteira e macroeconomia',
      action: CntActionLink(
        label: 'Notícias',
        onTap: () => context.go(AppDestination.noticias.path),
      ),
      loadingPlaceholder: loading
          ? Column(
              spacing: 16,
              children: [
                for (var i = 0; i < 4; i++)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      const Row(
                        spacing: 12,
                        children: [
                          SizedBox(width: 56, child: CntBone(1, 16)),
                          Expanded(child: CntBone(.48, 12)),
                        ],
                      ),
                      const CntBone(.96, 15),
                      if (isMobile) const CntBone(.66, 15),
                    ],
                  ),
              ],
            )
          : null,
      child: headlines.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Nenhuma notícia disponível no momento.',
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < headlines.length; i++)
                  CntDataRow(
                    inset: 12,
                    divider: i < headlines.length - 1,
                    onTap: () => context.go(AppDestination.noticias.path),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 5,
                      children: [
                        Text(
                          headlines[i].title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySemiBold.copyWith(height: 1.35),
                        ),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          children: [
                            if (headlines[i].category.isNotEmpty)
                              Text(
                                headlines[i].category,
                                style: t.labelSemiBold.copyWith(
                                  color: c.accent,
                                ),
                              ),
                            Text(
                              '${headlines[i].publisher} · ${CntFormat.dateTimeBr(headlines[i].publishedAt)}',
                              style: t.micro,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Keep the investor's next actions close to the portfolio chart.
class OperationalTriad extends StatelessWidget {
  final Map? fire;
  const OperationalTriad({
    this.fire,
    this.dividends,
    super.key,
    required this.summary,
    required this.alerts,
    required this.isWide,
  });

  final PortfolioSummaryEntity? summary;
  final DividendsConsolidatedSummaryEntity? dividends;
  final List<PriceAlertEntity> alerts;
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
    final goal = FireGoal.read(fire);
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
    final partial = dividends?.incomeBook?['complete'] == false;
    final credit = announced && !isMasked ? _nextCredit() : null;

    final activeAlerts = alerts.where((a) => a.active).toList();
    final tickersPreview = activeAlerts
        .map((a) => a.ticker)
        .toSet()
        .take(3)
        .join(', ');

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
                    : 'Estimativa mensal com base no DY da carteira',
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
              activeAlerts.isEmpty
                  ? 'Nenhum alerta ativo'
                  : CntFormat.plural(
                      activeAlerts.length,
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
              activeAlerts.isEmpty
                  ? 'Defina um preço-alvo em Explorar Ativos'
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
