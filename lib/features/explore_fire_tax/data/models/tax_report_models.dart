import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';

final class TaxReportModel {
  const TaxReportModel._();

  static List<Map<String, dynamic>> _mapList(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList(growable: false);
  }

  static Map<String, dynamic>? _mapOrNull(Object? raw) =>
      raw is Map ? Map<String, dynamic>.from(raw) : null;

  static TaxReportEntity fromJson(Map<String, dynamic> json) {
    final rawYears = json['years'] as List<dynamic>? ?? const [];
    final rawCalendar = json['calendar'];
    final rawAssessment = _mapOrNull(json['assessment']);

    return TaxReportEntity(
      year: (json['year'] as num).toInt(),
      exercise: (json['exercise'] as num?)?.toInt() ?? ((json['year'] as num).toInt() + 1),
      years: rawYears
          .whereType<num>()
          .map((e) => e.toInt())
          .toList(growable: false),
      revision: (json['revision'] as num?)?.toInt(),
      version: json['version'] as String?,
      asOf: json['asOf'] as String?,
      notice: json['notice'] as String?,
      reconciliationTemplate: json['reconciliationTemplate'] as String?,
      annualSalesBrl: json['annualSalesBrl'] as num?,
      calendar: rawCalendar is List
          ? _mapList(rawCalendar).map(_calendarMonthFromJson).toList(growable: false)
          : null,
      sections: _mapList(json['sections'])
          .map(_sectionFromJson)
          .toList(growable: false),
      assessment: rawAssessment == null ? null : _assessmentFromJson(rawAssessment),
    );
  }

  static TaxCalendarMonthEntity _calendarMonthFromJson(Map<String, dynamic> json) {
    return TaxCalendarMonthEntity(
      month: (json['month'] as num).toInt(),
      sales: (json['sales'] as num?)?.toInt() ?? 0,
      recordedBrl: json['recordedBrl'] as num?,
    );
  }

  static TaxSectionEntity _sectionFromJson(Map<String, dynamic> json) {
    return TaxSectionEntity(
      title: json['title'] as String? ?? '',
      empty: json['empty'] as String? ?? '',
      csv: json['csv'] as String? ?? '',
      rows: _mapList(json['rows']).map(_rowFromJson).toList(growable: false),
    );
  }

  static TaxSectionRowEntity _rowFromJson(Map<String, dynamic> json) {
    final originMap = _mapOrNull(json['origin']);
    final propMap = _mapOrNull(json['property']);
    return TaxSectionRowEntity(
      title: json['title'] as String? ?? '',
      status: json['status'] as String?,
      detail: json['detail'] as String? ?? '',
      copy: json['copy'] as String? ?? '',
      documentUrl: json['documentUrl'] as String?,
      recordedIncome: json['recordedIncome'] as num?,
      origin: originMap == null
          ? const TaxRowOriginEntity()
          : _originFromJson(originMap),
      property: propMap == null
          ? const TaxRowPropertyEntity()
          : _propertyFromJson(propMap),
    );
  }

  static TaxRowOriginEntity _originFromJson(Map<String, dynamic> json) {
    return TaxRowOriginEntity(
      ticker: json['ticker'] as String?,
      product: json['product'] as String?,
      kind: json['kind'] as String?,
      institution: json['institution'] as String?,
      contract: json['contract'] as String?,
      date: json['date'] as String?,
      month: (json['month'] as num?)?.toInt(),
      mode: json['mode'] as String?,
      payer: json['payer'] as String?,
      statement: json['statement']?.toString(),
      recordedBrl: json['recordedBrl'] as num?,
      recordedIncome: json['recordedIncome'] as num?,
      sales: _mapList(json['sales'])
          .map(
            (s) => TaxSaleDetailEntity(
              date: s['date'] as String? ?? '',
              recordedBrl: s['recordedBrl'] as num?,
              feesBrl: s['feesBrl'] as num?,
              status: s['status'] as String? ?? '',
            ),
          )
          .toList(growable: false),
    );
  }

