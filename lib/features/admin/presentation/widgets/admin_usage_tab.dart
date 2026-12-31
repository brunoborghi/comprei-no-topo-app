import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/bloc/admin_usage_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/usage_timeline.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/admin_section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

String _count(int? value) => value == null
    ? CntFormat.missing
    : CntFormat.decimal(value.toDouble(), decimals: 0);

/// O período dos dois gráficos, ao lado das abas.
class AdminUsagePeriod extends StatelessWidget {
  const AdminUsagePeriod({super.key});

  @override
  Widget build(BuildContext context) => CntSegmentedTabs<int>(
    items: [
      for (final days in AdminUsageCubit.periods)
        (id: days, label: '$days dias'),
    ],
    selected: context.select((AdminUsageCubit cubit) => cubit.state.days),
    onChanged: context.read<AdminUsageCubit>().select,
  );
}

/// O consumo da BRAPI e da IA. Um dia sem a quebra por classe aparece como
/// "sem detalhe", nunca como zero.
class AdminUsageTab extends StatefulWidget {
  const AdminUsageTab({super.key});

  @override
  State<AdminUsageTab> createState() => _AdminUsageTabState();
}

class _AdminUsageTabState extends State<AdminUsageTab> {
  @override
  void initState() {
    super.initState();
    context.read<AdminUsageCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdminUsageCubit>();
    return AdminSections(
      children: [
        BlocSelector<AdminUsageCubit, AdminUsageState, UsagePart<BrapiUsage>>(
          selector: (state) => state.brapi,
          builder: (context, part) => switch (part) {
            UsageLoading() => const AdminLoading(
              titles: ['BRAPI'],
              label: 'Carregando o consumo da BRAPI',
              chart: true,
            ),
            UsageFailed(:final failure) => CntSectionCard(
              title: 'BRAPI',
              child: CntLoadFailure(
                subject: 'o consumo da BRAPI',
                cause: failure.message,
                onRetry: cubit.loadBrapi,
              ),
            ),
            UsageReady(:final data, :final staleFailure) => _Brapi(
              data,
              stale: staleFailure == null
                  ? null
                  : CntLoadFailure(
                      subject: 'o consumo da BRAPI',
                      cause: staleFailure.message,
                      stale: true,
                      onRetry: cubit.loadBrapi,
                    ),
            ),
          },
        ),
        BlocSelector<AdminUsageCubit, AdminUsageState, UsagePart<AiUsage>>(
          selector: (state) => state.ai,
          builder: (context, part) => switch (part) {
            UsageLoading() => const AdminLoading(
              titles: ['IA'],
              label: 'Carregando o uso da IA',
              chart: true,
            ),
            UsageFailed(:final failure) => CntSectionCard(
              title: 'IA',
              child: CntLoadFailure(
                subject: 'o uso da IA',
                cause: failure.message,
                onRetry: cubit.loadAi,
              ),
            ),
            UsageReady(:final data, :final staleFailure) => _Ai(
              data,
              stale: staleFailure == null
                  ? null
                  : CntLoadFailure(
                      subject: 'o uso da IA',
                      cause: staleFailure.message,
                      stale: true,
                      onRetry: cubit.loadAi,
                    ),
            ),
          },
        ),
      ],
    );
  }
}

String _dates(String timezone) => 'Datas em $timezone.';

class _Brapi extends StatefulWidget {
  const _Brapi(this.usage, {this.stale});
  final BrapiUsage usage;
  final Widget? stale;

  @override
  State<_Brapi> createState() => _BrapiState();
}

class _BrapiState extends State<_Brapi> {
  late UsageTimeline<UsageDay> _timeline = _build();
  UsageTimeline<UsageDay> _build() =>
      UsageTimeline(widget.usage.days, (day) => day.day);

  @override
  void didUpdateWidget(_Brapi old) {
    super.didUpdateWidget(old);
    if (old.usage != widget.usage) _timeline = _build();
  }

  /// As cores são só de identificação: não são ganho nem perda.
  static List<(Color, CntAreaPattern)> _looks(CntColors c) => [
    (c.primary, CntAreaPattern.solid),
    (c.assetClassColor('Stocks EUA'), CntAreaPattern.dots),
    (c.assetClassColor('Cripto'), CntAreaPattern.diagonal),
    (c.assetClassColor('Tesouro'), CntAreaPattern.horizontal),
    (c.assetClassColor('FIIs'), CntAreaPattern.antiDiagonal),
  ];

