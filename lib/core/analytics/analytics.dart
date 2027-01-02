import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_screens.g.dart';

/// A medição de produto. Nenhum método lança nem faz a interface esperar.
///
/// Os tipos vêm do catálogo: nome escrito à mão não compila.
abstract interface class Analytics {
  /// Evento com [CntEvent.mark] é interno e não sai.
  void log(CntEvent event);

  /// A tela em uso. Com [unavailable], a rota está fechada pelo administrador.
  void screen(
    CntScreen screen, {
    String? tab,
    String? ticker,
    AssetClassTag? assetClass,
    bool unavailable = false,
  });

  /// Nulo apaga a propriedade.
  void userProperty(CntUserProperty property, String? value);

  /// O UID da conta. Nulo apaga a identidade.
  Future<void> identify(String? userId);

  /// Desligar vale já para o próximo [log], sem esperar o SDK.
  Future<void> setEnabled(bool enabled);
}
