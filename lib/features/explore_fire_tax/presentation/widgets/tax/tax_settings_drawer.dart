import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_draft_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_format_helpers.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class TaxSettingsDrawer extends StatefulWidget {
  const TaxSettingsDrawer({
    super.key,
    required this.report,
    required this.start,
    required this.month,
    required this.save,
    required this.pickJson,
  });

  final TaxReportEntity report;
  final int start;
  final int month;
  final Future<Result<TaxReportEntity>> Function(TaxInputsEntity) save;
  final Future<Result<Uint8List?>> Function({
    required int maxBytes,
    required String limitExceededMessage,
  })
  pickJson;

  @override
  State<TaxSettingsDrawer> createState() => _TaxSettingsDrawerState();
}

class _TaxSettingsDrawerState extends State<TaxSettingsDrawer> {
  late final book = TaxBookDraft(widget.report);
  late int tab = widget.start;
  int selected = 0;
  int page = 0;
  String filter = '';
  String? error;
  bool busy = false;
  bool instructions = false;
  late int month = widget.month > 0 ? widget.month : 1;

  Future<void> save() async {
    if (busy) return;
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final encoded = book.encode();
      final outcome = await widget.save(encoded);
      outcome.fold(
        onSuccess: (_) {
          if (route?.isCurrent == true && navigator.mounted) navigator.pop();
          if (messenger.mounted) {
            messenger.showSnackBar(
              cntSnackBar(
                'Ajustes salvos e apuração atualizada.',
                type: CntNoticeType.success,
              ),
            );
          }
        },
        onFailure: (failure) {
          if (mounted) setState(() => error = failure.message);
        },
      );
    } on FormatException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Não foi possível salvar. Confira os dados e tente novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> pick() async {
    final picked = await widget.pickJson(
      maxBytes: 512000,
      limitExceededMessage: 'O limite para direitos é de 500 KB.',
    );
    if (!mounted || busy) return;
    picked.fold(
      onSuccess: (bytes) {
        if (bytes == null) return;
        try {
          final previous = book.rights.length;
          book.import(bytes);
          setState(() {
            selected = previous;
            error = null;
          });
        } on FormatException catch (e) {
          setState(
            () => error = e.source == null
                ? e.message
                : 'Arquivo inválido. Confira o modelo de direitos.',
          );
        } catch (_) {
          setState(() => error = 'Não foi possível abrir o arquivo JSON.');
        }
      },
      onFailure: (failure) => setState(() => error = failure.message),
    );
  }

