import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/options_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Abre a grade de um vencimento. Só informa: não há ordem nem recomendação.
Future<void> showOptionChain(
  BuildContext context, {
  required String ticker,
  required List<DateTime> expirations,
  required DateTime expiration,
  required LoadOptionChain load,
  bool useRootNavigator = true,
}) => showCntRightDrawer<void>(
  context: context,
  useRootNavigator: useRootNavigator,
  title: 'Opções de $ticker',
  closeLabel: 'Fechar opções',
  size: CntPanelSize.lg,
  scrollBody: false,
  body: OptionChainPanel(
    ticker: ticker,
    expirations: expirations,
    expiration: expiration,
    load: load,
  ),
);

/// O corpo do painel, com rolagem própria. O bloco da grade vive aqui.
class OptionChainPanel extends StatelessWidget {
  const OptionChainPanel({
    super.key,
    required this.ticker,
    required this.expirations,
    required this.expiration,
    required this.load,
  });

  final String ticker;
  final List<DateTime> expirations;
  final DateTime expiration;
  final LoadOptionChain load;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        OptionChainBloc(load, ticker)..add(OptionChainRequested(expiration)),
    child: _Chain(expirations),
  );
}

String _percent(double? value) =>
    value == null ? CntFormat.missing : CntFormat.percent(value, decimals: 1);
String _money(double? value) =>
    value == null ? CntFormat.missing : CntFormat.brl(value);
String _number(double? value, [int decimals = 2]) => value == null
    ? CntFormat.missing
    : CntFormat.decimal(value, decimals: decimals);
String _spoken(String text) => text == CntFormat.missing ? 'sem dado' : text;

class _Chain extends StatefulWidget {
  const _Chain(this.expirations);
  final List<DateTime> expirations;

  @override
  State<_Chain> createState() => _ChainState();
}

class _ChainState extends State<_Chain> {
  final _scroll = ScrollController();
  final _first = GlobalKey(), _marked = GlobalKey();
  final _open = <String>{};
  OptionSide _side = OptionSide.call;

  /// Largura em que as cinco colunas cabem.
  static const _roomy = 520.0;

  /// Altura em que os controles ficam presos sem tomar a lista.
  static const _tall = 440.0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _request(DateTime expiration) =>
      context.read<OptionChainBloc>().add(OptionChainRequested(expiration));

  void _show(OptionSide side) {
    setState(() {
      _side = side;
      _open.clear();
    });
    _seek(context.read<OptionChainBloc>().state);
  }

