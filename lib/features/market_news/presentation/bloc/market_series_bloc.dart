import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Selic do snapshot macro já carregado. Ausente quando o BLoC não está no
/// ancestral ou a fonte ainda não trouxe a taxa.
double? macroSelicPctOf(BuildContext context) {
  final MarketSeriesState state;
  try {
    state = context.watch<MarketSeriesBloc>().state;
  } catch (_) {
    return null;
  }
  final selic = state.macro?.currentRates.selicPct;
  if (selic == null || selic <= 0) return null;
  return selic;
}

enum MarketSection { macro, treasury, flow }

final class MarketSeriesRequested {
  const MarketSeriesRequested.all() : section = null, range = null;
  const MarketSeriesRequested(this.section) : range = null;
  const MarketSeriesRequested.flow(this.range) : section = MarketSection.flow;
  final MarketSection? section;
  final String? range;
}

final class MarketSeriesState extends Equatable {
  const MarketSeriesState({
    this.macro,
    this.treasury,
    this.investorFlow,
    this.flowRange = '30d',
    this.pending = const {},
    this.failures = const {},
  });
  final MacroSnapshotEntity? macro;
  final TreasurySnapshotEntity? treasury;
  final InvestorFlowEntity? investorFlow;
  final String flowRange;
  final Set<MarketSection> pending;
  final Map<MarketSection, Failure> failures;
  bool get loading => pending.isNotEmpty;
  bool waitingFor(MarketSection section) => pending.contains(section);
  bool get macroFailed => failures.containsKey(MarketSection.macro);
  bool get treasuryFailed => failures.containsKey(MarketSection.treasury);
  bool get flowFailed => failures.containsKey(MarketSection.flow);

  MarketSeriesState _update(
    MarketSection section, {
    bool loading = false,
    String? range,
    Failure? failure,
    MacroSnapshotEntity? macro,
    TreasurySnapshotEntity? treasury,
    InvestorFlowEntity? flow,
  }) {
    final waiting = {...pending};
    if (loading) {
      waiting.add(section);
    } else {
      waiting.remove(section);
    }
    final errors = {...failures}..remove(section);
    if (failure != null) errors[section] = failure;
    return MarketSeriesState(
      pending: Set.unmodifiable(waiting),
      failures: Map.unmodifiable(errors),
      macro: macro ?? this.macro,
      treasury: treasury ?? this.treasury,
      flowRange: range ?? flowRange,
      investorFlow:
          flow ?? (range == null || range == flowRange ? investorFlow : null),
    );
  }

  @override
  List<Object?> get props => [
    macro,
    treasury,
    investorFlow,
    flowRange,
    pending,
    failures,
  ];
}

@injectable
class MarketSeriesBloc extends Bloc<MarketSeriesRequested, MarketSeriesState> {
  MarketSeriesBloc(this._repository) : super(const MarketSeriesState()) {
    on<MarketSeriesRequested>(_request);
  }
  final MarketIntelligenceRepository _repository;
  final _reads = {
    for (final section in MarketSection.values) section: LatestMarketRead(),
  };

  Future<void> _request(
    MarketSeriesRequested event,
    Emitter<MarketSeriesState> emit,
  ) async {
    if (isClosed) return;
    final range = event.range ?? state.flowRange;
    final sections = event.section == null
        ? MarketSection.values
        : [event.section!];
    await Future.wait(
      sections.map((section) async {
        if (state.waitingFor(section) &&
            (section != MarketSection.flow || state.flowRange == range)) {
          return;
        }
        if (event.range != null &&
            range == state.investorFlow?.range &&
            !state.flowFailed) {
          return;
        }
        final read = _reads[section]!.start();
        emit(
          state._update(
            section,
            loading: true,
            range: section == MarketSection.flow ? range : null,
          ),
        );
        bool active() => !isClosed && !emit.isDone && !read.cancelled;
        switch (section) {
          case MarketSection.macro:
            final result = await _repository.getMacroSnapshot(read: read);
            if (active()) {
              emit(
                state._update(
                  section,
                  macro: result.dataOrNull,
                  failure: result.failureOrNull,
                ),
              );
            }
          case MarketSection.treasury:
            final result = await _repository.getTreasurySnapshot(read: read);
            if (active()) {
              emit(
                state._update(
                  section,
                  treasury: result.dataOrNull,
                  failure: result.failureOrNull,
                ),
              );
            }
          case MarketSection.flow:
            final result = await _repository.getInvestorFlow(range, read: read);
            if (!active()) return;
            final data = result.dataOrNull;
            if (data != null && data.range != range) {
              emit(
                state._update(
                  section,
                  failure: const ServerFailure(
                    code: 'market_flow_range',
                    message: 'Período incompatível com a consulta.',
                  ),
                ),
              );
              return;
            }
            emit(
              state._update(section, flow: data, failure: result.failureOrNull),
            );
        }
      }),
    );
  }

  @override
  Future<void> close() {
    for (final slot in _reads.values) {
      slot.cancel();
    }
    return super.close();
  }
}
