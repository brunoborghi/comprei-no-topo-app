import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpSection(
  WidgetTester tester, {
  required CatalogSection section,
  required CatalogSectionState state,
}) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: CntTheme.dark(),
      home: CatalogSectionCanvas(section: section, state: state),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await CatalogScope.ensureReady();
  });

  testWidgets('Meus Ativos populado não reutiliza a faixa da Visão Geral', (
    tester,
  ) async {
    await _pumpSection(
      tester,
      section: CatalogSection.meusAtivos,
      state: CatalogSectionState.populated,
    );

    expect(find.text('Meus Ativos'), findsWidgets);
    expect(find.text('Patrimônio total'), findsNothing);
    expect(find.text('Score Fundamentalista'), findsNothing);
    expect(find.text('WEGE3 · 31,3%'), findsOneWidget);
    expect(find.text('Rent. 22,40%'), findsOneWidget);
    expect(find.byType(CntAssetLogo), findsWidgets);
  });

  testWidgets('cada seção mostra vazio, populado e privacidade próprios', (
    tester,
  ) async {
    const emptyMarkers = <CatalogSection, String>{
      CatalogSection.visaoGeral: 'Sua carteira ainda está vazia',
      CatalogSection.meusAtivos: 'Nenhuma posição na carteira',
      CatalogSection.proventos: 'Nenhuma renda recebida neste ano',
      CatalogSection.risco: 'Sem posições para o Diagrama do Cerrado',
      CatalogSection.mercado: 'Índice de referência sem carteira listada',
      CatalogSection.noticias: 'Nenhuma notícia disponível no momento.',
      CatalogSection.explorar: 'Nenhum ativo atende a esses critérios.',
      CatalogSection.fire: 'Sem patrimônio para projetar o FIRE',
      CatalogSection.ir: 'Sem vendas identificadas nas classes monitoradas.',
    };
    const populatedMarkers = <CatalogSection, String>{
      CatalogSection.visaoGeral: 'Patrimônio total',
      CatalogSection.meusAtivos: 'Pagadores de proventos',
      CatalogSection.proventos: 'Agenda de pagadores',
      CatalogSection.risco: 'Índice de Sharpe',
      CatalogSection.mercado: 'Faixa de referência',
      CatalogSection.noticias: 'Boletim Focus BCB',
      CatalogSection.explorar: 'ROE mín. 15%',
      CatalogSection.fire: 'Patrimônio FIRE',
      CatalogSection.ir: 'Imposto de Renda · Revisão necessária',
    };

    for (final section in CatalogSection.values) {
      await _pumpSection(
        tester,
        section: section,
        state: CatalogSectionState.empty,
      );
      expect(find.text(emptyMarkers[section]!), findsOneWidget);
      expect(find.text('Patrimônio total'), findsNothing);

      await _pumpSection(
        tester,
        section: section,
        state: CatalogSectionState.populated,
      );
      expect(find.text(populatedMarkers[section]!), findsWidgets);
      if (section != CatalogSection.visaoGeral) {
        expect(find.text('Patrimônio total'), findsNothing);
      }

      await _pumpSection(
        tester,
        section: section,
        state: CatalogSectionState.privacy,
      );
      expect(find.text(populatedMarkers[section]!), findsWidgets);
      if (section != CatalogSection.visaoGeral) {
        expect(find.text('Patrimônio total'), findsNothing);
      }
    }
  });

  testWidgets('populado ignora privacidade persistida do catálogo', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({PrivacyCubit.storageKey: true});
    await _pumpSection(
      tester,
      section: CatalogSection.meusAtivos,
      state: CatalogSectionState.populated,
    );

    expect(find.text('WEGE3 · 31,3%'), findsOneWidget);
    expect(find.text('WEGE3 · •••%'), findsNothing);
  });

  testWidgets('privacidade de Meus Ativos mascara peso e Rent. e mantém DY', (
    tester,
  ) async {
    await _pumpSection(
      tester,
      section: CatalogSection.meusAtivos,
      state: CatalogSectionState.privacy,
    );

    expect(find.text('WEGE3 · •••%'), findsOneWidget);
    expect(find.text('Rent. •••'), findsWidgets);
    expect(find.textContaining('DY 2,4%'), findsOneWidget);
    expect(find.text('WEGE3 · 31,3%'), findsNothing);
  });
}
