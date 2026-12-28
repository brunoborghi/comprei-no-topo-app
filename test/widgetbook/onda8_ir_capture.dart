// Capturas do Imposto de Renda, PR 8.6 de `ds-cume`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda8_ir_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'dart:async';
import 'dart:convert';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../features/tax_response.dart';
import '../support/cnt_app.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue: '../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda8/8.6-ir',
);

class _Portfolio extends Mock implements PortfolioBloc {}

/// Um mês de uma modalidade, com as contas da API já feitas.
TaxData _balance(
  String mode, {
  num sales = 0,
  num cost = 0,
  num fees = 0,
  num result = 0,
  num exempt = 0,
  num prior = 0,
  num used = 0,
  num remaining = 0,
  num base = 0,
  num estimate = 0,
}) => {
  'mode': mode,
  'sales': sales,
  'cost': cost,
  'fees': fees,
  'result': result,
  'exempt': exempt,
  'prior': prior,
  'used': used,
  'remaining': remaining,
  'base': base,
  'estimate': estimate,
  'assumedOpening': false,
  'estimatedFees': false,
};

TaxData _settlement({
  num? withheld = 0,
  num creditUsed = 0,
  num deferred = 0,
  num? principal = 0,
  num? paid,
}) => {
  'withheld': withheld,
  'creditUsed': creditUsed,
  'creditBalance': 0,
  'previousSmall': 0,
  'deferred': deferred,
  'principal': principal,
  'paid': paid,
  'outstanding': principal == null || paid == null ? null : principal - paid,
  'provisional': false,
};

