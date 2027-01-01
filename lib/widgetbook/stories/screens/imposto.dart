import 'dart:async';
import 'dart:convert';

import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/repositories/tax_report_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Imposto de Renda. Os quatro painéis abrem pelos botões da própria página.
const impostoScreens = <ScreenStory>[
  ScreenStory('Imposto de Renda', [
    ScreenState('Pronto', _ready),
    ScreenState('Carregando', _loading),
    ScreenState('Atualizando o mesmo ano', _refreshing),
    ScreenState('Falha', _failed),
    ScreenState('Falha ao trocar de ano', _yearFailed),
    ScreenState('Ano sem apuração mensal', _plain),
    ScreenState('Sem DARF a pagar', _settled),
    ScreenState('Fundos Listados', _listedFunds),
    ScreenState('Sem conexão', _offline),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

Widget _ready(BuildContext _) => const TaxStory();
Widget _loading(BuildContext _) => const TaxStory(state: TaxStoryState.loading);
Widget _refreshing(BuildContext _) =>
    const TaxStory(state: TaxStoryState.refreshing);
Widget _failed(BuildContext _) => const TaxStory(state: TaxStoryState.failed);
Widget _yearFailed(BuildContext _) =>
    const TaxStory(state: TaxStoryState.yearFailed);
Widget _plain(BuildContext _) => const TaxStory(state: TaxStoryState.plain);
Widget _settled(BuildContext _) => const TaxStory(state: TaxStoryState.settled);
Widget _listedFunds(BuildContext _) =>
    const TaxStory(state: TaxStoryState.listedFunds);
Widget _offline(BuildContext _) => const TaxStory(state: TaxStoryState.offline);

enum TaxStoryState {
  ready,
  loading,
  refreshing,
  failed,
  yearFailed,
  plain,

  /// A guia de dezembro já foi paga.
  settled,

  /// Dezembro tem um FI-Infra com ganho e uma venda sem regra.
  listedFunds,
  offline,
}

/// A página de verdade, com uma consulta fictícia.
class TaxStory extends StatefulWidget {
  const TaxStory({super.key, this.state = TaxStoryState.ready});
  final TaxStoryState state;
  @override
  State<TaxStory> createState() => _TaxStoryState();
}

class _TaxStoryState extends State<TaxStory> {
  final _portfolio = _Portfolio();

  @override
  void dispose() {
    _portfolio.close();
    super.dispose();
  }

  TaxReportBloc _create() {
    final bloc = TaxReportBloc(QueryTaxReport(_Reports(widget.state)));
    // A segunda consulta parte da primeira, como na tela.
    final next = switch (widget.state) {
      TaxStoryState.refreshing => const TaxReportRequested(),
      TaxStoryState.yearFailed => const TaxReportRequested(year: 2024),
      _ => null,
    };
    if (next != null) {
      bloc.stream.firstWhere((s) => s.report != null).then((_) {
        if (!bloc.isClosed) bloc.add(next);
      }).ignore();
    }
    return bloc;
  }

  @override
  Widget build(BuildContext context) => ConnectionScope(
    signal: FixedConnection(offline: widget.state == TaxStoryState.offline),
    child: Provider<PortfolioFeed>.value(
      value: PortfolioFeed(_portfolio),
      child: TaxReportPage(create: _create),
    ),
  );
}

class _Portfolio extends Cubit<PortfolioView> {
  _Portfolio() : super(const PortfolioState());
}

/// Responde na hora, com os mesmos números. Guardar e conferir não mudam nada.
class _Reports implements TaxReportRepository {
  _Reports(this.state);
  final TaxStoryState state;
  int _reads = 0;

  @override
  bool get isCurrent => true;
  @override
  void cancelRead() {}
  @override
  void dispose() {}

  @override
  Future<Result<TaxReport>> read(int? year) {
    _reads++;
    if (state == TaxStoryState.loading ||
        state == TaxStoryState.refreshing && _reads > 1) {
      return Completer<Result<TaxReport>>().future;
    }
    if (state == TaxStoryState.failed ||
        state == TaxStoryState.yearFailed && _reads > 1) {
      return Future.value(const Err(NetworkFailure()));
    }
    return Future.value(
      Success(
        _report(
          year ?? 2025,
          plain: state == TaxStoryState.plain,
          settled: state == TaxStoryState.settled,
          listed: state == TaxStoryState.listedFunds,
        ),
      ),
    );
  }

  @override
  Future<Result<TaxReport>> reconcile(List<int> bytes) => read(2025);
  @override
  Future<Result<TaxReport>> save(TaxReport basis, TaxFields inputs) =>
      Future.value(Success(_report(basis.year)));
  @override
  Future<Result<TaxIllustration>> simulate(TaxScenario scenario) async =>
      const Success(
        TaxIllustration(
          result: 3200,
          exemptGain: 0,
          appliedLoss: 200,
          remainingLoss: 0,
          basis: 3000,
          ratePercent: 15,
          estimatedBeforeCredits: 450,
        ),
      );
}

TaxReport _report(
  int year, {
  bool plain = false,
  bool settled = false,
  bool listed = false,
}) {
  final fields = _payload(year, settled: settled);
  if (listed) _listFunds(fields);
  if (plain) {
    fields
      ..remove('calendar')
      ..remove('assessment')
      ..remove('annualSalesBrl');
  }
  return TaxReport(
    year: year,
    exercise: year + 1,
    revision: 7,
    asOf: DateTime(year, 12, 31),
    version: 'IRPF-08.v1',
    years: const [2026, 2025, 2024, 2023, 2022, 2021],
    fields: fields,
  );
}

/// Os campos de Fundos Listados, como a API os manda: com uma venda a conferir,
/// os totais do mês e a guia vêm nulos.
void _listFunds(TaxFields fields) {
  final assessment = fields['assessment']! as TaxFields;
  ((assessment['periods']! as List).last as TaxFields).addAll({
    'listedFunds': [
      _balance(
        'fi_infra',
        sales: 5000,
        cost: 4200,
        fees: 1,
        result: 799,
        exempt: 799,
      ),
      {
        ..._balance('review', sales: 3000, fees: 2),
        for (final key in [
          'cost',
          'result',
          'prior',
          'used',
          'remaining',
          'base',
          'estimate',
        ])
          key: null,
      },
    ],
    'result': null,
    'remaining': null,
    'estimate': null,
    'warnings': ['PART11 · tipo do fundo a conferir.'],
    'settlement': _settlement(withheld: 1.37, principal: null),
  });
  assessment['classNotices'] = [
    {
      'ticker': 'FNDO11',
      'assetClass': 'FIIs',
      'kind': 'fi-infra',
      'message': 'FNDO11 está em FIIs, mas o catálogo indica FI-Infra. O cálculo segue a regra dos FIIs até você mudar a classe do ativo.',
    },
  ];
}

/// Um mês de uma modalidade, com as contas da API já feitas.
TaxFields _balance(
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

TaxFields _settlement({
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

TaxFields _payload(int year, {bool settled = false}) {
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
  final periods = <int, (List<TaxFields>, TaxFields)>{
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
      _settlement(
        withheld: 1.37,
        creditUsed: 1.37,
        principal: 662.72,
        paid: settled ? 662.72 : null,
      ),
    ),
  };
  num sum(List<TaxFields> rows, String key) =>
      rows.fold<num>(0, (n, row) => n + (row[key] as num));
  TaxFields row(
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
            'date': '$year-${'$month'.padLeft(2, '0')}-12',
            'recordedBrl': amount,
            'feesBrl': 2.1,
            'status': 'Confirmado',
          },
        ],
    },
  };
  return {
    'year': year,
    'exercise': year + 1,
    'years': [2026, 2025, 2024, 2023, 2022, 2021],
    'version': 'IRPF-08.v1',
    'revision': 7,
    'asOf': '$year-12-31',
    'notice': 'Exercício sem regra homologada para declaração. Revisão necessária. Estimativas para residentes no Brasil, antes de créditos e IRRF. Sem emissão de DARF. Confira os informes oficiais.',
    'reconciliationTemplate': jsonEncode({
      'year': year,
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
          <String, Object?>{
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
      'choices': [
        for (final (id, day, ticker, kind) in [
          ('t1', '12/01', 'VALE3', 'Venda'),
          ('t2', '12/03', 'ITUB4', 'Venda'),
          ('t3', '02/10', 'VALE3', 'Compra'),
        ])
          {
            'transaction': id,
            'label': '$day/$year · $ticker · $kind · 100 un.',
            'recordedFee': 0,
            'sameDay': false,
          },
      ],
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
        ('Negócios', <TaxFields>[]),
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
