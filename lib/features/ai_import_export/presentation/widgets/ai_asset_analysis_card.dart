import 'dart:convert';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'ai_report_loading.dart';

/// Leitura do ativo feita pela IA, dentro do Raio-X.
class AiAssetAnalysisCard extends StatelessWidget {
  const AiAssetAnalysisCard({
    super.key,
    required this.asset,
    this.valuation,
    this.analyst,
  });

  /// Para o catálogo e os testes. Padrão: o do app.
  final AiAnalystBloc Function()? analyst;
  final PortfolioAssetEntity asset;
  final Map<String, dynamic>? valuation;

  @override
  Widget build(BuildContext context) {
    if (!context.settings.aiEnabled) return const SizedBox.shrink();
    return BlocProvider<AiAnalystBloc>(
      key: ValueKey((
        context.select((PortfolioFeed bloc) => bloc.state.ownerId),
        asset,
        jsonEncode(valuation),
      )),
      create: (_) => (analyst ?? ScreenFactory.aiAnalystBloc)(),
      child: _AiAssetAnalysisCardBody(asset: asset, valuation: valuation),
    );
  }
}

class _AiAssetAnalysisCardBody extends StatelessWidget {
  const _AiAssetAnalysisCardBody({required this.asset, this.valuation});

  final PortfolioAssetEntity asset;
  final Map<String, dynamic>? valuation;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return BlocBuilder<AiAnalystBloc, AiAnalystState>(
      builder: (context, state) {
        final analysis = state.assetAnalysis;
        final loading = state.assetStatus == AiLoadStatus.loading;
        void request({required bool refresh}) =>
            context.read<AiAnalystBloc>().add(
              AiAssetAnalysisRequested(
                asset: asset,
                valuation: valuation,
                forceRefresh: refresh,
              ),
            );

        return CntCardSurface(
          tone: CntCardTone.inset,
          padding: const EdgeInsets.all(CntSpace.x4),
          child: CntSectionCard(
            embedded: true,
            title: 'Análise fundamentalista com IA',
            action: CntButton.secondary(
              label: analysis == null ? 'Analisar ativo' : 'Atualizar',
              size: CntControlSize.sm,
              icon: LucideIcons.sparkles,
              loading: loading,
              loadingLabel: 'Analisando…',
              onPressed: () => request(refresh: analysis != null),
            ),
            child: loading && analysis == null
                ? const AiReportLoading(briefing: false)
                : analysis == null
                ? state.assetError != null
                      ? CntLoadFailure(
                          subject: 'a análise',
                          cause: state.assetError!.message,
                          onRetry: () => request(refresh: true),
                        )
                      : Text(
                          'Peça uma leitura educativa deste ativo.',
                          style: t.body.copyWith(color: c.textSecondary),
                        )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: CntSpace.x4,
                    children: [
                      if (state.assetError != null)
                        CntLoadFailure(
                          subject: 'a análise',
                          stale: true,
                          staleSince: CntFormat.dateTimeBr(
                            analysis.generatedAt.toIso8601String(),
                          ),
                          onRetry: () => request(refresh: true),
                        ),
                      CntReadingWidth(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: CntSpace.x4,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: CntSpace.x1,
                              children: [
                                Text(
                                  analysis.verdictLabel,
                                  style: t.sectionTitle,
                                ),
                                Text(analysis.summary, style: t.body),
                              ],
                            ),
                            if (analysis.strengths.isNotEmpty)
                              _Points(
                                title: 'Pontos fortes',
                                items: analysis.strengths,
                                icon: CntIcons.success,
                                tone: CntTone.positive,
                              ),
                            if (analysis.risks.isNotEmpty)
                              _Points(
                                title: 'Riscos',
                                items: analysis.risks,
                                icon: CntIcons.warning,
                                tone: CntTone.warning,
                              ),
                            Text(
                              [
                                'Modelo ${analysis.model}',
                                if (analysis.usedFallback) 'modelo reserva',
                                CntFormat.dateTimeBr(analysis.generatedAt),
                                if (analysis.cached) 'resposta guardada',
                              ].join(' · '),
                              style: t.caption.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _Points extends StatelessWidget {
  const _Points({
    required this.title,
    required this.items,
    required this.icon,
    required this.tone,
  });

  final String title;
  final List<String> items;
  final IconData icon;
  final CntTone tone;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Text(title, style: t.labelStrong),
        for (final item in items)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x2,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: CntSpace.x0_5),
                child: CntIcon(icon, size: CntIconSize.sm, tone: tone),
              ),
              Expanded(child: Text(item, style: t.body)),
            ],
          ),
      ],
    );
  }
}
