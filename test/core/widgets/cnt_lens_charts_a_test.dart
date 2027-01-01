import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_contribution.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_distribution.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_period_returns.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_returns_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_risk_return_scatter.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

/// De janeiro de 2025 em diante. Em dezembro de 2025, −3; os demais, 1.
List<CntMonthReturn> _months(int count, {bool open = true}) => [
  for (var i = 0; i < count; i++)
    CntMonthReturn(
      year: 2025 + i ~/ 12,
      month: i % 12 + 1,
      pct: i == 11 ? -3 : 1,
      cdiPct: .9,
      open: open && i == count - 1,
    ),
];

const _parts = [
  CntContributionPart('ITSA4', 80),
  CntContributionPart('BTC', -30),
  CntContributionPart('OIBR3', null),
  CntContributionPart('KO', 20),
];

CntRiskPoint _point(
  String label,
  double weight, {
  int months = 24,
  double volatility = 20,
  double pct = 10,
}) => CntRiskPoint(
  label: label,
  volatilityPct: volatility,
  returnPct: pct,
  weightPct: weight,
  months: months,
);

CntRiskReturnScatter _scatter({
  List<CntRiskPoint>? classes,
  List<CntRiskPoint> assets = const [],
  bool loading = false,
}) => CntRiskReturnScatter(
  classes:
      classes ??
      [
        _point('FIIs', 30, volatility: 8, pct: 9),
        _point('Ações BR', 60, volatility: 30, pct: 28),
        _point('ETFs', 10, months: 4),
      ],
  assets: assets,
  portfolio: const CntRiskReference(
    'Carteira',
    volatilityPct: 14,
    returnPct: 18,
  ),
  benchmarks: const [CntRiskReference('CDI', volatilityPct: .4, returnPct: 12)],
  loading: loading,
);

