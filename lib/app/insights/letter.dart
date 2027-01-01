import 'package:comprei_no_topo_app/app/journey_narration.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/insight_digest_builder.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/findings_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/letter_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/letter_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// O que a carta usa dos achados da carteira.
final class LetterFindings {
  const LetterFindings({
    required this.read,
    required this.digest,
    this.settled = _always,
  });

  /// Os achados de agora, na ordem de prioridade. Nulo enquanto não se sabe: a
  /// carta espera por eles. Com [listen], observa as mudanças.
  final List<FindingView>? Function(
    BuildContext context, {
    required bool listen,
  })
  read;

  /// Nenhum achado ainda depende de uma leitura: a carta pode ser pedida. Os
  /// cartões de uma carta já escrita não esperam.
  final bool Function(BuildContext context) settled;

  /// O resumo que vai à IA.
  final List<InsightDigestItem> Function(List<Insight> findings) digest;

  static bool _always(BuildContext _) => true;
}

/// Ponto único de ligação com os achados do app, de `AppFindingsScope`.
const letterFindings = LetterFindings(
  read: _findings,
  digest: buildInsightDigest,
  settled: _settled,
);

bool _settled(BuildContext context) =>
    switch (Provider.of<FindingsCubit?>(context, listen: false)?.state) {
      FindingsReady(:final thesesPending) => !thesesPending,
      _ => false,
    };

/// Na ordem de prioridade, e não na da visita à aba Achados: o resumo leva só os
/// primeiros.
List<FindingView>? _findings(BuildContext context, {required bool listen}) =>
    switch (Provider.of<FindingsCubit?>(context, listen: listen)?.state) {
      FindingsReady(:final findings, :final seen, :final fresh) => [
        for (final finding in findings)
          FindingView(
            finding,
            isNew:
                fresh.contains(finding.id) ||
                seen?.contains(finding.id) == false,
          ),
      ],
      _ => null,
    };

/// A fonte da aba Carta.
InsightTabState<LetterView> letterSource(BuildContext context) {
  final findings = LetterHost.findingsOf(context);
  void retry() => _retry(context);
  bool pending() => context.select((PortfolioFeed feed) => feed.state.pending);
  return switch (context.select((LetterCubit cubit) => cubit.state)) {
    LetterLoading() => const InsightTabLoading(),
    LetterPartial() => InsightTabPartial(onRetry: retry, retrying: pending()),
    LetterFailure(:final retrying) => InsightTabFailure(
      onRetry: retry,
      retrying: retrying || pending(),
    ),
    final LetterReady ready => InsightTabReady(
      LetterView(
        current: ready.current,
        archive: ready.archive,
        findings: {for (final finding in findings) finding.insight.id: finding},
        ai: ready.ai,
        nothingNew: ready.nothingNew,
      ),
      onRetry: ready.stale ? retry : null,
      retrying: ready.stale && (ready.retrying || pending()),
    ),
  };
}

/// O dono do que a aba lê, acima da página.
Widget letterHost(Widget child) => LetterHost(child: child);

/// Sem a carteira inteira não há resumo a enviar, e sem as cartas não se sabe se a
/// da semana já existe: nesses casos o toque lê de novo.
void writeLetter(BuildContext context) =>
    switch (context.read<LetterCubit>().state) {
      LetterReady(stale: true) => _retry(context),
      _ => context.read<LetterCubit>().write(),
    };

void _retry(BuildContext context) {
  final view = context.read<PortfolioFeed>().state;
  if (view.unavailable || view.snapshot.revision == null) {
    context.read<PortfolioRefresh>().retry(view);
  }
  context.read<LetterCubit>().reload();
}

/// Cria, alimenta e encerra o [LetterCubit]. As cartas só são lidas, e a da
/// semana só é pedida, com a aba Carta à vista. Sem timer.
class LetterHost extends StatefulWidget {
  const LetterHost({
    super.key,
    required this.child,
    this.create = _create,
    this.findings = letterFindings,
  });

  final Widget child;
  final LetterCubit Function() create;
  final LetterFindings findings;

  static LetterCubit _create() => LetterCubit(
    load: ScreenFactory.loadLetters(),
    write: ScreenFactory.writeLetter(),
    budget: ScreenFactory.loadAiBudget(),
  );

  /// Os achados que ainda existem, para o cartão de cada item.
  static List<FindingView> findingsOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LetterFindings>()?.findings ??
      const [];

  @override
  State<LetterHost> createState() => _LetterHostState();
}

class _LetterHostState extends VisibleScreenState<LetterHost> {
  late final _cubit = widget.create();
  List<FindingView>? _findings;
  bool _aiEnabled = true, _playful = false, _open = false;

  @override
  void didChangeDependencies() {
    final tab = GoRouterState.of(context).uri.queryParameters['tab'];
    _open = InsightTab.parse(tab) == InsightTab.carta;
    _findings = widget.findings.read(context, listen: true);
    _aiEnabled = context.settings.aiEnabled;
    _playful = context.watch<A11yCubit?>()?.state.playfulTone ?? false;
    _show(context.read<PortfolioFeed>().state);
    super.didChangeDependencies();
    _cubit.setVisible(screenVisible && _open);
  }

  @override
  void visibilityChanged() => _cubit.setVisible(screenVisible && _open);

  void _show(PortfolioView view) {
    // Lidos agora: os do último quadro podem ser da conta anterior.
    final findings = widget.findings.read(context, listen: false);
    final digest = widget.findings.digest([
      for (final finding in findings ?? const <FindingView>[]) finding.insight,
    ]);
    _cubit.show((
      ownerId: view.ownerId,
      authenticated: view.isAuthenticated,
      aiEnabled: _aiEnabled,
      basis: _basis(view, findings != null && widget.findings.settled(context)),
      findings: digest,
      playful: _playful,
      journey: () => _journey(digest),
    ));
  }

  static LetterBasis _basis(PortfolioView view, bool findingsKnown) =>
      view.summary != null && view.snapshot.revision != null
      ? findingsKnown
            ? LetterBasis.ready
            : LetterBasis.waiting
      : view.pending
      ? LetterBasis.waiting
      : view.unavailable
      ? LetterBasis.failed
      : LetterBasis.partial;

  /// O que a Travessia já tem em memória. Um marco só leva o código de um ativo
  /// que o pedido já cita.
  JourneyDigest? _journey(List<InsightDigestItem> digest) => mounted
      ? context.read<JourneyNarration?>()?.begin([
          for (final item in digest) ...[item.subject, ?item.otherSubject],
        ], playful: _playful).digest
      : null;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (before, after) =>
            journeyFields(before) != journeyFields(after),
        listener: (_, view) => _show(view),
        child: BlocProvider.value(
          value: _cubit,
          child: _LetterFindings(
            findings: _findings ?? const [],
            child: widget.child,
          ),
        ),
      );
}

class _LetterFindings extends InheritedWidget {
  const _LetterFindings({required this.findings, required super.child});

  final List<FindingView> findings;

  @override
  bool updateShouldNotify(_LetterFindings old) =>
      !identical(findings, old.findings);
}
