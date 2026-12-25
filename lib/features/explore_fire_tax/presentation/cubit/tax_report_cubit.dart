import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

typedef TaxData = Map<String, dynamic>;
typedef TaxReader = Future<TaxData> Function(int? year);

@injectable
class TaxReportCubit extends Cubit<({TaxData? report, bool failed})> {
  TaxReportCubit(Dio dio)
    : this.withReader(
        (year) async {
          final response = await dio.get<TaxData>(
            '/api/v1/portfolio/tax-report',
            queryParameters: {'year': ?year},
          );
          return response.data!;
        },
        (raw) async => (await dio.post<TaxData>(
          '/api/v1/portfolio/tax-report/reconcile',
          data: raw,
          options: Options(contentType: 'application/json'),
        )).data!,
        (scenario) async => (await dio.post<TaxData>(
          '/api/v1/portfolio/tax-report/scenario',
          data: scenario,
        )).data!,
        (changes) async => (await dio.put<TaxData>(
          '/api/v1/portfolio/tax-report/inputs',
          data: changes,
        )).data!,
      );
  TaxReportCubit.withReader(
    this.read, [
    this.reconcile,
    this.simulate,
    this.writeInputs,
  ]) : super((report: null, failed: false));
  final TaxReader read;
  final Future<TaxData> Function(TaxData)? simulate;
  final Future<TaxData> Function(List<int>)? reconcile;
  final Future<TaxData> Function(TaxData)? writeInputs;
  Future<void> updateInputs(TaxData report, TaxData changes) async {
    if (isClosed || !identical(report, state.report) || writeInputs == null) {
      throw const FormatException('A consulta mudou. Reabra os ajustes.');
    }
    final id = ++_generation;
    try {
      final updated = await writeInputs!({
        'year': report['year'],
        'revision': report['revision'],
        'inputs': changes,
      });
      if (!isClosed && id == _generation && identical(report, state.report)) {
        emit((report: updated, failed: false));
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      if (e.response?.statusCode == 409) {
        throw const FormatException(
          'A carteira ou os ajustes mudaram em outra sessão. Recarregue o ano antes de salvar.',
        );
      }
      if (data is TaxData &&
          data['code'] == 'invalid_tax_inputs' &&
          data['message'] is String) {
        throw FormatException(data['message'] as String);
      }
      throw const FormatException(
        'Não foi possível salvar. Confira os dados e a conexão.',
      );
    }
  }

  int _generation = 0;
  int? selectedYear;
  String failureMessage = '';
  Future<void> load([int? year, List<int>? file]) async {
    final id = ++_generation;
    selectedYear = year ?? selectedYear;
    emit((report: null, failed: false));
    try {
      final data = file == null
          ? await read(selectedYear)
          : await reconcile!(file);
      if (isClosed || id != _generation) return;
      selectedYear = data['year'] as int;
      emit((report: data, failed: false));
    } catch (error) {
      if (isClosed || id != _generation) return;
      final code = error is DioException ? error.response?.statusCode : null;
      failureMessage = switch (code) {
        409 => 'A carteira mudou. Atualize o relatório e baixe um novo modelo.',
        413 => 'O arquivo excede 4 MB. Confira o tamanho e tente novamente.',
        400 when file != null => 'Informe inválido. Revise os identificadores, os vínculos das notas e as datas do exercício.',
        _ => 'Não foi possível conferir os dados. Verifique sua conexão e reabra o relatório.',
      };
      emit((report: null, failed: true));
    }
  }
}
