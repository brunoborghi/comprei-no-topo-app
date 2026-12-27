import 'package:comprei_no_topo_app/core/error/result.dart';

import '../entities/tax_report.dart';

abstract interface class TaxReportRepository {
  bool get isCurrent;
  void cancelRead();
  void dispose();
  Future<Result<TaxReport>> read(int? year);
  Future<Result<TaxReport>> reconcile(List<int> bytes);
  Future<Result<TaxReport>> save(TaxReport basis, TaxFields inputs);
  Future<Result<TaxIllustration>> simulate(TaxScenario scenario);
}
