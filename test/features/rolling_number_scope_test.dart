import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_indices_and_news_row.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cnt_app.dart';

/// Tarefa 9.1: enquanto os algarismos rolam, só o número é refeito.
void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  bool isNumber(Element element) =>
      element.widget.runtimeType.toString() == '_RollingText';
  bool insideNumber(Element element) {
    var inside = isNumber(element);
    element.visitAncestorElements((parent) {
      inside = inside || isNumber(parent);
      return !inside;
    });
    return inside;
  }

  Future<void> rolls(
    WidgetTester tester,
    Widget Function(double factor) build,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget app(double factor) => cntApp(
      build(factor),
      privacy: privacy,
      width: 1100,
      screen: const Size(1200, 1600),
    );
    await tester.pumpWidget(app(1));
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(1.0137));

    final during = <Type>[], others = <Type>[];
    var stopped = false;
    debugOnRebuildDirtyWidget = (element, _) {
      if (!stopped) during.add(element.widget.runtimeType);
      if (!insideNumber(element)) others.add(element.widget.runtimeType);
    };
    try {
      await tester.pump();
      await tester.pump(CntMotion.regular.instant);
      expect(tester.binding.hasScheduledFrame, isTrue, reason: 'não rolou');
      expect(during, isEmpty, reason: 'a rolagem é só pintura');
      stopped = true;
      await tester.pumpAndSettle();
    } finally {
      debugOnRebuildDirtyWidget = null;
    }
    expect(others, isEmpty);
    expect(tester.takeException(), isNull);
  }

  testWidgets('Patrimônio', (tester) async {
    PortfolioSummaryEntity summary(double balance) => PortfolioSummaryEntity(
      totalBalanceBrl: balance,
      totalInvestedBrl: 90000,
      totalProfitBrl: 10000,
      totalProfitPct: 11.1,
      weightedDy12mPct: 6,
      projectedAnnualDividendsBrl: 6000,
      top3ConcentrationPct: 60,
      allocations: const [],
      topGainers: const [],
      topLosers: const [],
      topPositions: const [],
    );
    await rolls(
      tester,
      (factor) =>
          ExecutiveKpiStrip(summary: summary(100000 * factor), assetCount: 7),
    );
  });

  testWidgets('Cotação', (tester) async {
    await rolls(
      tester,
      (factor) => Column(
        children: [
          const Text('PETR4'),
          CntAmount(38.42 * factor, masked: false, rolling: true),
          CntRollingNumber(38.42 * factor, format: CntFormat.brl),
        ],
      ),
    );
  });

  testWidgets('Cartões de índice', (tester) async {
    await rolls(
      tester,
      (factor) => MarketIndicesAndNewsRow(
        isWide: true,
        liveQuotes: {
          '^BVSP': LiveQuoteEntity(
            ticker: '^BVSP',
            currency: 'BRL',
            source: 'teste',
            price: 128450 * factor,
            changePct: 1,
            updatedAt: DateTime.utc(2026, 12, 28),
          ),
        },
        news: const [],
        focusIndicators: const [],
      ),
    );
  });
}
