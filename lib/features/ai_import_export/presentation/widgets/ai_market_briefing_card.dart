import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/app_semantic_colors.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';

import 'ai_report_loading.dart';

import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';

/// Resumo do dia card embedded in `Notícias e Focus`.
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
          title: 'Resumo do dia',
          action: OutlinedButton.icon(
            onPressed: isLoading
                ? null
                : () => _trigger(context, forceRefresh: briefing != null),
            icon: const Icon(LucideIcons.sparkles, size: 18),
            label: Text(
              isLoading
                  ? 'Gerando...'
                  : (briefing == null ? 'Gerar resumo' : 'Atualizar'),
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
                  'Uma IA resume as manchetes do dia e o que elas podem mudar na sua carteira. $_sentToAi',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                AiBriefingContent(briefing),
            ],
          ),
        );
      },
    );
  }
}

const _sentToAi =
    'Ela recebe até 12 códigos de ativos, o peso de cada classe, as manchetes e '
    'as projeções do Boletim Focus. Quantidades e valores em reais não são enviados.';

/// The finished summary. Model and data sent open in "Sobre este resumo".
class AiBriefingContent extends StatelessWidget {
  const AiBriefingContent(this.briefing, {super.key});

  final AiMarketBriefingEntity briefing;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    Widget section(String title, List<String> lines) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(title, style: t.labelSemiBold),
          for (final line in lines) Text(line, style: t.body),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(briefing.headline, style: t.bodySemiBold),
        if (briefing.sentiment.trim().isNotEmpty)
          Text('Tom do dia: ${briefing.sentiment}', style: t.label),
        const SizedBox(height: 6),
        Text(briefing.summary, style: t.body),
        if (briefing.portfolioImpact.isNotEmpty)
          section('Impacto na carteira', [briefing.portfolioImpact]),
        if (briefing.watchToday.isNotEmpty)
          section('O que acompanhar', [
            for (final item in briefing.watchToday) '• $item',
          ]),
        if (briefing.macroHighlights.isNotEmpty)
          section('Na economia', [
            for (final item in briefing.macroHighlights) '• $item',
          ]),
        const SizedBox(height: 8),
        TextButton.icon(
          icon: const Icon(LucideIcons.info, size: 16),
          label: const Text('Sobre este resumo'),
          onPressed: () => showCntRightDrawer<void>(
            context: context,
            title: 'Sobre este resumo',
            body: Builder(
              builder: (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (name, value) in [
                    (
                      'Gerado em',
                      CntFormat.dateTimeBr(
                        briefing.generatedAt.toIso8601String(),
                      ),
                    ),
                    ('Modelo de IA', briefing.model),
                    if (briefing.usedFallback)
                      (
                        'Modelo alternativo',
                        'O principal não respondeu a tempo.',
                      ),
                    if (briefing.cached)
                      ('Reaproveitado', 'É a resposta de um pedido recente.'),
                    ('Dados enviados', _sentToAi),
                  ]) ...[
                    Text(name, style: context.cntText.label),
                    const SizedBox(height: 2),
                    Text(value, style: context.cntText.body),
                    const SizedBox(height: 14),
                  ],
                  Text(
                    'A IA pode errar. Confira as manchetes antes de decidir.',
                    style: context.cntText.label,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
