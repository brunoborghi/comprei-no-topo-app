import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';

/// O que o bloco da tese e o do balanço dizem quando a API recusa o pedido. O
/// teto do dia não é falha: pedir de novo hoje não adianta.
InsightAi assetAiAfter(Failure failure) => InsightAi(
  status: switch (failure) {
    InsightFailure(refusal: InsightRefusal.dailyLimit) =>
      InsightAiStatus.dailyLimit,
    _ => InsightAiStatus.failed,
  },
);

/// A sessão do pedido acabou, ou quem pediu saiu.
bool isCancelled(Failure failure) => failure.code == 'cancelled';
