import 'dart:convert';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';

import '../entities/tax_report.dart';
import '../repositories/tax_report_repository.dart';

final class QueryTaxReport {
  const QueryTaxReport(this._repository);
  final TaxReportRepository _repository;
  static const ended = AuthFailure(
    message: 'Consulta indisponível.',
    code: 'tax_session_ended',
  );
  static const changed = ValidationFailure(
    code: 'tax_changed',
    message: 'A consulta mudou. Reabra o relatório.',
  );
  static const invalidFile = ValidationFailure(
    code: 'invalid_tax_document',
    message: 'Informe inválido. Revise os identificadores, os vínculos das notas e as datas do exercício.',
  );
  static const tooLarge = ValidationFailure(
    code: 'tax_file_too_large',
    message: 'O arquivo excede 4 MB. Confira o tamanho e tente novamente.',
  );
  bool get isCurrent => _repository.isCurrent;
  void cancelRead() => _repository.cancelRead();
  void dispose() => _repository.dispose();

  Future<Result<TaxReport>> _check(
    Future<Result<TaxReport>> Function() request,
    int? year,
    int? revision,
  ) async {
    if (!isCurrent) return const Err(ended);
    final result = await request();
    if (!isCurrent) return const Err(ended);
    final report = result.dataOrNull;
    if (report != null &&
        ((year != null && report.year != year) ||
            (revision != null && report.revision != revision))) {
      return const Err(changed);
    }
    return result;
  }

  Future<Result<TaxReport>> read(int? year, int? revision) =>
      (year != null && (year < 1900 || year > 9999)) ||
          (revision != null && revision < 0)
      ? Future.value(const Err(changed))
      : _check(() => _repository.read(year), year, revision);

  Future<Result<TaxReport>> reconcile(TaxReport basis, List<int> bytes) async {
    if (!isCurrent) return const Err(ended);
    if (bytes.length > 4194304) return const Err(tooLarge);
    try {
      final file = jsonDecode(utf8.decode(bytes));
      if (file is! TaxFields ||
          file['year'] != basis.year ||
          file['revision'] != basis.revision ||
          file['statements'] is! List ||
          file['entries'] is! List ||
          file['adjustments'] is! List) {
        return const Err(invalidFile);
      }
    } on FormatException {
      return const Err(invalidFile);
    }
    return _check(
      () => _repository.reconcile(bytes),
      basis.year,
      basis.revision,
    );
  }

  Future<Result<TaxReport>> save(TaxReport basis, TaxFields inputs) =>
      _check(() => _repository.save(basis, inputs), basis.year, basis.revision);

  Future<Result<TaxIllustration>> simulate(
    TaxReport basis,
    TaxScenario scenario,
  ) async {
    if (!isCurrent) return const Err(ended);
    if (scenario.year != basis.year ||
        scenario.month < 1 ||
        scenario.month > basis.asOf.month) {
      return const Err(changed);
    }
    final result = await _repository.simulate(scenario);
    return isCurrent ? result : const Err(ended);
  }
}
