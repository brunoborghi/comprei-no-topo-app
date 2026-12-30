import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_quote_tile.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  testWidgets('Cotação é pública e vira um só botão', (tester) async {
    final semantics = tester.ensureSemantics();
    await privacy.setMasked(true);
    var taps = 0;
    for (final tile in [
      CntQuoteTile(
        label: 'PETR4',
        price: 38.42,
        change: 1.24,
        onTap: () => taps++,
      ),
      CntQuoteTile.row(
        label: 'PETR4',
        price: 38.42,
        change: 1.24,
        onTap: () => taps++,
      ),
    ]) {
      await tester.pumpWidget(cntApp(tile, privacy: privacy));
      expect(find.text(CntFormat.brl(38.42)), findsOneWidget);
      expect(
        tester.getSemantics(find.text('PETR4')),
        isSemantics(
          label: 'PETR4\n${CntFormat.brl(38.42)}\nAlta de 1,24 por cento',
          isButton: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.text('PETR4'));
    }
    expect(taps, 2);
    semantics.dispose();
  });

  testWidgets('Sem dado, anterior e carregando não mostram variação', (
    tester,
  ) async {
    Future<void> show({
      double? price,
      bool previous = false,
      bool loading = false,
    }) => tester.pumpWidget(
      cntApp(
        CntQuoteTile(
          label: 'PETR4',
          price: price,
          change: 1,
          previous: previous,
          loading: loading,
        ),
        privacy: privacy,
        still: true,
      ),
    );
    await show();
    expect(find.text('Indisponível'), findsOneWidget);
    expect(find.byType(CntDelta), findsNothing);
    await show(price: 38, previous: true);
    expect(find.text('Anterior'), findsOneWidget);
    expect(find.byType(CntRollingNumber), findsOneWidget);
    expect(find.byType(CntDelta), findsNothing);
    await show(price: 38, loading: true);
    expect(find.bySemanticsLabel('Carregando PETR4'), findsOneWidget);
    expect(find.byType(CntDelta), findsNothing);
  });

  testWidgets('Cartão na largura mínima e ficha com alvo de 44', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        cntApp(
          CntQuoteTile(
            label: 'PETR4',
            name: 'Petróleo Brasileiro S.A. Preferencial',
            price: 1234567.89,
            change: -12.34,
            sparkline: const ColoredBox(color: Colors.blue),
            freshness: const CntFreshness.stale('14:02'),
          ),
          privacy: privacy,
          width: CntQuoteTile.minWidth,
          scale: scale,
          theme: CntTheme.light(highContrast: true),
        ),
      );
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(
      cntApp(
        CntQuoteTile.chip(label: 'PETR4', change: 1, onTap: () {}),
        privacy: privacy,
      ),
    );
    expect(tester.getSize(find.byType(CntQuoteTile)).height, 44);
  });

  testWidgets('Na linha, o preço longo não encolhe e o nome cede', (
    tester,
  ) async {
    const name = 'Um nome de empresa comprido o bastante para faltar espaço';
    for (final (price, format) in [
      (38.42, CntFormat.brl),
      (523480.0, CntFormat.brl),
      (742150.25, CntFormat.usd),
      (131420.55, (double value) => '${CntFormat.decimal(value)} pts'),
    ]) {
      // A lista ao lado do gráfico, nos seus dois limites, e a janela de 390.
      for (final width in [320.0, 358.0, 392.0]) {
        await tester.pumpWidget(
          cntApp(
            CntQuoteTile.row(
              label: 'BRK.A',
              name: name,
              price: price,
              format: format,
              change: -12.34,
              sparkline: const ColoredBox(color: Colors.blue),
              onTap: () {},
            ),
            privacy: privacy,
            width: width,
          ),
        );
        final reason = '${format(price)} em $width';
        expect(tester.takeException(), isNull, reason: reason);
        final text = find.text(format(price));
        final t = tester.element(text).cntText;
        expect(tester.widget<Text>(text).textSpan!.style!.fontSize, 20);
        expect(t.kpiSm.fontSize, 20);
        // O retângulo na tela traz a escala do `FittedBox`.
        expect(
          tester.getRect(text).size,
          within<Size>(
            distance: .01,
            from: tester.renderObject<RenderBox>(text).size,
          ),
          reason: reason,
        );
        final row = tester.getRect(find.byType(CntQuoteTile));
        expect(
          tester.getRect(text).right,
          moreOrLessEquals(row.right - CntSpace.x3, epsilon: .5),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(name), matching: find.byType(RichText)),
        );
        expect(paragraph.didExceedMaxLines, isTrue, reason: reason);
        expect(
          tester.getRect(find.text('BRK.A')).width,
          greaterThan(30),
          reason: 'O código continua à vista',
        );
      }
    }
  });

  testWidgets('O ponto ao vivo faz uma onda por atualização', (tester) async {
    Widget live(int revision, {bool still = false}) => cntApp(
      CntFreshness.live(revision: revision),
      privacy: privacy,
      still: still,
    );
    await tester.pumpWidget(live(1));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(live(2));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpAndSettle();
    await tester.pumpWidget(live(2, still: true));
    await tester.pumpWidget(live(3, still: true));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  test('Há quanto tempo', () {
    final now = DateTime(2026, 12, 28, 15, 30);
    for (final (at, text) in [
      (DateTime(2026, 12, 28, 15, 31), 'Agora'),
      (DateTime(2026, 12, 28, 15, 29, 30), 'Agora'),
      (DateTime(2026, 12, 28, 15, 27), 'Há 3 min'),
      (DateTime(2026, 12, 28, 14, 2), 'Hoje às 14:02'),
      (DateTime(2026, 12, 27, 18), 'Cotação de ontem'),
      (DateTime(2026, 12, 26, 18), 'Fechamento de 26/12'),
    ]) {
      expect(CntFormat.quoteAge(at, now: now), text);
    }
  });
}