const _windows = [
  CntPeriodReturn(1, pct: 1, cdiPct: .9, ibovPct: -2),
  CntPeriodReturn(12, pct: 18.1, cdiPct: 12.3, ibovPct: 9),
  CntPeriodReturn.sinceFirst(note: 'Faltam 2 meses fechados'),
];

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget chart, {
    double width = 760,
    double scale = 1,
    bool masked = false,
    bool readings = true,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await privacy.setMasked(masked);
    await tester.pumpWidget(
      cntApp(
        chart,
        privacy: privacy,
        readings: readings,
        width: width,
        scale: scale,
        still: true,
        theme: theme,
      ),
    );
    await tester.pump();
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  /// O que o leitor de tela recebe da parada de teclado.
  SemanticsNode stop(WidgetTester tester) => tester.getSemantics(
    find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          w.properties.value != null &&
          (w.properties.onIncrease ?? w.properties.onDecrease) != null,
    ),
  );

  Future<void> table(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Ver dados do gráfico'));
    await tester.pump();
  }

  Finder text(String value) => find.textContaining(value, findRichText: true);

  group('rentabilidade mês a mês', () {
    testWidgets('teclado: setas pela grade, Home e End na linha', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, CntReturnsTable(months: _months(15)));
      expect(text('Ano de 2026'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.tab);
      // Começa no último mês fechado.
      expect(
        stop(tester).value,
        startsWith('fevereiro de 2026, 1,00%, CDI 0,90%'),
      );
      // A primeira seta mostra a célula inicial. Só a seguinte anda.
      await key(tester, LogicalKeyboardKey.arrowRight);
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(stop(tester).value, startsWith('março de 2026, em andamento'));
      await key(tester, LogicalKeyboardKey.home);
      expect(stop(tester).value, startsWith('janeiro de 2026'));
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(stop(tester).value, startsWith('janeiro de 2025'));
      await key(tester, LogicalKeyboardKey.end);
      expect(stop(tester).value, startsWith('Ano de 2025'));
      handle.dispose();
    });

    testWidgets('a tabela marca o mês em andamento, que não soma', (
      tester,
    ) async {
      await show(tester, CntReturnsTable(months: _months(2)));
      await table(tester);
      expect(text('+1,0*'), findsOneWidget);
      expect(text('+2,0'), findsNothing);
    });

    testWidgets('o mês estimado diz por quê e marca as contas', (tester) async {
      final handle = tester.ensureSemantics();
      const reason = 'Proventos pendentes de revisão';
      final months = [
        for (final (month, pct, estimate) in [
          (1, 2.0, null),
          (2, -4.0, reason),
          (3, 1.0, null),
          (4, null, null),
          (5, 3.0, reason),
        ])
          CntMonthReturn(
            year: 2026,
            month: month,
            pct: pct,
            cdiPct: 1,
            estimate: estimate,
          ),
      ];
      // Com os valores ocultos também: são percentuais.
      for (final (width, masked) in [(350.0, true), (900.0, false)]) {
        await show(
          tester,
          CntReturnsTable(months: months),
          width: width,
          masked: masked,
        );
        expect(text('3 de 4'), findsWidgets);
        expect(find.text('Inclui 2 meses estimados'), findsOneWidget);
        expect(find.text('Mês estimado'), findsOneWidget);
        expect(find.text('Estimado'), findsOneWidget);
        await key(tester, LogicalKeyboardKey.tab);
        expect(
          stop(tester).value,
          startsWith('maio de 2026, 3,00%, Estimado · $reason, CDI 1,00%'),
        );
        await key(tester, LogicalKeyboardKey.arrowRight);
        await key(tester, LogicalKeyboardKey.arrowLeft);
        expect(stop(tester).value, startsWith('abril de 2026, sem dado'));
        await tester.pumpWidget(const SizedBox.shrink());
      }
      await show(tester, CntReturnsTable(months: months));
      await table(tester);
      expect(text('−4,0 est.'), findsOneWidget);
      expect(text('+1,0 est.'), findsNothing);
      handle.dispose();
    });

    testWidgets('sem mês estimado, nenhuma marca', (tester) async {
      await show(tester, CntReturnsTable(months: _months(15)));
      expect(text('stimado'), findsNothing);
    });

    testWidgets('o ano completo com mês estimado diz quantos', (tester) async {
      await show(
        tester,
        CntReturnsTable(
          months: [
            for (var month = 1; month <= 12; month++)
              CntMonthReturn(
                year: 2025,
                month: month,
                pct: 1,
                estimate: month > 9 ? 'Proventos pendentes de revisão' : null,
              ),
          ],
        ),
      );
      // Em "Meses positivos", em "Pior mês" e na leitura do ano. Mais a frase.
      expect(find.text('Inclui 3 meses estimados'), findsNWidgets(3));
    });

    testWidgets('sem mês fechado, só a frase', (tester) async {
      await show(tester, CntReturnsTable(months: _months(1)));
      expect(text('Ainda sem mês fechado.'), findsOneWidget);
      expect(find.byKey(const ValueKey('chart-cells')), findsNothing);
    });
  });

  group('retorno por período', () {
    testWidgets('cada linha é uma frase para o leitor de tela', (tester) async {
      final handle = tester.ensureSemantics();
      await show(tester, const CntPeriodReturns(name: 'ITSA4', rows: _windows));
      expect(text('5,8 p.p. acima do CDI'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp(
            r'^12 meses, ITSA4 18,10%, CDI 12,30%, Ibovespa 9,00%, '
            r'5,8 pontos percentuais acima do CDI$',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('sem dado.*Faltam 2 meses fechados')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('sem o índice, a coluna sai e o rodapé avisa', (tester) async {
      await show(
        tester,
        const CntPeriodReturns(
          name: 'ITSA4',
          rows: [CntPeriodReturn(1, pct: 1)],
        ),
      );
      expect(find.text('Diferença para o CDI'), findsNothing);
      expect(find.text('Ibovespa'), findsNothing);
      expect(find.text('CDI e Ibovespa indisponíveis agora.'), findsOneWidget);
    });

    for (final (name, rows, notice) in [
      (
        'falta só um índice',
        const [CntPeriodReturn(1, pct: 1, cdiPct: .9), CntPeriodReturn(3)],
        'Ibovespa indisponível agora.',
      ),
      (
        'falta o mês do ativo',
        const [
          CntPeriodReturn(1, note: 'Sem dado em dez/2026'),
          CntPeriodReturn(3, pct: 2, cdiPct: 3, ibovPct: 1),
        ],
        null,
      ),
      (
        'faltam o mês do ativo e os índices',
        const [CntPeriodReturn(1, note: 'Sem dado em dez/2026')],
        null,
      ),
    ]) {
      testWidgets('o rodapé só culpa o índice quando há o retorno: $name', (
        tester,
      ) async {
        await show(tester, CntPeriodReturns(name: 'ITSA4', rows: rows));
        expect(
          find.textContaining('agora.'),
          notice == null ? findsNothing : findsOneWidget,
        );
        if (notice != null) {
          expect(find.text(notice), findsOneWidget);
        } else {
          expect(find.text('Sem dado em dez/2026'), findsOneWidget);
        }
      });
    }

    testWidgets('na carga, as janelas já estão escritas', (tester) async {
      await show(
        tester,
        const CntPeriodReturns(name: 'ITSA4', rows: [], loading: true),
      );
      expect(find.text('Desde a primeira compra'), findsOneWidget);
      expect(text('%'), findsNothing);
    });
  });

  group('risco e retorno', () {
    testWidgets('da maior à menor no teclado; menos de 12 meses fica fora', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, _scatter());
      expect(text('1 classe fora do gráfico'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.tab);
      await key(tester, LogicalKeyboardKey.home);
      expect(
        stop(tester).value,
        'Ações BR, volatilidade de 30,0%, rentabilidade de 28,0%, 60% da carteira',
      );
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(stop(tester).value, startsWith('FIIs'));
      await key(tester, LogicalKeyboardKey.end);
      expect(stop(tester).value, startsWith('CDI'));
      await table(tester);
      expect(find.text('ETFs'), findsNothing);
      handle.dispose();
    });

    testWidgets('o toque escolhe a marca mais próxima', (tester) async {
      await show(tester, _scatter());
      final plot = find.byKey(const ValueKey('risk-return-plot'));
      // O CDI fica quase no zero da oscilação, à esquerda.
      final box = tester.getRect(plot);
      for (var y = box.top; y < box.bottom; y += 12) {
        await tester.tapAt(Offset(box.left + 22, y));
        await tester.pump();
        if (find.text('CDI').evaluate().isNotEmpty) break;
      }
      expect(find.text('CDI'), findsOneWidget);
    });

    testWidgets('por ativo troca o conjunto', (tester) async {
      await show(
        tester,
        _scatter(assets: [_point('ITSA4', 60), _point('KO', 5, pct: 3)]),
      );
      await tester.tap(find.text('Por ativo'));
      await tester.pump();
      await table(tester);
      expect(find.text('ITSA4'), findsOneWidget);
      expect(find.text('FIIs'), findsNothing);
    });

    testWidgets('com menos de duas medidas, diz o que falta', (tester) async {
      await show(
        tester,
        _scatter(classes: [_point('FIIs', 50), _point('ETFs', 50, months: 9)]),
      );
      expect(text('Faltam 3 meses para medir a volatilidade.'), findsOneWidget);
      await show(tester, _scatter(classes: [_point('FIIs', 100)]));
      expect(text('É preciso ter duas classes'), findsOneWidget);
    });
  });

  group('contribuição', () {
    testWidgets('a perda vai à esquerda do zero e o Enter abre', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      String? opened;
      await show(
        tester,
        CntContribution(parts: _parts, onOpen: (label) => opened = label),
      );
      expect(text('ITSA4 respondeu por'), findsOneWidget);
      expect(text('1 posição sem preço ficou de fora'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.tab);
      await key(tester, LogicalKeyboardKey.end);
      expect(stop(tester).value, startsWith('BTC, perda, 30 reais'));
      await key(tester, LogicalKeyboardKey.enter);
      expect(opened, 'BTC');
      await tester.tap(find.text('KO'));
      expect(opened, 'KO');
      handle.dispose();
    });

    testWidgets('"Outros" abre a tabela com todas as linhas', (tester) async {
      await show(
        tester,
        CntContribution(
          parts: [
            for (var i = 1; i <= 10; i++) CntContributionPart('A$i', i * 10.0),
          ],
        ),
      );
      expect(find.text('A1'), findsNothing);
      await tester.tap(find.text('Outros (3)'));
      await tester.pump();
      expect(find.text('A1'), findsOneWidget);
      expect(find.byTooltip('Voltar ao gráfico'), findsOneWidget);
    });

    testWidgets('com valores ocultos some o dinheiro, não a parte', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, const CntContribution(parts: _parts), masked: true);
      expect(text('80,00'), findsNothing);
      expect(text('•••••'), findsWidgets);
      expect(find.text('80%'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.tab);
      expect(stop(tester).value, isNot(contains('reais')));
      expect(stop(tester).value, contains('80%'));
      await table(tester);
      expect(text('80,00'), findsNothing);
      expect(text('•••••'), findsWidgets);
      handle.dispose();
    });
  });

  group('distribuição', () {
    testWidgets('começa na faixa do mês mais recente e lista os meses', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, CntDistribution(months: _months(15)));
      expect(find.text('Média de 14 meses'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.tab);
      expect(stop(tester).value, contains('13 meses'));
      expect(stop(tester).value, contains('fevereiro de 2026'));
      await key(tester, LogicalKeyboardKey.home);
      await key(tester, LogicalKeyboardKey.arrowLeft);
      expect(stop(tester).value, startsWith('De menos'));
      await table(tester);
      expect(find.text('dez 25'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('com menos de 12 meses, só a frase', (tester) async {
      await show(tester, CntDistribution(months: _months(6)));
      expect(text('Faltam 7 meses'), findsOneWidget);
      expect(find.byKey(const ValueKey('chart-cells')), findsNothing);
    });
  });

  final all = <String, Widget Function(bool loading)>{
    'CntReturnsTable': (l) => CntReturnsTable(months: _months(27), loading: l),
    'CntPeriodReturns': (l) =>
        CntPeriodReturns(name: 'ITSA4', rows: _windows, loading: l),
    'CntRiskReturnScatter': (l) => _scatter(
      assets: [_point('ITSA4', 60), _point('KO', 5, pct: 3)],
      loading: l,
    ),
    'CntContribution': (l) => CntContribution(parts: _parts, loading: l),
    'CntDistribution': (l) => CntDistribution(months: _months(27), loading: l),
  };
  for (final MapEntry(key: name, value: build) in all.entries) {
    testWidgets('$name cabe em toda largura, escala e tema', (tester) async {
      for (final (width, scale) in [
        (280.0, 2.0),
        (280.0, 1.0),
        (390.0, 1.3),
        (600.0, 1.0),
        (1160.0, 2.0),
      ]) {
        for (final theme in [
          CntTheme.dark(),
          CntTheme.light(highContrast: true),
          CntTheme.light(),
        ]) {
          for (final loading in [false, true]) {
            await show(
              tester,
              build(loading),
              width: width,
              scale: scale,
              theme: theme,
            );
            expect(
              tester.takeException(),
              isNull,
              reason: '$name $width $scale $loading',
            );
          }
        }
      }
    });

    if (name == 'CntContribution') continue;
    testWidgets('$name não muda com valores ocultos', (tester) async {
      await show(tester, build(false), masked: true);
      expect(text('•••••'), findsNothing);
      expect(text('%'), findsWidgets);
    });
  }
}
