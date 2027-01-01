import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/portfolio_snapshot.dart';
import '../../domain/entities/wealth_daily.dart';
import '../bloc/wealth_daily_bloc.dart';
import 'overview_history.dart';
import 'overview_lens_blocks.dart';
import 'overview_lens_cards.dart';

/// "Maior patrimônio" e "Do pico", quando o servidor os publica. Sem o campo, o
/// indicador não existe: nem traço, nem zero.
/// Por id de `visao-geral.kpis`.
Map<String, Widget> wealthPeakMetrics(PortfolioSnapshot snapshot) {
  final peak = snapshot.wealthPeak, distance = snapshot.fromPeakPct;
  return {
    if (peak != null)
      'peak': CntMetric(
        loadingArea: SkeletonArea.overview,
        term: CntTerm.maiorPatrimonio,
        value: CntAmount(peak.balanceBrl),
        caption: EstimateCaption(
          'Em ${CntFormat.dateBr(peak.date)}',
          estimated: peak.estimated,
        ),
      ),
    if (distance != null)
      'from-peak': CntMetric(
        loadingArea: SkeletonArea.overview,
        term: CntTerm.distanciaDoPico,
        value: Text(CntFormat.percent(distance, decimals: 1)),
        caption: const Text('Pelo saldo, com aportes e retiradas'),
      ),
  };
}

/// Apoio de um indicador, com o selo de estimativa quando ele vale.
class EstimateCaption extends StatelessWidget {
  const EstimateCaption(this.text, {super.key, required this.estimated});
  final String text;
  final bool estimated;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: CntSpace.x2,
    runSpacing: CntSpace.x1,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [Text(text), if (estimated) CntBadge.status(CntStatus.estimated)],
  );
}

/// "Evolução do patrimônio": por dia até 1 ano e por mês nos demais períodos. O
/// mensal fica à vista até a série diária chegar, e sempre que ela faltar.
class OverviewWealthCard extends StatefulWidget {
  const OverviewWealthCard({
    super.key,
    required this.bloc,
    required this.snapshot,
    required this.ownerId,
    required this.horizon,
    required this.onHorizon,
    required this.history,
    required this.summit,
    required this.isMasked,
    this.celebrate = false,
    this.loading = false,
    this.estimated = false,
    this.unpriced = false,
    this.gapTold = false,
  });

  /// Nulo quando não há de onde ler a série: a tela fica só com o mensal.
  final WealthDailyBloc? bloc;
  final PortfolioSnapshot snapshot;
  final String ownerId;
  final OverviewHorizon horizon;
  final ValueChanged<OverviewHorizon> onHorizon;

  /// Todos os meses, com o topo de toda a história.
  final List<WealthPoint> history;
  final CntHighWater? summit;
  final bool isMasked, celebrate, loading, estimated, unpriced;

  /// A frase que abre a tela já diz a distância do topo.
  final bool gapTold;

  @override
  State<OverviewWealthCard> createState() => _OverviewWealthCardState();
}

class _OverviewWealthCardState extends VisibleScreenState<OverviewWealthCard> {
  WealthDailySeries? _series;
  bool? _masked;
  OverviewDaily? _daily;

  /// Os pontos, refeitos só quando a série ou a máscara muda.
  OverviewDaily _points(WealthDailySeries series) {
    if (!identical(series, _series) || _masked != widget.isMasked) {
      _series = series;
      _masked = widget.isMasked;
      _daily = OverviewDaily.of(series, masked: widget.isMasked);
    }
    return _daily!;
  }

  /// Só há período curto onde a série pode existir.
  bool get _offered =>
      widget.bloc != null &&
      widget.snapshot.wealthRevision != null &&
      !widget.snapshot.wealthDailyUnavailable;

  /// Um período curto guardado não vale onde não há série.
  OverviewHorizon get _horizon => !_offered && widget.horizon.dailyOnly
      ? OverviewHorizon.all
      : widget.horizon;

  WealthDailyQuery? get _query => !_offered || widget.loading || !_horizon.daily
      ? null
      : WealthDailyQuery(
          ownerId: widget.ownerId,
          revision: widget.snapshot.wealthRevision!,
          months: _horizon.points!,
        );

