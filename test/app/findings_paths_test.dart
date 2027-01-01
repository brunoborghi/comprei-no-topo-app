import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_insight_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/proventos_extrato.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cume_widths.dart';

CntInsightSignal _finding(String path, CntInsightArea area) => CntInsightSignal(
  id: path,
  path: path,
  text: path,
  playfulText: path,
  area: area,
);

final _findings = [
  _finding('TAEE11 paga 35% menos', CntInsightArea.income),
  _finding('BBDC4 e ITUB4 andam juntos', CntInsightArea.risk),
];

/// O achado da área entra nos caminhos da página, e os caminhos não passam do
/// máximo.
void main() {
  for (final (name, page, text) in [
    (
      'Proventos',
      Builder(
        builder: proventosExtratoScreens
            .singleWhere((story) => story.name == 'Proventos · Análise')
            .states
            .first
            .builder,
      ),
      'TAEE11 paga 35% menos',
    ),
    ('Risco e metas', const CatalogRiskPage(), 'BBDC4 e ITUB4 andam juntos'),
  ]) {
    testWidgets(name, (tester) async {
      final opened = <CntPathTarget>[];
      Future<void> show(List<CntInsightSignal> findings) async {
        await showCume(
          tester,
          CntPathOpener(
            onOpen: opened.add,
            child: CntInsightSignals(findings: findings, child: page),
          ),
          (width: 1440, scale: 1, dark: true, masked: false),
          height: 5000,
        );
        await tester.pump(const Duration(seconds: 1));
      }

      int links() => find
          .descendant(
            of: find.byType(CntPathList),
            matching: find.byType(CntPressable),
          )
          .evaluate()
          .length;

      await show(const []);
      final before = links();
      expect(find.text(text), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await show(_findings);
      expect(links(), (before + 1).clamp(1, CntPathList.maxPaths));
      await tester.tap(find.text(text));
      expect(opened, [
        const CntPathTarget.destination(AppDestination.bussola, tab: 'achados'),
      ]);
    });
  }

  for (final (exposure, times) in [
    (CatalogExposure.funds, 1),
    (CatalogExposure.none, 0),
  ]) {
    testWidgets('Risco entrega os setores que leu: $times', (tester) async {
      final reports = <CntSectorWeights>[];
      await showCume(
        tester,
        CntInsightSignals(
          findings: const [],
          onSectors: reports.add,
          child: CatalogRiskPage(exposure: exposure),
        ),
        (width: 1440, scale: 1, dark: true, masked: false),
        height: 5000,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(reports, hasLength(times));
      if (times == 0) return;
      expect(
        [
          for (final item in reports.single.sectors)
            (item.name, item.weightPct),
        ],
        [for (final item in catalogFunds.sectors) (item.name, item.weightPct)],
      );
    });
  }
}
