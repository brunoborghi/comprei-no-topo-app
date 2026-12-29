import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

/// O seletor é o próprio ano: o escolhido em cartaz, os outros menores. Rola na
/// horizontal quando não cabe e mantém o escolhido à vista.
class JourneyYearPicker extends StatefulWidget {
  const JourneyYearPicker({
    super.key,
    required this.years,
    required this.selected,
    required this.onChanged,
  });

  final List<int> years;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  State<JourneyYearPicker> createState() => _JourneyYearPickerState();
}

class _JourneyYearPickerState extends State<JourneyYearPicker> {
  final _current = GlobalKey();

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(JourneyYearPicker old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) _reveal();
  }

  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final box = _current.currentContext?.findRenderObject();
    if (!mounted || box == null) return;
    // Só a faixa dos anos: a página não rola.
    Scrollable.maybeOf(_current.currentContext!)?.position.ensureVisible(
      box,
      alignment: .5,
      duration: CntMotion.of(context).base,
      curve: CntMotion.standard,
    );
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final scaler = CntTextStyles.displayScaler(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Ano da retrospectiva',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: CntSpace.x4,
          children: [
            for (final year in widget.years)
              Semantics(
                key: year == widget.selected ? _current : null,
                button: true,
                child: CntPressable(
                  selected: year == widget.selected,
                  focusInset: true,
                  borderRadius: CntRadius.controls,
                  onTap: () => widget.onChanged(year),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: CntSize.touch,
                      minHeight: CntSize.touch,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CntSpace.x1,
                      ),
                      child: Text(
                        '$year',
                        textScaler: scaler,
                        style: year == widget.selected
                            ? t.poster
                            : t.display.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
