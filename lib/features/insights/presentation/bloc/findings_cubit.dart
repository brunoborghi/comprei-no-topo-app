import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'findings_state.dart';

/// Os achados da carteira aberta e os que a conta já viu. É um só para o app: a
/// página, o ponto da navegação e as outras telas leem o mesmo estado.
@lazySingleton
final class FindingsCubit extends Cubit<FindingsState> {
  FindingsCubit() : super(const FindingsLoading());
}
