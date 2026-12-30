part of 'tax_report_page.dart';

class _Documents extends StatefulWidget {
  const _Documents({
    required this.draft,
    required this.report,
    required this.onDraft,
    required this.download,
    required this.submit,
    required this.form,
  });
  final TaxDraft draft;
  final TaxData report;
  final ValueChanged<TaxDraft> onDraft;
  final ValueChanged<String?> download;
  final ValueChanged<Uint8List> submit;
  final _PanelForm form;
  @override
  State<_Documents> createState() => _DocumentsState();
}

class _DocumentsState extends State<_Documents> {
  late final draft = widget.draft;
  int index = 0, entry = 0, step = 0;
  String? error;
  _Rejection? rejection;
  bool get editing => widget.form.editing.value;

  @override
  void initState() {
    super.initState();
    widget.form
      ..editing.value = false
      ..onStart = start
      ..onBack = (() => edit(false))
      ..onSubmit = (() => process(true))
      ..onExport = (() => process(false));
  }

  void start() {
    widget.onDraft(draft);
    edit(true);
  }

  void edit(bool value) {
    if (!mounted) return;
    setState(() {
      widget.form.editing.value = value;
      error = rejection = null;
    });
  }

  /// Abre o informe, a etapa e o registro do campo recusado.
  void reveal(TaxFieldError found) {
    for (final (i, folder) in draft.folders.indexed) {
      bool holds(TaxData record) => identical(record, found.record);
      final entryAt = folder.entries.indexWhere(holds);
      final at = holds(folder.statement)
          ? 0
          : entryAt >= 0
          ? 1
          : folder.credits.any(holds)
          ? 2
          : null;
      if (at == null) continue;
      index = i;
      step = at;
      entry = entryAt < 0 ? 0 : entryAt;
      return;
    }
  }

