import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Conferência envia o arquivo intacto e preserva a decisão da API',
    () async {
      final file = [10, 20, 30];
      final response = <String, dynamic>{'year': 2025, 'amountBrl': null};
      final cubit = TaxReportCubit.withReader((_) async => {}, (raw) async {
        expect(raw, same(file));
        return response;
      });
      await cubit.load(null, file);
      expect(cubit.state.report, same(response));
      await cubit.close();
    },
  );
  for (final amount in [0.0, 0.01, 19999.999, 20000.0, 20000.001, 20000.01]) {
    test('IR preserva resposta sem inferir isenção em $amount', () async {
      final response = <String, dynamic>{
        'year': 2025,
        'sales': amount,
        'status': 'unapproved',
        'amountBrl': null,
      };
      final cubit = TaxReportCubit.withReader((_) async => response);
      await cubit.load();
      expect(cubit.state.report, same(response));
      await cubit.close();
    });
  }
}
