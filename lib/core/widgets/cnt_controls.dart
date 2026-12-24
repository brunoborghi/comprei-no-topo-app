import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'cnt_primitives.dart';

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
                final picked = await showDatePicker(
                  context: context,
                  initialDate:
                      date ?? DateTime.now().clampDate(firstDate, lastDate),
                  firstDate: firstDate,
                  lastDate: lastDate,
                  helpText: label,
                  cancelText: 'Cancelar',
                  confirmText: 'Selecionar',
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

extension on DateTime {
  DateTime clampDate(DateTime first, DateTime last) => isBefore(first)
      ? first
      : isAfter(last)
      ? last
      : this;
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
              ExcludeSemantics(child: Text('/', style: context.cntText.label)),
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

enum CntNoticeType { info, success, warning, error }

class CntNotice extends StatelessWidget {
  const CntNotice({
    super.key,
    required this.type,
    required this.message,
    this.action,
  });
  final CntNoticeType type;
  final String message;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final (color, icon, label) = switch (type) {
      CntNoticeType.info => (c.info, LucideIcons.info, 'Informação'),
      CntNoticeType.success => (c.positive, LucideIcons.circleCheck, 'Sucesso'),
      CntNoticeType.warning => (
        c.warning,
        LucideIcons.triangleAlert,
        'Atenção',
      ),
      CntNoticeType.error => (c.negative, LucideIcons.circleAlert, 'Erro'),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: .08),
          borderRadius: CntRadius.panels,
          border: Border.all(color: color.withValues(alpha: .38)),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.cntText.bodySemiBold),
                  const SizedBox(height: 4),
                  Text(message, style: context.cntText.body),
                  if (action != null) ...[const SizedBox(height: 8), action!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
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
    elevation: 0,
    enabled: onSelected != null && actions.isNotEmpty,
    icon: const Icon(LucideIcons.ellipsis, size: 20),
    color: context.cnt.card,
    onSelected: onSelected,
    itemBuilder: (_) => [
      for (final entry in actions.entries)
        PopupMenuItem(
          value: entry.key,
          height: 44,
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
