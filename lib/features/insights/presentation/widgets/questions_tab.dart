import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_ai_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/questions_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/answer_chart.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_ai_text.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A lista fechada de perguntas e a resposta da escolhida. Sem campo de texto.
class QuestionsTab extends StatelessWidget {
  const QuestionsTab(
    this.view, {
    super.key,
    required this.onSelect,
    this.selected,
    this.onExplain,
  });

  final QuestionsView view;

  /// Nula, ou sem resposta, vale a primeira respondida.
  final QuestionId? selected;
  final ValueChanged<QuestionId> onSelect;
  final ValueChanged<QuestionId>? onExplain;

  static IconData _icon(QuestionId id) => switch (id) {
    QuestionId.incomeSources => LucideIcons.handCoins,
    QuestionId.concentration => LucideIcons.chartPie,
    QuestionId.goalGap => LucideIcons.target,
    QuestionId.monthMovers => LucideIcons.arrowUpDown,
    QuestionId.versusIndexes => LucideIcons.chartLine,
    QuestionId.marketDrop => LucideIcons.trendingDown,
  };

  @override
  Widget build(BuildContext context) {
    final open = view.questions
        .where((q) => q.id == (selected ?? view.first) && q.answer != null)
        .followedBy(view.questions.where((q) => q.id == view.first))
        .firstOrNull;
    Widget item(QuestionView question) {
      final card = CntLinkCard(
        key: ValueKey(question.id),
        flat: true,
        icon: _icon(question.id),
        title: QuestionsCopy.text(question.id),
        enabled: question.answer != null,
        selected: question.id == open?.id,
        onTap: () => onSelect(question.id),
      );
      final gap = question.gap;
      if (gap == null) return card;
      // O motivo fica fora do item desligado, para não perder o contraste.
      return MergeSemantics(
        child: insightStack(spacing: 0, [
          card,
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: CntSpace.x10 + CntSpace.x1,
              bottom: CntSpace.x2,
            ),
            child: Text(
              QuestionsCopy.gap(gap),
              style: context.cntText.caption.copyWith(
                color: context.cnt.textSecondary,
              ),
            ),
          ),
        ]),
      );
    }

    Widget answer({required bool titled}) => open == null
        ? const CntCardSurface(
            child: CntEmptyState(
              kind: CntEmptyKind.unavailable,
              title: QuestionsCopy.noneTitle,
              message: QuestionsCopy.noneMessage,
            ),
          )
        : _Answer(
            open,
            titled: titled,
            key: ValueKey((QuestionsTab, open.id)),
            onExplain: onExplain == null ? null : () => onExplain!(open.id),
          );
    return LayoutBuilder(
      builder: (context, box) {
        if (QuestionsLayout.sideBySide(context, box.maxWidth)) {
          return QuestionsLayout(
            list: CntSectionCard(
              title: QuestionsCopy.list,
              child: insightStack(
                spacing: 0,
                view.questions.map(item).toList(),
              ),
            ),
            answer: answer(titled: true),
          );
        }
        // Empilhada, a resposta fica logo abaixo da pergunta tocada.
        return insightStack(spacing: CntSpace.x2, [
          for (final question in view.questions) ...[
            item(question),
            if (question.id == open?.id) answer(titled: false),
          ],
          if (open == null) answer(titled: false),
        ]);
      },
    );
  }
}

/// A lista à esquerda e a resposta no resto. Em área estreita, empilhadas.
class QuestionsLayout extends StatelessWidget {
  const QuestionsLayout({super.key, required this.list, required this.answer});

  static bool sideBySide(BuildContext context, double width) =>
      width / MediaQuery.textScalerOf(context).scale(1) >=
      CntPageScaffold.asideMin + CntSize.readingMax - CntSpace.x16;

  final Widget list, answer;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => sideBySide(context, box.maxWidth)
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x6,
            children: [
              SizedBox(
                width: MediaQuery.textScalerOf(context)
                    .scale(CntPageScaffold.asideMin)
                    .clamp(CntPageScaffold.asideMin, box.maxWidth / 2),
                child: list,
              ),
              Expanded(child: answer),
            ],
          )
        : insightStack(spacing: CntSpace.x4, [list, answer]),
  );
}

class _Answer extends StatelessWidget {
  const _Answer(
    this.question, {
    super.key,
    required this.titled,
    required this.onExplain,
  });

  final QuestionView question;

  /// Logo abaixo da pergunta, a resposta não a repete.
  final bool titled;
  final VoidCallback? onExplain;

  @override
  Widget build(BuildContext context) {
    final answer = question.answer!, ai = question.ai;
    final explanation = question.explanation;
    final waiting = ai.status == InsightAiStatus.loading;
    return CntSectionCard(
      title: titled ? QuestionsCopy.text(question.id) : null,
      subtitle: answer.note,
      child: insightStack(spacing: CntSpace.x6, [
        CntStatStrip(
          maxItemWidth: CntStatStrip.itemMax,
          children: [
            for (final figure in answer.figures)
              CntMetric(
                label: figure.label,
                value: AnswerFigureText(figure),
                caption: figure.caption == null ? null : Text(figure.caption!),
              ),
          ],
        ),
        AnswerChartView(answer.chart),
        const CntDivider(),
        if (explanation != null)
          InsightAiText(
            signature: InsightAiCopy.signature(explanation.generatedAt),
            child: Text(explanation.text),
          ),
        ?InsightAiNotice.optional(
          ai,
          subject: QuestionsCopy.explanationSubject,
          onRetry: onExplain,
        ),
        if (explanation == null &&
            (waiting || ai.status == InsightAiStatus.ready))
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CntButton.secondary(
              label: QuestionsCopy.explain,
              icon: LucideIcons.sparkles,
              loading: waiting,
              onPressed: onExplain,
            ),
          ),
      ]),
    );
  }
}
