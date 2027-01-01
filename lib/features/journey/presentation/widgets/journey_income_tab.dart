import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart'
    show moneyMask;
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress_ring.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/journey_surfaces.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_blocks.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// A aba Renda da Travessia: quanto a renda média já cobre e a bola de neve de
/// cada ativo. Recebe tudo pronto, e quem usa traz a margem e a rolagem.
class JourneyIncomeTab extends StatefulWidget {
  const JourneyIncomeTab({
    super.key,
    required this.view,
    required this.onEditSteps,
    required this.onOpenAsset,
    this.entrance = true,
  });

  final JourneyIncomeView view;
  final VoidCallback onEditSteps;
  final ValueChanged<String> onOpenAsset;

  /// Anima a escada e os anéis. Quem usa garante uma vez por visita.
  final bool entrance;

  @override
  State<JourneyIncomeTab> createState() => _JourneyIncomeTabState();
}

class _JourneyIncomeTabState extends State<JourneyIncomeTab> {
  /// Mudar a largura remonta a grade: os anéis não enchem de novo.
  var _entered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _entered = true);
  }

  @override
  Widget build(BuildContext context) {
    final JourneyIncomeTab(:view, :onEditSteps, :onOpenAsset) = widget;
    final masked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final entrance = widget.entrance && !_entered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.cntDensity.sectionGap,
      children: [
        CntArrangeInert(child: _Opening(view, onEditSteps: onEditSteps)),
        if (view.steps.isNotEmpty || view.snowball.isNotEmpty)
          JourneyBlocks(JourneyTab.income, {
            if (view.steps.isNotEmpty)
              JourneyBlock.stairs: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x3,
                children: [
                  CntStage(
                    // A rolagem chega às bordas.
                    padding: EdgeInsets.zero,
                    builder: (_) => CntIncomeStairs(
                      steps: view.steps,
                      lastCovered: view.lastCovered,
                      climb: view.climb,
                      here:
                          'Você está aqui · '
                          '${masked ? moneyMask(r'R$') : CntFormat.brl(view.averageBrl)}',
                      masked: masked,
                      entrance: entrance,
                    ),
                  ),
                  Text(
                    'A altura dos degraus indica a ordem, e não a proporção entre '
                    'os valores.',
                    style: context.cntText.label,
                  ),
                ],
              ),
            if (view.snowball.isNotEmpty)
              JourneyBlock.snowball: _Snowball(
                view.snowball,
                masked: masked,
                entrance: entrance,
                onOpenAsset: onOpenAsset,
              ),
          }),
      ],
    );
  }
}

/// A renda média em cartaz e, ao lado ou abaixo, o próximo degrau.
class _Opening extends StatelessWidget {
  const _Opening(this.view, {required this.onEditSteps});

  final JourneyIncomeView view;
  final VoidCallback onEditSteps;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, next = view.next;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: CntSpace.x10,
      runSpacing: CntSpace.x5,
      children: [
        MergeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x1_5,
            children: [
              Text(
                '${CntTerm.mediaMensal.label} · últimos 12 meses',
                style: t.label,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: CntAmount(view.averageBrl, size: CntAmountSize.poster),
              ),
            ],
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: CntSize.dialog),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x3,
            children: [
              if (view.steps.isNotEmpty)
                Text(
                  next == null
                      ? 'Todos os degraus cobertos'
                      : next.text(CntVoice.of(context)),
                  textScaler: CntTextStyles.displayScaler(context),
                  style: t.lead,
                ),
              CntButton(
                label: 'Editar degraus',
                kind: CntButtonKind.secondary,
                onPressed: onEditSteps,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Um anel por ativo, com o caminho até o Magic Number.
class _Snowball extends StatelessWidget {
  const _Snowball(
    this.items, {
    required this.masked,
    required this.entrance,
    required this.onOpenAsset,
  });

  final List<JourneySnowball> items;
  final bool masked, entrance;
  final ValueChanged<String> onOpenAsset;

  static const _gap = CntSpace.x4;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final wide = MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;
    final title = Semantics(
      header: true,
      child: Text('Bola de neve', style: t.pageTitle),
    );
    final note = Text(
      'Quanto das cotas do Magic Number você já tem',
      style: t.label,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.cntDensity.titleGap,
      children: [
        // Com o texto muito ampliado, os dois não cabem na mesma linha.
        if (wide && MediaQuery.textScalerOf(context).scale(1) <= 1.3)
          Row(
            spacing: CntSpace.x4,
            children: [
              title,
              const Expanded(child: CntDivider()),
              note,
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x1,
            children: [title, note],
          ),
        LayoutBuilder(
          builder: (context, box) {
            // O anel cresce com o texto, e o card com ele.
            final least =
                CntTextStyles.displayScaler(context)
                    .scale(CntProgressRingSize.lg.diameter) +
                (wide ? CntSpace.x16 : CntSpace.x6);
            var columns = math.max(
              1,
              math.min(items.length, (box.maxWidth + _gap) ~/ (least + _gap)),
            );
            // Uma coluna a menos, se assim nenhum card fica sozinho.
            if (columns > 2 &&
                items.length % columns == 1 &&
                items.length % (columns - 1) != 1) {
              columns--;
            }
            final most = MediaQuery.textScalerOf(context)
                .scale(CntStatStrip.itemMax);
            final grid = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [
                for (var from = 0; from < items.length; from += columns)
                  CntEqualHeightRow(
                    gap: _gap,
                    children: [
                      for (var i = from; i < from + columns; i++)
                        if (i < items.length)
                          _Ring(
                            items[i],
                            masked: masked,
                            entrance: entrance,
                            onTap: () => onOpenAsset(items[i].ticker),
                          )
                        else
                          const SizedBox.shrink(),
                    ],
                  ),
              ],
            );
            // Com poucos ativos em área larga, os cards param no limite por
            // item e ficam à esquerda.
            return Align(
              alignment: Alignment.topLeft,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (most + _gap) * columns - _gap,
                ),
                child: grid,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring(
    this.item, {
    required this.masked,
    required this.entrance,
    required this.onTap,
  });

  final JourneySnowball item;
  final bool masked, entrance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return CntCardSurface(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        vertical: CntSpace.x6,
        horizontal: CntSpace.x3,
      ),
      child: Column(
        spacing: CntSpace.x3,
        children: [
          CntProgressRing(
            item.magicPct / 100,
            text: '${item.magicPct}%',
            label: '${item.ticker}, Magic Number',
            masked: masked,
            entrance: entrance,
          ),
          // O rótulo do anel já diz o ticker.
          ExcludeSemantics(child: Text(item.ticker, style: t.heading)),
          Text(
            'Proventos já somam ${item.incomePct}% da posição',
            textAlign: TextAlign.center,
            style: t.label,
          ),
        ],
      ),
    );
  }
}
