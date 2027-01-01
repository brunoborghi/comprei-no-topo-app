import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/reading_reasons.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('todo motivo da API tem texto, e o desconhecido não expõe o código', () {
    final texts = <String>{
      for (final code in [
        'not_available',
        'not_applicable',
        'financial_institution',
        'missing_input',
        'six_consecutive_years_required',
        'non_positive_series',
        'restricted',
        'disabled',
        'currency_unverified',
        'no_properties',
        'holdings_unavailable',
        'holdings_partial',
        'holdings_stale',
        'positions_unpriced',
        for (final gap in ProviderGap.values) gap.code,
      ])
        readingReasonLabel(code),
    };
    expect(texts, hasLength(17));
    expect(texts, isNot(contains(readingReasonLabel('codigo_novo'))));
    expect(readingReasonLabel('codigo_novo'), isNot(contains('codigo')));
  });

  test(
    'os termos dos fundamentos são achados pelo rótulo e pelo nome leigo',
    () {
      for (final (term, destination) in [
        (CntTerm.lucroPorAcao, AppDestination.ativos),
        (CntTerm.patrimonioPorAcao, AppDestination.ativos),
        (CntTerm.patrimonioPorCota, AppDestination.ativos),
        (CntTerm.inadimplencia, AppDestination.ativos),
        (CntTerm.pesoNaReceita, AppDestination.ativos),
        (CntTerm.margemEbitda, AppDestination.explorar),
        (CntTerm.crescimentoReceita, AppDestination.explorar),
        (CntTerm.cotistas, AppDestination.explorar),
        (CntTerm.patrimonioFundo, AppDestination.explorar),
        (CntTerm.ultimoRendimento, AppDestination.explorar),
        (CntTerm.liquidezDiaria, AppDestination.explorar),
        (CntTerm.exposicao, AppDestination.risco),
        (CntTerm.cobertura, AppDestination.risco),
      ]) {
        expect(
          destination.searchNames,
          containsAll([term.label, term.technical]),
          reason: term.name,
        );
        // A conta é da API.
        expect(term.calculation, isNull, reason: term.name);
      }
    },
  );
}
