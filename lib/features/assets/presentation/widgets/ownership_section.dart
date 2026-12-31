import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/reading_reasons.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/ownership_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/insider_trades_chart.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// O encaixe da seção "Controle" na aba Fundamentos do Raio-X, depois dos
/// resultados. O Raio-X só o chama para ação da B3. Nulo, não ocupa espaço.
Widget? ownershipSlot(String ticker) =>
    ScreenFactory.loadOwnership() == null ? null : const OwnershipSection();

/// Envolve as abas do Raio-X, para a leitura viver com a tela, e não com a aba.
/// [ticker] é nulo fora de ação da B3.
Widget ownershipScope({required String? ticker, required Widget child}) {
  final load = ticker == null ? null : ScreenFactory.loadOwnership();
  return load == null
      ? child
      : OwnershipScope(ticker: ticker!, load: load, child: child);
}

/// O dono do bloco. A leitura só começa quando a seção aparece.
class OwnershipScope extends StatelessWidget {
  OwnershipScope({
    required this.ticker,
    required this.load,
    required this.child,
  }) : super(key: ValueKey(ticker));

  final String ticker;
  final LoadOwnership load;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OwnershipBloc(load)..add(OwnershipRequested(ticker)),
    child: child,
  );
}

/// Quem são os donos da empresa e o que os administradores negociaram. Tudo é
/// público: nada some com os valores ocultos, e nada sugere compra nem venda.
class OwnershipSection extends StatelessWidget {
  const OwnershipSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OwnershipBloc, OwnershipState>(
        builder: (context, state) {
          if (state.gap == ReadingGap.notApplicable) {
            return const SizedBox.shrink();
          }
          final data = state.data;
          return CntSectionCard(
            embedded: true,
            title: 'Controle',
            child: state.failure != null
                ? CntLoadFailure(
                    subject: 'os dados de controle',
                    onRetry: () => context.read<OwnershipBloc>().add(
                      OwnershipRequested(state.ticker),
                    ),
                  )
                : state.gap != null
                ? const CntReadingWidth(
                    child: CntEmptyState(
                      kind: CntEmptyKind.unavailable,
                      size: CntStateSize.inline,
                      title: 'Sem dados de controle',
                      message:
                          'A fonte não tem os acionistas nem as negociações '
                          'desta empresa agora.',
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: CntSpace.x6,
                    children: [
                      _Shareholders(data?.shareholders, loading: data == null),
                      _Insiders(data),
                      if (data != null)
                        CntFreshness.delayed(
                          'Coletado em ${CntFormat.dateBr(data.fetchedAt)} · '
                          '${data.source}',
                        ),
                    ],
                  ),
          );
        },
      );
}

/// Uma parte da seção, com o nome e a data de referência dela.
class _Block extends StatelessWidget {
  const _Block({
    required this.title,
    this.reference,
    this.action,
    required this.child,
  });

  final String title;
  final String? reference;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CntSpace.x4,
          runSpacing: CntSpace.x2,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x0_5,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: t.bodyStrong),
                ),
                if (reference case final text?)
                  Text(
                    text,
                    style: t.caption.copyWith(color: context.cnt.textSecondary),
                  ),
              ],
            ),
            ?action,
          ],
        ),
        child,
      ],
    );
  }
}

class _Shareholders extends StatelessWidget {
  const _Shareholders(this.data, {required this.loading});

  final OwnershipStructure? data;
  final bool loading;

  CntMetric _metric(double? value, {CntTerm? term, String? label}) => CntMetric(
    label: label,
    term: term,
    value: loading
        ? null
        : value == null
        ? const Text(CntFormat.missing, semanticsLabel: 'sem dado')
        : Text(
            term == null
                ? CntFormat.decimal(value, decimals: 0)
                : CntFormat.percent(value, decimals: 1),
          ),
    helpDetail: loading || value != null || term == null
        ? null
        : readingReasonLabel('not_available'),
  );

  @override
  Widget build(BuildContext context) {
    final data = this.data, counts = data?.holderCounts;
    final holders = data?.holders ?? const <OwnershipHolder>[];
    final empty =
        !loading &&
        holders.isEmpty &&
        data?.freeFloatPct == null &&
        counts == null;
    return _Block(
      title: 'Acionistas',
      reference: data?.referenceDate == null
          ? null
          : 'Referência: ${CntFormat.dateBr(data!.referenceDate)}',
      child: empty
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem acionistas na fonte',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x4,
              children: [
                CntStatStrip(
                  minItemWidth: 130,
                  maxItemWidth: CntStatStrip.itemMax,
                  children: [
                    _metric(data?.freeFloatPct, term: CntTerm.freeFloat),
                    for (final (label, count) in [
                      ('Pessoas físicas', counts?.individuals),
                      ('Empresas', counts?.companies),
                      ('Institucionais', counts?.institutions),
                    ])
                      if (count != null)
                        _metric(count.toDouble(), label: label),
                  ],
                ),
                if (holders.isNotEmpty) _HolderTable(holders),
              ],
            ),
    );
  }
}

/// Tabela onde as colunas cabem, e lista onde não cabem.
class _HolderTable extends StatelessWidget {
  const _HolderTable(this.rows);

  /// Até 15, na ordem da API.
  final List<OwnershipHolder> rows;

  static const _roomy = 520.0;

  static String _percent(double? value) =>
      value == null ? CntFormat.missing : CntFormat.percent(value);

