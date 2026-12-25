import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'cnt_calendar.dart';
import 'cnt_primitives.dart';

export 'cnt_feedback.dart';

/// A null callback keeps the value visible but disables editing.
class CntSelectField<T extends Object> extends StatelessWidget {
  const CntSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.errorText,
  });
  final String label;
  final Map<T, String> options;
  final T value;
  final ValueChanged<T>? onChanged;
  final String? errorText;
  @override
  Widget build(BuildContext context) => CntFieldWell(
    label: label,
    readOnly: onChanged == null,
    padding: EdgeInsets.zero,
    errorText: errorText,
    child: onChanged == null
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(
              options[value] ?? '',
              style: context.cntText.body.copyWith(
                color: context.cnt.textSecondary,
              ),
            ),
          )
        : CntDropdown<T>(
            value: value,
            items: [
              for (final item in options.entries)
                DropdownMenuItem(
                  value: item.key,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(item.value),
                  ),
                ),
            ],
            onChanged: (v) {
              if (v != null) onChanged!(v);
            },
          ),
  );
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

class CntDateField extends StatelessWidget {
  const CntDateField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.errorText,
  });
  final String label;
  final DateTime? value;
  final DateTime firstDate, lastDate;
  final ValueChanged<DateTime>? onChanged;
  final String? errorText;
  @override
  Widget build(BuildContext context) {
    final date = value;
    final text = date == null
        ? 'Escolher data'
        : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    return CntFieldWell(
      label: label,
      readOnly: onChanged == null,
      padding: EdgeInsets.zero,
      errorText: errorText,
      child: TextButton(
        style: ButtonStyle(
          side: const WidgetStatePropertyAll(BorderSide.none),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          textStyle: WidgetStatePropertyAll(
            context.cntText.body.copyWith(fontFeatures: CntTheme.tabular),
          ),
          foregroundColor: WidgetStatePropertyAll(
            date == null || onChanged == null
                ? context.cnt.textSecondary
                : context.cnt.textPrimary,
          ),
        ),
        onPressed: onChanged == null
            ? null
            : () async {
                final picked = await showCntCalendar(
                  context: context,
                  initialDate: date ?? DateTime.now(),
                  firstDate: firstDate,
                  lastDate: lastDate,
                  helpText: label,
                  useRootNavigator: false,
                );
                if (context.mounted && picked != null) onChanged!(picked);
              },
        child: Row(
          children: [
            Expanded(child: Text(text)),
            if (onChanged != null) ...[
              const SizedBox(width: 10),
              Icon(
                LucideIcons.calendar,
                size: 17,
                color: errorText == null
                    ? context.cnt.primary
                    : context.cnt.negative,
              ),
            ],
          ],
        ),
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

class CntActionMenu<T extends Object> extends StatelessWidget {
  const CntActionMenu({
    super.key,
    required this.label,
    required this.actions,
    this.icons = const {},
    required this.onSelected,
  });
  final String label;
  final Map<T, String> actions;
  final Map<T, IconData> icons;
  final ValueChanged<T>? onSelected;
  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    tooltip: label,
    position: PopupMenuPosition.under,
    offset: const Offset(0, 4),
    style: CntActionStyles.of(context, CntActionKind.icon),
    requestFocus: true,
    enabled: onSelected != null && actions.isNotEmpty,
    icon: const Icon(LucideIcons.ellipsis, size: 20),
    onSelected: onSelected,
    itemBuilder: (_) => [
      for (final entry in actions.entries)
        PopupMenuItem(
          value: entry.key,
          height: 48,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icons[entry.key] case final icon?) ...[
                Icon(icon, size: 17, color: context.cnt.primary),
                const SizedBox(width: 10),
              ],
              Flexible(child: Text(entry.value, style: context.cntText.body)),
            ],
          ),
        ),
    ],
  );
}
