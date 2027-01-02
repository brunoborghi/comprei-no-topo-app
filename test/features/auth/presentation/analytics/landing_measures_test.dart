import 'package:comprei_no_topo_app/core/analytics/recording_analytics.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_action.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_measures.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late RecordingAnalytics analytics;

  void act(LandingAction action) {
    final event = landingEvent(action);
    if (event != null) analytics.log(event);
  }

  setUp(() => analytics = RecordingAnalytics());

  test('cada ação da entrada vira o evento do catálogo', () {
    act(const LandingStopSeen(LandingStop.novoTopo));
    act(const LandingStopChosen(LandingStop.chegada));
    act(const LandingSignInStarted(LandingSignInSource.guide));
    act(const LandingTourStarted());
    act(
      const LandingFeatureOpened(
        LandingFeature.visaoGeral,
        LandingFeatureOrigin.guide,
      ),
    );

    expect(
      [for (final event in analytics.events) event.name],
      [
        'landing_stop_view',
        'landing_stop_jump',
        'landing_sign_in_start',
        'landing_tour_start',
        'surface_open',
      ],
    );
    expect(
      [for (final event in analytics.events) event.params],
      [
        {'stop': 'novo-topo'},
        {'stop': 'chegada'},
        {'source': 'index'},
        <String, Object>{},
        {
          'surface': 'landing_feature',
          'area': 'entrada',
          'feature': 'visao-geral',
          'source': 'index',
        },
      ],
    );
  });

  test('toda parada, área e origem tem evento, sem identidade', () {
    for (final stop in LandingStop.values) {
      act(LandingStopSeen(stop));
      act(LandingStopChosen(stop));
    }
    for (final source in LandingSignInSource.values) {
      act(LandingSignInStarted(source));
    }
    for (final feature in LandingFeature.values) {
      for (final origin in LandingFeatureOrigin.values) {
        act(LandingFeatureOpened(feature, origin));
      }
    }

    expect(
      analytics.sent,
      hasLength(
        LandingStop.values.length * 2 +
            LandingSignInSource.values.length +
            LandingFeature.values.length * LandingFeatureOrigin.values.length,
      ),
    );
    expect(analytics.sent.every((item) => item.userId == null), isTrue);
  });

  test('com a medição desligada, nada sai', () {
    analytics.enabled = false;
    act(const LandingTourStarted());
    act(const LandingSignInStarted(LandingSignInSource.header));
    expect(analytics.sent, isEmpty);
  });
}
