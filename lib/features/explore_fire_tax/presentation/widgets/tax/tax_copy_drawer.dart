import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_copy_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class TaxCopyDrawer extends StatefulWidget {
  const TaxCopyDrawer(this.report, {super.key});

  final TaxReportEntity report;

  @override
  State<TaxCopyDrawer> createState() => _TaxCopyDrawerState();
}

class _TaxCopyDrawerState extends State<TaxCopyDrawer> {
  late final assets = TaxCopyEntry.portfolio(widget.report);
  final models = TaxCopyEntry.models();
  late bool catalog = assets.isEmpty;
  String filter = '';
  int index = 0;
  final query = TextEditingController();
  final drafts = <TaxCopyEntry, String>{};
  (TaxCopyEntry, String)? copied;

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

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
    final value = entry == null ? '' : (drafts[entry] ?? entry.text);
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
        const SizedBox(height: 14),
        TextField(
          controller: query,
          style: t.body,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: (_) => setState(() => index = 0),
          decoration: InputDecoration(
            prefixIcon: const Icon(LucideIcons.search, size: 17),
            hintText: 'Buscar ativo ou classe',
            suffixIcon: query.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    icon: const Icon(LucideIcons.x, size: 16),
                    onPressed: () => setState(() {
                      query.clear();
                      index = 0;
                    }),
                  ),
          ),
        ),
        if (!catalog && classes.length > 1) ...[
          const SizedBox(height: 10),
          CntSelectField<String>(
            label: 'Filtrar classe',
            value: filter,
            options: {'': 'Todas', for (final s in classes) s: s},
            onChanged: (v) => setState(() {
              filter = v;
              index = 0;
            }),
          ),
        ],
        const SizedBox(height: 10),
        if (entry == null)
          Text(
            'Nenhum item encontrado. Confira os filtros ou consulte os modelos por classe.',
            style: t.body,
          )
        else ...[
          Row(
            children: [
              IconButton(
                tooltip: 'Item anterior',
                onPressed: index > 0 ? () => setState(() => index--) : null,
                icon: const Icon(LucideIcons.chevronLeft, size: 18),
              ),
              Expanded(
                child: Text(
                  '${index + 1} de ${rows.length}',
                  style: t.label,
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: 'Próximo item',
                onPressed: index + 1 < rows.length
                    ? () => setState(() => index++)
                    : null,
                icon: const Icon(LucideIcons.chevronRight, size: 18),
              ),
            ],
          ),
          Text(entry.label, style: t.sectionTitle),
          const SizedBox(height: 4),
          Text(
            entry.template.destination,
            style: t.bodySemiBold.copyWith(color: c.primary),
          ),
          const SizedBox(height: 6),
          Text(entry.note, style: t.label),
          const SizedBox(height: 12),
          CntFieldWell(
            label: 'Texto para a declaração',
            child: TextFormField(
              key: ObjectKey(entry),
              initialValue: value,
              minLines: 2,
              maxLines: 8,
              autocorrect: false,
              enableSuggestions: false,
              style: t.body,
              onChanged: (s) => setState(() {
                drafts[entry] = s;
                copied = null;
              }),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (incomplete)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Complete os campos entre colchetes para copiar a descrição.',
                style: t.label.copyWith(color: c.warning),
              ),
            ),
          FilledButton.icon(
            onPressed: incomplete ? null : () => copy(entry, '', value.trim()),
            icon: Icon(
              copied == (entry, '') ? LucideIcons.check : LucideIcons.copy,
              size: 16,
            ),
            label: Text(
              copied == (entry, '') ? 'Descrição copiada' : 'Copiar descrição',
            ),
          ),
          if (entry.fields.isNotEmpty) ...[
            const Divider(height: 24),
            Text('Campos separados', style: t.bodySemiBold),
            for (final field in entry.fields.entries)
              Row(
                children: [
                  Expanded(child: Text(field.key, style: t.label)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: SelectableText(
                      field.value,
                      style: t.tableValue,
                      textAlign: TextAlign.end,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copiar ${field.key}',
                    onPressed: () => copy(entry, field.key, field.value),
                    icon: Icon(
                      copied == (entry, field.key)
                          ? LucideIcons.check
                          : LucideIcons.copy,
                      size: 16,
                      color: copied == (entry, field.key) ? c.positive : null,
                    ),
                  ),
                ],
              ),
          ],
          const Divider(height: 24),
          Text(entry.template.check, style: t.body),
          const SizedBox(height: 8),
          Text(
            'Textos sugeridos pelo Comprei no Topo. Confira a titularidade e os documentos. Edições valem só para a cópia nesta janela. O PDF usa os dados da carteira.',
            style: t.label,
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () =>
                openExternalArticle(context, entry.template.source),
            icon: const Icon(LucideIcons.externalLink, size: 16),
            label: Text(
              'Receita Federal · ${TaxCopyTemplate.sources[entry.template.source]}',
            ),
          ),
        ],
      ],
    );
  }
}
