import 'dart:convert';

import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';

import 'package:file_picker/file_picker.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/pagination/cnt_paged_collection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_portfolio_back_links.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_listed_funds.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/explore_fire_tax_surfaces.dart';

import 'tax_data.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';

import 'tax_assessment.dart';
import 'tax_copy.dart';
import 'tax_document.dart';
import 'tax_draft.dart';

import '../widgets/opening_line.dart';
import 'tax_inputs.dart';

part 'tax_export.dart';
part 'tax_copy_drawer.dart';

part 'tax_dashboard.dart';
part 'tax_balance.dart';
part 'tax_settings.dart';
part 'tax_ledger.dart';
part 'tax_forms.dart';
part 'tax_scenario.dart';
part 'tax_panels.dart';

/// Ano do relatório, a data dos dados e a troca de ano. Sem [data], a consulta
/// de [year] está em andamento ou falhou, e [years] mantém a escolha à vista.
class TaxPeriodCard extends StatelessWidget {
  const TaxPeriodCard({
    super.key,
    this.data,
    this.year,
    this.years = const [],
    this.failed = false,
    this.refreshing = false,
    this.onChanged,
  });
  final TaxData? data;
  final int? year;
  final List<int> years;
  final bool failed, refreshing;
  final ValueChanged<int>? onChanged;

  /// Os demais anos ficam num menu.
  static const _shownYears = 5;

