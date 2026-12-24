import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

typedef LedgerData = Map<String, dynamic>;

class LedgerPanel extends StatefulWidget {
  const LedgerPanel({
    super.key,
    required this.dio,
    required this.initialView,
    required this.masked,
    this.year,
  });
  final Dio dio;
  final String initialView;
  final bool masked;
  final int? year;
  @override
  State<LedgerPanel> createState() => _LedgerPanelState();
}

class _LedgerPanelState extends State<LedgerPanel> {
  late String view = widget.initialView;
  final search = TextEditingController();
  final filters = <String, String>{};
  final history = <String?>[];
  Timer? debounce;
  CancelToken? token;
  int request = 0;
  LedgerData? data;
  String? error;
  bool busy = false;
  final money = NumberFormat.simpleCurrency(locale: 'pt_BR');
  String amount(dynamic n) => n == null
      ? 'Sem cobertura'
      : widget.masked
      ? '••••'
      : money.format(n);
  @override
  void initState() {
    super.initState();
    if (widget.year != null) {
      filters['from'] = '${widget.year}-01-01';
      filters['to'] = '${widget.year}-12-31';
    }
    if (view == 'income') filters['status'] = 'Pago';
  }

  @override
  void dispose() {
    request++;
    token?.cancel();
    debounce?.cancel();
    search.dispose();
    super.dispose();
  }

  void reset() {
    debounce?.cancel();
    token?.cancel();
    request++;
    setState(() {
      data = null;
      error = null;
      busy = true;
      history.clear();
    });
    debounce = Timer(const Duration(milliseconds: 300), () => load());
  }

