import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_ai_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:material_ui/material_ui.dart';

/// Um texto da IA: a faixa à esquerda separa do que é cálculo, e a linha para na
/// largura de leitura.
class InsightAiText extends StatelessWidget {
  const InsightAiText({super.key, required this.child, this.signature});

  final Widget child;

  /// "Gerado por IA · 29/12/2026". Nula quando o bloco já traz a assinatura.
  final String? signature;

  @override
  Widget build(BuildContext context) => CntReadingWidth(
    child: MergeSemantics(
      child: Container(
        padding: const EdgeInsetsDirectional.only(start: CntSpace.x4),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
              color: context.cnt.primary,
              width: CntNotice.stripe,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x2,
          children: [
            if (signature case final signature?)
              Text(signature, style: context.cntText.label),
            DefaultTextStyle.merge(style: context.cntText.body, child: child),
          ],
        ),
      ),
    ),
  );
}

/// Por que o texto da IA não está aqui, ou quantas leituras restam. Sem nada a
/// dizer, não ocupa espaço: use [optional] numa lista.
class InsightAiNotice extends StatelessWidget {
  const InsightAiNotice(
    this.ai, {
    super.key,
    required this.subject,
    this.onRetry,
  });

  static InsightAiNotice? optional(
    InsightAi ai, {
    required String subject,
    VoidCallback? onRetry,
  }) =>
      switch (ai.status) {
        InsightAiStatus.off ||
        InsightAiStatus.dailyLimit ||
        InsightAiStatus.failed => true,
        _ => ai.fewRemaining != null,
      }
      ? InsightAiNotice(ai, subject: subject, onRetry: onRetry)
      : null;

  final InsightAi ai;

  /// Com artigo: "a explicação".
  final String subject;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => switch (ai.status) {
    InsightAiStatus.off => const CntNotice(
      type: CntNoticeType.info,
      message: InsightAiCopy.off,
    ),
    InsightAiStatus.dailyLimit => const CntNotice(
      type: CntNoticeType.info,
      message: InsightAiCopy.dailyLimit,
    ),
    InsightAiStatus.failed => CntNotice(
      type: CntNoticeType.warning,
      message: '${InsightAiCopy.failed(subject)}.',
      action: onRetry == null
          ? null
          : CntButton.ghost(
              label: 'Tentar de novo',
              size: CntControlSize.sm,
              icon: CntIcons.refresh,
              onPressed: onRetry,
            ),
    ),
    _ => switch (ai.fewRemaining) {
      null => const SizedBox.shrink(),
      final left => Text(
        InsightAiCopy.remaining(left),
        style: context.cntText.caption.copyWith(
          color: context.cnt.textSecondary,
        ),
      ),
    },
  };
}
