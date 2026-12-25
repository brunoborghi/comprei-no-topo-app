import 'dart:convert';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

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

import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';

import 'tax_copy.dart';
import 'tax_document.dart';
import 'tax_draft.dart';

import 'tax_inputs.dart';

part 'tax_export.dart';
part 'tax_copy_drawer.dart';

part 'tax_dashboard.dart';
part 'tax_balance.dart';
part 'tax_settings.dart';
part 'tax_ledger.dart';
part 'tax_forms.dart';
part 'tax_scenario.dart';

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
                  Text(
                    [
                      if (report['asOf'] case String day) 'Até ${_date(day)}',
                      if (report['calendar'] == null) report['version'],
                    ].join('  ·  '),
                    style: t.label,
                  ),
                ],
              ],
            ),
            SizedBox(
              width:
                  MediaQuery.sizeOf(context).width < 560 &&
                      report?['calendar'] != null
                  ? 128
                  : 188,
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
        else if (report['calendar'] == null)
          Text(report['notice'], style: t.label),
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
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        buildWhen: (a, b) =>
            a.ownerId != b.ownerId ||
            a.snapshot.revision != b.snapshot.revision ||
            a.snapshot.importEpoch != b.snapshot.importEpoch ||
            a.snapshot.restoreId != b.snapshot.restoreId ||
            a.snapshot.transactions != b.snapshot.transactions,
        builder: (_, state) => _Report(key: ObjectKey(state.snapshot)),
      ),
    ),
  );
}

class _Report extends StatefulWidget {
  const _Report({super.key});
  @override
  State<_Report> createState() => _ReportState();
}

String _date(String day) => day.split('-').reversed.join('/');
String _money(Object? value) =>
    value is num ? AppFormatters.brl(value.toDouble()) : 'A conferir';
List<TaxData> _list(Object? data) =>
    (data as List? ?? const []).cast<TaxData>();
TaxData _origin(TaxData row) => row['origin'] as TaxData? ?? const {};
const _months = [
  'Jan',
  'Fev',
  'Mar',
  'Abr',
  'Mai',
  'Jun',
  'Jul',
  'Ago',
  'Set',
  'Out',
  'Nov',
  'Dez',
];

class _ReportState extends State<_Report> {
  TaxDraft? draft;
  bool generating = false;
  bool get allowed => mounted && !context.read<PrivacyCubit>().state;
  bool current(TaxData report) =>
      allowed && identical(context.read<TaxReportCubit>().state.report, report);

