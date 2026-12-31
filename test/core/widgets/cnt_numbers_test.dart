import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  Widget app(
    Widget child, {
    double width = 600,
    double scale = 1,
    bool still = false,
    bool ticking = true,
  }) => cntApp(
    TickerMode(enabled: ticking, child: child),
    privacy: privacy,
    width: width,
    scale: scale,
    still: still,
  );

  String shown(WidgetTester tester) => [
    for (final text in tester.widgetList<RichText>(find.byType(RichText)))
      text.text.toPlainText(),
  ].join('|');

  test('Partes, forma curta e arredondamento', () {
    String join(double value, {bool compact = true}) {
      final p = CntFormat.moneyParts(value, compact: compact);
      return '${p.sign}${p.whole}${p.cents} ${p.unit}'.trim();
    }

    expect(join(184213.56, compact: false), '184.213,56');
    expect(join(184213.56), '184,2 mil');
    expect(join(-1240000), '−1,24 mi');
    expect(join(2100000000), '2,1 bi');
    expect(join(999), '999,00');
    // Não vira "1.000,0 mil" nem "1.000,00 mi".
    expect(join(999960), '1,00 mi');
    expect(join(999996000), '1,0 bi');
    // Com uma casa em tudo, o limite do bilhão também muda.
    String even(double value) {
      final p = CntFormat.moneyParts(value, compact: true, compactDecimals: 1);
      return '${p.whole}${p.cents} ${p.unit}';
    }

    expect(even(630000000), '630,0 mi');
    expect(even(999949999), '999,9 mi');
    expect(even(999950000), '1,0 bi');
    expect(even(2100000000), '2,1 bi');
    expect(join(-.001, compact: false), '0,00');
    expect(CntFormat.brl(-1.5), contains('−'));
    expect(CntFormat.percent(-.001), '0,00%');
  });

  test('Valor por extenso', () {
    expect(CntFormat.moneySpoken(184213.56), '184 mil 213 reais e 56 centavos');
    expect(CntFormat.moneySpoken(1), '1 real');
    expect(CntFormat.moneySpoken(0), '0 reais');
    expect(CntFormat.moneySpoken(.01), '1 centavo');
    expect(CntFormat.moneySpoken(1000), 'mil reais');
    expect(CntFormat.moneySpoken(-2000000), 'menos 2 milhões de reais');
    expect(
      CntFormat.moneySpoken(1001000.5, currency: CntCurrency.usd),
      '1 milhão mil dólares e 50 centavos',
    );
  });

  testWidgets('Símbolo e centavos menores, num só nó de leitura', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(const CntAmount(-184213.56)));
    expect(shown(tester), '−R\$\u2009184.213,56');
    expect(
      tester.getSemantics(find.byType(CntAmount)).label,
      'menos 184 mil 213 reais e 56 centavos',
    );
    final sizes = <String, double>{};
    tester.widget<RichText>(find.byType(RichText)).text.visitChildren((span) {
      if (span case TextSpan(:final text?, :final style?)) {
        sizes[text] = style.fontSize!;
      }
      return true;
    });
    expect(sizes['\u2009184.213'], 26);
    expect(sizes[',56'], closeTo(26 * .62, .01));
    semantics.dispose();
  });

  testWidgets('Zero, ausente e carregando', (tester) async {
    await tester.pumpWidget(app(const CntAmount(0, signed: true, tone: true)));
    expect(shown(tester), 'R\$\u20090,00');
    for (final value in [null, double.nan, double.infinity]) {
      await tester.pumpWidget(app(CntAmount(value)));
      expect(find.text('—'), findsOneWidget);
    }
    await tester.pumpWidget(
      app(const CntAmount(null, loading: true), still: true),
    );
    expect(find.text('—'), findsNothing);
  });

  testWidgets('Zeros finais de cripto ficam apagados', (tester) async {
    await tester.pumpWidget(app(const CntAmount(.0425, decimals: 8)));
    Color? zeros;
    tester.widget<RichText>(find.byType(RichText)).text.visitChildren((span) {
      if (span case TextSpan(text: '0000', :final style?)) zeros = style.color;
      return true;
    });
    expect(zeros, CntColors.dark.textTertiary);
  });

  testWidgets('A máscara tem cinco pontos e a mesma largura para todo valor', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await privacy.setMasked(true);
    for (final size in CntAmountSize.values) {
      final widths = <double>{};
      for (final value in [5.0, -184213.56, 98000000.0]) {
        await tester.pumpWidget(app(CntAmount(value, size: size)));
        expect(shown(tester), 'R\$\u2009•••••');
        expect(
          tester.getSemantics(find.byType(CntAmount)).label,
          'valor oculto',
        );
        expect(find.byType(CntTooltip), findsNothing);
        widths.add(tester.getSize(find.byType(RichText)).width);
      }
      expect(widths, hasLength(1));
    }
    // Cada ponto ocupa um algarismo, nas duas fontes.
    double width(TextSpan span) {
      final painter = TextPainter(text: span, textDirection: TextDirection.ltr)
        ..layout();
      addTearDown(painter.dispose);
      return painter.width;
    }

    for (final style in [
      CntTheme.darkTextStyles.hero,
      CntTheme.darkTextStyles.kpi,
    ]) {
      await tester.pumpWidget(
        app(CntMaskedValue('123', placeholder: '•••', style: style)),
      );
      expect(
        tester.getSize(find.byType(RichText)).width,
        closeTo(
          width(TextSpan(text: '88888', style: style)),
          5 * .03 * style.fontSize!,
        ),
      );
    }
    semantics.dispose();
  });

  testWidgets('Preço público continua à vista com valores ocultos', (
    tester,
  ) async {
    await privacy.setMasked(true);
    await tester.pumpWidget(app(const CntAmount(38.4, masked: false)));
    expect(shown(tester), 'R\$\u200938,40');
  });

  testWidgets('Revelar esmaece sem rolar os algarismos', (tester) async {
    await privacy.setMasked(true);
    await tester.pumpWidget(app(const CntAmount(1240, rolling: true)));
    await privacy.setMasked(false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.text('R\$\u20091.240,00'),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(fade.opacity.value, inExclusiveRange(0, 1));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
    await tester.pumpAndSettle();
    expect(fade.opacity.value, 1);
  });

  testWidgets('Sem largura passa para a forma curta, com o valor no tooltip', (
    tester,
  ) async {
    await tester.pumpWidget(app(const CntAmount(1234567890.12), width: 130));
    expect(shown(tester), 'R\$\u20091,2\u00A0bi');
    expect(
      tester.widget<CntTooltip>(find.byType(CntTooltip)).message,
      'R\$\u20091.234.567.890,12',
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      app(const CntAmount(1234567890.12), width: 60, scale: 2),
    );
    expect(tester.getSize(find.byType(CntAmount)).width, lessThanOrEqualTo(60));
    expect(tester.takeException(), isNull);
  });

  testWidgets('A 200% só o hero tem teto', (tester) async {
    double height() => tester.getSize(find.byType(RichText)).height;
    for (final (size, most) in [
      (CntAmountSize.hero, 1.3),
      (CntAmountSize.kpi, 2.0),
    ]) {
      await tester.pumpWidget(app(CntAmount(12, size: size)));
      final normal = height();
      await tester.pumpWidget(app(CntAmount(12, size: size), scale: 2));
      expect(height() / normal, closeTo(most, .06));
    }
  });

  testWidgets('Variação: sinal, seta, cor e leitura', (tester) async {
    final semantics = tester.ensureSemantics();
    final c = CntColors.dark;
    Color ink() =>
        tester.widget<RichText>(find.byType(RichText)).text.style!.color!;
    Future<void> check(
      Widget delta,
      String text,
      String spoken,
      Color color,
    ) async {
      await tester.pumpWidget(app(delta));
      expect(shown(tester), text);
      expect(tester.getSemantics(find.byWidget(delta)).label, spoken);
      final resolved =
          (tester.widget<RichText>(find.byType(RichText)).text as TextSpan)
              .children!
              .first;
      expect(resolved.style?.color ?? ink(), color);
    }

    await check(
      const CntDelta(2.14, period: 'hoje'),
      '+2,14% hoje',
      'Alta de 2,14 por cento hoje',
      c.positive,
    );
    await check(
      const CntDelta(-.82),
      '−0,82%',
      'Queda de 0,82 por cento',
      c.negative,
    );
    await check(
      const CntDelta(-.001),
      '0,00%',
      'Sem variação',
      c.textSecondary,
    );
    // O triângulo é a única pintura do componente. Zero não tem seta.
    Finder arrow() => find.descendant(
      of: find.byType(CntDelta),
      matching: find.byType(CustomPaint),
    );
    expect(arrow(), findsNothing);
    await tester.pumpWidget(app(const CntDelta(2)));
    expect(arrow(), findsOneWidget);
    await check(
      const CntDelta(3, neutral: true),
      '+3,00%',
      'Alta de 3,00 por cento',
      c.textSecondary,
    );
    await check(
      const CntDelta.points(5.8),
      '+5,8\u00A0p.p.',
      'Alta de 5,8 pontos percentuais',
      c.positive,
    );
    await check(
      const CntDelta.money(1240, percent: 2.14),
      '+R\$\u20091.240,00 · +2,14%',
      'Alta de mil 240 reais, 2,14 por cento',
      c.positive,
    );
    await tester.pumpWidget(app(const CntDelta(null)));
    expect(find.text('—'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Seta em text e pill, e nunca em inline ou oculto', (
    tester,
  ) async {
    int arrows() => find
        .descendant(
          of: find.byType(CntDelta),
          matching: find.byType(CustomPaint),
        )
        .evaluate()
        .length;
    for (final (variant, expected) in [
      (CntDeltaVariant.text, 1),
      (CntDeltaVariant.pill, 1),
      (CntDeltaVariant.inline, 0),
    ]) {
      await tester.pumpWidget(app(CntDelta(-1, variant: variant)));
      expect(arrows(), expected);
      expect(shown(tester), startsWith('−'));
    }
    await privacy.setMasked(true);
    await tester.pumpWidget(app(const CntDelta.money(-310)));
    expect(shown(tester), '•••••');
    expect(arrows(), 0);
    // O percentual não é dado sensível: só o dinheiro some.
    await tester.pumpWidget(app(const CntDelta.money(-310, percent: -2)));
    expect(shown(tester), '••••• · −2,00%');
    expect(arrows(), 1);
    await tester.pumpWidget(app(const CntDelta(-2)));
    expect(shown(tester), '−2,00%');
  });

  group('CntRollingNumber', () {
    Widget number(double value, {bool flash = false}) => CntRollingNumber(
      value,
      format: (value) => CntFormat.decimal(value),
      flash: flash,
    );
    bool rolling(WidgetTester tester) =>
        tester.widget<Opacity>(find.byType(Opacity)).opacity == 0;

    testWidgets('Não anima na primeira exibição e anima na mudança', (
      tester,
    ) async {
      await tester.pumpWidget(app(number(10.25)));
      expect(rolling(tester), isFalse);
      final width = tester.getSize(find.byType(CntRollingNumber)).width;

      await tester.pumpWidget(app(number(10.85, flash: true)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(rolling(tester), isTrue);
      expect(find.text('10,85'), findsOneWidget);
      expect(tester.getSize(find.byType(CntRollingNumber)).width, width);
      await tester.pumpAndSettle();
      expect(rolling(tester), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Só os algarismos que mudam se movem', (tester) async {
      await tester.pumpWidget(
        app(RepaintBoundary(key: const Key('n'), child: number(10.25))),
      );
      Future<List<int>> pixels(Rect Function(Size) area) async {
        final box = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('n')),
        );
        final rect = area(box.size);
        return (await tester.runAsync(() async {
          final image = await box.toImage();
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final out = <int>[
            for (var y = 0; y < image.height; y++)
              for (var x = rect.left.floor(); x < rect.right.floor(); x++)
                data!.getUint8((y * image.width + x) * 4 + 3),
          ];
          image.dispose();
          return out;
        }))!;
      }

      Rect left(Size s) => Rect.fromLTWH(0, 0, s.width * .4, s.height);
      Rect all(Size s) => Offset.zero & s;
      final still = await pixels(left), before = await pixels(all);
      await tester.pumpWidget(
        app(RepaintBoundary(key: const Key('n'), child: number(10.96))),
      );
      await tester.pump(const Duration(milliseconds: 160));
      expect(await pixels(left), still);
      expect(await pixels(all), isNot(before));
    });

    testWidgets('O realce dura deliberate, e a rolagem, base', (tester) async {
      final motion = CntMotion.regular;
      Future<void> change({required bool flash}) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(number(1)));
        await tester.pumpWidget(app(number(2, flash: flash)));
        await tester.pump();
      }

      Finder paint() => find.descendant(
        of: find.byType(CntRollingNumber),
        matching: find.byType(CustomPaint),
      );
      // Um algarismo só: a rolagem dura base.
      await change(flash: false);
      await tester.pump(motion.base);
      // Só o quadro seguinte ao fim troca o desenho pelo texto.
      await tester.pump(const Duration(milliseconds: 1));
      expect(rolling(tester), isFalse);

      await change(flash: true);
      final soft = CntColors.dark.positiveSoft;
      expect(tester.renderObject(paint()), paints..rrect(color: soft));
      await tester.pump(motion.base);
      final share =
          motion.base.inMicroseconds / motion.deliberate.inMicroseconds;
      expect(
        tester.renderObject(paint()),
        paints
          ..rrect(
            color: Color.lerp(
              soft,
              soft.withAlpha(0),
              CntMotion.exit.transform(share),
            ),
          )
          // O algarismo já parou no lugar.
          ..paragraph(offset: Offset.zero)
          ..paragraph(offset: Offset.zero),
      );
      await tester.pump(motion.deliberate - motion.base);
      expect(rolling(tester), isTrue);
      await tester.pump(const Duration(milliseconds: 1));
      expect(rolling(tester), isFalse);
      expect(tester.renderObject(paint()), isNot(paints..rrect()));
    });

    testWidgets('Troca direta com movimento reduzido e em aba escondida', (
      tester,
    ) async {
      for (final (still, ticking) in [(true, true), (false, false)]) {
        await tester.pumpWidget(
          app(number(1, flash: true), still: still, ticking: ticking),
        );
        await tester.pumpWidget(
          app(number(2, flash: true), still: still, ticking: ticking),
        );
        expect(rolling(tester), isFalse);
        await tester.pumpWidget(app(number(2, flash: true), still: still));
        await tester.pump();
        expect(rolling(tester), isFalse);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });
}
