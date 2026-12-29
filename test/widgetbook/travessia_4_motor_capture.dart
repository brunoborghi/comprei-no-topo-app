// A aba Hábitos e o roteiro do fechamento ligados aos motores, com uma carteira
// de teste. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/travessia_4_motor_capture.dart
import 'package:comprei_no_topo_app/app/journey.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/repositories/tax_report_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_tax_report.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/journey_app.dart';
import '../support/journey_closing_fixture.dart';
import '../support/journey_fixture.dart';
import '../support/journey_income_fixture.dart';
import '../support/journey_tops_fixture.dart';

const _folder =
    '../../openspec/changes/archive/2026-12-29-travessia-4-habitos/evidencias/motor';
const _capture = Key('capture');

class _Portfolio extends Mock implements PortfolioBloc {}

class _Reports extends Mock implements TaxReportRepository {}

/// 71% em ações e 29% em fundos, para metas de 68% e 32%.
PortfolioSnapshot _wallet() {
  final base = journeySnapshot();
  return PortfolioSnapshot(
    revision: 7,
    transactions: base.transactions,
    assets: [
      topsAsset('ITSA4', quantity: 710, price: 10),
      incomeAsset('MXRF11', quantity: 150),
      incomeAsset('KNCR11', quantity: 140, dy: 9),
    ],
    targetRevision: 1,
    classTargets: const {AssetClass.acoesBr: 68, AssetClass.fiis: 32},
    consolidatedHistory: base.consolidatedHistory,
    returnReport: base.returnReport,
    dividendsSummary: base.dividendsSummary,
  );
}

void main() {
  late SharedDevicePreferences preferences;
  setUp(() async {
    await getIt.reset();
    addTearDown(getIt.reset);
    SharedPreferences.setMockInitialValues({});
    preferences = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final settings = FakeJourneySettings()
      ..saved = JourneySettings(
        ownerId: 'uid',
        closings: [
          for (var m = 6; m <= 10; m++)
            MonthClosing(
              month: '2026-${'$m'.padLeft(2, '0')}',
              closedAt: DateTime.utc(2026, m + 1, 3, 15),
              record: ClosingRecord(
                balanced: m > 7,
                maxGapPp: m > 7 ? 2.4 : 6.1,
                tax: ClosingTax.none,
              ),
            ),
        ],
      );
    registerJourney(
      market: HeldMarket(),
      settings: settings,
      preferences: preferences,
    );
    final reports = _Reports();
    when(() => reports.isCurrent).thenReturn(true);
    when(() => reports.read(2026))
        .thenAnswer((_) async => Success(closingTaxReport({'principal': 0})));
    getIt.registerFactory(() => QueryTaxReport(reports));
  });

  for (final width in [390.0, 1440.0]) {
    for (final dark in [true, false]) {
      for (final masked in [false, true]) {
        final suffix =
            '${width.toInt()}-${dark ? 'escuro' : 'claro'}'
            '${masked ? '-oculto' : ''}';
        testWidgets(suffix, (tester) async {
          final portfolio = _Portfolio();
          when(() => portfolio.state).thenReturn(journeyPortfolio(_wallet()));
          when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
          final privacy = PrivacyCubit(preferences);
          await privacy.setMasked(masked);
          addTearDown(privacy.close);
          final theme = ThemeCubit(preferences);
          addTearDown(theme.close);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          Future<void> size(double height) async {
            tester.view.physicalSize = Size(width, height);
            await tester.pumpAndSettle();
          }

          Future<void> shoot(String name) => expectLater(
            find.byKey(_capture),
            matchesGoldenFile('$_folder/$name-$suffix.png'),
          );
          tester.view.physicalSize = Size(width, 1000);
          await tester.pumpWidget(
            RepaintBoundary(
              key: _capture,
              child: MultiBlocProvider(
                providers: [
                  AppPortfolioScope.value(value: portfolio),
                  BlocProvider<PrivacyCubit>.value(value: privacy),
                  BlocProvider<ThemeCubit>.value(value: theme),
                ],
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: dark ? CntTheme.dark() : CntTheme.light(),
                  builder: (context, app) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(disableAnimations: true),
                    child: app!,
                  ),
                  home: AppShell(
                    currentIndex: AppDestination.travessia.index,
                    onSelectDestination: (_) {},
                    onOpenComposer: () {},
                    body: AppJourneyPage(
                      tab: JourneyTab.habits,
                      now: () => journeyNow,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await size(width < 600 ? 1900 : 1300);
          await shoot('habitos');
          await size(width < 600 ? 844 : 900);
          await tester.ensureVisible(find.text('Fechar novembro'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Fechar novembro'));
          await tester.pumpAndSettle();
          for (final step in [
            'roteiro-1-proventos',
            'roteiro-2-aporte',
            'roteiro-3-alocacao',
            'roteiro-4-imposto',
            'roteiro-5-resumo',
          ]) {
            await shoot(step);
            if (step.endsWith('resumo')) break;
            await tester.tap(find.text('Continuar'));
            await tester.pumpAndSettle();
          }
        });
      }
    }
  }
}
