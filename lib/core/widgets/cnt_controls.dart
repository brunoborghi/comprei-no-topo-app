import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'cnt_menu.dart';
import 'cnt_primitives.dart';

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

/// One toggle, one focus target and one announcement for the entire row.
class CntPreferenceSwitch extends StatelessWidget {
  const CntPreferenceSwitch({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 10, end: 4),
        secondary: icon == null
            ? null
            : Icon(icon, size: 18, color: c.textSecondary),
        value: value,
        onChanged: onChanged,
        title: Text(
          title,
          style: t.bodySemiBold.copyWith(
            color: onChanged == null ? c.textSecondary : c.textPrimary,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(subtitle!, style: t.label.copyWith(height: 1.4)),
        tileColor: value
            ? c.primary.withValues(alpha: .05)
            : Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: CntRadius.panels),
      ),
    );
  }
}

class CntBreadcrumbs extends StatelessWidget {
  const CntBreadcrumbs({
    super.key,
    required this.path,
    required this.onNavigate,
  }) : assert(path.length > 0);
  final List<String> path;
  final ValueChanged<int> onNavigate;
  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (int i = 0; i < path.length - 1; i++)
        TextButton(
          onPressed: () => onNavigate(i),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(path[i])),
              const SizedBox(width: 6),
              ExcludeSemantics(
                child: Icon(
                  LucideIcons.chevronRight,
                  size: 14,
                  color: context.cnt.textSecondary,
                ),
              ),
            ],
          ),
        ),
      Semantics(
        header: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text(path.last, style: context.cntText.bodySemiBold),
        ),
      ),
    ],
  );
}
