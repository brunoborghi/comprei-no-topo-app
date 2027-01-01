import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_insight_signals.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/findings_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/findings_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_reading.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/pages/compass_page.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/finding_line.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/single_child_widget.dart';

/// A fonte da aba Achados.
const InsightSource<FindingsView> findingsSource = _read;

InsightTabState<FindingsView> _read(BuildContext context) {
  final state = context.select<FindingsCubit, FindingsState>(
    (cubit) => cubit.state,
  );
  final retrying = context.select<PortfolioFeed, bool>(
    (feed) => feed.state.readInProgress,
  );
  void retry() => context.read<PortfolioRefresh>().retry(
    context.read<PortfolioFeed>().state,
  );
  return switch (state) {
    FindingsLoading() => const InsightTabLoading(),
    FindingsPartial() => InsightTabPartial(onRetry: retry, retrying: retrying),
    FindingsFailure() => InsightTabFailure(onRetry: retry, retrying: retrying),
    FindingsReady(:final view, :final stale) => InsightTabReady(
      view,
      onRetry: stale ? retry : null,
      retrying: retrying,
    ),
  };
}

/// O dono do que a aba lê, acima da página.
Widget findingsHost(Widget child) => _FindingsHost(child: child);

void findingsShown(BuildContext context) =>
    context.read<FindingsCubit>().markShown();

void retryFunds(BuildContext context) =>
    context.read<FindingsCubit>().retryFunds();

/// O ponto do item Bússola na navegação. Falso fora do app completo.
bool hasNewFindings(BuildContext context) => context
    .select<FindingsCubit?, bool>((cubit) => cubit?.state.hasNew ?? false);

/// Diz ao Cubit quando a aba está à vista: a vacância só é lida com ela aberta.
class _FindingsHost extends StatefulWidget {
  const _FindingsHost({required this.child});

  /// A página, ou o que outra aba pôs em volta dela.
  final Widget child;

  @override
  State<_FindingsHost> createState() => _FindingsHostState();
}

class _FindingsHostState extends VisibleScreenState<_FindingsHost> {
  late final _cubit = context.read<FindingsCubit>();

  void _sync() => _cubit.setOpen(
    screenVisible &&
        switch (widget.child) {
          CompassPage(:final tab) => tab == InsightTab.achados,
          _ => false,
        },
  );

  @override
  void visibilityChanged() => _sync();

  @override
  void didUpdateWidget(_FindingsHost old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _cubit.setOpen(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Os achados do app inteiro: alimenta o Cubit com a carteira aberta e leva o
/// que cada tela cita até ela. Fica acima do navegador, para alcançar o Raio-X.
class AppFindingsScope extends SingleChildStatefulWidget {
  const AppFindingsScope({
    super.key,
    super.child,
    required this.cubit,
    this.now = DateTime.now,
  });

  final FindingsCubit cubit;
  final DateTime Function() now;

  @override
  State<AppFindingsScope> createState() => _AppFindingsScopeState();
}

class _AppFindingsScopeState extends SingleChildState<AppFindingsScope> {
  bool _enabled = false;
  List<Insight>? _findings;
  List<CntInsightSignal> _signals = const [];

  @override
  void initState() {
    super.initState();
    widget.cubit.attach((
      seen: ScreenFactory.loadSeenFindings(),
      markSeen: ScreenFactory.markFindingsSeen(),
      theses: ScreenFactory.loadTheses(),
      fund: ScreenFactory.loadFiiInsight(),
      now: widget.now,
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Com a Bússola desligada pelo administrador, nada é lido nem citado.
    final enabled = AppDestination.bussola.enabledIn(context.settings);
    if (enabled && !_enabled) {
      widget.cubit.show(context.read<PortfolioFeed>().state);
    }
    _enabled = enabled;
  }

  List<CntInsightSignal> _signalsOf(FindingsState state) {
    final findings = _enabled && state is FindingsReady
        ? state.findings
        : const <Insight>[];
    if (!identical(findings, _findings)) {
      _findings = findings;
      _signals = List.unmodifiable(findings.map(_signalOf));
    }
    return _signals;
  }

  @override
  Widget buildWithChild(BuildContext context, Widget? child) =>
      BlocProvider<FindingsCubit>.value(
        value: widget.cubit,
        child: BlocListener<PortfolioFeed, PortfolioView>(
          listenWhen: (before, after) =>
              _enabled && insightFields(before) != insightFields(after),
          listener: (_, view) => widget.cubit.show(view),
          child: BlocBuilder<FindingsCubit, FindingsState>(
            bloc: widget.cubit,
            builder: (_, state) => CntInsightSignals(
              findings: _signalsOf(state),
              onSectors: widget.cubit.showSectors,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      );
}

CntInsightSignal _signalOf(Insight insight) => CntInsightSignal(
  id: insight.id,
  path: FindingsCopy.short(insight),
  text: FindingsCopy.phrase(insight),
  playfulText: FindingsCopy.phrase(insight, playful: true),
  attention: insight.level == InsightLevel.attention,
  area: switch (insight.kind) {
    InsightKind.incomeCut ||
    InsightKind.incomeRaise ||
    InsightKind.incomeDependency ||
    InsightKind.exDateSoon => CntInsightArea.income,
    InsightKind.topThree ||
    InsightKind.sectorWeight ||
    InsightKind.twinAssets => CntInsightArea.risk,
    _ => null,
  },
  tickers: switch (insight.kind) {
    InsightKind.topThree ||
    InsightKind.sectorWeight ||
    InsightKind.classDrift ||
    InsightKind.belowPeak ||
    InsightKind.behindCdi => const {},
    _ => {
      for (final code in [insight.subject, ?insight.otherSubject])
        code.trim().toUpperCase(),
    },
  },
);

/// O achado de maior prioridade, na Visão geral. Traz o próprio respiro abaixo
/// dele e, sem achado, não ocupa altura.
class OverviewFindingSlot extends StatelessWidget {
  const OverviewFindingSlot({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final finding = context.select<FindingsCubit?, Insight?>(
      (cubit) => switch (cubit?.state) {
        FindingsReady(:final findings) => findings.firstOrNull,
        _ => null,
      },
    );
    if (finding == null ||
        !AppDestination.bussola.enabledIn(context.settings)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.only(bottom: context.cntDensity.sectionGap),
      child: FindingLine(finding, onOpen: onOpen),
    );
  }
}
