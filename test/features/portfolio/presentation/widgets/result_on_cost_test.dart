import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  PortfolioAssetEntity asset(String name, double? price, double? cost) =>
      PortfolioAssetEntity(
        id: name,
        ownerId: 'test',
        ticker: name,
        name: name,
        assetClass: AssetClass.acoesBr,
        sector: 'Geral',
        currency: CurrencyCode.brl,
        quantity: 1,
        avgPrice: cost ?? 0,
        currentPrice: price ?? 0,
        fxRate: 1,
        balanceBrl: price ?? 0,
        investedBrl: cost ?? 0,
        pricing: {'valueBrl': price, 'costBrl': cost},
        createdAt: DateTime.utc(2025),
        updatedAt: DateTime.utc(2025),
      );

  final gaps = [asset('A', null, 800), asset('B', 1000, null)];
  for (final width in [360.0, 1440.0]) {
    testWidgets(
      'Resultado parcial usa somente pares de valor e custo · $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 900);
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final privacy = PrivacyCubit(
          SharedDevicePreferences(await SharedPreferences.getInstance()),
        );
        addTearDown(privacy.close);
        Future<void> render(List<PortfolioAssetEntity> assets) async {
          final summary = const PortfolioValuationService().computeSummary(
            PortfolioSnapshot(assets: assets),
          );
          await tester.pumpWidget(
            BlocProvider.value(
              value: privacy,
              child: MaterialApp(
                theme: CntTheme.dark(),
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: ExecutiveKpiStrip(
                      summary: summary,
                      assetCount: assets.length,
                      partial: true,
                      columns: width < 600 ? 2 : 4,
                    ),
                  ),
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull);
        }

        await render(gaps);
        expect(
          find.text('Sem ativos com valor e custo disponíveis'),
          findsOneWidget,
        );
        await render([...gaps, asset('C', 30, 0)]);
        expect(find.textContaining('Sem base percentual'), findsOneWidget);
        await render([...gaps, asset('C', 70, 100), asset('D', 110, 100)]);
        expect(find.textContaining('Parcial · 2 de 4 ativos'), findsOneWidget);
        expect(find.textContaining('-10,00%'), findsOneWidget);
        expect(find.textContaining('20,00'), findsOneWidget);
        await privacy.setMasked(true);
        await tester.pump();
        expect(find.textContaining('-10,00%'), findsNothing);
        expect(find.textContaining('20,00'), findsNothing);
      },
    );
  }
}
