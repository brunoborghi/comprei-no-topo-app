import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';

typedef _FolderKey = (String, String, String);

/// Pure-Dart validation & serialization for transient reconciliation documents
/// and fiscal settings drafts. Never prefills a fiscal value from a quote or
/// assumes a blank field means zero.
class TaxDraft {
  TaxDraft(TaxReportEntity report)
    : year = report.year,
      revision = report.revision ?? 0 {
    final rawTemplate = report.reconciliationTemplate;
    final template = rawTemplate != null && rawTemplate.isNotEmpty
        ? jsonDecode(rawTemplate) as Map<String, dynamic>
        : const <String, dynamic>{};

    final groups = <_FolderKey, TaxFolder>{};

    TaxFolder? add(String? product, String? ticker, String? contract) {
      if (product == null ||
          product == 'Direitos' ||
          ticker == null ||
          ticker.isEmpty) {
        return null;
      }
      final key = (product, ticker, contract ?? '');
      return groups.putIfAbsent(
        key,
        () => TaxFolder(product, ticker, contract),
      );
    }

    for (final section in report.sections) {
      if (section.title == 'Eventos') continue;
      for (final row in section.rows) {
        add(row.origin.product, row.origin.ticker, row.origin.contract);
      }
    }

    for (final source in (template['entries'] as List<dynamic>? ?? const [])) {
      if (source is! Map) continue;
      final map = Map<String, Object?>.from(source);
      final folder = add(
        map['product'] as String?,
        map['ticker'] as String?,
        map['contract'] as String?,
      );
      folder?.entries.add(TaxEntryDraft.fromMap(map));
    }

    folders.addAll(groups.values);
    folders.sort((a, b) => a.name.compareTo(b.name));
    for (final folder in folders) {
      folder.entries.sort((a, b) => a.day.compareTo(b.day));
    }
  }

  final int year;
  final int revision;
  final List<TaxFolder> folders = <TaxFolder>[];
  bool resident = false;

  int get included => folders.where((f) => f.included).length;

  static num? number(String text, {bool units = false}) {
    final value = text.trim();
    if (value.isEmpty) return null;
    if (!RegExp(r'^-?(?:\d{1,12}|\d{1,3}(?:\.\d{3}){1,3})(?:,\d+)?$')
            .hasMatch(value) ||
        (!units && value.startsWith('-')) ||
        (value.contains(',') &&
            value.split(',').last.length > (units ? 8 : 2))) {
      throw const FormatException(
        'Use valores em reais com vírgula e até duas casas decimais. Quantidades aceitam até oito casas.',
      );
    }
    return num.parse(value.replaceAll('.', '').replaceAll(',', '.'));
  }

  /// Validates an uploaded reconciliation JSON file before sending it to the API.
  static void validateUploadedReconciliationJson(
    Uint8List bytes, {
    required int expectedYear,
    required int? expectedRevision,
  }) {
    if (bytes.length > 4194304) {
      throw const FormatException('O limite é de 4 MB.');
    }
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map<String, dynamic> ||
        decoded['year'] != expectedYear ||
        decoded['revision'] != expectedRevision ||
        decoded['statements'] is! List ||
        decoded['entries'] is! List ||
        decoded['adjustments'] is! List) {
      throw const FormatException(
        'Confira o ano, a revisão da carteira e a estrutura do modelo.',
      );
    }
  }

  static Map<String, Object?> _encodeRecord(Map<String, Object?> record) {
    return {
      for (final e in record.entries)
        if (!e.key.startsWith('_'))
          e.key: e.key.endsWith('Brl') || e.key.toLowerCase().endsWith('units')
              ? number(
                  e.value?.toString() ?? '',
                  units: e.key.toLowerCase().endsWith('units'),
                )
              : e.value is String
              ? (e.value! as String).trim()
              : e.value,
    };
  }

  Uint8List encode() {
    if (!resident) {
      throw const FormatException(
        'Confirme a residência fiscal no Brasil para usar este formulário.',
      );
    }
    if (included == 0) {
      throw const FormatException('Inclua pelo menos um informe.');
    }
    final statements = <Map<String, Object?>>[];
    final entries = <Map<String, Object?>>[];
    final adjustments = <Map<String, Object?>>[];
    final ids = <String>{};

    for (final folder in folders.where((e) => e.included)) {
      final record = _encodeRecord(folder.statementFields);
      final id = record['id'] as String? ?? '';
      if (id.isEmpty || !ids.add(id)) {
        throw FormatException(
          '${folder.name} · Identifique cada informe com um código único.',
        );
      }
      statements.add(record);
      for (final entry in folder.entries.where((e) => e.included)) {
        final time = entry.time.trim();
        if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$').hasMatch(time)) {
          throw FormatException(
            '${folder.ticker} · Informe a hora de ${entry.day} em HH:mm.',
          );
        }
        entries.add({
          ..._encodeRecord(entry.fields),
          'at': '${entry.day}T$time${time.length == 5 ? ":00" : ""}-03:00',
          'statement': id,
        });
      }
      for (final credit in folder.credits) {
        if ((credit.read('document')).trim().isEmpty || credit.mode == null) {
          throw FormatException(
            '${folder.ticker} · Preencha a referência e a modalidade do controle mensal.',
          );
        }
        adjustments.add({..._encodeRecord(credit.toRawMap()), 'statement': id});
      }
    }
    final result = utf8.encode(
      jsonEncode({
        'year': year,
        'revision': revision,
        'residence': 'BR',
        'statements': statements,
        'entries': entries,
        'adjustments': adjustments,
      }),
    );
    if (result.length > 4194304) {
      throw const FormatException('O arquivo ultrapassa o limite de 4 MB.');
    }
    return result;
  }
}

