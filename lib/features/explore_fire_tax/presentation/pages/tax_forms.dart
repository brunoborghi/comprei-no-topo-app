part of 'tax_report_page.dart';

class _Documents extends StatefulWidget {
  const _Documents({
    required this.initial,
    required this.report,
    required this.onDraft,
    required this.download,
    required this.submit,
  });
  final TaxDraft? initial;
  final TaxData report;
  final ValueChanged<TaxDraft> onDraft;
  final ValueChanged<String?> download;
  final ValueChanged<Uint8List> submit;
  @override
  State<_Documents> createState() => _DocumentsState();
}

class _DocumentsState extends State<_Documents> {
  late final draft = widget.initial ?? TaxDraft(widget.report);
  bool editing = false;
  int index = 0, entry = 0, step = 0;
  String? error;

  void process(bool submit) {
    try {
      final bytes = draft.encode();
      setState(() => error = null);
      if (submit) {
        widget.submit(bytes);
      } else {
        widget.download(utf8.decode(bytes));
      }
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
          Text('Como deseja conferir?', style: t.sectionTitle),
          const SizedBox(height: 8),
          Text(
            'Compare os saldos de abertura e fechamento, rendimentos e IRRF com os documentos de cada instituição. As divergências aparecem em Pendências.',
            style: t.body,
          ),
          const SizedBox(height: 16),
          if (draft.folders.isNotEmpty) ...[
            FilledButton.icon(
              icon: const Icon(LucideIcons.pencilLine, size: 17),
              onPressed: () {
                widget.onDraft(draft);
                setState(() {
                  editing = true;
                  error = null;
                });
              },
              label: Text(
                draft.included > 0 ? 'Continuar revisão' : 'Preencher na tela',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Um informe por ativo e contrato. Para várias corretoras no mesmo ativo ou transferências, use o modelo completo.',
              style: t.label,
            ),
            const Divider(height: 32),
          ],
          Text('Arquivo de conferência', style: t.bodySemiBold),
          Text(
            'Preencha o modelo do Comprei no Topo com os documentos do ano selecionado. O arquivo não é importável pela Receita.',
            style: t.body,
          ),
          TextButton(
            onPressed: () => widget.download(null),
            child: const Text('Baixar modelo JSON'),
          ),
          TextButton(
            onPressed: pick,
            child: const Text('Conferir JSON preenchido'),
          ),
          Text(
            'Os dados enviados à API são usados apenas nesta consulta. A conferência não altera a carteira. Guarde os arquivos em local seguro.',
            style: t.label,
          ),
        ] else ...[
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(LucideIcons.arrowLeft, size: 16),
              onPressed: () => setState(() {
                editing = false;
                error = null;
              }),
              label: const Text('Voltar às opções'),
            ),
          ),
          Text(
            '${draft.included} de ${draft.folders.length} informes incluídos',
            style: t.bodySemiBold,
          ),
          const SizedBox(height: 8),
          CntSelectField<int>(
            label: 'Ativo e contrato',
            options: {
              for (var i = 0; i < draft.folders.length; i++)
                i: '${draft.folders[i].included ? "✓  " : ""}${draft.folders[i].name}',
            },
            value: index,
            onChanged: (i) => setState(() {
              index = i;
              step = entry = 0;
              error = null;
            }),
          ),
          ...folderFields(draft.folders[index]),
          const Divider(height: 32),
          Text(
            'Informe zero apenas quando confirmado. Campos vazios geram pendências. A revisão fica em memória até mudar de ano, carteira ou sair desta tela.',
            style: t.label,
          ),
          CntPreferenceSwitch(
            title: 'Residência fiscal no Brasil',
            value: draft.resident,
            onChanged: (v) => setState(() => draft.resident = v),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => process(true),
                child: const Text('Conferir na API'),
              ),
              TextButton(
                onPressed: () => process(false),
                child: const Text('Salvar JSON'),
              ),
            ],
          ),
        ],
        if (error != null)
          CntNotice(type: CntNoticeType.error, message: error!),
      ],
    );
  }

  List<Widget> folderFields(TaxFolder folder) {
    final s = folder.statement;
    return [
      CntPreferenceSwitch(
        title: 'Incluir este informe',
        value: folder.included,
        onChanged: (v) => setState(() => folder.included = v),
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
        const SizedBox(height: 12),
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
            const Text('Sem lançamentos deste ativo no ano.')
          else ...[
            CntSelectField<int>(
              label: 'Lançamento da carteira',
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
            const Divider(height: 24),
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
                      'common': folder.product == 'FIIs'
                          ? 'FIIs · comum'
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
            TextButton(
              onPressed: () => setState(() => folder.credits.remove(credit)),
              child: const Text('Remover controle'),
            ),
          ],
          TextButton.icon(
            onPressed: () => setState(() => folder.credits.add({'month': 1})),
            icon: const Icon(LucideIcons.plus, size: 16),
            label: const Text('Adicionar controle mensal'),
          ),
        ],
      ],
    ];
  }

  Widget modality(TaxData data, Map<String, String> options) =>
      CntSelectField<String>(
        label: 'Modalidade',
        value: data['mode'] as String? ?? '',
        options: {'': 'Selecione', ...options},
        onChanged: (v) => setState(() => data['mode'] = v.isEmpty ? null : v),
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
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: CntFieldWell(
          label: field.value,
          child: TextFormField(
            key: ValueKey((record, field.key)),
            initialValue: record[field.key]?.toString() ?? '',
            onChanged: (text) => record[field.key] = text,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
      ),
  ];
}
