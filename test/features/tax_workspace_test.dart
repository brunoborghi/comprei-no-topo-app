import 'tax_response.dart';

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_document.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_draft.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

TaxData sample() {
  const counts = [2, 0, 3, 1, 0, 0, 2, 1, 1, 4, 1, 2];
  return {
    'annualSalesBrl': 20400.0,
    'assessment': <String, dynamic>{
      'periods': [
        for (var m = 1; m <= 12; m++)
          <String, dynamic>{
            'month': m,
            'warnings': <String>[if (m == 1) 'Confira a nota.'],
            'settlement': <String, dynamic>{'principal': null},
            'result': -2894.73,
            'remaining': 3220,
            'estimate': 0,
            'balances': [
              for (final mode in ['common', 'day_trade', 'fii'])
                <String, dynamic>{
                  'mode': mode,
                  'sales': 100,
                  'cost': 300,
                  'result': -200,
                  'assumedOpening': true,
                  'estimatedFees': false,
                },
            ],
          },
      ],
      'choices': <TaxData>[
        {
          'transaction': 't1',
          'label': '02/01/2025 · ABCD3 · Compra · 100 un.',
          'recordedFee': 0,
          'sameDay': true,
        },
      ],
      'inputs': <String, dynamic>{
        'version': 0,
        'estimateFees': false,
        'openings': <Object?>[],
        'executions': <Object?>[],
        'rights': <Object?>[],
      },
    },
    'year': 2025,
    'exercise': 2026,
    'version': 'IRPF-08.v1',
    'revision': 7,
    'years': [2025, 2024],
    'asOf': '2025-12-31',
    'notice': 'Revisão necessária. Use os informes oficiais.',
    'reconciliationTemplate': jsonEncode({
      'year': 2025,
      'revision': 7,
      'entries': [
        {
          'ticker': 'ABCD3',
          'product': 'Ações BR',
          'kind': 'Venda',
          'transaction': 't1',
          'day': '2025-01-01',
        },
      ],
    }),
    'calendar': [
      for (final (i, count) in counts.indexed)
        {
          'month': i + 1,
          'sales': count,
          'recordedBrl': count == 0 ? null : 1200.00 * count,
        },
    ],
    'sections': [
      for (final title in [
        'Renda variável',
        'Bens e Direitos',
        'Rendimentos',
        'Negócios',
      ])
        {
          'title': title,
          'empty': 'Sem registros',
          'csv': 'arquivo',
          'rows': [
            for (final (ticker, cls, m) in [
              ('ABCD3', 'Ações BR', 1),
              ('TEST11', 'FIIs', 3),
              ('TTTT4', 'Ações BR', 4),
              if (title == 'Renda variável')
                for (final month in [7, 8, 9, 10, 11, 12])
                  ('TEST11', 'FIIs', month),
            ])
              <String, dynamic>{
                'title': '$ticker · $cls',
                'status': 'unapproved',
                'detail': 'Confira notas, custos e IRRF.',
                'copy': 'ref',
                'origin': <String, dynamic>{
                  'ticker': ticker,
                  'product': cls,
                  'recordedBrl': 1200 * counts[m - 1],
                  'month': m,
                  'kind': 'Venda',
                  if (title == 'Renda variável')
                    'sales': [
                      for (var i = 0; i < counts[m - 1]; i++)
                        <String, dynamic>{
                          'date':
                              '2025-${m.toString().padLeft(2, "0")}-0${i + 1}',
                          'recordedBrl': 1200.0,
                          'feesBrl': 1.0,
                          'status': 'Confirmado',
                        },
                    ],
                },
              },
          ],
        },
    ],
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Documento mantém valores em branco, saldos e ajustes separados', () {
    final draft = TaxDraft(sample());
    final item = draft.folders.first;
    expect(draft.encode, throwsFormatException);
    draft.resident = true;
    item.included = true;
    item.statement.addAll({
      'id': 'doc1',
      'openingBrl': '1.234,56',
      'closingBrl': '',
      'incomeBrl': '0',
    });
    item.credits.add({
      'month': 1,
      'mode': 'common',
      'document': 'dez',
      'priorLossBrl': '99,89',
    });
    item.entries.single.addAll({
      '_included': true,
      '_time': '14:30',
      'grossBrl': '10,10',
    });
    final data = jsonDecode(utf8.decode(draft.encode()));
    expect(data['statements'].single['closingBrl'], isNull);
    expect(data['statements'].single['openingBrl'], 1234.56);
    expect(data['statements'].single['incomeBrl'], 0);
    expect(data['entries'].single['at'], '2025-01-01T14:30:00-03:00');
    expect(data['entries'].single['statement'], 'doc1');
    expect(data['adjustments'].single['priorLossBrl'], 99.89);
    expect(() => TaxDraft.number('5.02'), throwsFormatException);
    expect(() => TaxDraft.number('-3'), throwsFormatException);
  });
  test('Caderno de conferência gera PDF com dados sintéticos', () async {
    final bytes = await taxPdf(sample());
    expect(ascii.decode(bytes.take(4).toList()), '%PDF');
  });
  for (final width in [320.0, 390.0, 800.0, 1280.0]) {
    testWidgets('Consulta anual, mensal, privacidade e informes $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final privacy = PrivacyCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
      final portfolio = _Portfolio();
      when(() => portfolio.state).thenReturn(const PortfolioState());
      when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
      getIt.registerFactory<TaxReportBloc>(
        () => taxBloc((request) async {
          if (request.method == 'GET') return sample();
          final input = request.data as TaxData;
          if (request.path.endsWith('/scenario')) {
            expect(input['month'], 1);
            expect(input['category'], 'stock');
            return {
              'result': 100,
              'exemptGain': 100,
              'appliedLoss': 0,
              'remainingLoss': 0,
              'basis': 0,
              'ratePercent': 15,
              'estimatedBeforeCredits': 0,
            };
          }
          expect(input['revision'], 7);
          expect(input['inputs']['receipts'].single['common'], 0.57);
          expect(input['inputs']['openings'].single['loss'], 123.45);
          return sample();
        }),
      );
      addTearDown(() => getIt.unregister<TaxReportBloc>());
      const save = String.fromEnvironment('TAX_PREVIEW');
      if (save.isNotEmpty) {
        await tester.runAsync(() async {
          final fonts = FontLoader('IBM Plex Sans');
          for (final weight in ['Regular', 'SemiBold', 'Bold']) {
            fonts.addFont(
              rootBundle.load('assets/fonts/IBMPlexSans-$weight.ttf'),
            );
          }
          await fonts.load();
          for (final font in ['Lucide', 'Lucide400']) {
            final file = font == 'Lucide'
                ? 'lucide.ttf'
                : 'build_font/LucideVariable-w400.ttf';
            await (FontLoader('packages/lucide_icons_flutter/$font')..addFont(
                  rootBundle.load('packages/lucide_icons_flutter/assets/$file'),
                ))
                .load();
          }
          await (FontLoader('MaterialIcons')
                ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
              .load();
        });
      }
      final key = GlobalKey();
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: portfolio),
            BlocProvider<PrivacyCubit>.value(value: privacy),
          ],
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: width == 1280 || width == 320
                  ? CntTheme.light()
                  : CntTheme.dark(),
              home: const Scaffold(body: TaxReportPage()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (save.isNotEmpty) {
        await tester.runAsync(() async {
          final image =
              await (key.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('$save/ir-$width.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      final field = find.descendant(
        of: find.byType(CntTextField),
        matching: find.byType(TextField),
      );
      expect(find.text('Base de cálculo'), findsNothing);
      await tap(find.text('Operações comuns'));
      expect(find.text('Base de cálculo'), findsOneWidget);
      await tap(find.text('Operações comuns'));
      await tap(find.text('Copiar textos'));
      expect(find.text('Modelos por classe'), findsOneWidget);
      expect(find.text('Copiar descrição'), findsOneWidget);
      expect(
        tester
            .widget<CntButton>(
              find.widgetWithText(CntButton, 'Copiar descrição'),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(
        find.byType(CntTextField).last,
        'Posição de 15 ações ordinárias.',
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CntButton>(
              find.widgetWithText(CntButton, 'Copiar descrição'),
            )
            .onPressed,
        isNotNull,
      );
      String? copied;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (
        method,
      ) async {
        if (method.method == 'Clipboard.setData') {
          copied = method.arguments['text'] as String?;
        }
        return null;
      });
      try {
        await tap(find.text('Copiar descrição'));
        expect(copied, 'Posição de 15 ações ordinárias.');
        expect(find.text('Descrição copiada'), findsOneWidget);
        await tap(find.byTooltip('Copiar Ativo'));
        expect(copied, 'ABCD3');
      } finally {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      }
      await tap(find.text('Modelos por classe'));
      expect(find.text('Buscar ativo ou classe'), findsOneWidget);
      await tap(find.byTooltip('Próxima página'));
      expect(find.text('Units'), findsOneWidget);
      Navigator.of(tester.element(find.text('Modelos por classe'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Gerar PDF'), findsOneWidget);
      expect(find.text('Meses com alertas'), findsOneWidget);
      await tap(find.text('Ajustes fiscais'));
      await tap(find.text('Despesas'));
      expect(find.text('Estimar taxas ausentes'), findsOneWidget);
      await tap(find.text('Retido e pago'));
      expect(find.text('Retenções e pagamentos'), findsOneWidget);
      await tester.enterText(field.first, '0,57');
      await tap(find.text('Direitos'));
      await tap(find.text('Adicionar'));
      expect(find.text('Código do direito'), findsOneWidget);
      await tap(find.text('Remover este movimento'));
      await tap(find.text('Prejuízos'));
      await tester.enterText(field.first, '123,45');
      // Fechar com alteração pergunta antes.
      await tap(find.text('Cancelar'));
      expect(find.text('Descartar alterações?'), findsOneWidget);
      await tap(find.text('Continuar editando'));
      await tap(find.text('Salvar e recalcular'));
      expect(find.text('Ajustes salvos e cálculo atualizado.'), findsOneWidget);
      await tap(find.text('Revisar jan'));
      expect(find.text('Ver ano inteiro'), findsOneWidget);
      await tap(find.text('Simular um mês'));
      for (final (i, value) in ['200', '100', '0', '0'].indexed) {
        await tester.enterText(field.at(i), value);
      }
      await tap(find.text('Calcular cenário'));
      expect(find.text('Estimativa antes de créditos'), findsOneWidget);
      Navigator.of(tester.element(find.text('Calcular cenário'))).pop();
      await tester.pumpAndSettle();
      await tap(find.byType(CntCheckbox).first);
      expect(find.text('1 de 18 itens conferidos'), findsOneWidget);
      expect(find.text('TEST11'), findsNothing);
      await tap(
        find.descendant(
          of: find.byType(CntPagedList<TaxData>),
          matching: find.text('ABCD3'),
        ),
      );
      expect(find.text('Confira notas, custos e IRRF.'), findsOneWidget);
      await tap(find.text('Conferir informes'));
      await tap(find.text('Preencher na tela'));
      await tap(find.text('Incluir este informe'));
      expect(find.text('Prejuízos e DARF'), findsOneWidget);
      await tap(find.text('Prejuízos e DARF'));
      await tap(find.text('Adicionar controle mensal'));
      expect(find.text('Competência'), findsOneWidget);
      await privacy.setMasked(true);
      await tester.pumpAndSettle();
      expect(find.text('Conferir dados'), findsNothing);
      expect(find.text('Mostrar valores'), findsNWidgets(2));
      // A estrutura fica, e o que edita, copia ou gera arquivo não responde.
      for (final label in ['Gerar PDF', 'Copiar textos', 'Ajustes fiscais']) {
        expect(
          tester
              .widget<CntButton>(find.widgetWithText(CntButton, label))
              .onPressed,
          isNull,
          reason: label,
        );
      }
      expect(
        find.textContaining(RegExp(r'R\$[  ]?\d'), findRichText: true),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