/// Editable statement entry linked to a portfolio transaction inside a [TaxFolder].
class TaxEntryDraft {
  TaxEntryDraft._(this.fields);

  factory TaxEntryDraft.fromMap(Map<String, Object?> source) =>
      TaxEntryDraft._(Map<String, Object?>.of(source));

  final Map<String, Object?> fields;

  String get day => fields['day']?.toString() ?? '';
  String get kind => fields['kind']?.toString() ?? '';
  bool get included => fields['_included'] == true;
  set included(bool value) => fields['_included'] = value;

  String get time => fields['_time']?.toString() ?? '';
  set time(String value) => fields['_time'] = value;

  String? get mode => fields['mode'] as String?;
  set mode(String? value) => fields['mode'] = value;

  String read(String key) => fields[key]?.toString() ?? '';
  void write(String key, String value) => fields[key] = value;
}

/// Editable monthly loss/DARF credit control row inside a [TaxFolder].
class TaxCreditDraft {
  TaxCreditDraft({this.month = 1, this.mode});

  int month;
  String? mode;
  final Map<String, String> values = <String, String>{};

  String read(String key) => values[key] ?? '';
  void write(String key, String value) => values[key] = value;

  Map<String, Object?> toRawMap() => <String, Object?>{
    'month': month,
    'mode': mode,
    ...values,
  };
}

class TaxFolder {
  TaxFolder(this.product, this.ticker, this.contract);

  final String product;
  final String ticker;
  final String? contract;
  bool included = false;

  late final Map<String, Object?> statementFields = <String, Object?>{
    'product': product,
    'ticker': ticker,
    'contract': contract,
  };

  final List<TaxEntryDraft> entries = <TaxEntryDraft>[];
  final List<TaxCreditDraft> credits = <TaxCreditDraft>[];

  String readStatement(String key) => statementFields[key]?.toString() ?? '';
  void writeStatement(String key, String value) => statementFields[key] = value;

  String get name =>
      [ticker, product, if (contract?.isNotEmpty == true) contract].join(' · ');
  bool get market =>
      const ['Ações BR', 'FIIs', 'ETFs', 'BDRs'].contains(product);
  bool get units => !const [
    'Renda Fixa',
    'Tesouro',
    'Previdência / Outros',
  ].contains(product);
  bool get foreign =>
      const ['Stocks EUA', 'REITs', 'ETFs Internacionais'].contains(product);
}

/// Editable brokerage execution override buffer inside [TaxBookDraft].
class TaxExecutionDraft {
  TaxExecutionDraft({this.fees = '', this.broker = '', this.order = ''});

  String fees;
  String broker;
  String order;

  bool get hasBrokerOverride => broker.isNotEmpty;

  String read(String key) => switch (key) {
    'fees' => fees,
    'broker' => broker,
    'order' => order,
    _ => '',
  };

  void write(String key, String value) {
    switch (key) {
      case 'fees':
        fees = value;
      case 'broker':
        broker = value;
      case 'order':
        order = value;
    }
  }
}

/// Editable monthly IRRF / DARF receipt buffer inside [TaxBookDraft].
class TaxReceiptDraft {
  TaxReceiptDraft([Map<String, String>? initial]) {
    if (initial != null) values.addAll(initial);
  }

  final Map<String, String> values = <String, String>{};

  String read(String key) => values[key] ?? '';
  void write(String key, String value) => values[key] = value;
}

/// Editable subscription right buffer inside [TaxBookDraft].
class TaxRightDraft {
  TaxRightDraft({
    this.kind = 'grant',
    this.ticker = '',
    this.reference = '',
    this.date = '',
    this.quantity = '',
    this.gross = '',
    this.fees = '',
  });

