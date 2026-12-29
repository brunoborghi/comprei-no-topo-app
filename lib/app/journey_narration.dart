import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_trail_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_year.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_digest_builder.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_habits_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// O que a página Travessia já apurou. Nulo é "ainda não se sabe".
typedef JourneyPageFacts = ({
  Journey? journey,
  int? crossing,
  int? overcome,
  int? streakMonths,
  IncomeTrailReading? trail,
  List<IncomeStep> ownSteps,
  List<MonthClosing> closings,
});

/// Leva o resumo da Travessia ao pedido do boletim e guarda a nota do último
/// boletim desta sessão, só em memória. Não lê a rede, o banco nem velas.
final class JourneyNarration extends Cubit<JourneyNote?> {
  JourneyNarration(this._feed, {this.now = DateTime.now})
    : _owner = _session(_feed?.state),
      super(null) {
    _changes = _feed?.stream.listen(_checkSession);
  }

  final PortfolioFeed? _feed;
  final DateTime Function() now;
  static const _build = BuildJourney();
  late final StreamSubscription<void>? _changes;

  (String, bool)? _owner;

  /// Muda com a sessão: descarta a resposta pedida na anterior.
  int _ticket = 0;
  JourneyPageFacts Function()? _page;

  static (String, bool)? _session(PortfolioView? view) =>
      view == null ? null : (view.ownerId, view.isAuthenticated);

  /// Confere cada estado, e não só o atual: sair e entrar de novo na mesma conta
  /// também é outra sessão.
  void _checkSession(PortfolioView? view) {
    final owner = _session(view);
    if (owner == _owner) return;
    _owner = owner;
    _ticket++;
    _page = null;
    if (!isClosed) emit(null);
  }

  /// A página aberta diz o que já sabe quando o boletim é pedido.
  void attach(JourneyPageFacts Function() page) => _page = page;

  /// Outra página pode já ter tomado o lugar desta.
  void detach(JourneyPageFacts Function() page) {
    if (_page == page) _page = null;
  }

  JourneyNarrationRequest begin(
    Iterable<String> sentTickers, {
    required bool playful,
  }) {
    _checkSession(_feed?.state);
    final ticket = _ticket;
    return (
      digest: _digest(sentTickers, playful),
      deliver: (note, generatedAt) {
        if (isClosed || ticket != _ticket) return;
        emit(
          note == null
              ? null
              : (text: note, generatedAt: generatedAt.toLocal()),
        );
      },
    );
  }

  JourneyDigest? _digest(Iterable<String> sentTickers, bool playful) {
    final view = _feed?.state;
    if (view == null || !view.isAuthenticated) return null;
    final page = _page?.call();
    final input = journeyReading(
      view,
      now: now(),
      ownSteps: page?.ownSteps ?? const [],
      closings: page?.closings ?? const [],
    ).input;
    // Com a história cortada, o primeiro marco e os recordes seriam falsos.
    if (input == null || !input.complete) return null;
    return buildJourneyDigest(
      page?.journey ?? _build(input),
      today: input.now,
      sentTickers: sentTickers,
      playful: playful,
      crossing: page?.crossing,
      overcome: page?.overcome,
      streakMonths: page?.streakMonths,
      trail: page?.trail,
    );
  }

  @override
  Future<void> close() {
    unawaited(_changes?.cancel());
    return super.close();
  }
}

/// Oferece à narração o que os Cubits da página já apuraram.
class JourneyNarrationLink extends StatefulWidget {
  const JourneyNarrationLink({super.key, required this.child});

  final Widget child;

  @override
  State<JourneyNarrationLink> createState() => _JourneyNarrationLinkState();
}

class _JourneyNarrationLinkState extends State<JourneyNarrationLink> {
  late final _narration = context.read<JourneyNarration?>();

  @override
  void initState() {
    super.initState();
    _narration?.attach(_facts);
  }

  @override
  void dispose() {
    _narration?.detach(_facts);
    super.dispose();
  }

  JourneyPageFacts _facts() {
    final tops = context.read<JourneyTopsCubit>();
    final income = context.read<JourneyIncomeCubit>().state;
    final habits = context.read<JourneyHabitsCubit>().state;
    // Fora da tela, os topos podem ser de uma revisão anterior da carteira.
    final content = switch (tops.state) {
      JourneyTopsLoaded(:final content) when tops.current => content,
      _ => null,
    };
    // Com um preço faltando, a contagem seria menor que a real.
    final counted = switch (tops.state) {
      JourneyTopsEvaluated(failed: 0) => content?.tops,
      _ => null,
    };
    return (
      journey: content?.journey,
      crossing: counted?.crossing.length,
      overcome: counted?.overcome.length,
      streakMonths: habits is JourneyHabitsReady
          ? habits.habits.contributions.length
          : null,
      trail: income is JourneyIncomeReady && income.nextStepKnown
          ? income.income.trail
          : null,
      ownSteps: income.ownSteps,
      closings: habits.closings,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
