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
    required this.masked,
    required this.modern,
  });
  final List<TaxData> rows;
  final TaxData section;
  final int month;
  final Set<TaxData> reviewed;
  final ValueChanged<TaxData> onReview;
  final VoidCallback clearMonth;

  /// Nulo com valores ocultos ou consulta em andamento.
  final VoidCallback? export;
  final bool modern, masked;
  @override
  State<_Ledger> createState() => _LedgerState();
}

class _LedgerState extends State<_Ledger> {
  final query = TextEditingController();
  String product = '', kind = '', status = '';
  bool alphabetical = false;

  /// A página escolhida e o filtro em que ela vale. Outro filtro volta à primeira.
  (String, int) page = ('', 1);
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
          // O detalhe traz valores: oculto, também não responde à busca.
          if (!widget.masked) row['detail'],
          origin['payer'],
          origin['mode'],
        ].join(' ').toLowerCase().contains(search);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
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
        product != '' || kind != '' || status != '' || query.text.isNotEmpty;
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
    return CntSectionCard(
      title: intro,
      action: widget.rows.isEmpty
          ? null
          : CntTooltip(
              message: 'Inclui todos os registros da seção no ano',
              child: CntButton.ghost(
                label: widget.modern ? 'Planilha do ano' : 'Baixar planilha',
                icon: CntIcons.download,
                size: CntControlSize.sm,
                onPressed: widget.export,
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          if (widget.rows.isEmpty) ...[
            CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: widget.section['empty'] as String,
            ),
            if (widget.modern && title == 'Renda variável')
              Text(
                'Consulte Negócios para verificar as compras e os dados das notas.',
                style: t.label,
              ),
          ] else ...[
            if (widget.modern) ...[
              CntSearchField(
                controller: query,
                hint: 'Buscar ativo, fonte ou nota',
                onChanged: (_) => setState(() {}),
              ),
              Wrap(
                spacing: CntSpace.x2,
                runSpacing: CntSpace.x1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (classes.length > 1)
                    _filter(
                      'Classe',
                      {'': 'Todas', for (final s in classes) s: s},
                      product,
                      (x) => product = x,
                    ),
                  if (kinds.length > 1)
                    _filter(
                      'Natureza',
                      {'': 'Todas', for (final s in kinds) s: s},
                      kind,
                      (x) => kind = x,
                    ),
                  _filter(
                    'Conferência',
                    {
                      '': 'Todos',
                      'open': 'Por conferir',
                      'reviewed': 'Conferidos',
                      if (widget.rows.any((r) => r['status'] == 'matched'))
                        'matched': 'Sem diferença',
                      if (widget.rows.any((r) => r['status'] == 'incomplete'))
                        'issue': 'A conferir',
                    },
                    status,
                    (x) => status = x,
                  ),
                  CntFilterMenu<bool>(
                    tooltip: 'Ordenar',
                    prefix: 'Ordenar',
                    icon: CntIcons.sort,
                    options: const {false: 'Original', true: 'A–Z'},
                    selected: alphabetical,
                    onSelected: (x) => setState(() => alphabetical = x),
                  ),
                  if (widget.month != 0)
                    CntButton.quiet(
                      label: 'Tirar filtro de ${_shortMonth(widget.month)}',
                      icon: CntIcons.close,
                      size: CntControlSize.sm,
                      onPressed: widget.clearMonth,
                    ),
                  if (active)
                    CntButton.quiet(
                      label: 'Limpar filtros',
                      size: CntControlSize.sm,
                      onPressed: clear,
                    ),
                ],
              ),
              Text(
                '${list.length} de ${CntFormat.plural(widget.rows.length, 'registro', 'registros')}',
                style: t.label,
              ),
            ],
            KeyedSubtree(
              key: const ValueKey('registros'),
              child: _records(context, list, active: active),
            ),
          ],
          if (title == 'Pendências' && list.isNotEmpty)
            CntReadingWidth(
              child: Text(
                'A marca de conferido é pessoal. Para corrigir uma divergência, ajuste o informe e confira novamente.',
                style: t.label,
              ),
            ),
        ],
      ),
    );
  }

  /// No celular, a lista cresce com a rolagem. A partir daí tem páginas, e em
  /// área larga duas colunas, para o valor ficar perto do nome.
  Widget _records(
    BuildContext context,
    List<TaxData> list, {
    required bool active,
  }) {
    const pageSize = CntPagedCollection.defaultPageSize;
    final filterKey = '$product-$kind-$status-${query.text}-$alphabetical';
    Widget record(TaxData row) => CntDataRow(
      child: _TaxRow(
        key: ObjectKey(row),
        row: row,
        reviewed: widget.reviewed.contains(row),
        review: () => widget.onReview(row),
        modern: widget.modern,
        masked: widget.masked,
      ),
    );
    if (list.isEmpty ||
        MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min) {
      return CntPagedList<TaxData>(
        items: list,
        filterKey: filterKey,
        pageSize: pageSize,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        emptyMessage: 'Nenhum registro para esta seleção',
        onClearFilters: active ? clear : widget.clearMonth,
        itemBuilder: (context, row, index) => record(row),
      );
    }
    final pages = CntPagedCollection(
      items: list,
      pageSize: pageSize,
      page: page.$1 == filterKey ? page.$2 : 1,
    );
    final shown = pages.pageItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntFlowGrid(
          minItemWidth: CntChartTheme.wideWidth,
          maxColumns: 2,
          rowGap: 0,
          children: [
            for (final row in shown)
              // Aberto o vizinho, este fica no alto da linha.
              Column(
                key: ObjectKey(row),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [record(row)],
              ),
            // Sozinho, o registro também fica em meia largura.
            if (shown.length == 1) const SizedBox.shrink(),
          ],
        ),
        CntPager(
          page: pages.safePage,
          totalPages: pages.totalPages,
          totalItems: pages.total,
          pageSize: pageSize,
          onPageChanged: (next) => setState(() => page = (filterKey, next)),
        ),
      ],
    );
  }

  Widget _filter(
    String label,
    Map<String, String> options,
    String selected,
    ValueChanged<String> choose,
  ) => CntFilterMenu<String>(
    tooltip: label,
    prefix: label,
    options: options,
    selected: selected,
    active: selected.isNotEmpty,
    onSelected: (value) => setState(() => choose(value)),
  );
}

