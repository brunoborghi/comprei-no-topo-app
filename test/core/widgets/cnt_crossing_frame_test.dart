import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

CntCrossingFrame _frame({
  bool overcome = true,
  bool masked = false,
  bool entrance = false,
  List<double> prices = const [52, 44, 41, 48, 55.3],
  String duration = '14 meses',
  VoidCallback? onTap,
}) => CntCrossingFrame(
  order: 1,
  ticker: 'WEGE3',
  prices: prices,
  paid: 52.1,
  status: overcome ? CntCrossingStatus.overcome : CntCrossingStatus.crossing,
  changePct: overcome ? 6.2 : -11.4,
  duration: duration,
  sentence: overcome ? '14 meses de fé. Valeu' : 'Em travessia há $duration',
  boughtOn: DateTime(2025, 7, 10),
  paidLabel: 'R\$ 52,10',
  masked: masked,
  onTap: onTap,
  entrance: entrance,
);

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 360,
    double scale = 1,
    bool still = true,
    ThemeData? theme,
    Size screen = const Size(1200, 800),
  }) => tester.pumpWidget(
    cntApp(
      child,
      privacy: privacy,
      width: width,
      scale: scale,
      still: still,
      theme: theme,
      screen: screen,
    ),
  );

  String reading(WidgetTester tester) =>
      tester.getSemantics(find.bySemanticsLabel(RegExp('^WEGE3, peça'))).label;

  String visible(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((text) => text.text.toPlainText())
      .join('\n');

  testWidgets('lê a peça inteira em uma frase', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, _frame());
    expect(
      reading(tester),
      'WEGE3, peça 1: topo superado em 14 meses, 6,2% acima do preço pago, '
      'compra em 10/07/2025, pago R\$ 52,10.',
    );
    await show(tester, _frame(overcome: false, duration: '7 meses'));
    expect(
      reading(tester),
      'WEGE3, peça 1: em travessia há 7 meses, 11,4% abaixo do preço pago, '
      'compra em 10/07/2025, pago R\$ 52,10.',
    );
    semantics.dispose();
  });

  testWidgets('valores ocultos: só o preço pago some, na tela e na leitura', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, _frame(masked: true));
    final label = reading(tester);
    expect(label, isNot(contains('R\$')));
    expect(label, isNot(contains('52,10')));
    expect(label, contains('pago valor oculto'));
    expect(label, contains('6,2% acima'));
    final text = visible(tester);
    expect(text, isNot(contains('52,10')));
    for (final kept in ['Nº 01', '+6,2%', '14 meses', '10/07/2025', '•••••']) {
      expect(text, contains(kept));
    }
    semantics.dispose();
  });

  testWidgets('é um botão de ao menos 44 px, por toque e leitor de tela', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await show(tester, _frame(onTap: () => taps++));
    final frame = find.byType(CntCrossingFrame);
    expect(
      tester.getSemantics(frame),
      isSemantics(isButton: true, hasTapAction: true),
    );
    expect(tester.getSize(frame).shortestSide, greaterThanOrEqualTo(44));
    await tester.tap(frame);
    expect(taps, 1);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });

  for (final (name, theme) in [
    ('grafite', CntTheme.dark),
    ('claro', CntTheme.light),
  ]) {
    testWidgets('texto a 200% não estoura nem corta, $name', (tester) async {
      for (final screen in const [Size(360, 800), Size(1440, 900)]) {
        for (final width in [260.0, 300.0, 720.0]) {
          for (final masked in [false, true]) {
            await show(
              tester,
              _frame(masked: masked, duration: '128 meses'),
              width: width,
              scale: 2,
              theme: theme(),
              screen: screen,
            );
            expect(tester.takeException(), isNull);
          }
        }
      }
    });
  }

  testWidgets('séries curtas, planas, vazias e com valor inválido', (
    tester,
  ) async {
    for (final prices in const <List<double>>[
      [],
      [50],
      [52.1, 50],
      [52.1, 52.1, 52.1],
      [52.1, double.nan, 60],
    ]) {
      await show(tester, _frame(prices: prices));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a entrada só anima quando pedida e sem movimento reduzido', (
    tester,
  ) async {
    await show(tester, _frame(), still: false);
    expect(tester.hasRunningAnimations, isFalse);
    await show(tester, const SizedBox());
    await show(tester, _frame(entrance: true));
    expect(tester.hasRunningAnimations, isFalse);
    await show(tester, const SizedBox());
    await show(tester, _frame(entrance: true), still: false);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    // Dado novo não repete a entrada.
    await show(
      tester,
      _frame(entrance: true, prices: const [52, 40, 60]),
      still: false,
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  group('geometria', () {
    const size = Size(300, CntCrossingFrame.plotHeight);

    test('o fim fica acima do nível quando superado e abaixo se não', () {
      final up = CntCrossingGeometry(const [100, 80, 106], 100, size);
      expect(up.points.last.dy, lessThan(up.level));
      final down = CntCrossingGeometry(const [100, 80, 96], 100, size);
      expect(down.points.last.dy, greaterThan(down.level));
      expect(down.pinHead.dy, lessThan(down.level));
      expect(down.pinHead.dx, down.points.first.dx);
    });

    test('a curva suave não passa dos pontos', () {
      final plot = CntCrossingGeometry(
        const [99.9, 60, 60.1, 99.9, 99.8, 99.9],
        100,
        size,
      );
      final bounds = plot.curve().getBounds();
      final ys = plot.points.map((p) => p.dy).toList()..sort();
      expect(bounds.top, greaterThanOrEqualTo(ys.first - .01));
      expect(bounds.bottom, lessThanOrEqualTo(ys.last + .01));
      expect(bounds.top, greaterThan(plot.level));
    });

    test('oscilação de centavos não vira queda funda', () {
      final plot = CntCrossingGeometry(const [100, 99.98], 100, size);
      expect(plot.points.last.dy - plot.level, lessThan(2));
    });
  });
}
