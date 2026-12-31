import 'package:material_ui/material_ui.dart';

/// O encaixe das opções na aba Técnica do Raio-X, depois do preço. O Raio-X só o
/// chama para ação e ETF da B3. Nulo, não ocupa espaço. O espaço acima é da
/// própria seção: um ativo sem opções não mostra nada.
///
/// Vazio até a Onda 4 de `brapi-acompanhamento`, dona deste arquivo.
Widget? optionsSlot(String ticker) => null;

/// Envolve as abas do Raio-X, para a leitura viver com a tela, e não com a aba.
/// [ticker] é nulo onde não há opções a consultar.
Widget optionsScope({required String? ticker, required Widget child}) => child;