  static TaxRowPropertyEntity _propertyFromJson(Map<String, dynamic> json) {
    return TaxRowPropertyEntity(
      name: json['name'] as String?,
      issuer: json['issuer']?.toString(),
      currency: json['currency'] as String?,
      units: json['units'] as num?,
      opening: json['opening'] as num?,
      closing: json['closing'] as num?,
    );
  }

  static TaxAssessmentEntity _assessmentFromJson(Map<String, dynamic> json) {
    final inputsMap = _mapOrNull(json['inputs']);
    return TaxAssessmentEntity(
      rules: json['rules'] as String?,
      suggestedRights: (json['suggestedRights'] as num?)?.toInt(),
      periods: _mapList(json['periods'])
          .map(_periodFromJson)
          .toList(growable: false),
      holdings: _mapList(json['holdings'])
          .map(_holdingFromJson)
          .toList(growable: false),
      choices: _mapList(json['choices'])
          .map(_choiceFromJson)
          .toList(growable: false),
      inputs: inputsMap == null ? const TaxInputsEntity() : _inputsFromJson(inputsMap),
    );
  }

  static TaxPeriodAssessmentEntity _periodFromJson(Map<String, dynamic> json) {
    final settlementMap = _mapOrNull(json['settlement']);
    final rawWarnings = json['warnings'] as List<dynamic>? ?? const [];
    return TaxPeriodAssessmentEntity(
      month: (json['month'] as num).toInt(),
      warnings: rawWarnings.whereType<String>().toList(growable: false),
      settlement: settlementMap == null
          ? null
          : TaxSettlementEntity(
              withheld: settlementMap['withheld'] as num?,
              creditUsed: settlementMap['creditUsed'] as num?,
              creditBalance: settlementMap['creditBalance'] as num?,
              previousSmall: settlementMap['previousSmall'] as num?,
              deferred: settlementMap['deferred'] as num?,
              principal: settlementMap['principal'] as num?,
              paid: settlementMap['paid'] as num?,
              outstanding: settlementMap['outstanding'] as num?,
            ),
      result: json['result'] as num?,
      remaining: json['remaining'] as num?,
      estimate: json['estimate'] as num?,
      balances: _mapList(json['balances'])
          .map(_modeBalanceFromJson)
          .toList(growable: false),
    );
  }

  static TaxModeBalanceEntity _modeBalanceFromJson(Map<String, dynamic> json) {
    return TaxModeBalanceEntity(
      mode: json['mode'] as String? ?? '',
      sales: json['sales'] as num?,
      cost: json['cost'] as num?,
      fees: json['fees'] as num?,
      result: json['result'] as num?,
      exempt: json['exempt'] as num?,
      prior: json['prior'] as num?,
      used: json['used'] as num?,
      remaining: json['remaining'] as num?,
      base: json['base'] as num?,
      estimate: json['estimate'] as num?,
      assumedOpening: json['assumedOpening'] == true,
      estimatedFees: json['estimatedFees'] == true,
    );
  }

  static TaxHoldingEntity _holdingFromJson(Map<String, dynamic> json) {
    return TaxHoldingEntity(
      product: json['product'] as String? ?? '',
      ticker: json['ticker'] as String? ?? '',
      name: json['name'] as String?,
      currency: json['currency'] as String?,
      units: json['units'] as num?,
      opening: json['opening'] as num?,
      closing: json['closing'] as num?,
      average: json['average'] as num?,
    );
  }

  static TaxExecutionChoiceEntity _choiceFromJson(Map<String, dynamic> json) {
    return TaxExecutionChoiceEntity(
      transaction: json['transaction'] as String? ?? '',
      label: json['label'] as String? ?? '',
      recordedFee: json['recordedFee'] as num?,
      sameDay: json['sameDay'] == true,
    );
  }

