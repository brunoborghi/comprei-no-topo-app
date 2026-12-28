import 'package:flutter/widgets.dart';

/// "Mostrar leitura dos gráficos", em Conta. Sem ele na árvore, vale o padrão:
/// a frase fica só no leitor de tela.
class CntReadings extends InheritedWidget {
  const CntReadings({super.key, required this.shown, required super.child});

  final bool shown;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CntReadings>()?.shown ?? false;

  @override
  bool updateShouldNotify(CntReadings oldWidget) => shown != oldWidget.shown;
}
