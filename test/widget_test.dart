import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'AppDestination defines 13 investor sections and a restricted admin area',
    () {
      expect(AppDestination.values.length, 14);
      expect(AppDestination.values.where((d) => !d.adminOnly).length, 13);
      expect(AppDestination.bussola.path, '/bussola');
      expect(AppDestination.bussola.index, AppDestination.visaoGeral.index + 1);
      expect(AppDestination.mobileOverflow.first, AppDestination.bussola);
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
      expect(AppDestination.mobileOverflow.length, 9);
      expect(AppDestination.mobileOverflowFor(isAdmin: true).length, 10);
    },
  );
}
