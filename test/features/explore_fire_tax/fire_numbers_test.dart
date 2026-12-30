import 'dart:async';

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/fire_answer.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../support/cume_widths.dart';

/// Os números da Independência, fixados quando a conta ainda era feita no
/// `build`. Mudar de lugar não pode mudar nenhum.
void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets('carteira com meta', (tester) async {
    await _open(tester, _wallet);
    expect(_shown(tester), _expected['meta']);
    await tester.tap(find.text('10 anos'));
    await tester.pump(const Duration(seconds: 1));
    expect(_shown(tester), _expected['meta em 10 anos']);
  });

  testWidgets('valores ocultos', (tester) async {
    await _open(tester, _wallet, masked: true);
    expect(_shown(tester), _expected['ocultos']);
    await tester
        .element(find.byType(FireSimulatorPage))
        .read<PrivacyCubit>()
        .setMasked(false);
    await tester.pump(const Duration(seconds: 1));
    expect(_shown(tester), _expected['meta']);
  });

  testWidgets('sem saldo, sem aporte e sem renda por cota', (tester) async {
    await _open(tester, _poor);
    tester
        .widget<CntSliderField>(
          find.byWidgetPredicate(
            (w) => w is CntSliderField && w.label == 'Aporte mensal',
          ),
        )
        .onChangeEnd!(0);
    await tester.pump(const Duration(seconds: 1));
    expect(_shown(tester), _expected['zero']);
  });

  testWidgets('a carteira que muda atualiza tudo no mesmo quadro', (
    tester,
  ) async {
    final feed = await _open(tester, _poor);
    feed.emit(_state(_wallet));
    await tester.idle();
    await tester.pump();
    expect(_shown(tester), _expected['meta']);
  });
}

class _Source extends Cubit<PortfolioView> {
  _Source(super.initialState);
}

class _Refresh implements PortfolioRefresh {
  const _Refresh();
  @override
  void retry(PortfolioView origin) {}
  @override
  void reloadAfterImport(PortfolioView origin) {}
  @override
  void requestQuotes() {}
}

PortfolioState _state(PortfolioSnapshot snapshot) =>
    PortfolioState(status: PortfolioLoadStatus.ready, snapshot: snapshot);

Future<_Source> _open(
  WidgetTester tester,
  PortfolioSnapshot snapshot, {
  bool masked = false,
}) async {
  final source = _Source(_state(snapshot));
  addTearDown(() => unawaited(source.close()));
  await showCume(
    tester,
    MultiProvider(
      providers: [
        Provider<PortfolioFeed>.value(value: PortfolioFeed(source)),
        Provider<PortfolioRefresh>.value(value: const _Refresh()),
      ],
      child: _Rebuild(source),
    ),
    (width: 1440, scale: 1, dark: true, masked: masked),
    height: 3000,
  );
  await tester.pump(const Duration(seconds: 2));
  return source;
}

/// No app a carteira é um `BlocProvider`, que avisa a tela. Aqui o aviso é este.
class _Rebuild extends StatelessWidget {
  const _Rebuild(this.source);
  final _Source source;

  @override
  Widget build(BuildContext context) => BlocBuilder<_Source, PortfolioView>(
    bloc: source,
    builder: (context, _) => Provider<PortfolioFeed>.value(
      value: PortfolioFeed(source),
      updateShouldNotify: (_, _) => true,
      child: FireSimulatorPage(
        simulator: () => FireSimulatorCubit(const FireProjectionService()),
      ),
    ),
  );
}

PortfolioAssetEntity _asset(
  String ticker, {
  required double quantity,
  required double price,
  double? dy,
  double? received,
  double fx = 1,
}) => PortfolioAssetEntity(
  id: ticker,
  ownerId: 'teste',
  ticker: ticker,
  name: ticker,
  assetClass: AssetClass.acoesBr,
  sector: 'Exemplo',
  currency: CurrencyCode.brl,
  quantity: quantity,
  avgPrice: price,
  currentPrice: price,
  fxRate: fx,
  balanceBrl: quantity * price * fx,
  investedBrl: quantity * price * fx,
  dy12m: dy,
  totalDividendsBrl: received,
  createdAt: DateTime.utc(2026, 12, 28),
  updatedAt: DateTime.utc(2026, 12, 28),
);

