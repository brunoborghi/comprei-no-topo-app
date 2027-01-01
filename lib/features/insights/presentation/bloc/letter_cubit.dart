import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'letter_state.dart';

/// As cartas guardadas da conta e o pedido da desta semana.
@injectable
final class LetterCubit extends Cubit<LetterState> {
  LetterCubit() : super(const LetterLoading());
}
