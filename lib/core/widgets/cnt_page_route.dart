import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Página empilhada sobre outra, como o Raio-X no celular. Entra e sai com a
/// transição da plataforma. Com movimento reduzido, troca na hora: o Material
/// só lê a preferência do sistema, e não a do app.
class CntPageRoute<T> extends MaterialPageRoute<T> {
  CntPageRoute({required super.builder});

  bool get _still => MediaQuery.disableAnimationsOf(navigator!.context);

  @override
  Duration get transitionDuration =>
      _still ? CntMotion.reduced.slow : super.transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _still ? CntMotion.reduced.slow : super.reverseTransitionDuration;
}
