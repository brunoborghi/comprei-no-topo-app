import 'dart:convert';

import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/app_semantic_colors.dart';
import 'package:comprei_no_topo_app/core/theme/app_typography.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Embedded AI Fundamentalist Analysis card inside SecurityRaioXPane.
class AiAssetAnalysisCard extends StatelessWidget {
  const AiAssetAnalysisCard({
    super.key,
    required this.asset,
    this.valuation,
  });

  final PortfolioAssetEntity asset;
  final Map<String, dynamic>? valuation;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AiAnalystBloc>(
      key: ValueKey((
        context.select((PortfolioBloc bloc) => bloc.state.ownerId),
        asset,
        jsonEncode(valuation),
      )),
      create: (_) => getIt<AiAnalystBloc>(),
      child: _AiAssetAnalysisCardBody(asset: asset, valuation: valuation),
    );
  }
}

class _AiAssetAnalysisCardBody extends StatelessWidget {
  const _AiAssetAnalysisCardBody({
    required this.asset,
    this.valuation,
  });

  final PortfolioAssetEntity asset;
  final Map<String, dynamic>? valuation;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    return BlocBuilder<AiAnalystBloc, AiAnalystState>(
      builder: (context, state) {
        final analysis = state.assetAnalysis;
        final isLoading = state.assetStatus == AiLoadStatus.loading;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 20,
                      color: semantic.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Análise Fundamentalista com IA',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: isLoading
                          ? null
                          : () {
                              context.read<AiAnalystBloc>().add(
                                    AiAssetAnalysisRequested(
                                      asset: asset,
                                      valuation: valuation,
                                      forceRefresh: analysis != null,
                                    ),
                                  );
                            },
                      icon: const Icon(Icons.bolt_rounded, size: 18),
                      label: Text(
                        isLoading
                            ? 'Analisando...'
                            : (analysis == null ? 'Analisar ativo' : 'Atualizar'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (isLoading && analysis == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: CntAreaSkeleton.compact(
                      rows: 3,
                      label: 'Carregando análise',
                    ),
                  )
                else if (state.assetError != null) ...[
                  Text(
                    state.assetError!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: semantic.negative,
                        ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () {
                      context.read<AiAnalystBloc>().add(
                            AiAssetAnalysisRequested(
                              asset: asset,
                              valuation: valuation,
                              forceRefresh: true,
                            ),
                          );
                    },
                    child: const Text('Tentar novamente'),
                  ),
                ] else if (analysis == null)
                  Text(
                    'Solicite uma leitura educacional via Cloud Run (custo zero com failover automático).',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else ...[
                  Text(
                    analysis.verdictLabel,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: semantic.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    analysis.summary,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (analysis.strengths.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'PONTOS FORTES',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: semantic.positive,
                          ),
                    ),
                    for (final s in analysis.strengths)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('• $s',
                            style: Theme.of(context).textTheme.bodySmall),
                      ),
                  ],
                  if (analysis.risks.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'RISCOS',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: semantic.negative,
                          ),
                    ),
                    for (final r in analysis.risks)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('• $r',
                            style: Theme.of(context).textTheme.bodySmall),
                      ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    'Modelo: ${analysis.model}${analysis.usedFallback ? ' (fallback rápido)' : ''}${analysis.cached ? ' • cache' : ''}',
                    style: AppTypography.mono(
                      fontSize: 12,
                      color: semantic.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
