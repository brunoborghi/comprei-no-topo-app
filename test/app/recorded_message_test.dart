import 'package:comprei_no_topo_app/app/app.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PortfolioState state(TransactionType type) => PortfolioState(
    undoTransactionId: 'tx',
    snapshot: PortfolioSnapshot(
      transactions: [
        PortfolioTransactionEntity(
          id: 'tx',
          ownerId: 'u',
          date: '2026-12-28',
          group: type.defaultGroup,
          type: type,
          assetClass: AssetClass.acoesBr,
          ticker: 'PETR4',
          quantity: 10,
          totalBrl: 369,
          feesBrl: 0,
          status: 'confirmed',
          notes: '',
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      ],
    ),
  );

  test(
    'o aviso do registro diz o que entrou e respeita os valores ocultos',
    () {
      expect(
        recordedMessage(state(TransactionType.compra), masked: false),
        'Compra de 10 PETR4 registrada.',
      );
      expect(
        recordedMessage(state(TransactionType.venda), masked: true),
        'Venda de PETR4 registrada.',
      );
      expect(
        recordedMessage(state(TransactionType.jcp), masked: false),
        'Movimentação em PETR4 registrada.',
      );
      expect(
        recordedMessage(const PortfolioState(), masked: false),
        'Movimentação registrada.',
      );
    },
  );
}
