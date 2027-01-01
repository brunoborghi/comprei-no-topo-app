import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  testWidgets('O aviso lê tipo e texto, sem título inventado', (tester) async {
    final semantics = tester.ensureSemantics();
    var closed = 0;
    await tester.pumpWidget(
      cntApp(
        CntNotice(
          type: CntNoticeType.error,
          title: 'Proventos',
          message: 'Tente em alguns minutos.',
          onClose: () => closed++,
        ),
        privacy: privacy,
      ),
    );
    expect(find.text('Erro'), findsNothing);
    expect(
      tester.getSemantics(find.byType(CntNotice)),
      isSemantics(
        label: 'Erro\nProventos\nTente em alguns minutos.',
        isLiveRegion: true,
      ),
    );
    await tester.tap(find.byTooltip('Fechar'));
    expect(closed, 1);
    semantics.dispose();
  });

  testWidgets('O texto do aviso só quebra quando a linha acaba', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(2560, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final message = 'Uma frase comprida que explica a tela. ' * 5;
    await tester.pumpWidget(
      cntApp(
        CntNotice(type: CntNoticeType.info, message: message),
        privacy: privacy,
        width: 2400,
      ),
    );
    final text = tester.renderObject<RenderParagraph>(find.text(message));
    expect(text.size.width, greaterThan(CntSize.readingMax));
    expect(text.size.height, text.getMaxIntrinsicHeight(double.infinity));
  });

  testWidgets('A faixa conta os outros motivos e vira uma linha no celular', (
    tester,
  ) async {
    for (final (others, text) in [
      (0, 'Dois ativos sem preço'),
      (1, 'Dois ativos sem preço, e mais 1 pendência'),
      (2, 'Dois ativos sem preço, e mais 2 pendências'),
    ]) {
      for (final width in [600.0, 340.0]) {
        var taps = 0;
        await tester.pumpWidget(
          cntApp(
            CntBanner(
              message: 'Dois ativos sem preço',
              others: others,
              onAction: () => taps++,
            ),
            privacy: privacy,
            width: width,
          ),
        );
        final message = tester.getRect(find.text(text));
        if (width == 600) {
          final action = tester.getRect(find.text('Conferir'));
          expect(action.left, greaterThan(message.right));
          await tester.tap(find.text('Conferir'));
        } else {
          // Sem botão: a faixa inteira leva à ação e diz isso a quem ouve.
          expect(find.text('Conferir'), findsNothing);
          final banner = tester.getSize(find.byType(CntBanner));
          expect(banner.height, greaterThanOrEqualTo(CntSize.touch));
          expect(banner.height, lessThan(72));
          expect(
            find.bySemanticsLabel('Atenção: $text. Conferir'),
            findsOneWidget,
          );
          await tester.tap(find.text(text));
        }
        expect(taps, 1);
      }
    }
  });

  group('Aviso flutuante', () {
    late BuildContext inner;
    Future<void> open(WidgetTester tester, {double width = 1200}) async {
      tester.view.physicalSize = Size(width, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.withDensity(
            CntTheme.dark(),
            compact: false,
            viewportWidth: width,
          ),
          home: Scaffold(
            bottomNavigationBar: const SizedBox(height: 64),
            body: Builder(
              builder: (context) {
                inner = context;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
    }

    void show(String text, {SnackBarAction? action}) =>
        ScaffoldMessenger.of(inner)
            .showSnackBar(cntSnackBar(text, action: action));

    Finder surface(String text) => find
        .ancestor(of: find.text(text), matching: find.byType(DecoratedBox))
        .first;

    testWidgets('Fica no canto, com até 420, ou acima da barra', (
      tester,
    ) async {
      await open(tester);
      show('Salvo.');
      await tester.pumpAndSettle();
      expect(tester.getRect(surface('Salvo.')).left, 24);
      expect(tester.getSize(surface('Salvo.')).width, 420);
      await open(tester, width: 390);
      show('Salvo no celular.');
      await tester.pumpAndSettle();
      final phone = tester.getRect(surface('Salvo no celular.'));
      expect((phone.left, phone.right, phone.bottom), (16, 374, 700 - 64 - 16));
    });

    testWidgets('O novo toma o lugar do que está na tela', (tester) async {
      await open(tester);
      for (final text in ['Um', 'Dois', 'Três']) {
        show(text);
      }
      await tester.pumpAndSettle();
      expect(find.text('Um'), findsNothing);
      expect(find.text('Dois'), findsNothing);
      expect(find.text('Três'), findsOneWidget);
    });

    testWidgets('Dura 5 s, ou 8 s com ação', (tester) async {
      await open(tester);
      show('Curto');
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 4500));
      expect(find.text('Curto'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text('Curto'), findsNothing);

      show(
        'Longo',
        action: SnackBarAction(label: 'Desfazer', onPressed: () {}),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 7));
      expect(find.text('Longo'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Longo'), findsNothing);
    });

    testWidgets('Mouse ou foco em cima pausa o tempo', (tester) async {
      await open(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      show('Leia');
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(find.text('Leia')));
      await tester.pump(const Duration(seconds: 20));
      expect(find.text('Leia'), findsOneWidget);
      await mouse.moveTo(Offset.zero);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(const Duration(seconds: 20));
      expect(find.text('Leia'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Leia'), findsNothing);
    });
  });
}
