part of 'tax_report_page.dart';

class _Ledger extends StatefulWidget {
  const _Ledger({
    super.key,
    required this.rows,
    required this.section,
    required this.month,
    required this.reviewed,
    required this.onReview,
    required this.clearMonth,
    required this.export,
    required this.modern,
  });
  final List<TaxData> rows;
  final TaxData section;
  final int month;
  final Set<TaxData> reviewed;
  final ValueChanged<TaxData> onReview;
  final VoidCallback clearMonth, export;
  final bool modern;
  @override
  State<_Ledger> createState() => _LedgerState();
}

class _LedgerState extends State<_Ledger> {
  final query = TextEditingController();
  String product = '', kind = '', status = '';
  bool alphabetical = false;
  late final classes = choices('product');
  late final kinds = choices('kind');

  List<String> choices(String key) =>
      widget.rows
          .map((r) => _origin(r)[key])
          .whereType<String>()
          .where((v) => v.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  void clear() {
    setState(() {
      query.clear();
      product = kind = status = '';
      alphabetical = false;
    });
  }

  bool accepts(TaxData row) {
    final origin = _origin(row);
    if (widget.month != 0 && origin['month'] != widget.month) return false;
    if (product.isNotEmpty && product != origin['product']) return false;
    if (kind.isNotEmpty && kind != origin['kind']) return false;
    if (status == 'reviewed' && !widget.reviewed.contains(row)) return false;
    if (status == 'open' && widget.reviewed.contains(row)) return false;
    if (status == 'matched' && row['status'] != 'matched') return false;
    if (status == 'issue' && row['status'] != 'incomplete') return false;
    final search = query.text.trim().toLowerCase();
    return search.isEmpty ||
        [
          row['title'],
          row['detail'],
          origin['payer'],
          origin['mode'],
        ].join(' ').toLowerCase().contains(search);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final title = widget.section['title'];
    final list = widget.rows.where(accepts).toList();
    if (alphabetical) {
      String name(TaxData row) =>
          (_origin(row)['ticker'] ?? row['title']).toString();
      list.sort((a, b) {
        final order = name(a).compareTo(name(b));
        return order != 0
            ? order
            : a['title'].toString().compareTo(b['title'].toString());
      });
    }
    final active =
        product != '' ||
        kind != '' ||
        status != '' ||
        query.text.isNotEmpty ||
        alphabetical;
    final filters = [
      TextField(
        controller: query,
        onChanged: (_) => setState(() {}),
        style: t.body,
        decoration: InputDecoration(
          prefixIcon: const Icon(LucideIcons.search, size: 17),
          hintText: 'Buscar ativo, fonte ou nota',
          suffixIcon: query.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpar busca',
                  icon: const Icon(LucideIcons.x, size: 16),
                  onPressed: () => setState(query.clear),
                ),
        ),
      ),
      if (classes.length > 1)
        CntSelectField<String>(
          label: 'Classe',
          options: {'': 'Todas', for (final s in classes) s: s},
          value: product,
          onChanged: (x) => setState(() => product = x),
        ),
      if (kinds.length > 1)
        CntSelectField<String>(
          label: 'Natureza',
          options: {'': 'Todas', for (final s in kinds) s: s},
          value: kind,
          onChanged: (x) => setState(() => kind = x),
        ),
      CntSelectField<String>(
        label: 'Revisão',
        options: {
          '': 'Todos',
          'open': 'Por revisar',
          'reviewed': 'Revisados',
          if (widget.rows.any((r) => r['status'] == 'matched'))
            'matched': 'Sem diferença',
          if (widget.rows.any((r) => r['status'] == 'incomplete'))
            'issue': 'A conferir',
        },
        value: status,
        onChanged: (x) => setState(() => status = x),
      ),
    ];
    final intro = switch (title) {
      'Renda variável' => 'Vendas por ativo e mês',
      'Bens e Direitos' => 'Posições para a declaração',
      'Rendimentos' => 'Proventos e resgates',
      'Negócios' => 'Compras e vendas em bolsa',
      'Créditos' => 'Prejuízos, créditos e pagamentos',
      'Pendências' => 'Itens que precisam de ajuste',
      'Saldos' => 'Abertura e fechamento por informe',
      'Operações' => 'Memória por nota e execução',
      _ => 'Movimentação por tipo de operação',
    };
    return CntCardSurface(
      padding: EdgeInsets.all(context.cntDensity.compact ? 12 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.modern) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(intro, style: t.sectionTitle),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (widget.month != 0)
                      TextButton.icon(
                        onPressed: widget.clearMonth,
                        icon: const Icon(LucideIcons.x, size: 14),
                        label: Text(_months[widget.month - 1]),
                      ),
                    if (widget.rows.isNotEmpty)
                      Tooltip(
                        message: 'Inclui todos os registros da seção no ano',
                        child: TextButton.icon(
                          onPressed: widget.export,
                          icon: const Icon(LucideIcons.download, size: 16),
                          label: const Text('Planilha do ano'),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            if (widget.rows.isNotEmpty) ...[
              const SizedBox(height: 6),
              LayoutBuilder(
                builder: (context, box) {
                  final full = box.maxWidth >= filters.length * 215;
                  final half = box.maxWidth >= 420;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      for (var i = 0; i < filters.length; i++)
                        SizedBox(
                          width: full
                              ? (i == 0
                                    ? box.maxWidth - 204 * (filters.length - 1)
                                    : 192)
                              : half
                              ? (box.maxWidth - 12) / 2
                              : box.maxWidth,
                          child: filters[i],
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${list.length} de ${widget.rows.length} registros',
                    style: t.label,
                  ),
                  Wrap(
                    children: [
                      if (active)
                        TextButton(
                          onPressed: clear,
                          child: const Text('Limpar filtros'),
                        ),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => alphabetical = !alphabetical),
                        icon: const Icon(LucideIcons.arrowDownAZ, size: 15),
                        label: Text(
                          alphabetical ? 'Ordem original' : 'Ordenar A–Z',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
            if (title == 'Renda variável' && widget.rows.isEmpty)
              Text(
                'Consulte Negócios para verificar as compras e os dados das notas.',
                style: t.label,
              ),
            const SizedBox(height: 6),
          ],
          if (widget.rows.isEmpty)
            CntNotice(
              type: CntNoticeType.info,
              message: widget.section['empty'] as String,
            )
          else if (list.isEmpty)
            Text('Nenhum registro para esta seleção.', style: t.body)
          else
            CntPagedList<TaxData>(
              items: list,
              filterKey: '$product-$kind-$status-${query.text}-$alphabetical',
              pageSize: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, row, index) => CntDataRow(
                index: index,
                inset: 8,
                child: _TaxRow(
                  key: ObjectKey(row),
                  row: row,
                  reviewed: widget.reviewed.contains(row),
                  review: () => widget.onReview(row),
                  modern: widget.modern,
                ),
              ),
            ),
          if (title == 'Pendências' && list.isNotEmpty)
            Text(
              'A marca de revisão é pessoal. Para corrigir uma divergência, ajuste o informe e confira novamente.',
              style: t.label.copyWith(color: c.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _TaxRow extends StatefulWidget {
  const _TaxRow({
    super.key,
    required this.row,
    required this.reviewed,
    required this.review,
    required this.modern,
  });
  final TaxData row;
  final bool reviewed, modern;
  final VoidCallback review;
  @override
  State<_TaxRow> createState() => _TaxRowState();
}

class _TaxRowState extends State<_TaxRow> {
  bool expanded = false;
  Future<void> copy() async {
    if (context.read<PrivacyCubit>().state) return;
    try {
      await Clipboard.setData(
        ClipboardData(text: widget.row['copy'] as String),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          cntSnackBar('Referência copiada.', type: CntNoticeType.success),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          cntSnackBar('Falha ao copiar.', type: CntNoticeType.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final row = widget.row, origin = _origin(row);
    final sales = _list(origin['sales']);
    final matched = row['status'] == 'matched';
    final ticker = origin['ticker'] as String?;
    final details = expanded || !widget.modern;
    final summary = [
      origin['product'],
      if (sales.isEmpty) origin['kind'],
      origin['institution'],
      origin['contract'],
      if (origin['date'] case String d)
        _date(d)
      else if (origin['month'] case int m)
        _months[m - 1],
      if (origin['mode'] case String mode)
        switch (mode) {
          'common' => 'Comum',
          'day_trade' => 'Day trade',
          'fii' => 'FIIs',
          _ => mode,
        },
      if (sales.isNotEmpty)
        '${sales.length} ${sales.length == 1 ? "venda" : "vendas"}',
    ].whereType<String>().where((s) => s.isNotEmpty).join('  ·  ');
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ticker?.isNotEmpty == true && row['documentUrl'] == null
              ? ticker!
              : row['title'] as String,
          style: t.bodySemiBold,
        ),
        if (summary.isNotEmpty) Text(summary, style: t.label),
        if (!details && widget.modern && origin['statement'] != null)
          Text('Informe ${origin["statement"]}', style: t.labelSemiBold),
        if (!details &&
            widget.modern &&
            row['status'] == 'incomplete' &&
            origin['statement'] != null)
          Text(
            row['detail'] as String,
            style: t.label.copyWith(color: c.warning),
          ),
      ],
    );
    final controls = Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (sales.isNotEmpty)
          Text(_money(origin['recordedBrl']), style: t.tableValue),
        if (matched)
          Text(
            'Sem diferença',
            style: t.labelSemiBold.copyWith(color: c.positive),
          ),
        if (widget.modern) ...[
          TextButton.icon(
            onPressed: widget.review,
            icon: Icon(
              widget.reviewed ? LucideIcons.circleCheck : LucideIcons.circle,
              size: 16,
            ),
            label: Text(widget.reviewed ? 'Revisado' : 'Marcar revisão'),
          ),
          IconButton(
            tooltip: expanded ? 'Recolher' : 'Ver detalhes',
            onPressed: () => setState(() => expanded = !expanded),
            icon: Icon(
              expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
              size: 18,
            ),
          ),
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) => box.maxWidth >= 630
              ? Row(
                  children: [
                    Expanded(child: identity),
                    controls,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [identity, controls],
                ),
        ),
        if (details) ...[
          if (ticker?.isNotEmpty == true)
            Text(row['title'] as String, style: t.labelSemiBold),
          const SizedBox(height: 4),
          Text(row['detail'] as String, style: t.body),
          if (row['documentUrl'] case final String url)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(LucideIcons.externalLink, size: 15),
                label: const Text('Consultar documento'),
                onPressed: () => openExternalArticle(context, url),
              ),
            ),
          for (final sale in sales)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                '${_date(sale["date"] as String)}  ·  ${sale["status"]}  ·  ${_money(sale["recordedBrl"])}  ·  Despesas ${_money(sale["feesBrl"])}',
                style: t.tableValue,
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(LucideIcons.copy, size: 15),
              label: const Text('Copiar referência'),
              onPressed: copy,
            ),
          ),
        ],
      ],
    );
  }
}
