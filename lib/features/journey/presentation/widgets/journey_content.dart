import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/journey_surfaces.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_blocks.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_habits_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_header.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_line_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_note_header.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_retrospective_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_skeleton.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_tops_tab.dart';
import 'package:flutter/rendering.dart' show RenderSliver;
import 'package:material_ui/material_ui.dart';

/// As abas presas ao topo, o alto da página e a aba aberta. Recebe tudo pronto.
class JourneyContent extends StatefulWidget {
  const JourneyContent({
    super.key,
    required this.view,
    required this.year,
    required this.onYearChanged,
    required this.onShare,
    required this.onTabChanged,
    required this.onOpenAsset,
    this.tab,
    this.sources = const JourneySources(),
    this.sharing = false,
    this.notice,
  });

  final JourneyView view;
  final int year;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<JourneyYearView> onShare;
  final bool sharing;

  /// Nula ou sem fonte, vale [JourneySources.initial].
  final JourneyTab? tab;
  final ValueChanged<JourneyTab> onTabChanged;
  final JourneySources sources;

  /// Abre o Raio-X do ativo.
  final ValueChanged<String> onOpenAsset;

  /// Aviso acima do título. Nulo, só o de conexão, sem ação.
  final Widget? notice;

  @override
  State<JourneyContent> createState() => _JourneyContentState();
}

