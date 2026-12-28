import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('o mês fecha no último dia ou onde o relatório parou', () {
    expect(WealthHistory.closing('2026-02', null), DateTime(2026, 2, 28));
    expect(
      WealthHistory.closing('2026-12', '2026-12-18'),
      DateTime(2026, 12, 18),
    );
    expect(
      WealthHistory.closing('2026-11', '2026-12-18'),
      DateTime(2026, 11, 30),
    );
    expect(WealthHistory.closing('nov/26', null), isNull);
  });

  test('ativo sem série no relatório não inventa histórico', () {
    expect(WealthHistory.position(null, 'VALE3'), isEmpty);
  });
}
