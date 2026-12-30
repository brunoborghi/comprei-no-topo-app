part of 'tax_report_page.dart';

class _TaxCopyDrawer extends StatefulWidget {
  const _TaxCopyDrawer(this.report);
  final TaxData report;
  @override
  State<_TaxCopyDrawer> createState() => _TaxCopyDrawerState();
}

class _TaxCopyDrawerState extends State<_TaxCopyDrawer> {
  late final assets = TaxCopyEntry.portfolio(widget.report);
  final models = TaxCopyEntry.models();
  late bool catalog = assets.isEmpty;
  String filter = '';
  int index = 0;
  final query = TextEditingController();
  final drafts = <TaxCopyEntry, TextEditingController>{};

  @override
  void dispose() {
    query.dispose();
    for (final draft in drafts.values) {
      draft.dispose();
    }
    super.dispose();
  }

  void clear() => setState(() {
    query.clear();
    filter = '';
    index = 0;
  });

  (TaxCopyEntry, String)? copied;
  Future<void> copy(TaxCopyEntry entry, String key, String text) async {
    if (context.read<PrivacyCubit>().state || text.isEmpty) return;
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) setState(() => copied = (entry, key));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          cntSnackBar(
            'Selecione o texto para copiar.',
            type: CntNoticeType.info,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final all = catalog ? models : assets;
    final classes = all.map((e) => e.template.name).toSet().toList()..sort();
    final term = query.text.toLowerCase().trim();
    final rows = all
        .where(
          (e) =>
              (filter.isEmpty || e.template.name == filter) &&
              '${e.label} ${e.template.name} ${e.template.destination} ${e.text}'
                  .toLowerCase()
                  .contains(term),
        )
        .toList();
    final entry = rows.isEmpty ? null : rows[index];
    final draft = entry == null
        ? null
        : drafts[entry] ??= TextEditingController(text: entry.text);
    final value = draft?.text ?? '';
    final incomplete =
        value.trim().isEmpty || value.contains('[') || value.contains(']');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntUnderlineTabs<int>.labels(
          items: const [
            (id: 0, label: 'Minha carteira'),
            (id: 1, label: 'Modelos por classe'),
          ],
          selected: catalog ? 1 : 0,
          onChanged: (v) => setState(() {
            catalog = v == 1;
            filter = '';
            query.clear();
            index = 0;
          }),
        ),
        const SizedBox(height: CntSpace.x4),
        CntSearchField(
          controller: query,
          hint: 'Buscar ativo ou classe',
          onChanged: (_) => setState(() => index = 0),
        ),
        const SizedBox(height: CntSpace.x2),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CntSpace.x2,
          children: [
            if (!catalog && classes.length > 1)
              CntFilterMenu<String>(
                tooltip: 'Classe',
                prefix: 'Classe',
                options: {'': 'Todas', for (final s in classes) s: s},
                selected: filter,
                active: filter.isNotEmpty,
                onSelected: (v) => setState(() {
                  filter = v;
                  index = 0;
                }),
              ),
            if (rows.isNotEmpty)
              CntPager.compact(
                page: index + 1,
                totalPages: rows.length,
                onPageChanged: (page) => setState(() => index = page - 1),
              ),
          ],
        ),
        const SizedBox(height: CntSpace.x3),
        if (entry == null)
          CntEmptyState(
            kind: all.isEmpty
                ? CntEmptyKind.unavailable
                : CntEmptyKind.filtered,
            size: CntStateSize.inline,
            title: all.isEmpty
                ? 'Nenhum ativo para descrever'
                : 'Nenhum item encontrado',
            message: 'Consulte também os modelos por classe.',
            onAction: all.isEmpty ? null : clear,
          )
        else ...[
          Text(entry.label, style: t.sectionTitle),
          const SizedBox(height: CntSpace.x1),
          Text(
            entry.template.destination,
            style: t.bodyStrong.copyWith(color: c.primary),
          ),
          const SizedBox(height: CntSpace.x1_5),
          Text(entry.note, style: t.label),
          const SizedBox(height: CntSpace.x3),
          CntTextField(
            key: ObjectKey(entry),
            label: 'Texto para a declaração',
            controller: draft,
            minLines: 2,
            maxLines: 8,
            autocorrect: false,
            reserveMessage: false,
            onChanged: (_) => setState(() => copied = null),
          ),
          const SizedBox(height: CntSpace.x2),
          if (incomplete) ...[
            const CntNotice(
              type: CntNoticeType.warning,
              size: CntNoticeSize.sm,
              message:
                  'Complete os campos entre colchetes para copiar a descrição.',
            ),
            const SizedBox(height: CntSpace.x2),
          ],
          CntButton(
            label: copied == (entry, '')
                ? 'Descrição copiada'
                : 'Copiar descrição',
            icon: copied == (entry, '') ? CntIcons.success : CntIcons.copy,
            onPressed: incomplete ? null : () => copy(entry, '', value.trim()),
          ),
          if (entry.fields.isNotEmpty) ...[
            const CntDivider(gap: CntSpace.x6),
            Text('Campos separados', style: t.bodyStrong),
            for (final field in entry.fields.entries)
              Row(
                spacing: CntSpace.x2,
                children: [
                  Expanded(
                    child: CntKeyValue(
                      label: field.key,
                      value: SelectableText(field.value),
                    ),
                  ),
                  CntIconButton(
                    icon: copied == (entry, field.key)
                        ? CntIcons.success
                        : CntIcons.copy,
                    tooltip: copied == (entry, field.key)
                        ? '${field.key} copiado'
                        : 'Copiar ${field.key}',
                    size: CntControlSize.sm,
                    onPressed: () => copy(entry, field.key, field.value),
                  ),
                ],
              ),
          ],
          const CntDivider(gap: CntSpace.x6),
          Text(entry.template.check, style: t.body),
          const SizedBox(height: CntSpace.x2),
          Text(
            'Textos sugeridos pelo Comprei no Topo. Confira a titularidade e os documentos. Edições valem só para a cópia nesta janela. O PDF usa os dados da carteira.',
            style: t.label,
          ),
          const SizedBox(height: CntSpace.x1_5),
          Align(
            alignment: Alignment.centerLeft,
            child: CntButton.ghost(
              label:
                  'Receita Federal · ${TaxCopyTemplate.sources[entry.template.source]}',
              trailingIcon: CntIcons.openElsewhere,
              size: CntControlSize.sm,
              onPressed: () =>
                  openExternalArticle(context, entry.template.source),
            ),
          ),
        ],
      ],
    );
  }
}