/// Um registro: a marca de conferido fica fora do botão que abre o detalhe.
class _TaxRow extends StatelessWidget {
  const _TaxRow({
    super.key,
    required this.row,
    required this.reviewed,
    required this.review,
    required this.modern,
    required this.masked,
  });
  final TaxData row;
  final bool reviewed, modern, masked;
  final VoidCallback review;
  Future<void> copy(BuildContext context) async {
    if (context.read<PrivacyCubit>().state) return;
    try {
      await Clipboard.setData(ClipboardData(text: row['copy'] as String));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          cntSnackBar('Referência copiada.', type: CntNoticeType.success),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          cntSnackBar('Falha ao copiar.', type: CntNoticeType.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final origin = _origin(row);
    final sales = _list(origin['sales']);
    final title = row['title'] as String;
    final ticker = origin['ticker'] as String? ?? '';
    final named = ticker.isNotEmpty && row['documentUrl'] == null;
    final statement = origin['statement'];
    final incomplete = row['status'] == 'incomplete';
    final summary = [
      origin['product'],
      if (sales.isEmpty) origin['kind'],
      origin['institution'],
      origin['contract'],
      if (origin['date'] case String d)
        _date(d)
      else if (origin['month'] case int m)
        _shortMonth(m),
      if (origin['mode'] case String mode)
        switch (mode) {
          'common' => 'Comum',
          'day_trade' => 'Day trade',
          'fii' => 'FIIs',
          _ => mode,
        },
      if (sales.isNotEmpty)
        '${sales.length} ${sales.length == 1 ? "venda" : "vendas"}',
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    final badge = switch (row['status']) {
      'matched' => CntBadge.status(CntStatus.checked, label: 'Sem diferença'),
      'incomplete' => CntBadge.status(CntStatus.toCheck),
      _ => null,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x1,
      children: [
        CntCheckbox(
          label: 'Conferido, $title',
          labelVisible: false,
          value: reviewed,
          onChanged: (_) => review(),
        ),
        Expanded(
          child: CntDisclosure(
            title: named ? ticker : title,
            subtitle: [
              if (summary.isNotEmpty) summary,
              if (statement != null) 'Informe $statement',
            ].join('\n'),
            // O que falta num informe já aparece aberto.
            initiallyExpanded: !modern || incomplete && statement != null,
            summary: sales.isEmpty && badge == null
                ? null
                : Wrap(
                    spacing: CntSpace.x2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (sales.isNotEmpty)
                        _MoneyText(
                          (money) => money(origin['recordedBrl']),
                          style: t.bodyStrong,
                        ),
                      ?badge,
                    ],
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x1,
              children: [
                if (ticker.isNotEmpty) Text(title, style: t.labelStrong),
                CntReadingWidth(
                  child: Text(
                    masked ? 'Detalhes ocultos' : row['detail'] as String,
                    style: t.body,
                  ),
                ),
                if (sales.isNotEmpty) CntReadingWidth(child: _Sales(sales)),
                Wrap(
                  spacing: CntSpace.x2,
                  children: [
                    if (row['documentUrl'] case final String url)
                      CntButton.ghost(
                        label: 'Consultar documento',
                        trailingIcon: CntIcons.openElsewhere,
                        size: CntControlSize.sm,
                        onPressed: () => openExternalArticle(context, url),
                      ),
                    CntButton.ghost(
                      label: 'Copiar referência',
                      icon: CntIcons.copy,
                      size: CntControlSize.sm,
                      onPressed: masked ? null : () => copy(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// As vendas de um registro, em colunas.
class _Sales extends StatelessWidget {
  const _Sales(this.sales);
  final List<TaxData> sales;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    Widget row(Widget sale, Widget value, Widget fees) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x3,
      children: [
        Expanded(child: sale),
        for (final cell in [value, fees])
          Expanded(
            child: Align(alignment: Alignment.topRight, child: cell),
          ),
      ],
    );
    Widget amount(Object? value) => switch (_amount(value)) {
      final CntAmount amount => amount.sized(CntAmountSize.body),
      final other => other,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(
          Text('Venda', style: t.caption),
          Text('Valor', style: t.caption),
          Text('Despesas', style: t.caption),
        ),
        for (final sale in sales) ...[
          const CntDivider(gap: CntSpace.x4),
          MergeSemantics(
            child: row(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_date(sale['date'] as String), style: t.bodyStrong),
                  Text('${sale['status']}', style: t.caption),
                ],
              ),
              amount(sale['recordedBrl']),
              amount(sale['feesBrl']),
            ),
          ),
        ],
      ],
    );
  }
}
