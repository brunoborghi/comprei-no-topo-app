import 'dart:async';

import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/features/dividends/data/models/ledger_page_model.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/ledger_csv.dart';
import 'package:comprei_no_topo_app/features/dividends/data/repositories/dio_ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/query_ledger.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/repositories/ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';

import 'package:comprei_no_topo_app/features/dividends/presentation/pages/ledger_panel.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

typedef LedgerData = Map<String, dynamic>;

class _Files implements LedgerFile {
  int writes = 0;
  @override
  Future<Result<void>> save(String filename, String csv) async {
    writes++;
    return const Success(null);
  }
}

class Delayed extends Fake implements Dio {
  final files = _Files();
  LedgerBloc createBloc({bool masked = false}) => LedgerBloc(
    QueryLedger(
      DioLedgerRepository(
        this,
        ownerId: 'a',
        generation: 3,
        active: () => true,
      ),
    ),
    files,
    masked: () => masked,
    privacyChanges: const Stream.empty(),
  );
  final tokens = <CancelToken?>[];
  final params = <Map<String, dynamic>>[];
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
    expect(options?.extra?['expectedOwnerId'], 'a');
    expect(options?.extra?['sessionGeneration'], 3);
    tokens.add(cancelToken);
    final c = Completer<Response<LedgerData>>();
    params.add({...?queryParameters});
    calls.add(c);
    return c.future as Future<Response<T>>;
  }

  void finish(int index, String id, {bool full = false}) {
    calls[index].complete(
      Response(
        requestOptions: RequestOptions(),
        data: {
          'queryId': id,
          'revision': 1,
          'complete': true,
          'currency': 'BRL',
          'totalCount': full ? 1 : 2,
          'unpriced': 0,
          'knownCount': full ? 1 : 2,
          'knownAmountBrl': 1.23,
          'months': <Object?>[],
          'rows': [
            {
              'id': 'r1',
              'date': '2025-01-02',
              'source': 'manual',
              'status': 'Pago',
              'assetClass': 'FIIs',
              'instrument': id,
              'amountBrl': 1.23,
              'type': 'Dividendo',
            },
          ],
          if (!full) 'nextCursor': 'next',
        },
      ),
    );
  }
}