final _wallet = PortfolioSnapshot(
  fire: decodeFireReference({
    'goal': {'monthlyIncomeBrl': 5000, 'swrPct': 5, 'revision': 1},
  }),
  assets: [
    _asset('VALE3', quantity: 900, price: 62, dy: 9.4),
    _asset('HGLG11', quantity: 97.5, price: 158.3, dy: 8.9),
    _asset('AAPL', quantity: 40, price: 210, dy: .5, fx: 5.37),
    _asset('WEGE3', quantity: 10, price: 40),
  ],
);

final _poor = PortfolioSnapshot(
  assets: [
    _asset('ZERO3', quantity: 0, price: 12, dy: 6),
    _asset('SDDY3', quantity: 0, price: 0, received: 80),
  ],
);

/// Tudo o que a tela mostra de projeção e de Magic Number. As datas contam a
/// partir de hoje.
List<String> _shown(WidgetTester tester) {
  final now = DateTime.now();
  final answer = tester
      .widget<FireAnswerPanel>(find.byType(FireAnswerPanel))
      .answer!;
  final strip = tester.widget<FireKpiStrip>(find.byType(FireKpiStrip));
  final kpis = strip.data!;
  final chart = tester
      .widgetList<CntFireProjectionChart>(find.byType(CntFireProjectionChart))
      .firstOrNull;
  final frame = tester.widget<CntChartFrame>(find.byType(CntChartFrame));
  final labels = chart == null
      ? frame.labels
      : [for (final p in chart.data) p.yearLabel];
  final last = labels.length - 1;
  List<double?> values(int i) => chart == null
      ? [for (final s in frame.series) s.at(i)]
      : [
          chart.data[i].baseBrl,
          chart.data[i].optimisticBrl,
          chart.data[i].conservativeBrl,
        ];
  expect(labels, [for (var i = 0; i <= last; i++) '${now.year + i}']);
  expect(kpis.baseMonth, FireAnswer.month(answer.years, now));
  String within(Finder area) => [
    for (final text in tester.widgetList<RichText>(
      find.descendant(of: area, matching: find.byType(RichText)),
    ))
      if (text.text.toPlainText() case final value
          when !RegExp('^[\uE000-\uF8FF\uFFFC]*\$').hasMatch(value))
        value.replaceAll('\u00A0', ' '),
  ].join(' | ');
  return [
    'resposta ${answer.contributionBrl} ${answer.neededBrl} '
        '${answer.balanceBrl} ${answer.progressPct} ${answer.years} '
        '${answer.horizonYears} ${answer.realReturnPct} '
        '${answer.withdrawalPct}',
    'indicadores ${kpis.fireNumberBrl} ${kpis.progressPct} '
        '${kpis.baseTimeLabel}; ${kpis.optimisticTimeLabel}; '
        '${kpis.finalMonthlyIncome}',
    if (chart != null) 'alvo ${chart.fireTargetBrl}',
    for (final i in [0, 1, last]) 'ano $i ${values(i).join(' ')}',
    'parcelas ${[for (final s in tester.widget<CntWaterfall>(find.byType(CntWaterfall)).steps) s.value].join(' ')}',
    for (final metric in find.byType(CntMetric).evaluate())
      if ((metric.widget as CntMetric).label.contains(' ao ano'))
        within(find.byElementPredicate((e) => e == metric))
            .replaceAll(RegExp(r' · \w{3}/\d{4}'), ''),
    for (final card in find.byType(CntCardSurface).evaluate())
      if (find
          .descendant(
            of: find.byElementPredicate((e) => e == card),
            matching: find.text('Registrar compra'),
          )
          .evaluate()
          .isNotEmpty)
        within(find.byElementPredicate((e) => e == card)),
  ];
}

