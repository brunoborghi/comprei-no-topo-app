import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/reading_reasons.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/options_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/options_drawer.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// O encaixe das opções na aba Técnica do Raio-X, depois do preço. O Raio-X só o
/// chama para ação e ETF da B3. Nulo, não ocupa espaço. O espaço acima é da
/// própria seção: um ativo sem opções não mostra nada.
/// [block] diz que o espaço acima já é de quem o recebe.
Widget? optionsSlot(String ticker, {bool block = false}) {
  final chain = ScreenFactory.loadOptionChain();
  return chain == null || ScreenFactory.loadOptions() == null
      ? null
      : OptionsSection(loadChain: chain, block: block);
}

/// Envolve as abas do Raio-X, para a leitura viver com a tela, e não com a aba.
/// [ticker] é nulo onde não há opções a consultar.
Widget optionsScope({required String? ticker, required Widget child}) {
  final load = ticker == null ? null : ScreenFactory.loadOptions();
  return load == null
      ? child
      : OptionsScope(ticker: ticker!, load: load, child: child);
}

/// O dono do bloco. A leitura só começa quando a seção aparece.
class OptionsScope extends StatelessWidget {
  OptionsScope({required this.ticker, required this.load, required this.child})
    : super(key: ValueKey(ticker));

  final String ticker;
  final LoadOptions load;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OptionsBloc(load)..add(OptionsRequested(ticker)),
    child: child,
  );
}

/// Volatilidade implícita e vencimentos. Tudo é do mercado: nada some com os
/// valores ocultos.
class OptionsSection extends StatelessWidget {
  const OptionsSection({
    super.key,
    required this.loadChain,
    this.block = false,
  });

  final LoadOptionChain loadChain;
  final bool block;

  @override
  Widget build(BuildContext context) => BlocBuilder<OptionsBloc, OptionsState>(
    builder: (context, state) {
      if (state.absent) return const SizedBox.shrink();
      final data = state.data;
      final session = data?.volatility?.date ?? data?.referenceDate;
      return Padding(
        padding: EdgeInsets.only(top: block ? 0 : CntSpace.x6),
        child: CntSectionCard(
          embedded: true,
          title: 'Opções',
          subtitle: session == null
              ? null
              : 'Pregão de ${CntFormat.dateBr(session)}',
          child: state.failure != null
              ? CntLoadFailure(
                  subject: 'as opções',
                  onRetry: () => context.read<OptionsBloc>().add(
                    OptionsRequested(state.ticker),
                  ),
                )
              : state.gap != null
              ? const CntEmptyState(
                  kind: CntEmptyKind.unavailable,
                  size: CntStateSize.inline,
                  title: 'A fonte não tem as opções deste ativo agora',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CntSpace.x4,
                  children: [
                    _Volatility(data),
                    if (data != null) ...[
                      _Expirations(data, loadChain),
                      CntFreshness.delayed(
                        'Coletado em ${CntFormat.dateBr(data.fetchedAt)} · ${data.source}',
                      ),
                    ],
                  ],
                ),
        ),
      );
    },
  );
}

class _Volatility extends StatelessWidget {
  const _Volatility(this.data);

  /// Nulo durante a carga: os nomes já ficam no lugar.
  final OptionsOverview? data;

  @override
  Widget build(BuildContext context) {
    final volatility = data?.volatility;
    CntMetric metric(
      CntTerm term,
      double? value,
      String Function(double value) show, {
      String? caption,
    }) => CntMetric(
      term: term,
      value: data == null
          ? null
          : value == null
          ? const Text(CntFormat.missing, semanticsLabel: 'sem dado')
          : Text(show(value)),
      helpDetail: data == null || value != null
          ? null
          : readingReasonLabel('not_available'),
      caption: caption == null || value == null ? null : Text(caption),
    );
    return CntStatStrip(
      minItemWidth: 140,
      maxItemWidth: CntStatStrip.itemMax,
      children: [
        metric(
          CntTerm.volatilidadeImplicita,
          volatility?.impliedPct,
          (value) => CntFormat.percent(value, decimals: 1),
          caption: 'Ao ano',
        ),
        metric(
          CntTerm.ivRank,
          volatility?.rank,
          (value) => CntFormat.decimal(value, decimals: 0),
          caption: switch (volatility?.windowDays) {
            final days? => 'De 0 a 100, em $days dias',
            null => 'De 0 a 100',
          },
        ),
      ],
    );
  }
}

/// Cada vencimento abre a própria grade. Nenhuma é pedida antes do toque.
class _Expirations extends StatefulWidget {
  const _Expirations(this.data, this.loadChain);

  final OptionsOverview data;
  final LoadOptionChain loadChain;

  @override
  State<_Expirations> createState() => _ExpirationsState();
}

class _ExpirationsState extends State<_Expirations> {
  static const _preview = 6;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data, dates = data.expirations;
    final hidden = _all ? 0 : dates.length - _preview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x1,
      children: [
        Semantics(
          header: true,
          child: Text('Vencimentos', style: context.cntText.label),
        ),
        Wrap(
          spacing: CntSpace.x2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final date in hidden > 0 ? dates.take(_preview) : dates)
              CntButton.secondary(
                label: CntFormat.dateBr(date),
                size: CntControlSize.sm,
                onPressed: () => showOptionChain(
                  context,
                  ticker: data.ticker,
                  expirations: dates,
                  expiration: date,
                  load: widget.loadChain,
                ),
              ),
            if (hidden > 0)
              CntButton.ghost(
                label: 'Mais $hidden',
                size: CntControlSize.sm,
                onPressed: () => setState(() => _all = true),
              ),
          ],
        ),
      ],
    );
  }
}
