import 'package:material_ui/material_ui.dart';

/// Exposes root overlays to embedded web views inside nested branch navigators.
class ShellOverlayScope extends InheritedWidget {
  const ShellOverlayScope({
    super.key,
    required super.child,
    required this.covered,
  });
  final bool covered;
  static bool coveredOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ShellOverlayScope>()
          ?.covered ??
      false;
  @override
  bool updateShouldNotify(ShellOverlayScope oldWidget) =>
      covered != oldWidget.covered;
}
