import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/copy/platform_copy.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_statement_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/transaction_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_remote_settings.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/moldura.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama_noticias.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_noticias.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/cume_widths.dart';

/// Cada chave em três situações: ausente (API antiga ou sem leitura), ligada e
/// desligada. Ausente se comporta como hoje.
void main() {
  Future<void> show(
    WidgetTester tester,
    Widget screen, [
    RemoteSettings? settings,
    double width = 1440,
  ]) async {
    await showCume(
      tester,
      settings == null ? screen : WithSettings(settings, child: screen),
      (width: width, scale: 1, dark: false, masked: false),
      height: 4000,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  }

  Widget story(String name, String state) => Builder(
    builder: screenStories
        .singleWhere((story) => story.name == name)
        .states
        .singleWhere((item) => item.name == state)
        .builder,
  );

  CntButton button(WidgetTester tester, String label) =>
      tester.widget<CntButton>(
        find.byWidgetPredicate((w) => w is CntButton && w.label == label).last,
      );

  const absent = <String, RemoteSettings?>{
    'ausente': null,
    'ligada': RemoteSettings(),
  };

  group('aiEnabled', () {
    for (final MapEntry(key: name, value: settings) in absent.entries) {
      testWidgets('$name: resumo e análise aparecem', (tester) async {
        await show(tester, CatalogAi(catalogAiState()), settings);
        expect(find.textContaining('IA'), findsWidgets);
      });
    }

    testWidgets('desligada: nenhum dos dois cartões ocupa a tela', (
      tester,
    ) async {
      await show(
        tester,
        CatalogAi(catalogAiState()),
        const RemoteSettings(aiEnabled: false),
      );
      expect(find.textContaining('IA'), findsNothing);
    });

    testWidgets('desligada: a importação segue sem IA, sem nova tentativa', (
      tester,
    ) async {
      await show(
        tester,
        story('Arquivos da carteira', 'Falha da IA'),
        const RemoteSettings(aiEnabled: false),
      );
      expect(find.text(PlatformCopy.aiOff), findsOneWidget);
      expect(find.text('Importar sem IA'), findsOneWidget);
      expect(find.text('Tentar de novo'), findsNothing);
    });

    testWidgets('desligada: a escolha do arquivo não promete a IA', (
      tester,
    ) async {
      await show(
        tester,
        const CatalogFiles(SmartImportIdle()),
        const RemoteSettings(aiEnabled: false),
      );
      expect(find.textContaining('a IA recebe'), findsNothing);
      expect(
        tester.widget<CntFileDrop>(find.byType(CntFileDrop)).onPick,
        isNotNull,
      );
    });
  });

  group('newsEnabled', () {
    for (final MapEntry(key: name, value: settings) in absent.entries) {
      testWidgets('$name: as manchetes aparecem', (tester) async {
        await show(tester, const NewsStory(NewsStoryKind.ready), settings);
        expect(find.text(PlatformCopy.newsOff), findsNothing);
        await show(
          tester,
          const SecurityNewsPreview(SecurityNewsKind.ready),
          settings,
        );
        expect(find.text('Ver todas'), findsOneWidget);
      });
    }

    testWidgets('desligada: as três listas dizem por quê, sem nova tentativa', (
      tester,
    ) async {
      const off = RemoteSettings(newsEnabled: false);
      for (final screen in [
        const NewsStory(NewsStoryKind.ready),
        const SecurityNewsPreview(SecurityNewsKind.failed),
        story('Visão geral, tela', 'Pronta'),
      ]) {
        await show(tester, screen, off);
        expect(find.text(PlatformCopy.newsOff), findsOneWidget);
        expect(find.text('Tentar de novo'), findsNothing);
        expect(find.text('Ver todas'), findsNothing);
      }
    });
  });

  group('riskEnabled e fireEnabled na Visão geral', () {
    final overview = story('Visão geral, tela', 'Pronta');
    for (final MapEntry(key: name, value: settings) in absent.entries) {
      testWidgets('$name: os blocos aparecem', (tester) async {
        await show(tester, overview, settings);
        expect(find.text('Risco × retorno por classe'), findsOneWidget);
        expect(find.text('Ajustar metas'), findsOneWidget);
        expect(find.text('Independência financeira'), findsWidgets);
      });
    }

    testWidgets('risco desligado: saem os blocos e o caminho das metas', (
      tester,
    ) async {
      await show(tester, overview, const RemoteSettings(riskEnabled: false));
      expect(find.text('Risco × retorno por classe'), findsNothing);
      expect(find.text('Ajustar metas'), findsNothing);
      expect(find.text('Metas por classe'), findsOneWidget);
      expect(find.text('Independência financeira'), findsWidgets);
    });

    testWidgets('independência desligada: sai o cartão', (tester) async {
      await show(tester, overview, const RemoteSettings(fireEnabled: false));
      expect(find.text('Independência financeira'), findsNothing);
      expect(find.text('Alertas monitorados'), findsOneWidget);
      expect(find.text('Risco × retorno por classe'), findsOneWidget);
    });
  });

  group('fundamentalsEnabled', () {
    for (final MapEntry(key: name, value: settings) in absent.entries) {
      testWidgets('$name: a aba e a troca de visão aparecem', (tester) async {
        await show(tester, const RaioXPreview(), settings);
        expect(find.text('Valuation'), findsOneWidget);
        expect(find.byType(CntLensSwitch), findsOneWidget);
      });
    }

    testWidgets('desligada: sobra a Técnica, sem troca de visão nem nota', (
      tester,
    ) async {
      await show(
        tester,
        const RaioXPreview(),
        const RemoteSettings(fundamentalsEnabled: false),
      );
      expect(find.text('Fundamentos'), findsNothing);
      expect(find.text('Valuation'), findsNothing);
      expect(find.byType(CntLensSwitch), findsNothing);
      expect(find.textContaining(RegExp(r'^Nota \d')), findsNothing);
      expect(find.text('Técnica'), findsOneWidget);
      expect(find.text('Movimentações'), findsWidgets);
    });

    testWidgets('com a IA desligada, os fundamentos ficam sem a análise', (
      tester,
    ) async {
      await show(tester, const RaioXPreview());
      expect(find.text('Análise fundamentalista com IA'), findsOneWidget);
      await show(
        tester,
        const RaioXPreview(),
        const RemoteSettings(aiEnabled: false),
      );
      expect(find.text('Análise fundamentalista com IA'), findsNothing);
      expect(find.text('Valuation'), findsOneWidget);
    });

    const table = 'Tabela de Meus ativos (a partir de 1200)';
    testWidgets('a Tabela perde só as colunas da leitura', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final cubit = BenchCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
      addTearDown(cubit.close);
      Widget bench(String state) => BlocProvider<BenchCubit>.value(
        value: cubit,
        child: story(table, state),
      );
      Finder column(String name) =>
          find.textContaining(name, findRichText: true);
      await show(tester, bench('Pronta'), null, 1920);
      expect(column('P/L'), findsWidgets);
      await show(tester, bench('Fundamentos desligados'), null, 1920);
      for (final gone in ['P/L', 'P/VP', 'ROE']) {
        expect(column(gone), findsNothing);
      }
      expect(column('YoC'), findsWidgets);
      expect(column('DY'), findsWidgets);
    });
  });

  group('pauseImports e pauseTransactions na importação', () {
    for (final MapEntry(key: name, value: settings) in absent.entries) {
      testWidgets('$name: dá para escolher e gravar', (tester) async {
        await show(tester, const CatalogFiles(SmartImportIdle()), settings);
        expect(find.text(PlatformCopy.importsPaused), findsNothing);
        expect(
          tester.widget<CntFileDrop>(find.byType(CntFileDrop)).onPick,
          isNotNull,
        );
        expect(find.byKey(const Key('open_plan_statement')), findsOneWidget);
        await show(tester, CatalogPlan(catalogPlanReview()), settings);
        expect(button(tester, 'Gravar extrato').onPressed, isNotNull);
      });
    }

    for (final paused in const [
      RemoteSettings(pauseImports: true),
      // A API também recusa a importação com o registro pausado.
      RemoteSettings(pauseTransactions: true),
    ]) {
      testWidgets(
        '${paused.pauseImports ? 'importação' : 'registro'} em pausa: '
        'aviso e botão desabilitado',
        (tester) async {
          for (final screen in [
            const CatalogFiles(SmartImportIdle()),
            const CatalogPlan(PlanIdle()),
          ]) {
            await show(tester, screen, paused);
            expect(find.text(PlatformCopy.importsPaused), findsOneWidget);
            expect(
              tester.widget<CntFileDrop>(find.byType(CntFileDrop)).onPick,
              isNull,
            );
          }
          expect(find.byKey(const Key('open_plan_statement')), findsNothing);

          await show(tester, const CatalogFiles(catalogImportReview), paused);
          expect(find.text(PlatformCopy.importsPaused), findsOneWidget);
          final send = tester.widget<CntButton>(
            find.byWidgetPredicate(
              (w) => w is CntButton && w.label.startsWith('Importar ('),
            ),
          );
          expect(send.onPressed, isNull);

          await show(tester, CatalogPlan(catalogPlanReview()), paused);
          expect(find.text(PlatformCopy.importsPaused), findsOneWidget);
          expect(button(tester, 'Gravar extrato').onPressed, isNull);
        },
      );
    }

    testWidgets('em pausa, a reversão do extrato também espera', (
      tester,
    ) async {
      await show(
        tester,
        story('Extrato da previdência', 'Migrado, com reversão'),
        const RemoteSettings(pauseImports: true),
      );
      expect(button(tester, 'Desfazer migração').onPressed, isNull);
    });
  });

  group('pauseTransactions no registro', () {
    for (final MapEntry(key: name, value: settings) in absent.entries) {
      testWidgets('$name: o registro rápido envia', (tester) async {
        await show(tester, story('Registro', 'Compra'), settings);
        await tester.pump(const Duration(seconds: 1));
        expect(find.text(PlatformCopy.entriesPaused), findsNothing);
        expect(button(tester, 'Registrar compra').onPressed, isNotNull);
      });
    }

    testWidgets('em pausa, o registro rápido avisa e não envia', (
      tester,
    ) async {
      await show(tester, story('Registro', 'Pausado pelo administrador'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(PlatformCopy.entriesPaused), findsOneWidget);
      expect(button(tester, 'Registrar compra').onPressed, isNull);
    });

    testWidgets('em pausa, o cadastro de produto avisa e não envia', (
      tester,
    ) async {
      await show(
        tester,
        story('Produtos sem código', 'Com produtos'),
        const RemoteSettings(pauseTransactions: true),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(PlatformCopy.entriesPaused), findsOneWidget);
      expect(button(tester, 'Salvar produto').onPressed, isNull);
    });

    for (final (paused, label) in [(false, 'ligado'), (true, 'em pausa')]) {
      final settings = RemoteSettings(pauseTransactions: paused);

      testWidgets('$label: corrigir e excluir uma movimentação', (
        tester,
      ) async {
        final feed = _Wallet(PortfolioState(snapshot: _book));
        addTearDown(feed.close);
        Widget actions(String id) => Provider<PortfolioFeed>(
          create: (_) => PortfolioFeed(feed),
          child: TransactionActions(transactionId: id),
        );
        await show(tester, actions('tx-1'), settings);
        for (final action in ['Editar', 'Excluir']) {
          expect(button(tester, action).onPressed, paused ? isNull : isNotNull);
        }
        expect(
          find.text(PlatformCopy.entriesPaused),
          paused ? findsOneWidget : findsNothing,
        );
        // Fora do livro não há ação, nem aviso dela.
        await show(tester, actions('calculado'), settings);
        expect(find.text(PlatformCopy.entriesPaused), findsNothing);
      });

      testWidgets('$label: a curva de um título', (tester) async {
        await show(
          tester,
          Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => const RaioXPreview(kind: RaioXPreviewKind.bond),
            ),
          ),
          settings,
        );
        await tester.tap(find.text('Configurar curva').first);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(
          button(tester, 'Salvar e recalcular').onPressed,
          paused ? isNull : isNotNull,
        );
        expect(
          find.text(PlatformCopy.entriesPaused),
          paused ? findsOneWidget : findsNothing,
        );
      });
    }
  });
}

class _Wallet extends Cubit<PortfolioView> {
  _Wallet(super.initialState);
}

final _at = DateTime.utc(2026, 12);
final _book = PortfolioSnapshot(
  transactions: [
    PortfolioTransactionEntity(
      id: 'tx-1',
      ownerId: 'account-a',
      date: '2026-11-10',
      group: TransactionGroup.negociacao,
      type: TransactionType.compra,
      ticker: 'TESTE3',
      assetClass: AssetClass.acoesBr,
      quantity: 10,
      unitPrice: 10,
      totalBrl: 100,
      feesBrl: 0,
      status: 'Confirmado',
      notes: '',
      createdAt: _at,
      updatedAt: _at,
    ),
  ],
  revision: 7,
);
