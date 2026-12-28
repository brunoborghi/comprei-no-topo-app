import 'dart:convert';

import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';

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

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';

import 'tax_assessment.dart';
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

/// Ano do relatório, a data dos dados e a troca de ano.
class TaxPeriodCard extends StatelessWidget {
  const TaxPeriodCard({super.key, this.data, this.onChanged});
  final TaxData? data;
  final ValueChanged<int>? onChanged;

  /// Os demais anos ficam num menu.
  static const _shownYears = 5;

  @override
  Widget build(BuildContext context) {
    final report = data;
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        Wrap(
          spacing: CntSpace.x4,
          runSpacing: CntSpace.x3,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x1,
              children: [
                if (context.findAncestorWidgetOfExactType<AppShell>() == null)
                  Text('Imposto de Renda', style: t.label),
                Semantics(
                  header: true,
                  child: Text(
                    report == null
                        ? 'Consultando o imposto…'
                        : "Imposto de ${report['year']}",
                    style: t.pageTitle,
                  ),
                ),
                if (report != null)
                  Wrap(
                    spacing: CntSpace.x3,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        "Declaração em ${report['exercise']}",
                        style: t.body,
                      ),
                      if (report['asOf'] case final String day)
                        CntFreshness.delayed('Dados até ${_date(day)}'),
                      if (report['calendar'] == null &&
                          report['version'] != null)
                        Text(report['version'] as String, style: t.caption),
                    ],
                  ),
              ],
            ),
            if (report == null)
              const CntAreaSkeleton.custom(
                label: 'Carregando os anos',
                child: SizedBox(
                  width: CntSize.controlMd * 6,
                  child: CntBone(1, CntSize.controlMd),
                ),
              )
            else
              _years(context, report),
          ],
        ),
        if (report != null &&
            report['calendar'] == null &&
            report['notice'] != null)
          CntNotice(
            type: CntNoticeType.info,
            message: report['notice'] as String,
          ),
      ],
    );
  }

  Widget _years(BuildContext context, TaxData report) {
    final years = (report['years'] as List<Object?>).cast<int>().toList()
      ..sort((a, b) => b.compareTo(a));
    final year = report['year'] as int;
    // Com o texto ampliado, o segmentado não cabe no celular.
    final roomy =
        MediaQuery.sizeOf(context).width >=
        MediaQuery.textScalerOf(context).scale(320);
    final recent = roomy ? years.take(_shownYears).toList() : const <int>[];
    final older = years.skip(recent.length).toList();
    void choose(int value) {
      if (value != year) onChanged?.call(value);
    }

    return Wrap(
      spacing: CntSpace.x2,
      runSpacing: CntSpace.x2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (recent.isNotEmpty)
          Semantics(
            container: true,
            label: 'Ano',
            child: CntSegmentedTabs<int>(
              items: [for (final y in recent) (id: y, label: '$y')],
              selected: recent.contains(year) ? year : null,
              onChanged: choose,
            ),
          ),
        if (older.isNotEmpty)
          CntFilterMenu<int>(
            tooltip: recent.isEmpty ? 'Ano' : 'Anos anteriores',
            options: {for (final y in older) y: '$y'},
            selected: year,
            active: recent.isNotEmpty && older.contains(year),
            onSelected: choose,
          ),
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
Widget _amount(Object? value) =>
    value is num ? CntAmount(value.toDouble()) : const Text('A conferir');
const _stepTitles = [
  'Confira os meses',
  'Confira bens e rendimentos',
  'Gere o resumo',
];
const _monthNames = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];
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

  /// Relatório que já virou PDF nesta sessão.
  TaxData? exported;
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

  /// Verdadeiro quando o arquivo foi gravado.
  Future<bool> save(
    TaxData report,
    String file,
    Uint8List bytes,
    String mime,
  ) async {
    if (!current(report)) return false;
    try {
      final path = await FilePicker.saveFile(
        fileName: file,
        bytes: bytes,
        mimeType: mime,
      );
      // Na Web o navegador baixa e não devolve o caminho.
      return kIsWeb || path != null;
    } catch (_) {
      notify('Não foi possível salvar o arquivo.');
      return false;
    }
  }

  Future<void> pdf(TaxData report) async {
    if (!current(report)) return;
    setState(() => generating = true);
    try {
      final bytes = await taxPdf(report);
      final saved = await save(
        report,
        'Conferencia-IR-${report["year"]}.pdf',
        bytes,
        'application/pdf',
      );
      if (saved && mounted) setState(() => exported = report);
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
      size: CntPanelSize.lg,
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
    return CntPageScaffold(
      status: current.failed ? CntPageStatus.error : CntPageStatus.ready,
      error: CntLoadFailure(
        subject: 'o imposto',
        cause: current.failure?.message,
        size: CntStateSize.page,
        onRetry: refresh,
      ),
      lead: [
        if (context.findAncestorWidgetOfExactType<AppShell>() == null)
          const CntPortfolioBackLinks(),
        TaxPeriodCard(
          data: data,
          onChanged: (year) {
            draft = null;
            refresh(year);
          },
        ),
      ],
      // Um só item: a lista descarta o que sai da tela, e a conferência em
      // andamento não pode sair.
      body: [
        CntPending(
          loading: data == null,
          label: 'Carregando o imposto',
          placeholder: const _TaxLoading(),
          child: data == null
              ? const SizedBox.shrink()
              : _Workspace(
                  key: ObjectKey(data),
                  basis: current.report!,
                  masked: masked,
                  onDocuments: data['reconciliationTemplate'] is String
                      ? () => documents(data)
                      : null,
                  onReset: refresh,
                  generating: generating,
                  exported: identical(exported, data),
                  onPdf: () => pdf(data),
                  onCsv: (index, csv) => save(
                    data,
                    'IRPF-${data["year"]}-$index.csv',
                    utf8.encode(csv),
                    'text/csv',
                  ),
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
    required this.generating,
    required this.exported,
    required this.onPdf,
    required this.onCsv,
    required this.onReset,
  });
  final TaxReport basis;
  TaxData get report => basis.fields;
  final bool masked, generating, exported;
  final VoidCallback? onDocuments;
  final VoidCallback onReset, onPdf;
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
    final unsaved = ValueNotifier(false);
    showCntRightDrawer<void>(
      context: context,
      size: CntPanelSize.lg,
      unsaved: unsaved,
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
                  unsaved: unsaved,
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

  /// Painel de apoio, que some se o relatório mudar ou os valores forem ocultos.
  void openPanel(
    String title,
    String subtitle,
    Widget Function() body, {
    CntPanelSize size = CntPanelSize.sm,
  }) {
    final bloc = context.read<TaxReportBloc>();
    final privacy = context.read<PrivacyCubit>();
    final report = widget.report;
    showCntRightDrawer<void>(
      context: context,
      title: title,
      subtitle: subtitle,
      size: size,
      body: BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: BlocBuilder<PrivacyCubit, bool>(
          builder: (_, hidden) => BlocBuilder<TaxReportBloc, TaxReportState>(
            bloc: bloc,
            builder: (_, state) =>
                hidden || !mounted || !identical(state.report?.fields, report)
                ? const Text('Consulta indisponível.')
                : body(),
          ),
        ),
      ),
    );
  }

  void copyTexts() => openPanel(
    'Textos para a declaração',
    _yearLabel(widget.report),
    () => _TaxCopyDrawer(widget.report),
  );

  void simulate() {
    final bloc = context.read<TaxReportBloc>();
    openPanel(
      'Simulação mensal',
      'Não altera a carteira · ${widget.report["year"]}',
      () => _Scenario(
        year: widget.report['year'] as int,
        last: periods.length,
        initial: month == 0 ? periods.length : month,
        simulate: (scenario) async {
          final result = await bloc.simulate(widget.basis, scenario);
          if (result.failureOrNull case final error?) {
            throw FormatException(error.message);
          }
          return result.dataOrNull!;
        },
      ),
    );
  }

  Widget months(BuildContext context) {
    final report = widget.report;
    final assessment = reconciled ? null : report['assessment'];
    final year = report['year'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        _Dashboard(
          periods: periods,
          assessments: _list(assessment?['periods']),
          annualSales: report['annualSalesBrl'] as num?,
          month: month,
          choose: chooseMonth,
        ),
        if (assessment is TaxData)
          _TaxBalancePanel(
            report: report,
            month: month,
            edit: adjust,
            selectMonth: chooseMonth,
          ),
        if (year == 2025 || year == 2026)
          Align(
            alignment: Alignment.centerLeft,
            child: CntButton.secondary(
              label: 'Simular um mês',
              icon: LucideIcons.calculator,
              onPressed: simulate,
            ),
          ),
      ],
    );
  }

  Widget review(BuildContext context, {required bool current}) {
    final section = sections[tab];
    void export() => widget.onCsv(tab, section['csv'] as String);
    final actions = [
      if (widget.onDocuments != null)
        CntButton(
          label: 'Conferir informes',
          icon: LucideIcons.files,
          kind: current ? CntButtonKind.primary : CntButtonKind.secondary,
          onPressed: widget.onDocuments,
        ),
      if (reconciled)
        CntButton.ghost(
          label: 'Voltar à carteira',
          icon: LucideIcons.undo2,
          onPressed: widget.onReset,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        if (actions.isNotEmpty)
          Wrap(
            spacing: CntSpace.x2,
            runSpacing: CntSpace.x2,
            children: actions,
          ),
        _ReviewProgress(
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
        CntUnderlineTabs<int>(
          expand: false,
          selected: tab,
          onChanged: switchTab,
          items: [
            for (final (i, section) in sections.indexed)
              (
                id: i,
                label: _sectionLabel(section['title'] as String),
                count: _list(section['rows']).length,
              ),
          ],
        ),
        _Ledger(
          key: ValueKey((tab, month)),
          rows: _list(section['rows']),
          section: section,
          month: month,
          reviewed: reviewed,
          onReview: (row) => setState(() {
            if (!reviewed.add(row)) reviewed.remove(row);
          }),
          clearMonth: () => chooseMonth(0),
          modern: periods.isNotEmpty,
          export: export,
        ),
      ],
    );
  }

  /// Os meses estão conferidos quando nenhum tem aviso e todos têm fechamento.
  /// Com os informes já conferidos, o cálculo não vem e não há o que revisar.
  bool get monthsDone =>
      reconciled ||
      _list(widget.report['assessment']?['periods']).every(
        (p) =>
            (p['warnings'] as List).isEmpty &&
            p['settlement']?['principal'] != null,
      );

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) {
      return const CntEmptyState(
        kind: CntEmptyKind.unavailable,
        title: 'Sem seções disponíveis para este ano',
      );
    }
    if (widget.masked) {
      return CntEmptyState(
        kind: CntEmptyKind.masked,
        title: 'Dados ocultos',
        message:
            'Mostre os valores para consultar os registros e gerar arquivos.',
        onAction: () => context.read<PrivacyCubit>().setMasked(false),
      );
    }
    final modern = periods.isNotEmpty;
    final issues = reconciled && _list(sections[pending]['rows']).isNotEmpty;
    final done = [
      if (modern) monthsDone,
      total > 0 && reviewed.length == total && !issues,
      widget.exported,
    ];
    final active = done.indexOf(false);
    CntStepState state(int i) => done[i]
        ? CntStepState.done
        : i == active
        ? CntStepState.current
        : CntStepState.pending;
    final at = modern ? 1 : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (modern)
          CntStepHeading(
            number: 1,
            title: _stepTitles[0],
            state: state(0),
            summary: 'Escolha um mês para ver as vendas e o cálculo. Eventos como desdobramentos ficam separados.',
            child: months(context),
          ),
        CntStepHeading(
          number: at + 1,
          title: _stepTitles[1],
          state: state(at),
          summary: widget.onDocuments != null
              ? 'Compare os registros da carteira com os informes das instituições.'
              : 'Neste ano, compare os registros com os documentos das instituições.',
          child: review(context, current: active == at),
        ),
        CntStepHeading(
          number: at + 2,
          title: _stepTitles[2],
          state: state(at + 1),
          last: true,
          summary: 'Leve para a declaração os valores conferidos e os textos de cada bem.',
          child: _ExportGuide(
            report: widget.report,
            current: active == at + 1,
            generating: widget.generating,
            generate: total == 0 ? null : widget.onPdf,
            copyTexts: copyTexts,
          ),
        ),
        SizedBox(height: context.cntDensity.sectionGap),
        _Resources(notice: modern ? widget.report['notice'] as String : null),
      ],
    );
  }
}
