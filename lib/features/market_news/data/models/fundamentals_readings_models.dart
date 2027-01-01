import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';

FiiInsight fiiInsightFromJson(Map<String, dynamic> json) {
  final indicators = jsonMap(json['indicators']);
  final vacancy = jsonMap(json['vacancy']);
  final vacancyDate = jsonDate(vacancy['referenceDate']);
  final allocations = jsonMap(json['allocations']);
  final allocationsDate = jsonDate(allocations['referenceDate']);
  return FiiInsight(
    ticker: requiredText(json['ticker'], 'ticker').toUpperCase(),
    source: requiredText(json['source'], 'source'),
    fetchedAt: requiredDate(json['fetchedAt'], 'fetchedAt'),
    name: jsonText(json['name']),
    cnpj: jsonText(json['cnpj']),
    segmentType: jsonText(json['segmentType']),
    segment: jsonText(json['segment']),
    managementType: jsonText(json['managementType']),
    reasons: jsonTexts(json['reasons']),
    asOfDate: jsonDate(indicators['asOfDate']),
    indicators: jsonMetrics(indicators, FiiIndicator.values),
    history: [
      for (final row in jsonRows(json['history']))
        if (jsonDate(row['referenceDate']) case final date?)
          FiiMonth(
            referenceDate: date,
            pvp: jsonNumber(row['pvp']),
            dividendYield12mPct: jsonNumber(row['dividendYield12mPct']),
            navPerShare: jsonNumber(row['navPerShare']),
            totalInvestors: jsonCount(row['totalInvestors']),
          ),
    ],
    vacancy: vacancyDate == null
        ? null
        : FiiVacancy(
            referenceDate: vacancyDate,
            propertyCount: jsonCount(vacancy['propertyCount']) ?? 0,
            vacancyPct: jsonNumber(vacancy['vacancyPct']),
            averageVacancyPct: jsonNumber(vacancy['averageVacancyPct']),
            totalAreaM2: jsonNumber(vacancy['totalAreaM2']),
          ),
    vacancyHistory: [
      for (final row in jsonRows(json['vacancyHistory']))
        if (jsonDate(row['referenceDate']) case final date?)
          FiiVacancyPoint(date, jsonNumber(row['vacancyPct'])),
    ],
    properties: [
      for (final row in jsonRows(json['properties']))
        if (jsonText(row['name']) case final name?)
          FiiProperty(
            name: name,
            propertyClass: jsonText(row['propertyClass']),
            areaM2: jsonNumber(row['areaM2']),
            vacancyPct: jsonNumber(row['vacancyPct']),
            delinquencyPct: jsonNumber(row['delinquencyPct']),
            revenueSharePct: jsonNumber(row['revenueSharePct']),
          ),
    ],
    allocations: allocationsDate == null
        ? null
        : FiiAllocations(allocationsDate, [
            for (final row in jsonRows(allocations['items']))
              if (jsonText(row['assetClass']) case final assetClass?)
                FiiAllocation(
                  assetClass: assetClass,
                  valueBn: jsonNumber(row['valueBn']),
                  sharePct: jsonNumber(row['sharePct']),
                ),
          ]),
  );
}

ScreenerPage screenerPageFromJson(
  Map<String, dynamic> json,
  ScreenerMarket market,
) => ScreenerPage(
  items: [
    for (final row in jsonRows(json['items']))
      if (jsonText(row['symbol']) case final symbol?)
        ScreenerListing(
          symbol: symbol.toUpperCase(),
          name: jsonText(row['name']) ?? symbol,
          assetClass: jsonText(row['assetClass']) ?? '',
          sector: jsonText(row['sector']),
          price: jsonNumber(row['price']),
          changePct: jsonNumber(row['changePct']),
          metrics: jsonMetrics(row['metrics'], market.keys),
        ),
  ],
  totalCount:
      jsonCount(json['totalCount']) ??
      (throw const FormatException('Campo ausente: totalCount')),
  page: jsonCount(json['page']) ?? 1,
  hasMore: json['hasMore'] == true,
  sectors: jsonTexts(json['sectors']),
  source: requiredText(json['source'], 'source'),
  fetchedAt: requiredDate(json['fetchedAt'], 'fetchedAt'),
);

