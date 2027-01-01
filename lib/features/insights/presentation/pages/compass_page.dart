import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/findings_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/letter_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/mirror_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/questions_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/what_if_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/findings_tab.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/letter_tab.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/mirror_tab.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/questions_tab.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/what_if_tab.dart';
import 'package:material_ui/material_ui.dart';

/// A Bússola: o que mudou na carteira e merece atenção. Recebe tudo pronto de
/// [sources] e não faz requisição.
class CompassPage extends StatefulWidget {
  const CompassPage({
    super.key,
    required this.tab,
    required this.onTabChanged,
    this.sources = const InsightSources(),
  });

  static const unavailable = 'Esta aba ainda não está disponível';

  final InsightTab tab;
  final ValueChanged<InsightTab> onTabChanged;
  final InsightSources sources;

  @override
  State<CompassPage> createState() => _CompassPageState();
}

class _CompassPageState extends State<CompassPage> {
  final _scroll = ScrollController();

  // O que a pessoa escolheu em cada aba. Fica aqui para não se perder na troca.
  String? _week;
  QuestionId? _question;
  WhatIfId? _scenario;

  @override
  void didUpdateWidget(CompassPage old) {
    super.didUpdateWidget(old);
    // As abas ficam presas: quem troca no meio de uma lê a outra do começo.
    if (old.tab != widget.tab && _scroll.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CntPageScaffold(
    controller: _scroll,
    tabs: CntUnderlineTabs<InsightTab>.labels(
      items: [for (final tab in InsightTab.values) (id: tab, label: tab.label)],
      selected: widget.tab,
      onChanged: widget.onTabChanged,
    ),
    notice: const CntOfflineNotice(),
    body: [Builder(key: ValueKey(widget.tab), builder: _body)],
  );

  Widget _body(BuildContext context) {
    final sources = widget.sources;
    return switch (widget.tab) {
      InsightTab.achados => _region<FindingsView>(
        context,
        sources.findings,
        subject: 'os achados',
        isEmpty: (view) => view.findings.isEmpty && view.skippedFunds == 0,
        builder: (view) => FindingsTab(
          view,
          onShown: () => sources.onFindingsShown?.call(context),
          onRetryFunds: () => sources.onRetryFunds?.call(context),
        ),
      ),
      InsightTab.carta => _region(
        context,
        sources.letter,
        subject: 'as cartas',
        builder: (view) => LetterTab(
          view,
          week: _week,
          onOpen: (week) => setState(() => _week = week),
          onWrite: () => sources.onWriteLetter?.call(context),
        ),
      ),
      InsightTab.perguntas => _region(
        context,
        sources.questions,
        subject: 'as respostas',
        builder: (view) => QuestionsTab(
          view,
          selected: _question,
          onSelect: (question) => setState(() => _question = question),
          onExplain: (question) => sources.onExplain?.call(context, question),
        ),
      ),
      InsightTab.espelho => _region(
        context,
        sources.mirror,
        subject: 'as compras',
        builder: MirrorTab.new,
      ),
      InsightTab.eSe => _region(
        context,
        sources.whatIf,
        subject: 'os cenários',
        isEmpty: (view) => view.scenarios.isEmpty,
        builder: (view) => WhatIfTab(
          view,
          selected: _scenario,
          onSelect: (scenario) => setState(() => _scenario = scenario),
        ),
      ),
    };
  }

  /// O estado de uma aba. Sem fonte ligada, ela diz que ainda não existe, em vez
  /// de um esqueleto que nunca termina.
  Widget _region<T>(
    BuildContext context,
    InsightSource<T>? source, {
    required String subject,
    required Widget Function(T view) builder,
    bool Function(T view)? isEmpty,
  }) => switch (source?.call(context)) {
    null => const CntEmptyState(
      kind: CntEmptyKind.unavailable,
      size: CntStateSize.page,
      title: CompassPage.unavailable,
    ),
    InsightTabLoading() => InsightSkeleton(widget.tab),
    InsightTabEmpty() => _empty(context),
    InsightTabReady(:final view) when isEmpty?.call(view) ?? false => _empty(
      context,
    ),
    InsightTabPartial(:final onRetry, :final retrying) => CntLoadFailure(
      size: CntStateSize.page,
      title: FindingsCopy.partialTitle,
      subject: subject,
      cause: FindingsCopy.partial,
      onRetry: onRetry,
      retrying: retrying,
    ),
    InsightTabFailure(:final onRetry, :final retrying) => CntLoadFailure(
      size: CntStateSize.page,
      subject: subject,
      onRetry: onRetry,
      retrying: retrying,
    ),
    InsightTabReady(
      :final view,
      :final onRetry,
      :final retrying,
      :final missing,
    ) =>
      insightStack(spacing: context.cntDensity.sectionGap, [
        if (onRetry != null)
          CntLoadFailure(
            subject: subject,
            stale: true,
            title: missing?.title,
            staleNote: missing?.note,
            onRetry: onRetry,
            retrying: retrying,
          ),
        builder(view),
      ]),
  };

  Widget _empty(BuildContext context) {
    VoidCallback? open(AppDestination at) =>
        CntPathOpener.actionOf(context, CntPathTarget.destination(at));
    final (title, message, label, action) = switch (widget.tab) {
      InsightTab.achados => (
        FindingsCopy.emptyTitle,
        FindingsCopy.emptyMessage,
        FindingsCopy.emptyAction,
        open(AppDestination.visaoGeral),
      ),
      InsightTab.carta => (
        LetterCopy.nothingNew,
        LetterCopy.nothingNewMessage,
        'Ver achados',
        () => widget.onTabChanged(InsightTab.achados),
      ),
      InsightTab.perguntas => (
        QuestionsCopy.noneTitle,
        QuestionsCopy.noneMessage,
        'Ver Meus ativos',
        open(AppDestination.ativos),
      ),
      InsightTab.espelho => (
        MirrorCopy.shortTitle,
        MirrorCopy.shortMessage(0),
        'Ver Extrato',
        open(AppDestination.extrato),
      ),
      InsightTab.eSe => (
        WhatIfCopy.emptyTitle,
        WhatIfCopy.emptyMessage,
        WhatIfCopy.emptyAction,
        open(AppDestination.extrato),
      ),
    };
    return CntEmptyState(
      kind: CntEmptyKind.unavailable,
      size: CntStateSize.page,
      title: title,
      message: message,
      actionLabel: label,
      onAction: action,
    );
  }
}
