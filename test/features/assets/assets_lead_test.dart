import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/bench_positions.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_opening.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cume_widths.dart';

final _list = ativosScreens.first, _table = ativosScreens.last;

ScreenState _named(ScreenStory story, String name) =>
    story.states.singleWhere((state) => state.name == name);

PortfolioAssetEntity _asset(
  String ticker,
  AssetClass kind,
  double weight, {
  bool unpriced = false,
}) => PortfolioAssetEntity(
  id: ticker,
  ownerId: 'uid',
  ticker: ticker,
  name: ticker,
  assetClass: kind,
  sector: '',
  currency: CurrencyCode.brl,
  quantity: 1,
  avgPrice: 100,
  currentPrice: weight,
  fxRate: 1,
  balanceBrl: weight,
  investedBrl: 100,
  weightPct: weight,
  pricing: unpriced
      ? const {'reason': 'missing_price', 'valueBrl': null}
      : null,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('AssetsOpening', () {
    test('a maior classe soma as posições dela', () {
      final opening = AssetsOpening.of([
        _asset('HGLG11', AssetClass.fiis, 40),
        _asset('ITSA4', AssetClass.acoesBr, 34),
        _asset('WEGE3', AssetClass.acoesBr, 26),
      ]);
      expect(
        opening.lead.text,
        'Ações BR é a maior classe, com 60,0% da carteira.',
      );
      expect(opening.topPosition?.text, 'HGLG11 é 40% da carteira');
      expect(opening.topPosition?.target, const CntPathTarget.asset('HGLG11'));
    });

    test('sem posição, nada', () {
      expect(AssetsOpening.of(const []), const AssetsOpening());
    });

    test('com outra classe sem preço, não diz que é a carteira toda', () {
      final priced = _asset('ITSA4', AssetClass.acoesBr, 100);
      expect(
        AssetsOpening.of([priced]).lead.text,
        'Toda a carteira está em Ações BR.',
      );
      expect(
        AssetsOpening.of([
          priced,
          _asset('HGLG11', AssetClass.fiis, 0, unpriced: true),
        ]).lead,
        CntReadout.none,
      );
    });
  });

  late BenchCubit bench;
  final opened = <CntPathTarget>[];

  setUp(() async {
    opened.clear();
    SharedPreferences.setMockInitialValues({});
    bench = BenchCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
  });
  tearDown(() => bench.close());

  Future<void> open(
    WidgetTester tester,
    ScreenState state, {
    double width = 1440,
    bool masked = false,
    int? crossings = 2,
    bool opener = true,
  }) async {
    Widget page = CntJourneySignals(
      crossings: crossings,
      child: Builder(builder: state.builder),
    );
    if (opener) page = CntPathOpener(onOpen: opened.add, child: page);
    await showCume(
      tester,
      BlocProvider<BenchCubit>.value(value: bench, child: page),
      (width: width, scale: 1, dark: true, masked: masked),
      height: 1000,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  }

  double top(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder).dy;
  final lead = find.byType(CntLeadLine), paths = find.byType(CntPathList);
  const sentence = 'Ações BR é a maior classe, com 43,5% da carteira.';

  for (final width in [390.0, 1440.0]) {
    testWidgets('frase acima do saldo · ${width.toInt()}', (tester) async {
      await open(tester, _named(_list, 'Pronto'), width: width);
      expect(find.text(sentence), findsOneWidget);
      expect(
        top(tester, lead),
        lessThan(top(tester, find.text('Saldo em ativos'))),
      );
      expect(
        top(tester, paths),
        greaterThan(top(tester, find.text('Saldo em ativos'))),
      );
      expect(find.text('2 compras em travessia'), findsOneWidget);
      expect(find.textContaining(RegExp(r'^\w+ é \d+% da')), findsNothing);
    });
  }

  testWidgets('com valores ocultos, a mesma frase e os mesmos caminhos', (
    tester,
  ) async {
    await open(tester, _named(_list, 'Pronto'), masked: true);
    expect(find.text(sentence), findsOneWidget);
    expect(find.text('2 compras em travessia'), findsOneWidget);
  });

  testWidgets('o filtro não muda a frase', (tester) async {
    await open(tester, _named(_list, 'Pronto'));
    await tester.enterText(find.byType(EditableText).first, 'HGLG11');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Saldo filtrado'), findsOneWidget);
    expect(find.text(sentence), findsOneWidget);
  });

  testWidgets('uma classe só, e a maior posição abre o Raio-X', (tester) async {
    await open(tester, _named(_list, 'Uma classe só'));
    expect(find.text('Toda a carteira está em Ações BR.'), findsOneWidget);
    await tester.tap(find.text('ITUB4 é 33% da carteira'));
    await tester.tap(find.text('2 compras em travessia'));
    expect(opened, [const CntPathTarget.asset('ITUB4'), CntPathTarget.tops]);
  });

  testWidgets('sem a contagem ou sem como abrir, nenhum espaço', (
    tester,
  ) async {
    await open(tester, _named(_list, 'Pronto'), crossings: null);
    expect(paths, findsNothing);
    expect(lead, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await open(tester, _named(_list, 'Pronto'), opener: false);
    expect(paths, findsNothing);
  });

  for (final name in ['Carregando', 'Vazio', 'Falha']) {
    testWidgets('$name: sem frase nem caminhos', (tester) async {
      await open(tester, _named(_list, name));
      expect(lead, findsNothing);
      expect(paths, findsNothing);
    });
  }

  testWidgets('a Tabela também abre com a frase', (tester) async {
    await open(tester, _named(_table, 'Pronta'), masked: true);
    expect(find.text(sentence), findsOneWidget);
    expect(
      top(tester, lead),
      lessThan(top(tester, find.text('Saldo em ativos'))),
    );
    expect(find.text('2 compras em travessia'), findsOneWidget);
    expect(BenchColumn.summit.label, CntTerm.distanciaDoPico.shortLabel);
    await tester.tap(find.text('Colunas'));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(CntCheckbox, CntTerm.distanciaDoPico.label),
      findsOneWidget,
    );
  });

  // A contagem de travessia chega depois, com a pessoa já na busca.
  for (final (name, story) in [('lista', _list), ('Tabela', _table)]) {
    for (final width in [if (name == 'lista') 390.0, 1440.0]) {
      testWidgets('os caminhos entram e saem sem fechar a busca · $name, '
          '${width.toInt()}', (tester) async {
        final crossings = ValueNotifier<int?>(null);
        addTearDown(crossings.dispose);
        await showCume(
          tester,
          BlocProvider<BenchCubit>.value(
            value: bench,
            child: CntPathOpener(
              onOpen: opened.add,
              child: ValueListenableBuilder(
                valueListenable: crossings,
                builder: (_, count, child) =>
                    CntJourneySignals(crossings: count, child: child!),
                child: Builder(builder: story.states.first.builder),
              ),
            ),
          ),
          (width: width, scale: 1, dark: true, masked: false),
          height: 1000,
        );
        await tester.pump(const Duration(seconds: 2));
        final field = find.byType(EditableText).first;
        await tester.showKeyboard(field);
        await tester.pump();
        final state = tester.state<EditableTextState>(field);
        for (final count in [2, null]) {
          crossings.value = count;
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(paths, count == null ? findsNothing : findsOneWidget);
          expect(tester.state(field), same(state));
          expect(state.widget.focusNode.hasFocus, isTrue);
        }
      });
    }
  }
}
