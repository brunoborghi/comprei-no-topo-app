import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class TaxPeriodCard extends StatelessWidget {
  const TaxPeriodCard({super.key, this.data, this.onChanged});
  final TaxData? data;
  final ValueChanged<int>? onChanged;
  @override
  Widget build(BuildContext context) {
    final report = data;
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (context.findAncestorWidgetOfExactType<AppShell>() == null)
                  Text('Imposto de Renda', style: t.sectionTitle),
                Semantics(
                  header: true,
                  child: Text(
                    report == null
                        ? 'Consultando exercício…'
                        : "Exercício ${report['exercise']}",
                    style: t.headerTitle,
                  ),
                ),
                if (report != null && report['version'] != null) ...[
                  const SizedBox(height: 4),
                  Text("Versão ${report['version']}", style: t.label),
                ],
              ],
            ),
            SizedBox(
              width: 188,
              child: report == null
                  ? const CntFieldWell(
                      label: 'Ano-calendário',
                      child: CntAreaSkeleton.custom(
                        label: 'Carregando exercício',
                        child: SizedBox(
                          height: 48,
                          child: Center(child: CntBone(.5, 14)),
                        ),
                      ),
                    )
                  : CntSelectField<int>(
                      label: 'Ano-calendário',
                      value: report['year'],
                      options: {for (final y in report['years']) y: '$y'},
                      onChanged: onChanged,
                    ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (report == null)
          const CntBone(1, 76)
        else
          CntNotice(type: CntNoticeType.warning, message: report['notice']),
      ],
    );
  }
}

class TaxReportPage extends StatelessWidget {
  const TaxReportPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<TaxReportCubit>()..load(),
    child: BlocListener<PortfolioBloc, PortfolioState>(
      // Market ticks update prices but do not change the fiscal ledger.
      listenWhen: (a, b) =>
          a.ownerId != b.ownerId ||
          a.snapshot.revision != b.snapshot.revision ||
          a.snapshot.importEpoch != b.snapshot.importEpoch ||
          a.snapshot.restoreId != b.snapshot.restoreId ||
          a.snapshot.transactions != b.snapshot.transactions,
      listener: (context, _) => context.read<TaxReportCubit>().load(),
      child: const _Report(),
    ),
  );
}

class _Report extends StatefulWidget {
  const _Report();
  @override
  State<_Report> createState() => _ReportState();
}

class _ReportState extends State<_Report> {
  int tab = 0;
  Future<void> export(String name, String csv) async {
    try {
      await FilePicker.saveFile(
        fileName: name,
        bytes: utf8.encode(csv),
        mimeType: name.endsWith('.json') ? 'application/json' : 'text/csv',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          cntSnackBar(
            'Não foi possível salvar o arquivo.',
            type: CntNoticeType.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TaxReportCubit>();
    final masked = context.watch<PrivacyCubit>().state;
    final data = cubit.state.report;
    if (data == null && cubit.state.failed) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Não foi possível conferir os dados. Reabra o relatório e verifique o arquivo e a versão da carteira.',
              ),
              TextButton(
                onPressed: () => cubit.load(),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 680 ? 16 : 24),
      children: [
        if (context.findAncestorWidgetOfExactType<AppShell>() == null) ...[
          const CntPortfolioBackLinks(),
          const SizedBox(height: 16),
        ],
        TaxPeriodCard(
          data: data,
          onChanged: (year) {
            setState(() => tab = 0);
            cubit.load(year);
          },
        ),
        if (data != null) ..._sections(context, data, cubit, masked),
      ],
    );
  }

  List<Widget> _sections(
    BuildContext context,
    TaxData data,
    TaxReportCubit cubit,
    bool masked,
  ) {
    final sections = (data['sections'] as List).cast<TaxData>();
    final current = tab < sections.length ? tab : 0;
    final section = sections[current];
    final rows = (section['rows'] as List).cast<TaxData>();
    return [
      const SizedBox(height: 16),
      CntUnderlineTabs<int>(
        wrap: true,
        expand: false,
        selected: current,
        onChanged: (i) => setState(() => tab = i),
        items: [
          for (var i = 0; i < sections.length; i++)
            (
              id: i,
              label: sections[i]['title'] as String,
              count: masked ? null : (sections[i]['rows'] as List).length,
            ),
        ],
      ),
      const SizedBox(height: 12),
      if (!masked)
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            if (data['reconciliationTemplate'] is String)
              TextButton.icon(
                icon: const Icon(LucideIcons.files, size: 17),
                label: const Text('Conferir informes'),
                onPressed: () => showCntRightDrawer<void>(
                  context: context,
                  title: 'Conferir informes',
                  subtitle:
                      "Exercício ${data['exercise']} · Versão ${data['version']}",
                  body: Builder(
                    builder: (sheetContext) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Baixe o modelo, preencha os dados dos informes e selecione o arquivo preenchido para conferência.',
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            if (!mounted ||
                                context.read<PrivacyCubit>().state ||
                                cubit.state.report != data) {
                              return;
                            }
                            export(
                              "IRPF-${data['year']}.json",
                              data['reconciliationTemplate'],
                            );
                          },
                          child: const Text('Baixar modelo JSON'),
                        ),
                        TextButton(
                          onPressed: () async {
                            try {
                              final result = await FilePicker.pickFiles(
                                type: FileType.custom,
                                allowedExtensions: ['json'],
                              );
                              if (result.isEmpty) return;
                              final bytes = await result.single.readAsBytes();
                              if (!sheetContext.mounted ||
                                  ModalRoute.of(sheetContext)?.isCurrent !=
                                      true ||
                                  !context.mounted ||
                                  context.read<PrivacyCubit>().state ||
                                  cubit.state.report != data) {
                                return;
                              }

                              Navigator.of(sheetContext).pop();
                              setState(() => tab = 0);
                              await cubit.load(null, bytes);
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  cntSnackBar(
                                    'Falha ao abrir arquivo.',
                                    type: CntNoticeType.error,
                                  ),
                                );
                              }
                            }
                          },
                          child: const Text('Conferir JSON preenchido'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (rows.isNotEmpty)
              TextButton.icon(
                icon: const Icon(LucideIcons.download, size: 17),
                onPressed: () =>
                    export("IRPF-${data['year']}-$current.csv", section['csv']),
                label: const Text('Exportar CSV'),
              ),
          ],
        ),
      const SizedBox(height: 12),
      if (masked)
        const CntNotice(
          type: CntNoticeType.info,
          message: 'Dados ocultos · Para consultar, conferir e exportar os dados, desative o modo de privacidade no ícone de olho do cabeçalho.',
        )
      else if (rows.isEmpty)
        CntNotice(type: CntNoticeType.info, message: section['empty'])
      else
        CntPagedList<TaxData>(
          items: rows,
          filterKey: "${data['year']}-$tab",
          pageSize: 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, row, index) => CntDataRow(
            index: index,
            inset: 10,
            child: CntRecord(
              title: Text(row['title']),
              subtitle: Text(row['detail']),
              trailing: TextButton.icon(
                icon: const Icon(LucideIcons.copy, size: 16),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: row['copy']));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      cntSnackBar(
                        'Referência copiada.',
                        type: CntNoticeType.success,
                      ),
                    );
                  }
                },
                label: const Text('Copiar referência'),
              ),
            ),
          ),
        ),
    ];
  }
}