  Future<void> load({
    String? cursor,
    bool export = false,
    bool back = false,
  }) async {
    final current = ++request;
    token?.cancel();
    token = CancelToken();
    final previous = data;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final response = await widget.dio.get<LedgerData>(
        '/api/v1/portfolio/ledger',
        cancelToken: token,
        queryParameters: {
          'view': view,
          ...filters,
          if (search.text.trim().isNotEmpty) 'q': search.text.trim(),
          'cursor': ?cursor,
          if (export) 'exportQuery': previous!['queryId'],
        },
      );
      if (!mounted || current != request) return;
      final result = response.data!;
      if ((export || cursor != null || back) &&
          result['queryId'] != previous?['queryId']) {
        throw StateError('restart');
      }
      if (export) {
        if (widget.masked ||
            result['complete'] != true ||
            result['totalCount'] != (result['rows'] as List).length) {
          throw StateError('restart');
        }
        await FilePicker.saveFile(
          fileName: 'extrato-$view-${result["revision"]}.csv',
          bytes: utf8.encode(ledgerCsv(result)),
          mimeType: 'text/csv',
        );
      } else {
        if (back) {
          history.removeLast();
        } else if (cursor == null) {
          history.clear();
        }
        if (!back) history.add(cursor);
        data = result;
      }
    } catch (e) {
      if (!mounted || current != request) return;
      data = null;
      history.clear();
      error = e is DioException && e.response?.statusCode == 400
          ? 'Revise as datas e os filtros.'
          : 'Consulta interrompida ou carteira atualizada. Reinicie a consulta.';
    } finally {
      if (mounted && current == request) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = data;
    return ExpansionTile(
      title: const Text('Consultar histórico na API'),
      subtitle: const Text(
        'Filtros independentes. O resumo local abaixo pode estar limitado.',
      ),
      onExpansionChanged: (open) {
        if (open && data == null && !busy) load();
      },
      children: [
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'transactions', label: Text('Movimentos')),
            ButtonSegment(value: 'income', label: Text('Renda')),
            ButtonSegment(value: 'rights', label: Text('Direitos')),
          ],
          showSelectedIcon: false,
          selected: {view},
          onSelectionChanged: (v) {
            view = v.single;
            filters.clear();
            if (view == 'income') filters['status'] = 'Pago';
            search.clear();
            reset();
          },
        ),
        TextField(
          controller: search,
          onChanged: (_) => reset(),
          decoration: InputDecoration(
            labelText: 'Buscar ativo, tipo ou ID',
            suffixIcon: IconButton(
              tooltip: 'Limpar busca',
              icon: const Icon(Icons.clear),
              onPressed: () {
                search.clear();
                reset();
              },
            ),
          ),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final entry in const {
              'from': 'De (AAAA-MM-DD)',
              'to': 'Até (AAAA-MM-DD)',
              'instrument': 'Ativo',
              'assetClass': 'Classe',
              'source': 'Origem',
              'status': 'Status',
            }.entries)
              SizedBox(
                width: 180,
                child: TextFormField(
                  key: ValueKey(view + entry.key),
                  initialValue: filters[entry.key],
                  decoration: InputDecoration(labelText: entry.value),
                  onChanged: (s) {
                    if (s.trim().isEmpty) {
                      filters.remove(entry.key);
                    } else {
                      filters[entry.key] = s.trim();
                    }
                    reset();
                  },
                ),
              ),
          ],
        ),
        if (busy) const LinearProgressIndicator(),
        if (error != null) ...[
          Text(error!),
          TextButton(onPressed: () => load(), child: const Text('Reiniciar')),
        ],
        if (result != null) ...[
          const SizedBox(height: 16),
          Text(
            'Revisão ${result["revision"]} · Desde ${result["coverageStart"] ?? "—"} · ${result["knownCount"]} registros conhecidos',
          ),
          Text(
            'Soma dos valores conhecidos · ${amount(result["knownAmountBrl"])}',
          ),
          Text(
            view == 'transactions'
                ? 'Valores por lançamento, sem compensar saídas.'
                : view == 'rights'
                ? 'Por data-base. Direitos não se somam à renda.'
                : 'Por data de pagamento.',
          ),
          if (result['complete'] != true)
            const Text(
              'Cobertura parcial. Meses sem dados não indicam ausência de pagamentos. Exportação indisponível.',
            ),
          ExpansionTile(
            title: const Text('Totais mensais'),
            children: [
              for (final m in result['months'] as List)
                Text('${m["month"]} · ${amount(m["amountBrl"])}'),
            ],
          ),
          for (final row in result['rows'] as List)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${row["instrument"]} · ${row["type"]} · ${amount(row["amountBrl"])}',
              ),
              subtitle: Text(
                '${row["date"]} · ${row["source"]} · ${row["status"]}',
              ),
            ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                tooltip: 'Anterior',
                onPressed: busy || history.length < 2
                    ? null
                    : () =>
                          load(cursor: history[history.length - 2], back: true),
                icon: const Icon(Icons.chevron_left),
              ),
              Text('Página ${history.length}'),
              IconButton(
                tooltip: 'Próxima',
                onPressed: busy || result['nextCursor'] == null
                    ? null
                    : () => load(cursor: result['nextCursor'] as String),
                icon: const Icon(Icons.chevron_right),
              ),
              TextButton(
                onPressed: busy || widget.masked || result['complete'] != true
                    ? null
                    : () => load(export: true),
                child: const Text('Exportar consulta em CSV'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

String ledgerCsv(LedgerData result) {
  String field(dynamic value) {
    var text = (value ?? '')
        .toString()
        .replaceAll(RegExp(r'[\r\n\t]'), ' ')
        .replaceAll('"', '""');
    if (value is! num && RegExp(r'^\s*[=+@-]').hasMatch(text)) text = "'$text";
    return '"$text"';
  }

  const columns = [
    'id',
    'date',
    'instrument',
    'assetClass',
    'type',
    'source',
    'status',
    'amountBrl',
  ];
  return [
    '\uFEFFrevision;queryId;${columns.join(';')}',
    for (final row in result['rows'] as List)
      [
        result['revision'],
        result['queryId'],
        for (final key in columns) row[key],
      ].map(field).join(';'),
  ].join('\r\n');
}
