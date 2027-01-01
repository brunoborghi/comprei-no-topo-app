import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/findings_copy.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/findings_fixture.dart';

final _number = RegExp(r'[+−-]?\d+(?:[.,/]\d+)*%?');
final _advice = RegExp(
  r'\b(compr(e|ar|a)|vend(a|er|e)|reduz(a|ir)|aument(e|ar)|diminu(a|ir)|'
  r'troque|trocar|invist(a|ir)|recomend\w*|suger\w*|deve(ria)?|evite|'
  r'aproveite|vale a pena|melhor|pior|bom|ruim)\b',
  caseSensitive: false,
);

void main() {
  /// Os do catálogo, e os lados que ele não mostra.
  List<Insight> all() => [
    ...everyFinding(),
    for (final finding in everyFinding())
      if (finding.kind == InsightKind.classDrift ||
          finding.kind == InsightKind.thesisChanged)
        Insight(
          id: '${finding.id}-b',
          kind: finding.kind,
          level: InsightLevel.info,
          subject: finding.subject,
          target: finding.target,
          date: finding.date,
          metrics: {
            ...finding.metrics,
            if (finding.metrics[InsightMetric.gapPp] case final gap?)
              InsightMetric.gapPp: -gap,
          },
        ),
  ];

  test('os treze tipos têm texto', () {
    expect({for (final item in all()) item.kind}, InsightKind.values.toSet());
  });

  test('as duas vozes trazem os mesmos números', () {
    List<String> numbers(String text) =>
        [for (final match in _number.allMatches(text)) match[0]!]..sort();
    for (final finding in all()) {
      final dry = FindingsCopy.phrase(finding);
      final playful = FindingsCopy.phrase(finding, playful: true);
      expect(playful, isNot(dry), reason: finding.kind.id);
      expect(numbers(playful), numbers(dry), reason: '$dry\n$playful');
      if (finding.kind != InsightKind.thesisChanged) {
        expect(numbers(dry), isNotEmpty, reason: dry);
      }
    }
  });

  test('nenhum texto cita reais nem recomenda', () {
    for (final finding in all()) {
      for (final text in [
        FindingsCopy.title(finding.kind),
        FindingsCopy.short(finding),
        FindingsCopy.path(finding),
        FindingsCopy.phrase(finding),
        FindingsCopy.phrase(finding, playful: true),
      ]) {
        expect(text, isNot(contains(r'R$')));
        expect(text.toLowerCase(), isNot(contains('reais')));
        expect(text, isNot(matches(_advice)), reason: text);
      }
    }
  });

  test('o texto curto cabe em um caminho', () {
    String short(InsightKind kind) => FindingsCopy.short(
      everyFinding().firstWhere((finding) => finding.kind == kind),
    );
    expect(short(InsightKind.incomeCut), 'TAEE11 paga 35% menos');
    expect(short(InsightKind.incomeRaise), 'ITUB4 paga 22% mais');
    expect(short(InsightKind.incomeDependency), 'PETR4 paga 44% da renda');
    expect(short(InsightKind.exDateSoon), 'CNTF11 tem data-com em 31/12/2026');
    expect(short(InsightKind.twinAssets), 'BBDC4 e ITUB4 andam juntos');
    expect(short(InsightKind.sectorWeight), 'Financeiro é 42% da carteira');
    expect(short(InsightKind.topThree), 'Três posições somam 66% da carteira');
  });
}
