import 'dart:convert';
import 'dart:typed_data';

import 'tax_data.dart';

typedef _Key = (String, String, String);

/// A regra que falhou e onde se corrige. A mensagem é a do formulário inteiro e
/// [fix] é a do campo.
class TaxFieldError extends FormatException {
  const TaxFieldError(super.message, this.record, this.field, this.fix);

  /// O registro do rascunho que guarda [field].
  final Object record;
  final String field, fix;
}

/// User-entered documentary values are transient. Never prefill a fiscal value
/// from a portfolio quote or assume a blank field means zero.
class TaxDraft {
  TaxDraft(TaxData report)
    : year = report['year'] as int,
      revision = report['revision'] as int? ?? 0 {
    final template =
        jsonDecode(report['reconciliationTemplate'] as String) as TaxData;
    final groups = <_Key, TaxFolder>{};
    TaxFolder? add(TaxData data) {
      final product = data['product'], ticker = data['ticker'];
      if (product is! String ||
          product == 'Direitos' ||
          ticker is! String ||
          ticker.isEmpty) {
        return null;
      }
      final key = (product, ticker, (data['contract'] as String?) ?? '');
      return groups.putIfAbsent(
        key,
        () => TaxFolder(product, ticker, data['contract'] as String?),
      );
    }

    for (final section in (report['sections'] as List).cast<TaxData>()) {
      if (section['title'] == 'Eventos') continue;
      for (final row in (section['rows'] as List).cast<TaxData>()) {
        if (row['origin'] case final TaxData origin) add(origin);
      }
    }
    for (final source
        in (template['entries'] as List? ?? const []).cast<TaxData>()) {
      add(source)?.entries.add({...source});
    }
    folders.addAll(groups.values);
    folders.sort((a, b) => a.name.compareTo(b.name));
    for (final folder in folders) {
      folder.entries.sort(
        (a, b) => a['day'].toString().compareTo(b['day'].toString()),
      );
    }
  }
  final int year, revision;
  final folders = <TaxFolder>[];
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

  static const amountFix =
      'Use só números, com vírgula e até duas casas, como 1.234,56.';
  static const unitsFix =
      'Use só números, com vírgula e até oito casas, como 10,5.';

  /// [number] do que está em [field], com o campo no erro.
  static num? read(
    Map<String, Object?> record,
    String field, {
    bool units = false,
  }) {
    try {
      return number(record[field]?.toString() ?? '', units: units);
    } on FormatException catch (e) {
      throw TaxFieldError(
        e.message,
        record,
        field,
        units ? unitsFix : amountFix,
      );
    }
  }

  static bool isUnits(String field) => field.toLowerCase().endsWith('units');
  static bool isAmount(String field) => field.endsWith('Brl');

  static TaxData _values(TaxData record) {
    return {
      for (final e in record.entries)
        if (!e.key.startsWith('_'))
          e.key: isAmount(e.key) || isUnits(e.key)
              ? read(record, e.key, units: isUnits(e.key))
              : e.value is String
              ? (e.value as String).trim()
              : e.value,
    };
  }

  Uint8List encode() {
    if (!resident) {
      throw TaxFieldError(
        'Confirme a residência fiscal no Brasil para usar este formulário.',
        this,
        'resident',
        'Confirme a residência fiscal no Brasil para usar este formulário.',
      );
    }
    if (included == 0) {
      throw TaxFieldError(
        'Inclua pelo menos um informe.',
        this,
        'included',
        'Inclua pelo menos um informe.',
      );
    }
    final statements = <TaxData>[],
        entries = <TaxData>[],
        adjustments = <TaxData>[];
    final ids = <String>{};
    for (final folder in folders.where((e) => e.included)) {
      final record = _values(folder.statement);
      final id = record['id'] as String? ?? '';
      if (id.isEmpty || !ids.add(id)) {
        throw TaxFieldError(
          '${folder.name} · Identifique cada informe com um código único.',
          folder.statement,
          'id',
          'Use um código que não se repita em outro informe.',
        );
      }
      statements.add(record);
      for (final entry in folder.entries.where((e) => e['_included'] == true)) {
        final time = entry['_time']?.toString().trim() ?? '';
        if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$').hasMatch(time)) {
          throw TaxFieldError(
            '${folder.ticker} · Informe a hora de ${entry["day"]} em HH:mm.',
            entry,
            '_time',
            'Informe a hora em HH:mm, como 14:30.',
          );
        }
        entries.add({
          ..._values(entry),
          'at': '${entry["day"]}T$time${time.length == 5 ? ":00" : ""}-03:00',
          'statement': id,
        });
      }
      for (final credit in folder.credits) {
        final unnamed = (credit['document'] ?? '').toString().trim().isEmpty;
        if (unnamed || credit['mode'] == null) {
          throw TaxFieldError(
            '${folder.ticker} · Preencha a referência e a modalidade do controle mensal.',
            credit,
            // Na ordem da tela.
            credit['mode'] == null ? 'mode' : 'document',
            credit['mode'] == null
                ? 'Escolha a modalidade.'
                : 'Informe o comprovante ou o documento.',
          );
        }
        adjustments.add({..._values(credit), 'statement': id});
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

class TaxFolder {
  TaxFolder(this.product, this.ticker, this.contract);
  final String product, ticker;
  final String? contract;
  bool included = false;
  late final TaxData statement = {
    'product': product,
    'ticker': ticker,
    'contract': contract,
  };
  final entries = <TaxData>[];
  final credits = <TaxData>[];
  String get name =>
      [ticker, product, if (contract?.isNotEmpty == true) contract].join(' · ');
  // TODO(1F.5, brapi-fonte-principal): Fundos Listados segue a regra de FIIs até
  // o titular decidir a regra por tipo de fundo.
  bool get fund => const ['FIIs', 'Fundos Listados'].contains(product);
  bool get market =>
      fund || const ['Ações BR', 'ETFs', 'BDRs'].contains(product);
  bool get units => !const [
    'Renda Fixa',
    'Tesouro',
    'Previdência / Outros',
  ].contains(product);
  bool get foreign =>
      const ['Stocks EUA', 'REITs', 'ETFs Internacionais'].contains(product);
}
