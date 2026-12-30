import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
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
  final calendar = DatePickerDialog(
    firstDate: first,
    lastDate: last,
    initialDate: day.isBefore(first)
        ? first
        : day.isAfter(last)
        ? last
        : day,
    initialEntryMode: initialEntryMode,
    helpText: helpText,
    cancelText: 'Cancelar',
    confirmText: confirmText,
    fieldLabelText: 'Data',
    fieldHintText: 'DD/MM/AAAA',
    errorFormatText: 'Use DD/MM/AAAA.',
    errorInvalidText: 'Data fora do período permitido.',
  );
  return showCntDialog<DateTime>(
    context: context,
    useRootNavigator: useRootNavigator,
    // Nested navigators and Widgetbook may use the default English delegates.
    builder: (context) => Localizations.override(
      context: context,
      locale: const Locale('pt', 'BR'),
      delegates: GlobalMaterialLocalizations.delegates,
      child: _CalendarMotion(child: calendar),
    ),
  );
}

/// O calendário do Material não lê a preferência de movimento do app.
class _CalendarMotion extends StatelessWidget {
  const _CalendarMotion({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = DatePickerTheme.of(context);
    final CntMotion(:instant) = CntMotion.of(context);
    return DatePickerTheme(
      data: theme.copyWith(
        cancelButtonStyle: theme.cancelButtonStyle?.copyWith(
          animationDuration: instant,
        ),
        confirmButtonStyle: theme.confirmButtonStyle?.copyWith(
          animationDuration: instant,
        ),
      ),
      child: ScrollConfiguration(
        behavior: MediaQuery.disableAnimationsOf(context)
            ? const _StillMonths()
            : ScrollConfiguration.of(context),
        child: child,
      ),
    );
  }
}

class _StillMonths extends MaterialScrollBehavior {
  const _StillMonths();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      _StillMonthsPhysics(parent: super.getScrollPhysics(context));
}

/// Os meses passam numa rolagem de lado, com duração fixa no Material. Uma
/// rolagem animada até um ponto dentro da tolerância vira um salto: aqui todo
/// ponto está dentro dela. A lista de anos rola na vertical e não muda.
class _StillMonthsPhysics extends ScrollPhysics {
  const _StillMonthsPhysics({super.parent});

  @override
  _StillMonthsPhysics applyTo(ScrollPhysics? ancestor) =>
      _StillMonthsPhysics(parent: buildParent(ancestor));

  @override
  Tolerance toleranceFor(ScrollMetrics metrics) {
    final tolerance = super.toleranceFor(metrics);
    return metrics.axis == Axis.vertical
        ? tolerance
        : Tolerance(
            distance: double.infinity,
            time: tolerance.time,
            velocity: tolerance.velocity,
          );
  }
}