const _expected = <String, List<String>>{
  'meta': [
    'resposta 3000.0 1200000.0 116742.25 9.728520833333333 15.083333333333334 30 6.5 5.0',
    'indicadores 1200000.0 9.728520833333333 15 anos e 1 mês; 13 anos e 3 meses; 16555.228670139226',
    'alvo 1200000.0',
    'ano 0 116742.25 116742.25 116742.25',
    'ano 1 161390.8022540994 164047.18512489044 158732.2504281656',
    'ano 30 3973254.8808334144 5992711.767194965 2678429.130992352',
    'parcelas 116742.25 1080000.0 2776512.6308334144 null',
    'Conservador · 4,5% ao ano | R\$ 2.678.429,13 | 17 anos e 7 meses',
    'Base · 6,5% ao ano | R\$ 3.973.254,88 | 15 anos e 1 mês',
    'Otimista · 8,5% ao ano | R\$ 5.992.711,77 | 13 anos e 3 meses',
    'VALE | VALE3 | Alcançado | 900 cotas de 128 | 703% | DY 9,40% · R\$ 5.245,20 por ano, estimado | Registrar compra',
    'HGLG | HGLG11 | Faltam 38 cotas | 97 cotas de 135 | 72% | DY 8,90% · R\$ 1.373,65 por ano, estimado | Registrar compra',
    'AAPL | AAPL | Faltam 2360 cotas | 40 cotas de 2400 | 2% | DY 0,50% · R\$ 225,54 por ano, estimado | Registrar compra',
  ],
  'meta em 10 anos': [
    'resposta 3000.0 1200000.0 116742.25 9.728520833333333 null 10 6.5 5.0',
    'indicadores 1200000.0 9.728520833333333 Não alcança em 10 anos; Não alcança em 10 anos; 2996.8695001350716',
    'alvo 1200000.0',
    'ano 0 116742.25 116742.25 116742.25',
    'ano 1 161390.8022540994 164047.18512489044 158732.2504281656',
    'ano 10 719248.6800324172 818515.6607466526 632724.1667850433',
    'parcelas 116742.25 360000.0 242506.43003241718 null',
    'Conservador · 4,5% ao ano | R\$ 632.724,17 | Não alcança em 10 anos',
    'Base · 6,5% ao ano | R\$ 719.248,68 | Não alcança em 10 anos',
    'Otimista · 8,5% ao ano | R\$ 818.515,66 | Não alcança em 10 anos',
    'VALE | VALE3 | Alcançado | 900 cotas de 128 | 703% | DY 9,40% · R\$ 5.245,20 por ano, estimado | Registrar compra',
    'HGLG | HGLG11 | Faltam 38 cotas | 97 cotas de 135 | 72% | DY 8,90% · R\$ 1.373,65 por ano, estimado | Registrar compra',
    'AAPL | AAPL | Faltam 2360 cotas | 40 cotas de 2400 | 2% | DY 0,50% · R\$ 225,54 por ano, estimado | Registrar compra',
  ],
  'ocultos': [
    'resposta 3000.0 1200000.0 116742.25 9.728520833333333 15.083333333333334 30 6.5 5.0',
    'indicadores 1200000.0 9.728520833333333 15 anos e 1 mês; 13 anos e 3 meses; 16555.228670139226',
    'ano 0 116742.25 116742.25 116742.25',
    'ano 1 161390.8022540994 164047.18512489044 158732.2504281656',
    'ano 30 3973254.8808334144 5992711.767194965 2678429.130992352',
    'parcelas 116742.25 1080000.0 2776512.6308334144 null',
    'Conservador · 4,5% ao ano | R\$ ••••• | ••• anos',
    'Base · 6,5% ao ano | R\$ ••••• | ••• anos',
    'Otimista · 8,5% ao ano | R\$ ••••• | ••• anos',
    'VALE | VALE3 | ••• cotas de 128 | •••% | DY 9,40% · R\$ ••••• por ano, estimado | Registrar compra',
    'HGLG | HGLG11 | ••• cotas de 135 | •••% | DY 8,90% · R\$ ••••• por ano, estimado | Registrar compra',
    'AAPL | AAPL | ••• cotas de 2400 | •••% | DY 0,50% · R\$ ••••• por ano, estimado | Registrar compra',
  ],
  'zero': [
    'resposta 0.0 2400000.0 0.0 0.0 null 30 6.5 4.0',
    'indicadores 2400000.0 0.0 Não alcança em 30 anos; Não alcança em 30 anos; 0.0',
    'alvo 2400000.0',
    'ano 0 0.0 0.0 0.0',
    'ano 1 0.0 0.0 0.0',
    'ano 30 0.0 0.0 0.0',
    'parcelas 0.0 0.0 0.0 null',
    'Conservador · 4,5% ao ano | R\$ 0,00 | Não alcança em 30 anos',
    'Base · 6,5% ao ano | R\$ 0,00 | Não alcança em 30 anos',
    'Otimista · 8,5% ao ano | R\$ 0,00 | Não alcança em 30 anos',
    'ZERO | ZERO3 | DY ou preço indisponível | Falta o período dos proventos para calcular | Registrar compra',
    'SDDY | SDDY3 | DY ou preço indisponível | Falta o período dos proventos para calcular | Registrar compra',
  ],
};
