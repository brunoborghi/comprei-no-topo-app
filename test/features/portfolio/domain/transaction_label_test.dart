import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

PortfolioTransactionEntity _row(
  TransactionType type, {
  String? externalId,
  TransactionGroup? group,
}) => PortfolioTransactionEntity(
  id: 't1',
  ownerId: 'u1',
  date: '2026-08-01',
  group: group ?? type.defaultGroup,
  type: type,
  ticker: 'PREV-TESTE',
  assetClass: AssetClass.previdenciaOutros,
  quantity: 4,
  totalBrl: 0,
  feesBrl: 0,
  status: 'Confirmado',
  notes: '',
  externalId: externalId,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  test('o ajuste de cotas de uma troca de perfil tem nome próprio', () {
    for (final type in [
      TransactionType.grupamento,
      TransactionType.desdobramento,
    ]) {
      final row = _row(type, externalId: 'plano:123:2026-07:troca');
      expect(row.isProfileSwitch, isTrue);
      expect(row.label, 'Troca de perfil');
    }
  });

  test('um evento de bolsa e as pernas de uma conversão mantêm o nome', () {
    expect(_row(TransactionType.grupamento).label, 'Grupamento');
    expect(
      _row(TransactionType.grupamento, externalId: 'b3:1:troca-de-nome').label,
      'Grupamento',
    );
    expect(
      _row(
        TransactionType.compra,
        group: TransactionGroup.conversao,
        externalId: 'plano:123:2026-07:troca:entrada',
      ).label,
      'Compra',
    );
    expect(
      _row(TransactionType.aporte, externalId: 'plano:123:2026-07:troca').label,
      'Aporte',
    );
  });
}
