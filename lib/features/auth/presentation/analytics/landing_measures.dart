import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_screens.g.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_action.dart';

/// O evento de medição de cada ação da entrada. Puro: quem envia é o app.
///
/// Nulo quando o catálogo não conhece a parada ou a área. Um teste prende as
/// listas da entrada às do catálogo, então isso não acontece em uso.
CntEvent? landingEvent(LandingAction action) => switch (action) {
  LandingStopSeen(:final stop) => switch (_stop(stop.id)) {
    final tag? => CntEvents.landingStopView(stop: tag),
    null => null,
  },
  LandingStopChosen(:final stop) => switch (_stop(stop.id)) {
    final tag? => CntEvents.landingStopJump(stop: tag),
    null => null,
  },
  LandingSignInStarted(:final source) => CntEvents.landingSignInStart(
    source: switch (source) {
      LandingSignInSource.header => LandingSignInStartSource.header,
      LandingSignInSource.arrival => LandingSignInStartSource.arrival,
      LandingSignInSource.guide => LandingSignInStartSource.vIndex,
    },
  ),
  LandingTourStarted() => CntEvents.landingTourStart(),
  LandingFeatureOpened(:final feature, :final origin) => switch (_feature(
    feature.id,
  )) {
    final tag? => CntEvents.surfaceOpen(
      surface: CntSurface.landingFeature,
      area: CntScreen.entrada,
      feature: tag,
      source: switch (origin) {
        LandingFeatureOrigin.stop => SurfaceOpenSource.stop,
        LandingFeatureOrigin.guide => SurfaceOpenSource.vIndex,
      },
    ),
    null => null,
  },
};

StopTag? _stop(String id) {
  for (final tag in StopTag.values) {
    if (tag.id == id) return tag;
  }
  return null;
}

SurfaceOpenFeature? _feature(String id) {
  for (final tag in SurfaceOpenFeature.values) {
    if (tag.id == id) return tag;
  }
  return null;
}
