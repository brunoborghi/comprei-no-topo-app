import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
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

  /// 1 coluna no celular, 2 no tablet, 3 ou 4 no computador.
  static int columnsFor(double window, double width) =>
      window < CntBreakpoint.tablet.min
      ? 1
      : window < CntBreakpoint.desktop.min
      ? 2
      : ((width + _gap) ~/ (_frameMin + _gap)).clamp(3, 4);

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
              sliver: _grid(items, from),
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
                  Text(
                    'A linha tracejada é o preço pago e o alfinete marca o dia '
                    'da compra. A área abaixo dela é o vale atravessado. Só '
                    'entram compras feitas perto da máxima.',
                    style: t.label,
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

  Widget _grid(List<JourneyCrossingView> items, int from) {
    final voice = CntVoice.of(context);
    final masked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final window = MediaQuery.sizeOf(context).width;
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
          window,
          sliver.crossAxisExtent,
        );
        return SliverList.separated(
          itemCount: (items.length / columns).ceil(),
          separatorBuilder: (_, _) => const SizedBox(height: CntSpace.x4),
          itemBuilder: (_, row) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: JourneyTopsTab._gap,
              children: [
                for (var i = row * columns; i < (row + 1) * columns; i++)
                  Expanded(
                    child: i < items.length ? frame(i) : const SizedBox(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A frase em cartaz e os dois números ao lado, ou abaixo no celular.
class _Lead extends StatelessWidget {
  const _Lead(this.view);
  final JourneyTopsView view;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, scaler = CntTextStyles.displayScaler(context);
    Widget stat(String value, String label) => MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x1,
        children: [
          Text(value, textScaler: scaler, style: t.figure),
          Text(label, style: t.label),
        ],
      ),
    );
    final days = view.longestDays;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: CntSpace.x10,
      runSpacing: CntSpace.x5,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: CntSize.readingMax),
          child: Semantics(
            header: true,
            child: Text(
              CntVoice.of(context).topsLead(
                overcome: view.overcome.length,
                crossing: view.crossing.length,
              ),
              textScaler: scaler,
              style: t.posterSm,
            ),
          ),
        ),
        Wrap(
          spacing: CntSpace.x8,
          runSpacing: CntSpace.x3,
          children: [
            if (days != null) stat(crossingSpan(days), 'Maior travessia'),
            if (view.notEvaluated > 0)
              stat('${view.notEvaluated}', 'Compras não avaliadas'),
          ],
        ),
      ],
    );
  }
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
