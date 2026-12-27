import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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
    final c = context.cnt;
    final t = context.cntText;
    final output = Text(
      text,
      textAlign: showLabel ? TextAlign.start : TextAlign.end,
      style: missing
          ? t.tableValue.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
              decorationColor: c.textSecondary,
            )
          : t.tableValue,
    );
    return Semantics(
      label: '$label, ${missing ? "indisponível" : text}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: showLabel
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        spacing: 2,
        children: [
          if (showLabel) Text(label, style: t.micro),
          if (missing)
            Tooltip(
              message: 'Indicador indisponível',
              excludeFromSemantics: true,
              child: output,
            )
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
    if (loading && !hasData) return child;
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
        if (loading) const CntRefreshMark(label: 'Atualizando ativos'),
        if (!loading && (failed || !hasData)) ...[
          CntNotice(
            type: !failed
                ? CntNoticeType.info
                : hasData
                ? CntNoticeType.warning
                : CntNoticeType.error,
            message: message,
            action: OutlinedButton.icon(
              onPressed: failed ? onRetry : onClear ?? onRetry,
              icon: Icon(
                !failed && onClear != null
                    ? LucideIcons.listFilter
                    : LucideIcons.refreshCw,
              ),
              label: Text(
                failed
                    ? 'Tentar novamente'
                    : onClear != null
                    ? 'Limpar filtros'
                    : 'Atualizar lista',
              ),
            ),
          ),
          if (hasData) const SizedBox(height: 12),
        ],
        if (hasData) child,
      ],
    );
  }
}
