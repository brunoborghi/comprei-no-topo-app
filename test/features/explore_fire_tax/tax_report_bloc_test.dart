import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tax_response.dart';

const initial = TaxReportRequested(year: 2025, revision: 7);
const scenario = TaxScenario(
  year: 2025,
  month: 1,
  category: 'stock',
  sales: 100,
  cost: 50,
  sellingFees: 1,
  priorLoss: 0,
);
final document = utf8.encode(
  '{"year":2025,"revision":7,"statements":[],"entries":[],"adjustments":[]}',
);

DioException denied(RequestOptions request, int status) => DioException(
  requestOptions: request,
  response: Response(
    requestOptions: request,
    statusCode: status,
    data: {'message': 'conteúdo privado'},
  ),
);

void main() {
  test('Vincula a requisição à geração e publica uma cópia imutável', () async {
    final source = taxPayload();
    final bloc = taxBloc((request) async {
      expect(request.extra['expectedOwnerId'], 'test-a');
      expect(request.extra['sessionGeneration'], 17);
      return source;
    });
    addTearDown(bloc.close);
    final report = (await requestTax(bloc, initial)).report!;
    source['sections'].clear();
    final rows = report.fields['sections'] as List;
    expect(rows, hasLength(3));
    expect(() => (rows.first as Map).clear(), throwsUnsupportedError);
    expect(() => report.years.clear(), throwsUnsupportedError);
    expect(() => report.fields.clear(), throwsUnsupportedError);
  });

  test('Sem titular ou com ano inválido não acessa o transporte', () async {
    var calls = 0;
    for (final owner in [null, 'test-a']) {
      final bloc = taxBloc((_) async {
        calls++;
        return taxPayload();
      }, owner: owner);
      addTearDown(bloc.close);
      final state = await requestTax(
        bloc,
        owner == null ? initial : const TaxReportRequested(year: 1899),
      );
      expect(state.failed, isTrue);
    }
    expect(calls, 0);
  });

  for (final item in <String, TaxData>{
    'ano': taxPayload(2024),
    'exercício': {'exercise': 2027},
    'revisão': {'revision': 8},
    'corte': {'asOf': '2025-02-29'},
    'seções': {'sections': <Object?>[]},
    'modelo': {
      'reconciliationTemplate': taxPayload(2024)['reconciliationTemplate'],
    },
    'arquivo ilegível': {'reconciliationTemplate': '{'},
    'períodos': {
      'asOf': '2025-02-01',
      'assessment': {
        'inputs': <String, Object?>{},
        'choices': <Object?>[],
        'periods': [
          {'month': 1},
        ],
      },
    },
    'ordem': {
      'asOf': '2025-02-01',
      'calendar': [
        {'month': 2},
        {'month': 1},
      ],
    },
  }.entries) {
    test(
      'Divergência de ${item.key} impede exibir um relatório parcial',
      () async {
        final bloc = taxBloc((_) async => {...taxPayload(), ...item.value});
        addTearDown(bloc.close);
        final state = await requestTax(bloc, initial);
        expect(state.report, isNull);
        expect(state.failed, isTrue);
      },
    );
  }

  test(
    'Rejeita documento inválido, de outra base ou acima de 4 MiB antes do POST',
    () async {
      final methods = <String>[];
      final bloc = taxBloc((request) async {
        methods.add(request.method);
        return taxPayload();
      });
      addTearDown(bloc.close);
      for (final file in [
        <int>[255],
        utf8.encode('{}'),
        utf8.encode(utf8.decode(document).replaceFirst('2025', '2024')),
        utf8.encode(utf8.decode(document).replaceFirst(':7', ':8')),
        Uint8List(4194305),
      ]) {
        final basis = (await requestTax(bloc, initial)).report!;
        final error = await requestTax(
          bloc,
          TaxReconciliationRequested(basis, file),
        );
        expect(error.report, isNull);
        expect(
          error.failure?.code,
          file.length > 4194304 ? 'tax_file_too_large' : 'invalid_tax_document',
        );
      }
      expect(methods, everyElement('GET'));
    },
  );

  for (final (status, code) in [
    (400, 'invalid_tax_document'),
    (409, 'tax_conflict'),
    (413, 'tax_file_too_large'),
  ]) {
    test(
      'Conciliação $status limpa o relatório e repetir faz apenas GET',
      () async {
        final methods = <String>[];
        final bloc = taxBloc((request) async {
          methods.add(request.method);
          if (request.method == 'POST') throw denied(request, status);
          return taxPayload(request.queryParameters['year'] as int);
        });
        addTearDown(bloc.close);
        final basis = (await requestTax(bloc, initial)).report!;
        final failed = await requestTax(
          bloc,
          TaxReconciliationRequested(basis, document),
        );
        expect(failed.report, isNull);
        expect(failed.failure?.code, code);
        expect(failed.failure?.message, isNot(contains('privado')));
        expect(
          (await requestTax(bloc, const TaxReportRequested())).report?.year,
          2025,
        );
        expect(methods, ['GET', 'POST', 'GET']);
      },
    );
  }

  test(
    'Troca de ano cancela conciliação e ignora evento de painel anterior',
    () async {
      final started = Completer<CancelToken>();
      final slow = Completer<TaxData>();
      final bloc = taxBloc((request) async {
        if (request.method == 'POST') {
          started.complete(request.cancelToken!);
          return slow.future;
        }
        return taxPayload(request.queryParameters['year'] as int);
      });
      addTearDown(bloc.close);
      final basis = (await requestTax(bloc, initial)).report!;
      bloc.add(TaxReconciliationRequested(basis, document));
      final token = await started.future;
      final next = requestTax(bloc, const TaxReportRequested(year: 2024));
      bloc.add(TaxReconciliationRequested(basis, document));
      expect((await next).report?.year, 2024);
      expect(token.isCancelled, isTrue);
      slow.complete(taxPayload());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.report?.year, 2024);
    },
  );

  test(
    'Ajuste duplicado ou tardio não confirma sucesso em outro ano',
    () async {
      final started = Completer<void>();
      final slow = Completer<TaxData>();
      var writes = 0;
      final bloc = taxBloc((request) async {
        if (request.method == 'PUT') {
          writes++;
          expect(request.data, {
            'year': 2025,
            'revision': 7,
            'inputs': {'version': 1},
          });
          started.complete();
          return slow.future;
        }
        return taxPayload(request.queryParameters['year'] as int);
      });
      addTearDown(bloc.close);
      final basis = (await requestTax(bloc, initial)).report!;
      final changes = {'version': 1};
      final first = bloc.save(basis, changes);
      changes['version'] = 2;
      await started.future;
      expect((await bloc.save(basis, changes)).isErr, isTrue);
      await requestTax(bloc, const TaxReportRequested(year: 2024));
      expect((await first).isErr, isTrue);
      slow.complete(taxPayload());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.report?.year, 2024);
      expect(writes, 1);
    },
  );

  test('Conflito no ajuste mantém edição e não altera a base', () async {
    final bloc = taxBloc((request) async {
      if (request.method == 'PUT') throw denied(request, 409);
      return taxPayload();
    });
    addTearDown(bloc.close);
    final basis = (await requestTax(bloc, initial)).report!;
    final result = await bloc.save(basis, {});
    expect(result.failureOrNull?.code, 'tax_conflict');
    expect(bloc.state.report, same(basis));
  });

  test(
    'Revogação cancela a simulação, apaga dados e invalida comandos',
    () async {
      final ended = StreamController<void>();
      final started = Completer<CancelToken>();
      final slow = Completer<TaxData>();
      var active = true;
      final bloc = taxBloc(
        (request) async {
          if (request.method == 'POST') {
            started.complete(request.cancelToken!);
            return slow.future;
          }
          return taxPayload();
        },
        active: () => active,
        sessionEnded: ended.stream,
      );
      addTearDown(bloc.close);
      addTearDown(ended.close);
      final basis = (await requestTax(bloc, initial)).report!;
      final command = bloc.simulate(basis, scenario);
      final token = await started.future;
      final invalidated = bloc.stream.firstWhere((s) => s.failed);
      active = false;
      ended.add(null);
      expect((await invalidated).report, isNull);
      expect(token.isCancelled, isTrue);
      expect((await command).isErr, isTrue);
      expect((await bloc.save(basis, {})).isErr, isTrue);
      slow.complete({});
    },
  );

  test(
    'Fechar a página conclui o comando pendente sem aguardar o servidor',
    () async {
      final started = Completer<CancelToken>();
      final slow = Completer<TaxData>();
      final bloc = taxBloc((request) async {
        if (request.method == 'GET') return taxPayload();
        started.complete(request.cancelToken!);
        return slow.future;
      });
      final basis = (await requestTax(bloc, initial)).report!;
      final command = bloc.save(basis, {});
      final token = await started.future;
      await bloc.close();
      expect(token.isCancelled, isTrue);
      expect((await command).isErr, isTrue);
      slow.complete(taxPayload());
    },
  );

  /// Um bloc com 2025 aberto. A leitura seguinte espera [next].
  Future<(TaxReportBloc, List<TaxReportState>)> reading(
    Completer<TaxData> next, {
    void Function(RequestOptions)? onSend,
  }) async {
    var first = true;
    final bloc = taxBloc((request) async {
      onSend?.call(request);
      if (!first) return next.future;
      first = false;
      return taxPayload();
    });
    addTearDown(bloc.close);
    await requestTax(bloc, initial);
    final seen = <TaxReportState>[];
    final sub = bloc.stream.listen(seen.add);
    addTearDown(sub.cancel);
    return (bloc, seen);
  }

  test('Consulta do mesmo ano mantém o relatório até a resposta', () async {
    final next = Completer<TaxData>();
    final (bloc, seen) = await reading(next);
    final before = bloc.state.report!;
    bloc.add(const TaxReportRequested(revision: 7));
    await Future<void>.delayed(Duration.zero);
    expect(seen.single.refreshing, isTrue);
    expect(seen.single.report, same(before));
    next.complete(taxPayload());
    final after = await bloc.stream.first;
    expect(after.refreshing, isFalse);
    expect(after.report, isNot(same(before)));
  });

  test('Trocar de ano não mostra o relatório anterior', () async {
    final next = Completer<TaxData>();
    final (bloc, seen) = await reading(next);
    bloc.add(const TaxReportRequested(year: 2024));
    await Future<void>.delayed(Duration.zero);
    expect(seen.single.report, isNull);
    expect(seen.single.refreshing, isFalse);
    expect(seen.single.selectedYear, 2024);
    next.complete(taxPayload(2024));
  });

  test('Durante a atualização, a base anterior não aceita comando', () async {
    final next = Completer<TaxData>();
    final sent = <String>[];
    final (bloc, _) = await reading(
      next,
      onSend: (request) => sent.add(request.method),
    );
    final before = bloc.state.report!;
    bloc.add(const TaxReportRequested(revision: 7));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.isCurrent(before), isFalse);
    expect((await bloc.save(before, {})).isErr, isTrue);
    expect((await bloc.simulate(before, scenario)).isErr, isTrue);
    bloc.add(TaxReconciliationRequested(before, document));
    await Future<void>.delayed(Duration.zero);
    next.complete(taxPayload());
    expect((await bloc.stream.first).report, isNotNull);
    expect(sent, ['GET', 'GET']);
  });

  test('Falha na atualização do mesmo ano não mantém dado antigo', () async {
    var first = true;
    final bloc = taxBloc((request) async {
      if (!first) throw denied(request, 503);
      first = false;
      return taxPayload();
    });
    addTearDown(bloc.close);
    await requestTax(bloc, initial);
    final failed = await requestTax(
      bloc,
      const TaxReportRequested(revision: 7),
    );
    expect(failed.failed, isTrue);
    expect(failed.report, isNull);
    expect(failed.selectedYear, 2025);
    expect(failed.years, [2025, 2024]);
  });
}