  void _sync() {
    final query = screenVisible ? _query : null;
    widget.bloc?.add(
      query == null ? const WealthDailyReleased() : WealthDailyRequested(query),
    );
  }

  @override
  void visibilityChanged() => _sync();

  @override
  void didUpdateWidget(OverviewWealthCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ownerId != widget.ownerId) {
      _series = _daily = null;
      widget.bloc?.add(const WealthDailyReleased(forget: true));
    }
    _sync();
  }

  @override
  void dispose() {
    final bloc = widget.bloc;
    if (bloc != null && !bloc.isClosed) bloc.add(const WealthDailyReleased());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = wealthPeakMetrics(widget.snapshot);
    final bloc = widget.bloc;
    return CntSectionCard(
      title: 'Evolução do patrimônio',
      minInlineWidth: CntChartTheme.wideWidth,
      action: OverviewHorizonTabs(
        selected: _horizon,
        items: _offered ? OverviewHorizon.values : OverviewHorizon.monthly,
        onChanged: widget.onHorizon,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A visão Técnica já os traz na faixa do topo.
          if (metrics.isNotEmpty && !widget.loading)
            OverviewLensOnly(
              lens: CntLens.business,
              child: CntStatStrip(
                maxItemWidth: CntStatStrip.itemMax,
                children: metrics.values.toList(),
              ),
            ),
          if (bloc == null)
            _chart(context, const WealthDailyState())
          else
            BlocBuilder<WealthDailyBloc, WealthDailyState>(
              bloc: bloc,
              builder: _chart,
            ),
        ],
      ),
    );
  }

  Widget _chart(BuildContext context, WealthDailyState state) {
    final query = _query;
    // A resposta de outro período, conta ou revisão não vale aqui.
    final current = query != null && state.query == query;
    final series = current ? state.series : null;
    if (series != null && series.days.length > 1) {
      return _drawing(context, daily: _points(series));
    }
    final months = _horizon.closings;
    final history = widget.history;
    final monthly = _drawing(
      context,
      months: months == null || history.length <= months
          ? history
          : history.sublist(history.length - months),
    );
    if (!current || state.status != WealthDailyStatus.failure) return monthly;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        CntLoadFailure(
          subject: 'o patrimônio por dia',
          stale: true,
          onRetry: () =>
              widget.bloc?.add(WealthDailyRequested(query, retry: true)),
        ),
        monthly,
      ],
    );
  }

  /// Muda o dado, e nunca o gráfico.
  Widget _drawing(
    BuildContext context, {
    List<WealthPoint> months = const [],
    OverviewDaily? daily,
  }) {
    if (!widget.loading && daily == null && months.isEmpty) {
      return const CntEmptyState(
        kind: CntEmptyKind.unavailable,
        title: 'Ainda não há saldos mensais disponíveis.',
      );
    }
    final note = CntMetric.captionStyle(context);
    final gap = widget.gapTold ? CntSummitGap.exceptLast : CntSummitGap.always;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (daily == null)
          CntSummitChart(
            key: ValueKey(widget.ownerId),
            data: months,
            isMasked: widget.isMasked,
            showContributions: true,
            loading: widget.loading,
            celebrate: widget.celebrate,
            summit: widget.summit,
            gap: gap,
          )
        else
          CntSummitChart(
            key: ValueKey(widget.ownerId),
            data: daily.points,
            isMasked: widget.isMasked,
            showContributions: true,
            pins: daily.pins,
            readout: daily.readout,
            investedLabel: OverviewDaily.investedLabel,
            gainOver: OverviewDaily.gainOver,
            gap: gap,
          ),
        if (!widget.loading) ...[
          const SizedBox(height: CntSpace.x2),
          Text(
            daily?.note ??
                [
                  if (months.any((p) => p.wealth == null))
                    'Patrimônio apenas onde há saldo disponível'
                  else
                    CntFormat.plural(months.length, 'mês', 'meses'),
                  if (widget.estimated) 'Estimado',
                  if (months.any((p) => p.contribution != null))
                    'Marcas na base: aportes',
                ].join(' · '),
            style: note,
          ),
          if (widget.unpriced && daily == null)
            Text(
              'O mês atual entra no gráfico quando todos os ativos tiverem preço.',
              style: note,
            ),
        ],
      ],
    );
  }
}