  /// Leva a lista ao strike marcado. As linhas fechadas têm quase a mesma
  /// altura: a primeira estima o lugar, e a marcada, já montada, o acerta.
  void _seek(OptionChainState state) {
    final strike = state.nearestStrike(_side);
    final at = strike == null
        ? -1
        : state.rows(_side).indexWhere((row) => row.strike == strike);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    if (at < 1) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final height = _first.currentContext?.size?.height;
      if (!mounted || height == null || !_scroll.hasClients) return;
      _scroll.jumpTo(math.min(at * height, _scroll.position.maxScrollExtent));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final row = _marked.currentContext;
        if (mounted && row != null && row.mounted) {
          Scrollable.ensureVisible(row, alignment: .4);
        }
      });
      WidgetsBinding.instance.scheduleFrame();
    });
  }

  void _toggle(String symbol) => setState(
    () => _open.contains(symbol) ? _open.remove(symbol) : _open.add(symbol),
  );

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<OptionChainBloc, OptionChainState>(
        listener: (context, state) {
          _open.clear();
          if (state.data != null) _seek(state);
        },
        builder: (context, state) => LayoutBuilder(
          builder: (context, box) {
            final scaler = MediaQuery.textScalerOf(context);
            final table = box.maxWidth >= scaler.scale(_roomy);
            final rows = state.rows(_side);
            final strike = state.nearestStrike(_side);
            final surface = CntElevation.floating.surface(context.cnt);
            final controls = _controls(state, strike);
            final header = rows.isEmpty ? null : _header(table: table);
            return CustomScrollView(
              controller: _scroll,
              slivers: [
                if (box.maxHeight >= scaler.scale(_tall))
                  PinnedHeaderSliver(
                    child: ColoredBox(
                      color: surface,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [controls, ?header],
                      ),
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(child: controls),
                  if (header != null)
                    PinnedHeaderSliver(
                      child: ColoredBox(color: surface, child: header),
                    ),
                ],
                if (rows.isEmpty)
                  SliverToBoxAdapter(child: _empty(state))
                else
                  SliverList.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, i) {
                      final row = rows[i];
                      final marked = strike != null && row.strike == strike;
                      final line = _SeriesRow(
                        row,
                        table: table,
                        marked: marked,
                        expanded: _open.contains(row.symbol),
                        onTap: () => _toggle(row.symbol),
                      );
                      return KeyedSubtree(
                        key: i == 0
                            ? _first
                            : marked && rows[i - 1].strike != strike
                            ? _marked
                            : ValueKey(row.symbol),
                        child: line,
                      );
                    },
                  ),
              ],
            );
          },
        ),
      );

  Widget _controls(OptionChainState state, double? strike) {
    final data = state.data;
    final caption = context.cntText.caption.copyWith(
      color: context.cnt.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: CntSpace.x3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x3,
        children: [
          Wrap(
            spacing: CntSpace.x4,
            runSpacing: CntSpace.x3,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.textScalerOf(context).scale(200),
                ),
                child: CntSelectField<DateTime>(
                  label: 'Vencimento',
                  options: {
                    for (final date in widget.expirations)
                      date: CntFormat.dateBr(date),
                  },
                  value: state.expiration,
                  onChanged: (date) {
                    if (date != state.expiration) _request(date);
                  },
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: CntSpace.x1,
                children: [
                  Flexible(
                    child: CntSegmentedTabs<OptionSide>(
                      items: const [
                        (id: OptionSide.call, label: 'Calls'),
                        (id: OptionSide.put, label: 'Puts'),
                      ],
                      selected: _side,
                      onChanged: _show,
                    ),
                  ),
                  CntIconButton(
                    tooltip: 'Entenda as colunas',
                    icon: LucideIcons.circleQuestionMark,
                    onPressed: () => showCntTermsHelp(context, 'Opções', const [
                      CntTerm.strike,
                      CntTerm.volatilidadeImplicita,
                      CntTerm.delta,
                      CntTerm.contratosEmAberto,
                    ]),
                  ),
                ],
              ),
            ],
          ),
          if (data != null)
            Text(
              [
                if (data.referenceDate case final day?)
                  'Pregão de ${CntFormat.dateBr(day)}',
                if (data.underlyingPrice case final price?)
                  '${data.ticker} a ${CntFormat.brl(price)}',
                if (strike != null) 'Marcado o strike mais próximo',
              ].join(' · '),
              style: caption,
            ),
          if (data != null && data.series.isNotEmpty && data.reasons.isNotEmpty)
            Text(
              'A fonte não trouxe preço e gregas de todas as séries.',
              style: caption,
            ),
        ],
      ),
    );
  }

  Widget _header({required bool table}) {
    Widget number(String text) => Text(text, textAlign: TextAlign.end);
    return CntTableHeader(
      inset: _inset,
      expandable: true,
      child: table
          ? _cells(Text(CntTerm.strike.label), [
              number('Último'),
              number(CntTerm.volatilidadeImplicita.shortLabel),
              number(CntTerm.delta.shortLabel),
              number(CntTerm.contratosEmAberto.shortLabel),
            ])
          : Row(
              spacing: CntSpace.x3,
              children: [
                Expanded(child: Text(CntTerm.strike.label)),
                number('Último'),
              ],
            ),
    );
  }

  Widget _empty(OptionChainState state) {
    if (state.failure != null) {
      return CntLoadFailure(
        subject: 'as opções deste vencimento',
        onRetry: () {
          if (state.expiration case final date?) _request(date);
        },
      );
    }
    if (state.data == null && state.gap == null) {
      return CntAreaSkeleton.custom(
        label: 'Carregando opções',
        child: Column(
          children: [
            for (var i = 0; i < 8; i++)
              CntDataRow(
                inset: _inset,
                child: _cells(const CntBone(.6, CntSpace.x3), [
                  for (var j = 0; j < 4; j++)
                    const CntBone(.6, CntSpace.x3, end: true),
                ]),
              ),
          ],
        ),
      );
    }
    return CntEmptyState(
      kind: CntEmptyKind.unavailable,
      title: switch (state.gap) {
        ReadingGap.notApplicable => 'O ativo não tem opções na B3',
        ReadingGap.notAvailable => 'Vencimento sem dados agora',
        null =>
          _side == OptionSide.call
              ? 'Sem calls neste vencimento'
              : 'Sem puts neste vencimento',
      },
      message: state.gap == ReadingGap.notAvailable
          ? 'A fonte não trouxe as séries. Escolha outro vencimento ou volte mais tarde.'
          : null,
    );
  }
}

