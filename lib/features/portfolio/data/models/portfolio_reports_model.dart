import '../../domain/entities/management_report.dart';
import '../../domain/entities/portfolio_reports.dart';
import '../../domain/entities/portfolio_snapshot.dart' show SourceNotice;
import 'management_report_model.dart';

String? _text(Object? value) => value is String ? value : null;
int? _int(Object? value) => value is int ? value : null;
bool? _bool(Object? value) => value is bool ? value : null;
double? _number(Object? value) =>
    value is num && value.isFinite ? value.toDouble() : null;
Iterable<String> _strings(Object? raw) =>
    raw is List ? raw.whereType<String>() : const [];
Iterable<T> _items<T>(Object? raw, T Function(Map) decode) =>
    raw is List ? raw.whereType<Map>().map(decode) : const [];
T? _optional<T>(Object? raw, T Function(Map) decode) =>
    raw is Map ? decode(raw) : null;

FireGoal? _goal(Object? raw) {
  if (raw is! Map) return null;
  final income = _number(raw['monthlyIncomeBrl']);
  final rate = _number(raw['swrPct']);
  final version = _int(raw['revision']);
  if (income == null ||
      income <= 0 ||
      income > 1e9 ||
      rate == null ||
      rate < 3 ||
      rate > 7 ||
      version == null ||
      version <= 0) {
    return null;
  }
  return FireGoal(income, rate, version);
}

PaymentHistory? _history(Object? raw) =>
    raw is Map && raw['days'] is List && raw['symbols'] is List
    ? _paymentHistory(raw)
    : null;

IncomeBook? decodeIncomeBook(Object? raw) => _optional(raw, _incomeBook);

/// O aviso é acessório: uma linha fora do formato sai, sem recusar a carteira.
List<SourceNotice> decodeSourceNotices(Object? raw) => List.unmodifiable([
  if (raw is List)
    for (final item in raw)
      if (item
          case {
            'ticker': final String ticker,
            'reason': final String reason,
            'count': final int count,
            'lastExDate': final String lastExDate,
          }
          when ticker.isNotEmpty && count > 0)
        SourceNotice(
          ticker: ticker,
          reason: reason,
          count: count,
          lastExDate: lastExDate,
        ),
]);
FireReference? decodeFireReference(Object? raw) =>
    _optional(raw, _fireReference);
RiskReport? decodeRiskReport(Object? raw) => _optional(raw, _riskReport);
IncomeEvidence? decodeIncomeEvidence(Object? raw) =>
    _optional(raw, _incomeEvidence);

RiskMetric _riskMetric(Map raw) => RiskMetric(
  n: _int(raw['n']),
  value: _number(raw['value']),
  reason: _text(raw['reason']),
  estimate: _text(raw['estimate']),
  estimatedN: _int(raw['estimatedN']),
);

RiskRow _riskRow(Map raw) => RiskRow(
  scope: _text(raw['scope']),
  key: _text(raw['key']),
  volatility: _optional(raw['volatility'], _riskMetric),
  sharpe: _optional(raw['sharpe'], _riskMetric),
  beta: _optional(raw['beta'], _riskMetric),
);

RiskPair _riskPair(Map raw) => RiskPair(
  scope: _text(raw['scope']),
  left: _text(raw['left']),
  right: _text(raw['right']),
  correlation: _optional(raw['correlation'], _riskMetric),
);

RateExposure _rateExposure(Map raw) => RateExposure(
  key: _text(raw['key']),
  indexer: _text(raw['indexer']),
  maturity: _text(raw['maturity']),
  source: _text(raw['source']),
  vertex: _text(raw['vertex']),
  balance: _number(raw['balance']),
  duration: _number(raw['duration']),
  impact200Bp: _number(raw['impact200Bp']),
);

RiskReport _riskReport(Map raw) => RiskReport(
  revision: _text(raw['revision']),
  from: _text(raw['from']),
  through: _text(raw['through']),
  source: _text(raw['source']),
  benchmarkSource: _text(raw['benchmarkSource']),
  minimum: _int(raw['minimum']),
  omittedInstruments: _int(raw['omittedInstruments']),
  portfolio: _optional(raw['portfolio'], _riskRow),
  rows: _items(raw['rows'], _riskRow),
  pairs: _items(raw['pairs'], _riskPair),
  rates: _items(raw['rates'], _rateExposure),
);

