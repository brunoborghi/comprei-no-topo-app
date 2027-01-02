import 'package:comprei_no_topo_app/core/analytics/analytics_buckets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a contagem vira faixa nas bordas de cada uma', () {
    final found = {
      for (final count in [-1, 0, 1, 2, 5, 6, 20, 21, 37, 100, 101, 9000])
        count: countBucket(count).id,
    };
    expect(found, {
      -1: '0',
      0: '0',
      1: '1',
      2: '2-5',
      5: '2-5',
      6: '6-20',
      20: '6-20',
      21: '21-100',
      37: '21-100',
      100: '21-100',
      101: '101+',
      9000: '101+',
    });
  });
}