void main() {
  for (final width in [360, 390, 768, 1200, 1440]) {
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
                  createBloc: () => api.createBloc(masked: false),
                  initialView: LedgerView.transactions,
                ),
              ),
            ),
          ),
        );
        expect(find.byType(TextField), findsNothing);
        await tester.tap(find.text('Histórico e exportação'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byTooltip('Limpar busca'), findsNothing);
        await tester.enterText(find.byType(TextField).first, 'ABC');
        await tester.pump(const Duration(milliseconds: 350));
        await tester.tap(find.byTooltip('Limpar busca'));
        await tester.pump(const Duration(milliseconds: 350));
        // restartable awaits subscription.cancel() outside the fake timer zone.
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        expect(api.params.map((q) => q['q']), [null, 'ABC', null]);
        expect(api.tokens.map((token) => token?.isCancelled), [
          true,
          true,
          false,
        ]);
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
        await tester.ensureVisible(find.byTooltip('Próxima página'));
        await tester.tap(find.byTooltip('Próxima página'));
        await tester.pump();
        api.finish(3, 'OUTRA');
        await tester.pumpAndSettle();
        expect(find.text('Tentar de novo'), findsOneWidget);
        expect(find.textContaining('ATUAL'), findsNothing);
      });
    }
  }
  for (final width in [360.0, 1200.0]) {
    testWidgets(
      'Datas brasileiras, calendário, contexto e privacidade $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 900);
        addTearDown(tester.view.reset);
        final api = Delayed();
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: LedgerPanel(
                createBloc: () => api.createBloc(masked: true),
                initialView: LedgerView.transactions,
                year: 2024,
                month: 2,
                instrument: 'ABCD4',
              ),
            ),
          ),
        );
        Future<void> click(Finder finder) async {
          await tester.ensureVisible(finder);
          await tester.pumpAndSettle();
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        Future<void> open(String label) async {
          await tester.ensureVisible(find.text(label));
          await tester.tap(find.text(label));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          api.finish(api.calls.length - 1, label);
          await tester.pumpAndSettle();
        }

        await open('Histórico e exportação');
        expect(api.params.last['from'], '2024-02-01');
        expect(api.params.last['to'], '2024-02-29');
        expect(api.params.last['instrument'], 'ABCD4');
        expect(find.textContaining('CSV indisponível'), findsOneWidget);
        expect(
          find.byType(BottomSheet),
          width < 768 ? findsOneWidget : findsNothing,
        );
        await click(find.text('Filtros'));
        final from = find.byType(TextField).at(1);
        await tester.enterText(from, '31/02/2024');
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<CntButton>(
                find.widgetWithText(CntButton, 'Aplicar filtros'),
              )
              .onPressed,
          isNull,
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        expect(find.textContaining('Use uma data válida'), findsOneWidget);
        await tester.enterText(from, '01032024');
        await tester.pumpAndSettle();
        expect(
          find.text('Escolha uma data igual ou posterior à inicial.'),
          findsOneWidget,
        );
        expect(
          tester
              .widget<CntButton>(
                find.widgetWithText(CntButton, 'Aplicar filtros'),
              )
              .onPressed,
          isNull,
        );
        expect(api.calls, hasLength(1));
        await tester.enterText(from, '12022024');
        await tester.pumpAndSettle();
        await click(find.byTooltip('Abrir calendário de De'));
        expect(find.byType(CalendarDatePicker), findsOneWidget);
        await click(find.text('Selecionar'));
        await open('Aplicar filtros');
        expect(api.params.last['from'], '2024-02-12');
        expect(find.textContaining('12/02/2024'), findsOneWidget);
        await open('Renda');
        expect(api.params.last['from'], '2024-02-12');
        expect(api.params.last['status'], 'Pago');
        await open('Movimentos');
        expect(api.params.last.containsKey('status'), isFalse);
        expect(api.params.last['instrument'], 'ABCD4');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await open('Histórico e exportação');
        expect(api.params.last['from'], '2024-02-12');
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Histórico parcial sem cotação não trata valor ausente como zero',
    (tester) async {
      final api = Delayed();
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: LedgerPanel(
              createBloc: () => api.createBloc(masked: false),
              initialView: LedgerView.income,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Histórico e exportação'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      api.calls.single.complete(
        Response(
          requestOptions: RequestOptions(),
          data: {
            'queryId': 'incomplete',
            'revision': 1,
            'currency': 'BRL',
            'complete': false,
            'knownCount': 1,
            'knownAmountBrl': 0,
            'unpriced': 1,
            'months': <Object?>[],
            'rows': [
              {
                'id': 'r2',
                'date': '2024-03-01',
                'source': 'manual',
                'status': 'Pago',
                'assetClass': 'FIIs',
                'instrument': 'ABC',
                'type': 'Rendimento',
                'amountBrl': null,
              },
            ],
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Cobertura parcial'), findsOneWidget);
      expect(
        find.textContaining('1 registro sem valor em reais.'),
        findsOneWidget,
      );
      expect(find.text('Sem cobertura'), findsOneWidget);
      expect(find.textContaining('Soma dos valores conhecidos'), findsNothing);
      expect(
        tester
            .widget<CntButton>(
              find.widgetWithText(CntButton, 'Exportar consulta em CSV'),
            )
            .onPressed,
        isNull,
      );
    },
  );

  testWidgets('Teclado, resultado vazio e reinício após 409', (tester) async {
    final api = Delayed();
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: LedgerPanel(
            createBloc: api.createBloc,
            initialView: LedgerView.rights,
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(api.params.single['view'], 'rights');
    api.calls.first.completeError(
      DioException.badResponse(
        statusCode: 409,
        requestOptions: RequestOptions(),
        response: Response<LedgerData>(
          requestOptions: RequestOptions(),
          statusCode: 409,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();
    expect(api.calls, hasLength(2));
    api.calls.last.complete(
      Response(
        requestOptions: RequestOptions(),
        data: {
          'currency': 'BRL',
          'queryId': 'empty',
          'revision': 1,
          'complete': true,
          'knownAmountBrl': 0,
          'knownCount': 0,
          'totalCount': 0,
          'unpriced': 0,
          'months': <Object?>[],
          'rows': <Object?>[],
        },
      ),
    );
    await tester.pumpAndSettle();
    // Sem filtro nem busca, não há o que limpar.
    expect(find.text('Seu histórico ainda não tem registros'), findsOneWidget);
    expect(find.text('Limpar filtros'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Histórico da carteira'), findsNothing);
  });

  testWidgets(
    'Fechar o painel invalida o arquivo antes de terminar a animação',
    (tester) async {
      final api = Delayed();
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: LedgerPanel(
              createBloc: api.createBloc,
              initialView: LedgerView.transactions,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Histórico e exportação'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      api.finish(0, 'full', full: true);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Exportar consulta em CSV'));
      await tester.tap(find.text('Exportar consulta em CSV'));
      await tester.pump();
      expect(api.params.last['exportQuery'], 'full');
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(api.tokens.last!.isCancelled, isTrue);
      api.finish(1, 'full', full: true);
      await tester.pumpAndSettle();
      expect(api.files.writes, 0);
      expect(tester.takeException(), isNull);
    },
  );

  test('CSV preserva revisão e neutraliza fórmula', () {
    expect(
      ledgerCsv(
        decodeLedgerPage({
          'currency': 'BRL',
          'complete': true,
          'knownCount': 1,
          'unpriced': 0,
          'knownAmountBrl': 0,
          'totalCount': 1,
          'months': [],
          'revision': 7,
          'queryId': 'abc',
          'rows': [
            {
              'id': 'r0',
              'date': '2025-01-01',
              'instrument': '=FOO',
              'assetClass': 'FIIs',
              'source': 'manual',
              'status': 'Pago',
              'type': 'Dividendo',
            },
          ],
        }),
      ),
      contains("'=FOO"),
    );
  });
}
