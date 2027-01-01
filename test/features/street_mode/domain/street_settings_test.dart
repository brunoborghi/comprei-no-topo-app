import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../street_fixture.dart';

void main() {
  final at = DateTime.utc(2027, 1, 1, 12);
  final request = StreetRequest.disable(at: at);

  test('o pedido espera 1 hora, vale 24 horas e vence', () {
    for (final (age, phase) in [
      (const Duration(minutes: 10), StreetRequestPhase.waiting),
      (const Duration(minutes: 59, seconds: 59), StreetRequestPhase.waiting),
      (const Duration(hours: 1), StreetRequestPhase.ready),
      (const Duration(hours: 24, minutes: 59), StreetRequestPhase.ready),
      (const Duration(hours: 25), StreetRequestPhase.expired),
    ]) {
      expect(request.phaseAt(at.add(age)), phase, reason: '$age');
    }
  });

  test('a contagem para em zero', () {
    expect(
      request.remainingAt(at.add(const Duration(minutes: 10))),
      const Duration(minutes: 50),
    );
    expect(
      request.remainingAt(at.add(const Duration(hours: 2))),
      Duration.zero,
    );
  });

  test('o pedido aplicado à conta', () {
    final disabled = account(pending: request).confirmed('novo');
    expect(disabled.settings.enabled, isFalse);
    expect(disabled.settings.pending, isNull);

    final added = account(
      pending: StreetRequest.network(at: at, mark: awayMark, label: 'Trabalho'),
    ).confirmed('novo');
    expect(added.networks.last.label, 'Trabalho');
    expect(added.networks.last.points, [awayMark.pointHash]);
    expect(added.settings.pending, isNull);

    final point = account(
      pending: StreetRequest.network(
        at: at,
        mark: awayMark,
        label: 'Casa',
        networkId: 'casa',
      ),
    ).confirmed('novo');
    expect(point.networks.single.points, [
      homeMark.pointHash,
      awayMark.pointHash,
    ]);
  });
}
