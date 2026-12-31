import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, Object?> report(Object? classes) => {
    'revision': 'r1',
    'through': '2026-04-20',
    'managementScope': {
      'scope': 'portfolio_ex_rdb',
      'managementOnly': true,
      'months': <Object?>[],
      'classes': ?classes,
    },
  };

  test('decodifica a rentabilidade gerencial de cada classe', () {
    final decoded = decodeReturnReport(
      report([
        {
          'key': 'Ações BR',
          'linkedPct': 12.5,
          'linkedQuality': 'partial',
          'from': '2025-01',
          'months': 14,
          'blockedMonths': 2,
          'estimates': {'ex_date_income': 3, 'invalid': 'x'},
          'blocker': 'missing_close',
          'blockerMonth': '2025-06',
        },
        {
          'key': 'FIIs',
          'linkedPct': null,
          'linkedQuality': 'unavailable',
          'from': null,
          'months': 0,
          'blockedMonths': 4,
          'estimates': <String, Object?>{},
          'blocker': 'missing_flow',
          'blockerMonth': '2025-02',
        },
        {'linkedPct': 1},
        'x',
      ]),
    )!;
    expect(decoded.classReturns!.map((c) => c.key), ['Ações BR', 'FIIs']);
    final stocks = decoded.classReturn('Ações BR')!;
    expect(stocks.linkedPct, 12.5);
    expect(stocks.linkedQuality, 'partial');
    expect(
      (stocks.from, stocks.months, stocks.blockedMonths),
      ('2025-01', 14, 2),
    );
    expect(stocks.estimates, {'ex_date_income': 3});
    expect((stocks.blocker, stocks.blockerMonth), ('missing_close', '2025-06'));
    expect(decoded.classReturn('FIIs')!.linkedPct, isNull);
    expect(decoded.classReturn('Cripto'), isNull);
  });

  test('relatório anterior ao resumo por classe não declara nada', () {
    final legacy = decodeReturnReport(report(null))!;
    expect(legacy.classReturns, isNull);
    expect(legacy.classReturn('FIIs'), isNull);
    // Published and empty is not the same as absent.
    expect(decodeReturnReport(report(<Object?>[]))!.classReturns, isEmpty);
  });

  test('nota da classe segue a qualidade declarada', () {
    String? note(String? quality, {int blocked = 0, String? blocker}) =>
        classReturnNote(
          quality: quality,
          blockedMonths: blocked,
          blocker: blocker,
        );
    expect(note('verified'), isNull);
    expect(note(null), isNull);
    expect(note('estimated'), 'Rentabilidade estimada');
    expect(note('partial', blocked: 1), 'Rentabilidade com 1 mês sem dado');
    expect(note('partial', blocked: 3), 'Rentabilidade com 3 meses sem dado');
    expect(
      note('unavailable', blocker: 'missing_opening'),
      'Sem rentabilidade: Sem saldo inicial',
    );
    expect(note('unavailable'), isNull);
  });

  test('sinais de contrato e de cota sem texto próprio não quebram', () {
    for (final code in [
      'contract_curve',
      'curve_conflict',
      'curve_excess_redemption',
      'estimated_ipca',
      'monthly_quote',
    ]) {
      expect(returnReasonLabel(code), isNotEmpty, reason: code);
      expect(returnReasonLabel(code), isNot(contains(code)), reason: code);
    }
    expect(
      returnReasonLabel('bank_statement'),
      'Saldo bruto do extrato bancário',
    );
  });

  test('divergência de fonte tem versão seca e descontraída', () {
    expect(
      returnReasonLabel('source_divergence'),
      'Histórico diferente do publicado pela fonte',
    );
    final dry = sourceDivergenceText();
    final playful = sourceDivergenceText(playful: true);
    expect(playful, isNot(dry));
    for (final text in [dry, playful]) {
      expect(text, contains('conferido'));
      // Sem número: vale também com os valores ocultos.
      expect(text, isNot(contains(RegExp(r'\d|R\$'))));
    }
  });

  test('estimativas novas têm texto próprio', () {
    const fallback = 'Outros dados do cálculo';
    for (final code in [
      'ex_date_income',
      'ptax_cost',
      'asset_curve',
      'daily_curve',
      'missing_opening',
      'predecessor',
    ]) {
      expect(returnReasonLabel(code), isNot(fallback), reason: code);
    }
    expect(
      returnReasonLabel('ex_date_income'),
      'Provento estimado pela data-ex',
    );
    expect(
      returnReasonLabel('split_adjusted'),
      'Quantidade ajustada pelo desdobramento',
    );
  });
}
