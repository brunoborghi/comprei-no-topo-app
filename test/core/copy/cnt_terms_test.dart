import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('todo termo tem forma curta e explicação sem depender da sigla', () {
    for (final term in CntTerm.values) {
      expect(term.shortLabel, isNotEmpty);
      expect(term.shortLabel.length, lessThanOrEqualTo(term.label.length));
      expect(term.help, endsWith('.'), reason: term.name);
      expect(term.help, isNot(contains(term.technical)), reason: term.name);
    }
  });

  test('a conta só aparece onde o app a faz, com os números conferidos', () {
    final explained = {
      for (final term in CntTerm.values)
        if (term.calculation != null) term,
    };
    for (final term in explained) {
      expect(term.calculation, endsWith('.'), reason: term.name);
    }
    // Vêm prontos da API ou da fonte do dado.
    for (final term in [
      CntTerm.rentabilidade,
      CntTerm.metodoMensal,
      CntTerm.proventosAnunciados,
      CntTerm.reacaoBolsa,
      CntTerm.retornoPeloRisco,
      CntTerm.precoLucro,
      CntTerm.vacancia,
      CntTerm.vacanciaFisica,
      CntTerm.vacanciaFinanceira,
    ]) {
      expect(explained, isNot(contains(term)));
    }
    expect(PortfolioRiskMetrics.hhi([100]), 10000);
    expect(PortfolioRiskMetrics.hhi(List.filled(10, 10)), closeTo(1000, 1e-6));
    expect(FireProjectionService.realRate(10, 4), closeTo(5.8, .05));
    expect(
      const FireProjectionService()
          .project(
            currentBalanceBrl: 0,
            monthlyContributionBrl: 0,
            targetMonthlyIncomeBrl: 8000,
          )
          .fireNumberBrl,
      2400000,
    );
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('termos cabem em 320 px e abrem a explicação · $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final term in CntTerm.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 150,
                  child: CntMetric(term: term, value: const Text('12,00%')),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: term.name);
        await tester.tap(find.text('12,00%'));
        await tester.pumpAndSettle();
        expect(find.text(term.help), findsOneWidget);
        expect(
          find.text('Como calculamos'),
          term.calculation == null ? findsNothing : findsOneWidget,
        );
        expect(
          find.text('Também chamado de: ${term.technical}'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull, reason: term.name);
        await tester.tap(find.byTooltip('Fechar explicação'));
        await tester.pumpAndSettle();
        expect(find.text(term.help), findsNothing);
      }
    });
  }

  test('mês aparece por extenso e outros rótulos ficam como estão', () {
    expect(CntFormat.monthKey('2025-11'), 'nov/2025');
    expect(CntFormat.monthKey('2025-13'), '2025-13');
    expect(CntFormat.monthKey('Atual'), 'Atual');
  });

  test('falhas nunca repassam o texto ou o código do servidor', () {
    const raw = 'backend_timeout: Firestore PERMISSION_DENIED';
    for (final status in [null, 400, 401, 403, 404, 409, 422, 429, 500, 503]) {
      final text = CntFailureCopy.response(status, serverText: raw);
      expect(text, isNot(contains('$status')), reason: '$status');
      expect(text, isNot(contains('PERMISSION')), reason: '$status');
      expect(text, endsWith('.'), reason: '$status');
    }
    expect(
      CntFailureCopy.response(
        409,
        serverText: 'Quantidade disponível insuficiente para a venda.',
      ),
      CntFailureCopy.notEnoughToSell,
    );
    for (final prefix in ['', 'Transação #2: ', 'Linha 2 rejeitada. ']) {
      expect(
        CntFailureCopy.response(
          409,
          serverText:
              '${prefix}Amortização exige uma posição de renda fixa com contrato que amortiza.',
        ),
        CntFailureCopy.cannotAmortize,
      );
    }
    expect(CntFailureCopy.response(409), CntFailureCopy.changed);
  });

  test('a busca encontra os destinos pelos nomes antigos e técnicos', () {
    String find(String term) => AppDestination.values
        .firstWhere((d) => d.searchTerms.contains(term))
        .label;
    expect(find('Mercado ao Vivo'), 'Mercado');
    expect(find('HHI'), 'Risco e metas');
    expect(find('achados'), 'Bússola');
    expect(find('YoC'), 'Proventos');
    expect(find('Simulador FIRE'), 'Independência financeira');
  });

  test('a busca encontra o nome de mercado, a sigla e o nome antigo', () {
    List<String> find(String name) => [
      for (final d in AppDestination.values)
        if (d.searchNames.contains(name)) d.label,
    ];
    for (final (names, label) in [
      (['Beta', 'Reação à bolsa'], 'Risco e metas'),
      (['Índice de Sharpe', 'Retorno pelo risco'], 'Risco e metas'),
      (['VaR mensal', 'Perda em mês ruim'], 'Risco e metas'),
      (['Yield on Cost', 'YoC', 'Rendimento sobre o custo'], 'Proventos'),
      (['Dividend Yield (12m)', 'DY', 'Rendimento em 12 meses'], 'Proventos'),
      (
        ['Patrimônio alvo', 'Quanto você precisa juntar'],
        'Independência financeira',
      ),
      (['Magic Number', 'Número mágico'], 'Independência financeira'),
      (['Drawdown', 'Pior queda'], 'Meus ativos'),
    ]) {
      for (final name in names) {
        expect(find(name), contains(label), reason: name);
      }
    }
  });
}
