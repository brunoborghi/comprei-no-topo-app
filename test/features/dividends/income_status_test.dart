import 'package:comprei_no_topo_app/features/dividends/domain/services/income_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recebido é o que já caiu na conta', () {
    for (final status in [
      'Pago', 'recebido', ' Confirmado ', 'PAID', 'confirmed', //
    ]) {
      expect(isReceivedIncome(status), isTrue, reason: status);
    }
    for (final status in ['A Receber', 'Cancelado', 'Previsto', '']) {
      expect(isReceivedIncome(status), isFalse, reason: status);
    }
  });
}
