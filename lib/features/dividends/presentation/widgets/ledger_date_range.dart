import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Calendar days stay local, without conversion to UTC.
class LedgerDateRange extends StatelessWidget {
  const LedgerDateRange({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  final Map<String, String> draft;
  final ValueChanged<Map<String, String>> onChanged;
  static const labels = {'from': 'De', 'to': 'Até'};

  static String format(DateTime day) =>
      '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}/${day.year.toString().padLeft(4, '0')}';

  static DateTime? parse(String? raw) {
    if (raw == null || !RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(raw)) {
      return null;
    }
    final parts = raw.split('/').map(int.parse).toList();
    final date = DateTime(parts[2], parts[1], parts[0]);
    return date.year > 0 && format(date) == raw ? date : null;
  }

  static Map<String, String> errors(Map<String, String> draft) {
    final errors = <String, String>{};
    for (final key in labels.keys) {
      if (draft.containsKey(key) && parse(draft[key]) == null) {
        errors[key] = 'Informe uma data válida no formato DD/MM/AAAA.';
      }
    }
    final start = parse(draft['from']), end = parse(draft['to']);
    if (start != null && end != null && end.isBefore(start)) {
      errors['to'] = 'A data final deve ser igual ou posterior à inicial.';
    }
    return errors;
  }

  static Map<String, String> requestFilters(Map<String, String> applied) => {
    for (final entry in applied.entries)
      entry.key: labels.containsKey(entry.key)
          ? entry.value.split('/').reversed.join('-')
          : entry.value,
  };

  static Map<String, String> month(DateTime date) => {
    'from': format(DateTime(date.year, date.month)),
    'to': format(DateTime(date.year, date.month + 1, 0)),
  };

  @override
  Widget build(BuildContext context) {
    final invalid = errors(draft);
    void selectMonth(int offset) {
      final now = DateTime.now();
      onChanged({...draft, ...month(DateTime(now.year, now.month + offset))});
    }

    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth >= 450 * MediaQuery.textScalerOf(context).scale(1);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => selectMonth(0),
                  child: const Text('Este mês'),
                ),
                TextButton(
                  onPressed: () => selectMonth(-1),
                  child: const Text('Mês anterior'),
                ),
              ],
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final entry in labels.entries)
                  SizedBox(
                    width: wide ? (box.maxWidth - 12) / 2 : box.maxWidth,
                    child: _DateInput(
                      label: entry.value,
                      value: draft[entry.key] ?? '',
                      error: invalid[entry.key],
                      onChanged: (text) {
                        final next = {...draft};
                        if (text.isEmpty) {
                          next.remove(entry.key);
                        } else {
                          next[entry.key] = text;
                        }
                        onChanged(next);
                      },
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _DateInput extends StatefulWidget {
  const _DateInput({
    required this.label,
    required this.value,
    required this.error,
    required this.onChanged,
  });
  final String label, value;
  final String? error;
  final ValueChanged<String> onChanged;
  @override
  State<_DateInput> createState() => _DateInputState();
}

class _DateInputState extends State<_DateInput> {
  late final controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(_DateInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (controller.text != widget.value) controller.text = widget.value;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    FocusScope.of(context).unfocus();
    final day = await showDatePicker(
      context: context,
      initialDate: LedgerDateRange.parse(widget.value) ?? DateTime.now(),
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: widget.label == 'De' ? 'Data inicial' : 'Data final',
      cancelText: 'Cancelar',
      confirmText: 'Selecionar',
      builder: (context, child) => Localizations.override(
        context: context,
        locale: const Locale('pt', 'BR'),
        delegates: GlobalMaterialLocalizations.delegates,
        child: child,
      ),
    );
    if (mounted && day != null) widget.onChanged(LedgerDateRange.format(day));
  }

  @override
  Widget build(BuildContext context) => CntFieldWell(
    label: widget.label,
    errorText: widget.error,
    child: TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        TextInputFormatter.withFunction((old, value) {
          if (!RegExp(r'^\d{3,8}$').hasMatch(value.text.replaceAll('/', '')) ||
              value.selection.extentOffset != value.text.length ||
              old.text.startsWith(value.text) ||
              value.text.endsWith('/')) {
            return value;
          }
          final digits = value.text.replaceAll('/', '');
          final text =
              '${digits.substring(0, 2)}/${digits.substring(2, digits.length < 4 ? digits.length : 4)}${digits.length > 4 ? '/${digits.substring(4)}' : ''}';
          return TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          );
        }),
      ],
      onChanged: widget.onChanged,
      decoration: CntFieldWell.innerDecoration(
        context,
        hintText: 'DD/MM/AAAA',
        suffixIcon: IconButton(
          tooltip: widget.label == 'De'
              ? 'Escolher data inicial'
              : 'Escolher data final',
          icon: const Icon(LucideIcons.calendar, size: 18),
          onPressed: pick,
        ),
      ),
    ),
  );
}