  static TaxInputsEntity _inputsFromJson(Map<String, dynamic> json) {
    return TaxInputsEntity(
      version: (json['version'] as num?)?.toInt() ?? 0,
      estimateFees: json['estimateFees'] == true,
      openings: _mapList(json['openings'])
          .map(
            (r) => TaxOpeningLossEntity(
              year: (r['year'] as num).toInt(),
              mode: r['mode'] as String? ?? '',
              loss: r['loss'] as num? ?? 0,
            ),
          )
          .toList(growable: false),
      executions: _mapList(json['executions'])
          .map(
            (e) => TaxExecutionOverrideEntity(
              transaction: e['transaction'] as String? ?? '',
              fees: e['fees'] as num?,
              broker: e['broker'] as String?,
              order: (e['order'] as num?)?.toInt(),
            ),
          )
          .toList(growable: false),
      receipts: _mapList(json['receipts'])
          .map(
            (r) => TaxReceiptInputEntity(
              year: (r['year'] as num).toInt(),
              month: (r['month'] as num).toInt(),
              common: r['common'] as num?,
              dayTrade: r['dayTrade'] as num?,
              fii: r['fii'] as num?,
              paid: r['paid'] as num?,
              openingSmall: r['openingSmall'] as num?,
            ),
          )
          .toList(growable: false),
      rights: _mapList(json['rights'])
          .map(
            (r) => TaxRightMovementEntity(
              reference: r['reference'] as String? ?? '',
              date: r['date'] as String? ?? '',
              ticker: r['ticker'] as String? ?? '',
              kind: r['kind'] as String? ?? '',
              quantity: (r['quantity'] as num?)?.toInt() ?? 0,
              gross: r['gross'] as num? ?? 0,
              fees: r['fees'] as num? ?? 0,
            ),
          )
          .toList(growable: false),
    );
  }

  static Map<String, dynamic> inputsToJson(TaxInputsEntity inputs) => {
    'version': inputs.version,
    'estimateFees': inputs.estimateFees,
    'openings': [
      for (final o in inputs.openings)
        {'year': o.year, 'mode': o.mode, 'loss': o.loss},
    ],
    'executions': [
      for (final e in inputs.executions)
        {
          'transaction': e.transaction,
          'fees': e.fees,
          'broker': e.broker,
          'order': e.order,
        },
    ],
    'receipts': [
      for (final r in inputs.receipts)
        {
          'year': r.year,
          'month': r.month,
          'common': r.common,
          'dayTrade': r.dayTrade,
          'fii': r.fii,
          'paid': r.paid,
          'openingSmall': r.openingSmall,
        },
    ],
    'rights': [
      for (final r in inputs.rights)
        {
          'reference': r.reference,
          'date': r.date,
          'ticker': r.ticker,
          'kind': r.kind,
          'quantity': r.quantity,
          'gross': r.gross,
          'fees': r.fees,
        },
    ],
  };

  static Map<String, dynamic> scenarioRequestToJson(
    TaxScenarioRequestEntity request,
  ) => {
    'year': request.year,
    'month': request.month,
    'category': request.category,
    'sales': request.sales,
    'cost': request.cost,
    'sellingFees': request.sellingFees,
    'priorLoss': request.priorLoss,
  };

  static TaxScenarioResultEntity scenarioResultFromJson(
    Map<String, dynamic> json,
  ) {
    return TaxScenarioResultEntity(
      result: json['result'] as num? ?? 0,
      exemptGain: json['exemptGain'] as num? ?? 0,
      appliedLoss: json['appliedLoss'] as num? ?? 0,
      remainingLoss: json['remainingLoss'] as num? ?? 0,
      basis: json['basis'] as num? ?? 0,
      ratePercent: json['ratePercent'] as num? ?? 0,
      estimatedBeforeCredits: json['estimatedBeforeCredits'] as num? ?? 0,
    );
  }
}
