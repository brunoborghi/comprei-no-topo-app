import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Selic do snapshot macro já carregado. Ausente quando o cubit não está no
/// ancestral ou a fonte ainda não trouxe a taxa.
double? macroSelicPctOf(BuildContext context) {
  final MarketIntelligenceState state;
  try {
    state = context.watch<MarketIntelligenceCubit>().state;
  } catch (_) {
    return null;
  }
  final selic = state.macro?.currentRates.selicPct;
  if (selic == null || selic <= 0) return null;
  return selic;
}

final class MarketIntelligenceState extends Equatable {
  const MarketIntelligenceState({
    this.loading = false,
    this.pending,
    this.macroFailed = false,
    this.treasuryFailed = false,
    this.flowFailed = false,
    this.macro,
    this.treasury,
    this.investorFlow,
    this.flowRange = '30d',
    this.error,
  });

  final bool loading;
  final Set<MarketSection>? pending;
  bool waitingFor(MarketSection section) =>
      pending?.contains(section) ?? loading;
  final bool macroFailed, treasuryFailed, flowFailed;
  final MacroSnapshotEntity? macro;
  final TreasurySnapshotEntity? treasury;
  final InvestorFlowEntity? investorFlow;
  final String flowRange;
  final String? error;

  MarketIntelligenceState copyWith({
    bool? loading,
    Set<MarketSection>? pending,
    bool? macroFailed,
    bool? treasuryFailed,
    bool? flowFailed,
    MacroSnapshotEntity? macro,
    TreasurySnapshotEntity? treasury,
    InvestorFlowEntity? investorFlow,
    String? flowRange,
    String? error,
    bool clearError = false,
  }) {
    return MarketIntelligenceState(
      loading: pending?.isNotEmpty ?? loading ?? this.loading,
      pending: pending ?? this.pending,
      macroFailed: macroFailed ?? this.macroFailed,
      treasuryFailed: treasuryFailed ?? this.treasuryFailed,
      flowFailed: flowFailed ?? this.flowFailed,
      macro: macro ?? this.macro,
      treasury: treasury ?? this.treasury,
      investorFlow: investorFlow ?? this.investorFlow,
      flowRange: flowRange ?? this.flowRange,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
    loading,
    pending,
    macroFailed,
    treasuryFailed,
    flowFailed,
    macro,
    treasury,
    investorFlow,
    flowRange,
    error,
  ];
}

@injectable
class MarketIntelligenceCubit extends Cubit<MarketIntelligenceState> {
  MarketIntelligenceCubit(this._repository)
    : super(const MarketIntelligenceState());

  final MarketIntelligenceRepository _repository;

  Set<MarketSection> _finish(MarketSection section) =>
      {...?state.pending}..remove(section);
  int _request = 0, _flowRequest = 0;
  Future<void> loadAll() async {
    final version = ++_request;
    final flowVersion = ++_flowRequest;
    final range = state.flowRange;
    emit(
      state.copyWith(
        pending: MarketSection.values.toSet(),
        clearError: true,
        macroFailed: false,
        treasuryFailed: false,
        flowFailed: false,
      ),
    );
    bool active() => !isClosed && version == _request;
    await Future.wait([
      _safe(() => _repository.getMacroSnapshot()).then((value) {
        if (active()) {
          emit(
            state.copyWith(
              pending: _finish(MarketSection.macro),
              macro: value,
              macroFailed: value == null,
            ),
          );
        }
      }),
      _safe(() => _repository.getTreasurySnapshot()).then((value) {
        if (active()) {
          emit(
            state.copyWith(
              pending: _finish(MarketSection.treasury),
              treasury: value,
              treasuryFailed: value == null,
            ),
          );
        }
      }),
      _safe(() => _repository.getInvestorFlow(range)).then((value) {
        if (active() && flowVersion == _flowRequest) {
          emit(
            state.copyWith(
              pending: _finish(MarketSection.flow),
              investorFlow: value,
              flowFailed: value == null || value.range != range,
            ),
          );
        }
      }),
    ]);
  }

  Future<void> changeFlowRange(String range) async {
    if (range == state.flowRange &&
        state.investorFlow?.range == range &&
        !state.flowFailed) {
      return;
    }
    final version = ++_flowRequest;
    emit(
      state.copyWith(
        flowRange: range,
        flowFailed: false,
        pending: {...?state.pending, MarketSection.flow},
        clearError: true,
      ),
    );
    try {
      final flow = await _repository.getInvestorFlow(range);
      if (isClosed || version != _flowRequest) return;
      emit(
        state.copyWith(
          pending: _finish(MarketSection.flow),
          investorFlow: flow,
          flowFailed: flow.range != range,
        ),
      );
    } catch (_) {
      if (isClosed || version != _flowRequest) return;
      emit(
        state.copyWith(
          pending: _finish(MarketSection.flow),
          flowFailed: true,
          error: 'Falha ao carregar fluxo de investidores.',
        ),
      );
    }
  }

  Future<T?> _safe<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } catch (_) {
      return null;
    }
  }
}

enum MarketSection { macro, treasury, flow }