  static List<String> _row(UsageDay day) {
    final bare = day.sent == null;
    return [
      CntFormat.dateBr(day.day),
      _count(day.total),
      for (final kind in UsageClass.values)
        switch (kind.of(day.sent)) {
          final int count => _count(count),
          _ => 'Sem detalhe',
        },
      _count(refusedTotal(day)),
      if (day.pausedMinutes case final minutes?)
        '$minutes min'
      else
        bare ? 'Sem detalhe' : CntFormat.missing,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final usage = widget.usage, today = usage.today, c = context.cnt;
    final refused = today == null ? null : refusedTotal(today);
    final looks = _looks(c);
    final days = _timeline.days;
    final bare = usage.days.any((day) => undetailed(day) != null);
    return CntSectionCard(
      title: 'BRAPI',
      subtitle: 'Requisições enviadas por dia. ${_dates(usage.timezone)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x5,
        children: [
          ?widget.stale,
          CntStatStrip(
            minItemWidth: 200,
            maxItemWidth: CntStatStrip.itemMax,
            children: [
              CntMetric(
                label: 'Restante no mês',
                value: Text(_count(usage.monthRemaining)),
                caption: usage.monthLimit == null
                    ? null
                    : Text('de ${_count(usage.monthLimit)}'),
              ),
              CntMetric(
                label: 'Enviadas hoje',
                value: Text(_count(today?.total)),
                caption: today?.budget == null
                    ? null
                    : Text('de ${_count(today?.budget)} no dia'),
              ),
              CntMetric(
                label: 'Recusadas hoje',
                value: Text(_count(refused)),
                caption: Text(
                  refused == null ? 'sem registro' : 'não foram enviadas',
                ),
              ),
            ],
          ),
          if (days.isEmpty)
            const CntEmptyState(
              title: 'Nenhuma requisição registrada',
              message: 'O consumo de cada dia aparece aqui depois da primeira requisição à BRAPI.',
            )
          else ...[
            if (usage.days.length == 1) const _Beginning(),
            RepaintBoundary(
              child: CntChartFrame(
                title: 'Requisições à BRAPI por dia e classe',
                kind: CntPlotKind.stacked,
                labels: [for (final day in days) CntFormat.dateShort(day)],
                series: [
                  // Classe que nenhum dia informa sairia na legenda como zero.
                  for (final (i, kind) in UsageClass.values.indexed)
                    if (usage.days.any((day) => kind.of(day.sent) != null))
                      CntSeries(
                        kind.label,
                        looks[i].$1,
                        (at) => kind.of(_timeline.at(at)?.sent)?.toDouble(),
                        pattern: looks[i].$2,
                      ),
                  if (bare)
                    CntSeries('Sem detalhe', c.textTertiary, (at) {
                      final day = _timeline.at(at);
                      return day == null ? null : undetailed(day)?.toDouble();
                    }, hatched: true),
                ],
                totalLabel: 'Enviadas no período',
                note: (at) => at == null
                    ? null
                    : switch (_timeline.at(at)) {
                        null => 'Sem registro neste dia',
                        final day when undetailed(day) != null =>
                          'Sem detalhe por classe',
                        _ => null,
                      },
                readout: _readout(),
                format: (value) => _count(value.round()),
              ),
            ),
            _DailyTable(
              label: 'Requisições à BRAPI por dia',
              columns: [
                'Dia',
                'Enviadas',
                for (final kind in UsageClass.values) kind.label,
                'Recusadas',
                'Em pausa',
              ],
              rows: [for (final day in _timeline.newestFirst) _row(day)],
            ),
          ],
        ],
      ),
    );
  }

  CntReadout _readout() {
    final sum = sumKnown(widget.usage.days.map((day) => day.total));
    final days = CntFormat.plural(
      widget.usage.days.length,
      'dia com registro',
      'dias com registro',
    );
    return sum == null
        ? CntReadout('$days, sem o total de requisições.')
        : CntReadout('${_count(sum)} requisições em $days.');
  }
}

/// Um dia só ainda não faz história.
class _Beginning extends StatelessWidget {
  const _Beginning();

  @override
  Widget build(BuildContext context) => const CntReadingWidth(
    child: CntNotice(
      type: CntNoticeType.info,
      size: CntNoticeSize.sm,
      message: 'O registro por dia começa neste dia. Os próximos entram ao lado dele.',
    ),
  );
}

class _Ai extends StatefulWidget {
  const _Ai(this.usage, {this.stale});
  final AiUsage usage;
  final Widget? stale;

  @override
  State<_Ai> createState() => _AiState();
}

class _AiState extends State<_Ai> {
  late UsageTimeline<AiUsageDay> _timeline;
  late List<AiUsageEntry> _totals;
  late List<String> _routes;

  @override
  void initState() {
    super.initState();
    _build();
  }

  @override
  void didUpdateWidget(_Ai old) {
    super.didUpdateWidget(old);
    if (old.usage != widget.usage) _build();
  }

  void _build() {
    _timeline = UsageTimeline(widget.usage.days, (day) => day.day);
    _totals = aiByRoute(widget.usage);
    _routes = {for (final entry in _totals) entry.route}.toList();
  }

