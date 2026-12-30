import 'dart:convert';

import 'package:flutter/services.dart';

import 'tax_data.dart';
import 'tax_draft.dart';

/// Detached edit buffer. A cancelled drawer never mutates the loaded report.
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
  final int year, version;
  final String asOf;
  final List<TaxData> choices;
  final openings = <String, String>{};
  final others = <TaxData>[];
  final executions = <String, TaxData>{};
  final rights = <TaxData>[];
  final receipts = <int, TaxData>{};
  final previousReceipts = <TaxData>[];
  static const amounts = {
    'common': 'IRRF em operações comuns',
    'dayTrade': 'IRRF em day trade',
    'fii': 'IRRF em FIIs',
    'paid': 'Principal pago no DARF 6015',
    'openingSmall': 'Saldo anterior inferior a R\$ 10',
  };
  bool estimate = false;
  TaxBookDraft(TaxData report)
    : year = report['year'] as int,
      asOf = report['asOf'] as String,
      choices = (report['assessment']['choices'] as List).cast<TaxData>(),
      version = report['assessment']['inputs']['version'] as int {
    final data = report['assessment']['inputs'] as TaxData;
    estimate = data['estimateFees'] == true;
    for (final r in (data['openings'] as List).cast<TaxData>()) {
      if (r['year'] == year) {
        openings[r['mode'] as String] = money(r['loss'] as num?);
      } else {
        others.add({...r});
      }
    }
    for (final e in (data['executions'] as List).cast<TaxData>()) {
      executions[e['transaction'] as String] = {
        'fees': money(e['fees'] as num?),
        'broker': e['broker'] ?? '',
        'order': e['order']?.toString() ?? '',
      };
    }
    for (final r in (data['receipts'] as List? ?? const []).cast<TaxData>()) {
      if (r['year'] == year) {
        receipts[r['month'] as int] = {
          for (final k in amounts.keys) k: money(r[k] as num?),
        };
      } else {
        previousReceipts.add({...r});
      }
    }
    for (final r in (data['rights'] as List).cast<TaxData>()) {
      rights.add(fromJson(r));
    }
  }
  static String money(num? v) =>
      v == null ? '' : v.toStringAsFixed(2).replaceAll('.', ',');
  static TaxData fromJson(TaxData r) => {
    ...r,
    'gross': money(r['gross'] as num?),
    'fees': money(r['fees'] as num?),
    'quantity': '${r["quantity"]}',
  };
  static String text(TaxData r, String key) => (r[key] as String? ?? '').trim();
  void import(List<int> bytes) {
    final raw = jsonDecode(utf8.decode(bytes));
    if (raw is! List || raw.isEmpty || rights.length + raw.length > 1000) {
      throw const FormatException(
        'Use uma lista JSON de até 1.000 movimentos de direitos.',
      );
    }
    final copy = <TaxData>[];
    final references = rights
        .map((r) => text(r, 'reference').toUpperCase())
        .toSet();
    for (final r in raw) {
      if (r is! TaxData ||
          r['reference'] is! String ||
          r['date'] is! String ||
          r['ticker'] is! String ||
          !kinds.containsKey(r['kind']) ||
          r['quantity'] is! int ||
          r['gross'] is! num ||
          r['fees'] is! num ||
          [r['gross'], r['fees']].cast<num>().any(
            (v) =>
                v < 0 ||
                v > 999999999999.99 ||
                num.parse(v.toStringAsFixed(2)) != v,
          )) {
        throw FormatException(
          'Confira a linha ${copy.length + 1}. Valores em reais aceitam duas casas decimais.',
        );
      }
      final item = fromJson(r);
      right(item, copy.length + 1);
      if (!references.add(text(item, 'reference').toUpperCase())) {
        throw FormatException(
          'Referência duplicada na linha ${copy.length + 1}.',
        );
      }
      copy.add(item);
    }
    rights.addAll(copy);
  }

  TaxData right(TaxData r, int index) {
    final ticker = text(r, 'ticker').toUpperCase(),
        date = text(r, 'date'),
        reference = text(r, 'reference');
    Never fail(String field, String fix) => throw TaxFieldError(
      'Revise o direito $index. Use a data de execução, uma referência única e os valores da nota.',
      r,
      field,
      fix,
    );
    if (!RegExp(r'^[A-Z0-9]{4}[12]F?$').hasMatch(ticker)) {
      fail('ticker', 'Use o código do direito, como ABCD1.');
    }
    if (reference.isEmpty || reference.length > 80) {
      fail('reference', 'Informe uma referência de até 80 caracteres.');
    }
    final day = DateTime.tryParse(date);
    if (day == null ||
        day.toIso8601String().split('T').first != date ||
        day.year < 2025 ||
        day.year > 2026 ||
        date.compareTo(asOf) > 0 && day.year == year) {
      fail(
        'date',
        'Informe a data da execução, em 2025 ou 2026, até a data do relatório.',
      );
    }
    final qty = int.tryParse(text(r, 'quantity'));
    if (qty == null || qty <= 0 || qty > 100000000) {
      fail('quantity', 'Informe um número inteiro maior que zero.');
    }
    final zero = r['kind'] == 'grant' || r['kind'] == 'expire';
    num amount(String key) {
      final value = TaxDraft.read(r, key);
      if (zero) {
        if (value != null && value != 0) {
          fail(key, 'Este movimento não tem valor em reais.');
        }
        return 0;
      }
      if (value == null) {
        fail(key, 'Informe o valor da nota. Use zero se foi confirmado.');
      }
      return value;
    }

    final gross = amount('gross');
    if (!zero && gross <= 0) fail('gross', 'Informe um valor maior que zero.');
    final fees = amount('fees');
    return {
      'reference': reference,
      'date': date,
      'ticker': ticker,
      'kind': r['kind'],
      'quantity': qty,
      'gross': gross,
      'fees': fees,
    };
  }

  TaxData encode() {
    final january = receipts[1] ?? {};
    if ((TaxDraft.read(january, 'openingSmall') ?? 0) >= 10) {
      throw TaxFieldError(
        'Apenas valores inferiores a R\$ 10 podem passar ao mês seguinte.',
        january,
        'openingSmall',
        'Use um valor menor que R\$ 10.',
      );
    }
    final edited = <TaxData>[];
    for (final e in executions.entries) {
      final fees = TaxDraft.read(e.value, 'fees');
      final broker = text(e.value, 'broker'), order = text(e.value, 'order');
      if (fees == null && broker.isEmpty && order.isEmpty) continue;
      if (broker.isEmpty != order.isEmpty ||
          order.isNotEmpty && (int.tryParse(order) ?? 0) <= 0) {
        throw TaxFieldError(
          'Informe a corretora e a ordem da execução em conjunto.',
          e.value,
          broker.isEmpty ? 'broker' : 'order',
          broker.isEmpty
              ? 'Informe a corretora desta ordem.'
              : 'Informe a ordem da execução, a partir de 1.',
        );
      }
      edited.add({
        'transaction': e.key,
        'fees': fees,
        'broker': broker.isEmpty ? null : broker,
        'order': int.tryParse(order),
      });
    }
    return {
      'version': version,
      'estimateFees': estimate,
      'openings': [
        ...others,
        for (final key in modes.keys)
          if (TaxDraft.read(openings, key) case final num n)
            {'year': year, 'mode': key, 'loss': n},
      ],
      'executions': edited,
      'receipts': [
        ...previousReceipts,
        for (final e in receipts.entries)
          if (amounts.keys.any((k) => text(e.value, k).isNotEmpty))
            {
              'year': year,
              'month': e.key,
              for (final k in amounts.keys) k: TaxDraft.read(e.value, k),
            },
      ],
      'rights': [for (final (i, r) in rights.indexed) right(r, i + 1)],
    };
  }
}

/// Hora em HH:mm, com segundos quando a nota traz. A máscara põe os dois-pontos.
class TaxTimeFormatter extends TextInputFormatter {
  const TaxTimeFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits(String text) => text.replaceAll(RegExp(r'\D'), '');
    String mask(String all) {
      final kept = all.length > 6 ? all.substring(0, 6) : all;
      return [
        for (var i = 0; i < kept.length; i += 2)
          kept.substring(i, i + 2 > kept.length ? kept.length : i + 2),
      ].join(':');
    }

    final text = mask(digits(newValue.text));
    final before = newValue.selection.isValid
        ? newValue.text.substring(0, newValue.selection.end)
        : newValue.text;
    final cursor = mask(digits(before)).length;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}