  String kind;
  String ticker;
  String reference;
  String date;
  String quantity;
  String gross;
  String fees;

  String read(String key) => switch (key) {
    'kind' => kind,
    'ticker' => ticker,
    'reference' => reference,
    'date' => date,
    'quantity' => quantity,
    'gross' => gross,
    'fees' => fees,
    _ => '',
  };

  void write(String key, String value) {
    switch (key) {
      case 'kind':
        kind = value;
      case 'ticker':
        ticker = value;
      case 'reference':
        reference = value;
      case 'date':
        date = value;
      case 'quantity':
        quantity = value;
      case 'gross':
        gross = value;
      case 'fees':
        fees = value;
    }
  }

  void clearMonetary() {
    gross = '';
    fees = '';
  }
}

/// Detached edit buffer for fiscal settings (openings, fees, rights, IRRF/DARF).
/// A cancelled drawer never mutates the loaded [TaxReportEntity].
class TaxBookDraft {
  static const modes = {
    'common': 'Operações comuns',
    'day_trade': 'Day trade',
    'fii': 'Fundos imobiliários',
  };
  static const kinds = {
    'grant': 'Crédito de direitos',
    'buy': 'Compra',
    'sell': 'Venda',
    'expire': 'Vencimento',
  };
  static const amounts = {
    'common': 'IRRF em operações comuns',
    'dayTrade': 'IRRF em day trade',
    'fii': 'IRRF em FIIs',
    'paid': 'Principal pago no DARF 6015',
    'openingSmall': 'Saldo anterior inferior a R\$ 10',
  };

  final int year;
  final int version;
  final String asOf;
  final List<TaxExecutionChoiceEntity> choices;
  final Map<String, String> openings = <String, String>{};
  final List<TaxOpeningLossEntity> others = <TaxOpeningLossEntity>[];
  final Map<String, TaxExecutionDraft> executions =
      <String, TaxExecutionDraft>{};
  final List<TaxRightDraft> rights = <TaxRightDraft>[];
  final Map<int, TaxReceiptDraft> receipts = <int, TaxReceiptDraft>{};
  final List<TaxReceiptInputEntity> previousReceipts =
      <TaxReceiptInputEntity>[];
  bool estimate = false;

  TaxBookDraft(TaxReportEntity report)
    : year = report.year,
      asOf = report.asOf ?? '${report.year}-12-31',
      choices = report.assessment?.choices ?? const <TaxExecutionChoiceEntity>[],
      version = report.assessment?.inputs.version ?? 0 {
    final data = report.assessment?.inputs ?? const TaxInputsEntity();
    estimate = data.estimateFees;
    for (final r in data.openings) {
      if (r.year == year) {
        openings[r.mode] = money(r.loss);
      } else {
        others.add(r);
      }
    }
    for (final e in data.executions) {
      executions[e.transaction] = TaxExecutionDraft(
        fees: money(e.fees),
        broker: e.broker ?? '',
        order: e.order?.toString() ?? '',
      );
    }
    for (final r in data.receipts) {
      if (r.year == year) {
        receipts[r.month] = TaxReceiptDraft({
          'common': money(r.common),
          'dayTrade': money(r.dayTrade),
          'fii': money(r.fii),
          'paid': money(r.paid),
          'openingSmall': money(r.openingSmall),
        });
      } else {
        previousReceipts.add(r);
      }
    }
    for (final r in data.rights) {
      rights.add(
        TaxRightDraft(
          kind: r.kind,
          ticker: r.ticker,
          reference: r.reference,
          date: r.date,
          quantity: '${r.quantity}',
          gross: money(r.gross),
          fees: money(r.fees),
        ),
      );
    }
  }

  static String money(num? v) =>
      v == null ? '' : v.toStringAsFixed(2).replaceAll('.', ',');

  void import(List<int> bytes) {
    final raw = jsonDecode(utf8.decode(bytes));
    if (raw is! List || raw.isEmpty || rights.length + raw.length > 1000) {
      throw const FormatException(
        'Use uma lista JSON de até 1.000 movimentos de direitos.',
      );
    }
    final copy = <TaxRightDraft>[];
    final references = rights.map((r) => r.reference.trim().toUpperCase()).toSet();
    for (final r in raw) {
      if (r is! Map<String, dynamic> ||
          r['reference'] is! String ||
          r['date'] is! String ||
          r['ticker'] is! String ||
          !kinds.containsKey(r['kind']) ||
          r['quantity'] is! int ||
          r['gross'] is! num ||
          r['fees'] is! num ||
          [r['gross'] as num, r['fees'] as num].any(
            (v) =>
                v < 0 ||
                v > 999999999999.99 ||
                num.parse(v.toStringAsFixed(2)) != v,
          )) {
        throw FormatException(
          'Confira a linha ${copy.length + 1}. Valores em reais aceitam duas casas decimais.',
        );
      }
      final item = TaxRightDraft(
        kind: r['kind'] as String,
        ticker: r['ticker'] as String,
        reference: r['reference'] as String,
        date: r['date'] as String,
        quantity: '${r['quantity']}',
        gross: money(r['gross'] as num),
        fees: money(r['fees'] as num),
      );
      validateRight(item, copy.length + 1);
      if (!references.add(item.reference.trim().toUpperCase())) {
        throw FormatException(
          'Referência duplicada na linha ${copy.length + 1}.',
        );
      }
      copy.add(item);
    }
    rights.addAll(copy);
  }

