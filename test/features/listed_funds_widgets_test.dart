import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_correlation_matrix.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_screener.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/registro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../support/cnt_app.dart';

void main() {
  testWidgets('o registro oferece a classe e continua sem Previdência', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1280, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    late BuildContext page;
    await tester.pumpWidget(
      InheritedProvider.value(
        value: privacy,
        child: RegistroFixture(
          read: RegistroRead.ready,
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  page = context;
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        ),
      ),
    );
    unawaited(RegistroLayer.values.first.open(page));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    Finder field() => find.byWidgetPredicate(
      (w) => w is CntSelectField<AssetClass> && w.label == 'Classe',
    );
    CntSelectField<AssetClass> select() => tester.widget(field());
    expect(select().options[AssetClass.fundosListados], 'Fundos Listados');
    expect(
      select().options.keys,
      isNot(contains(AssetClass.previdenciaOutros)),
    );
    select().onChanged!(AssetClass.fundosListados);
    await tester.pump();
    expect(select().value, AssetClass.fundosListados);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Explorar tem filtro próprio para a classe', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final search = TextEditingController();
    addTearDown(search.dispose);
    CatalogRequested? asked;
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ExploreScreener(
              list: const ExploreList(status: ExploreStatus.ready),
              controller: search,
              onRequest: (event) => asked = event,
              compared: const [],
              onCompare: (_) {},
              onChart: (_) {},
              onAlert: (_) {},
              onRecord: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fundos Listados'));
    await tester.pumpAndSettle();
    expect(asked?.criteria?.assetClass, AssetClass.fundosListados);
    expect(asked?.criteria?.market, ScreenerMarket.fundosListados);
  });

  for (final width in [360.0, 720.0, 1200.0]) {
    for (final layout in CntCorrelationLayout.values) {
      testWidgets('a correlação aceita todas as classes · $width · $layout', (
        tester,
      ) async {
        tester.view
          ..physicalSize = Size(width, 4000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final labels = [for (final cls in AssetClass.values) cls.label];
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: CntCorrelationMatrix(
                  labels: labels,
                  layout: layout,
                  matrix: [
                    for (final _ in labels) [for (final _ in labels) .3],
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
