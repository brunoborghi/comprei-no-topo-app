import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'mirror_state.dart';

/// As leituras do histórico de compras.
@injectable
final class MirrorCubit extends Cubit<MirrorState> {
  MirrorCubit() : super(const MirrorLoading());
}