FireIncome _fireIncome(Map raw) => FireIncome(
  source: _text(raw['source']),
  fromExclusive: _text(raw['fromExclusive']),
  through: _text(raw['through']),
  complete: _bool(raw['complete']),
  receivedBrl: _number(raw['receivedBrl']),
  announcedBrl: _number(raw['announcedBrl']),
  paidCount: _int(raw['paidCount']),
  announcedCount: _int(raw['announcedCount']),
  unresolved: _int(raw['unresolved']),
  estimatedTaxCount: _int(raw['estimatedTaxCount']),
  origins: _strings(raw['origins']),
  fxReferences: _strings(raw['fxReferences']),
);

FireReference _fireReference(Map raw) => FireReference(
  goal: _goal(raw['goal']),
  income: _optional(raw['income'], _fireIncome),
);

IncomeRight _incomeRight(Map raw) => IncomeRight(
  eventId: _text(raw['eventId']),
  installment: _text(raw['installment']),
  ticker: _text(raw['ticker']),
  type: _text(raw['type']),
  source: _text(raw['source']),
  announcement: _text(raw['announcement']),
  recordDate: _text(raw['recordDate']),
  exDate: _text(raw['exDate']),
  paymentDate: _text(raw['paymentDate']),
  currency: _text(raw['currency']),
  fxSource: _text(raw['fxSource']),
  fxMonth: _text(raw['fxMonth']),
  status: _text(raw['status']),
  transactionId: _text(raw['transactionId']),
  overrideId: _text(raw['overrideId']),
  revision: _int(raw['revision']),
  quantity: _number(raw['quantity']),
  unitNative: _number(raw['unitNative']),
  grossNative: _number(raw['grossNative']),
  withholdingNative: _number(raw['withholdingNative']),
  feesNative: _number(raw['feesNative']),
  netNative: _number(raw['netNative']),
  fx: _number(raw['fx']),
  netBrl: _number(raw['netBrl']),
  estimatedTax: _bool(raw['estimatedTax']),
);

IncomeBook _incomeBook(Map raw) => IncomeBook(
  version: _text(raw['version']),
  fromExclusive: _text(raw['fromExclusive']),
  through: _text(raw['through']),
  projectionMethod: _text(raw['projectionMethod']),
  complete: _bool(raw['complete']),
  rights: _items(raw['rights'], _incomeRight),
  rightsTotal: _int(raw['rightsTotal']),
  unresolved: raw['unresolved'] is List
      ? _items(raw['unresolved'], _incomeRight)
      : null,
);

IncomeEvent _incomeEvent(Map raw) => IncomeEvent(
  ticker: _text(raw['ticker']),
  isin: _text(raw['isin']),
  kind: _text(raw['kind']),
  eligibilityDay: _text(raw['eligibilityDay']),
  pay: _text(raw['pay']),
  currency: _text(raw['currency']),
  status: _text(raw['status']),
  rate: _number(raw['rate']),
  quantity: _number(raw['quantity']),
  estimatedGross: _number(raw['estimatedGross']),
  sources: _strings(raw['sources']),
);

IncomeContribution _incomeContribution(Map raw) => IncomeContribution(
  ticker: _text(raw['ticker']),
  pay: _text(raw['pay']),
  fxDay: _text(raw['fxDay']),
  basisGap: _text(raw['basisGap']),
  fxRate: _number(raw['fxRate']),
  grossBrl: _number(raw['grossBrl']),
  percentagePoints: _number(raw['percentagePoints']),
);

StockPayment _stockPayment(Map raw) => StockPayment(
  ticker: _text(raw['ticker']),
  date: _text(raw['date']),
  netBrl: _number(raw['netBrl']),
);

PaymentDay _paymentDay(Map raw) => PaymentDay(
  ticker: _text(raw['ticker']),
  date: _text(raw['date']),
  netBrl: _number(raw['netBrl']),
  count: _int(raw['count']),
  dated: _bool(raw['dated']),
  blocked: _bool(raw['blocked']),
  principal: _bool(raw['principal']),
  installments: raw['installments'] is List
      ? (raw['installments'] as List).map(_number)
      : const [],
);

