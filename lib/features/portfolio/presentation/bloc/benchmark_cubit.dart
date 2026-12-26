import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/benchmark_history.dart';

/// null during a refresh. Failures leave the local CDI and IPCA available.
@injectable
class BenchmarkCubit extends Cubit<BenchmarkHistory?> {
  BenchmarkCubit(@factoryParam this._load) : super(const {});
  final BenchmarkHistoryCallback _load;

  Future<void> refresh() async {
    if (state == null || isClosed) return;
    emit(null);
    try {
      final result = await _load();
      if (!isClosed) emit(result);
    } on Exception {
      if (!isClosed) emit(const {});
    }
  }
}
