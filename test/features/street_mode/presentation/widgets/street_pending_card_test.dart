import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_pending_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../street_fixture.dart';

void main() {
  final at = DateTime.utc(2027, 1, 1, 12);
  final disable = StreetRequest.disable(at: at);

  /// A hora do servidor, sem relação com o relógio do aparelho.
  DateTime? server;
  final taps = <String>[];

  setUp(taps.clear);

  Future<void> show(
    WidgetTester tester,
    StreetRequest request, {
    String? networkLabel,
    bool busy = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: CntTheme.dark(),
      home: Scaffold(
        body: StreetPendingCard(
          request: request,
          networkLabel: networkLabel,
          busy: busy,
          phase: () => server == null ? null : request.phaseAt(server!),
          remaining: () =>
              server == null ? null : request.remainingAt(server!),
          onCancel: () => taps.add('cancelar'),
          onConfirm: () => taps.add('confirmar'),
          onRetry: () => taps.add('ler'),
        ),
      ),
    ),
  );

  testWidgets('conta o tempo e só oferece Confirmar quando pronto', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    server = at.add(const Duration(minutes: 17, seconds: 50));
    await show(tester, disable);
    expect(find.text('Desligar o modo rua'), findsOneWidget);
    expect(find.text('Pronto em 42:10'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('43 minutos')), findsOneWidget);
    expect(find.text('Confirmar'), findsNothing);

    server = at.add(const Duration(minutes: 59, seconds: 59));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Pronto em 0:01'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('1 minuto')), findsOneWidget);

    server = at.add(const Duration(hours: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Seu pedido está pronto.'), findsOneWidget);
    await tester.tap(find.text('Confirmar'));
    await tester.tap(find.text('Cancelar'));
    expect(taps, ['confirmar', 'cancelar']);
    semantics.dispose();
  });

  testWidgets('vencido, não pode ser confirmado', (tester) async {
    server = at.add(const Duration(hours: 25));
    await show(tester, disable);
    expect(find.text('O pedido venceu. Peça de novo.'), findsOneWidget);
    expect(find.text('Confirmar'), findsNothing);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('sem a hora do servidor, tenta de novo e não confirma', (
    tester,
  ) async {
    server = null;
    await show(tester, disable);
    expect(find.text('Confirmar'), findsNothing);
    await tester.tap(find.text('Tentar de novo'));
    expect(taps, ['ler']);
  });

  testWidgets('diz o que foi pedido, com o apelido atual da rede', (
    tester,
  ) async {
    server = at;
    await show(
      tester,
      StreetRequest.network(at: at, mark: awayMark, label: 'Trabalho'),
    );
    expect(find.text('Cadastrar a rede Trabalho'), findsOneWidget);
    await show(
      tester,
      StreetRequest.network(
        at: at,
        mark: awayMark,
        label: 'Casa',
        networkId: home.id,
      ),
      networkLabel: 'Apartamento',
    );
    expect(find.text('Incluir um ponto em Apartamento'), findsOneWidget);
  });

  testWidgets('com uma ação em curso, os botões não respondem', (tester) async {
    server = at.add(const Duration(hours: 2));
    await show(tester, disable, busy: true);
    await tester.tap(find.text('Confirmar'));
    await tester.tap(find.text('Cancelar'));
    expect(taps, isEmpty);
  });
}