  static String _spoken(double? value) =>
      value == null ? 'sem dado' : CntFormat.percent(value);

  /// O tipo do acionista. Um código novo da fonte não aparece.
  static String? _kind(OwnershipHolder row) {
    final kind = switch (row.kind) {
      'government' => 'Governo',
      'foreign' => 'Estrangeiro',
      _ => null,
    };
    final parts = [if (row.isController ?? false) 'Controlador', ?kind];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  static Widget _cells(Widget name, List<Widget> numbers) => Row(
    spacing: CntSpace.x3,
    children: [
      Expanded(flex: 5, child: name),
      for (final number in numbers) Expanded(flex: 2, child: number),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    // Sem ação preferencial, a parte nas ordinárias repete o total.
    final classes = rows.any((row) => (row.preferredPct ?? 0) > 0);
    Widget head(String text) => Text(text, textAlign: TextAlign.end);
    Widget row(OwnershipHolder row, {required bool table}) {
      final kind = _kind(row);
      final shares = [
        if (classes) ...[('ON', row.commonPct), ('PN', row.preferredPct)],
      ];
      return Semantics(
        label: [
          row.name,
          ?kind,
          'total: ${_spoken(row.totalPct)}',
          for (final (name, value) in shares) '$name: ${_spoken(value)}',
        ].join(', '),
        excludeSemantics: true,
        child: CntDataRow(
          child: table
              ? _cells(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.name,
                        style: t.bodyStrong,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (kind != null)
                        Text(
                          kind,
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                    ],
                  ),
                  [
                    for (final (_, value) in shares)
                      Text(
                        _percent(value),
                        style: t.body,
                        textAlign: TextAlign.end,
                      ),
                    Text(
                      _percent(row.totalPct),
                      style: t.bodyStrong,
                      textAlign: TextAlign.end,
                    ),
                  ],
                )
              : CntRecord(
                  title: Text(row.name),
                  subtitle: kind == null && shares.isEmpty
                      ? null
                      : Text(
                          [
                            ?kind,
                            for (final (name, value) in shares)
                              '$name\u00a0${_percent(value)}',
                          ].join(' · '),
                        ),
                  trailing: Text(_percent(row.totalPct)),
                  minInlineWidth: 0,
                ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final table =
            box.maxWidth >= MediaQuery.textScalerOf(context).scale(_roomy);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntTableHeader(
              child: table
                  ? _cells(const Text('Acionista'), [
                      if (classes) ...[head('ON'), head('PN')],
                      head('Total'),
                    ])
                  : Row(
                      spacing: CntSpace.x3,
                      children: [
                        const Expanded(child: Text('Acionista')),
                        head('Total'),
                      ],
                    ),
            ),
            for (final holder in rows) row(holder, table: table),
          ],
        );
      },
    );
  }
}

class _Insiders extends StatefulWidget {
  const _Insiders(this.data);

  /// Nulo durante a carga.
  final CompanyOwnership? data;

  @override
  State<_Insiders> createState() => _InsidersState();
}

class _InsidersState extends State<_Insiders> {
  InsiderUnit? _picked;
  late InsiderTimeline? _trades = _timeline();

  static const _partial = 'insiders_partial';

  InsiderTimeline? _timeline() {
    final data = widget.data, activity = data?.insiders;
    return activity == null
        ? null
        : InsiderTimeline(
            activity,
            asOf: data!.fetchedAt,
            partial: data.reasons.contains(_partial),
          );
  }

  @override
  void didUpdateWidget(_Insiders old) {
    super.didUpdateWidget(old);
    if (old.data != widget.data) _trades = _timeline();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data, trades = _trades;
    final report = data?.insiders?.latestReportDate;
    final units = [
      for (final unit in InsiderUnit.values)
        if (trades?.known(unit) ?? false) unit,
    ];
    // Abre no valor, a não ser que só a quantidade esteja completa.
    final unit =
        _picked ??
        units.fold<InsiderUnit>(
          units.firstOrNull ?? InsiderUnit.value,
          (best, unit) =>
              trades!.unread(unit) < trades.unread(best) ? unit : best,
        );
    final unread = trades?.unread(unit) ?? 0;
    final notes = [
      if (data?.reasons.contains(_partial) ?? false)
        '${readingReasonLabel(_partial)}.',
      if (units.isNotEmpty && unread > 0)
        '${CntFormat.plural(unread, 'soma mensal', 'somas mensais')} sem '
            '${unit.label.toLowerCase()} na fonte, fora do gráfico.',
    ];
    return _Block(
      title: 'Negociações de administradores',
      reference: report == null
          ? null
          : 'Formulário mais recente: ${CntFormat.month(report)}',
      action: units.length < 2
          ? null
          : CntChartTabs<InsiderUnit>(
              items: [for (final unit in units) (id: unit, label: unit.label)],
              selected: unit,
              onChanged: (unit) => setState(() => _picked = unit),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          if (data != null && trades == null)
            const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem negociações na fonte',
            )
          else if (trades != null && trades.isEmpty)
            const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Nenhuma negociação em ${InsiderTimeline.span} meses',
            )
          else if (trades != null && units.isEmpty)
            const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Negociações sem valor nem quantidade na fonte',
            )
          else
            InsiderTradesChart(trades: trades, unit: unit),
          if (notes.isNotEmpty)
            CntReadingWidth(
              child: Text(
                notes.join(' '),
                style: context.cntText.caption.copyWith(
                  color: context.cnt.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
