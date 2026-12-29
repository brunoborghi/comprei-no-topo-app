import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_dot_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Uma tela do palco: um número e a frase dele.
class CntStorySlide {
  const CntStorySlide({
    required this.label,
    required String this.value,
    required this.note,
    required this.spoken,
    this.graphic,
  }) : amount = null;

  /// O número é dinheiro e some com os valores ocultos.
  const CntStorySlide.money({
    required this.label,
    required double this.amount,
    required this.note,
    required this.spoken,
    this.graphic,
  }) : value = null;

  final String label, note;
  final String? value;
  final double? amount;

  /// A frase inteira para o leitor de tela, sem reais quando ocultos.
  final String spoken;

  /// Descreve a si mesmo no leitor de tela.
  final Widget? graphic;
}

/// Um número por vez, em cartaz. Não avança sozinho. Todas as telas ocupam a
/// altura da maior, para o que vem abaixo não se mover.
class CntStoryStage extends StatefulWidget {
  const CntStoryStage({
    super.key,
    required this.slides,
    required this.index,
    required this.onChanged,
    required this.watermark,
  });

  final List<CntStorySlide> slides;
  final int index;
  final ValueChanged<int> onChanged;

  /// O ano, atrás do conteúdo.
  final String watermark;

  @override
  State<CntStoryStage> createState() => _CntStoryStageState();
}

class _CntStoryStageState extends State<CntStoryStage>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this, value: 1);

  @override
  void didUpdateWidget(CntStoryStage old) {
    super.didUpdateWidget(old);
    if (widget.index == old.index && widget.watermark == old.watermark) return;
    final duration = CntMotion.of(context).slow;
    if (duration == Duration.zero) {
      _turn.value = 1;
      return;
    }
    _turn
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _step(int by) =>
      widget.onChanged((widget.index + by) % widget.slides.length);

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final CntStoryStage(:slides, :index, :watermark) = widget;
    final wide = MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;
    return CntCardSurface(
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: DotGridPainter(c.borderStrong)),
            ),
          ),
          Positioned.fill(
            child: ExcludeSemantics(
              child: FractionallySizedBox(
                alignment: Alignment.bottomRight,
                heightFactor: wide ? .72 : .3,
                child: FractionalTranslation(
                  translation: const Offset(.02, .16),
                  child: FittedBox(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      watermark,
                      textScaler: TextScaler.noScaling,
                      style: t.posterXl.copyWith(color: c.elevated),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(wide ? CntSpace.x10 : CntSpace.x5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  child: Row(
                    spacing: CntSpace.x1_5,
                    children: [
                      for (var i = 0; i < slides.length; i++)
                        Expanded(
                          child: SizedBox(
                            height: CntSpace.x1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: CntRadius.pills,
                                color: i <= index
                                    ? c.textPrimary
                                    : c.borderStrong,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: CntSpace.x8),
                enterRising(
                  _turn,
                  IndexedStack(
                    index: index,
                    alignment: Alignment.centerLeft,
                    children: [
                      for (final (i, slide) in slides.indexed)
                        TickerMode(enabled: i == index, child: _Slide(slide)),
                    ],
                  ),
                ),
                const SizedBox(height: CntSpace.x8),
                Row(
                  spacing: CntSpace.x2,
                  children: [
                    CntIconButton(
                      icon: LucideIcons.arrowLeft,
                      tooltip: 'Anterior',
                      kind: CntIconButtonKind.outlined,
                      size: CntControlSize.lg,
                      onPressed: () => _step(-1),
                    ),
                    CntIconButton(
                      icon: LucideIcons.arrowRight,
                      tooltip: 'Próximo',
                      kind: CntIconButtonKind.outlined,
                      size: CntControlSize.lg,
                      onPressed: () => _step(1),
                    ),
                    const SizedBox(width: CntSpace.x1),
                    Flexible(
                      child: Text(
                        '${index + 1} de ${slides.length}',
                        style: t.label,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide(this.slide);
  final CntStorySlide slide;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: CntSize.readingMax),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              container: true,
              liveRegion: true,
              label: slide.spoken,
              excludeSemantics: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x3,
                children: [
                  Text(slide.label, style: t.label),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: slide.value == null
                        ? CntAmount(slide.amount, size: CntAmountSize.posterXl)
                        : Text(
                            slide.value!,
                            maxLines: 1,
                            softWrap: false,
                            textScaler: CntTextStyles.displayScaler(context),
                            style: t.posterXl,
                          ),
                  ),
                  Text(
                    slide.note,
                    textScaler: CntTextStyles.displayScaler(context),
                    style: t.lead,
                  ),
                ],
              ),
            ),
            if (slide.graphic case final graphic?)
              Padding(
                padding: const EdgeInsets.only(top: CntSpace.x6),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: CntSize.dialogWide,
                  ),
                  child: graphic,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
