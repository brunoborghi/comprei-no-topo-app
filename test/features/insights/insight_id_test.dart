import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/question_facts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/widgetbook/insights_fixture.dart';
import 'package:flutter_test/flutter_test.dart';

/// A regra de `FindingKinds.IsId` e `InsightDigest.IsSubject`, na API: o que não
/// passa é descartado sem erro.
void expectAccepted(String id) {
  final parts = id.split(':');
  expect(parts, hasLength(3), reason: id);
  expect(InsightKind.values.map((kind) => kind.id), contains(parts[0]));
  expect(
    RegExp(
      r'^([A-Z0-9^.=-]+|[\p{L} /-]{1,40})$',
      unicode: true,
    ).hasMatch(parts[1]),
    isTrue,
    reason: id,
  );
  expect(parts[1].trim(), isNotEmpty, reason: id);
  expect(parts[2], matches(r'^\d{4}(T[1-4]|-\d{2}(-\d{2})?)$'), reason: id);
  expect(id.length, lessThanOrEqualTo(80));
}

void main() {
  String id(InsightKind kind, String subject, {String? other}) =>
      insightId(kind, subject: subject, otherSubject: other, period: '2027T1');

  test('todo achado do catálogo tem identificador que a API aceita', () {
    for (final finding in [
      ...catalogFindings.findings,
      ...catalogAllFindings.findings,
      ...catalogFundsSkipped.findings,
    ]) {
      expectAccepted(finding.insight.id);
    }
  });

  test('o achado da carteira inteira tem assunto fixo', () {
    expect(id(InsightKind.belowPeak, ''), 'below_peak:carteira:2027T1');
    expect(id(InsightKind.topThree, '  '), 'top_three:carteira:2027T1');
    expect(id(InsightKind.sectorWeight, ':'), 'sector_weight:carteira:2027T1');
  });

  test('código, classe, setor e par', () {
    expect(id(InsightKind.assetWeight, 'PETR4'), 'asset_weight:PETR4:2027T1');
    expect(
      id(InsightKind.twinAssets, 'ITUB4', other: 'BBDC4'),
      'twin_assets:ITUB4-BBDC4:2027T1',
    );
    expect(
      id(InsightKind.sectorWeight, 'Petróleo, Gás & Biocombustíveis: todos'),
      'sector_weight:Petróleo Gás Biocombustíveis todos:2027T1',
    );
    for (final assetClass in AssetClass.values) {
      expect(insightSubject(assetClass.label), assetClass.label);
      expectAccepted(id(InsightKind.classDrift, assetClass.label));
    }
    expectAccepted(id(InsightKind.sectorWeight, 'Serviços ' * 12));
    expectAccepted(id(InsightKind.assetWeight, 'BTC-USD'));
    expect(
      () => insightId(InsightKind.topThree, subject: '', period: '2027'),
      throwsA(isA<AssertionError>()),
    );
  });

  test('o resumo só leva medida da lista fechada', () {
    final item = InsightDigestItem(
      id: id(InsightKind.assetWeight, 'PETR4'),
      kind: InsightKind.assetWeight,
      subject: 'PETR4',
      metrics: {
        InsightMetric.pct: 31,
        InsightMetric.limit: double.nan,
        'balanceBrl': 31000,
        'quantity': 900,
      },
    );
    expect(item.metrics, {'pct': 31});
  });

  group('fatos da explicação', () {
    test('o nome de um produto próprio não sai, e a lista acaba nele', () {
      Map<String, Object> facts(List<String> names) =>
          questionFactsPayload(QuestionId.concentration, [
            for (final (i, name) in names.indexed)
              QuestionFact('asset${i + 1}Pct', 30.0 - i, subject: name),
            const QuestionFact('topThreePct', 87),
          ]);
      expect(facts(['PETR4', 'RDB Banco X', 'HGLG11']), {
        'topAssets': ['PETR4'],
        'asset1Pct': 30,
        'topThreePct': 87,
      });
      // Sem o maior, o segundo passaria por maior.
      expect(facts(['Previdência da Ana', 'PETR4']), {'topThreePct': 87});
    });

    test('o nome sai da posição, e o que não é da pergunta fica', () {
      expect(
        questionFactsPayload(QuestionId.incomeSources, const [
          QuestionFact('class1Pct', 68, subject: 'Ações BR'),
          QuestionFact('asset1Pct', 44, subject: 'PETR4'),
          QuestionFact('asset3Pct', 12, subject: 'HGLG11'),
          QuestionFact('asset2Pct', 15),
          QuestionFact('topThreePct', 71),
          QuestionFact('receivedBrl', 842),
          QuestionFact('sectorPct', 40),
          QuestionFact('class2Pct', double.infinity, subject: 'FIIs'),
        ]),
        {
          'class1': 'Ações BR',
          'class1Pct': 68,
          'topAssets': ['PETR4', null, 'HGLG11'],
          'asset1Pct': 44,
          'asset3Pct': 12,
          'topThreePct': 71,
        },
      );
      expect(
        questionFactsPayload(QuestionId.marketDrop, const [
          QuestionFact('shockPct', -20),
          QuestionFact('portfolioPct', -16.4),
          QuestionFact('equityPct', 82),
          QuestionFact('balanceAfterBrl', 900),
        ]),
        {'shockPct': -20, 'portfolioPct': -16.4, 'equityPct': 82},
      );
      expect(
        questionFactsPayload(QuestionId.monthMovers, const [
          QuestionFact('riser1Pct', 8.4, subject: 'ITUB4'),
          QuestionFact('faller1Pct', -6.1, subject: 'VALE3'),
          QuestionFact('riser4Pct', 1, subject: 'PETR4'),
        ]),
        {
          'risers': ['ITUB4'],
          'riser1Pct': 8.4,
          'fallers': ['VALE3'],
          'faller1Pct': -6.1,
        },
      );
    });

    test('no máximo 24 entradas', () {
      final body = questionFactsPayload(QuestionId.goalGap, [
        for (var i = 1; i <= 10; i++)
          for (final name in ['Pct', 'TargetPct', 'GapPp'])
            QuestionFact('class$i$name', 1, subject: 'Classe'),
      ]);
      expect(body, hasLength(24));
      expect(body, contains('class6GapPp'));
      expect(body, isNot(contains('class7')));
    });
  });
}