TaxData _report() {
  const sales = [2, 0, 3, 1, 0, 2, 0, 0, 1, 4, 0, 2];
  const amounts = [
    18450.0,
    null,
    42310.75,
    9870.4,
    null,
    3120.0,
    null,
    null,
    15200.0,
    88740.3,
    null,
    27415.6,
  ];
  final idle = [
    for (final mode in ['common', 'day_trade', 'fii']) _balance(mode),
  ];
  final periods = <int, (List<TaxData>, TaxData)>{
    1: (
      [
        _balance(
          'common',
          sales: 18450,
          cost: 16210.35,
          fees: 5.54,
          result: 2234.11,
          exempt: 2234.11,
        ),
        idle[1],
        idle[2],
      ],
      _settlement(),
    ),
    3: (
      [
        _balance(
          'common',
          sales: 42310.75,
          cost: 45530.45,
          fees: 12.7,
          result: -3232.4,
          remaining: 3232.4,
        ),
        idle[1],
        idle[2],
      ],
      _settlement(),
    ),
    6: (
      [
        idle[0],
        idle[1],
        _balance(
          'fii',
          sales: 3120,
          cost: 3079.1,
          fees: .9,
          result: 40,
          base: 40,
          estimate: 8,
        ),
      ],
      _settlement(deferred: 8),
    ),
    9: (
      [
        _balance('common', sales: 15200, cost: 14100, fees: 4, result: 1096),
        idle[1],
        idle[2],
      ],
      _settlement(withheld: null, principal: null),
    ),
    10: (
      [
        _balance(
          'common',
          sales: 61240.3,
          cost: 48120.12,
          fees: 18.37,
          result: 13101.81,
          prior: 3232.4,
          used: 3232.4,
          base: 9869.41,
          estimate: 1480.41,
        ),
        idle[1],
        _balance(
          'fii',
          sales: 27500,
          cost: 25890,
          fees: 8.25,
          result: 1601.75,
          base: 1601.75,
          estimate: 320.35,
        ),
      ],
      _settlement(
        withheld: 4.44,
        creditUsed: 4.44,
        principal: 1796.32,
        paid: 1796.32,
      ),
    ),
    12: (
      [
        _balance(
          'common',
          sales: 27415.6,
          cost: 22980.12,
          fees: 8.22,
          result: 4427.26,
          base: 4427.26,
          estimate: 664.09,
        ),
        idle[1],
        idle[2],
      ],
      _settlement(withheld: 1.37, creditUsed: 1.37, principal: 662.72),
    ),
  };
  num sum(List<TaxData> rows, String key) =>
      rows.fold<num>(0, (n, row) => n + (row[key] as num));
  TaxData row(
    String ticker,
    String name,
    String product,
    int month, {
    String kind = 'Venda',
    String? status,
    num? amount,
  }) => {
    'title': '$ticker · $name',
    'status': status ?? 'unapproved',
    'detail': 'Confira notas, custos e IRRF com o informe da instituição.',
    'copy': '$ticker, $product',
    'origin': {
      'ticker': ticker,
      'product': product,
      'kind': kind,
      'month': month,
      'mode': product == 'FIIs' ? 'fii' : 'common',
      'recordedBrl': ?amount,
      if (amount != null)
        'sales': [
          {
            'date': '2025-${'$month'.padLeft(2, '0')}-12',
            'recordedBrl': amount,
            'feesBrl': 2.1,
            'status': 'Confirmado',
          },
        ],
    },
  };
  return {
    'year': 2025,
    'exercise': 2026,
    'years': [2026, 2025, 2024, 2023, 2022, 2021],
    'version': 'IRPF-08.v1',
    'revision': 7,
    'asOf': '2025-12-31',
    'notice': 'Estimativas para residentes no Brasil, antes de créditos e IRRF. Confira os informes oficiais.',
    'reconciliationTemplate': jsonEncode({
      'year': 2025,
      'revision': 7,
      'entries': <Object?>[],
    }),
    'annualSalesBrl': 205107.05,
    'calendar': [
      for (final (i, count) in sales.indexed)
        {'month': i + 1, 'sales': count, 'recordedBrl': amounts[i]},
    ],
    'assessment': {
      'periods': [
        for (var m = 1; m <= 12; m++)
          {
            'month': m,
            'warnings': [
              if (m == 9) 'Confira o IRRF de cada modalidade nas notas do mês. Informe zero se não houve retenção.',
            ],
            'balances': periods[m]?.$1 ?? idle,
            'settlement': periods[m]?.$2 ?? _settlement(),
            'result': sum(periods[m]?.$1 ?? idle, 'result'),
            'remaining': m >= 3 && m < 10 ? 3232.4 : 0,
            'estimate': sum(periods[m]?.$1 ?? idle, 'estimate'),
          },
      ],
      'suggestedRights': null,
      'choices': <Object?>[],
      'holdings': [
        for (final ticker in ['VALE3', 'ITUB4', 'HGLG11'])
          {'ticker': ticker, 'product': 'Ações BR'},
      ],
      'inputs': {
        'version': 0,
        'estimateFees': false,
        'openings': <Object?>[],
        'executions': <Object?>[],
        'rights': <Object?>[],
        'receipts': <Object?>[],
      },
    },
    'sections': [
      for (final (title, rows) in [
        (
          'Renda variável',
          [
            row('VALE3', 'Vale', 'Ações BR', 1, amount: 18450),
            row('ITUB4', 'Itaú Unibanco', 'Ações BR', 3, amount: 42310.75),
            row('HGLG11', 'CSHG Logística', 'FIIs', 6, amount: 3120),
            row('PETR4', 'Petrobras', 'Ações BR', 9, amount: 15200),
            row('VALE3', 'Vale', 'Ações BR', 10, amount: 61240.3),
            row('KNRI11', 'Kinea Renda', 'FIIs', 10, amount: 27500),
            row('ITUB4', 'Itaú Unibanco', 'Ações BR', 12, amount: 27415.6),
          ],
        ),
        (
          'Bens e Direitos',
          [
            row('VALE3', 'Vale', 'Ações BR', 12, kind: 'Posição'),
            row('HGLG11', 'CSHG Logística', 'FIIs', 12, kind: 'Posição'),
          ],
        ),
        ('Rendimentos', [row('ITUB4', 'Itaú', 'Ações BR', 5, kind: 'JCP')]),
        ('Negócios', <TaxData>[]),
      ])
        {
          'title': title,
          'empty': 'Sem registros neste ano.',
          'csv': 'arquivo',
          'rows': rows,
        },
    ],
  };
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<void> open(
    WidgetTester tester,
    Future<TaxData> Function() respond, {
    required Size size,
    required bool dark,
    bool masked = false,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (getIt.isRegistered<TaxReportBloc>()) {
      await getIt.unregister<TaxReportBloc>();
    }
    getIt.registerFactory<TaxReportBloc>(() => taxBloc((_) => respond()));
    final portfolio = _Portfolio();
    when(() => portfolio.state).thenReturn(const PortfolioState());
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    final privacy = await testPrivacy();
    if (masked) await privacy.setMasked(true);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('capture'),
        child: MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: portfolio),
            BlocProvider<PrivacyCubit>.value(value: privacy),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: const Scaffold(body: TaxReportPage()),
          ),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(const Key('capture')),
      matchesGoldenFile('$_folder/$name.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> month(WidgetTester tester, String name) async {
    await tester.tap(find.text(name).first);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  for (final (width, dark) in [
    (1440.0, true),
    (1440.0, false),
    (800.0, true),
    (800.0, false),
    (390.0, true),
    (390.0, false),
  ]) {
    final tone = '${width.toInt()}_${dark ? 'escuro' : 'claro'}';
    testWidgets('IR $tone', (tester) async {
      await open(
        tester,
        () async => _report(),
        size: Size(width, width < 700 ? 4600 : 2700),
        dark: dark,
      );
      await month(tester, 'Out');
      await shoot(tester, 'ir_$tone');
    });
  }
  for (final (name, width, dark, opener, tab) in [
    ('ajustes_1440_claro', 1440.0, false, 'Ajustes fiscais', 'Retido e pago'),
    ('ajustes_390_escuro', 390.0, true, 'Ajustes fiscais', 'Prejuízos'),
    ('textos_1440_escuro', 1440.0, true, 'Copiar textos', 'Minha carteira'),
  ]) {
    testWidgets('IR $name', (tester) async {
      await open(
        tester,
        () async => _report(),
        size: Size(width, 900),
        dark: dark,
      );
      await tester.scrollUntilVisible(
        find.text(opener),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text(opener));
      await tester.pump();
      await month(tester, opener);
      await month(tester, tab);
      await shoot(tester, 'ir_$name');
    });
  }
  for (final (name, dark, masked, respond)
      in <(String, bool, bool, Future<TaxData> Function())>[
        ('oculto_390_escuro', true, true, () async => _report()),
        (
          'carregando_390_claro',
          false,
          false,
          () => Completer<TaxData>().future,
        ),
        (
          'falha_390_escuro',
          true,
          false,
          () async => throw DioException(requestOptions: RequestOptions()),
        ),
      ]) {
    testWidgets('IR $name', (tester) async {
      await open(
        tester,
        respond,
        size: const Size(390, 844),
        dark: dark,
        masked: masked,
      );
      await shoot(tester, 'ir_$name');
    });
  }
}
