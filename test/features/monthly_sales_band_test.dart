import 'dart:convert';

import 'tax_response.dart';

import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Conferência envia o arquivo intacto e preserva a decisão da API',
    () async {
      final file = utf8.encode(
        ' {"year":2025,"revision":7,"statements":[],"entries":[],"adjustments":[]}\n',
      );
      final response = {...taxPayload(), 'amountBrl': null};
      final bloc = taxBloc((request) async {
        if (request.method == 'GET') return taxPayload();
        expect(request.data, orderedEquals(file));
        expect(request.contentType, 'application/json');
        expect(request.path, endsWith('/reconcile'));
        return response;
      });
      addTearDown(bloc.close);
      final basis = (await requestTax(
        bloc,
        const TaxReportRequested(),
      )).report!;
      await requestTax(bloc, TaxReconciliationRequested(basis, file));
      expect(bloc.state.report?.fields, equals(response));
    },
  );
  for (final amount in [0.0, 0.01, 19999.999, 20000.0, 20000.001, 20000.01]) {
    test('IR preserva resposta sem inferir isenção em $amount', () async {
      final response = <String, dynamic>{
        ...taxPayload(),
        'sales': amount,
        'status': 'unapproved',
        'amountBrl': null,
      };
      final bloc = taxBloc((_) async => response);
      addTearDown(bloc.close);
      await requestTax(bloc, const TaxReportRequested());
      expect(bloc.state.report?.fields, equals(response));
    });
  }
}
