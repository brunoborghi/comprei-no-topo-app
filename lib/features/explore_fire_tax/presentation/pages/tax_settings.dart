part of 'tax_report_page.dart';

class _TaxSettings extends StatefulWidget {
  const _TaxSettings({
    required this.report,
    required this.book,
    required this.form,
    required this.start,
    required this.month,
    required this.save,
    required this.unsaved,
  });
  final TaxData report;

  /// O rascunho é do painel: ocultar os valores no meio não o perde.
  final TaxBookDraft book;
  final _PanelForm form;
  final int start, month;
  final Future<void> Function(TaxData) save;

  /// Pergunta antes de fechar com alteração.
  final ValueNotifier<bool> unsaved;
  @override
  State<_TaxSettings> createState() => _TaxSettingsState();
}

class _TaxSettingsState extends State<_TaxSettings> {
  late final book = widget.book;
  late int tab = widget.start;
  int selected = 0;
  int page = 0;
  final search = TextEditingController();
  String? error;
  _Rejection? rejection;
  bool get busy => widget.form.busy.value;
  bool instructions = false;

  @override
  void initState() {
    super.initState();
    widget.form.onSubmit = save;
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  /// Abre a aba e o registro do campo recusado. Falso quando ele não está à
  /// vista em nenhuma, como o de uma execução que saiu do extrato.
  bool reveal(TaxFieldError found) {
    bool holds(TaxData? record) => identical(record, found.record);
    if (identical(book.openings, found.record)) {
      tab = 0;
      return true;
    }
    final right = book.rights.indexWhere(holds);
    if (right >= 0) {
      tab = 2;
      selected = right;
      return found.field != 'gross' && found.field != 'fees' ||
          book.rights[right]['kind'] == 'buy' ||
          book.rights[right]['kind'] == 'sell';
    }
    for (final MapEntry(:key, :value) in book.receipts.entries) {
      if (!holds(value)) continue;
      tab = 3;
      month = key;
      return true;
    }
    final choice = book.choices.indexWhere(
      (c) => holds(book.executions[c['transaction']]),
    );
    if (choice < 0) return false;
    tab = 1;
    search.clear();
    page = choice ~/ _perPage;
    return true;
  }

  static const _perPage = 6;

  Future<void> save() async {
    if (busy || !mounted) return;
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      widget.form.busy.value = true;
      error = rejection = null;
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
    } on TaxFieldError catch (e) {
      if (mounted) {
        setState(() {
          if (reveal(e)) {
            rejection = _Rejection(e);
          } else {
            error = e.message;
          }
        });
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
      widget.form.busy.value = false;
      if (mounted) setState(() {});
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
    _TaxFieldKind kind = _TaxFieldKind.text,
    String? hint,
    _Rejection? rejection,
  }) => _TaxField(
    key: ValueKey(id),
    label: label,
    initial: initial,
    kind: kind,
    hint: hint,
    enabled: !busy,
    rejection: rejection,
    onChanged: (value) {
      onChanged(value);
      if (rejection != null) this.rejection = null;
      widget.unsaved.value = true;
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
    _TaxFieldKind kind = _TaxFieldKind.text,
    String? hint,
  }) => field(
    label,
    row[key]?.toString() ?? '',
    (v) => row[key] = v,
    id: (row, key),
    kind: kind,
    rejection: rejection?.at(row, key),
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
          kind: _TaxFieldKind.amount,
          rejection: rejection?.at(book.openings, entry.key),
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
            kind: _TaxFieldKind.amount,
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
            search.text.trim().toUpperCase(),
          ),
        )
        .toList();
    final visible = matches.skip(page * _perPage).take(_perPage);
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
      const SizedBox(height: CntSpace.x3),
      CntSearchField(
        controller: search,
        label: 'Buscar ativo ou data',
        hint: 'Código ou DD/MM/AAAA',
        onChanged: (_) => setState(() => page = 0),
      ),
      const SizedBox(height: CntSpace.x3),
      if (matches.isEmpty)
        CntEmptyState(
          kind: book.choices.isEmpty
              ? CntEmptyKind.unavailable
              : CntEmptyKind.filtered,
          size: CntStateSize.inline,
          title: book.choices.isEmpty
              ? 'Sem compras ou vendas para ajustar'
              : 'Nenhuma execução encontrada',
          onAction: book.choices.isEmpty
              ? null
              : () => setState(() {
                  search.clear();
                  page = 0;
                }),
        ),
      if (matches.length > _perPage)
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${page * _perPage + 1} a ${page * _perPage + visible.length} de ${matches.length}',
              style: t.label,
            ),
            CntPager.compact(
              page: page + 1,
              totalPages: (matches.length / _perPage).ceil(),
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
                  kind: _TaxFieldKind.amount,
                  hint: 'Usar registro',
                ),
                if (choice['sameDay'] == true || row['broker'] != null) ...[
                  const SizedBox(height: CntSpace.x1_5),
                  Text(
                    'Compra e venda no mesmo dia. Use o mesmo nome para cada corretora e a ordem dos negócios na nota.',
                    style: t.label,
                  ),
                  input(row, 'broker', 'Corretora'),
                  input(
                    row,
                    'order',
                    'Ordem da execução',
                    kind: _TaxFieldKind.integer,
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
        const SizedBox(height: CntSpace.x3),
        _RejectedFocus(
          rejection: rejection?.at(r, 'date'),
          child: CntDateField(
            key: ValueKey((r, 'date')),
            label: 'Data da execução',
            value: DateTime.tryParse(TaxBookDraft.text(r, 'date')),
            firstDate: DateTime(2025),
            lastDate: book.year == 2026
                ? DateTime.parse(book.asOf)
                : DateTime(2026, 12, 31),
            enabled: !busy,
            errorText: rejection?.at(r, 'date')?.error.fix,
            // O rascunho e a API guardam AAAA-MM-DD.
            onChanged: (day) => change(() {
              r['date'] = day.toIso8601String().split('T').first;
              if (rejection?.at(r, 'date') != null) rejection = null;
            }),
            onCleared: () => change(() => r.remove('date')),
          ),
        ),
        input(r, 'quantity', 'Quantidade', kind: _TaxFieldKind.integer),
        if (r['kind'] == 'buy' || r['kind'] == 'sell') ...[
          input(
            r,
            'gross',
            'Valor bruto total (R\$)',
            kind: _TaxFieldKind.amount,
          ),
          input(r, 'fees', 'Despesas (R\$)', kind: _TaxFieldKind.amount),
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
      ],
    );
  }
}
