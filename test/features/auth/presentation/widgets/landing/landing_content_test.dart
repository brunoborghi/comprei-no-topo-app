import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('as 16 áreas cobrem o menu, menos a Administração', () {
    expect(LandingFeature.values, hasLength(16));
    expect(
      LandingFeature.values.map((f) => f.destination).nonNulls.toSet(),
      AppDestination.values.toSet()..remove(AppDestination.administracao),
    );
    expect(LandingFeature.values.map((f) => f.id).toSet(), hasLength(16));
  });

  test('a área do menu usa o nome, a descrição e o grupo da navegação', () {
    for (final feature in LandingFeature.values) {
      final destination = feature.destination;
      if (destination == null) {
        expect(feature.group, 'Em todo o app');
        expect(feature.label, isNotEmpty);
        expect(feature.subtitle, isNotEmpty);
        continue;
      }
      expect(feature.label, destination.label);
      expect(feature.subtitle, destination.subtitle);
      expect(feature.group, destination.group.label);
      expect(feature.icon, destination.icon);
    }
  });

  test('uma parada para cada ponto da série, com até três recursos', () {
    expect(LandingStop.values, hasLength(CntPinStory.stops.length));
    for (final stop in LandingStop.values) {
      final ends = stop == LandingStop.partida || stop == LandingStop.chegada;
      expect(
        stop.featuresOn(TargetPlatform.android),
        hasLength(ends ? 0 : 3),
        reason: stop.id,
      );
    }
  });

  test('o widget do Android não é oferecido no iOS', () {
    expect(
      LandingStop.paciencia.featuresOn(TargetPlatform.android).last,
      LandingFeature.widget,
    );
    expect(
      LandingStop.paciencia.featuresOn(TargetPlatform.iOS).last,
      LandingFeature.privacidade,
    );
  });

  test('nenhum texto promete resultado', () {
    final promise = RegExp('garantid|lucro|%', caseSensitive: false);
    for (final stop in LandingStop.values) {
      final copy = stop.copy;
      for (final text in [
        copy.overline,
        copy.title,
        copy.lead ?? '',
        copy.body,
        copy.hint ?? '',
      ]) {
        expect(text, isNot(matches(promise)));
      }
    }
  });
}
