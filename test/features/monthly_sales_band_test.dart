import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/models/tax_report_models.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/services/tax_pdf_generator_service_impl.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tax_response.dart';

void main() {
  test(
    'Conferência envia o arquivo intacto e preserva a decisão da API',
    () async {
      final file = [10, 20, 30];
      final response = TaxReportModel.fromJson({
        'year': 2025,
        'amountBrl': null,
      });
      final cubit = TaxReportCubit(
        FakeTaxReportRepository(
          onFetch: (_) async => Success(TaxReportModel.fromJson({'year': 2025})),
          onReconcile: (raw) async {
            expect(raw, same(file));
            return Success(response);
          },
        ),
        const TaxPdfGeneratorServiceImpl(),
        const FakeTaxFileTransferService(),
      );
      await cubit.load(null, file);
      expect(cubit.state.report, same(response));
      await cubit.close();
    },
  );
  for (final amount in [0.0, 0.01, 19999.999, 20000.0, 20000.001, 20000.01]) {
    test('IR preserva resposta sem inferir isenção em $amount', () async {
      final response = TaxReportModel.fromJson({
        'year': 2025,
        'sales': amount,
        'status': 'unapproved',
        'amountBrl': null,
      });
      final cubit = TaxReportCubit(
        FakeTaxReportRepository(onFetch: (_) async => Success(response)),
        const TaxPdfGeneratorServiceImpl(),
        const FakeTaxFileTransferService(),
      );
      await cubit.load();
      expect(cubit.state.report, same(response));
      await cubit.close();
    });
  }
}
