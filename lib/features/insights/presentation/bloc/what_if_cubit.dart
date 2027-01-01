import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'what_if_state.dart';

/// Os mesmos aportes no CDI e no Ibovespa.
@injectable
final class WhatIfCubit extends Cubit<WhatIfState> {
  WhatIfCubit() : super(const WhatIfLoading());
}
