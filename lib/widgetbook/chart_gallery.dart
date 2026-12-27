import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum ChartCase {
  wealth('Patrimônio', 'Patrimônio e capital aplicado em reais'),
  returns('Retorno', 'Retorno acumulado e referências em %'),
  allocation('Alocação', 'Composição por classe de ativo'),
  monthly('Renda mensal', 'Recebimentos, anúncios e estimativas em reais'),
  annual('Renda anual', 'Proventos por classe em reais'),
  comparison('Comparativo mensal', 'Recebimentos em reais por ano'),
  fundamentals(
    'Fundamentos',
    'DY e ROE em % · Valores negativos e indisponíveis',
  ),
  focus(
    'Focus',
    'Mediana semanal do IPCA em % · A série de 2028 tem uma lacuna',
  ),
  fire('Projeção FIRE', 'Cenários em reais de hoje · Meta de R\$ 800 mil'),
  rates('Curva de juros', 'Taxas por vencimento em meses · % ao ano'),
  flow('Fluxo de investidores', 'Saldo líquido por grupo em milhões de reais'),
  micro('Minigráficos', 'Histórico curto, constante e indisponível');

  const ChartCase(this.title, this.subtitle);
  final String title, subtitle;
}

class ChartGallery extends StatefulWidget {
  const ChartGallery({super.key, required this.example});
  final ChartCase example;
  @override
  State<ChartGallery> createState() => _ChartGalleryState();
}

