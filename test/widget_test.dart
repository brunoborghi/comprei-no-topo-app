import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'AppDestination defines 12 investor sections and a restricted admin area',
    () {
      expect(AppDestination.values.length, 13);
      expect(AppDestination.values.where((d) => !d.adminOnly).length, 12);
      expect(AppDestination.extrato.path, '/extrato');
      expect(AppDestination.proventos.label, 'Proventos');
      expect(AppDestination.mobileOverflow, contains(AppDestination.extrato));
      expect(AppNavGroup.values.length, 4);
      expect(AppDestination.mobilePrimary, [
        AppDestination.visaoGeral,
        AppDestination.ativos,
        AppDestination.proventos,
        AppDestination.mercado,
      ]);
      expect(
        AppDestination.mobileOverflow.contains(AppDestination.explorar),
        isTrue,
      );
      expect(
        AppDestination.mobileOverflow,
        contains(AppDestination.pendencias),
      );
      expect(AppDestination.mobileOverflow.length, 8);
      expect(AppDestination.mobileOverflowFor(isAdmin: true).length, 9);
    },
  );
}