class _JourneyContentState extends State<JourneyContent>
    with SingleTickerProviderStateMixin {
  late final _enter = AnimationController(vsync: this);
  var _started = false;

  /// As abas já abertas. Continuam montadas, para não perder o que a pessoa
  /// escolheu nem repetir a entrada dos grafismos.
  final _opened = <JourneyTab>{};

  final _scroll = ScrollController();
  final _bar = GlobalKey(), _tabs = GlobalKey();

  /// A aba de um endereço sem aba. Escolhida ao abrir: organizar as abas não
  /// troca a que a pessoa está lendo.
  late JourneyTab _first;

  JourneyTab get _tab => widget.sources.resolve(widget.tab, first: _first);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _first = firstJourneyTab(context);
      _opened.add(_tab);
    }
    if (CntMotion.of(context).slow == Duration.zero) {
      _enter.value = 1;
    } else if (!_started) {
      _rise();
    }
    _started = true;
  }

  @override
  void didUpdateWidget(JourneyContent old) {
    super.didUpdateWidget(old);
    final before = old.sources.resolve(old.tab, first: _first);
    if (widget.tab == null && old.tab != null) {
      _first = firstJourneyTab(context);
    }
    if (_tab == before) return;
    _opened.add(_tab);
    _rise();
    WidgetsBinding.instance.addPostFrameCallback((_) => _toStart());
  }

  /// As abas ficam presas: quem troca no meio de uma lê a outra do começo.
  void _toStart() {
    if (!mounted || !_scroll.hasClients) return;
    final body = _tabs.currentContext?.findRenderObject();
    final bar = _bar.currentContext?.size;
    if (body is! RenderSliver || bar == null) return;
    final start = math.max(
      0.0,
      body.constraints.precedingScrollExtent -
          bar.height -
          context.cntDensity.sectionGap,
    );
    if (_scroll.offset > start) _scroll.jumpTo(start);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _enter.dispose();
    super.dispose();
  }

  /// O conteúdo da aba sobe levemente ao entrar.
  void _rise() {
    final duration = CntMotion.of(context).slow;
    if (duration == Duration.zero) return;
    _enter
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final tab = _tab, gap = context.cntDensity.sectionGap;
    final page = CntPageScaffold(
      controller: _scroll,
      tabs: JourneyTabBar(
        key: _bar,
        sources: widget.sources,
        selected: tab,
        onChanged: widget.onTabChanged,
      ),
      // Fora das seções, o aviso não desloca o resto nem refaz a entrada.
      notice: widget.notice ?? const CntOfflineNotice(),
      body: [CntArrangeInert(child: _Top(widget.view, widget.sources))],
      slivers: [
        SliverFadeTransition(
          key: _tabs,
          opacity: _enter.drive(CurveTween(curve: CntMotion.enter)),
          alwaysIncludeSemantics: true,
          sliver: AnimatedBuilder(
            animation: _enter,
            builder: (_, slivers) => SliverPadding(
              padding: EdgeInsets.lerp(
                const EdgeInsets.only(top: CntSpace.x3),
                EdgeInsets.zero,
                CntMotion.enter.transform(_enter.value),
              )!,
              sliver: slivers,
            ),
            child: SliverMainAxisGroup(
              slivers: [
                // A aberta primeiro: as outras ficam depois do fim da tela, e
                // rolar a página não as mede de novo.
                for (final opened in [
                  tab,
                  ..._opened.where((o) => o != tab && widget.sources.has(o)),
                ])
                  SliverVisibility(
                    key: ValueKey(opened),
                    visible: opened == tab,
                    maintainState: true,
                    sliver: _Kept(
                      open: opened == tab,
                      child: _body(opened, gap),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
    return CntJourneyScope(
      ground: true,
      child: CntArrangeHost(surface: journeySurface(tab), child: page),
    );
  }

  Widget _body(JourneyTab tab, double gap) {
    final sources = widget.sources;
    final body = switch (tab) {
      JourneyTab.line => _Sourced(
        tab,
        sources.line!,
        subject: 'a linha do patrimônio',
        builder: (_, view) => JourneyLineTab(view),
      ),
      JourneyTab.tops => _Sourced(
        tab,
        sources.tops!,
        subject: 'os topos',
        builder: (context, view) => JourneyInertSliver(
          sliver: JourneyTopsTab(
            view,
            onOpen: widget.onOpenAsset,
            onReevaluate: sources.onReevaluate?.call(context),
          ),
        ),
      ),
      JourneyTab.income => _Sourced(
        tab,
        sources.income!,
        subject: 'a trilha da renda',
        builder: (context, view) => SliverToBoxAdapter(
          child: JourneyIncomeTab(
            view: view,
            onEditSteps: () => sources.onEditSteps!(context),
            onOpenAsset: widget.onOpenAsset,
          ),
        ),
      ),
      JourneyTab.habits => _Sourced(
        tab,
        sources.habits!,
        subject: 'os hábitos',
        builder: (context, view) => SliverToBoxAdapter(
          child: JourneyHabitsTab(
            view: view,
            onClose: (closing) => sources.onCloseMonth!(context, closing),
            onEndShown: sources.onStreakEndShown == null
                ? null
                : () => sources.onStreakEndShown!(context),
          ),
        ),
      ),
      JourneyTab.retrospective => Builder(
        builder: (context) => JourneyRetrospectiveTab(
          years: (sources.history?.call(context) ?? widget.view).years,
          year: widget.year,
          onYearChanged: widget.onYearChanged,
          onShare: widget.onShare,
          sharing: widget.sharing,
        ),
      ),
    };
    final notice = sources.notices[tab];
    if (notice == null) return body;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Builder(
            builder: (context) => switch (notice(context)) {
              null => const SizedBox.shrink(),
              final notice => Padding(
                padding: EdgeInsets.only(bottom: gap),
                child: CntArrangeInert(child: notice),
              ),
            },
          ),
        ),
        body,
      ],
    );
  }
}

/// Uma aba que já abriu. No modo Organizar, as alças das que estão fora de vista
/// não entram na ordem do teclado. É um sliver.
class _Kept extends StatelessWidget {
  const _Kept({required this.open, required this.child});
  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ExcludeFocus(excluding: !open && context.arranging, child: child);
}

/// As abas da página, na voz de display e na ordem da pessoa. Só as que têm
/// fonte.
class JourneyTabBar extends StatelessWidget {
  const JourneyTabBar({
    super.key,
    required this.sources,
    required this.selected,
    required this.onChanged,
  });

  final JourneySources sources;
  final JourneyTab selected;
  final ValueChanged<JourneyTab> onChanged;

  @override
  Widget build(BuildContext context) => CntUnderlineTabs<JourneyTab>.labels(
    display: true,
    order: (surface: journeyTabOrder, idOf: (tab) => tab.id),
    items: [
      for (final tab in JourneyTab.values)
        if (sources.has(tab)) (id: tab, label: tab.label),
    ],
    selected: selected,
    onChanged: onChanged,
  );
}

/// O nome da página, o resumo, a nota e os próximos passos.
class _Top extends StatelessWidget {
  const _Top(this.view, this.sources);
  final JourneyView view;
  final JourneySources sources;

  @override
  Widget build(BuildContext context) {
    final view = sources.history?.call(context) ?? this.view;
    final note = sources.note?.call(context);
    final steps = sources.steps?.call(context) ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.cntDensity.sectionGap,
      children: [
        JourneyHeader(
          months: view.months,
          pinCount: view.pinCount,
          overcome: switch (sources.tops?.call(context)) {
            JourneyTabReady(:final view) when view.settled =>
              view.overcome.length,
            _ => null,
          },
          streak: switch (sources.habits?.call(context)) {
            JourneyTabReady(:final view) => view.streak,
            _ => null,
          },
        ),
        if (note != null || steps.isNotEmpty)
          JourneyNoteHeader(note: note, steps: steps),
      ],
    );
  }
}

/// Uma aba com fonte própria. Só ela escuta a fonte. É um sliver.
class _Sourced<T> extends StatelessWidget {
  const _Sourced(
    this.tab,
    this.source, {
    required this.subject,
    required this.builder,
  });

  final JourneyTab tab;
  final JourneySource<T> source;

  /// Com artigo, para a falha.
  final String subject;
  final Widget Function(BuildContext context, T view) builder;

  @override
  Widget build(BuildContext context) => switch (source(context)) {
    JourneyTabReady(:final view) => builder(context, view),
    JourneyTabLoading() => SliverToBoxAdapter(
      child: JourneySkeleton(tab: tab, label: 'Carregando ${tab.label}'),
    ),
    JourneyTabEmpty() => SliverToBoxAdapter(
      child: CntEmptyState(
        kind: CntEmptyKind.unavailable,
        title: _empty(CntVoice.of(context)),
      ),
    ),
    JourneyTabUnknown() => const SliverToBoxAdapter(),
    JourneyTabFailure(:final onRetry, :final retrying) => SliverToBoxAdapter(
      child: CntArrangeInert(
        child: CntLoadFailure(
          subject: subject,
          onRetry: onRetry,
          retrying: retrying,
        ),
      ),
    ),
  };

  String _empty(CntVoiceCopy voice) => switch (tab) {
    JourneyTab.line => 'Nenhum saldo mensal no histórico',
    JourneyTab.tops => voice.noTops,
    JourneyTab.income => voice.noIncomeYet,
    JourneyTab.habits => 'Nenhum aporte no histórico',
    JourneyTab.retrospective => voice.quietYear,
  };
}
