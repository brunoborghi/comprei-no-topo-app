part of 'tax_report_page.dart';

class _TaxSettings extends StatefulWidget {
  const _TaxSettings({
    required this.report,
    required this.start,
    required this.month,
    required this.save,
    required this.unsaved,
  });
  final TaxData report;
  final int start, month;
  final Future<void> Function(TaxData) save;

  /// Pergunta antes de fechar com alteração.
  final ValueNotifier<bool> unsaved;
  @override
  State<_TaxSettings> createState() => _TaxSettingsState();
}

class _TaxSettingsState extends State<_TaxSettings> {
  late final book = TaxBookDraft(widget.report);
  late int tab = widget.start;
  int selected = 0;
  int page = 0;
  String filter = '';
  String? error;
  bool busy = false;
  bool instructions = false;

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
      await widget.save(book.encode());
      widget.unsaved.value = false;
      if (route?.isCurrent == true && navigator.mounted) navigator.pop();
      if (messenger.mounted) {
        messenger.showSnackBar(
          cntSnackBar(
            'Ajustes salvos e cálculo atualizado.',
            type: CntNoticeType.success,
          ),
        );
      }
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
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (!mounted || picked.isEmpty) return;
      if ((await picked.single.length() ?? 0) > 512000) {
        throw const FormatException('O limite para direitos é de 500 KB.');
      }
      final bytes = await picked.single.readAsBytes();
      if (!mounted || busy) return;
      if (bytes.length > 512000) {
        throw const FormatException('O limite para direitos é de 500 KB.');
      }
      final previous = book.rights.length;
      book.import(bytes);
      widget.unsaved.value = true;
      setState(() {
        selected = previous;
        error = null;
      });
    } on FormatException catch (e) {
      if (mounted) {
        setState(
          () => error = e.source == null
              ? e.message
              : 'Arquivo inválido. Confira o modelo de direitos.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Não foi possível abrir o arquivo JSON.');
      }
    }
  }

  Widget field(
    String label,
    String initial,
    ValueChanged<String> onChanged, {
    required Object id,
    bool decimal = false,
    String? hint,
    bool edits = true,
  }) => _TaxField(
    key: ValueKey(id),
    label: label,
    initial: initial,
    decimal: decimal,
    hint: hint,
    onChanged: (value) {
      onChanged(value);
      if (edits) widget.unsaved.value = true;
    },
  );

  /// Uma alteração do rascunho.
  void change(VoidCallback update) {
    setState(update);
    widget.unsaved.value = true;
  }

  Widget input(
    TaxData row,
    String key,
    String label, {
    bool decimal = false,
    String? hint,
  }) => field(
    label,
    row[key]?.toString() ?? '',
    (v) => row[key] = v,
    id: (row, key),
    decimal: decimal,
    hint: hint,
  );

  List<Widget> opening() {
    final t = context.cntText;
    return [
      Text('Prejuízos em 1º de janeiro de ${book.year}', style: t.bodyStrong),
      const SizedBox(height: CntSpace.x1_5),
      Text(
        book.year == 2026
            ? 'Em branco, cada modalidade traz o saldo calculado no fim de 2025. Preencha para substituir esse saldo pelo valor do seu demonstrativo.'
            : 'Informe perdas acumuladas até o fim de 2024 como valores positivos. Em branco, a projeção parte de zero e sinaliza a pendência.',
        style: t.label,
      ),
      for (final entry in TaxBookDraft.modes.entries)
        field(
          '${entry.value} (R\$)',
          book.openings[entry.key] ?? '',
          (v) => book.openings[entry.key] = v,
          id: entry.key,
          decimal: true,
          hint: book.year == 2026 ? 'Usar saldo de 2025' : 'A confirmar',
        ),
      const SizedBox(height: CntSpace.x4),
      Text(
        'Uma perda já compensada não deve ser informada novamente. Para revisar os valores de outro ano, altere o ano-calendário.',
        style: t.label,
      ),
    ];
  }

  late int month = widget.month > 0 ? widget.month : 1;
  List<Widget> receipts() {
    final t = context.cntText;
    final row = book.receipts.putIfAbsent(month, () => {});
    return [
      Text('Retenções e pagamentos', style: t.bodyStrong),
      const SizedBox(height: CntSpace.x1_5),
      Text(
        'Some o imposto retido (IRRF) nas notas de todas as corretoras, por modalidade. Informe zero quando confirmou que nada foi retido. Deixe em branco o que ainda precisa verificar.',
        style: t.label,
      ),
      const SizedBox(height: CntSpace.x3),
      CntSelectField<int>(
        label: 'Mês',
        value: month,
        options: {
          for (var i = 1; i <= int.parse(book.asOf.substring(5, 7)); i++)
            i: '${_months[i - 1]} de ${book.year}',
        },
        onChanged: (v) => setState(() => month = v),
      ),
      for (final e in TaxBookDraft.amounts.entries)
        if (e.key != 'openingSmall' || month == 1)
          input(
            row,
            e.key,
            '${e.value} (R\$)',
            decimal: true,
            hint: 'A confirmar',
          ),
      const SizedBox(height: CntSpace.x3),
      Text(
        'Use o principal do comprovante do mês, sem juros ou multa. Registre cada retenção uma única vez. O saldo inferior ao mínimo em janeiro substitui o valor calculado em dezembro.',
        style: t.label,
      ),
    ];
  }

  List<Widget> fees() {
    final t = context.cntText;
    final matches = book.choices
        .where(
          (x) => x['label'].toString().toUpperCase().contains(
            filter.toUpperCase(),
          ),
        )
        .toList();
    final visible = matches.skip(page * 6).take(6);
    return [
      CntPreferenceSwitch(
        title: 'Estimar taxas ausentes',
        value: book.estimate,
        onChanged: (v) => change(() => book.estimate = v),
      ),
      Text(
        'Usa 0,03% como aproximação em compras e vendas comuns de 2025 e 2026 com taxa zerada no extrato. A taxa efetiva depende da nota. Valores informados abaixo sempre prevalecem, inclusive zero.',
        style: t.label,
      ),
      const SizedBox(height: CntSpace.x3),
      Text('Notas de negociação', style: t.bodyStrong),
      Text(
        'Ajuste as despesas da execução sem incluir IRRF. Compras anteriores também alteram o custo médio. Apague o valor para voltar ao extrato.',
        style: t.label,
      ),
      field(
        'Buscar ativo ou data',
        filter,
        (v) => setState(() {
          filter = v;
          page = 0;
        }),
        id: 'search',
        edits: false,
        hint: 'Código ou DD/MM/AAAA',
      ),
      const SizedBox(height: CntSpace.x3),
      if (matches.isEmpty) const Text('Nenhuma execução encontrada.'),
      if (matches.length > 6)
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${page * 6 + 1} a ${page * 6 + visible.length} de ${matches.length}',
              style: t.label,
            ),
            CntPager.compact(
              page: page + 1,
              totalPages: (matches.length / 6).ceil(),
              onPageChanged: (value) => setState(() => page = value - 1),
            ),
          ],
        ),
      for (final choice in visible) ...[
        const CntDivider(gap: CntSpace.x4),
        Builder(
          builder: (context) {
            final id = choice['transaction'] as String;
            final row = book.executions.putIfAbsent(id, () => {});
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(choice['label'] as String, style: t.bodyStrong),
                Text(
                  'Despesa registrada · ${_money(choice["recordedFee"])}',
                  style: t.label,
                ),
                input(
                  row,
                  'fees',
                  'Despesa na nota (R\$)',
                  decimal: true,
                  hint: 'Usar registro',
                ),
                if (choice['sameDay'] == true || row['broker'] != null) ...[
                  const SizedBox(height: CntSpace.x1_5),
                  Text(
                    'Compra e venda no mesmo dia. Use o mesmo nome para cada corretora e a ordem dos negócios na nota.',
                    style: t.label,
                  ),
                  input(row, 'broker', 'Corretora'),
                  input(row, 'order', 'Ordem da execução', hint: '1, 2, 3…'),
                ],
              ],
            );
          },
        ),
      ],
    ];
  }

  List<Widget> rights() {
    final t = context.cntText;
    final r = book.rights.isEmpty ? null : book.rights[selected];
    final suggested = widget.report['assessment']['suggestedRights'] as int?;
    return [
      Text('Direitos de subscrição', style: t.bodyStrong),
      Text(
        'Registre o crédito ou a compra e, em seguida, cada venda ou vencimento entre 2025 e 2026. Use apenas direitos que não estejam no extrato.',
        style: t.label,
      ),
      const SizedBox(height: CntSpace.x2),
      Wrap(
        spacing: CntSpace.x2,
        runSpacing: CntSpace.x1_5,
        children: [
          CntButton.secondary(
            label: 'Adicionar',
            icon: CntIcons.register,
            onPressed: () => change(() {
              selected = book.rights.length;
              book.rights.add({'kind': 'grant'});
            }),
          ),
          CntButton.ghost(
            label: 'Importar JSON',
            icon: CntIcons.upload,
            onPressed: pick,
          ),
          CntButton.ghost(
            label: instructions ? 'Ocultar modelo' : 'Ver modelo',
            onPressed: () => setState(() => instructions = !instructions),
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
      if (suggested != null &&
          !book.rights.any((x) => x['ticker'] == 'VAMO1')) ...[
        const SizedBox(height: CntSpace.x3),
        Text(
          'VAMO1 · $suggested direitos previstos. Confirme a quantidade, a data do crédito e a referência no extrato.',
          style: t.label,
        ),
        CntButton.ghost(
          label: 'Usar quantidade prevista',
          size: CntControlSize.sm,
          onPressed: () => change(() {
            selected = book.rights.length;
            book.rights.add({
              'kind': 'grant',
              'quantity': '$suggested',
              'ticker': 'VAMO1',
            });
          }),
        ),
      ],
      if (r != null) ...[
        const CntDivider(gap: CntSpace.x6),
        CntSelectField<int>(
          label: 'Movimento · ${book.rights.length} no total',
          value: selected,
          options: {
            for (final (i, x) in book.rights.indexed)
              i: '${i + 1} · ${x["ticker"] ?? ""} · ${TaxBookDraft.kinds[x["kind"]]}',
          },
          onChanged: (i) => setState(() => selected = i),
        ),
        const SizedBox(height: CntSpace.x3),
        CntSelectField<String>(
          label: 'Natureza',
          options: TaxBookDraft.kinds,
          value: r['kind'] as String,
          onChanged: (v) => change(() {
            r['kind'] = v;
            if (v == 'grant' || v == 'expire') {
              r.remove('fees');
              r.remove('gross');
            }
          }),
        ),
        input(r, 'ticker', 'Código do direito', hint: 'ABCD1'),
        input(
          r,
          'reference',
          'Referência única da execução',
          hint: 'Nota e número da execução',
        ),
        input(r, 'date', 'Data (AAAA-MM-DD)'),
        input(r, 'quantity', 'Quantidade'),
        if (r['kind'] == 'buy' || r['kind'] == 'sell') ...[
          input(r, 'gross', 'Valor bruto total (R\$)', decimal: true),
          input(r, 'fees', 'Despesas (R\$)', decimal: true),
        ],
        const SizedBox(height: CntSpace.x3),
        CntButton.quiet(
          label: 'Remover este movimento',
          icon: CntIcons.delete,
          size: CntControlSize.sm,
          onPressed: () => change(() {
            book.rights.removeAt(selected);
            selected = 0;
          }),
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
            (id: 3, label: 'Retido e pago'),
          ],
          selected: tab,
          onChanged: (v) => setState(() => tab = v),
        ),
        const SizedBox(height: CntSpace.x4),
        ...switch (tab) {
          0 => opening(),
          1 => fees(),
          2 => rights(),
          _ => receipts(),
        },
        const CntDivider(gap: CntSpace.x8),
        Text(
          'Salvar atualiza os cálculos fiscais desta carteira, inclusive os meses seguintes. O extrato e o patrimônio permanecem iguais.',
          style: t.label,
        ),
        if (error != null) ...[
          const SizedBox(height: CntSpace.x3),
          CntNotice(type: CntNoticeType.error, message: error!),
        ],
        const SizedBox(height: CntSpace.x4),
        CntActionBar(
          primary: CntButton(
            label: 'Salvar e recalcular',
            loadingLabel: 'Salvando…',
            loading: busy,
            onPressed: save,
          ),
          secondary: CntButton.secondary(
            label: 'Cancelar',
            onPressed: busy ? null : () => Navigator.of(context).maybePop(),
          ),
        ),
      ],
    );
  }
}
