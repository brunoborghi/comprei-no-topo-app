import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_year.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'journey_event.dart';
part 'journey_state.dart';

/// Os marcos e a retrospectiva da carteira já carregada. Não lê a rede nem grava.
/// A página cria, alimenta e encerra.
@injectable
final class JourneyBloc extends Bloc<JourneyEvent, JourneyState> {
  JourneyBloc(this._build) : super(const JourneyLoading()) {
    on<JourneyPortfolioChanged>(_read);
    on<JourneyYearChanged>((event, emit) {
      final current = state;
      if (current is! JourneyReady ||
          !current.journey.years.any((year) => year.year == event.year)) {
        return;
      }
      _year = event.year;
      emit(
        JourneyReady(current.journey, year: event.year, stale: current.stale),
      );
    });
  }

  final BuildJourney _build;
  (String, bool)? _session;
  JourneyInput? _input;
  Journey? _journey;

  /// O ano que a pessoa escolheu. Nulo, vale o inicial.
  int? _year;

  void _read(JourneyPortfolioChanged event, Emitter<JourneyState> emit) {
    final session = (event.ownerId, event.authenticated);
    if (session != _session) {
      _session = session;
      _input = null;
      _journey = null;
      _year = null;
    }
    final input = event.input;
    if (input == null) {
      emit(event.unavailable ? const JourneyFailure() : const JourneyLoading());
      return;
    }
    if (!input.complete) {
      emit(JourneyPartial(retrying: event.pending));
      return;
    }
    // Uma cotação que não muda o saldo não refaz a conta.
    final journey = input == _input && _journey != null
        ? _journey!
        : _build(input);
    _input = input;
    _journey = journey;
    if (journey.years.isEmpty) {
      emit(const JourneyEmpty());
      return;
    }
    final year = journey.years.any((year) => year.year == _year)
        ? _year!
        : journey.initialYear;
    emit(JourneyReady(journey, year: year, stale: event.unavailable));
  }
}
