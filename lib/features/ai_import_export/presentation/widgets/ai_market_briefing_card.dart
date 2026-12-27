import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/app_semantic_colors.dart';
import 'package:comprei_no_topo_app/core/theme/app_typography.dart';

import 'ai_report_loading.dart';

import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';

/// Resumo Diário Inteligente com IA card embedded in `Notícias e Focus`.
class AiMarketBriefingCard extends StatelessWidget {
  const AiMarketBriefingCard({
    super.key,
    required this.headlines,
    required this.focusIndicators,
  });

  final List<String> headlines;
  final List<FocusIndicatorEntity> focusIndicators;

  @override
  Widget build(BuildContext context) {
    final portfolio = context.select(
      (PortfolioFeed b) => (
        ownerId: b.state.ownerId,
        isAuthenticated: b.state.isAuthenticated,
        snapshot: b.state.snapshot,
        summary: b.state.summary,
      ),
    );
    return BlocProvider<AiAnalystBloc>(
      key: ValueKey((
        portfolio.ownerId,
        portfolio.isAuthenticated,
        portfolio.snapshot,
        portfolio.summary,
        Object.hashAll(headlines),
        Object.hashAll(focusIndicators),
      )),
      create: (_) => ScreenFactory.aiAnalystBloc(),
      child: _AiMarketBriefingBody(
        headlines: headlines,
        focusIndicators: focusIndicators,
      ),
    );
  }
}

class _AiMarketBriefingBody extends StatelessWidget {
  const _AiMarketBriefingBody({
    required this.headlines,
    required this.focusIndicators,
  });

  final List<String> headlines;
  final List<FocusIndicatorEntity> focusIndicators;

  void _trigger(BuildContext context, {bool forceRefresh = false}) {
    final pState = context.read<PortfolioFeed>().state;
    final tickers = pState.snapshot.assets
        .map((a) => a.ticker)
        .take(12)
        .toList(growable: false);
    final allocation = <String, double>{
      for (final a in (pState.summary?.allocations ?? const []))
        a.assetClass.label as String: a.actualPct as double,
    };
    final focusJson = focusIndicators
        .map(
          (f) => <String, dynamic>{
            'name': f.name,
            'horizons': {for (final h in f.visibleHorizons) h.year: h.value},
            'value2026': f.value2026,
            'value2027': f.value2027,
          },
        )
        .toList(growable: false);

    context.read<AiAnalystBloc>().add(
      AiMarketBriefingRequested(
        portfolioTickers: tickers,
        allocationSummary: allocation,
        headlines: headlines,
        focus: focusJson,
        forceRefresh: forceRefresh,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    return BlocBuilder<AiAnalystBloc, AiAnalystState>(
      builder: (context, state) {
        final briefing = state.briefing;
        final isLoading = state.briefingStatus == AiLoadStatus.loading;

        return CntSectionCard(
          embedded: true,
          title: 'Resumo Diário Inteligente com IA',
          action: OutlinedButton.icon(
            onPressed: isLoading
                ? null
                : () => _trigger(context, forceRefresh: briefing != null),
            icon: const Icon(LucideIcons.sparkles, size: 18),
            label: Text(
              isLoading
                  ? 'Gerando...'
                  : (briefing == null ? 'Gerar Briefing' : 'Atualizar'),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLoading && briefing == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: AiReportLoading(briefing: true),
                )
              else if (state.briefingError != null) ...[
                Text(
                  state.briefingError!.message,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: semantic.negative),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => _trigger(context, forceRefresh: true),
                  child: const Text('Tentar novamente'),
                ),
              ] else if (briefing == null)
                Text(
                  'Ao gerar o resumo, a IA recebe até 12 códigos de ativos, a alocação por classe, manchetes e projeções Focus.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        briefing.headline,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      briefing.sentiment,
                      style: AppTypography.mono(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: semantic.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(briefing.summary),
                if (briefing.portfolioImpact.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Impacto na carteira: ${briefing.portfolioImpact}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: semantic.textPrimary),
                  ),
                ],
                if (briefing.watchToday.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final item in briefing.watchToday)
                    Text(
                      '• $item',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
                const SizedBox(height: 10),
                Text(
                  'Modelo: ${briefing.model}${briefing.usedFallback ? ' (fallback)' : ''}${briefing.cached ? ' • cache' : ''}',
                  style: AppTypography.mono(
                    fontSize: 12,
                    color: semantic.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
