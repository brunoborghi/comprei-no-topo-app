import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';

CompanyOwnership companyOwnershipFromJson(Map<String, dynamic> json) {
  final insiders = json['insiders'], shareholders = json['shareholders'];
  return CompanyOwnership(
    ticker: requiredText(json['ticker'], 'ticker').toUpperCase(),
    source: requiredText(json['source'], 'source'),
    fetchedAt: requiredDate(json['fetchedAt'], 'fetchedAt'),
    companyName: jsonText(json['companyName']),
    reasons: jsonTexts(json['reasons']),
    insiders: insiders is Map ? _insiders(jsonMap(insiders)) : null,
    shareholders: shareholders is Map
        ? _shareholders(jsonMap(shareholders))
        : null,
  );
}

InsiderActivity _insiders(Map<String, Object?> json) => InsiderActivity(
  latestReportDate: jsonDate(json['latestReportDate']),
  months: [
    for (final row in jsonRows(json['months']))
      if ((
            jsonDate('${row['month']}-01'),
            InsiderDirection.values
                .where((side) => side.wire == row['direction'])
                .firstOrNull,
          )
          case (final month?, final direction?))
        InsiderMonth(
          month: month,
          // Grupo novo da API conta no total, sem nome.
          role:
              InsiderRole.values.asNameMap()[row['roleGroup']] ??
              InsiderRole.unknown,
          direction: direction,
          quantity: jsonNumber(row['quantity']),
          volumeBrl: jsonNumber(row['volumeBrl']),
        ),
  ],
);

OwnershipStructure _shareholders(Map<String, Object?> json) {
  final counts = json['holderCounts'];
  return OwnershipStructure(
    referenceDate: jsonDate(json['referenceDate']),
    freeFloatPct: jsonNumber(json['freeFloatPct']),
    holders: [
      for (final row in jsonRows(json['holders']))
        if (jsonText(row['name']) case final name?)
          OwnershipHolder(
            name: name,
            kind: jsonText(row['kind']),
            isController: switch (row['isController']) {
              final bool value => value,
              _ => null,
            },
            totalPct: jsonNumber(row['totalPct']),
            commonPct: jsonNumber(row['commonPct']),
            preferredPct: jsonNumber(row['preferredPct']),
          ),
    ],
    holderCounts: counts is Map
        ? OwnershipCounts(
            individuals: jsonCount(counts['individuals']),
            companies: jsonCount(counts['companies']),
            institutions: jsonCount(counts['institutions']),
          )
        : null,
  );
}

OptionsOverview optionsOverviewFromJson(Map<String, dynamic> json) {
  final rank = json['ivRank'];
  return OptionsOverview(
    ticker: requiredText(json['ticker'], 'ticker').toUpperCase(),
    source: requiredText(json['source'], 'source'),
    fetchedAt: requiredDate(json['fetchedAt'], 'fetchedAt'),
    referenceDate: jsonDate(json['referenceDate']),
    reasons: jsonTexts(json['reasons']),
    expirations: jsonTexts(json['expirations']).map(jsonDate).nonNulls.toList(),
    volatility: rank is Map
        ? OptionVolatility(
            date: jsonDate(rank['date']),
            impliedPct: jsonNumber(rank['ivPct']),
            rank: jsonNumber(rank['ivRank']),
            percentile: jsonNumber(rank['ivPercentile']),
            windowDays: jsonCount(rank['windowDays']),
          )
        : null,
  );
}

OptionChain optionChainFromJson(Map<String, dynamic> json) => OptionChain(
  ticker: requiredText(json['ticker'], 'ticker').toUpperCase(),
  expiration: requiredDate(json['expiration'], 'expiration'),
  source: requiredText(json['source'], 'source'),
  fetchedAt: requiredDate(json['fetchedAt'], 'fetchedAt'),
  referenceDate: jsonDate(json['referenceDate']),
  underlyingPrice: jsonNumber(json['underlyingPrice']),
  reasons: jsonTexts(json['reasons']),
  series: [
    for (final row in jsonRows(json['series']))
      if ((jsonText(row['symbol']), OptionSide.values.asNameMap()[row['side']])
          case (final symbol?, final side?))
        OptionSeries(
          symbol: symbol,
          side: side,
          style: jsonText(row['style']),
          strike: jsonNumber(row['strike']),
          close: jsonNumber(row['close']),
          bid: jsonNumber(row['bid']),
          ask: jsonNumber(row['ask']),
          trades: jsonNumber(row['trades']),
          volume: jsonNumber(row['volume']),
          openInterest: jsonNumber(row['openInterest']),
          impliedVolatilityPct: jsonNumber(row['impliedVolatilityPct']),
          delta: jsonNumber(row['delta']),
          gamma: jsonNumber(row['gamma']),
          theta: jsonNumber(row['theta']),
          vega: jsonNumber(row['vega']),
        ),
  ],
);

/// `AAAA-MM-DD`, como a API recebe datas.
String isoDay(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
