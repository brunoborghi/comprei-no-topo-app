import 'package:comprei_no_topo_app/widgetbook/catalog_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';

/// Controles globais do catálogo. Tema e largura usam os addons do Widgetbook.
List<WidgetbookAddon<Object?>> catalogSettingsAddons() => [
  _ChoiceAddon<bool>(
    name: 'Densidade',
    options: const {false: 'Normal', true: 'Compacta'},
    wrap: (context, compact, child) => CatalogSettings(
      compact: compact,
      masked: CatalogSettings.maybeOf(context)?.masked ?? false,
      child: child,
    ),
  ),
  _ChoiceAddon<double>(
    name: 'Escala do texto',
    options: {1: '100', 1.3: '130', 2: '200'},
    wrap: (context, scale, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child,
    ),
  ),
  _ChoiceAddon<bool>(
    name: 'Valores ocultos',
    options: const {false: 'Não', true: 'Sim'},
    wrap: (context, masked, child) => CatalogSettings(
      compact: CatalogSettings.maybeOf(context)?.compact ?? false,
      masked: masked,
      child: child,
    ),
  ),
  _ChoiceAddon<bool>(
    name: 'Movimento reduzido',
    options: const {false: 'Não', true: 'Sim'},
    wrap: (context, reduced, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: reduced || MediaQuery.disableAnimationsOf(context),
      ),
      child: child,
    ),
  ),
];

/// Uma escolha por addon: o Widgetbook só mostra o nome do addon, e não o de
/// cada campo.
class _ChoiceAddon<T extends Object> extends WidgetbookAddon<T> {
  _ChoiceAddon({
    required super.name,
    required this.options,
    required this.wrap,
  });

  /// A primeira opção é a inicial.
  final Map<T, String> options;
  final Widget Function(BuildContext context, T value, Widget child) wrap;

  @override
  List<Field> get fields => [
    ObjectSegmentedField<T>(
      name: 'valor',
      values: options.keys.toList(),
      initialValue: options.keys.first,
      labelBuilder: (value) => options[value]!,
    ),
  ];

  @override
  T valueFromQueryGroup(Map<String, String> group) =>
      valueOf<T>('valor', group) ?? options.keys.first;

  @override
  Widget buildUseCase(BuildContext context, Widget child, T setting) =>
      Builder(builder: (context) => wrap(context, setting, child));
}
