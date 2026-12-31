import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/copy/plan_statement_copy.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_insights.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/plan_statement_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/plan_statement_fixture.dart';

void main() {
  group('prévia', () {
    test('resume a última competência e só soma o que é novo', () {
      final preview = decodePlanStatement(planPreviewJson());
      expect(preview.canImport, isTrue);
      expect(preview.canMigrate, isFalse);
      expect(preview.last!.month, '2026-11');
      expect(preview.last!.profile, 'Perfil B');
      expect(preview.units, 200.5);
      expect(preview.balanceBrl, 240.6);
      expect(preview.quoteCount, 2);
      expect(preview.newRows.single.date, '2026-11-30');
      expect(preview.newRowsBrl, 120.6);
      expect(preview.count(PlanRowStatus.recorded), 1);
      expect(preview.count(PlanRowStatus.conflict), 0);
      expect(preview.swap, isNull);
    });
    test('sem mês conciliado, saldo e cotas ficam ausentes, não zero', () {
      final json =
          planPreviewJson(
            writable: false,
            issues: [planIssueJson('unrecognized_layout')],
          )..addAll({
            'months': <Object?>[],
            'rows': <Object?>[],
            'quotes': <Object?>[],
            'units': 0,
            'balanceBrl': 0,
          });
      final preview = decodePlanStatement(json);
      expect(preview.units, isNull);
      expect(preview.balanceBrl, isNull);
      expect(preview.last, isNull);
      expect(preview.canImport, isFalse);
    });
    test('mês bloqueado não vira a última competência', () {
      final json = planPreviewJson(writable: false);
      ((json['months'] as List)[1] as Map<String, dynamic>)
        ..['status'] = 'blocked'
        ..['units'] = 0;
      final preview = decodePlanStatement(json);
      expect(preview.last!.month, '2026-10');
      expect(preview.months.last.units, isNull);
    });
    test('migração traz o antes e o depois e os aportes pendentes', () {
      final swap = decodePlanStatement(planPreviewJson(swap: planSwapJson))
          .swap!;
      expect(swap.removedCount, 3);
      expect(swap.removedBrl, 230.6);
      expect(swap.contributedBrl, 230.6);
      expect(swap.pending.single.quantity, isNull);
      expect(swap.pendingBrl, 50);
    });
    test('qualquer aviso bloqueia, mesmo com writable verdadeiro', () {
      final preview = decodePlanStatement(
        planPreviewJson(issues: [planIssueJson('codigo_novo', '2026-11')]),
      );
      expect(preview.canImport, isFalse);
      expect(preview.issues.single.detail, 'Detalhe da API');
    });
    test('só legacy_rows oferece a migração', () {
      for (final code in [
        'legacy_rows',
        'migration_mismatch',
        'missing_plan',
      ]) {
        final preview = decodePlanStatement(
          planPreviewJson(writable: false, issues: [planIssueJson(code)]),
        );
        expect(preview.canMigrate, code == 'legacy_rows', reason: code);
      }
    });
    test('estado de lançamento desconhecido conta como conflito', () {
      final json = planPreviewJson();
      ((json['rows'] as List)[1] as Map)['status'] = 'outro';
      final preview = decodePlanStatement(json);
      expect(preview.count(PlanRowStatus.conflict), 1);
      expect(preview.newRows, isEmpty);
    });
    test('valor ilegível falha em vez de virar zero', () {
      final json = planPreviewJson()..['balanceBrl'] = 'abc';
      expect(() => decodePlanStatement(json), throwsFormatException);
    });
  });

  test('cada código conhecido tem texto próprio; o novo não tem', () {
    const known = [
      'unrecognized_layout', 'unparsed_lines', 'missing_plan', //
      'missing_month', 'unsupported_movement', 'unknown_profile',
      'total_mismatch', 'quote_mismatch', 'yield_mismatch',
      'balance_mismatch', 'units_mismatch', 'legacy_rows',
      'legacy_unsupported', 'migration_mismatch', 'recorded_conflict',
      'quote_conflict', 'other_assets_changed', 'stale_rows',
    ];
    final titles = {
      for (final code in known) PlanStatementCopy.issue(code)!.title,
    };
    expect(titles, hasLength(known.length));
    expect(PlanStatementCopy.issue('codigo_novo'), isNull);
  });

  test('o arquivo se prova pela assinatura e não aparece em log', () {
    expect(PlanStatementFile.hasPdfName('Historico.PDF'), isTrue);
    expect(PlanStatementFile.hasPdfName('historico.pdf.exe'), isFalse);
    expect(PlanStatementFile.isPdf(planPdf), isTrue);
    expect(PlanStatementFile.isPdf(Uint8List.fromList([1, 2])), isFalse);
    expect(
      PlanStatementFile('nome-pessoal.pdf', planPdf).toString(),
      isNot(contains('nome-pessoal')),
    );
  });

  group('avaliação pela cota do plano', () {
    test('mostra a competência e não aceita cotação de mercado', () {
      final asset = catalogPlanAsset();
      expect(asset.controlledByPlan, isTrue);
      expect(asset.planQuoteMonth, '2026-11');
      expect(asset.planQuoteOutdated, isFalse);
      expect(asset.pricingLabel, startsWith('Cota do plano · 30/11/2026'));
      expect(asset.pricedByQuote, isFalse);
      expect(asset.canSuggestQuote, isFalse);
    });
    test('cota repetida é avisada', () {
      final asset = catalogPlanAsset(outdated: true);
      expect(asset.planQuoteOutdated, isTrue);
      expect(asset.pricingLabel, startsWith('Cota do plano desatualizada'));
    });
    test('cota ausente não é saldo zero', () {
      final asset = catalogPlanAsset(missing: true);
      expect(asset.controlledByPlan, isTrue);
      expect(asset.hasPricingGap, isTrue);
      expect(asset.planQuoteMonth, isNull);
      expect(asset.pricingLabel, contains('Cota do plano ausente'));
    });
    test('cota ausente ou antiga pede o extrato nas pendências', () {
      int count({bool outdated = false, bool missing = false}) =>
          PortfolioIssues(
            PortfolioSnapshot(
              assets: [catalogPlanAsset(outdated: outdated, missing: missing)],
            ),
          ).groups[IssueKind.planQuote]?.length ??
          0;
      expect(count(missing: true), 1);
      expect(count(outdated: true), 1);
      expect(count(), 0);
    });
  });
}
