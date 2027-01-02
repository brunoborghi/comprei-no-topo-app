import 'package:comprei_no_topo_app/core/analytics/analytics.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_screens.g.dart';

/// Não mede. É a implementação de todo build sem `ANALYTICS=on`.
final class NoopAnalytics implements Analytics {
  const NoopAnalytics();

  @override
  void log(CntEvent event) {}

  @override
  void screen(
    CntScreen screen, {
    String? tab,
    String? ticker,
    AssetClassTag? assetClass,
    bool unavailable = false,
  }) {}

  @override
  void userProperty(CntUserProperty property, String? value) {}

  @override
  Future<void> identify(String? userId) async {}

  @override
  Future<void> setEnabled(bool enabled) async {}
}
