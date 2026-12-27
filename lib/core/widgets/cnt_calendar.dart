import 'package:material_ui/material_ui.dart';

/// A calendar day is a local value. Bound the opening month without silently
/// changing a stale value in the form when the user cancels.
Future<DateTime?> showCntCalendar({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  required String helpText,
  String confirmText = 'Selecionar',
  bool useRootNavigator = true,
  DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
}) {
  final first = DateUtils.dateOnly(firstDate);
  final last = DateUtils.dateOnly(lastDate);
  final day = DateUtils.dateOnly(initialDate);
  return showDatePicker(
    context: context,
    firstDate: first,
    lastDate: last,
    initialDate: day.isBefore(first)
        ? first
        : day.isAfter(last)
        ? last
        : day,
    useRootNavigator: useRootNavigator,
    initialEntryMode: initialEntryMode,
    helpText: helpText,
    cancelText: 'Cancelar',
    confirmText: confirmText,
    fieldLabelText: 'Data',
    fieldHintText: 'DD/MM/AAAA',
    errorFormatText: 'Use DD/MM/AAAA.',
    errorInvalidText: 'Data fora do período permitido.',
    // Nested navigators and Widgetbook may use the default English delegates.
    builder: (context, child) => Localizations.override(
      context: context,
      locale: const Locale('pt', 'BR'),
      delegates: GlobalMaterialLocalizations.delegates,
      child: child,
    ),
  );
}