PaymentHistory _paymentHistory(Map raw) => PaymentHistory(
  from: _text(raw['from']),
  through: _text(raw['through']),
  symbols: _strings(raw['symbols']),
  days: _items(raw['days'], _paymentDay),
);

GrossMonth _grossMonth(Map raw) => GrossMonth(
  ticker: _text(raw['ticker']),
  month: _text(raw['month']),
  returnPct: _number(raw['returnPct']),
  grossBrl: _number(raw['grossBrl']),
);

LiquidationBreakdown _liquidationBreakdown(Map raw) => LiquidationBreakdown(
  fractionPaymentDay: _text(raw['fractionPaymentDay']),
  fractionDocument: _text(raw['fractionDocument']),
  document: _text(raw['document']),
  estimatedFractionBrl: _number(raw['estimatedFractionBrl']),
  fraction: _number(raw['fraction']),
  cashPerUnit: _number(raw['cashPerUnit']),
  assetsPerUnit: _number(raw['assetsPerUnit']),
  totalPerUnit: _number(raw['totalPerUnit']),
  receiptFactor: _number(raw['receiptFactor']),
  wholeUnits: _number(raw['wholeUnits']),
  grossCash: _number(raw['grossCash']),
  grossAssets: _number(raw['grossAssets']),
  fractionUnitBrl: _number(raw['fractionUnitBrl']),
  fiscalCostConfirmed: _bool(raw['fiscalCostConfirmed']),
  fractionCreditConfirmed: _bool(raw['fractionCreditConfirmed']),
);

InstrumentObservation _instrumentObservation(Map raw) => InstrumentObservation(
  symbol: _text(raw['symbol']),
  day: _text(raw['day']),
  identities: _itemsOfStrings(raw['identities']),
);

InstrumentChange _instrumentChange(Map raw) => InstrumentChange(
  issuer: _text(raw['issuer']),
  last: _strings(raw['last']),
  first: _strings(raw['first']),
);

IncomeEvidence _incomeEvidence(Map raw) => IncomeEvidence(
  through: _text(raw['through']),
  version: _text(raw['version']),
  parent: _text(raw['parent']),
  configuredPriceVersion: _text(raw['configuredPriceVersion']),
  configuredMonthVersion: _text(raw['configuredMonthVersion']),
  equityVersion: _text(raw['equityVersion']),
  revision: _int(raw['revision']),
  managementOnly: _bool(raw['managementOnly']),
  evidence: _items(raw['evidence'], _incomeEvent),
  contributions: _items(raw['contributions'], _incomeContribution),
  stockPayments: _items(raw['stockPayments'], _stockPayment),
  estimatedGrossMonths: raw['estimatedGrossMonths'] is! List
      ? null
      : _items(raw['estimatedGrossMonths'], _grossMonth),
  liquidations: _items(raw['liquidations'], _liquidationBreakdown),
  paymentHistory: _history(raw['paymentHistory']),
  instruments: _items(raw['instruments'], _instrumentObservation),
  transitions: _items(raw['transitions'], _instrumentChange),
  review: _strings(raw['review']),
);

ReturnInput _returnInput(Map raw) => ReturnInput(
  month: _text(raw['month']),
  gap: _text(raw['gap']),
  source: _text(raw['source']),
  estimate: _text(raw['estimate']),
  fxEvidence: _text(raw['fxEvidence']),
  balance: _number(raw['balance']),
  capital: _number(raw['capital']),
  flow: _number(raw['flow']),
  weightedFlow: _number(raw['weightedFlow']),
  income: _number(raw['income']),
  cdiPct: _number(raw['cdiPct']),
);

ReturnPoint _returnPoint(Map raw) => ReturnPoint(
  input: _optional(raw['input'], _returnInput) ?? const ReturnInput(),
  changeBrl: _number(raw['changeBrl']),
  resultBrl: _number(raw['resultBrl']),
  returnPct: _number(raw['returnPct']),
  linkedPct: _number(raw['linkedPct']),
  commonPortfolioPct: _number(raw['commonPortfolioPct']),
  commonCdiPct: _number(raw['commonCdiPct']),
  gap: _text(raw['gap']),
  quality: _text(raw['quality']),
  linkedQuality: _text(raw['linkedQuality']),
  linkedEstimate: _bool(raw['linkedEstimate']),
);

