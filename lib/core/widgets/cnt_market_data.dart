import '../utils/formatters.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:material_ui/material_ui.dart';

enum CntMarketUnit { brl, usd, multiple, percent }

/// Public market data only. Personal positions must use CntMaskedValue.
class CntMarketValue extends StatelessWidget {
  const CntMarketValue({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    this.decimals = 2,
    this.showLabel = false,
  });
  final String label;
  final double? value;
  final CntMarketUnit unit;
  final int decimals;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final number = value;
    final missing = number == null || !number.isFinite;
    final text = missing
        ? 'N/D'
        : switch (unit) {
            CntMarketUnit.usd => AppFormatters.usd(number),
            CntMarketUnit.brl => CntFormat.brl(number),
            CntMarketUnit.multiple => CntFormat.multiple(
              number,
              decimals: decimals,
            ),
            CntMarketUnit.percent => CntFormat.percent(
              number,
              decimals: decimals,
            ),
          };
    final t = context.cntText;
    final output = Text(
      text,
      textAlign: TextAlign.end,
      style: t.tableValue.copyWith(
        color: missing ? context.cnt.textSecondary : context.cnt.textPrimary,
      ),
    );
    return Semantics(
      label: '$label, ${missing ? "indisponível" : text}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (showLabel) Text(label, style: t.micro),
          if (missing)
            Tooltip(message: 'Indicador indisponível', child: output)
          else
            output,
        ],
      ),
    );
  }
}

/// A failed refresh keeps the previous result, unlike an initial failure.
class CntQueryPanel extends StatelessWidget {
  const CntQueryPanel({
    super.key,
    required this.loading,
    required this.failed,
    required this.hasData,
    required this.onRetry,
    required this.child,
    this.onClear,
  });
  final bool loading, failed, hasData;
  final VoidCallback onRetry;
  final VoidCallback? onClear;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading && !hasData) {
      return const CntAreaSkeleton(
        area: SkeletonArea.explore,
        label: 'Buscando ativos',
      );
    }
    final message = failed
        ? (hasData
              ? 'Falha ao atualizar. Exibindo a consulta anterior.'
              : 'Não foi possível carregar os ativos.')
        : (onClear == null
              ? 'Nenhum ativo disponível.'
              : 'Nenhum ativo atende a esses critérios.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (loading)
          const LinearProgressIndicator(semanticsLabel: 'Atualizando ativos'),
        if (failed || !hasData)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cnt.elevated,
              border: Border(
                left: BorderSide(
                  width: 4,
                  color: failed ? context.cnt.negative : context.cnt.info,
                ),
              ),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(message, style: context.cntText.body),
                ),
                OutlinedButton(
                  onPressed: failed ? onRetry : onClear ?? onRetry,
                  child: Text(
                    failed
                        ? 'Tentar novamente'
                        : onClear != null
                        ? 'Limpar filtros'
                        : 'Atualizar lista',
                  ),
                ),
              ],
            ),
          ),
        if (hasData) child,
      ],
    );
  }
}