  static List<(Color, CntAreaPattern)> _looks(CntColors c) => [
    (c.primary, CntAreaPattern.solid),
    (c.assetClassColor('Stocks EUA'), CntAreaPattern.dots),
    (c.assetClassColor('Cripto'), CntAreaPattern.diagonal),
    (c.textTertiary, CntAreaPattern.vertical),
  ];

  @override
  Widget build(BuildContext context) {
    final days = _timeline.days, looks = _looks(context.cnt);
    int sum(int Function(AiUsageEntry) of) =>
        _totals.fold(0, (sum, entry) => sum + of(entry));
    return CntSectionCard(
      title: 'IA',
      subtitle:
          'Chamadas ao modelo, com as repetidas. ${_dates(widget.usage.timezone)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x5,
        children: [
          ?widget.stale,
          if (_totals.isEmpty)
            const CntEmptyState(
              title: 'Nenhuma chamada no período',
              message: 'As análises e os resumos por IA aparecem aqui depois do primeiro uso.',
            )
          else ...[
            CntStatStrip(
              minItemWidth: 200,
              maxItemWidth: CntStatStrip.itemMax,
              children: [
                CntMetric(
                  label: 'Chamadas',
                  value: Text(_count(sum((e) => e.calls))),
                  caption: const Text('no período'),
                ),
                CntMetric(
                  label: 'Foram ao modelo reserva',
                  value: Text(_count(sum((e) => e.fallbacks))),
                  caption: const Text('análises'),
                ),
                CntMetric(
                  label: 'Falhas',
                  value: Text(_count(sum((e) => e.failures))),
                  caption: const Text('análises sem resposta útil'),
                ),
              ],
            ),
            if (days.length == 1) const _Beginning(),
            RepaintBoundary(
              child: CntChartFrame(
                title: 'Chamadas à IA por dia e rota',
                kind: CntPlotKind.stacked,
                labels: [for (final day in days) CntFormat.dateShort(day)],
                series: [
                  for (final (i, route) in _routes.indexed)
                    CntSeries(
                      routeName(route),
                      looks[i % looks.length].$1,
                      (at) => switch (_timeline.at(at)) {
                        null => null,
                        final day => routeCalls(day, route).toDouble(),
                      },
                      pattern: looks[i % looks.length].$2,
                    ),
                ],
                totalLabel: 'Chamadas no período',
                note: (at) => at != null && _timeline.at(at) == null
                    ? 'Sem registro neste dia'
                    : null,
                readout: CntReadout(
                  '${_count(sum((e) => e.calls))} chamadas à IA em '
                  '${CntFormat.plural(widget.usage.days.length, 'dia com registro', 'dias com registro')}.',
                ),
                format: (value) => _count(value.round()),
              ),
            ),
            AdminNumbersTable(
              label: 'Uso da IA por rota e modelo no período',
              nameWidth: 260,
              columns: const [
                'Rota e modelo',
                'Chamadas',
                'Reserva',
                'Falhas',
                'Tokens lidos',
                'Escritos',
              ],
              rows: [
                for (final entry in _totals)
                  [
                    '${routeName(entry.route)}, ${entry.model}',
                    _count(entry.calls),
                    _count(entry.fallbacks),
                    _count(entry.failures),
                    _count(entry.promptTokens),
                    _count(entry.outputTokens),
                  ],
              ],
            ),
            _DailyTable(
              label: 'Chamadas à IA por dia',
              columns: [
                'Dia',
                for (final route in _routes) routeName(route),
                'Reserva',
                'Falhas',
              ],
              rows: [
                for (final day in _timeline.newestFirst)
                  [
                    CntFormat.dateBr(day.day),
                    for (final route in _routes) _count(routeCalls(day, route)),
                    _count(day.entries.fold(0, (s, e) => s! + e.fallbacks)),
                    _count(day.entries.fold(0, (s, e) => s! + e.failures)),
                  ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Os números do gráfico, do dia mais recente ao mais antigo.
class _DailyTable extends StatefulWidget {
  const _DailyTable({
    required this.label,
    required this.columns,
    required this.rows,
  });
  final String label;
  final List<String> columns;
  final List<List<String>> rows;

  @override
  State<_DailyTable> createState() => _DailyTableState();
}

class _DailyTableState extends State<_DailyTable> {
  static const _few = 7;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        AdminNumbersTable(
          label: widget.label,
          columns: widget.columns,
          rows: _all ? rows : rows.take(_few).toList(),
        ),
        if (rows.length > _few)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CntButton.ghost(
              size: CntControlSize.sm,
              label: _all ? 'Mostrar menos' : 'Mostrar os ${rows.length} dias',
              onPressed: () => setState(() => _all = !_all),
            ),
          ),
      ],
    );
  }
}
