import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_ai_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/letter_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/letter_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/finding_card.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_ai_text.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A carta da semana e o arquivo.
class LetterTab extends StatelessWidget {
  const LetterTab(
    this.view, {
    super.key,
    required this.onOpen,
    this.week,
    this.onWrite,
  });

  static const minItem = 360.0;

  final LetterView view;

  /// A carta aberta, do arquivo. Nula, vale a desta semana.
  final String? week;
  final ValueChanged<String?> onOpen;
  final VoidCallback? onWrite;

  @override
  Widget build(BuildContext context) {
    final old = view.archive.where((letter) => letter.week == week).firstOrNull;
    final letter = old ?? view.current;
    return insightStack(spacing: context.cntDensity.sectionGap, [
      if (old == null)
        ?InsightAiNotice.optional(
          view.ai,
          subject: LetterCopy.subject,
          onRetry: onWrite,
        ),
      if (letter != null)
        _Letter(
          letter,
          view: view,
          current: old == null,
          onBack: old == null ? null : () => onOpen(null),
        )
      else if (view.ai.status == InsightAiStatus.loading)
        const _Writing()
      else
        CntCardSurface(
          child: view.nothingNew
              ? const CntEmptyState(
                  kind: CntEmptyKind.done,
                  title: LetterCopy.nothingNew,
                  message: LetterCopy.nothingNewMessage,
                )
              : CntEmptyState(
                  kind: CntEmptyKind.unavailable,
                  title: LetterCopy.notWritten,
                  message: LetterCopy.notWrittenMessage,
                  actionLabel: LetterCopy.write,
                  // Fora disso, o aviso acima diz por quê e traz a ação.
                  onAction: view.ai.status == InsightAiStatus.ready
                      ? onWrite
                      : null,
                ),
        ),
      _Archive(view.archive, open: old?.week, onOpen: onOpen),
    ]);
  }
}

/// A forma da carta enquanto a IA escreve.
class _Writing extends StatelessWidget {
  const _Writing();

  @override
  Widget build(BuildContext context) => CntSectionCard(
    title: LetterCopy.writing,
    loadingPlaceholder: const CntReadingWidth(
      child: CntShapedSkeleton.lines(count: 5),
    ),
    child: const SizedBox.shrink(),
  );
}

class _Letter extends StatelessWidget {
  const _Letter(
    this.letter, {
    required this.view,
    required this.current,
    required this.onBack,
  });

  final Letter letter;
  final LetterView view;
  final bool current;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return CntSectionCard(
      title: LetterCopy.title(letter, current: current),
      subtitle: current ? LetterCopy.week(letter) : null,
      action: onBack == null
          ? null
          : CntButton.ghost(
              label: LetterCopy.backToCurrent,
              size: CntControlSize.sm,
              onPressed: onBack,
            ),
      child: insightStack(spacing: CntSpace.x6, [
        InsightAiText(
          signature: InsightAiCopy.signature(letter.generatedAt),
          child: Text(
            letter.opening,
            textScaler: CntTextStyles.displayScaler(context),
            style: t.lead,
          ),
        ),
        // Uma carta só com a Travessia não tem item.
        if (letter.items.isNotEmpty)
          CntFlowGrid(
            minItemWidth: LetterTab.minItem,
            gap: CntSpace.x6,
            rowGap: CntSpace.x6,
            fillLastRow: true,
            children: [
              for (final item in letter.items)
                insightStack(spacing: CntSpace.x4, [
                  InsightAiText(child: Text(item.text)),
                  if (view.findings[item.findingId] case final finding?)
                    FindingCard(finding),
                ]),
            ],
          ),
        InsightAiText(child: Text(letter.closing)),
      ]),
    );
  }
}

class _Archive extends StatelessWidget {
  const _Archive(this.letters, {required this.open, required this.onOpen});

  final List<Letter> letters;
  final String? open;
  final ValueChanged<String?> onOpen;

  @override
  Widget build(BuildContext context) => CntSectionCard(
    title: LetterCopy.archive,
    count: letters.isEmpty ? null : letters.length,
    child: letters.isEmpty
        ? const CntEmptyState(
            kind: CntEmptyKind.unavailable,
            size: CntStateSize.inline,
            title: LetterCopy.noArchive,
            message: LetterCopy.noArchiveMessage,
          )
        : CntFlowGrid(
            minItemWidth: CntPageScaffold.asideMin,
            gap: CntSpace.x4,
            rowGap: 0,
            children: [
              for (final letter in letters)
                CntLinkCard(
                  flat: true,
                  icon: LucideIcons.mail,
                  title: LetterCopy.week(letter),
                  subtitle: LetterCopy.items(letter),
                  selected: letter.week == open,
                  onTap: () => onOpen(letter.week),
                ),
            ],
          ),
  );
}