/// A rolagem corta o que passa da linha, então o recuo do realce fica dentro.
const _inset = CntSpace.x2;

Widget _cells(Widget first, List<Widget> numbers) => Row(
  spacing: CntSpace.x3,
  children: [
    Expanded(child: first),
    for (final number in numbers) Expanded(child: number),
  ],
);

/// Uma série: cinco colunas onde cabem, e duas linhas onde não cabem. Aberta,
/// mostra as ofertas e as outras gregas.
class _SeriesRow extends StatelessWidget {
  const _SeriesRow(
    this.series, {
    required this.table,
    required this.marked,
    required this.expanded,
    required this.onTap,
  });

  final OptionSeries series;
  final bool table, marked, expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final strike = _money(series.strike), last = _money(series.close);
    final volatility = _percent(series.impliedVolatilityPct);
    final delta = _number(series.delta);
    final contracts = _number(series.openInterest, 0);
    return CntDataRow(
      inset: _inset,
      bleed: 0,
      selected: marked,
      expanded: expanded,
      onTap: onTap,
      detail: _SeriesDetail(series),
      child: Semantics(
        label: [
          '${CntTerm.strike.label}: ${_spoken(strike)}',
          if (marked) 'o mais próximo do preço do ativo',
          'último: ${_spoken(last)}',
          '${CntTerm.volatilidadeImplicita.label}: ${_spoken(volatility)}',
          '${CntTerm.delta.label}: ${_spoken(delta)}',
          '${CntTerm.contratosEmAberto.label}: ${_spoken(contracts)}',
        ].join(', '),
        excludeSemantics: true,
        child: table
            ? _cells(Text(strike, style: t.bodyStrong), [
                for (final text in [last, volatility, delta, contracts])
                  Text(text, style: t.body, textAlign: TextAlign.end),
              ])
            : CntRecord(
                title: Text(strike),
                subtitle: Text(
                  [
                    '${CntTerm.volatilidadeImplicita.shortLabel} $volatility',
                    '${CntTerm.delta.shortLabel} $delta',
                    '${CntTerm.contratosEmAberto.shortLabel} $contracts',
                  ].join(' · '),
                ),
                trailing: Text(last),
                minInlineWidth: 0,
              ),
      ),
    );
  }
}

class _SeriesDetail extends StatelessWidget {
  const _SeriesDetail(this.series);
  final OptionSeries series;

  @override
  Widget build(BuildContext context) => CntFlowGrid(
    minItemWidth: 140,
    rowGap: CntSpace.x1,
    children: [
      for (final (label, value) in [
        ('Código', series.symbol),
        (
          'Exercício',
          switch (series.style) {
            'american' => 'Americano',
            'european' => 'Europeu',
            _ => CntFormat.missing,
          },
        ),
        ('Compra', _money(series.bid)),
        ('Venda', _money(series.ask)),
        ('Negócios', _number(series.trades, 0)),
        ('Gamma', _number(series.gamma, 4)),
        ('Theta por ano', _number(series.theta)),
        ('Vega por 1,00 de volatilidade', _number(series.vega)),
      ])
        CntKeyValue(
          kind: CntKeyValueKind.stacked,
          label: label,
          value: Text(value, semanticsLabel: _spoken(value)),
        ),
    ],
  );
}