Map<String, String> screenerQueryToParameters(ScreenerQuery query) {
  final search = query.search.trim(), sector = query.sector?.trim() ?? '';
  return {
    'market': query.market.code,
    if (search.isNotEmpty) 'search': search,
    if (sector.isNotEmpty) 'sector': sector,
    if (query.sort case final sort?) ...{
      'sortBy': sort.code,
      'sortOrder': sort.descending ? 'desc' : 'asc',
    },
    for (final MapEntry(:key, :value) in query.ranges.entries) ...{
      if (value.min case final min?) '${key.name}Min': '$min',
      if (value.max case final max?) '${key.name}Max': '$max',
    },
    'page': '${query.page}',
    'limit': '${query.limit}',
  };
}

TickerFundamentals tickerFundamentalsFromJson(Map<String, dynamic> json) {
  final checks = jsonMap(json['checks']);
  final missing = jsonTexts(json['unavailable']);
  return TickerFundamentals(
    ticker: requiredText(json['ticker'], 'ticker').toUpperCase(),
    assetClass: jsonText(json['assetClass']) ?? '',
    source: requiredText(json['source'], 'source'),
    name: jsonText(json['name']),
    collectedAt: requiredDate(json['collectedAt'], 'collectedAt'),
    stale: json['stale'] == true,
    values: jsonMetrics(json['fundamentals'], FundamentalKey.values),
    origins: {
      for (final key in FundamentalKey.values)
        if (jsonMap(checks[key.name]) case final check when check.isNotEmpty)
          key: IndicatorOrigin(
            source: jsonText(check['selected']) ?? '',
            agreement: switch (check['status']) {
              'single' => IndicatorAgreement.single,
              'consistent' => IndicatorAgreement.consistent,
              'divergent' => IndicatorAgreement.divergent,
              _ => IndicatorAgreement.unknown,
            },
          ),
    },
    financialVacancy: _financialVacancy(json['financialVacancy']),
    yieldOrigin: yieldOriginFromJson(json['dividendYieldOrigin']),
    providerGap: ProviderGap.values
        .where((gap) => missing.contains(gap.code))
        .firstOrNull,
  );
}

/// Nula sem o número, o mês ou a validade: sem eles, não se sabe se ainda vale.
FinancialVacancy? _financialVacancy(Object? raw) {
  final json = jsonMap(raw);
  final value = jsonNumber(json['valuePct']);
  final month = jsonText(json['referenceMonth']) ?? '';
  final until = jsonDate(json['validUntil']);
  if (value == null ||
      value < 0 ||
      value > 100 ||
      until == null ||
      !RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(month)) {
    return null;
  }
  final document = jsonText(json['document']);
  final link = Uri.tryParse(document ?? '');
  return FinancialVacancy(
    valuePct: value,
    referenceMonth: DateTime.parse('$month-01'),
    validUntil: until,
    source: jsonText(json['source']),
    document: link?.scheme == 'https' || link?.scheme == 'http'
        ? document
        : null,
  );
}

/// Só os indicadores: o mapa também traz saldos da pessoa, que não são lidos.
PositionFundamentals positionFundamentalsFromJson(Map<String, Object?> json) {
  final metrics = jsonMap(json['metrics']);
  return PositionFundamentals(
    ticker: requiredText(json['ticker'], 'ticker').toUpperCase(),
    assetClass: jsonText(json['assetClass']) ?? '',
    source: requiredText(json['source'], 'source'),
    collectedAt: requiredDate(json['collectedAt'], 'collectedAt'),
    values: jsonMetrics(
      metrics,
      FundamentalKey.values,
      (raw) => jsonNumber(jsonMap(raw)['value']),
    ),
    provisional: {
      for (final key in FundamentalKey.values)
        if (jsonMap(metrics[key.name])['status'] == 'provisional') key,
    },
  );
}
