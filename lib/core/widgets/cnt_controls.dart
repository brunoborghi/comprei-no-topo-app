import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'cnt_icon.dart';
import 'cnt_menu.dart';
import 'cnt_primitives.dart';

export 'cnt_choice.dart';
export 'cnt_feedback.dart';
export 'cnt_menu.dart';
export 'cnt_text_fields.dart' show CntDateField, CntDateRange, CntDateSpan;

/// Uma escolha entre opções conhecidas. Sem [onChanged], o valor continua
/// visível, com cadeado, e não abre.
class CntSelectField<T extends Object> extends StatelessWidget {
  const CntSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.helperText,
    this.placeholder,
    this.groups,
    this.enabled = true,
    this.optional = false,
  });

  final String label;
  final Map<T, String> options;

  /// Nulo mostra [placeholder].
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? errorText, helperText;
  final String? placeholder;

  /// Nome do grupo e as chaves de [options] que ele reúne, na ordem.
  final Map<String, List<T>>? groups;
  final bool enabled, optional;

  CntMenuItem<T> _item(T key) => CntMenuItem(value: key, label: options[key]!);

  @override
  Widget build(BuildContext context) {
    final locked = onChanged == null;
    return CntFieldWell(
      label: label,
      readOnly: locked,
      enabled: enabled,
      optional: optional,
      padding: EdgeInsets.zero,
      errorText: errorText,
      helperText: helperText,
      child: CntDropdown<T>(
        label: label,
        value: value,
        hint: placeholder == null ? null : Text(placeholder!),
        entries: groups == null
            ? [for (final key in options.keys) _item(key)]
            : [
                for (final MapEntry(key: name, value: keys)
                    in groups!.entries) ...[
                  CntMenuGroup(name),
                  for (final key in keys) _item(key),
                ],
              ],
        onChanged: locked || !enabled ? null : (next) => onChanged!(next!),
      ),
    );
  }
}

/// Onde a pessoa está, com volta a cada nível anterior. Quando a trilha não
/// cabe numa linha, os itens do meio vão para o menu das reticências.
class CntBreadcrumbs extends StatelessWidget {
  const CntBreadcrumbs({
    super.key,
    required this.path,
    required this.onNavigate,
  }) : assert(path.length > 0);
  final List<String> path;
  final ValueChanged<int> onNavigate;

  static const _separator = 14.0, _inset = CntSpace.x1;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final link = t.body.copyWith(color: c.textSecondary);
    final here = t.bodyStrong.copyWith(color: c.textPrimary);
    final last = path.length - 1;

    double width(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final width = painter.width.ceilToDouble() + 2 * _inset;
      painter.dispose();
      return width;
    }

    Widget item(int i) => Semantics(
      link: true,
      child: CntPressable(
        haptic: CntHapticLevel.light,
        onTap: () => onNavigate(i),
        borderRadius: CntRadius.controls,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: CntSize.touch,
            minWidth: CntSize.touch,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _inset),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(path[i], style: link),
            ),
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, box) {
        var used = width(path[last], here) + last * _separator;
        for (var i = 0; i < last; i++) {
          used += math.max(CntSize.touch, width(path[i], link));
        }
        final collapse = last > 1 && used > box.maxWidth;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, crumb) in [
              if (last > 0) item(0),
              if (collapse)
                CntActionMenu<int>(
                  label: 'Níveis intermediários',
                  icon: CntIcons.more,
                  actions: {for (var i = 1; i < last; i++) i: path[i]},
                  onSelected: onNavigate,
                )
              else
                for (var i = 1; i < last; i++) item(i),
            ].indexed) ...[
              // Dois níveis longos dividem a linha e quebram o texto.
              collapse || i > 0 || last > 1 ? crumb : Flexible(child: crumb),
              ExcludeSemantics(
                child: Icon(
                  CntIcons.expand,
                  size: _separator,
                  color: c.textSecondary,
                ),
              ),
            ],
            Flexible(
              child: Semantics(
                header: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _inset),
                  child: Text(path[last], style: here),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
