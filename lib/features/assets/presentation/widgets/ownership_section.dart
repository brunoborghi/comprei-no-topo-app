import 'package:material_ui/material_ui.dart';

/// O encaixe da seção "Controle" na aba Fundamentos do Raio-X, depois dos
/// resultados. O Raio-X só o chama para ação da B3. Nulo, não ocupa espaço.
///
/// Vazio até a Onda 2 de `brapi-acompanhamento`, dona deste arquivo.
Widget? ownershipSlot(String ticker) => null;

/// Envolve as abas do Raio-X, para a leitura viver com a tela, e não com a aba.
/// [ticker] é nulo fora de ação da B3.
Widget ownershipScope({required String? ticker, required Widget child}) =>
    child;