  TaxRightMovementEntity validateRight(TaxRightDraft r, int index) {
    final ticker = r.ticker.trim().toUpperCase();
    final date = r.date.trim();
    final reference = r.reference.trim();
    final qty = int.tryParse(r.quantity.trim());
    final day = DateTime.tryParse(date);
    final zero = r.kind == 'grant' || r.kind == 'expire';
    final gross = zero ? 0 : TaxDraft.number(r.gross.trim());
    final fees = zero ? 0 : TaxDraft.number(r.fees.trim());
    if (!RegExp(r'^[A-Z0-9]{4}[12]F?$').hasMatch(ticker) ||
        reference.isEmpty ||
        reference.length > 80 ||
        day == null ||
        day.toIso8601String().split('T').first != date ||
        day.year < 2025 ||
        day.year > 2026 ||
        (date.compareTo(asOf) > 0 && day.year == year) ||
        qty == null ||
        qty <= 0 ||
        qty > 100000000 ||
        gross == null ||
        fees == null ||
        (!zero && gross <= 0) ||
        (zero &&
            [
              r.gross.trim(),
              r.fees.trim(),
            ].any((s) => s.isNotEmpty && TaxDraft.number(s) != 0))) {
      throw FormatException(
        'Revise o direito $index. Use a data de execução, uma referência única e os valores da nota.',
      );
    }
    return TaxRightMovementEntity(
      reference: reference,
      date: date,
      ticker: ticker,
      kind: r.kind,
      quantity: qty,
      gross: gross,
      fees: fees,
    );
  }

  TaxInputsEntity encode() {
    final janSmall = TaxDraft.number(
      (receipts[1]?.read('openingSmall') ?? '').trim(),
    );
    if ((janSmall ?? 0) >= 10) {
      throw const FormatException(
        'Apenas valores inferiores a R\$ 10 podem passar ao mês seguinte.',
      );
    }

    final edited = <TaxExecutionOverrideEntity>[];
    for (final e in executions.entries) {
      final fees = TaxDraft.number(e.value.fees.trim());
      final broker = e.value.broker.trim();
      final order = e.value.order.trim();
      if (fees == null && broker.isEmpty && order.isEmpty) continue;
      if (broker.isEmpty != order.isEmpty ||
          (order.isNotEmpty && (int.tryParse(order) ?? 0) <= 0)) {
        throw const FormatException(
          'Informe a corretora e a ordem da execução em conjunto.',
        );
      }
      edited.add(
        TaxExecutionOverrideEntity(
          transaction: e.key,
          fees: fees,
          broker: broker.isEmpty ? null : broker,
          order: int.tryParse(order),
        ),
      );
    }

    final encodedOpenings = <TaxOpeningLossEntity>[
      ...others,
      for (final key in modes.keys)
        if (TaxDraft.number(openings[key] ?? '') case final num n)
          TaxOpeningLossEntity(year: year, mode: key, loss: n),
    ];

    final encodedReceipts = <TaxReceiptInputEntity>[
      ...previousReceipts,
      for (final e in receipts.entries)
        if (amounts.keys.any((k) => e.value.read(k).trim().isNotEmpty))
          TaxReceiptInputEntity(
            year: year,
            month: e.key,
            common: TaxDraft.number(e.value.read('common').trim()),
            dayTrade: TaxDraft.number(e.value.read('dayTrade').trim()),
            fii: TaxDraft.number(e.value.read('fii').trim()),
            paid: TaxDraft.number(e.value.read('paid').trim()),
            openingSmall: TaxDraft.number(e.value.read('openingSmall').trim()),
          ),
    ];

    final encodedRights = <TaxRightMovementEntity>[
      for (final (i, r) in rights.indexed) validateRight(r, i + 1),
    ];

    return TaxInputsEntity(
      version: version,
      estimateFees: estimate,
      openings: encodedOpenings,
      executions: edited,
      receipts: encodedReceipts,
      rights: encodedRights,
    );
  }
}
