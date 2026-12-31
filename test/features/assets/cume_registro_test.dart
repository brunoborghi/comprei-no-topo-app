import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/custom_products_overlay.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/registro.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../support/cnt_app.dart';
import '../../support/cume_widths.dart';

/// Registro e Produtos são camadas, e não páginas: `testCume` mede a margem da
/// página, que aqui fica por baixo. Estes testes usam os mesmos casos, abrem a
/// camada como o app abre e medem a própria camada.
void main() {
  Future<void> open(
    WidgetTester tester,
    RegistroLayer layer,
    CumeCase at, {
    RegistroRead read = RegistroRead.ready,
    double height = 1000,
  }) async {
    tester.view
      ..physicalSize = Size(at.width, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await privacy.setMasked(at.masked);
    late BuildContext page;
    await tester.pumpWidget(
      InheritedProvider.value(
        value: privacy,
        child: RegistroFixture(
          read: read,
          child: MaterialApp(
            theme: at.dark ? CntTheme.dark() : CntTheme.light(),
            builder: (context, app) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(at.scale),
                disableAnimations: true,
              ),
              child: app!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  page = context;
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        ),
      ),
    );
    unawaited(layer.open(page));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  List<String> wideProse(WidgetTester tester) => [
    for (final element in find.byType(RichText).evaluate())
      if (element.renderObject case final RenderParagraph text
          when text.hasSize &&
              text.text.toPlainText().length >= 80 &&
              text.textSize.width > CntSize.readingMax)
        text.text.toPlainText(),
  ];

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate((w) => w is CntFieldWell && w.label == label),
    matching: find.byType(TextField),
  );
  bool focused(WidgetTester tester, String label) => tester
      .widget<EditableText>(
        find.descendant(of: field(label), matching: find.byType(EditableText)),
      )
      .focusNode
      .hasFocus;

  const phone = (width: 390.0, scale: 1.0, dark: true, masked: false);
  const desktop = (width: 1200.0, scale: 1.0, dark: true, masked: false);

  for (final layer in RegistroLayer.values) {
    for (final at in cumeCases) {
      testWidgets('${layer.name} · ${at.width.toInt()}, texto ${at.scale}, '
          '${at.dark ? 'escuro' : 'claro'}${at.masked ? ', ocultos' : ''}', (
        tester,
      ) async {
        await open(tester, layer, at);
        expect(tester.takeException(), isNull, reason: 'Sem estouro');
        expect(wideProse(tester), isEmpty);
        final products = layer == RegistroLayer.products;
        final box = tester.getRect(
          find.byType(products ? CustomProductsOverlay : QuickComposerSheet),
        );
        if (at.width < CntBreakpoint.tablet.min) {
          // Folha: de lado a lado, presa embaixo.
          expect(box.center.dx, closeTo(at.width / 2, 1));
          const edge = CntSpace.x4 + CntStroke.hairline;
          expect(box.width, greaterThanOrEqualTo(at.width - 2 * edge));
        } else if (products) {
          // Painel: à direita e nunca mais largo que o teto.
          expect(box.right, closeTo(at.width - CntSpace.x6, 1));
          expect(box.width, lessThanOrEqualTo(CntSize.drawerMax));
        } else {
          // Diálogo: no centro, sem esticar com a janela.
          expect(box.center.dx, closeTo(at.width / 2, 1));
          expect(box.width, lessThan(CntSize.drawerMax));
          expect(box.height, lessThanOrEqualTo(780));
        }
      });
    }
  }

  for (final layer in RegistroLayer.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('${layer.name} em 320 com o teclado aberto, texto $scale', (
        tester,
      ) async {
        await open(tester, layer, (
          width: 320,
          scale: scale,
          dark: false,
          masked: false,
        ), height: 640);
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        final action = find.descendant(
          of: find.byType(CntActionBar),
          matching: find.text(switch (layer) {
            RegistroLayer.purchase => 'Registrar compra',
            RegistroLayer.sale => 'Revisar venda',
            RegistroLayer.pension => 'Registrar aporte',
            RegistroLayer.products => 'Salvar produto',
          }),
        );
        await tester.ensureVisible(action);
        await tester.pump(const Duration(seconds: 1));
        expect(action.hitTestable(), findsOneWidget);
        expect(tester.getRect(action).bottom, lessThanOrEqualTo(640 - 280));
      });
    }
  }

  for (final layer in RegistroLayer.values) {
    testWidgets('${layer.name}: alvos de 44 e com nome', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, layer, phone);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }

  group('Produtos sem código', () {
    const empty = 'Nenhum produto cadastrado';
    final failure = find.text('Não foi possível carregar os produtos');

    testWidgets('falha não se passa por lista vazia e tenta de novo', (
      tester,
    ) async {
      await open(
        tester,
        RegistroLayer.products,
        phone,
        read: RegistroRead.failure,
      );
      expect(failure, findsOneWidget);
      expect(find.text(empty), findsNothing);
      final retry = find.text('Tentar de novo');
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pump();
      expect(failure, findsNothing);
      expect(find.text(empty), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('PREV-DEMO'), findsOneWidget);
    });

    testWidgets('vazio, carregando e dado antigo são distintos', (
      tester,
    ) async {
      await open(
        tester,
        RegistroLayer.products,
        desktop,
        read: RegistroRead.empty,
      );
      expect(find.text(empty), findsOneWidget);
      expect(find.byType(CntLoadFailure), findsNothing);
      await tester.pumpWidget(const SizedBox());

      await open(
        tester,
        RegistroLayer.products,
        desktop,
        read: RegistroRead.loading,
      );
      expect(find.text(empty), findsNothing);
      expect(find.byType(CntLoadFailure), findsNothing);
      await tester.pumpWidget(const SizedBox());

      await open(
        tester,
        RegistroLayer.products,
        desktop,
        read: RegistroRead.stale,
      );
      expect(
        find.textContaining('Falha ao atualizar os produtos'),
        findsOneWidget,
      );
      expect(find.textContaining('PREV-DEMO'), findsOneWidget);
    });

    testWidgets('salvar sem nome leva ao campo, e a espera diz o que faz', (
      tester,
    ) async {
      await open(tester, RegistroLayer.products, desktop);
      const error = 'Informe um nome com pelo menos 2 caracteres.';
      Future<void> save() async {
        await tester.ensureVisible(find.text('Salvar produto'));
        await tester.tap(find.text('Salvar produto'));
        await tester.pump();
      }

      expect(find.text(error), findsNothing);
      await save();
      expect(find.text(error), findsOneWidget);
      expect(focused(tester, 'Nome do produto'), isTrue);
      await tester.enterText(field('Nome do produto'), 'Fundo novo');
      await tester.pump();
      expect(find.text(error), findsNothing);

      await tester.enterText(field('Taxa'), '501');
      await tester.pump();
      const rate = 'Informe uma taxa entre 0 e 500.';
      expect(find.text(rate), findsNothing, reason: 'Ainda digitando');
      await save();
      expect(find.text(rate), findsOneWidget);
      expect(focused(tester, 'Taxa'), isTrue);
      await tester.enterText(field('Taxa'), '6,125');
      await tester.pump();
      await save();
      expect(find.text('Salvando…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('PREV-FUND'), findsOneWidget);
    });
  });

  group('Registro', () {
    testWidgets('valida ao sair do campo, e não enquanto digita', (
      tester,
    ) async {
      await open(tester, RegistroLayer.purchase, desktop);
      const error = 'Informe uma quantidade maior que zero.';
      await tester.enterText(field('Quantidade'), '0');
      await tester.pump();
      expect(find.text(error), findsNothing);
      await tester.showKeyboard(field('Preço unitário'));
      await tester.pump();
      expect(find.text(error), findsOneWidget);
      await tester.enterText(field('Quantidade'), '5');
      await tester.pump();
      expect(find.text(error), findsNothing);
    });

    testWidgets('sem data, o foco vai para a data', (tester) async {
      await open(tester, RegistroLayer.purchase, desktop);
      await tester.enterText(field('Quantidade'), '2');
      await tester.enterText(field('Preço unitário'), '10');
      await tester.enterText(field('Data'), '');
      await tester.showKeyboard(field('Quantidade'));
      await tester.pump();
      await tester.tap(find.text('Registrar compra').last);
      await tester.pump();
      expect(find.text('Informe a data.'), findsOneWidget);
      expect(focused(tester, 'Data'), isTrue);
    });

    testWidgets('a data também é digitada no campo', (tester) async {
      await open(tester, RegistroLayer.purchase, desktop);
      await tester.enterText(field('Data'), '');
      await tester.pump();
      DateTime? value() =>
          tester.widget<CntDateField>(find.byType(CntDateField)).value;
      expect(value(), isNull);
      await tester.enterText(field('Data'), '12032026');
      await tester.pump();
      expect(find.text('12/03/2026'), findsOneWidget);
      expect(value(), DateTime(2026, 3, 12));
    });

    testWidgets('a espera ganha uma frase depois de 4 s', (tester) async {
      await open(
        tester,
        RegistroLayer.purchase,
        desktop,
        read: RegistroRead.recording,
      );
      const phrase = 'Gravando o registro na carteira…';
      expect(find.text('Registrando…'), findsOneWidget);
      expect(find.text(phrase), findsNothing);
      await tester.pump(CntActionBar.slowAfter);
      expect(find.text(phrase), findsOneWidget);
    });

    testWidgets('carteira carregando não é falha', (tester) async {
      await open(
        tester,
        RegistroLayer.purchase,
        desktop,
        read: RegistroRead.loading,
      );
      expect(find.textContaining('Atualizando a carteira.'), findsOneWidget);
      expect(find.text('Atualizar extrato'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await open(
        tester,
        RegistroLayer.purchase,
        desktop,
        read: RegistroRead.failure,
      );
      expect(find.text('Atualizar extrato'), findsOneWidget);
    });

    testWidgets('a taxa do produto é um campo de percentual', (tester) async {
      await open(tester, RegistroLayer.pension, desktop);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is CntNumberField &&
              w.label == 'Taxa' &&
              w.kind == CntNumberKind.percent,
        ),
        findsOneWidget,
      );
    });
  });
}
