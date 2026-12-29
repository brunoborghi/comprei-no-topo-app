import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:material_ui/material_ui.dart';

/// Os números do palco em cards pequenos. Tocar um leva o palco àquela tela.
class JourneyIndex extends StatelessWidget {
  const JourneyIndex({
    super.key,
    required this.slides,
    required this.index,
    required this.onChanged,
  });

  final List<CntStorySlide> slides;
  final int index;
  final ValueChanged<int> onChanged;

  /// Largura em que todos cabem numa linha só, a partir de 1200 px.
  static const _minCard = 148.0, _gap = CntSpace.x3;

  static int _columns(double window, double width, int count) {
    if (window < CntBreakpoint.tablet.min) return 2;
    if (window < CntBreakpoint.desktop.min) return 4;
    return math.max(5, math.min(count, (width + _gap) ~/ (_minCard + _gap)));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = _columns(
        MediaQuery.sizeOf(context).width,
        box.maxWidth,
        slides.length,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          // A última linha ocupa a largura toda, sem buraco.
          for (var from = 0; from < slides.length; from += columns)
            CntEqualHeightRow(
              gap: _gap,
              children: [
                for (
                  var i = from;
                  i < math.min(from + columns, slides.length);
                  i++
                )
                  _Card(
                    slides[i],
                    selected: i == index,
                    onTap: () => onChanged(i),
                  ),
              ],
            ),
        ],
      );
    },
  );
}

class _Card extends StatelessWidget {
  const _Card(this.slide, {required this.selected, required this.onTap});

  final CntStorySlide slide;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return CntCardSurface(
      onTap: onTap,
      selected: selected,
      padding: const EdgeInsets.all(CntSpace.x4),
      child: Semantics(
        label: slide.spoken,
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x1_5,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: slide.value == null
                  ? CntAmount(slide.amount, size: CntAmountSize.figure)
                  : Text(
                      slide.value!,
                      maxLines: 1,
                      textScaler: CntTextStyles.displayScaler(context),
                      style: t.figure,
                    ),
            ),
            Text(slide.label, style: t.label),
          ],
        ),
      ),
    );
  }
}
