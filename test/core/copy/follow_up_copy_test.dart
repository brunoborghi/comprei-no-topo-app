import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/reading_reasons.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('os motivos de opções e controle têm texto próprio', () {
    expect({
      for (final code in ['no_options', 'insiders_partial', 'codigo_novo'])
        readingReasonLabel(code),
    }, hasLength(3));
  });

  test('os termos de opções e controle são achados em Meus ativos', () {
    for (final term in const [
      CntTerm.freeFloat,
      CntTerm.volatilidadeImplicita,
      CntTerm.ivRank,
      CntTerm.strike,
      CntTerm.delta,
      CntTerm.contratosEmAberto,
    ]) {
      expect(
        AppDestination.ativos.searchNames,
        containsAll([term.label, term.technical]),
        reason: term.name,
      );
      // A conta é da API.
      expect(term.calculation, isNull, reason: term.name);
    }
  });
}