  void process(bool submit) {
    if (!mounted) return;
    try {
      final bytes = draft.encode();
      setState(() => error = rejection = null);
      if (submit) {
        widget.submit(bytes);
      } else {
        widget.download(utf8.decode(bytes));
      }
    } on TaxFieldError catch (e) {
      setState(() {
        reveal(e);
        error = null;
        rejection = _Rejection(e);
      });
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  Future<void> pick() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (!mounted || result.isEmpty) return;
      if ((await result.single.length() ?? 0) > 4194304) {
        throw const FormatException('O limite é de 4 MB.');
      }
      final bytes = await result.single.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 4194304) {
        throw const FormatException('O limite é de 4 MB.');
      }
      final file = jsonDecode(utf8.decode(bytes));
      if (file is! TaxData ||
          file['year'] != widget.report['year'] ||
          file['revision'] != widget.report['revision'] ||
          file['statements'] is! List ||
          file['entries'] is! List ||
          file['adjustments'] is! List) {
        throw const FormatException(
          'Confira o ano, a revisão da carteira e a estrutura do modelo.',
        );
      }
      if (mounted) widget.submit(bytes);
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is FormatException && e.source == null
              ? e.message
              : 'Não foi possível ler o arquivo. Selecione o JSON preenchido.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!editing) ...[
          Text('Forma de conferência', style: t.sectionTitle),
          const SizedBox(height: CntSpace.x2),
          Text(
            'Compare os saldos de abertura e fechamento, rendimentos e IRRF com os documentos de cada instituição. As divergências aparecem em Pendências.',
            style: t.body,
          ),
          const SizedBox(height: CntSpace.x4),
          if (draft.folders.isNotEmpty) ...[
            Text('Preenchimento na tela', style: t.bodyStrong),
            Text(
              'Um informe por ativo e contrato. Para várias corretoras no mesmo ativo ou transferências, use o modelo completo.',
              style: t.label,
            ),
            const CntDivider(gap: CntSpace.x8),
          ],
          Text('Arquivo de conferência', style: t.bodyStrong),
          Text(
            'Preencha o modelo do Comprei no Topo com os documentos do ano selecionado. O arquivo não é importável pela Receita.',
            style: t.body,
          ),
          const SizedBox(height: CntSpace.x3),
          Wrap(
            spacing: CntSpace.x2,
            runSpacing: CntSpace.x2,
            children: [
              CntButton.secondary(
                label: 'Baixar modelo JSON',
                icon: CntIcons.download,
                onPressed: () => widget.download(null),
              ),
              CntButton.secondary(
                label: 'Conferir JSON preenchido',
                icon: CntIcons.upload,
                onPressed: pick,
              ),
            ],
          ),
          const SizedBox(height: CntSpace.x3),
          Text(
            'Os dados enviados são usados apenas nesta consulta. A conferência não altera a carteira. Guarde os arquivos em local seguro.',
            style: t.label,
          ),
        ] else ...[
          Text(
            '${draft.included} de ${draft.folders.length} informes incluídos',
            style: t.bodyStrong,
          ),
          const SizedBox(height: CntSpace.x2),
          CntSelectField<int>(
            label: 'Ativo e contrato',
            options: {
              for (var i = 0; i < draft.folders.length; i++)
                i: '${draft.folders[i].included ? "✓ " : ""}${draft.folders[i].name}',
            },
            value: index,
            onChanged: (i) => setState(() {
              index = i;
              step = entry = 0;
              error = rejection = null;
            }),
          ),
          ...folderFields(draft.folders[index]),
          const CntDivider(gap: CntSpace.x8),
          Text(
            'Informe zero apenas quando confirmado. Campos vazios geram pendências. A revisão fica em memória até mudar de ano, carteira ou sair desta tela.',
            style: t.label,
          ),
          _TaxSwitch(
            title: 'Residência fiscal no Brasil',
            value: draft.resident,
            rejection: rejection?.at(draft, 'resident'),
            onChanged: (v) => setState(() {
              draft.resident = v;
              rejection = null;
            }),
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: CntSpace.x3),
          CntNotice(type: CntNoticeType.error, message: error!),
        ],
      ],
    );
  }

  List<Widget> folderFields(TaxFolder folder) {
    final s = folder.statement;
    return [
      _TaxSwitch(
        title: 'Incluir este informe',
        value: folder.included,
        rejection: rejection?.at(draft, 'included'),
        onChanged: (v) => setState(() {
          folder.included = v;
          rejection = null;
        }),
      ),
      if (folder.included) ...[
        CntUnderlineTabs<int>.labels(
          items: const [
            (id: 0, label: 'Saldos'),
            (id: 1, label: 'Notas'),
            (id: 2, label: 'Prejuízos e DARF'),
          ],
          selected: step,
          onChanged: (i) => setState(() => step = i),
        ),
        const SizedBox(height: CntSpace.x3),
        if (step == 0) ...[
          Text(
            'Identifique as instituições brasileiras pelo CNPJ de 14 dígitos. Use códigos diferentes para o informe anterior e o atual.',
            style: context.cntText.label,
          ),
          ...fields(s, {
            'id': 'Referência do informe atual',
            'previousDocument': 'Documento do ano anterior',
            'broker': 'Instituição ou corretora',
            'issuer': 'Emissor',
            if (!folder.units && folder.contract == null)
              'contract': 'Contrato',
            'previousBrl': 'Saldo anterior declarado (R\$)',
            'openingBrl': 'Abertura do informe (R\$)',
            'closingBrl': widget.report['asOf'] is String
                ? 'Saldo em ${_date(widget.report["asOf"] as String)} (R\$)'
                : 'Saldo em 31/12 (R\$)',
            'incomeBrl': 'Rendimentos do informe (R\$)',
            'withheldBrl': 'IRRF do informe (R\$)',
            if (folder.units) ...{
              'openingUnits': 'Quantidade inicial',
              'closingUnits': 'Quantidade final',
            },
          }),
        ] else if (step == 1) ...[
          if (folder.entries.isEmpty)
            const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem movimentações deste ativo no ano',
            )
          else ...[
            CntSelectField<int>(
              label: 'Movimentação da carteira',
              value: entry,
              options: {
                for (final (i, e) in folder.entries.indexed)
                  i: '${e["_included"] == true ? "✓ " : ""}${i + 1} · ${_date(e["day"] as String)} · ${e["kind"]}',
              },
              onChanged: (i) => setState(() => entry = i),
            ),
            ...movement(folder, folder.entries[entry]),
          ],
        ] else ...[
          Text(
            'Registre o prejuízo anterior, a compensação e o valor pago conforme o documento. Separe operações comuns, day trade e fundos. Não repita um saldo entre ativos.',
            style: context.cntText.body,
          ),
          for (final credit in folder.credits) ...[
            const CntDivider(gap: CntSpace.x6),
            CntSelectField<int>(
              label: 'Competência',
              value: credit['month'] as int,
              options: {for (var m = 1; m <= 12; m++) m: _months[m - 1]},
              onChanged: (m) => setState(() => credit['month'] = m),
            ),
            modality(
              credit,
              folder.market
                  ? {
                      'common': folder.fund
                          ? '${folder.product} · comum'
                          : 'Operações comuns',
                      'day_trade': 'Day trade',
                    }
                  : {'investment': 'Investimento'},
            ),
            ...fields(credit, {
              'document': 'Comprovante ou documento',
              'priorLossBrl': 'Prejuízo anterior (R\$)',
              'creditBrl': 'Crédito (R\$)',
              'offsetBrl': 'Compensado (R\$)',
              'paidBrl': 'Pago (R\$)',
            }),
            CntButton.quiet(
              label: 'Remover controle',
              icon: CntIcons.delete,
              size: CntControlSize.sm,
              onPressed: () => setState(() => folder.credits.remove(credit)),
            ),
          ],
          const SizedBox(height: CntSpace.x3),
          CntButton.secondary(
            label: 'Adicionar controle mensal',
            icon: CntIcons.register,
            onPressed: () => setState(() => folder.credits.add({'month': 1})),
          ),
        ],
      ],
    ];
  }

  Widget modality(TaxData data, Map<String, String> options) => _RejectedFocus(
    rejection: rejection?.at(data, 'mode'),
    child: CntSelectField<String>(
      label: 'Modalidade',
      value: data['mode'] as String? ?? '',
      options: {'': 'Selecione', ...options},
      errorText: rejection?.at(data, 'mode')?.error.fix,
      onChanged: (v) => setState(() {
        data['mode'] = v.isEmpty ? null : v;
        rejection = null;
      }),
    ),
  );

  List<Widget> movement(TaxFolder folder, TaxData e) {
    final trade = ['Compra', 'Venda'].contains(e['kind']);
    final income = ['Dividendo', 'JCP', 'Rendimento'].contains(e['kind']);
    return [
      CntPreferenceSwitch(
        title: 'Vincular documento',
        value: e['_included'] == true,
        onChanged: (v) => setState(() => e['_included'] = v),
      ),
      if (e['_included'] == true) ...[
        modality(
          e,
          trade
              ? (folder.market
                    ? {'common': 'Comum', 'day_trade': 'Day trade'}
                    : {'investment': 'Investimento'})
              : income
              ? {'income': 'Provento'}
              : {'corporate': 'Evento societário'},
        ),
        ...fields(e, {
          'note': 'Nota ou documento',
          'execution': 'Identificador da execução',
          '_time': 'Horário de Brasília (HH:mm)',
          'market': 'Mercado',
          if (trade) 'grossBrl': 'Valor bruto (R\$)',
          'costBrl': 'Custo documentado (R\$)',
          'feesBrl': 'Taxas (R\$)',
          'withheldBrl': 'IRRF (R\$)',
          'incomeBrl': 'Renda (R\$)',
          'nature': 'Natureza do rendimento',
          'payer': 'Fonte pagadora',
          if (!trade && !income) 'units': 'Variação de unidades',
          if (folder.foreign)
            'fxSource': 'Referência cambial (document:código)',
        }),
      ],
    ];
  }

  List<Widget> fields(TaxData record, Map<String, String> labels) => [
    for (final field in labels.entries)
      _TaxField(
        key: ValueKey((record, field.key)),
        label: field.value,
        initial: record[field.key]?.toString() ?? '',
        kind: _TaxFieldKind.of(field.key),
        rejection: rejection?.at(record, field.key),
        onChanged: (text) {
          record[field.key] = text;
          if (rejection?.at(record, field.key) != null) rejection = null;
        },
      ),
  ];
}

