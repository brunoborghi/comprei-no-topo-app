import 'package:material_ui/material_ui.dart';

/// Controles globais do catálogo que não cabem em [MediaQuery]. `CatalogScope`
/// os lê e aplica nos cubits locais.
class CatalogSettings extends InheritedWidget {
  const CatalogSettings({
    super.key,
    this.compact = false,
    this.masked = false,
    required super.child,
  });

  final bool compact, masked;

  static CatalogSettings? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CatalogSettings>();

  @override
  bool updateShouldNotify(CatalogSettings oldWidget) =>
      compact != oldWidget.compact || masked != oldWidget.masked;
}
