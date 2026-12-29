import 'package:material_ui/material_ui.dart';

/// Uma tela do app no catálogo, com a página de verdade e dados fictícios. A
/// largura, o tema, a densidade e o tamanho do texto vêm dos controles globais.
class ScreenStory {
  const ScreenStory(this.name, this.states);

  final String name;
  final List<ScreenState> states;
}

/// Um estado: pronto, carregando, vazio, falha, dado antigo, sem conexão ou
/// valores ocultos.
class ScreenState {
  const ScreenState(this.name, this.builder, {this.masked = false});

  final String name;
  final WidgetBuilder builder;
  final bool masked;
}
