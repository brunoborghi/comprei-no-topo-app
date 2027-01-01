import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_header.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// A aba Topos, o museu: as compras perto da máxima, em travessia e superadas.
/// É um sliver, para `CntPageScaffold.slivers`.
class JourneyTopsTab extends StatefulWidget {
  const JourneyTopsTab(
    this.view, {
    super.key,
    required this.onOpen,
    this.onReevaluate,
  });

  final JourneyTopsView view;

  /// Abre o Raio-X do ativo.
  final ValueChanged<String> onOpen;

  /// Pede os preços de novo. Nula, a ação não aparece no rodapé.
  final VoidCallback? onReevaluate;

  static const _gap = CntSpace.x4, _frameMin = 300.0;

  /// Até aqui, a coluna vazia fica: uma ou duas peças não se esticam na área.
  static const _spare = 4;

  /// Colunas da grade do sistema para a área. Acima de quatro, só as que alguma
  /// das duas coleções preenche: [longest] é a maior delas.
  static int columnsFor(
    double width, {
    required int longest,
    double scale = 1,
  }) => CntFlowGrid.columnsFor(
    width,
    minItemWidth: _frameMin * scale,
    gap: _gap,
    maxColumns: math.max(_spare, longest),
  );

  @override
  State<JourneyTopsTab> createState() => _JourneyTopsTabState();
}

class _JourneyTopsTabState extends State<JourneyTopsTab> {
  /// Peças que já se revelaram nesta visita.
  final _shown = <int>{};

  @override
  Widget build(BuildContext context) {
    final JourneyTopsView(:crossing, :overcome, :notEvaluated) = widget.view;
    final t = context.cntText;
    final gap = context.cntDensity.sectionGap;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: gap),
            child: _Lead(widget.view),
          ),
        ),
        for (final (title, items, from) in [
          ('Em travessia', crossing, 1),
          ('Superados', overcome, crossing.length + 1),
        ])
          if (items.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: CntSpace.x4),
                child: Row(
                  spacing: CntSpace.x4,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title, style: t.pageTitle),
                    ),
                    const Expanded(child: CntDivider()),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.only(bottom: gap),
              sliver: _grid(
                items,
                from,
                math.max(crossing.length, overcome.length),
              ),
            ),
          ],
        if (crossing.isNotEmpty ||
            overcome.isNotEmpty ||
            notEvaluated > 0 ||
            widget.onReevaluate != null)
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (crossing.isNotEmpty || overcome.isNotEmpty)
                  CntReadingWidth(
                    child: Text(
                      'A linha tracejada é o preço pago e o alfinete marca o '
                      'dia da compra. A área abaixo dela é o vale atravessado. '
                      'Só entram compras feitas perto da máxima.',
                      style: t.label,
                    ),
                  ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: CntSpace.x3,
                  children: [
                    if (notEvaluated > 0) _NotEvaluated(notEvaluated),
                    if (widget.onReevaluate case final onReevaluate?)
                      CntButton.quiet(
                        label: 'Reavaliar',
                        size: CntControlSize.sm,
                        onPressed: onReevaluate,
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _grid(List<JourneyCrossingView> items, int from, int longest) {
    final voice = CntVoice.of(context);
    final masked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Widget frame(int i) {
      final item = items[i], order = from + i;
      final span = crossingSpan(item.days);
      return CntCrossingFrame(
        key: ValueKey(order),
        order: order,
        ticker: item.ticker,
        prices: item.prices,
        paid: item.paid,
        status: item.status,
        changePct: item.changePct,
        duration: span,
        sentence: item.status == CntCrossingStatus.overcome
            ? voice.topOvercome(span)
            : voice.crossingFor(span),
        boughtOn: item.boughtOn,
        paidLabel: item.paidLabel,
        masked: masked,
        // Rolar para longe e voltar não repete a entrada.
        entrance: _shown.add(order),
        onTap: () => widget.onOpen(item.ticker),
      );
    }

    return SliverLayoutBuilder(
      builder: (_, sliver) {
        final columns = JourneyTopsTab.columnsFor(
          sliver.crossAxisExtent,
          longest: longest,
          scale: scale,
        );
        return SliverList.separated(
          itemCount: (items.length / columns).ceil(),
          separatorBuilder: (_, _) => const SizedBox(height: CntSpace.x4),
          itemBuilder: (_, row) => CntEqualHeightRow(
            gap: JourneyTopsTab._gap,
            children: [
              for (var i = row * columns; i < (row + 1) * columns; i++)
                i < items.length ? frame(i) : const SizedBox.shrink(),
            ],
          ),
        );
      },
    );
  }
}

/// A frase em cartaz e os dois números ao lado, ou abaixo em área estreita.
class _Lead extends StatelessWidget {
  const _Lead(this.view);
  final JourneyTopsView view;

  @override
  Widget build(BuildContext context) => CntStage(
    padding: EdgeInsets.all(
      MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min
          ? CntSpace.x8
          : CntSpace.x5,
    ),
    builder: _content,
  );

  Widget _content(BuildContext context) => JourneyLead(
    titleMax: CntSize.readingMax,
    title: Semantics(
      header: true,
      child: Text(
        CntVoice.of(context).topsLead(
          overcome: view.overcome.length,
          crossing: view.crossing.length,
        ),
        textScaler: CntTextStyles.displayScaler(context),
        style: context.cntText.posterSm,
      ),
    ),
    stats: [
      if (view.longestDays case final days?)
        ('Maior travessia', crossingSpan(days)),
      if (view.notEvaluated > 0)
        ('Compras não avaliadas', '${view.notEvaluated}'),
    ],
  );
}

/// O rodapé, com o motivo num balão.
class _NotEvaluated extends StatelessWidget {
  const _NotEvaluated(this.count);
  final int count;

  @override
  Widget build(BuildContext context) => CntPopover(
    announce: true,
    content: (context) => Text(
      'Ficam de fora as compras anteriores ao histórico de preços e as de '
      'ativos além dos 40 comprados mais recentemente.',
      style: context.cntText.body,
    ),
    builder: (context, node, toggle, _) => MergeSemantics(
      child: Semantics(
        button: true,
        hint: 'Abre a explicação',
        child: CntPressable(
          haptic: CntHapticLevel.light,
          focusNode: node,
          borderRadius: CntRadius.tags,
          bleed: const EdgeInsets.symmetric(horizontal: CntSpace.x2),
          onTap: toggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: CntSize.touch),
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 1,
              heightFactor: 1,
              child: CntTermLabel(
                CntFormat.plural(
                  count,
                  'compra não avaliada',
                  'compras não avaliadas',
                ),
                style: context.cntText.label,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