  @override
  Widget build(BuildContext context) {
    final report = data;
    final t = context.cntText;
    final chosen = report?['year'] as int? ?? year;
    final options = report == null
        ? years
        : (report['years'] as List<Object?>).cast<int>();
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
                    report == null && !failed || chosen == null
                        ? 'Consultando o imposto…'
                        : 'Imposto de $chosen',
                    // O título da página é o da moldura.
                    style: t.sectionTitle,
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
            if (options.isEmpty)
              const CntAreaSkeleton.custom(
                label: 'Carregando os anos',
                child: SizedBox(
                  width: CntSize.controlMd * 6,
                  child: CntBone(1, CntSize.controlMd),
                ),
              )
            else
              _years(context, options, chosen ?? options.first),
          ],
        ),
        if (refreshing) const CntRefreshMark(label: 'Atualizando o imposto'),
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

  Widget _years(BuildContext context, List<int> options, int year) {
    final years = [...options]..sort((a, b) => b.compareTo(a));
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
  const TaxReportPage({super.key, this.create});

  /// De onde vem a consulta. O catálogo passa a sua; o app usa a injeção.
  final TaxReportBloc Function()? create;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<PortfolioFeed, PortfolioView, String>(
        selector: (state) => state.ownerId,
        builder: (context, owner) => BlocProvider<TaxReportBloc>(
          key: ValueKey(owner),
          create: (_) => (create ?? ScreenFactory.taxReportBloc)()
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
const _hiddenMoney = 'R\$ •••••';
String _money(Object? value, {bool masked = false}) => value is! num
    ? 'A conferir'
    : masked
    ? _hiddenMoney
    : AppFormatters.brl(value.toDouble());

/// Frase com dinheiro no meio. Com valores ocultos, só o dinheiro some.
class _MoneyText extends StatelessWidget {
  const _MoneyText(this.write, {this.style});
  final String Function(String Function(Object? value) money) write;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) {
    final masked = context.select((PrivacyCubit c) => c.state);
    final text = write((value) => _money(value, masked: masked));
    return Text(
      text,
      style: style,
      semanticsLabel: masked
          ? text.replaceAll(_hiddenMoney, maskedValueLabel)
          : null,
    );
  }
}

List<TaxData> _list(Object? data) =>
    (data as List? ?? const []).cast<TaxData>();
TaxData _origin(TaxData row) => row['origin'] as TaxData? ?? const {};
Widget _amount(Object? value) =>
    value is num ? CntAmount(value.toDouble()) : const Text('A conferir');
const _stepTitles = [
  'Apuração mensal',
  'Bens e rendimentos',
  'Resumo para a declaração',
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

/// O mês no meio de uma frase.
String _shortMonth(int month) => _months[month - 1].toLowerCase();

/// Onde a pessoa está na conferência de uma consulta: a seção, o mês e os itens
/// já conferidos. Fica fora dos passos porque os caminhos também leem daqui.
class _TaxReview {
  _TaxReview(this.report);

  final TaxData report;
  late final sections = _list(report['sections']);
  late final periods = _list(report['calendar']);
  late final pending = sections.indexWhere((s) => s['title'] == 'Pendências');
  late final reconciled = pending >= 0;
  late final dueMonths = taxOpening(report).dueMonths;
  late int tab = reconciled && _list(sections[pending]['rows']).isNotEmpty
      ? pending
      : 0;
  int month = 0;
  final reviewed = <TaxData>{};

  /// O cálculo do mês escolhido.
  final balance = GlobalKey();

  /// O mês do cálculo à vista. Sem escolha, é o último do ano. Nulo quando não há
  /// cálculo.
  int? get shownMonth {
    final assessed = reconciled
        ? const <TaxData>[]
        : _list(report['assessment']?['periods']);
    return assessed.isEmpty
        ? null
        : month == 0
        ? assessed.last['month'] as int
        : month;
  }

  bool monthly(int index) =>
      _list(sections[index]['rows']).any((e) => _origin(e)['month'] != null);

  void switchTab(int index) {
    tab = index;
    if (!monthly(index) || index == pending) month = 0;
  }

  void chooseMonth(int value) {
    month = month == value ? 0 : value;
    if (month != 0 && !monthly(tab)) {
      final index = sections.indexWhere(
        (e) => e['title'] == (reconciled ? 'Operações' : 'Renda variável'),
      );
      tab = index < 0 ? 0 : index;
    }
  }
}

class _ReportState extends State<_Report> {
  _TaxReview? _review;

  /// Recomeça a cada consulta.
  _TaxReview _reviewOf(TaxData report) => identical(_review?.report, report)
      ? _review!
      : _review = _TaxReview(report);

  /// Escolhe o mês, se ainda não estiver, e leva o cálculo dele à vista.
  void _openMonth(_TaxReview review, int value) {
    if (review.month != value) setState(() => review.chooseMonth(value));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = review.balance.currentContext;
      if (!mounted || target == null) return;
      Scrollable.ensureVisible(
        target,
        duration: CntMotion.of(context).base,
        curve: CntMotion.standard,
      );
    });
  }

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
    final working = draft ?? TaxDraft(report);
    final form = _PanelForm();
    Widget gate(
      Widget Function(BuildContext, bool) builder, {
      Widget? closed,
    }) => _PanelGate(
      bloc: bloc,
      privacy: privacy,
      isValid: () => mounted,
      report: report,
      builder: builder,
      closed: closed,
    );
    showCntRightDrawer<void>(
      context: context,
      title: 'Conferir informes',
      size: CntPanelSize.lg,
      subtitle: _yearLabel(report),
      body: gate(
        (ctx, _) => _Documents(
          draft: working,
          report: report,
          form: form,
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
        ),
      ),
      footer: gate(
        (_, waiting) => _DocumentsActions(
          form: form,
          waiting: waiting,
          fillable: working.folders.isNotEmpty,
          started: () => working.included > 0,
        ),
        closed: const _PanelClose(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TaxReportBloc>();
    final current = context.select((TaxReportBloc b) => b.state);
    final masked = context.select((PrivacyCubit c) => c.state);
    final data = current.report?.fields;
    final lead = context.select(
      (TaxReportBloc b) => taxOpening(b.state.report?.fields).lead,
    );
    final revision = context.read<PortfolioFeed>().state.snapshot.revision;
    void refresh([int? year]) =>
        bloc.add(TaxReportRequested(year: year, revision: revision));
    final readout = current.failed ? CntReadout.none : lead;
    final waiting = data == null && !current.failed;
    final review = data == null || current.failed ? null : _reviewOf(data);
    // Sem seções, só há o aviso de que o ano não tem nada.
    final ready = review != null && review.sections.isNotEmpty;
    final paths = ready
        ? CntPathList.optional(context, [
            ?taxDuePath(
              review.dueMonths,
              shown: review.shownMonth,
              onOpen: (month) => _openMonth(review, month),
            ),
          ])
        : null;
    final form = context.arrangeForm, lens = context.arrangeLens;
    // Num arranjo próprio, o aviso vai para o topo, antes de qualquer bloco. No
    // padrão, ele fica entre o período e o que vem depois.
    final layout = context.arranged(taxSurface);
    final own = layout != taxSurface.resolve(lens, form, null);
    final order = layout.visible({
      TaxBlock.period,
      if (paths != null) TaxBlock.paths,
      TaxBlock.steps,
      TaxBlock.resources,
    });
    final hidden = masked && ready;

    return CntPageScaffold(
      arrange: taxSurface,
      notice: CntOfflineNotice(onRetry: refresh),
      lead: [
        if (context.findAncestorWidgetOfExactType<AppShell>() == null)
          const CntPortfolioBackLinks(),
        if (!readout.isEmpty || waiting)
          OpeningLine(readout, loading: waiting, spaced: false),
        if (hidden && own) const _HiddenValuesNotice(),
      ],
      blocks: {
        // Na falha da primeira consulta ainda não há ano para escolher.
        if (!current.failed || current.years.isNotEmpty)
          TaxBlock.period: TaxPeriodCard(
            data: data,
            year: current.selectedYear,
            years: current.years,
            failed: current.failed,
            refreshing: current.refreshing,
            onChanged: (year) {
              draft = null;
              refresh(year);
            },
          ),
        if (paths != null)
          TaxBlock.paths: _UnderNotice(
            shown: hidden && !own,
            child: CntReadingWidth(child: paths),
          ),
        TaxBlock.steps: _UnderNotice(
          shown: hidden && !own && paths == null,
          // A falha fica aqui para não levar junto a escolha do ano.
          child: current.failed
              ? CntLoadFailure(
                  subject: 'o imposto',
                  cause: current.failure?.message,
                  size: CntStateSize.page,
                  onRetry: refresh,
                )
              : CntPending(
                  loading: data == null,
                  label: 'Carregando o imposto',
                  placeholder: const _TaxLoading(),
                  child: review == null
                      ? const SizedBox.shrink()
                      : _Workspace(
                          key: ObjectKey(data),
                          basis: current.report!,
                          review: review,
                          onReview: setState,
                          masked: masked,
                          refreshing: current.refreshing,
                          onDocuments: data!['reconciliationTemplate'] is String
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
        ),
        if (ready)
          TaxBlock.resources: _Resources(
            underSteps:
                order.indexOf(TaxBlock.resources) ==
                order.indexOf(TaxBlock.steps) + 1,
            notice: review.periods.isNotEmpty
                ? data!['notice'] as String
                : null,
          ),
      },
    );
  }
}

/// O aviso de valores ocultos.
class _HiddenValuesNotice extends StatelessWidget {
  const _HiddenValuesNotice();

  @override
  Widget build(BuildContext context) => CntNotice(
    type: CntNoticeType.info,
    title: 'Valores ocultos',
    message: 'Mostre os valores para editar, copiar textos e gerar arquivos.',
    action: CntButton.ghost(
      label: 'Mostrar valores',
      size: CntControlSize.sm,
      onPressed: () => context.read<PrivacyCubit>().setMasked(false),
    ),
  );
}

/// Um bloco com o aviso acima dele. No modo Organizar o aviso sai, para o bloco
/// mostrar o próprio começo.
class _UnderNotice extends StatelessWidget {
  const _UnderNotice({required this.shown, required this.child});
  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (shown && !context.arranging)
        const Padding(
          padding: EdgeInsets.only(bottom: CntSpace.x6),
          child: _HiddenValuesNotice(),
        ),
      // Com chave, o bloco continua o mesmo quando o aviso entra ou sai.
      KeyedSubtree(key: const ValueKey('block'), child: child),
    ],
  );
}

class _Workspace extends StatefulWidget {
  const _Workspace({
    super.key,
    required this.basis,
    required this.review,
    required this.onReview,
    required this.masked,
    required this.refreshing,
    required this.onDocuments,
    required this.generating,
    required this.exported,
    required this.onPdf,
    required this.onCsv,
    required this.onReset,
  });
  final TaxReport basis;
  TaxData get report => basis.fields;
  final _TaxReview review;

  /// Muda [review] e refaz a tela.
  final void Function(VoidCallback change) onReview;
  final bool masked, refreshing, generating, exported;

  /// Editar, copiar e gerar arquivo pedem os valores à vista e a consulta em dia.
  bool get locked => masked || refreshing;
  final VoidCallback? onDocuments;
  final VoidCallback onReset, onPdf;
  final void Function(int, String) onCsv;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> {
  _TaxReview get at => widget.review;
  List<TaxData> get sections => at.sections;
  List<TaxData> get periods => at.periods;
  int get pending => at.pending;
  bool get reconciled => at.reconciled;
  int get tab => at.tab;
  int get month => at.month;
  Set<TaxData> get reviewed => at.reviewed;
  late final classNotices = taxClassNoticesOf(widget.report);
  int get total => sections.fold(0, (n, s) => n + _list(s['rows']).length);

  void adjust(int start) {
    final bloc = context.read<TaxReportBloc>();
    final privacy = context.read<PrivacyCubit>();
    final report = widget.report;
    final unsaved = ValueNotifier(false);
    final book = TaxBookDraft(report);
    final form = _PanelForm();
    showCntRightDrawer<void>(
      context: context,
      size: CntPanelSize.lg,
      unsaved: unsaved,
      title: 'Ajustes fiscais',
      subtitle: 'Bolsa brasileira · ${report["year"]}',
      body: gate(
        (_, _) => _TaxSettings(
          unsaved: unsaved,
          report: report,
          book: book,
          form: form,
          start: start,
          month: month == 0 && start == 3
              ? _list(report['assessment']['periods']).last['month'] as int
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
      footer: gate(
        (_, waiting) => _PanelActions(
          form: form,
          waiting: waiting,
          label: 'Salvar e recalcular',
          loadingLabel: 'Salvando…',
          busyMessage: 'Recalculando os meses do ano…',
        ),
        closed: const _PanelClose(),
      ),
    );
  }

  void switchTab(int index) => widget.onReview(() => at.switchTab(index));
  void chooseMonth(int value) => widget.onReview(() => at.chooseMonth(value));

  /// Conteúdo de um painel desta consulta.
  Widget gate(
    Widget Function(BuildContext context, bool waiting) builder, {
    Widget? closed,
  }) => _PanelGate(
    bloc: context.read<TaxReportBloc>(),
    privacy: context.read<PrivacyCubit>(),
    isValid: () => mounted,
    report: widget.report,
    builder: builder,
    closed: closed,
  );

  void copyTexts() {
    final report = widget.report;
    showCntRightDrawer<void>(
      context: context,
      title: 'Textos para a declaração',
      subtitle: _yearLabel(report),
      body: gate((_, _) => _TaxCopyDrawer(report)),
    );
  }

  void simulate() {
    final bloc = context.read<TaxReportBloc>();
    final basis = widget.basis;
    final initial = month == 0 ? periods.length : month;
    final form = _PanelForm();
    showCntRightDrawer<void>(
      context: context,
      title: 'Simulação mensal',
      subtitle: 'Não altera a carteira · ${basis.year}',
      body: gate(
        (_, _) => _Scenario(
          year: basis.year,
          last: periods.length,
          initial: initial,
          form: form,
          simulate: (scenario) async {
            final result = await bloc.simulate(basis, scenario);
            if (result.failureOrNull case final error?) {
              throw FormatException(error.message);
            }
            return result.dataOrNull!;
          },
        ),
      ),
      footer: gate(
        (_, waiting) => _PanelActions(
          form: form,
          waiting: waiting,
          label: 'Calcular cenário',
          loadingLabel: 'Calculando…',
          busyMessage: 'Calculando o cenário…',
          cancelLabel: 'Fechar',
          icon: LucideIcons.calculator,
        ),
        closed: const _PanelClose(),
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
        for (final notice in classNotices) _ClassNotice(notice),
        _Dashboard(
          periods: periods,
          assessments: _list(assessment?['periods']),
          annualSales: report['annualSalesBrl'] as num?,
          month: month,
          choose: chooseMonth,
        ),
        if (assessment is TaxData)
          _TaxBalancePanel(
            key: at.balance,
            report: report,
            month: month,
            edit: widget.locked ? null : adjust,
            selectMonth: chooseMonth,
          ),
        if (year == 2025 || year == 2026)
          Align(
            alignment: Alignment.centerLeft,
            child: CntButton.secondary(
              label: 'Simular um mês',
              icon: LucideIcons.calculator,
              onPressed: widget.locked ? null : simulate,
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
          onPressed: widget.locked ? null : widget.onDocuments,
        ),
      if (reconciled)
        CntButton.ghost(
          label: 'Voltar à carteira',
          icon: LucideIcons.undo2,
          onPressed: widget.refreshing ? null : widget.onReset,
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
          onReview: (row) => widget.onReview(() {
            if (!reviewed.add(row)) reviewed.remove(row);
          }),
          clearMonth: () => chooseMonth(0),
          modern: periods.isNotEmpty,
          masked: widget.masked,
          export: widget.locked ? null : export,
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
    final next = modern ? 1 : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (modern)
          CntStepHeading(
            key: const ValueKey('months'),
            number: 1,
            title: _stepTitles[0],
            state: state(0),
            summary: 'Vendas e cálculo por mês, com desdobramentos e outros eventos à parte',
            child: months(context),
          ),
        CntStepHeading(
          key: const ValueKey('review'),
          number: next + 1,
          title: _stepTitles[1],
          state: state(next),
          summary: widget.onDocuments != null
              ? 'Carteira × informes das instituições'
              : 'Carteira × documentos das instituições',
          child: review(context, current: active == next),
        ),
        CntStepHeading(
          key: const ValueKey('export'),
          number: next + 2,
          title: _stepTitles[2],
          state: state(next + 1),
          last: true,
          summary: 'Valores conferidos e textos de cada bem',
          child: _ExportGuide(
            report: widget.report,
            current: active == next + 1,
            generating: widget.generating,
            generate: total == 0 || widget.locked ? null : widget.onPdf,
            copyTexts: widget.locked ? null : copyTexts,
          ),
        ),
      ],
    );
  }
}
