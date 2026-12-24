import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';

import 'package:comprei_no_topo_app/features/dividends/presentation/pages/ledger_panel.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class Delayed extends Fake implements Dio {
  final calls = <Completer<Response<LedgerData>>>[];
  @override
  Future<Response<T>> get<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) {
    final c = Completer<Response<LedgerData>>();
    calls.add(c);
    return c.future as Future<Response<T>>;
  }

  void finish(int index, String id) {
    calls[index].complete(
      Response(
        requestOptions: RequestOptions(),
        data: {
          'queryId': id,
          'revision': 1,
          'complete': true,
          'knownCount': 1,
          'knownAmountBrl': 1.23,
          'months': [],
          'rows': [
            {'instrument': id, 'amountBrl': 1.23, 'type': 'Dividendo'},
          ],
          'nextCursor': 'next',
        },
      ),
    );
  }
}

void main() {
  for (final width in [360, 390, 1200, 1440]) {
    for (final dark in [true, false]) {
      testWidgets('Limpeza, atraso e revisão $width $dark', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(
          width.toDouble(),
          width < 600 ? 844 : 900,
        );
        addTearDown(tester.view.reset);
        final api = Delayed();
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: LedgerPanel(
                  dio: api,
                  initialView: 'transactions',
                  masked: false,
                ),
              ),
            ),
          ),
        );
        expect(find.byType(TextField), findsNothing);
        await tester.tap(find.text('Consultar histórico'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byTooltip('Limpar busca'), findsNothing);
        await tester.enterText(find.byType(TextField).first, 'ABC');
        await tester.pump(const Duration(milliseconds: 350));
        await tester.tap(find.byTooltip('Limpar busca'));
        await tester.pump(const Duration(milliseconds: 350));
        api.finish(2, 'ATUAL');
        api.finish(1, 'VELHA');
        api.finish(0, 'INICIAL');
        await tester.pumpAndSettle();
        expect(find.textContaining('ATUAL'), findsOneWidget);
        await tester.tap(find.text('Filtros'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).at(1), '2025-01-01');
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Redefinir'));
        await tester.tap(find.text('Redefinir'));
        await tester.pumpAndSettle();
        expect(find.text('2025-01-01'), findsNothing);
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        expect(api.calls, hasLength(3));
        expect(find.textContaining('VELHA'), findsNothing);
        await tester.ensureVisible(find.byTooltip('Próxima'));
        await tester.tap(find.byTooltip('Próxima'));
        api.finish(3, 'OUTRA');
        await tester.pumpAndSettle();
        expect(find.text('Reiniciar'), findsOneWidget);
        expect(find.textContaining('ATUAL'), findsNothing);
      });
    }
  }
  test('CSV preserva revisão e neutraliza fórmula', () {
    expect(
      ledgerCsv({
        'revision': 7,
        'queryId': 'abc',
        'rows': [
          {'instrument': '=FOO'},
        ],
      }),
      contains("'=FOO"),
    );
  });
}
