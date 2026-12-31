import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _EmptyCvm extends Mock implements CvmFinancialsBloc {
  String _ticker = '';

  @override
  void add(CvmFinancialsEvent event) {
    if (event is CvmTickerChanged) {
      _ticker = CvmFinancialsBloc.normalize(event.ticker);
    }
  }

  /// Answers for the requested ticker. Any other ticker means still loading.
  @override
  CvmFinancialsState get state =>
      CvmFinancialsState(ticker: _ticker, notFound: true);
}

/// The asset pane opens on the results when there is nothing to analyse.
void registerEmptyCvm() {
  if (getIt.isRegistered<CvmFinancialsBloc>()) return;
  getIt.registerFactory<CvmFinancialsBloc>(() {
    final cvm = _EmptyCvm();
    when(() => cvm.stream).thenAnswer((_) => const Stream.empty());
    when(cvm.close).thenAnswer((_) async {});
    return cvm;
  });
  addTearDown(() async {
    if (getIt.isRegistered<CvmFinancialsBloc>()) {
      await getIt.unregister<CvmFinancialsBloc>();
    }
  });
}
