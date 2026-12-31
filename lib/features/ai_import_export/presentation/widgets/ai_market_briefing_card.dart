import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';

import 'ai_journey_note.dart';
import 'ai_report_loading.dart';

import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';

/// Resumo do dia card embedded in `Notícias e Focus`.
class AiMarketBriefingCard extends StatelessWidget {
  const AiMarketBriefingCard({
    super.key,
    required this.headlines,
    required this.focusIndicators,
    this.narrator,
    this.analyst,
    this.headlineShown = true,
  });

  /// Falso onde a manchete já abre a página.
  final bool headlineShown;

  /// Para o catálogo e os testes. Padrão: o do app.
  final AiAnalystBloc Function()? analyst;

  final List<String> headlines;
  final List<FocusIndicatorEntity> focusIndicators;

  /// Dá o resumo da Travessia ao pedido e recebe a nota. Nulo, o boletim sai sem.
  final JourneyNarrator? narrator;

  @override
  Widget build(BuildContext context) {
    if (!context.settings.aiEnabled) return const SizedBox.shrink();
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
      create: (_) => (analyst ?? ScreenFactory.aiAnalystBloc)(),
      child: _AiMarketBriefingBody(
        headlines: headlines,
        focusIndicators: focusIndicators,
        narrator: narrator,
        headlineShown: headlineShown,
      ),
    );
  }
}

class _AiMarketBriefingBody extends StatefulWidget {
  const _AiMarketBriefingBody({
    required this.headlines,
    required this.focusIndicators,
    required this.narrator,
    required this.headlineShown,
  });

  final bool headlineShown;
  final List<String> headlines;
  final List<FocusIndicatorEntity> focusIndicators;
  final JourneyNarrator? narrator;

  @override
  State<_AiMarketBriefingBody> createState() => _AiMarketBriefingBodyState();
}

class _AiMarketBriefingBodyState extends State<_AiMarketBriefingBody> {
  /// A narração do pedido em curso.
  JourneyNarrationRequest? _narration;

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
    final focusJson = widget.focusIndicators
        .map(
          (f) => <String, dynamic>{
            'name': f.name,
            'horizons': {for (final h in f.visibleHorizons) h.year: h.value},
            'value2026': f.value2026,
            'value2027': f.value2027,
          },
        )
        .toList(growable: false);

    final narration = _narration = widget.narrator?.call(tickers);
    context.read<AiAnalystBloc>().add(
      AiMarketBriefingRequested(
        portfolioTickers: tickers,
        allocationSummary: allocation,
        headlines: widget.headlines,
        focus: focusJson,
        journey: narration?.digest,
        forceRefresh: forceRefresh,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return BlocConsumer<AiAnalystBloc, AiAnalystState>(
      listenWhen: (before, after) =>
          before.briefingStatus != after.briefingStatus &&
          after.briefingStatus == AiLoadStatus.ready,
      listener: (_, state) {
        if (state.briefing case final briefing?) {
          _narration?.deliver(briefing.journeyNote, briefing.generatedAt);
        }
      },
      builder: (context, state) {
        final briefing = state.briefing;
        final isLoading = state.briefingStatus == AiLoadStatus.loading;
        final error = state.briefingError;

        return CntCardSurface(
          tone: CntCardTone.featured,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: context.cntDensity.titleGap,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: CntSpace.x3,
                runSpacing: CntSpace.x2,
                children: [
                  Semantics(
                    header: true,
                    child: Text('Resumo do dia', style: t.sectionTitle),
                  ),
                  CntButton.secondary(
                    label: briefing == null ? 'Gerar resumo' : 'Atualizar',
                    icon: LucideIcons.sparkles,
                    size: CntControlSize.sm,
                    loading: isLoading,
                    loadingLabel: 'Gerando…',
                    onPressed: () =>
                        _trigger(context, forceRefresh: briefing != null),
                  ),
                ],
              ),
              if (isLoading && briefing == null)
                const AiReportLoading(briefing: true)
              else ...[
                if (error != null)
                  CntLoadFailure(
                    subject: 'o resumo do dia',
                    cause: error.message,
                    stale: briefing != null,
                    staleSince: briefing == null
                        ? null
                        : CntFormat.dateTimeBr(
                            briefing.generatedAt.toIso8601String(),
                          ),
                    size: CntStateSize.inline,
                    onRetry: () => _trigger(context, forceRefresh: true),
                  ),
                if (briefing != null)
                  AiBriefingContent(
                    briefing,
                    headlineShown: widget.headlineShown,
                  )
                else if (error == null)
                  CntReadingWidth(
                    child: Text(
                      'Uma IA resume as manchetes do dia e o que elas podem mudar na sua carteira. $_sentToAi',
                      style: t.body.copyWith(color: context.cnt.textSecondary),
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

const _sentToAi =
    'Ela recebe até 12 códigos de ativos, o peso de cada classe, as manchetes, '
    'as projeções do Boletim Focus e um resumo da sua Travessia, com tipos de '
    'marco, datas, percentuais e contagens de meses e de compras. Quantidades e '
    'valores em reais não são enviados.';

/// The finished summary. Model and data sent open in "Sobre este resumo".
class AiBriefingContent extends StatelessWidget {
  const AiBriefingContent(
    this.briefing, {
    super.key,
    this.headlineShown = true,
  });

  /// Falso onde a manchete já abre a página.
  final bool headlineShown;
  final AiMarketBriefingEntity briefing;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    Widget section(String title, IconData icon, List<String> lines) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x1_5,
      children: [
        Text(title, style: t.bodyStrong),
        for (final line in lines)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x2,
            children: [
              // Na primeira linha do texto, também com ele ampliado.
              SizedBox(
                height: MediaQuery.textScalerOf(context)
                    .scale(t.body.fontSize! * t.body.height!),
                child: Icon(icon, size: CntSize.iconSm, color: c.focus),
              ),
              Expanded(child: Text(line, style: t.body)),
            ],
          ),
      ],
    );
    final tone = briefing.sentiment.trim();
    return CntReadingWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x2,
            children: [
              if (headlineShown) Text(briefing.headline, style: t.bodyStrong),
              if (tone.isNotEmpty) CntBadge('Tom do dia: $tone'),
              Text(briefing.summary, style: t.body),
            ],
          ),
          if (briefing.portfolioImpact.isNotEmpty)
            section('Impacto na carteira', LucideIcons.briefcase, [
              briefing.portfolioImpact,
            ]),
          if (briefing.journeyNote case final note?) AiJourneyNote(note),
          if (briefing.watchToday.isNotEmpty)
            section('O que acompanhar', LucideIcons.eye, briefing.watchToday),
          if (briefing.macroHighlights.isNotEmpty)
            section(
              'Na economia',
              LucideIcons.landmark,
              briefing.macroHighlights,
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: CntPopover(
              announce: true,
              builder: (context, node, toggle, open) => CntButton.quiet(
                label: 'Sobre este resumo',
                icon: CntIcons.info,
                size: CntControlSize.sm,
                focusNode: node,
                selected: open,
                onPressed: toggle,
              ),
              content: (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: CntSpace.x3,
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
                  ])
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: context.cntText.caption.copyWith(
                            color: context.cnt.textSecondary,
                          ),
                        ),
                        Text(value, style: context.cntText.body),
                      ],
                    ),
                  Text(
                    'A IA pode errar. Confira as manchetes antes de decidir.',
                    style: context.cntText.caption.copyWith(
                      color: context.cnt.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
