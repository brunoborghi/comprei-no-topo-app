import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/thesis_view.dart'
    show ThesisSave;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'thesis_state.dart';

/// A tese de um ativo e a conferência dela.
@injectable
final class ThesisCubit extends Cubit<ThesisState> {
  ThesisCubit() : super(const ThesisLoading());
}