/// Começar, depois enviar. Voltar às opções não perde o rascunho.
class _DocumentsActions extends StatelessWidget {
  const _DocumentsActions({
    required this.form,
    required this.waiting,
    required this.fillable,
    required this.started,
  });
  final _PanelForm form;
  final bool waiting;

  /// Há ativo para preencher na tela.
  final bool fillable;

  /// Já há informe incluído no rascunho.
  final ValueGetter<bool> started;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: form.editing,
    builder: (context, editing, _) {
      if (!editing && !fillable) return const _PanelClose();
      if (!editing) {
        return CntActionBar(
          primary: CntButton(
            label: started() ? 'Continuar revisão' : 'Preencher na tela',
            icon: CntIcons.edit,
            onPressed: () => form.onStart?.call(),
          ),
          secondary: CntButton.quiet(
            label: 'Fechar',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        );
      }
      return CntActionBar(
        primary: CntButton(
          label: 'Conferir dados',
          onPressed: waiting ? null : () => form.onSubmit?.call(),
        ),
        leading: CntButton.secondary(
          label: 'Salvar JSON',
          onPressed: waiting ? null : () => form.onExport?.call(),
        ),
        secondary: CntButton.quiet(
          label: 'Voltar às opções',
          onPressed: () => form.onBack?.call(),
        ),
      );
    },
  );
}
