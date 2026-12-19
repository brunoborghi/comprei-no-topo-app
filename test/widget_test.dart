import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppDestination defines 9 sections across 3 semantic groups', () {
    expect(AppDestination.values.length, 9);
    expect(AppNavGroup.values.length, 3);
    expect(AppDestination.mobilePrimary.length, 4);
    expect(AppDestination.mobileOverflow.length, 5);
  });
}
