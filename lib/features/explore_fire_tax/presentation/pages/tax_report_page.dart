import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_draft_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_balance_panel.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_copy_drawer.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_dashboard.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_documents_drawer.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_export_guide.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_ledger_section.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_period_card.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_scenario_drawer.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_settings_drawer.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_period_card.dart';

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

class _ReportState extends State<_Report> {
  TaxDraft? draft;

  bool get _allowed => mounted && !context.read<PrivacyCubit>().state;

  bool _isCurrent(TaxReportEntity report) =>
      _allowed && identical(context.read<TaxReportCubit>().state.report, report);

  void _notify(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(cntSnackBar(message, type: CntNoticeType.error));
    }
  }

  Future<void> _save(
    TaxReportEntity report,
    String fileName,
    Uint8List bytes,
    String mimeType,
  ) async {
    if (!_isCurrent(report)) return;
    final result = await context.read<TaxReportCubit>().saveFile(
      report: report,
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) => _notify(failure.message),
    );
  }

  void _exportGuide(TaxReportEntity report) {
    if (!_isCurrent(report)) return;
    final cubit = context.read<TaxReportCubit>();
    showCntRightDrawer<void>(
      context: context,
      title: 'Relatório PDF',
      subtitle: 'IRPF ${report.exercise}  ·  Ano-calendário ${report.year}',
      body: BlocBuilder<PrivacyCubit, bool>(
        bloc: context.read<PrivacyCubit>(),
        builder: (_, hidden) => BlocBuilder<TaxReportCubit, TaxReportState>(
          bloc: cubit,
          builder: (_, state) =>
              hidden || !mounted || !identical(state.report, report)
              ? const Text('Consulta indisponível.')
              : TaxExportGuide(
                  report: report,
                  generate: () => _generatePdf(report),
                ),
        ),
      ),
    );
  }

  Future<void> _generatePdf(TaxReportEntity report) async {
    if (!_isCurrent(report)) return;
    final result = await context.read<TaxReportCubit>().exportPdf(report);
    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) => _notify(failure.message),
    );
  }

  void _openDocuments(TaxReportEntity report) {
    if (!_isCurrent(report)) return;
    final template = report.reconciliationTemplate;
    if (template == null) return;
    final cubit = context.read<TaxReportCubit>();
    final privacy = context.read<PrivacyCubit>();
    showCntRightDrawer<void>(
      context: context,
      title: 'Conferir informes',
      width: 540,
      subtitle: 'Ano-calendário ${report.year}  ·  Exercício ${report.exercise}',
      body: BlocBuilder<PrivacyCubit, bool>(
        bloc: privacy,
        builder: (context, hidden) =>
            BlocBuilder<TaxReportCubit, TaxReportState>(
              bloc: cubit,
              builder: (ctx, state) {
                if (hidden || !_isCurrent(report)) {
                  return const Text(
                    'Consulta indisponível. Feche o painel e volte ao relatório.',
                  );
                }
                return TaxDocumentsDrawer(
                  initial: draft,
                  report: report,
                  onDraft: (value) {
                    if (_isCurrent(report)) draft = value;
                  },
                  download: (value) => _save(
                    report,
                    'IRPF-${report.year}.json',
                    Uint8List.fromList(utf8.encode(value ?? template)),
                    'application/json',
                  ),
                  pickJson: cubit.pickJsonFile,
                  submit: (bytes) {
                    if (!_isCurrent(report) ||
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
    final state = context.watch<TaxReportCubit>().state;
    final cubit = context.read<TaxReportCubit>();
    final masked = context.watch<PrivacyCubit>().state;
    final data = state.report;
    if (state.failed) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.fileWarning, size: 32),
              const SizedBox(height: 12),
              Text(
                state.failureMessage,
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
      key: ValueKey(data?.year),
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
            onDocuments: data.reconciliationTemplate != null
                ? () => _openDocuments(data)
                : null,
            onReset: () => cubit.load(),
            onPdf: state.isGeneratingPdf ? null : () => _exportGuide(data),
            onCsv: (index, csv) => _save(
              data,
              'IRPF-${data.year}-$index.csv',
              Uint8List.fromList(utf8.encode(csv)),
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

  final TaxReportEntity report;
  final bool masked;
  final VoidCallback? onDocuments;
  final VoidCallback? onPdf;
  final VoidCallback onReset;
  final void Function(int, String) onCsv;

  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> {
  late final List<TaxSectionEntity> sections = widget.report.sections;
  late final List<TaxCalendarMonthEntity> periods =
      widget.report.calendar ?? const [];
  late final int pending = sections.indexWhere((s) => s.title == 'Pendências');
  late final bool reconciled = pending >= 0;
  late int tab = reconciled && sections[pending].rows.isNotEmpty ? pending : 0;
  int month = 0;
  final Set<TaxSectionRowEntity> reviewed = <TaxSectionRowEntity>{};

  int get total => sections.fold(0, (n, s) => n + s.rows.length);

  bool _isMonthly(int index) =>
      sections[index].rows.any((e) => e.origin.month != null);

  void _openAdjustments(int start) {
    final cubit = context.read<TaxReportCubit>();
    final privacy = context.read<PrivacyCubit>();
    final report = widget.report;
    final assessmentPeriods =
        report.assessment?.periods ?? const <TaxPeriodAssessmentEntity>[];
    final initialMonth = month == 0 && start == 3 && assessmentPeriods.isNotEmpty
        ? assessmentPeriods.last.month
        : month;
    showCntRightDrawer<void>(
      context: context,
      title: 'Ajustes fiscais',
      subtitle: 'Bolsa brasileira  ·  ${report.year}',
      body: BlocBuilder<PrivacyCubit, bool>(
        bloc: privacy,
        builder: (_, hidden) => BlocBuilder<TaxReportCubit, TaxReportState>(
          bloc: cubit,
          builder: (_, state) =>
              hidden || !mounted || !identical(state.report, report)
              ? const Text('Consulta indisponível.')
              : TaxSettingsDrawer(
                  report: report,
                  start: start,
                  month: initialMonth,
                  pickJson: cubit.pickJsonFile,
                  save: (changes) async {
                    if (privacy.state || !mounted) {
                      return cubit.updateInputs(report, changes);
                    }
                    return cubit.updateInputs(report, changes);
                  },
                ),
        ),
      ),
    );
  }

  void _switchTab(int index) => setState(() {
    tab = index;
    if (!_isMonthly(index) || index == pending) month = 0;
  });

  void _chooseMonth(int value) => setState(() {
    month = month == value ? 0 : value;
    if (month != 0 && !_isMonthly(tab)) {
      final index = sections.indexWhere(
        (e) => e.title == (reconciled ? 'Operações' : 'Renda variável'),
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
    final rows = section.rows;
    final masked = widget.masked;
    final modern = periods.isNotEmpty;
    final cubit = context.read<TaxReportCubit>();
    final privacy = context.read<PrivacyCubit>();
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
        if (modern && (widget.report.year == 2025 || widget.report.year == 2026))
          TextButton.icon(
            icon: const Icon(LucideIcons.calculator, size: 16),
            label: const Text('Simular IR'),
            onPressed: () => showCntRightDrawer<void>(
              context: context,
              title: 'Simulação mensal',
              subtitle: 'Cenário independente  ·  ${widget.report.year}',
              body: BlocBuilder<PrivacyCubit, bool>(
                bloc: privacy,
                builder: (_, hidden) =>
                    BlocBuilder<TaxReportCubit, TaxReportState>(
                      bloc: cubit,
                      builder: (_, state) =>
                          hidden || !mounted || state.report != widget.report
                          ? const Text('Consulta indisponível.')
                          : TaxScenarioDrawer(
                              year: widget.report.year,
                              last: periods.length,
                              initial: month == 0 ? periods.length : month,
                              simulate: cubit.simulateScenario,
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
                'IRPF ${widget.report.exercise}  ·  Ano-calendário ${widget.report.year}',
            width: 520,
            body: BlocProvider<PrivacyCubit>.value(
              value: privacy,
              child: BlocBuilder<PrivacyCubit, bool>(
                builder: (_, hidden) =>
                    BlocBuilder<TaxReportCubit, TaxReportState>(
                      bloc: cubit,
                      builder: (_, state) =>
                          hidden ||
                              !mounted ||
                              !identical(state.report, widget.report)
                          ? const Text('Consulta indisponível.')
                          : TaxCopyDrawer(widget.report),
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
            onPressed: () => widget.onCsv(tab, section.csv),
            child: const Text('Exportar CSV'),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!masked && modern) ...[
          TaxDashboard(
            periods: periods,
            hasDocuments: widget.onDocuments != null,
            annualSales: widget.report.annualSalesBrl,
            month: month,
            choose: _chooseMonth,
            reviewed: reviewed.length,
            total: total,
            sections: sections,
            pending: pending,
            switchTab: _switchTab,
            actions: actions,
            balance: !reconciled && widget.report.assessment != null
                ? TaxBalancePanel(
                    report: widget.report,
                    month: month,
                    edit: _openAdjustments,
                    selectMonth: _chooseMonth,
                  )
                : null,
          ),
          const SizedBox(height: 16),
        ],
        CntUnderlineTabs<int>(
          wrap: true,
          expand: false,
          selected: tab,
          onChanged: _switchTab,
          items: [
            for (var i = 0; i < sections.length; i++)
              (
                id: i,
                label: sections[i].title,
                count: masked ? null : sections[i].rows.length,
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (masked)
          const CntNotice(
            type: CntNoticeType.info,
            message:
                'Dados ocultos · Desative a privacidade para consultar os registros e exportar arquivos.',
          )
        else ...[
          if (!modern) actions,
          TaxLedgerSection(
            key: ValueKey((tab, month)),
            rows: rows,
            section: section,
            month: month,
            reviewed: reviewed,
            onReview: (row) => setState(() {
              if (!reviewed.add(row)) reviewed.remove(row);
            }),
            clearMonth: () => _chooseMonth(0),
            modern: modern,
            export: () => widget.onCsv(tab, section.csv),
          ),
          const SizedBox(height: 16),
          TaxResourcesFooter(notice: modern ? widget.report.notice : null),
        ],
      ],
    );
  }
}
