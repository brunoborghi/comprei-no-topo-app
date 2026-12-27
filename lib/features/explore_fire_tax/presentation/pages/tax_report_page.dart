import 'dart:convert';

import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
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
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';

import 'tax_data.dart';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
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
                        ? 'Consultando o imposto…'
                        : "Imposto de ${report['year']}",
                    style: t.headerTitle,
                  ),
                ),
                if (report != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    "Declaração em ${report['exercise']}",
                    style: t.bodySemiBold,
                  ),
                ],
                if (report != null && report['version'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (report['asOf'] case String day)
                        'Dados até ${_date(day)}',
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
                      label: 'Ano',
                      child: CntAreaSkeleton.custom(
                        label: 'Carregando o ano',
                        child: SizedBox(
                          height: 48,
                          child: Center(child: CntBone(.5, 14)),
                        ),
                      ),
                    )
                  : CntSelectField<int>(
                      label: 'Ano',
                      value: report['year'] as int,
                      options: {
                        for (final y
                            in (report['years'] as List<Object?>).cast<int>())
                          y: '$y',
                      },
                      onChanged: onChanged,
                    ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (report == null)
          const CntBone(1, 76)
        else if (report['calendar'] == null)
          Text(report['notice'] as String, style: t.label),
      ],
    );
  }
}

class TaxReportPage extends StatelessWidget {
  const TaxReportPage({super.key});
  @override
  Widget build(BuildContext context) =>
      BlocSelector<PortfolioFeed, PortfolioView, String>(
        selector: (state) => state.ownerId,
        builder: (context, owner) => BlocProvider<TaxReportBloc>(
          key: ValueKey(owner),
          create: (_) => ScreenFactory.taxReportBloc()
            ..add(
              TaxReportRequested(
                revision: context.read<PortfolioFeed>().state.snapshot.revision,
              ),
            ),
          child: BlocConsumer<PortfolioFeed, PortfolioView>(
            listenWhen: (before, after) =>
                before.ownerId == after.ownerId &&
                _ledgerChanged(before, after),
            listener: (context, state) => context.read<TaxReportBloc>().add(
              TaxReportRequested(revision: state.snapshot.revision),
            ),
            buildWhen: _ledgerChanged,
            builder: (_, state) => _Report(key: ObjectKey(state.snapshot)),
          ),
        ),
      );

  // Market ticks update prices but do not change the fiscal ledger.
  static bool _ledgerChanged(PortfolioView a, PortfolioView b) =>
      a.ownerId != b.ownerId ||
      a.snapshot.revision != b.snapshot.revision ||
      a.snapshot.importEpoch != b.snapshot.importEpoch ||
      a.snapshot.restoreId != b.snapshot.restoreId ||
      a.snapshot.transactions != b.snapshot.transactions;
}

class _Report extends StatefulWidget {
  const _Report({super.key});
  @override
  State<_Report> createState() => _ReportState();
}

String _yearLabel(TaxData report) =>
    'Imposto de ${report['year']} · declaração em ${report['exercise']}';

