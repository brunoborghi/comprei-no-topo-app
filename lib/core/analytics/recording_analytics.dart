import 'package:comprei_no_topo_app/core/analytics/analytics.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_screens.g.dart';

/// Guarda o que sairia, na ordem, com a identidade de cada envio. Para testes e
/// catálogo: desligada, descarta como a implementação de verdade.
final class RecordingAnalytics implements Analytics {
  RecordingAnalytics({this.enabled = true});

  bool enabled;
  String? userId;
  final properties = <CntUserProperty, String>{};
  final sent = <({String? userId, CntEvent event})>[];
  final screens = <({String? userId, CntScreenHit hit})>[];

  List<CntEvent> get events => [for (final item in sent) item.event];

  @override
  void log(CntEvent event) {
    if (!enabled || event.mark != null) return;
    sent.add((userId: userId, event: event));
  }

  @override
  void screen(
    CntScreen screen, {
    String? tab,
    String? ticker,
    AssetClassTag? assetClass,
    bool unavailable = false,
  }) {
    if (!enabled) return;
    screens.add((
      userId: userId,
      hit: CntScreenHit(
        screen,
        tab: tab,
        ticker: ticker,
        assetClass: assetClass,
        unavailable: unavailable,
      ),
    ));
  }

  @override
  void userProperty(CntUserProperty property, String? value) {
    if (value == null) {
      properties.remove(property);
    } else {
      properties[property] = value;
    }
  }

  @override
  Future<void> identify(String? userId) async => this.userId = userId;

  @override
  Future<void> setEnabled(bool enabled) async => this.enabled = enabled;
}
