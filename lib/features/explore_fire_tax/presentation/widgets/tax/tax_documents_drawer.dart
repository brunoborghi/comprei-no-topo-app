import 'dart:convert';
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

class TaxDocumentsDrawer extends StatefulWidget {
  const TaxDocumentsDrawer({
    super.key,
    required this.initial,
    required this.report,
    required this.onDraft,
    required this.download,
    required this.submit,
    required this.pickJson,
  });

  final TaxDraft? initial;
  final TaxReportEntity report;
  final ValueChanged<TaxDraft> onDraft;
  final ValueChanged<String?> download;
  final ValueChanged<Uint8List> submit;
  final Future<Result<Uint8List?>> Function({
    required int maxBytes,
    required String limitExceededMessage,
  })
  pickJson;

  @override
  State<TaxDocumentsDrawer> createState() => _TaxDocumentsDrawerState();
}

class _TaxDocumentsDrawerState extends State<TaxDocumentsDrawer> {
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
    final picked = await widget.pickJson(
      maxBytes: 4194304,
      limitExceededMessage: 'O limite é de 4 MB.',
    );
    if (!mounted) return;
    picked.fold(
      onSuccess: (bytes) {
        if (bytes == null) return;
        try {
          TaxDraft.validateUploadedReconciliationJson(
            bytes,
            expectedYear: widget.report.year,
            expectedRevision: widget.report.revision,
          );
          widget.submit(bytes);
        } on FormatException catch (e) {
          setState(
            () => error = e.source == null
                ? e.message
                : 'Não foi possível ler o arquivo. Selecione o JSON preenchido.',
          );
        } catch (_) {
          setState(
            () => error =
                'Não foi possível ler o arquivo. Selecione o JSON preenchido.',
          );
        }
      },
      onFailure: (failure) => setState(() => error = failure.message),
    );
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
          ..._fields(
            identity: folder,
            read: folder.readStatement,
            write: folder.writeStatement,
            labels: {
              'id': 'Referência do informe atual',
              'previousDocument': 'Documento do ano anterior',
              'broker': 'Instituição ou corretora',
              'issuer': 'Emissor',
              if (!folder.units && folder.contract == null)
                'contract': 'Contrato',
              'previousBrl': 'Saldo anterior declarado (R\$)',
              'openingBrl': 'Abertura do informe (R\$)',
              'closingBrl': widget.report.asOf != null
                  ? 'Saldo em ${TaxFormatHelpers.formatDateBr(widget.report.asOf!)} (R\$)'
                  : 'Saldo em 31/12 (R\$)',
              'incomeBrl': 'Rendimentos do informe (R\$)',
              'withheldBrl': 'IRRF do informe (R\$)',
              if (folder.units) ...{
                'openingUnits': 'Quantidade inicial',
                'closingUnits': 'Quantidade final',
              },
            },
          ),
        ] else if (step == 1) ...[
          if (folder.entries.isEmpty)
            const Text('Sem lançamentos deste ativo no ano.')
          else ...[
            CntSelectField<int>(
              label: 'Lançamento da carteira',
              value: entry,
              options: {
                for (final (i, e) in folder.entries.indexed)
                  i: '${e.included ? "✓ " : ""}${i + 1} · ${TaxFormatHelpers.formatDateBr(e.day)} · ${e.kind}',
              },
              onChanged: (i) => setState(() => entry = i),
            ),
            ..._movement(folder, folder.entries[entry]),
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
              value: credit.month,
              options: {
                for (var m = 1; m <= 12; m++)
                  m: TaxFormatHelpers.shortMonths[m - 1],
              },
              onChanged: (m) => setState(() => credit.month = m),
            ),
            _modality(
              value: credit.mode,
              onChanged: (v) => setState(() => credit.mode = v),
              options: folder.market
                  ? {
                      'common': folder.product == 'FIIs'
                          ? 'FIIs · comum'
                          : 'Operações comuns',
                      'day_trade': 'Day trade',
                    }
                  : {'investment': 'Investimento'},
            ),
            ..._fields(
              identity: credit,
              read: credit.read,
              write: credit.write,
              labels: const {
                'document': 'Comprovante ou documento',
                'priorLossBrl': 'Prejuízo anterior (R\$)',
                'creditBrl': 'Crédito (R\$)',
                'offsetBrl': 'Compensado (R\$)',
                'paidBrl': 'Pago (R\$)',
              },
            ),
            TextButton(
              onPressed: () => setState(() => folder.credits.remove(credit)),
              child: const Text('Remover controle'),
            ),
          ],
          TextButton.icon(
            onPressed: () => setState(() => folder.credits.add(TaxCreditDraft())),
            icon: const Icon(LucideIcons.plus, size: 16),
            label: const Text('Adicionar controle mensal'),
          ),
        ],
      ],
    ];
  }

  Widget _modality({
    required String? value,
    required ValueChanged<String?> onChanged,
    required Map<String, String> options,
  }) => CntSelectField<String>(
    label: 'Modalidade',
    value: value ?? '',
    options: {'': 'Selecione', ...options},
    onChanged: (v) => onChanged(v.isEmpty ? null : v),
  );

  List<Widget> _movement(TaxFolder folder, TaxEntryDraft e) {
    final trade = ['Compra', 'Venda'].contains(e.kind);
    final income = ['Dividendo', 'JCP', 'Rendimento'].contains(e.kind);
    return [
      CntPreferenceSwitch(
        title: 'Vincular documento',
        value: e.included,
        onChanged: (v) => setState(() => e.included = v),
      ),
      if (e.included) ...[
        _modality(
          value: e.mode,
          onChanged: (v) => setState(() => e.mode = v),
          options: trade
              ? (folder.market
                    ? {'common': 'Comum', 'day_trade': 'Day trade'}
                    : {'investment': 'Investimento'})
              : income
              ? {'income': 'Provento'}
              : {'corporate': 'Evento societário'},
        ),
        ..._fields(
          identity: e,
          read: e.read,
          write: e.write,
          labels: {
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
            if (folder.foreign) 'fxSource': 'Referência cambial (document:código)',
          },
        ),
      ],
    ];
  }

  List<Widget> _fields({
    required Object identity,
    required String Function(String key) read,
    required void Function(String key, String value) write,
    required Map<String, String> labels,
  }) => [
    for (final field in labels.entries)
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: CntFieldWell(
          label: field.value,
          child: TextFormField(
            key: ValueKey((identity, field.key)),
            initialValue: read(field.key),
            onChanged: (text) => write(field.key, text),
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
