import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/insight_digest_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/findings_fixture.dart';

void main() {
  /// O que cada tipo pode levar. Nenhuma medida é dinheiro nem quantidade.
  const allowed = <InsightKind, Set<String>>{
    InsightKind.assetWeight: {'pct', 'limit'},
    InsightKind.topThree: {'pct', 'limit'},
    InsightKind.sectorWeight: {'pct', 'limit'},
    InsightKind.classDrift: {'gapPp', 'pct', 'targetPct'},
    InsightKind.incomeCut: {'pct'},
    InsightKind.incomeRaise: {'pct'},
    InsightKind.incomeDependency: {'pct', 'limit'},
    InsightKind.twinAssets: {'correlation', 'limit', 'months'},
    InsightKind.belowPeak: {'pct'},
    InsightKind.behindCdi: {'gapPp'},
    InsightKind.exDateSoon: {'days'},
    InsightKind.thesisChanged: {},
    InsightKind.vacancyUp: {'pct', 'gapPp'},
  };

  test('cada tipo leva só as suas medidas, campo a campo', () {
    expect(allowed.keys.toSet(), InsightKind.values.toSet());
    for (final finding in everyFinding()) {
      // Mesmo que o motor passe a guardar outro número, ele não sai.
      final dirty = Insight(
        id: finding.id,
        kind: finding.kind,
        level: finding.level,
        subject: finding.subject,
        otherSubject: finding.otherSubject,
        target: finding.target,
        date: finding.date,
        metrics: {
          for (final key in InsightMetric.all) key: 1,
          ...finding.metrics,
          'balanceBrl': 54321.99,
          'quantity': 777,
        },
      );
      final item = buildInsightDigest([dirty]).single;
      expect(
        item.metrics.keys.toSet(),
        allowed[finding.kind],
        reason: finding.kind.id,
      );
      expect(item.metrics.values, isNot(contains(54321.99)));
      expect(item.metrics.values, isNot(contains(777)));
      expect(
        (item.id, item.kind, item.subject, item.otherSubject),
        (finding.id, finding.kind, finding.subject, finding.otherSubject),
      );
    }
  });

  test('no máximo oito, na ordem de prioridade', () {
    final findings = everyFinding();
    expect(
      [for (final item in buildInsightDigest(findings)) item.id],
      [for (final item in findings.take(8)) item.id],
    );
  });

  test('o número é o do cartão', () {
    Insight weight(double pct) => Insight(
      id: 'asset_weight:B3SA3:2027T1',
      kind: InsightKind.assetWeight,
      level: InsightLevel.attention,
      subject: 'B3SA3',
      target: InsightTarget.asset,
      metrics: {InsightMetric.pct: pct, InsightMetric.limit: 25},
    );
    expect(buildInsightDigest([weight(31.4499)]).single.metrics, {
      InsightMetric.pct: 31.4,
      InsightMetric.limit: 25,
    });
    final twins = everyFinding().firstWhere(
      (item) => item.kind == InsightKind.twinAssets,
    );
    expect(buildInsightDigest([twins]).single.metrics, {
      InsightMetric.correlation: .91,
      InsightMetric.limit: .85,
      InsightMetric.months: 24,
    });
  });

  test('nome escrito pela pessoa não sai', () {
    for (final name in ['CDB do Bruno', 'Reserva', 'CDB-120-CDI', 'LCI 2028']) {
      final finding = Insight(
        id: insightId(InsightKind.assetWeight, subject: name, period: '2027T1'),
        kind: InsightKind.assetWeight,
        level: InsightLevel.attention,
        subject: name,
        target: InsightTarget.asset,
        metrics: const {InsightMetric.pct: 40, InsightMetric.limit: 25},
      );
      expect(buildInsightDigest([finding]), isEmpty, reason: name);
    }
  });
}