/// Section titles are keys of the API contract. Only the display changes.
String _sectionLabel(String title) =>
    title == 'Apuração' ? 'Cálculo do mês' : title;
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
  bool current(TaxData report) {
    if (!allowed) return false;
    final bloc = context.read<TaxReportBloc>();
    final basis = bloc.state.report;
    return basis != null &&
        bloc.isCurrent(basis) &&
        identical(basis.fields, report);
  }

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
    final bloc = context.read<TaxReportBloc>();
    showCntRightDrawer<void>(
      context: context,
      title: 'Resumo em PDF',
      subtitle: _yearLabel(report),
      body: BlocBuilder<PrivacyCubit, bool>(
        bloc: context.read<PrivacyCubit>(),
        builder: (_, hidden) => BlocBuilder<TaxReportBloc, TaxReportState>(
          bloc: bloc,
          builder: (_, state) =>
              hidden || !mounted || !identical(state.report?.fields, report)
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
    final bloc = context.read<TaxReportBloc>();
    final privacy = context.read<PrivacyCubit>();
    final json = report['reconciliationTemplate'] as String;
    showCntRightDrawer<void>(
      context: context,
      title: 'Conferir informes',
      width: 540,
      subtitle: _yearLabel(report),
      body: BlocBuilder<PrivacyCubit, bool>(
        bloc: privacy,
        builder: (context, hidden) => BlocBuilder<TaxReportBloc, TaxReportState>(
          bloc: bloc,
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
                if (!current(report) || ModalRoute.of(ctx)?.isCurrent != true) {
                  return;
                }
                Navigator.of(ctx).pop();
                bloc.add(TaxReconciliationRequested(bloc.state.report!, bytes));
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TaxReportBloc>();
    final current = context.select(
      (TaxReportBloc b) => (
        report: b.state.report,
        failed: b.state.failed,
        failure: b.state.failure,
      ),
    );
    final masked = context.select((PrivacyCubit c) => c.state);
    final data = current.report?.fields;
    final revision = context.read<PortfolioFeed>().state.snapshot.revision;
    void refresh([int? year]) =>
        bloc.add(TaxReportRequested(year: year, revision: revision));
    if (current.failed) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.fileWarning, size: 32),
              const SizedBox(height: 12),
              Text(
                current.failure!.message,
                style: context.cntText.body,
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: () => refresh(),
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
            refresh(year);
          },
        ),
        if (data != null) const SizedBox(height: 20),
        if (data != null)
          _Workspace(
            key: ObjectKey(data),
            basis: current.report!,
            masked: masked,
            onDocuments: data['reconciliationTemplate'] is String
                ? () => documents(data)
                : null,
            onReset: () => refresh(),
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
    required this.basis,
    required this.masked,
    required this.onDocuments,
    required this.onPdf,
    required this.onCsv,
    required this.onReset,
  });
  final TaxReport basis;
  TaxData get report => basis.fields;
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
    final bloc = context.read<TaxReportBloc>();
    final privacy = context.read<PrivacyCubit>();
    final report = widget.report;
    showCntRightDrawer<void>(
      context: context,
      title: 'Ajustes fiscais',
      subtitle: 'Bolsa brasileira  ·  ${report["year"]}',
      body: BlocBuilder<PrivacyCubit, bool>(
        bloc: privacy,
        builder: (_, hidden) => BlocBuilder<TaxReportBloc, TaxReportState>(
          bloc: bloc,
          builder: (_, state) =>
              hidden || !mounted || !identical(state.report?.fields, report)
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
                    final result = await bloc.save(widget.basis, changes);
                    if (result.failureOrNull case final error?) {
                      throw FormatException(error.message);
                    }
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
    final bloc = context.read<TaxReportBloc>();
    final privacy = context.read<PrivacyCubit>();
    final report = widget.report;
    final canSimulate =
        modern && (report['year'] == 2025 || report['year'] == 2026);
    final reviewStep = _TaxStep(
      title: 'Confira bens e rendimentos',
      text: widget.onDocuments != null
          ? 'Compare os registros da carteira com os informes das instituições.'
          : 'Neste ano, compare os registros com os documentos das instituições.',
      primary: widget.onDocuments == null
          ? null
          : FilledButton.icon(
              onPressed: widget.onDocuments,
              icon: const Icon(LucideIcons.files, size: 16),
              label: const Text('Conferir informes'),
            ),
      others: [
        if (reconciled)
          TextButton.icon(
            onPressed: widget.onReset,
            icon: const Icon(LucideIcons.undo2, size: 16),
            label: const Text('Voltar à carteira'),
          ),
        if (!modern && rows.isNotEmpty)
          TextButton(
            onPressed: () => widget.onCsv(tab, section['csv'] as String),
            child: const Text('Baixar planilha'),
          ),
      ],
      child: _ReviewProgress(
        reviewed: reviewed.length,
        total: total,
        matches: reconciled
            ? _list(sections.first['rows'])
                  .where((r) => r['status'] == 'matched')
                  .length
            : null,
        issues: reconciled ? _list(sections[pending]['rows']).length : 0,
        onIssues: () => switchTab(pending),
      ),
    );
    final summaryStep = _TaxStep(
      title: 'Gere o resumo',
      text: 'Leve para a declaração os valores conferidos e os textos de cada bem.',
      primary: total == 0
          ? null
          : FilledButton.icon(
              onPressed: widget.onPdf,
              icon: const Icon(LucideIcons.fileText, size: 16),
              label: Text(
                widget.onPdf == null ? 'Gerando…' : 'Gerar resumo em PDF',
              ),
            ),
      others: [
        TextButton.icon(
          icon: const Icon(LucideIcons.copy, size: 16),
          label: const Text('Copiar textos'),
          onPressed: () => showCntRightDrawer<void>(
            context: context,
            title: 'Textos para a declaração',
            subtitle: _yearLabel(widget.report),
            width: 520,
            body: BlocProvider<PrivacyCubit>.value(
              value: privacy,
              child: BlocBuilder<PrivacyCubit, bool>(
                builder: (_, hidden) =>
                    BlocBuilder<TaxReportBloc, TaxReportState>(
                      bloc: bloc,
                      builder: (_, state) =>
                          hidden ||
                              !mounted ||
                              !identical(state.report?.fields, widget.report)
                          ? const Text('Consulta indisponível.')
                          : _TaxCopyDrawer(widget.report),
                    ),
              ),
            ),
          ),
        ),
      ],
    );
    final tabs = CntUnderlineTabs<int>(
      wrap: true,
      expand: false,
      selected: tab,
      onChanged: switchTab,
      items: [
        for (var i = 0; i < sections.length; i++)
          (
            id: i,
            label: _sectionLabel(sections[i]['title'] as String),
            count: masked ? null : _list(sections[i]['rows']).length,
          ),
      ],
    );
    if (masked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tabs,
          const SizedBox(height: 12),
          const CntNotice(
            type: CntNoticeType.info,
            message: 'Dados ocultos. Mostre os valores para consultar os registros e gerar arquivos.',
          ),
        ],
      );
    }
    final steps = [
      if (modern)
        _TaxStep(
          title: 'Confira os meses',
          text: 'Escolha um mês para ver as vendas e o cálculo. Eventos como desdobramentos ficam separados.',
          others: [
            if (canSimulate)
              TextButton.icon(
                icon: const Icon(LucideIcons.calculator, size: 16),
                label: const Text('Simular um mês'),
                onPressed: () => showCntRightDrawer<void>(
                  context: context,
                  title: 'Simulação mensal',
                  subtitle: 'Não altera a carteira · ${widget.report["year"]}',
                  body: BlocBuilder<PrivacyCubit, bool>(
                    bloc: privacy,
                    builder: (_, hidden) =>
                        BlocBuilder<TaxReportBloc, TaxReportState>(
                          bloc: bloc,
                          builder: (_, state) =>
                              hidden ||
                                  !mounted ||
                                  state.report?.fields != widget.report
                              ? const Text('Consulta indisponível.')
                              : _Scenario(
                                  year: widget.report['year'] as int,
                                  last: periods.length,
                                  initial: month == 0 ? periods.length : month,
                                  simulate: (scenario) async {
                                    final result = await bloc.simulate(
                                      widget.basis,
                                      scenario,
                                    );
                                    if (result.failureOrNull
                                        case final error?) {
                                      throw FormatException(error.message);
                                    }
                                    return result.dataOrNull!;
                                  },
                                ),
                        ),
                  ),
                ),
              ),
          ],
          child: _Dashboard(
            periods: periods,
            annualSales: report['annualSalesBrl'] as num?,
            month: month,
            choose: chooseMonth,
            balance: !reconciled && report['assessment'] is TaxData
                ? _TaxBalancePanel(
                    report: report,
                    month: month,
                    edit: adjust,
                    selectMonth: chooseMonth,
                  )
                : null,
          ),
        ),
      reviewStep,
      summaryStep,
    ];
    final ledger = [
      const SizedBox(height: 16),
      tabs,
      const SizedBox(height: 12),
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
        export: () => widget.onCsv(tab, section['csv'] as String),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, step) in steps.indexed) ...[
          if (i > 0) Divider(height: 48, color: context.cnt.borderSubtle),
          _TaxStepHeading(number: i + 1, step: step),
          if (step == reviewStep) ...ledger,
        ],
        const SizedBox(height: 16),
        _Resources(notice: modern ? report['notice'] as String : null),
      ],
    );
  }
}
