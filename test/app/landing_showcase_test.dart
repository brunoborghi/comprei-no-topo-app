import 'dart:io';

import 'package:comprei_no_topo_app/app/landing.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_layout.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_route.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/fire_answer.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_market.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_portfolio.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_snapshot.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Falham no primeiro uso. Guardam a chamada, para o caso de alguém tratar a
/// falha e seguir.
class _NoDio extends Fake implements Dio {
  _NoDio(this.calls);
  final List<String> calls;

  @override
  Never noSuchMethod(Invocation invocation) {
    calls.add('Dio ${invocation.memberName}');
    throw StateError('A miniatura usou o Dio.');
  }
}

class _NoFirestore extends Fake implements FirebaseFirestore {
  _NoFirestore(this.calls);
  final List<String> calls;

  @override
  Never noSuchMethod(Invocation invocation) {
    calls.add('Firestore ${invocation.memberName}');
    throw StateError('A miniatura usou o Firestore.');
  }
}

/// Os códigos e nomes que `catalog_fixtures.dart` e os dados da Travessia
/// mostravam antes da troca.
const _real = [
  'WEGE3', 'HGLG11', 'AAPL', 'ITUB4', 'BBAS3', 'AURE3', 'B3SA3', 'BBSE3', //
  'AMR', 'ANT', 'BRK-B', 'BTC', 'BTC-USD', 'ITSA4', 'MXRF11', 'KNCR11', //
  'PETR4', 'IVVB11', 'TAEE11', 'WEG', 'CSHG', 'Apple', //
];

const _textOnly = {
  LandingFeature.ir,
  LandingFeature.privacidade,
  LandingFeature.widget,
};

