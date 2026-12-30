import 'dart:convert';

import '../../domain/entities/tax_report.dart';
import '../../domain/services/tax_listed_funds.dart';

TaxReport decodeTaxReport(TaxFields fields) {
  const invalid = FormatException('Relatório fiscal incompatível.');
  final year = fields['year'];
  final exercise = fields['exercise'];
  final revision = fields['revision'];
  final version = fields['version'];
  final years = fields['years'];
  final day = fields['asOf'];
  final sections = fields['sections'];
  if (year is! int ||
      year < 1900 ||
      exercise is! int ||
      exercise != year + 1 ||
      revision is! int ||
      revision < 0 ||
      version is! String ||
      version.isEmpty ||
      years is! List ||
      years.any((v) => v is! int) ||
      !years.contains(year) ||
      years.toSet().length != years.length ||
      day is! String ||
      !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(day) ||
      sections is! List ||
      sections.isEmpty ||
      fields['notice'] is! String) {
    throw invalid;
  }
  final date = DateTime.tryParse('${day}T00:00:00Z');
  if (date == null ||
      date.year != year ||
      date.toIso8601String().substring(0, 10) != day) {
    throw invalid;
  }
  for (final section in sections) {
    if (section is! TaxFields ||
        section['title'] is! String ||
        section['rows'] is! List ||
        (section['rows'] as List).any(
          (row) => row is! TaxFields || row['title'] is! String,
        ) ||
        section['csv'] is! String ||
        section['empty'] is! String) {
      throw invalid;
    }
  }
  void validateMonths(Object? rows) {
    if (rows is! List || rows.length != date.month) throw invalid;
    for (final (i, row) in rows.indexed) {
      if (row is! TaxFields || row['month'] != i + 1) throw invalid;
    }
  }

  final template = fields['reconciliationTemplate'];
  if (template != null) {
    if (template is! String) throw invalid;
    final file = jsonDecode(template);
    if (file is! TaxFields ||
        file['year'] != year ||
        file['revision'] != revision ||
        file['entries'] is! List) {
      throw invalid;
    }
  }
  final calendar = fields['calendar'];
  if (calendar != null) validateMonths(calendar);
  final assessment = fields['assessment'];
  if (assessment != null) {
    if (assessment is! TaxFields ||
        assessment['inputs'] is! TaxFields ||
        assessment['choices'] is! List) {
      throw invalid;
    }
    validateMonths(assessment['periods']);
    // A leitura recusa o formato incompatível antes de a tela abrir.
    for (final period in assessment['periods']! as List) {
      taxListedFundsOf(period as TaxFields);
    }
    taxClassNoticesOf(fields);
  }
  return TaxReport(
    year: year,
    exercise: exercise,
    revision: revision,
    asOf: date,
    version: version,
    years: years.cast<int>(),
    fields: fields,
  );
}

TaxIllustration decodeTaxIllustration(TaxFields fields) {
  num number(String field) {
    final value = fields[field];
    if (value is! num || !value.isFinite) {
      throw const FormatException('Simulação inválida.');
    }
    return value;
  }

  return TaxIllustration(
    result: number('result'),
    exemptGain: number('exemptGain'),
    appliedLoss: number('appliedLoss'),
    remainingLoss: number('remainingLoss'),
    basis: number('basis'),
    ratePercent: number('ratePercent'),
    estimatedBeforeCredits: number('estimatedBeforeCredits'),
  );
}
