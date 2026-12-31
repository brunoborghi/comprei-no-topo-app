import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void reads(CntReadout readout, String text) {
    expect(readout.text, text);
    if (readout.strong case final strong?) expect(text, contains(strong));
    expect(readout.spoken, isNot(contains('p.p.')));
    expect(readout.spoken, isNot(contains('−')));
  }

  group('topo', () {
    final asOf = DateTime(2026, 12, 28);
    CntReadout summit(
      double? current, {
      double? peak = 189400,
      DateTime? day,
      bool masked = false,
    }) => summitReadout(
      current: current,
      peak: peak,
      asOf: asOf,
      peakDate: day ?? DateTime(2026, 10, 28),
      masked: masked,
    );

    test('normal', () {
      reads(
        summit(184286),
        '2,7% abaixo do topo de R\$ 189,4 mil, há 61 dias.',
      );
      reads(
        summit(184286, day: DateTime(2026, 12, 27)),
        '2,7% abaixo do topo de R\$ 189,4 mil, há 1 dia.',
      );
      reads(
        summitReadout(current: 184286, peak: 189400, asOf: asOf),
        '2,7% abaixo do topo de R\$ 189,4 mil.',
      );
      reads(
        summit(189399),
        'Menos de 0,1% abaixo do topo de R\$ 189,4 mil, há 61 dias.',
      );
    });

    test('no topo', () {
      reads(
        summit(189400, day: DateTime(2026, 12, 12)),
        'No topo desde 12 de dezembro.',
      );
      reads(
        summit(189400, day: DateTime(2025, 12, 12)),
        'No topo desde 12 de dezembro de 2025.',
      );
      reads(summitReadout(current: 2, peak: 2, asOf: asOf), 'No topo.');
    });

    test('dados insuficientes e valores ocultos', () {
      for (final readout in [
        summit(null),
        summit(1, peak: null),
        summit(0, peak: 0),
        summit(double.nan),
      ]) {
        reads(readout, 'Ainda sem histórico para medir o topo.');
      }
      reads(summit(184286, masked: true), '2,7% abaixo do topo, há 61 dias.');
    });
  });

  test('rentabilidade', () {
    final readout = returnReadout(pct: 24.1, months: 16, benchmarkPct: 18.3);
    reads(readout, '24,1% em 16 meses, 5,8 p.p. acima do CDI.');
    expect(
      readout.spoken,
      '24,1% em 16 meses, 5,8 pontos percentuais acima do CDI.',
    );
    final loss = returnReadout(
      pct: -3.2,
      months: 1,
      benchmarkPct: 1,
      than: 'do Ibovespa',
    );
    reads(loss, '−3,2% em 1 mês, 4,2 p.p. abaixo do Ibovespa.');
    expect(loss.spoken, startsWith('menos 3,2%'));
    reads(
      returnReadout(pct: 5, months: 6, benchmarkPct: 5.01),
      '5,0% em 6 meses, igual ao CDI.',
    );
    reads(returnReadout(pct: 5, months: 6), '5,0% em 6 meses.');
    for (final readout in [
      returnReadout(pct: null, months: 3),
      returnReadout(pct: 1, months: 0),
    ]) {
      reads(readout, 'A comparação começa com o primeiro mês fechado.');
    }
  });

  test('tabela de retornos com ressalva', () {
    reads(
      returnsTableReadout([
        (year: 2026, month: 1, pct: 2),
      ], note: estimatedNote(1)),
      '1 de 1 mês positivo. Pior mês: 2,0%, em janeiro de 2026. '
      'Inclui 1 mês estimado.',
    );
    expect(estimatedNote(0), isNull);
    expect(estimatedNote(5), 'Inclui 5 meses estimados');
  });

  test('tabela de retornos', () {
    reads(
      returnsTableReadout([
        for (var i = 0; i < 24; i++)
          (
            year: 2025 + i ~/ 12,
            month: i % 12 + 1,
            pct: i == 14
                ? -3.1
                : i % 6 == 0
                ? -.4
                : 1.2,
          ),
      ]),
      '19 de 24 meses positivos. Pior mês: −3,1%, em março de 2026.',
    );
    reads(
      returnsTableReadout([
        (year: 2026, month: 1, pct: 2),
        (year: 2026, month: 2, pct: null),
      ]),
      '1 de 1 mês positivo. Pior mês: 2,0%, em janeiro de 2026.',
    );
    reads(
      returnsTableReadout([
        (year: 2026, month: 1, pct: 0),
        (year: 2026, month: 2, pct: -1),
      ]),
      'Nenhum de 2 meses positivo. Pior mês: −1,0%, em fevereiro de 2026.',
    );
    reads(
      returnsTableReadout([(year: 2026, month: 1, pct: null)]),
      'Ainda sem mês fechado.',
    );
  });

  test('risco e retorno', () {
    CntReadout read(
      String name,
      double? gain,
      double? swing, {
      int months = 12,
    }) => riskReturnReadout(
      name: name,
      returnPct: gain,
      volatilityPct: swing,
      portfolioReturnPct: 10,
      portfolioVolatilityPct: 12,
      months: months,
    );
    reads(
      read('Ações BR', 14, 20),
      'Ações BR renderam mais que a carteira com volatilidade maior.',
    );
    reads(
      read('Cripto', 8, 11),
      'Cripto rendeu menos que a carteira com volatilidade menor.',
    );
    reads(
      read('WEGE3', 10.01, 12.01),
      'WEGE3 rendeu o mesmo que a carteira com volatilidade igual.',
    );
    reads(
      read('FIIs', 1, 1, months: 5),
      'Faltam 7 meses para medir a volatilidade.',
    );
    reads(
      read('FIIs', 1, 1, months: 11),
      'Falta 1 mês para medir a volatilidade.',
    );
    reads(read('FIIs', 1, null), 'Sem dados para comparar com a carteira.');
  });

  test('contribuição', () {
    reads(
      contributionReadout(const [
        (name: 'FIIs', value: 54),
        (name: 'Ações BR', value: 0),
      ]),
      'FIIs responderam por 100% do resultado.',
    );
    reads(
      contributionReadout(const [
        (name: 'Ações BR', value: 46),
        (name: 'FIIs', value: 30),
        (name: 'ETFs', value: 24),
      ]),
      'Ações BR responderam por 46% do resultado.',
    );
    reads(
      contributionReadout(const [
        (name: 'Cripto', value: -80),
        (name: 'FIIs', value: -20),
      ]),
      'Cripto respondeu por 80% da perda.',
    );
    reads(
      contributionReadout(const [
        (name: 'Ações BR', value: 90),
        (name: 'Cripto', value: -60),
      ]),
      'Ações BR tiveram o maior ganho do período.',
    );
    reads(
      contributionReadout(const [
        (name: 'Ações BR', value: 60),
        (name: 'Cripto', value: -90),
      ]),
      'Cripto teve a maior perda do período.',
    );
    for (final parts in [
      const <({String name, double value})>[],
      const [(name: 'FIIs', value: 0.0)],
    ]) {
      reads(contributionReadout(parts), 'Sem resultado no período.');
    }
  });

  test('escada de proventos', () {
    reads(
      dividendLadderReadout([1, 1.1, 1.2, 1.3, 1.4, 1.4693]),
      'Proventos por ação cresceram 8% ao ano em 5 anos.',
    );
    reads(
      dividendLadderReadout([null, 0, 2, 1]),
      'Proventos por ação caíram 50% ao ano em 1 ano.',
    );
    reads(
      dividendLadderReadout([1, 2, 1]),
      'Proventos por ação ficaram estáveis em 2 anos.',
    );
    reads(dividendLadderReadout([1, 0]), 'Sem proventos no último ano.');
    for (final years in [
      <double?>[],
      <double?>[0, 1],
      <double?>[null, null],
    ]) {
      reads(dividendLadderReadout(years), 'Menos de dois anos de proventos.');
    }
  });

  test('resultados', () {
    CntReadout read(double? sales, double? from, double? to) => resultsReadout(
      revenue: [100, null, 110, 120, 130, sales],
      profit: [from, null, 11, 12, 13, to],
    );
    reads(
      read(153.86, 10, 17.623),
      'Receita cresceu 9% ao ano e o lucro, 12%, em 5 anos.',
    );
    reads(
      read(153.86, 10, 8.587),
      'Receita cresceu 9% ao ano e o lucro caiu 3% ao ano, em 5 anos.',
    );
    reads(read(100, 10, 10), 'Receita e lucro ficaram estáveis em 5 anos.');
    reads(
      read(153.86, 10, -2),
      'Receita cresceu 9% ao ano em 5 anos. O lucro virou prejuízo.',
    );
    reads(
      read(153.86, -10, 2),
      'Receita cresceu 9% ao ano em 5 anos. O prejuízo virou lucro.',
    );
    reads(
      read(153.86, -10, -2),
      'Receita cresceu 9% ao ano em 5 anos. '
      'Houve prejuízo no primeiro e no último ano.',
    );
    reads(read(153.86, null, 2), 'Receita cresceu 9% ao ano em 5 anos.');
    for (final readout in [
      read(null, 1, 1),
      resultsReadout(revenue: [], profit: []),
      resultsReadout(revenue: [1], profit: [1]),
    ]) {
      reads(readout, 'Demonstrativos indisponíveis para este ativo.');
    }
  });

  test('número mágico', () {
    reads(
      magicNumberReadout(held: 62, needed: 100),
      'Faltam 38 cotas para o rendimento comprar uma cota por mês.',
    );
    reads(
      magicNumberReadout(held: 98.5, needed: 100, one: 'ação', many: 'ações'),
      'Faltam 2 ações para o rendimento comprar uma ação por mês.',
    );
    reads(
      magicNumberReadout(held: 99, needed: 100),
      'Falta 1 cota para o rendimento comprar uma cota por mês.',
    );
    reads(
      magicNumberReadout(held: 100, needed: 100),
      'O rendimento já compra uma cota por mês.',
    );
    reads(
      magicNumberReadout(held: 1, needed: null, monthsMissing: 4),
      'Faltam 4 meses de proventos para calcular.',
    );
    reads(
      magicNumberReadout(held: 1, needed: 0),
      'Sem proventos para calcular.',
    );
    reads(
      magicNumberReadout(held: 62, needed: 100, masked: true),
      'Faltam cotas para o rendimento comprar uma cota por mês.',
    );
  });

  test('correlação', () {
    reads(
      correlationReadout('FIIs', 'Ações BR', .72),
      'FIIs e Ações BR andam juntos na maior parte do tempo (0,72).',
    );
    reads(
      correlationReadout('FIIs', 'Ações BR', null, monthsMissing: 3),
      'Faltam 3 meses em comum.',
    );
    reads(
      correlationReadout('FIIs', 'Ações BR', null),
      'Ainda não há meses em comum para comparar FIIs e Ações BR.',
    );
  });

  test('projeção', () {
    reads(
      projectionReadout(year: 2040, lastYear: 2056, age: 51),
      'Você chega lá em 2040, aos 51 anos.',
    );
    reads(
      projectionReadout(year: 2040, lastYear: 2056),
      'Você chega lá em 2040.',
    );
    reads(
      projectionReadout(year: null, lastYear: 2056),
      'Você chega lá depois de 2056.',
    );
    reads(
      projectionReadout(year: 2026, lastYear: 2056, reached: true),
      'Você já chegou lá.',
    );
    reads(
      projectionReadout(year: null, lastYear: 2056, hasContribution: false),
      'Informe o aporte mensal para projetar.',
    );
    // O ano revela o tamanho da carteira.
    reads(
      projectionReadout(year: 2040, lastYear: 2056, age: 51, masked: true),
      'Você chega lá.',
    );
    reads(
      projectionReadout(year: null, lastYear: 2056, masked: true),
      'A meta fica depois do período projetado.',
    );
  });
}
