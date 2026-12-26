import 'dart:async';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/dividends/data/datasources/ledger_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/dividends/data/repositories/ledger_repository_impl.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger_entities.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/repositories/ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/cubit/ledger_cubit.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/ledger_panel.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _NoopFileSaver implements LedgerFileSaver {
  const _NoopFileSaver();

  @override
  Future<Result<void>> saveCsv({
    required String fileName,
    required String csvContent,
  }) async => const Success(null);
}

class Delayed extends Fake implements Dio {
  final params = <Map<String, dynamic>>[];
  final calls = <Completer<Response<Map<String, dynamic>>>>[];

  @override
  Future<Response<T>> get<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) {
    final c = Completer<Response<Map<String, dynamic>>>();
    params.add({...?queryParameters});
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
          'months': <Object?>[],
          'rows': [
            {'instrument': id, 'amountBrl': 1.23, 'type': 'Dividendo'},
          ],
          'nextCursor': 'next',
        },
      ),
    );
  }

  LedgerCubit createCubit() => createLedgerCubit(
    repository: LedgerRepositoryImpl(LedgerRemoteDataSourceImpl(this)),
    fileSaver: const _NoopFileSaver(),
  );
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
                  cubitFactory: api.createCubit,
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
                cubitFactory: api.createCubit,
                initialView: 'transactions',
                masked: true,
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

        await open('Consultar histórico');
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
        expect(find.textContaining('Informe uma data válida'), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Aplicar filtros'),
              )
              .onPressed,
          isNull,
        );
        await tester.enterText(from, '01032024');
        await tester.pumpAndSettle();
        expect(find.textContaining('A data final deve'), findsOneWidget);
        expect(api.calls, hasLength(1));
        await tester.enterText(from, '12022024');
        await tester.pumpAndSettle();
        await click(find.byTooltip('Escolher data inicial'));
        expect(find.byType(CalendarDatePicker), findsOneWidget);
        await click(find.text('Selecionar'));
        await open('Aplicar filtros');
        expect(api.params.last['from'], '2024-02-12');
        expect(find.textContaining('12/02/2024'), findsNWidgets(2));
        await open('Renda');
        expect(api.params.last['from'], '2024-02-12');
        expect(api.params.last['status'], 'Pago');
        await open('Movimentos');
        expect(api.params.last.containsKey('status'), isFalse);
        expect(api.params.last['instrument'], 'ABCD4');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await open('Consultar histórico');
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
              cubitFactory: api.createCubit,
              initialView: 'income',
              masked: false,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Consultar histórico'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      api.calls.single.complete(
        Response(
          requestOptions: RequestOptions(),
          data: {
            'queryId': 'incomplete',
            'complete': false,
            'knownCount': 1,
            'knownAmountBrl': 0,
            'unpriced': 1,
            'months': <Object?>[],
            'rows': [
              {'instrument': 'ABC', 'type': 'Rendimento', 'amountBrl': null},
            ],
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Cobertura parcial'), findsOneWidget);
      expect(find.text('1 registro sem valor em reais.'), findsOneWidget);
      expect(find.textContaining('Soma dos valores conhecidos'), findsNothing);
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, 'Exportar consulta em CSV'),
            )
            .onPressed,
        isNull,
      );
    },
  );

  test('CSV preserva revisão e neutraliza fórmula', () {
    expect(
      buildLedgerCsv(
        const LedgerPageEntity(
          revision: 7,
          queryId: 'abc',
          complete: true,
          knownCount: 1,
          rows: [LedgerRowEntity(instrument: '=FOO')],
        ),
      ),
      contains("'=FOO"),
    );
  });
}
