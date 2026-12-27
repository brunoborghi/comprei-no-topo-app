import 'dart:async';

import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'IR mantém o relatório ao conferir o mesmo ano e troca ao mudar de ano',
    () async {
      var gate = Completer<TaxData>()..complete({'year': 2025, 'v': 1});
      final cubit = TaxReportCubit.withReader((year) => gate.future);
      await cubit.load();
      expect(cubit.state.report?['v'], 1);

      // Same year again: what is on screen stays until the answer arrives.
      gate = Completer<TaxData>();
      final again = cubit.load();
      expect(cubit.state.report?['v'], 1);
      gate.complete({'year': 2025, 'v': 2});
      await again;
      expect(cubit.state.report?['v'], 2);

      // Another year: the previous report must not sit under the new period.
      gate = Completer<TaxData>();
      final other = cubit.load(2024);
      expect(cubit.state.report, isNull);
      gate.complete({'year': 2024});
      await other;
      expect(cubit.state.report?['year'], 2024);
      await cubit.close();
    },
  );
}
