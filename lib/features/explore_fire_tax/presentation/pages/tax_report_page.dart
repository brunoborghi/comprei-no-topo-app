import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';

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

class TaxReportPage extends StatelessWidget {
  const TaxReportPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<TaxReportCubit>()..load(),
    child: BlocListener<PortfolioBloc, PortfolioState>(
      listenWhen: (a, b) => a.snapshot != b.snapshot,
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
          const SnackBar(content: Text('Não foi possível salvar o arquivo.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TaxReportCubit>();
    final masked = context.watch<PrivacyCubit>().state;
    final data = cubit.state.report;
    if (data == null) {
      return cubit.state.failed
          ? Center(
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
            )
          : const CntAreaSkeleton.compact(
              metrics: 3,
              label: 'Carregando Imposto de Renda',
            );
    }
    final sections = (data['sections'] as List).cast<TaxData>();
    final current = tab < sections.length ? tab : 0;
    final section = sections[current];
    final rows = (section['rows'] as List).cast<TaxData>();
    return ListView(
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 400 ? 8 : 16),
      children: [
        const CntPortfolioBackLinks(),
        const SizedBox(height: 16),
        CntSectionCard(
          title: 'Imposto de Renda',
          subtitle: "Exercício ${data['exercise']}",
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 220,
                  child: CntSelectField<int>(
                    label: 'Ano-calendário',
                    value: data['year'],
                    options: {for (final y in data['years']) y: '$y'},
                    onChanged: (year) {
                      setState(() => tab = 0);
                      cubit.load(year);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CntNotice(type: CntNoticeType.warning, message: data['notice']),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CntUnderlineTabs<int>(
          wrap: true,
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
                OutlinedButton(
                  child: const Text('Conferir informes'),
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
                                    const SnackBar(
                                      content: Text('Falha ao abrir arquivo.'),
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
              OutlinedButton(
                onPressed: rows.isEmpty
                    ? null
                    : () => export(
                        "IRPF-${data['year']}-$current.csv",
                        section['csv'],
                      ),
                child: const Text('Exportar CSV'),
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
            itemBuilder: (context, row, _) => CntSectionCard(
              title: row['title'],
              subtitle: row['detail'],
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: row['copy']));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Referência copiada.')),
                      );
                    }
                  },
                  child: const Text('Copiar referência'),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
