import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:flutter_test/flutter_test.dart';

/// Uma série com o topo em [top] e o último valor em [last].
CntHighWater? _high(double top, double last, DateTime from, DateTime to) =>
    CntHighWater.of(
      3,
      (i) => [top / 2, top, last][i],
      date: (i) => [DateTime(2025), from, to][i],
    );

void main() {
  void reads(CntReadout readout, String text) {
    expect(readout.text, text);
    expect(readout.notice, isFalse);
    if (readout.strong case final strong?) expect(text, contains(strong));
  }

  void silent(CntReadout readout) => expect(readout.isEmpty, isTrue);

  group('Visão geral', () {
    final high = _high(
      440600,
      428704,
      DateTime(2026, 10, 28),
      DateTime(2026, 12, 28),
    );
    test('abaixo do topo, e sem o valor quando ocultos', () {
      reads(
        overviewLead(high),
        '2,7% abaixo do topo de R\$ 440,6 mil, há 61 dias.',
      );
      reads(
        overviewLead(high, masked: true),
        '2,7% abaixo do topo, há 61 dias.',
      );
    });
    test('no topo', () {
      final top = CntHighWater.of(
        3,
        (i) => [1.0, .5, 3.0][i],
        date: (i) => DateTime(2026, 12, 10 + i),
      );
      for (final masked in [false, true]) {
        reads(
          overviewLead(top, masked: masked, now: DateTime(2026, 12, 28)),
          'No topo desde 12 de dezembro.',
        );
      }
    });
    test('sem série, sem frase', () => silent(overviewLead(null)));
  });

  test('Pendências', () {
    reads(
      issuesLead(toCheck: 2, automatic: 1),
      '2 itens a conferir e 1 em atualização automática.',
    );
    reads(issuesLead(toCheck: 1, automatic: 0), '1 item a conferir.');
    reads(issuesLead(toCheck: 0, automatic: 0), 'Nada a conferir.');
    reads(issuesLead(toCheck: 0, automatic: 3), 'Nada a conferir.');
  });

  test('Meus ativos', () {
    reads(
      positionsLead(const [
        (name: 'FIIs', weightPct: 21.8),
        (name: 'Ações BR', weightPct: 43.5),
      ]),
      'Ações BR é a maior classe, com 43,5% da carteira.',
    );
    reads(
      positionsLead(const [
        (name: 'Ações BR', weightPct: 100),
        (name: 'FIIs', weightPct: 0),
      ]),
      'Toda a carteira está em Ações BR.',
    );
    silent(positionsLead(const []));
    silent(positionsLead(const [(name: 'FIIs', weightPct: double.nan)]));
  });

  test('Raio-X', () {
    final high = _high(
      100,
      92.1,
      DateTime(2026, 9, 28),
      DateTime(2026, 12, 28),
    );
    const below = 'Sua posição está 7,9% abaixo do topo, há 91 dias.';
    reads(assetLead(high), below);
    reads(assetLead(high, crossingDays: 95), '$below Em travessia há 3 meses.');
    reads(assetLead(high, crossingDays: 1), '$below Em travessia há 1 dia.');
    reads(
      assetLead(
        high,
        crossingDays: 95,
        voice: const CntVoiceCopy(playful: true),
      ),
      '$below 3 meses e contando. Segura.',
    );
    reads(
      assetLead(_high(100, 99.99, DateTime(2026, 12), DateTime(2026, 12))),
      'Sua posição está menos de 0,1% abaixo do topo.',
    );
    silent(assetLead(null, crossingDays: 95));
  });

  test('Raio-X no topo: sozinha, ou só a travessia', () {
    final top = CntHighWater.of(
      3,
      (i) => [1.0, .5, 3.0][i],
      date: (i) => DateTime(2026, 11, 28 + i),
    );
    final now = DateTime(2026, 12, 30);
    reads(
      assetLead(top, now: now),
      'Sua posição está no topo desde 30 de novembro.',
    );
    reads(
      assetLead(top, crossingDays: 215, now: now),
      'Em travessia há 7 meses.',
    );
  });

  test('Proventos', () {
    CntReadout lead(int withIncome, {int months = 12, double? change}) =>
        incomeLead(
          year: 2026,
          monthsWithIncome: withIncome,
          months: months,
          changePct: change,
        );
    reads(
      lead(12, change: 23.5),
      'Renda em todos os meses de 2026, 23,5% acima de 2025.',
    );
    reads(
      lead(9, change: -4),
      'Renda em 9 de 12 meses de 2026, 4,0% abaixo de 2025.',
    );
    reads(
      lead(9, change: .01),
      'Renda em 9 de 12 meses de 2026, igual a 2025.',
    );
    reads(lead(9), 'Renda em 9 de 12 meses de 2026.');
    reads(lead(9, change: double.infinity), 'Renda em 9 de 12 meses de 2026.');
    reads(lead(0, change: -100), 'A trilha começa no primeiro provento.');
    reads(
      incomeLead(
        year: 2026,
        monthsWithIncome: 0,
        months: 12,
        voice: const CntVoiceCopy(playful: true),
      ),
      'Nenhum provento ainda. Paciência.',
    );
    // O ano mal começou.
    reads(lead(1, months: 1), 'Renda em 1 mês de 2026.');
    reads(
      lead(2, months: 2, change: 10),
      'Renda em 2 meses de 2026, 10,0% acima de 2025.',
    );
    reads(lead(1, months: 2), 'Renda em 1 mês de 2026.');
    reads(lead(3, months: 3), 'Renda em todos os meses de 2026.');
    reads(lead(2, months: 3), 'Renda em 2 de 3 meses de 2026.');
    // Sem renda no ano, para quem já recebeu.
    for (final (ended, text) in [
      (false, 'Nenhum provento em 2026 até agora.'),
      (true, 'Nenhum provento em 2026.'),
    ]) {
      reads(
        incomeLead(
          year: 2026,
          monthsWithIncome: 0,
          months: 12,
          receivedBefore: true,
          ended: ended,
        ),
        text,
      );
    }
  });

  test('Extrato', () {
    reads(
      statementLead(total: 100, purchases: 8, income: 91, contributions: 1),
      '100 movimentações: 8 compras, 91 proventos e 1 aporte.',
    );
    reads(
      statementLead(
        total: 102,
        purchases: 8,
        income: 91,
        contributions: 1,
        upcoming: 2,
      ),
      '102 movimentações: 8 compras, 91 proventos, 1 aporte e 2 a receber.',
    );
    reads(statementLead(total: 1, upcoming: 1), '1 movimentação: 1 a receber.');
    reads(
      statementLead(
        total: 1240,
        purchases: 1234,
        sales: 2,
        income: 1,
        contributions: 2,
        withdrawals: 1,
      ),
      '1.240 movimentações: 1.234 compras, 2 vendas, 1 provento, 2 aportes e 1 '
      'retirada.',
    );
    // Os outros tipos fecham a soma, no fim.
    reads(
      statementLead(
        total: 105,
        purchases: 8,
        income: 91,
        contributions: 1,
        upcoming: 2,
      ),
      '105 movimentações: 8 compras, 91 proventos, 1 aporte, 2 a receber e 3 '
      'outras.',
    );
    reads(
      statementLead(total: 9, purchases: 8),
      '9 movimentações: 8 compras e 1 outra.',
    );
    reads(statementLead(total: 1, sales: 1), '1 movimentação: 1 venda.');
    reads(statementLead(total: 3), '3 movimentações.');
    reads(
      statementLead(total: 12, purchases: 12, filtered: true),
      '12 movimentações neste filtro.',
    );
    silent(statementLead(total: 0));
  });

  test('Risco e metas', () {
    CntReadout lead(String level, [int positions = 9]) => riskLead(
      diversification: level,
      positions: positions,
      topThreePct: 67.2,
    );
    reads(
      lead('Moderada'),
      'Concentração moderada: três posições somam 67% da carteira.',
    );
    reads(
      lead('Diversificada'),
      'Concentração baixa: três posições somam 67% da carteira.',
    );
    reads(
      lead('Concentrada', 3),
      'Concentração alta: três posições somam 67% da carteira.',
    );
    reads(lead('Concentrada', 2), 'Toda a carteira está em 2 posições.');
    reads(lead('Concentrada', 1), 'Toda a carteira está em 1 posição.');
    silent(lead('Sem posição', 0));
    silent(lead('Sem posição'));
  });

  test('a maior queda', () {
    reads(
      drawdownReadout(
        pct: -9.1,
        from: DateTime(2026, 2, 10),
        to: DateTime(2026, 4, 2),
      ),
      'A maior queda foi de 9,1%, de fevereiro a abril de 2026.',
    );
    reads(
      drawdownReadout(
        pct: 9.1,
        from: DateTime(2025, 12),
        to: DateTime(2026, 1),
      ),
      'A maior queda foi de 9,1%, de dezembro de 2025 a janeiro de 2026.',
    );
    reads(
      drawdownReadout(
        pct: .01,
        from: DateTime(2026, 4, 2),
        to: DateTime(2026, 4, 9),
      ),
      'A maior queda foi de menos de 0,1%, em abril de 2026.',
    );
    reads(
      drawdownReadout(pct: 0, from: DateTime(2026), to: DateTime(2026)),
      'Nenhuma queda no período analisado.',
    );
    silent(
      drawdownReadout(
        pct: double.nan,
        from: DateTime(2026),
        to: DateTime(2026),
      ),
    );
  });

  test('Mercado', () {
    CntReadout lead({double? price, double? high, double? weight}) =>
        marketLead(
          ticker: 'VALE3',
          price: price,
          high52w: high,
          weightPct: weight,
        );
    reads(
      lead(price: 95.8, high: 100),
      'VALE3 está 4,2% abaixo da máxima de 52 semanas.',
    );
    reads(
      lead(price: 95.8, high: 100, weight: 12.8),
      'VALE3 está 4,2% abaixo da máxima de 52 semanas, e é 12,8% da sua '
      'carteira.',
    );
    reads(lead(price: 101, high: 100), 'VALE3 está na máxima de 52 semanas.');
    reads(lead(price: 95.8, weight: 12.8), 'VALE3 é 12,8% da sua carteira.');
    silent(lead(price: 95.8, weight: 0));
    silent(lead(price: 0, high: 100));
  });

  test('Notícias', () {
    reads(newsHeadlineLead(' Juros em queda '), 'Juros em queda.');
    for (final ended in ['Juros caem.', 'Juros caem?', 'Disse: “caem!”']) {
      reads(newsHeadlineLead(ended), ended);
    }
    silent(newsHeadlineLead('  '));
    silent(newsHeadlineLead(null));
    reads(
      newsCountLead(total: 4, aboutPortfolio: 2),
      '4 notícias, 2 sobre ativos da sua carteira.',
    );
    reads(newsCountLead(total: 1, aboutPortfolio: 0), '1 notícia.');
    silent(newsCountLead(total: 0, aboutPortfolio: 0));
  });

  test('Boletim Focus', () {
    reads(
      focusLead(year: 2026, selicPct: 14, ipcaPct: 4.3),
      'O Focus projeta Selic de 14,00% e IPCA de 4,30% para 2026.',
    );
    silent(focusLead(year: 2026, selicPct: null, ipcaPct: 4.3));
    silent(focusLead(year: 2026, selicPct: 14, ipcaPct: null));
  });

  test('Explorar', () {
    reads(
      exploreLead(count: 9, sortedBy: 'DY'),
      '9 ativos encontrados, ordenados por DY.',
    );
    reads(
      exploreLead(count: 1, sortedBy: 'P/L'),
      '1 ativo encontrado, ordenado por P/L.',
    );
    reads(
      exploreLead(count: 40, sortedBy: 'DY', hasMore: true),
      '40 ativos carregados, ordenados por DY.',
    );
    reads(exploreLead(count: 0, sortedBy: 'DY'), 'Nenhum ativo neste filtro.');
  });

  test('Fundos', () {
    CntReadout lead(int count, int? total) =>
        fundsLead(count: count, total: total, sortedBy: 'DY');
    reads(lead(40, 40), '40 fundos, ordenados por DY.');
    reads(lead(3, 40), '3 de 40 fundos, ordenados por DY.');
    reads(lead(1, 40), '1 de 40 fundos, ordenados por DY.');
    reads(lead(1, 1), '1 fundo, ordenado por DY.');
    reads(lead(3, null), '3 fundos carregados, ordenados por DY.');
    reads(lead(0, 40), 'Nenhum fundo neste filtro.');
  });

  test('Comparador', () {
    reads(
      comparisonLead(const [
        (ticker: 'VALE3', yieldPct: 8),
        (ticker: 'PETR4', yieldPct: 12),
        (ticker: 'WEGE3', yieldPct: 1),
        (ticker: 'ITUB4', yieldPct: 6),
      ]),
      'PETR4 tem o maior DY entre os 4 comparados.',
    );
    silent(comparisonLead(const []));
    silent(comparisonLead(const [(ticker: 'VALE3', yieldPct: 8)]));
    silent(
      comparisonLead(const [
        (ticker: 'VALE3', yieldPct: 8),
        (ticker: 'PETR4', yieldPct: null),
      ]),
    );
    reads(
      comparisonLead(const [
        (ticker: 'VALE3', yieldPct: 8),
        (ticker: 'NUBR3', yieldPct: null),
        (ticker: 'PETR4', yieldPct: 12),
        (ticker: 'WEGE3', yieldPct: 1),
      ]),
      'PETR4 tem o maior DY entre os 3 com DY.',
    );
    silent(
      comparisonLead(const [
        (ticker: 'VALE3', yieldPct: 8.001),
        (ticker: 'PETR4', yieldPct: 8.002),
      ]),
    );
  });

  test('Alertas', () {
    reads(alertsLead(total: 1, triggered: 0), '1 alerta, nenhum disparado.');
    reads(alertsLead(total: 5, triggered: 1), '5 alertas, 1 disparado.');
    reads(alertsLead(total: 5, triggered: 2), '5 alertas, 2 disparados.');
    silent(alertsLead(total: 0, triggered: 0));
  });

  test('Independência', () {
    CntReadout lead(
      double? years, {
      int? age,
      bool contribution = true,
      bool masked = false,
    }) => independenceLead(
      years: years,
      horizonYears: 40,
      now: DateTime(2026, 12, 30),
      currentAge: age,
      hasContribution: contribution,
      masked: masked,
    );
    reads(lead(14, age: 37), 'Você chega lá em 2040, aos 51 anos.');
    reads(lead(14), 'Você chega lá em 2040.');
    // Um mês depois de dezembro já é o ano seguinte.
    reads(lead(1 / 12), 'Você chega lá em 2027.');
    expect(lead(14, age: 37, masked: true).text, isNot(contains('2040')));
    expect(lead(14, age: 37, masked: true).text, isNot(contains('51')));
    expect(lead(0).text, 'Você já chegou lá.');
    expect(lead(null).text, contains('2066'));
    expect(lead(null, contribution: false).isEmpty, isFalse);
  });

  test('Imposto de Renda', () {
    reads(
      taxLead(year: 2025, due: 1, toCheck: 1),
      'Em 2025, 1 mês com DARF a pagar e 1 a conferir.',
    );
    reads(
      taxLead(year: 2025, due: 2, toCheck: 0),
      'Em 2025, 2 meses com DARF a pagar.',
    );
    reads(
      taxLead(year: 2025, due: 0, toCheck: 0),
      'Em 2025, nenhum mês com DARF a pagar.',
    );
    reads(
      taxLead(year: 2025, due: 0, toCheck: 2),
      'Em 2025, nenhum mês com DARF a pagar e 2 a conferir.',
    );
  });
}