  Widget _field(
    String label,
    String initial,
    ValueChanged<String> onChanged, {
    required Object id,
    bool decimal = false,
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: CntFieldWell(
      label: label,
      child: TextFormField(
        key: ValueKey(id),
        initialValue: initial,
        keyboardType: decimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        autocorrect: false,
        enableSuggestions: false,
        onChanged: onChanged,
        decoration: InputDecoration(
          border: InputBorder.none,
          isDense: true,
          hintText: hint,
        ),
      ),
    ),
  );

  List<Widget> _opening() {
    final t = context.cntText;
    return [
      Text('Prejuízos em 1º de janeiro de ${book.year}', style: t.bodySemiBold),
      const SizedBox(height: 6),
      Text(
        book.year == 2026
            ? 'Em branco, cada modalidade traz o saldo calculado no fim de 2025. Preencha para substituir esse saldo pelo valor do seu demonstrativo.'
            : 'Informe perdas acumuladas até o fim de 2024 como valores positivos. Em branco, a projeção parte de zero e sinaliza a pendência.',
        style: t.label,
      ),
      for (final entry in TaxBookDraft.modes.entries)
        _field(
          '${entry.value} (R\$)',
          book.openings[entry.key] ?? '',
          (v) => book.openings[entry.key] = v,
          id: entry.key,
          decimal: true,
          hint: book.year == 2026 ? 'Usar saldo de 2025' : 'A confirmar',
        ),
      const SizedBox(height: 14),
      Text(
        'Uma perda já compensada não deve ser informada novamente. Para revisar os valores de outro ano, altere o ano-calendário.',
        style: t.label,
      ),
    ];
  }

  List<Widget> _receipts() {
    final t = context.cntText;
    final row = book.receipts.putIfAbsent(month, TaxReceiptDraft.new);
    return [
      Text('Retenções e pagamentos', style: t.bodySemiBold),
      const SizedBox(height: 6),
      Text(
        'Some o IRRF efetivamente retido nas notas de todas as corretoras, por modalidade. Informe zero quando confirmou que nada foi retido. Deixe em branco o que ainda precisa verificar.',
        style: t.label,
      ),
      const SizedBox(height: 12),
      CntSelectField<int>(
        label: 'Mês de apuração',
        value: month,
        options: {
          for (var i = 1; i <= int.parse(book.asOf.substring(5, 7)); i++)
            i: '${TaxFormatHelpers.shortMonths[i - 1]} de ${book.year}',
        },
        onChanged: (v) => setState(() => month = v),
      ),
      for (final e in TaxBookDraft.amounts.entries)
        if (e.key != 'openingSmall' || month == 1)
          _field(
            '${e.value} (R\$)',
            row.read(e.key),
            (v) => row.write(e.key, v),
            id: (row, e.key),
            decimal: true,
            hint: 'A confirmar',
          ),
      const SizedBox(height: 12),
      Text(
        'Use o principal do comprovante do mês, sem juros ou multa. Registre cada retenção uma única vez. O saldo inferior ao mínimo em janeiro substitui o valor calculado em dezembro.',
        style: t.label,
      ),
    ];
  }

  List<Widget> _fees() {
    final t = context.cntText;
    final matches = book.choices
        .where((x) => x.label.toUpperCase().contains(filter.toUpperCase()))
        .toList();
    final visible = matches.skip(page * 6).take(6);
    return [
      CntPreferenceSwitch(
        title: 'Estimar taxas ausentes',
        value: book.estimate,
        onChanged: (v) => setState(() => book.estimate = v),
      ),
      Text(
        'Usa 0,03% como aproximação em compras e vendas comuns de 2025 e 2026 com taxa zerada no extrato. A taxa efetiva depende da nota. Valores informados abaixo sempre prevalecem, inclusive zero.',
        style: t.label,
      ),
      const SizedBox(height: 12),
      Text('Notas de negociação', style: t.bodySemiBold),
      Text(
        'Ajuste as despesas da execução sem incluir IRRF. Compras anteriores também alteram o custo médio. Apague o valor para voltar ao extrato.',
        style: t.label,
      ),
      _field(
        'Buscar ativo ou data',
        filter,
        (v) => setState(() {
          filter = v;
          page = 0;
        }),
        id: 'search',
        hint: 'Código ou DD/MM/AAAA',
      ),
      const SizedBox(height: 12),
      if (matches.isEmpty) const Text('Nenhuma execução encontrada.'),
      if (matches.length > 6)
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              tooltip: 'Página anterior',
              onPressed: page == 0 ? null : () => setState(() => page--),
              icon: const Icon(LucideIcons.chevronLeft, size: 16),
            ),
            Text(
              '${page * 6 + 1} a ${page * 6 + visible.length} de ${matches.length}',
              style: t.label,
            ),
            IconButton(
              tooltip: 'Próxima página',
              onPressed: (page + 1) * 6 >= matches.length
                  ? null
                  : () => setState(() => page++),
              icon: const Icon(LucideIcons.chevronRight, size: 16),
            ),
          ],
        ),
      for (final choice in visible) ...[
        const Divider(height: 18),
        Builder(
          builder: (context) {
            final row = book.executions.putIfAbsent(
              choice.transaction,
              TaxExecutionDraft.new,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(choice.label, style: t.bodySemiBold),
                Text(
                  'Despesa registrada · ${TaxFormatHelpers.formatMoney(choice.recordedFee)}',
                  style: t.label,
                ),
                _field(
                  'Despesa na nota (R\$)',
                  row.fees,
                  (v) => row.fees = v,
                  id: (row, 'fees'),
                  decimal: true,
                  hint: 'Usar registro',
                ),
                if (choice.sameDay || row.hasBrokerOverride) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Compra e venda no mesmo dia. Use o mesmo nome para cada corretora e a ordem dos negócios na nota.',
                    style: t.label,
                  ),
                  _field(
                    'Corretora',
                    row.broker,
                    (v) => row.broker = v,
                    id: (row, 'broker'),
                  ),
                  _field(
                    'Ordem da execução',
                    row.order,
                    (v) => row.order = v,
                    id: (row, 'order'),
                    hint: '1, 2, 3…',
                  ),
                ],
              ],
            );
          },
        ),
      ],
    ];
  }

  List<Widget> _rights() {
    final t = context.cntText;
    final r = book.rights.isEmpty ? null : book.rights[selected];
    final suggested = widget.report.assessment?.suggestedRights;
    return [
      Text('Direitos de subscrição', style: t.bodySemiBold),
      Text(
        'Registre o crédito ou a compra e, em seguida, cada venda ou vencimento entre 2025 e 2026. Use apenas direitos que não estejam no extrato.',
        style: t.label,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          OutlinedButton.icon(
            onPressed: () => setState(() {
              selected = book.rights.length;
              book.rights.add(TaxRightDraft(kind: 'grant'));
            }),
            icon: const Icon(LucideIcons.plus, size: 16),
            label: const Text('Adicionar'),
          ),
          TextButton.icon(
            onPressed: pick,
            icon: const Icon(LucideIcons.upload, size: 16),
            label: const Text('Importar JSON'),
          ),
          TextButton(
            onPressed: () => setState(() => instructions = !instructions),
            child: Text(instructions ? 'Ocultar modelo' : 'Ver modelo'),
          ),
        ],
      ),
      if (instructions) ...[
        Text(
          'Uma lista com até 1.000 movimentos. Use grant para crédito, buy para compra, sell para venda e expire para vencimento. Cada referência identifica uma execução. Exemplo fictício',
          style: t.label,
        ),
        const SelectableText(
          '[{"reference":"nota-1","date":"2026-03-11","ticker":"ABCD1","kind":"grant","quantity":10,"gross":0,"fees":0},{"reference":"nota-2","date":"2026-03-12","ticker":"ABCD1F","kind":"sell","quantity":10,"gross":15.50,"fees":0.01}]',
        ),
      ],
      if (suggested != null && !book.rights.any((x) => x.ticker == 'VAMO1')) ...[
        const SizedBox(height: 10),
        Text(
          'VAMO1 · $suggested direitos previstos. Confirme a quantidade, a data do crédito e a referência no extrato.',
          style: t.label,
        ),
        TextButton(
          onPressed: () => setState(() {
            selected = book.rights.length;
            book.rights.add(
              TaxRightDraft(
                kind: 'grant',
                quantity: '$suggested',
                ticker: 'VAMO1',
              ),
            );
          }),
          child: const Text('Usar quantidade prevista'),
        ),
      ],
      if (r != null) ...[
        const Divider(height: 26),
        CntSelectField<int>(
          label: 'Movimento · ${book.rights.length} no total',
          value: selected,
          options: {
            for (final (i, x) in book.rights.indexed)
              i: '${i + 1} · ${x.ticker} · ${TaxBookDraft.kinds[x.kind]}',
          },
          onChanged: (i) => setState(() => selected = i),
        ),
        const SizedBox(height: 10),
        CntSelectField<String>(
          label: 'Natureza',
          options: TaxBookDraft.kinds,
          value: r.kind,
          onChanged: (v) => setState(() {
            r.kind = v;
            if (v == 'grant' || v == 'expire') {
              r.clearMonetary();
            }
          }),
        ),
        _field(
          'Código do direito',
          r.ticker,
          (v) => r.ticker = v,
          id: (r, 'ticker'),
          hint: 'ABCD1',
        ),
        _field(
          'Referência única da execução',
          r.reference,
          (v) => r.reference = v,
          id: (r, 'reference'),
          hint: 'Nota e número da execução',
        ),
        _field(
          'Data (AAAA-MM-DD)',
          r.date,
          (v) => r.date = v,
          id: (r, 'date'),
        ),
        _field(
          'Quantidade',
          r.quantity,
          (v) => r.quantity = v,
          id: (r, 'quantity'),
        ),
        if (r.kind == 'buy' || r.kind == 'sell') ...[
          _field(
            'Valor bruto total (R\$)',
            r.gross,
            (v) => r.gross = v,
            id: (r, 'gross'),
            decimal: true,
          ),
          _field(
            'Despesas (R\$)',
            r.fees,
            (v) => r.fees = v,
            id: (r, 'fees'),
            decimal: true,
          ),
        ],
        TextButton(
          onPressed: () => setState(() {
            book.rights.removeAt(selected);
            selected = 0;
          }),
          child: const Text('Remover este movimento'),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntUnderlineTabs<int>.labels(
          items: const [
            (id: 0, label: 'Prejuízos'),
            (id: 1, label: 'Despesas'),
            (id: 2, label: 'Direitos'),
            (id: 3, label: 'IRRF e DARF'),
          ],
          selected: tab,
          onChanged: (v) => setState(() => tab = v),
        ),
        const SizedBox(height: 16),
        ...switch (tab) {
          0 => _opening(),
          1 => _fees(),
          2 => _rights(),
          _ => _receipts(),
        },
        const Divider(height: 28),
        Text(
          'Salvar atualiza os cálculos fiscais desta carteira, inclusive os meses seguintes. O extrato e o patrimônio permanecem iguais.',
          style: t.label,
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              error!,
              style: t.body.copyWith(color: context.cnt.warning),
            ),
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: busy ? null : save,
          child: Text(busy ? 'Salvando…' : 'Salvar e recalcular'),
        ),
      ],
    );
  }
}
