import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// Um passo de [CntStepRail].
class CntRailStep extends Equatable {
  const CntRailStep(this.label, this.state);

  final String label;
  final CntStepState state;

  @override
  List<Object?> get props => [label, state];
}

/// O roteiro inteiro de relance: passos numerados numa linha horizontal, cada
/// um com o rótulo embaixo. Para passos com conteúdo, use [CntStepHeading].
///
/// Os rótulos quebram entre palavras. Quando nem uma palavra cabe, com o texto
/// muito ampliado, o trilho passa a vertical.
class CntStepRail extends StatelessWidget {
  const CntStepRail({super.key, required this.steps});

  final List<CntRailStep> steps;

  static String _spoken(CntStepState state) => switch (state) {
    CntStepState.pending => 'pendente',
    CntStepState.current => 'atual',
    CntStepState.done => 'concluído',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    // O círculo acompanha o texto ampliado, para o número caber.
    final size = math.max(
      CntSize.avatarSm,
      MediaQuery.textScalerOf(context).scale(CntSize.avatarSm),
    );
    final word = [
      for (final step in steps)
        for (final word in step.label.split(' '))
          chartTextWidth(context, word, t.labelStrong),
    ].fold(0.0, math.max);

    Widget circle(int i) {
      final (fill, edge, ink) = switch (steps[i].state) {
        CntStepState.pending => (null, c.borderControl, c.textSecondary),
        CntStepState.current => (null, c.primary, c.primary),
        CntStepState.done => (c.primary, c.primary, c.onPrimary),
      };
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: Border.all(
            color: edge,
            width: steps[i].state == CntStepState.current
                ? CntStroke.focus
                : CntStroke.hairline,
          ),
        ),
        child: Text('${i + 1}', style: t.labelStrong.copyWith(color: ink)),
      );
    }

    Color line(int i) =>
        steps[i].state == CntStepState.done ? c.primary : c.borderStrong;
    Text label(int i) => Text(
      steps[i].label,
      style: steps[i].state == CntStepState.current ? t.labelStrong : t.label,
    );
    Widget spoken(int i, Widget child) => Semantics(
      container: true,
      label:
          'Passo ${i + 1} de ${steps.length}: '
          '${steps[i].label}, ${_spoken(steps[i].state)}',
      excludeSemantics: true,
      child: child,
    );

    return LayoutBuilder(
      builder: (context, box) {
        final last = steps.length - 1;
        if (box.maxWidth / steps.length >= word + CntSpace.x2) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i <= last; i++)
                Expanded(
                  child: spoken(
                    i,
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: CntSpace.x2,
                      children: [
                        Row(
                          children: [
                            circle(i),
                            if (i < last)
                              Expanded(
                                child: ColoredBox(
                                  color: line(i),
                                  child: const SizedBox(
                                    height: CntStroke.emphasis,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: CntSpace.x2,
                          ),
                          child: label(i),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i <= last; i++) ...[
              spoken(
                i,
                Row(
                  spacing: CntSpace.x3,
                  children: [
                    circle(i),
                    Expanded(child: label(i)),
                  ],
                ),
              ),
              if (i < last)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: (size - CntStroke.emphasis) / 2,
                  ),
                  child: ColoredBox(
                    color: line(i),
                    child: const SizedBox(
                      width: CntStroke.emphasis,
                      height: CntSpace.x4,
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}