  void notify(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(cntSnackBar(message, type: CntNoticeType.error));
    }
  }

  Future<void> save(
    TaxData report,
    String file,
    Uint8List bytes,
    String mime,
  ) async {
    if (!current(report)) return;
    try {
      await FilePicker.saveFile(fileName: file, bytes: bytes, mimeType: mime);
    } catch (_) {
      notify('Não foi possível salvar o arquivo.');
    }
  }

  void exportGuide(TaxData report) {
    if (!current(report)) return;
    final cubit = context.read<TaxReportCubit>();
    showCntRightDrawer<void>(
      context: context,
      title: 'Relatório PDF',
      subtitle:
          'IRPF ${report["exercise"]}  ·  Ano-calendário ${report["year"]}',
      body: BlocBuilder<PrivacyCubit, bool>(
        bloc: context.read<PrivacyCubit>(),
        builder: (_, hidden) =>
            BlocBuilder<TaxReportCubit, ({TaxData? report, bool failed})>(
              bloc: cubit,
              builder: (_, state) =>
                  hidden || !mounted || !identical(state.report, report)
                  ? const Text('Consulta indisponível.')
                  : _ExportGuide(report: report, generate: () => pdf(report)),
            ),
      ),
    );
  }

  Future<void> pdf(TaxData report) async {
    if (!current(report)) return;
    setState(() => generating = true);
    try {
      final bytes = await taxPdf(report);
      await save(
        report,
        'Conferencia-IR-${report["year"]}.pdf',
        bytes,
        'application/pdf',
      );
    } catch (_) {
      notify('Não foi possível gerar o PDF.');
    } finally {
      if (mounted) setState(() => generating = false);
    }
  }

  void documents(TaxData report) {
    if (!current(report)) return;
    final cubit = context.read<TaxReportCubit>();
    final privacy = context.read<PrivacyCubit>();
    final json = report['reconciliationTemplate'] as String;
    showCntRightDrawer<void>(
      context: context,
      title: 'Conferir informes',
      width: 540,
      subtitle:
          'Ano-calendário ${report["year"]}  ·  Exercício ${report["exercise"]}',
      body: BlocBuilder<PrivacyCubit, bool>(
        bloc: privacy,
        builder: (context, hidden) =>
            BlocBuilder<TaxReportCubit, ({TaxData? report, bool failed})>(
              bloc: cubit,
              builder: (ctx, state) {
                if (hidden || !current(report)) {
                  return const Text(
                    'Consulta indisponível. Feche o painel e volte ao relatório.',
                  );
                }
                return _Documents(
                  initial: draft,
                  report: report,
                  onDraft: (value) {
                    if (current(report)) draft = value;
                  },
                  download: (value) => save(
                    report,
                    'IRPF-${report["year"]}.json',
                    utf8.encode(value ?? json),
                    'application/json',
                  ),
                  submit: (bytes) {
                    if (!current(report) ||
                        ModalRoute.of(ctx)?.isCurrent != true) {
                      return;
                    }
                    Navigator.of(ctx).pop();
                    cubit.load(null, bytes);
                  },
                );
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TaxReportCubit>();
    final masked = context.watch<PrivacyCubit>().state;
    final data = cubit.state.report;
    if (cubit.state.failed) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.fileWarning, size: 32),
              const SizedBox(height: 12),
              Text(
                cubit.failureMessage,
                style: context.cntText.body,
                textAlign: TextAlign.center,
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
      key: ValueKey(data?['year']),
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 680 ? 16 : 24),
      children: [
        if (context.findAncestorWidgetOfExactType<AppShell>() == null) ...[
          const CntPortfolioBackLinks(),
          const SizedBox(height: 16),
        ],
        TaxPeriodCard(
          data: data,
          onChanged: (year) {
            draft = null;
            cubit.load(year);
          },
        ),
        if (data != null)
          _Workspace(
            key: ObjectKey(data),
            report: data,
            masked: masked,
            onDocuments: data['reconciliationTemplate'] is String
                ? () => documents(data)
                : null,
            onReset: () => cubit.load(),
            onPdf: generating ? null : () => exportGuide(data),
            onCsv: (index, csv) => save(
              data,
              'IRPF-${data["year"]}-$index.csv',
              utf8.encode(csv),
              'text/csv',
            ),
          ),
      ],
    );
  }
}

class _Workspace extends StatefulWidget {
  const _Workspace({
    super.key,
    required this.report,
    required this.masked,
    required this.onDocuments,
    required this.onPdf,
    required this.onCsv,
    required this.onReset,
  });
  final TaxData report;
  final bool masked;
  final VoidCallback? onDocuments, onPdf;
  final VoidCallback onReset;
  final void Function(int, String) onCsv;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> {
  late final sections = _list(widget.report['sections']);
  late final periods = _list(widget.report['calendar']);
  late final pending = sections.indexWhere((s) => s['title'] == 'Pendências');
  late final reconciled = pending >= 0;
  late int tab = reconciled && _list(sections[pending]['rows']).isNotEmpty
      ? pending
      : 0;
  int month = 0;
  final reviewed = <TaxData>{};
  int get total => sections.fold(0, (n, s) => n + _list(s['rows']).length);
  bool monthly(int index) =>
      _list(sections[index]['rows']).any((e) => _origin(e)['month'] != null);
  void adjust(int start) {
    final cubit = context.read<TaxReportCubit>();
    final privacy = context.read<PrivacyCubit>();
    final report = widget.report;
    showCntRightDrawer<void>(
      context: context,
      title: 'Ajustes fiscais',
      subtitle: 'Bolsa brasileira  ·  ${report["year"]}',
      body: BlocBuilder<PrivacyCubit, bool>(
        bloc: privacy,
        builder: (_, hidden) =>
            BlocBuilder<TaxReportCubit, ({TaxData? report, bool failed})>(
              bloc: cubit,
              builder: (_, state) =>
                  hidden || !mounted || !identical(state.report, report)
                  ? const Text('Consulta indisponível.')
                  : _TaxSettings(
                      report: report,
                      start: start,
                      month: month == 0 && start == 3
                          ? _list(report['assessment']['periods']).last['month']
                                as int
                          : month,
                      save: (changes) async {
                        if (privacy.state || !mounted) return;
                        await cubit.updateInputs(report, changes);
                      },
                    ),
            ),
      ),
    );
  }

  void switchTab(int index) => setState(() {
    tab = index;
    if (!monthly(index) || index == pending) month = 0;
  });
  void chooseMonth(int value) => setState(() {
    month = month == value ? 0 : value;
    if (month != 0 && !monthly(tab)) {
      final index = sections.indexWhere(
        (e) => e['title'] == (reconciled ? 'Operações' : 'Renda variável'),
      );
      tab = index < 0 ? 0 : index;
    }
  });

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) {
      return const Text('Sem seções disponíveis para este ano.');
    }
    final section = sections[tab];
    final rows = _list(section['rows']);
    final masked = widget.masked;
    final modern = periods.isNotEmpty;
    final cubit = context.read<TaxReportCubit>();
    final privacy = context.read<PrivacyCubit>();
    final simulate = cubit.simulate;
    final actions = Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (widget.onDocuments != null)
          FilledButton.icon(
            onPressed: widget.onDocuments,
            icon: const Icon(LucideIcons.files, size: 16),
            label: const Text('Conferir informes'),
          ),
        if (modern &&
            simulate != null &&
            (widget.report['year'] == 2025 || widget.report['year'] == 2026))
          TextButton.icon(
            icon: const Icon(LucideIcons.calculator, size: 16),
            label: const Text('Simular IR'),
            onPressed: () => showCntRightDrawer<void>(
              context: context,
              title: 'Simulação mensal',
              subtitle: 'Cenário independente  ·  ${widget.report["year"]}',
              body: BlocBuilder<PrivacyCubit, bool>(
                bloc: privacy,
                builder: (_, hidden) =>
                    BlocBuilder<
                      TaxReportCubit,
                      ({TaxData? report, bool failed})
                    >(
                      bloc: cubit,
                      builder: (_, state) =>
                          hidden || !mounted || state.report != widget.report
                          ? const Text('Consulta indisponível.')
                          : _Scenario(
                              year: widget.report['year'],
                              last: periods.length,
                              initial: month == 0 ? periods.length : month,
                              simulate: simulate,
                            ),
                    ),
              ),
            ),
          ),
        if (reconciled)
          TextButton.icon(
            onPressed: widget.onReset,
            icon: const Icon(LucideIcons.undo2, size: 16),
            label: const Text('Voltar à carteira'),
          ),
        TextButton.icon(
          icon: const Icon(LucideIcons.copy, size: 16),
          label: const Text('Copia e Cola'),
          onPressed: () => showCntRightDrawer<void>(
            context: context,
            title: 'Copia e Cola',
            subtitle:
                'IRPF ${widget.report["exercise"]}  ·  Ano-calendário ${widget.report["year"]}',
            width: 520,
            body: BlocProvider<PrivacyCubit>.value(
              value: privacy,
              child: BlocBuilder<PrivacyCubit, bool>(
                builder: (_, hidden) =>
                    BlocBuilder<
                      TaxReportCubit,
                      ({TaxData? report, bool failed})
                    >(
                      bloc: cubit,
                      builder: (_, state) =>
                          hidden ||
                              !mounted ||
                              !identical(state.report, widget.report)
                          ? const Text('Consulta indisponível.')
                          : _TaxCopyDrawer(widget.report),
                    ),
              ),
            ),
          ),
        ),
        if (total > 0)
          TextButton.icon(
            onPressed: widget.onPdf,
            icon: const Icon(LucideIcons.fileText, size: 16),
            label: Text(widget.onPdf == null ? 'Gerando…' : 'Relatório PDF'),
          ),
        if (!modern && rows.isNotEmpty)
          TextButton(
            onPressed: () => widget.onCsv(tab, section['csv']),
            child: const Text('Exportar CSV'),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!masked && modern) ...[
          _Dashboard(
            periods: periods,
            hasDocuments: widget.onDocuments != null,
            annualSales: widget.report['annualSalesBrl'],
            month: month,
            choose: chooseMonth,
            reviewed: reviewed.length,
            total: total,
            sections: sections,
            pending: pending,
            switchTab: switchTab,
            actions: actions,
            balance: !reconciled && widget.report['assessment'] is TaxData
                ? _TaxBalancePanel(
                    report: widget.report,
                    month: month,
                    edit: cubit.writeInputs == null ? null : adjust,
                    selectMonth: chooseMonth,
                  )
                : null,
          ),
          const SizedBox(height: 16),
        ],
        CntUnderlineTabs<int>(
          wrap: true,
          expand: false,
          selected: tab,
          onChanged: switchTab,
          items: [
            for (var i = 0; i < sections.length; i++)
              (
                id: i,
                label: sections[i]['title'] as String,
                count: masked ? null : _list(sections[i]['rows']).length,
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (masked)
          const CntNotice(
            type: CntNoticeType.info,
            message: 'Dados ocultos · Desative a privacidade para consultar os registros e exportar arquivos.',
          )
        else ...[
          if (!modern) actions,
          _Ledger(
            key: ValueKey((tab, month)),
            rows: rows,
            section: section,
            month: month,
            reviewed: reviewed,
            onReview: (row) => setState(() {
              if (!reviewed.add(row)) reviewed.remove(row);
            }),
            clearMonth: () => chooseMonth(0),
            modern: modern,
            export: () => widget.onCsv(tab, section['csv']),
          ),
          const SizedBox(height: 16),
          _Resources(notice: modern ? widget.report['notice'] : null),
        ],
      ],
    );
  }
}
