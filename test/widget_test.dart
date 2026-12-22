import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppDestination defines 9 investor sections + 1 admin-only section across 4 groups', () {
    expect(AppDestination.values.length, 10);
    expect(AppDestination.values.where((d) => !d.adminOnly).length, 9);
    expect(AppNavGroup.values.length, 4);
    expect(AppDestination.mobilePrimary, [
      AppDestination.visaoGeral,
      AppDestination.ativos,
      AppDestination.proventos,
      AppDestination.mercado,
    ]);
    expect(AppDestination.mobileOverflow.contains(AppDestination.explorar), isTrue);
    expect(AppDestination.mobileOverflow.length, 5);
    expect(AppDestination.mobileOverflowFor(isAdmin: true).length, 6);
  });
}
