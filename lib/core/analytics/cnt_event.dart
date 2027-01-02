import 'package:comprei_no_topo_app/core/analytics/cnt_screens.g.dart';
import 'package:equatable/equatable.dart';

part 'cnt_events.g.dart';

/// Um evento de medição. Só [CntEvents], gerado do catálogo, cria um: evento fora
/// de `openspec/contracts/analytics-events.json` não compila.
final class CntEvent extends Equatable {
  const CntEvent._(this.name, this.params) : mark = null;
  const CntEvent._mark(String this.mark) : name = '', params = const {};

  final String name;

  /// Texto ou inteiro, as formas que o GA4 aceita.
  final Map<String, Object> params;

  /// A chave de uma marca de tempo. Com ela, o evento é interno e não é enviado.
  final String? mark;

  @override
  List<Object?> get props => [name, params, mark];
}

/// O que sai num `screen_view`: o nome da tela e os parâmetros do catálogo.
final class CntScreenHit extends Equatable {
  const CntScreenHit._(this.name, this.params);

  /// Aba fora do catálogo e texto sem forma de ticker não entram.
  factory CntScreenHit(
    CntScreen screen, {
    String? tab,
    String? ticker,
    AssetClassTag? assetClass,
    bool unavailable = false,
  }) {
    final known = !unavailable && screen.tabs.contains(tab) ? tab : null;
    return CntScreenHit._(
      unavailable ? screen.unavailable : screen.named(known),
      {
        CntScreenView.area: screen.id,
        CntScreenView.tab: ?known,
        CntScreenView.ticker: ?_ticker(ticker),
        CntScreenView.assetClass: ?assetClass?.id,
      },
    );
  }

  final String name;
  final Map<String, Object> params;

  @override
  List<Object?> get props => [name, params];
}
