import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('o eixo encurta a data e mostra o ano só quando ele muda', () {
    expect(axisLabels(['nov/2025', 'dez/2025', 'jan/2026', 'fev/2026']), [
      'nov',
      'dez',
      'jan 26',
      'fev',
    ]);
    expect(axisLabels(['30/12/2025', '06/01/2026']), ['30/12', '06/01/26']);
    expect(axisLabels(['2026', 'M3', '12m', 'Jan']), [
      '2026',
      'M3',
      '12m',
      'Jan',
    ]);
  });

  test('a variação não inventa valor nem divide por zero', () {
    expect(chartChange(null, 2), isNull);
    expect(chartChange(0, 2), (amount: 2.0, percent: null));
    expect(chartChange(200, 150), (amount: -50.0, percent: -25.0));
    expect(chartChange(-10, 5)!.percent, 150);
  });

  group('resumo falado', () {
    String summary(
      List<double?> values, {
      bool bars = false,
      bool masked = false,
      List<(String, double?)> others = const [],
    }) => chartSummary(
      title: 'Patrimônio',
      labels: [
        for (var i = 0; i < values.length; i++)
          ['out/2025', 'nov/2025', 'dez/2025', 'jan/2026'][i],
      ],
      value: (i) => values[i],
      format: (v) => 'R\$ ${v.toInt()}',
      bars: bars,
      masked: masked,
      others: others,
    );

    test('conta começo, fim e topo', () {
      expect(
        summary([10, 40, 20, 30]),
        'Patrimônio de outubro de 2025 a janeiro de 2026. '
        'Começou em R\$ 10, terminou em R\$ 30, com topo de R\$ 40 em '
        'novembro de 2025.',
      );
      expect(summary([10, 20]), contains('o maior valor do período'));
      expect(summary([10, 10]), contains('Ficou em R\$ 10 em todo o período'));
    });

    test('barras, lacunas e outras séries', () {
      expect(
        summary([10, 40, null, 30], bars: true),
        endsWith(
          'Maior valor em novembro de 2025, R\$ 40. Em janeiro de 2026, '
          'R\$ 30. Sem dado em 1 período.',
        ),
      );
      expect(
        summary([10, 20], others: [('CDI', 12), ('IFIX', null)]),
        endsWith('CDI: R\$ 12 no fim.'),
      );
    });

    test('vazio, um ponto e oculto', () {
      expect(summary([]), 'Patrimônio. Sem dados para este período.');
      expect(summary([null, null]), endsWith('Sem dados para este período.'));
      expect(summary([10]), 'Patrimônio em outubro de 2025. R\$ 10.');
      expect(summary([10, 40], masked: true), isNot(contains('40')));
      expect(summary([10, 40], masked: true), endsWith('Valores ocultos.'));
    });
  });
}