ReturnWindow _returnWindow(Map raw) =>
    ReturnWindow(from: _text(raw['from']), through: _text(raw['through']));

ReturnSeries _returnSeries(Map raw) => ReturnSeries(
  scope: _text(raw['scope']),
  key: _text(raw['key']),
  points: _items(raw['points'], _returnPoint),
  windows: _items(raw['windows'], _returnWindow),
);

/// Um mês fora do formato sai, sem recusar os demais.
EstimatedMonth? _estimatedMonth(Map raw) {
  final month = _text(raw['month']), pct = _number(raw['returnPct']);
  if (month == null ||
      pct == null ||
      ManagementReport.monthIndex(month) == null) {
    return null;
  }
  return EstimatedMonth(
    month: month,
    returnPct: pct,
    reason: _text(raw['reason']),
    estimates: _strings(raw['estimates']),
  );
}

InstrumentReturn? _instrumentReturn(Map raw) {
  final key = _text(raw['key'])?.trim().toUpperCase();
  if (key == null || key.isEmpty) return null;
  final estimates = raw['estimates'];
  return InstrumentReturn(
    key: key,
    linkedPct: _number(raw['linkedPct']),
    linkedQuality: _text(raw['linkedQuality']),
    from: _text(raw['from']),
    months: _int(raw['months']) ?? 0,
    estimates: {
      if (estimates is Map)
        for (final e in estimates.entries)
          if (e.key is String && e.value is int)
            e.key as String: e.value as int,
    },
    blocker: _text(raw['blocker']),
    blockerMonth: _text(raw['blockerMonth']),
    estimatedMonths: _items(
      raw['estimatedMonths'],
      _estimatedMonth,
    ).whereType<EstimatedMonth>(),
  );
}

Map<String, int> _counts(Object? raw) => {
  if (raw is Map)
    for (final e in raw.entries)
      if (e.key is String && e.value is int) e.key as String: e.value as int,
};

List<ClassReturn>? _classReturns(Object? scope) {
  final raw = scope is Map ? scope['classes'] : null;
  if (raw is! List) return null;
  final result = <ClassReturn>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final key = _text(item['key'])?.trim();
    if (key == null || key.isEmpty) continue;
    result.add(
      ClassReturn(
        key: key,
        linkedPct: _number(item['linkedPct']),
        linkedQuality: _text(item['linkedQuality']),
        from: _text(item['from']),
        months: _int(item['months']) ?? 0,
        blockedMonths: _int(item['blockedMonths']) ?? 0,
        estimates: _counts(item['estimates']),
        blocker: _text(item['blocker']),
        blockerMonth: _text(item['blockerMonth']),
      ),
    );
  }
  return result;
}

/// Sibling sections are never read from inside returns.
ReturnReport? decodeReturnReport(Object? raw, {Object? risk}) {
  if (raw is! Map) return null;
  final revision = _text(raw['revision']);
  return ReturnReport(
    version: _text(raw['version']),
    revision: revision,
    through: _text(raw['through']),
    quality: _text(raw['quality']),
    method: _text(raw['method']),
    qualityVersion: _int(raw['qualityVersion']),
    portfolio: _optional(raw['portfolio'], _returnSeries),
    classes: _items(raw['classes'], _returnSeries),
    instruments: _items(raw['instruments'], _returnSeries),
    instrumentReturns: _items(
      raw['managementScope'] is Map
          ? raw['managementScope']['instruments']
          : null,
      _instrumentReturn,
    ).whereType<InstrumentReturn>(),
    classReturns: _classReturns(raw['managementScope']),
    management: decodeManagementReport(raw),
    legacy:
        raw['primaryManagement'] == null &&
        raw['dailyTwr'] == null &&
        raw['managementScope'] == null,
    risk:
        revision != null &&
            revision.trim().isNotEmpty &&
            risk is Map &&
            risk['revision'] == revision
        ? _riskReport(risk)
        : null,
  );
}

Iterable<List<String>> _itemsOfStrings(Object? raw) => raw is List
    ? raw.whereType<List>().map((v) => v.whereType<String>().toList())
    : const [];