void main() {
  late List<String> calls;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    calls = [];
    await configureDependencies();
    getIt.pushNewScope(
      init: (scope) {
        scope.registerSingleton<Dio>(_NoDio(calls));
        scope.registerSingleton<FirebaseFirestore>(_NoFirestore(calls));
      },
    );
  });
  tearDown(getIt.reset);

  /// Como no portão do app: acima do roteador, dentro do navegador da entrada.
  Future<void> show(
    WidgetTester tester,
    LandingFeature feature, {
    required bool large,
    required double width,
    bool dark = true,
    double scale = 1,
    Size size = const Size(1440, 3000),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: dark ? CntTheme.dark() : CntTheme.light(),
        builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: LandingRoute(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: SingleChildScrollView(
                  primary: false,
                  child: Builder(
                    builder: (context) => const AppLandingShowcase().miniature(
                      context,
                      feature,
                      large: large,
                    )!,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  /// O que se lê e o que o leitor de tela fala.
  String content(WidgetTester tester) => [
    for (final text in tester.widgetList<RichText>(find.byType(RichText)))
      text.text.toPlainText(),
    for (final node in tester.widgetList<Semantics>(find.byType(Semantics)))
      ?node.properties.label,
  ].join('\n');

  for (final feature in LandingFeature.values) {
    if (_textOnly.contains(feature)) {
      testWidgets('${feature.label} fica só com o texto', (tester) async {
        await tester.pumpWidget(const SizedBox());
        final context = tester.element(find.byType(SizedBox));
        for (final large in [false, true]) {
          expect(
            const AppLandingShowcase().miniature(
              context,
              feature,
              large: large,
            ),
            isNull,
          );
        }
      });
      continue;
    }
    for (final (large, width) in [
      (false, 336.0),
      (false, 440.0),
      (true, 328.0),
      (true, 720.0),
      (true, 880.0),
    ]) {
      testWidgets(
        '${feature.label}, ${large ? 'painel' : 'palco'} de $width px, sem '
        'rede e com a carteira inventada',
        (tester) async {
          for (final dark in [true, false]) {
            await show(tester, feature, large: large, width: width, dark: dark);
            expect(tester.takeException(), isNull);
            expect(
              find.widgetWithText(CntBadge, 'Carteira de exemplo'),
              findsOneWidget,
            );
            final shown = content(tester);
            for (final code in _real) {
              expect(
                RegExp('(?<![A-Za-z0-9])$code(?![A-Za-z0-9])').hasMatch(shown),
                isFalse,
                reason: '$code em ${feature.label}',
              );
            }
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
          expect(calls, isEmpty);
        },
      );
    }

    testWidgets('${feature.label} cabe com o texto a 200%', (tester) async {
      await show(tester, feature, large: true, width: 720, scale: 2);
      expect(tester.takeException(), isNull);
      await show(tester, feature, large: false, width: 440, scale: 2);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  for (final stop in LandingStop.values) {
    final feature = stop.featuresOn(TargetPlatform.android).firstOrNull;
    if (feature == null) continue;
    for (final (size, scale) in const [
      (Size(1440, 900), 1.0),
      (Size(1440, 900), 1.3),
      (Size(1920, 1080), 1.0),
      (Size(1024, 768), 1.0),
      (Size(768, 1024), 1.0),
    ]) {
      testWidgets(
        'a miniatura de ${stop.copy.name} cabe inteira no palco de $size, '
        'texto $scale',
        (tester) async {
          late LandingLayout layout;
          tester.view
            ..physicalSize = size
            ..devicePixelRatio = 1;
          await tester.pumpWidget(
            MaterialApp(
              theme: CntTheme.dark(),
              home: Builder(
                builder: (context) {
                  layout = LandingLayout.of(context);
                  return const SizedBox();
                },
              ),
            ),
          );
          await show(
            tester,
            feature,
            large: false,
            width: layout.aside,
            size: size,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          expect(
            tester
                .state<ScrollableState>(find.byType(Scrollable).first)
                .position
                .viewportDimension,
            lessThanOrEqualTo(layout.miniatureRoom),
          );
        },
      );
    }
  }

  testWidgets('Meus ativos lê as compras da carteira de exemplo', (
    tester,
  ) async {
    await show(tester, LandingFeature.ativos, large: true, width: 720);
    expect(find.text('Compras perto da máxima'), findsOneWidget);
    expect(find.textContaining('de 3'), findsWidgets);
  });

  testWidgets('a data da independência é a do gráfico', (tester) async {
    await show(tester, LandingFeature.fire, large: true, width: 720);
    final chart = tester.widget<CntFireProjectionChart>(
      find.byType(CntFireProjectionChart),
    );
    final reached = chart.data.firstWhere(
      (point) => point.baseBrl >= chart.fireTargetBrl,
    );
    final answer = tester
        .widget<FireAnswerPanel>(find.byType(FireAnswerPanel))
        .answer!;
    expect(
      int.parse(reached.yearLabel) - showcaseNow.year,
      answer.years!.ceil(),
    );
  });

  testWidgets('no palco, o leitor de tela ouve uma imagem', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, LandingFeature.mercado, large: false, width: 440);
    expect(
      find.bySemanticsLabel('Mercado, Carteira de exemplo'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('TOPO3')), findsNothing);
    handle.dispose();
  });

  test('a entrada não alcança os dados do catálogo, que têm códigos reais', () {
    const package = 'package:comprei_no_topo_app/';
    final imports = RegExp('(?:import|export|part) \'$package([^\']+)\'');
    final reached = <String>{}, next = ['app/landing.dart'];
    while (next.isNotEmpty) {
      final file = next.removeLast();
      if (!reached.add(file)) continue;
      final source = File('lib/$file').readAsStringSync();
      next.addAll(imports.allMatches(source).map((match) => match[1]!));
    }
    expect(reached, contains('shared/showcase/showcase_portfolio.dart'));
    expect(
      reached.where(
        (file) =>
            file.startsWith('widgetbook/') || file.contains('insights_fixture'),
      ),
      isEmpty,
    );
  });

  test('os ativos da carteira de exemplo são todos inventados', () {
    const invented = {
      'TOPO3', 'CUME11', 'TRVS34', 'PICO4', 'MRCO11', 'ABRG11', //
      'NEVE3', 'TRLH3', 'CRST11', //
    };
    final code = RegExp(r'\b[A-Z]{4}\d{1,2}\b');
    for (final folder in ['lib/shared/showcase', 'lib/app/landing']) {
      for (final file in Directory(folder).listSync().whereType<File>()) {
        final found = code
            .allMatches(file.readAsStringSync())
            .map((match) => match[0]);
        expect(found.toSet().difference(invented), isEmpty, reason: file.path);
      }
    }
  });

  test('a carteira de exemplo fecha com os totais dela', () {
    expect(
      showcaseValuation.totalBalanceBrl,
      closeTo(showcaseSummary.totalBalanceBrl, .01),
    );
    expect(
      showcaseValuation.totalInvestedBrl,
      closeTo(showcaseSummary.totalInvestedBrl, .01),
    );
    final asset = showcaseSnapshot.assets.first;
    expect(showcasePositionMonths.last.wealth, closeTo(asset.balanceBrl, .01));
    expect(showcaseCandles.last.close, closeTo(asset.currentPrice, .01));
    for (final position in showcasePositions) {
      expect(
        position.balanceBrl / showcaseSummary.totalBalanceBrl * 100,
        closeTo(position.weightPct, .05),
      );
    }
  });
}
