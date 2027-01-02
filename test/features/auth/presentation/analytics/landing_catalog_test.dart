import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_action.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:flutter_test/flutter_test.dart';

/// O catálogo de medição lista os valores da entrada. Parada, área ou origem
/// nova na entrada entra também em `analytics-events.json`.
void main() {
  test('as paradas da entrada são as do catálogo', () {
    expect(LandingStop.values.map((stop) => stop.id), [
      for (final tag in StopTag.values) tag.id,
    ]);
  });

  test('as áreas da entrada são as do catálogo', () {
    expect(LandingFeature.values.map((feature) => feature.id), [
      for (final tag in SurfaceOpenFeature.values) tag.id,
    ]);
  });

  test('as origens do acesso e do painel são as do catálogo', () {
    expect(LandingSignInSource.values.map((source) => source.id), [
      for (final tag in LandingSignInStartSource.values) tag.id,
    ]);
    expect(LandingFeatureOrigin.values.map((origin) => origin.id), [
      for (final tag in SurfaceOpenSource.values) tag.id,
    ]);
  });
}
