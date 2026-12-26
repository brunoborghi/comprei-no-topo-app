import 'package:comprei_no_topo_app/features/explore_fire_tax/data/repositories/dio_tax_report_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/features/dividends/data/repositories/ledger_file_picker.dart';
import 'package:comprei_no_topo_app/features/dividends/data/repositories/dio_ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/query_ledger.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/ledger_bloc.dart';
import 'package:dio/dio.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/benchmark_api.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/core/di/injection.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: false,
  asExtension: true,
)
Future<void> configureDependencies() async {
  await getIt.init();
  getIt.registerFactory<TaxReportBloc>(() {
    final auth = getIt<FirebaseAuth>();
    final owner = auth.currentUser?.uid;
    final session = SessionAccess.forAuth(auth);
    final generation = session.generation;
    return TaxReportBloc(
      QueryTaxReport(
        DioTaxReportRepository(
          getIt<Dio>(),
          ownerId: owner,
          generation: generation,
          active: () =>
              auth.currentUser?.uid == owner &&
              session.allows(owner, generation),
        ),
      ),
      sessionEnded: session.cancel.whenCancel.asStream(),
    );
  });
  getIt.registerFactory<LedgerBloc>(() {
    final auth = getIt<FirebaseAuth>();
    final owner = auth.currentUser?.uid;
    final session = SessionAccess.forAuth(auth);
    final generation = session.generation;
    final privacy = getIt<PrivacyCubit>();
    final repository = DioLedgerRepository(
      getIt<Dio>(),
      ownerId: owner,
      generation: generation,
      active: () =>
          auth.currentUser?.uid == owner && session.allows(owner, generation),
    );
    return LedgerBloc(
      QueryLedger(repository),
      LedgerFilePicker(),
      masked: () => privacy.state,
      privacyChanges: privacy.stream,
    );
  });
  getIt.registerLazySingleton<LoadBenchmarkHistory>(
    () => BenchmarkApi(getIt<Dio>()).load,
  );
}
