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
      );
  TaxReportCubit.withReader(this.read, [this.reconcile])
    : super((report: null, failed: false));
  final TaxReader read;
  final Future<TaxData> Function(List<int>)? reconcile;
  int _generation = 0;
  int? selectedYear;
  Future<void> load([int? year, List<int>? file]) async {
    final id = ++_generation;
    // A new year is a different report. The same year being conferred again
    // keeps what is on screen until the answer arrives.
    final sameYear = year == null || year == state.report?['year'];
    selectedYear = year ?? selectedYear;
    if (!sameYear || state.report == null) {
      emit((report: null, failed: false));
    }
    try {
      final data = file == null
          ? await read(selectedYear)
          : await reconcile!(file);
      if (isClosed || id != _generation) return;
      selectedYear = data['year'] as int;
      emit((report: data, failed: false));
    } catch (_) {
      if (!isClosed && id == _generation) emit((report: null, failed: true));
    }
  }
}
