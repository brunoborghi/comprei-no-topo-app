import 'dart:convert';

import 'package:comprei_no_topo_app/features/explore_fire_tax/data/repositories/dio_tax_report_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_data.dart';
import 'package:dio/dio.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';

export 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_data.dart';

TaxReportBloc taxBloc(
  Future<TaxData> Function(RequestOptions) respond, {
  bool Function()? active,
  String? owner = 'test-a',
  Stream<void>? sessionEnded,
}) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (request, handler) async {
        try {
          final data = await respond(request);
          handler.resolve(
            Response(requestOptions: request, statusCode: 200, data: data),
          );
        } on DioException catch (error) {
          handler.reject(error);
        } catch (error) {
          handler.reject(DioException(requestOptions: request, error: error));
          rethrow;
        }
      },
    ),
  );
  return TaxReportBloc(
    QueryTaxReport(
      DioTaxReportRepository(
        dio,
        ownerId: owner,
        generation: 17,
        active: active ?? () => true,
      ),
    ),
    sessionEnded: sessionEnded,
  );
}

Future<TaxReportState> requestTax(TaxReportBloc bloc, TaxQuery event) {
  final next = bloc.stream.firstWhere(
    (state) => !state.refreshing && (state.report != null || state.failed),
  );
  bloc.add(event);
  return next.timeout(const Duration(seconds: 5));
}

TaxReportBloc taxResponse() => taxBloc(
  (request) async =>
      taxPayload(request.queryParameters['year'] as int? ?? 2025),
);

TaxData taxPayload([int year = 2025]) => {
  'year': year,
  'exercise': year + 1,
  'years': {2025, 2024, year}.toList(),
  'revision': 7,
  'asOf': '$year-12-31',
  'version': 'teste',
  'reconciliationTemplate': jsonEncode({
    'year': year,
    'revision': 7,
    'entries': <Object?>[],
  }),
  'notice': 'Revisão necessária',
  'sections': [
    for (final title in ['Renda variável', 'Bens e Direitos', 'Rendimentos'])
      {
        'title': title,
        'empty': 'Sem vendas',
        'rows': title == 'Bens e Direitos'
            ? [
                {
                  'title': 'CDB A',
                  'detail': 'Conferir informe',
                  'copy': 'Referência enviada pela API',
                },
              ]
            : <Object?>[],
        'csv': 'arquivo',
      },
  ],
};
