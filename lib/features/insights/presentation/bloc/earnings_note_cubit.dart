import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/asset_ai_status.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'earnings_note_state.dart';

/// O resumo do último balanço de um ativo. Vive com um titular e um ativo, como
/// a tese.
@injectable
final class EarningsNoteCubit extends Cubit<EarningsNoteState> {
  EarningsNoteCubit({
    @ignoreParam this.ownerId = '',
    @ignoreParam this.ticker = '',
    @ignoreParam this._load,
  }) : super(const EarningsNoteIdle());

  final String ownerId, ticker;
  final LoadEarningsNote? _load;

  /// Pede o resumo. Não é cancelado ao sair: a API já contou a chamada, e só
  /// guarda o texto se terminar.
  Future<void> ask() async {
    final load = _load;
    if (load == null) return;
    switch (state) {
      case EarningsNoteReady() || EarningsNoteAbsent():
      case EarningsNotePending(ai: InsightAi(status: InsightAiStatus.loading)):
        return;
      case EarningsNoteIdle() || EarningsNotePending():
    }
    emit(const EarningsNotePending(InsightAi(status: InsightAiStatus.loading)));
    final result = await load(ownerId, ticker);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final data) => EarningsNoteReady(data),
      Err(:final failure) => switch (failure) {
        InsightFailure(
          refusal: InsightRefusal.notAvailable ||
              InsightRefusal.notApplicable ||
              InsightRefusal.unsupported,
        ) =>
          const EarningsNoteAbsent(),
        _ when isCancelled(failure) => const EarningsNoteIdle(),
        _ => EarningsNotePending(assetAiAfter(failure)),
      },
    });
  }
}
