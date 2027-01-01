import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'earnings_note_state.dart';

/// O resumo do último balanço de um ativo.
@injectable
final class EarningsNoteCubit extends Cubit<EarningsNoteState> {
  EarningsNoteCubit() : super(const EarningsNoteIdle());
}
