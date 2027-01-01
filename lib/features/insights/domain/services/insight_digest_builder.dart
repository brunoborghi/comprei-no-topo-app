import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/market_code.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart'
    show WriteLetter;

/// O resumo dos achados que pode ir à IA: no máximo os [WriteLetter.maxFindings]
/// primeiros, na ordem em que vieram, só com tipo, código, classe ou setor,
/// percentuais, contagens e dias. Um tipo novo de achado obriga a escolher as
/// medidas.
List<InsightDigestItem> buildInsightDigest(Iterable<Insight> findings) => [
  for (final finding in findings)
    if (_safe(finding))
      InsightDigestItem(
        id: finding.id,
        kind: finding.kind,
        subject: finding.subject,
        otherSubject: finding.otherSubject,
        metrics: {
          for (final key in _metrics(finding.kind))
            if (finding.metrics[key] case final value?) key: _shown(key, value),
        },
      ),
].take(WriteLetter.maxFindings).toList(growable: false);

Set<String> _metrics(InsightKind kind) => switch (kind) {
  InsightKind.assetWeight ||
  InsightKind.topThree ||
  InsightKind.sectorWeight ||
  InsightKind.incomeDependency => const {
    InsightMetric.pct,
    InsightMetric.limit,
  },
  InsightKind.classDrift => const {
    InsightMetric.gapPp,
    InsightMetric.pct,
    InsightMetric.targetPct,
  },
  InsightKind.incomeCut ||
  InsightKind.incomeRaise ||
  InsightKind.belowPeak => const {InsightMetric.pct},
  InsightKind.twinAssets => const {
    InsightMetric.correlation,
    InsightMetric.limit,
    InsightMetric.months,
  },
  InsightKind.behindCdi => const {InsightMetric.gapPp},
  InsightKind.exDateSoon => const {InsightMetric.days},
  InsightKind.vacancyUp => const {InsightMetric.pct, InsightMetric.gapPp},
  InsightKind.thesisChanged => const {},
};

/// Com as casas do cartão: a carta cita o número que a pessoa vê.
num _shown(String key, num value) {
  final places = switch (key) {
    InsightMetric.correlation => 100,
    InsightMetric.limit when value < 1 => 100,
    _ => 10,
  };
  return (value * places).round() / places;
}

/// O nome de um título ou produto próprio é texto da pessoa: o achado fica fora.
bool _safe(Insight finding) => switch (finding.kind) {
  InsightKind.topThree ||
  InsightKind.sectorWeight ||
  InsightKind.classDrift ||
  InsightKind.belowPeak ||
  InsightKind.behindCdi => true,
  _ => [finding.subject, ?finding.otherSubject].every(isMarketCode),
};
