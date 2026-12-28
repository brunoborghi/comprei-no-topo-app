import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_moment.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/cnt_app.dart';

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

  testWidgets('o primeiro registro é festejado uma vez, depois do aviso', (
    tester,
  ) async {
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    final DevicePreferences store = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final buzz = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') buzz.add(call.arguments);
        return null;
      },
    );
    late BuildContext inner;
    await tester.pumpWidget(
      cntApp(
        Builder(
          builder: (context) {
            inner = context;
            return const SizedBox(height: 10);
          },
        ),
        privacy: privacy,
      ),
    );
    Future<bool> record(PortfolioSnapshot before, {bool undo = false}) async {
      var undone = false;
      announceRecord(
        inner,
        ScaffoldMessenger.of(inner),
        state(TransactionType.compra).copyWith(undoSnapshot: before),
        masked: false,
        preferences: store,
        onUndo: () => undone = true,
      );
      await tester.pumpAndSettle();
      // O destaque espera: "Desfazer" continua à mão.
      expect(find.byType(CntMoment), findsNothing);
      expect(find.text('Desfazer'), findsOneWidget);
      if (undo) {
        await tester.tap(find.text('Desfazer'));
      } else {
        await tester.pump(const Duration(seconds: 8));
      }
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(undone, undo);
      final shown = find.byType(CntMoment).evaluate().isNotEmpty;
      await tester.pump(CntMoment.duration);
      await tester.pumpAndSettle();
      return shown;
    }

    final later = state(TransactionType.compra).snapshot;
    expect(await record(later), isFalse);
    expect(await record(const PortfolioSnapshot(), undo: true), isFalse);
    expect(await record(const PortfolioSnapshot()), isTrue);
    expect(await record(const PortfolioSnapshot()), isFalse);
    // O toque em "Desfazer" vibra à parte, em `light`.
    expect(
      buzz.where((level) => level == 'HapticFeedbackType.mediumImpact'),
      hasLength(4),
    );
  });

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
