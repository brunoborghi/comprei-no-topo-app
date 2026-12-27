import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _EmptyCvm extends Mock implements CvmFinancialsBloc {}

/// The asset pane opens on the results when there is nothing to analyse.
void registerEmptyCvm() {
  if (getIt.isRegistered<CvmFinancialsBloc>()) return;
  getIt.registerFactory<CvmFinancialsBloc>(() {
    final cvm = _EmptyCvm();
    when(() => cvm.state).thenReturn(const CvmFinancialsState(notFound: true));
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
