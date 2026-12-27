import 'dart:async';
import 'dart:convert';

import 'package:comprei_no_topo_app/core/contracts/asset_logos.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Logos extends Mock implements AssetLogos {}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Widget page(Widget child, {bool compact = false}) => MaterialApp(
    theme: compact ? CntTheme.dark(highContrast: true) : CntTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(
        textScaler: TextScaler.linear(compact ? 2 : 1),
        disableAnimations: compact,
      ),
      child: Scaffold(
        body: Center(
          child: SizedBox(width: compact ? 288 : 700, child: child),
        ),
      ),
    ),
  );

  for (final compact in [false, true]) {
    testWidgets(
      'Falha e dados anteriores, foco e nova tentativa · compacto $compact',
      (tester) async {
        var attempts = 0;
        for (final stale in [false, true]) {
          await tester.pumpWidget(
            page(
              CntLoadFailure(
                subject: 'a carteira',
                stale: stale,
                onRetry: () => attempts++,
              ),
              compact: compact,
            ),
          );
          final notice = tester.widget<CntNotice>(find.byType(CntNotice));
          expect(
            notice.type,
            stale ? CntNoticeType.warning : CntNoticeType.error,
          );
          expect(
            find.textContaining('últimos dados disponíveis'),
            stale ? findsOneWidget : findsNothing,
          );
          expect(tester.takeException(), isNull);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(find.text('Tentar novamente').hitTestable(), findsOneWidget);
        expect(
          Focus.of(tester.element(find.text('Tentar novamente'))).hasFocus,
          isTrue,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(attempts, 1);
      },
    );

    testWidgets('Carteira vazia e carteira encerrada · compacto $compact', (
      tester,
    ) async {
      await tester.pumpWidget(
        page(const CntEmptyPortfolioState.start(), compact: compact),
      );
      for (final title in ['Registrar', 'Importar', 'Explorar']) {
        await tester.ensureVisible(find.text(title));
        await tester.pumpAndSettle();
        expect(find.text(title).hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        page(const CntClosedPortfolioState(), compact: compact),
      );
      expect(find.text('Consultar extrato'), findsOneWidget);
      expect(find.text('Registrar'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Atualização preserva o resultado e diferencia filtro vazio de falha',
    (tester) async {
      var retries = 0;
      var clears = 0;
      Future<void> show({
        bool loading = false,
        bool failed = false,
        bool hasData = true,
      }) => tester.pumpWidget(
        page(
          CntQueryPanel(
            loading: loading,
            failed: failed,
            hasData: hasData,
            onRetry: () => retries++,
            onClear: () => clears++,
            child: const Text('Resultado'),
          ),
        ),
      );
      await show();
      final result = tester.element(find.text('Resultado'));
      await show(loading: true, failed: true);
      expect(tester.element(find.text('Resultado')), same(result));
      expect(find.byType(CntRefreshMark), findsOneWidget);
      expect(find.text('Tentar novamente'), findsNothing);
      await show(failed: true);
      expect(tester.element(find.text('Resultado')), same(result));
      await tester.tap(find.text('Tentar novamente'));
      await show(hasData: false);
      expect(find.text('Resultado'), findsNothing);
      await tester.tap(find.text('Limpar filtros'));
      expect((retries, clears), (1, 1));
    },
  );

  testWidgets('Indicador sem dado tem descrição própria e não vira zero', (
    tester,
  ) async {
    await tester.pumpWidget(
      page(
        const Column(
          children: [
            CntMarketValue(
              label: 'ROE',
              value: double.nan,
              unit: CntMarketUnit.percent,
            ),
            CntMarketValue(
              label: 'DY',
              value: 0,
              unit: CntMarketUnit.percent,
              decimals: 1,
            ),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('ROE, indisponível'), findsOneWidget);
    expect(find.text('N/D'), findsOneWidget);
    expect(find.text('0,0%'), findsOneWidget);
  });

  testWidgets(
    'Carga sem percentual válido não anuncia conclusão nem anima com movimento reduzido',
    (tester) async {
      await tester.pumpWidget(
        page(
          const Column(
            children: [
              CntTopProgress(value: double.nan),
              CntAreaSkeleton.custom(
                label: 'Carregando saldo',
                child: CntBone(.6, 24),
              ),
            ],
          ),
          compact: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Atualizando')).value,
        isEmpty,
      );
      expect(find.bySemanticsLabel('Carregando saldo'), findsOneWidget);
      expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
    },
  );

  testWidgets(
    'Monograma com contraste mesmo em tamanho pequeno, sem pedir logo para iniciais',
    (tester) async {
      final logos = _Logos();
      await tester.pumpWidget(
        page(
          AssetLogoScope(
            logos: logos,
            sessionKey: 'A',
            child: const Row(
              children: [
                CntAssetLogo(
                  ticker: '',
                  brandCode: 'BW',
                  size: 24,
                  accentColor: Colors.white,
                ),
                CntAssetLogo(ticker: 'CDB-01', size: 24),
              ],
            ),
          ),
        ),
      );
      verifyZeroInteractions(logos);
      expect(
        tester.widget<Text>(find.text('BW')).style!.color,
        CntColors.light.textPrimary,
      );
      expect(find.byKey(const ValueKey('monogram')), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('late logo cannot replace another ticker or session', (
    tester,
  ) async {
    final logos = _Logos();
    final cache = <String, AssetLogoImage>{};
    final pending = <String, Completer<AssetLogoImage?>>{};
    when(() => logos.cached(any()))
        .thenAnswer((call) => cache[call.positionalArguments.single]);
    when(() => logos.load(any())).thenAnswer((call) {
      final key = call.positionalArguments.single as String;
      return (pending[key] = Completer<AssetLogoImage?>()).future;
    });
    final svg = AssetLogoImage(
      isSvg: true,
      bytes: utf8.encode(
        '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"><circle cx="8" cy="8" r="4"/></svg>',
      ),
    );
    Future<void> show(String ticker, String session) => tester.pumpWidget(
      page(
        AssetLogoScope(
          logos: logos,
          sessionKey: session,
          child: CntAssetLogo(ticker: ticker),
        ),
      ),
    );
    await show('vale3.SA', 'A');
    await show('ITUB4', 'A');
    pending['VALE3']!.complete(cache['VALE3'] = svg);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('monogram')), findsOneWidget);
    pending['ITUB4']!.complete(cache['ITUB4'] = svg);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('logo_ITUB4')), findsOneWidget);
    cache.clear();
    await show('ITUB4', 'B');
    expect(find.byKey(const ValueKey('monogram')), findsOneWidget);
    verify(() => logos.load('ITUB4')).called(2);
    await tester.pumpWidget(const SizedBox.shrink());
    pending['ITUB4']!.complete(svg);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
