import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';

PortfolioExposure portfolioExposureFromJson(Map<String, dynamic> json) {
  List<ExposureSlice> slices(Object? raw) => [
    for (final row in jsonRows(raw))
      if ((jsonText(row['name']), jsonNumber(row['weightPct'])) case (
        final name?,
        final weight?,
      ))
        ExposureSlice(name, weight),
  ];
  return PortfolioExposure(
    asOf: requiredDate(json['asOf'], 'asOf'),
    source: requiredText(json['source'], 'source'),
    fetchedAt: jsonDate(json['fetchedAt']),
    coveragePct: jsonNumber(json['coveragePct']),
    reasons: jsonTexts(json['reasons']),
    companies: [
      for (final row in jsonRows(json['companies']))
        CompanyExposure(
          name: requiredText(row['name'], 'companies.name'),
          symbol: jsonText(row['symbol'])?.toUpperCase(),
          weightPct: _weight(row, 'weightPct'),
          directPct: _weight(row, 'directPct'),
          indirectPct: _weight(row, 'indirectPct'),
          via: jsonTexts(row['via']),
        ),
    ],
    sectors: slices(json['sectors']),
    countries: slices(json['countries']),
    funds: [
      for (final row in jsonRows(json['funds']))
        ExposureFund(
          symbol: requiredText(row['symbol'], 'funds.symbol').toUpperCase(),
          covered: row['covered'] == true,
          referenceDate: jsonDate(row['referenceDate']),
        ),
    ],
  );
}

/// Obrigatório no contrato: a falta é resposta inválida, e não zero.
double _weight(Map<String, Object?> row, String field) =>
    jsonNumber(row[field]) ??
    (throw FormatException('Campo ausente: companies.$field'));