class _ChartGalleryState extends State<ChartGallery> {
  static const months = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];
  static const change = [
    0.0,
    2.2,
    1.3,
    -1.5,
    2.8,
    4.1,
    3.6,
    7.4,
    9.3,
    8.1,
    10.9,
    13.5,
  ];
  final benchmarks = {BenchmarkSeriesKey.cdi, BenchmarkSeriesKey.ibov};
  int? selected;
  bool scenarios = true;
  bool empty = false;
  int period = 12;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final item = widget.example;
    final masked = context.watch<PrivacyCubit>().state;
    final personal = ![
      ChartCase.returns,
      ChartCase.fundamentals,
      ChartCase.focus,
      ChartCase.rates,
      ChartCase.flow,
      ChartCase.micro,
    ].contains(item);
    final decade = period == 120;
    final indices = List.generate(
      empty ? 0 : period,
      (i) => decade ? i : 12 - period + i,
    );
    String date(int i) =>
        decade ? '${months[i % 12]}/${2017 + i ~/ 12}' : months[i];
    double trend(int i) => decade
        ? i * 1.06 +
              math.sin(i * .33) * 9 +
              math.sin(i * 1.62) * 3 -
              (i >= 38 && i < 45 ? 25 : 0)
        : change[i];
    final monthly = [
      if (item == ChartCase.monthly || item == ChartCase.comparison)
        for (final i in indices)
          MonthlyDividendBarPoint(
            monthLabel: months[i],
            received: (i + 1) * 32.0 + change[i] * 18 + 76,
            announced: item == ChartCase.monthly && i >= 9 ? 95.0 : 0,
            estimated: item == ChartCase.monthly && i >= 10 ? 110.0 : 0,
            prevYear: 72 + i * 33.0,
          ),
    ];
    final width = MediaQuery.sizeOf(context).width;
    final height = width >= 768 ? 302.0 : 246.0;
    final graph = switch (item) {
      ChartCase.wealth => CntWealthEvolutionChart(
        height: height,
        isMasked: masked,
        data: [
          for (final i in indices)
            WealthPoint(
              label: date(i),
              invested: 240000 + i * 7200.0,
              wealth: decade && i >= 66 && i <= 69
                  ? null
                  : (240000 + i * 7200) * (1 + trend(i) / 100),
            ),
        ],
      ),
      ChartCase.returns => CntBenchmarkReturnChart(
        height: height,
        activeBenchmarks: benchmarks,
        data: [
          for (final i in indices)
            BenchmarkReturnPoint(
              label: date(i),
              personalPct: trend(i),
              cdiPct: i * .93,
              ipcaPct: i * .32,
              ibovPct: trend(i) * .78 + i * .13,
              ifixPct: i * .55,
              sp500Pct: trend(i) * .65 - i * .5,
              additional: {
                for (final b in BenchmarkSeriesKey.values)
                  b: trend(i) * b.index / 10,
              },
            ),
        ],
      ),
      ChartCase.monthly => CntStackedDividendsChart(
        height: height,
        data: monthly,
        isMasked: masked,
        selectedMonthIndex: selected,
        onMonthTapped: (i) => setState(() => selected = i),
      ),
      ChartCase.annual => CntAnnualDividendsChart(
        height: height,
        isMasked: masked,
        data: [
          if (!empty)
            for (int i = 0; i < 6; i++)
              AnnualDividendBarPoint(
                yearLabel: '${2021 + i}',
                acoesBr: 820 + i * 410.0,
                fiis: 370 + i * i * 95.0,
                stocksEua: 150 + i * 98.0,
              ),
        ],
      ),
      ChartCase.comparison => CntMonthlyComparisonBarChart(
        height: height,
        data: monthly,
        isMasked: masked,
        previousLabel: '2024',
        currentLabel: '2025',
      ),
      ChartCase.fundamentals => CntFundamentalsBarChart(
        height: height,
        primaryLabel: 'DY',
        secondaryLabel: 'ROE',
        valueSuffix: '%',
        data: [
          if (!empty)
            for (int i = 0; i < 5; i++)
              FundamentalBarItem(
                label: ['ALFA3', 'RIO4', 'SOL3', 'BRAV4', 'LUA3'][i],
                primaryValue: [4.3, 6.8, 2.8, 0.0, 5.2][i],
                secondaryValue: [12.5, 17.2, -4.7, null, 7.8][i],
              ),
        ],
      ),
      ChartCase.focus => CntFocusHistoryChart(
        height: height,
        unitSuffix: '%',
        data: [
          for (final i in indices)
            FocusHistoryPoint(
              label: 'S${i + 1}',
              value2026: 4.9 - change[i] * .05,
              value2027: 4.4 - change[i] * .04,
              value2028: i == 8 ? null : 4.05 - i * .025,
              value2029: 3.65 - i * .01,
            ),
        ],
      ),
      ChartCase.fire => CntFireProjectionChart(
        height: height,
        isMasked: masked,
        fireTargetBrl: 800000,
        showScenarios: scenarios,
        data: [
          if (!empty)
            for (int i = 0; i <= 20; i++)
              FireChartPoint(
                yearLabel: '${2026 + i}',
                baseBrl: 125000 + 14000 * i + 1280.0 * i * i,
                conservativeBrl: 125000 + 12000 * i + 920.0 * i * i,
                optimisticBrl: 125000 + 16000 * i + 1760.0 * i * i,
              ),
        ],
      ),
      ChartCase.allocation => allocation(context),
      ChartCase.rates => CntYieldCurveChart(
        data: [
          if (!empty)
            for (final i in [1, 3, 6, 12, 18, 24, 36, 48, 60, 120])
              (
                label: '${i}m',
                pre: 11.4 + i * .008,
                real: 6.9 - i * .006,
                implied:
                    100 *
                    ((1 + (11.4 + i * .008) / 100) /
                            (1 + (6.9 - i * .006) / 100) -
                        1),
              ),
        ],
      ),
      ChartCase.flow => CntInvestorFlowChart(
        data: [
          if (!empty)
            for (int i = 0; i < 12; i++)
              (
                date: months[i],
                foreign: (change[i] - 6) * 104.0,
                institutional: change[11 - i] * 51 - 132.0,
                individual: (i % 4 - 1) * 87.0,
              ),
        ],
      ),
      ChartCase.micro => Column(
        children: [
          for (final (name, points) in <(String, List<double>)>[
            ('Alta', change),
            ('Queda', change.reversed.toList()),
            ('Estável', [3, 3, 3]),
            ('5 pregões', [22.2, 23, 21.9, 22.3, 23.4]),
            ('Sem histórico', []),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Wrap(
                spacing: 20,
                runSpacing: 12,
                children: [
                  SizedBox(width: 132, child: Text(name, style: t.body)),
                  CntMicroSparkline(
                    values: points,
                    width: 112,
                    height: 32,
                    positive: name != 'Queda',
                  ),
                ],
              ),
            ),
        ],
      ),
    };
    return Scaffold(
      backgroundColor: c.canvas,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: width < 768 ? 12 : 24,
          vertical: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Dados fictícios', style: t.label),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (personal)
                      IconButton(
                        tooltip: masked ? 'Mostrar valores' : 'Ocultar valores',
                        icon: Icon(
                          masked ? LucideIcons.eye : LucideIcons.eyeOff,
                          size: 18,
                        ),
                        onPressed: () =>
                            context.read<PrivacyCubit>().setMasked(!masked),
                      ),
                    if (item != ChartCase.micro)
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: c.textSecondary,
                          textStyle: t.label,
                        ),
                        onPressed: () => setState(() {
                          empty = !empty;
                          selected = null;
                        }),
                        child: Text(
                          empty ? 'Restaurar série' : 'Simular vazio',
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            CntSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 16,
                    runSpacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: t.sectionTitle.copyWith(
                              fontSize: 22,
                              letterSpacing: -.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item == ChartCase.fire && masked
                                ? 'Cenários em reais de hoje'
                                : item.subtitle,
                            style: t.label,
                          ),
                        ],
                      ),
                      if ([
                        ChartCase.wealth,
                        ChartCase.monthly,
                        ChartCase.comparison,
                        ChartCase.returns,
                      ].contains(item))
                        CntChartTabs<int>(
                          items: [
                            (id: 6, label: '6 meses'),
                            (id: 12, label: '12 meses'),
                            if (item == ChartCase.wealth ||
                                item == ChartCase.returns)
                              (id: 120, label: '10 anos'),
                          ],
                          selected: period,
                          onChanged: (p) => setState(() {
                            period = p;
                            selected = null;
                          }),
                        ),
                      if (item == ChartCase.fire)
                        CntFilterChip(
                          label: 'Comparar cenários',
                          selected: scenarios,
                          onTap: () => setState(() => scenarios = !scenarios),
                        ),
                    ],
                  ),
                  SizedBox(height: width >= 768 ? 30 : 22),
                  graph,
                  if (item == ChartCase.returns) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: width >= 768 ? 14 : 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (width >= 768) Text('Comparar com', style: t.label),
                        for (final b in BenchmarkSeriesKey.values)
                          CntChartReference(
                            label: b.label,
                            color: b.colorFor(c),
                            selected: benchmarks.contains(b),
                            onTap: () => setState(() {
                              if (!benchmarks.remove(b)) benchmarks.add(b);
                            }),
                          ),
                      ],
                    ),
                  ],
                  if (decade && !empty && item == ChartCase.wealth) ...[
                    const SizedBox(height: 8),
                    Text(
                      '120 meses · Sem saldo de jul a out de 2022.',
                      style: t.label,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget allocation(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final parts = [
      for (final (label, p, color) in [
        ('Ações BR', 42.0, c.primary),
        ('FIIs', 28.0, c.info),
        ('Exterior', 19.0, c.positive),
        ('Renda fixa', 11.0, c.warning),
      ])
        AllocationSlice(
          label: label,
          percentage: p,
          valueBrl: p * 3200,
          color: color,
        ),
    ];
    void pick(int? i) => setState(() => selected = i);
    final ring = CntAllocationDonutChart(
      totalBrl: 320000,
      slices: empty ? [] : parts,
      selectedIndex: selected,
      onSliceTapped: pick,
      size: MediaQuery.sizeOf(context).width >= 768 ? 268 : 216,
    );
    if (empty) return ring;
    final list = Column(
      children: [
        for (int i = 0; i < parts.length; i++)
          CntPressable(
            onTap: () => pick(selected == i ? null : i),
            selected: selected == i,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              decoration: BoxDecoration(
                color: selected == i ? c.primarySoft : null,
                borderRadius: CntRadius.controls,
              ),
              child: Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: parts[i].color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(parts[i].label, style: t.body),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          borderRadius: CntRadius.controls,
                          minHeight: 4,
                          backgroundColor: c.borderSubtle,
                          color: parts[i].color,
                          value: parts[i].percentage / 100,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    '${parts[i].percentage.toInt()}%',
                    style: t.bodySemiBold.copyWith(
                      fontFeatures: CntTheme.tabular,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (_, box) => box.maxWidth >= 600
          ? Row(
              children: [
                ring,
                const SizedBox(width: 40),
                Expanded(child: list),
              ],
            )
          : Column(children: [ring, list]),
    );
  }
}
