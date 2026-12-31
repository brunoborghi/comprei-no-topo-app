import 'package:material_ui/material_ui.dart';

/// O encaixe da seção de fundo imobiliário no Raio-X, logo depois de "Valuation".
/// O Raio-X só o chama quando a classe é FII. Nulo, não ocupa espaço.
///
/// Da Onda 2 de `openspec/changes/brapi-fundamentos`: quem a preenche não precisa
/// mexer nos arquivos `security_raiox_pane*.dart`.
Widget? fiiInsightSlot(String ticker) => null;

/// Envolve as abas do Raio-X. O que a Onda 2 criar aqui, como o bloco da leitura,
/// vive com a tela, e a volta a uma aba não busca tudo de novo. [ticker] é nulo
/// fora de FII.
Widget fiiInsightScope({required String? ticker, required Widget child}) =>
    child;
