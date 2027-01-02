import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/cnt_primitives.dart';

import 'package:comprei_no_topo_app/shared/showcase/showcase_portfolio.dart';

import '../core/widgets/cnt_analytical_charts.dart';

class SkeletonPreview extends StatefulWidget {
  const SkeletonPreview({super.key, required this.area});
  final SkeletonArea area;
  @override
  State<SkeletonPreview> createState() => _SkeletonPreviewState();
}

class _SkeletonPreviewState extends State<SkeletonPreview> {
  static const _chartHeight = 256.0;

  String mode = 'Carregando';
  bool paused = false;
  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final area = widget.area;
    final loaded = mode == 'Conteúdo';
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final wide = MediaQuery.sizeOf(context).width >= 840 * scale;
    final chart = area == SkeletonArea.overview || area == SkeletonArea.ledger;
    final rows = Column(
      children: [
        for (int i = 0; i < 6; i++) ...[
          _SampleRow(area: area, index: i, wide: wide),
          Divider(height: 1, color: c.borderSubtle),
        ],
      ],
    );
    return Scaffold(
      backgroundColor: c.canvas,
      body: CntLoadingHost(
        loading: !loaded,
        paused: paused,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 24 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Primeira carga  /  Dados fictícios', style: t.label),
              const SizedBox(height: 8),
              Text(area.title, style: t.bodyStrong),
              const SizedBox(height: 16),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final option in ['Carregando', 'Conteúdo'])
                    Semantics(
                      selected: mode == option,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: mode == option
                              ? c.primary
                              : c.textSecondary,
                          backgroundColor: mode == option
                              ? c.primarySoft
                              : null,
                          minimumSize: const Size(44, 44),
                        ),
                        onPressed: () {
                          setState(() => mode = option);
                        },
                        child: Text(option),
                      ),
                    ),
                  if (!MediaQuery.disableAnimationsOf(context))
                    Visibility(
                      visible: !loaded,
                      maintainState: true,
                      maintainAnimation: true,
                      maintainSize: true,
                      child: IconButton(
                        tooltip: paused
                            ? 'Retomar animação'
                            : 'Pausar animação',
                        onPressed: () {
                          setState(() => paused = !paused);
                        },
                        icon: Icon(
                          paused ? LucideIcons.play : LucideIcons.pause,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (chart)
                CntSectionCard(
                  title: area == SkeletonArea.overview
                      ? 'Evolução do patrimônio'
                      : 'Evolução mensal de proventos',
                  child: SizedBox(
                    height: _chartHeight,
                    child: !loaded
                        ? CntAreaSkeleton.custom(
                            area: area,
                            label: 'Carregando ${area.title}',
                            paused: paused,
                            child: const CntBone(1, 256),
                          )
                        : area == SkeletonArea.overview
                        ? const CntSummitChart(
                            data: showcaseWealth,
                            isMasked: false,
                            height: _chartHeight,
                          )
                        : CntStackedDividendsChart(
                            data: [
                              for (final m in const [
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
                              ])
                                MonthlyDividendBarPoint(
                                  monthLabel: m,
                                  received: m == 'Dez' ? 200 : 140,
                                  announced: m == 'Dez' ? 120 : 0,
                                  estimated: 0,
                                  prevYear: 0,
                                ),
                            ],
                            isMasked: false,
                            height: _chartHeight,
                          ),
                  ),
                )
              else if (loaded)
                rows
              else
                CntAreaSkeleton(area: area, paused: paused),
            ],
          ),
        ),
      ),
    );
  }
}

class _SampleRow extends StatelessWidget {
  const _SampleRow({
    required this.area,
    required this.index,

    required this.wide,
  });
  final SkeletonArea area;
  final int index;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final odd = index.isOdd;
    final ticker = [
      'ALFA3',
      'LUME11',
      'SOL4',
      'RIO3',
      'VALEZ11',
      'VENT3',
    ][index];
    final news = area == SkeletonArea.news;
    final calendar = area == SkeletonArea.calendar;
    final explore = area == SkeletonArea.explore;
    final metrics = switch (area) {
      SkeletonArea.explore => [
        'R\$ 24,90',
        '+1,23%',
        '6,40%',
        '12,5',
        'Comparar  ·  +',
      ],
      SkeletonArea.overview ||
      SkeletonArea.assets => ['R\$ 3.245,00', '+2,45%'],
      SkeletonArea.ledger => ['${12 + index} jun', 'R\$ 145,20'],
      SkeletonArea.news => <String>[],
      SkeletonArea.calendar => [odd ? '14h30' : '09h00'],
    };
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    Widget line(
      String text,
      double width, {
      bool secondary = false,
      bool end = false,
    }) => SizedBox(
      height:
          (secondary ? CntAreaSkeleton.smallLine : CntAreaSkeleton.line) *
          scale,
      child: Align(
        alignment: end ? Alignment.centerRight : Alignment.centerLeft,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: secondary ? t.label : t.bodyStrong,
        ),
      ),
    );
    final details = switch (area) {
      SkeletonArea.explore => odd ? 'Logística' : 'Energia',
      SkeletonArea.overview ||
      SkeletonArea.assets => odd ? 'FIIs · 80 cotas' : 'Ações · 120 ações',
      SkeletonArea.ledger => odd ? 'Dividendo' : 'Compra',
      SkeletonArea.news => 'Mercado  ·  há ${index + 1} h  ·  $ticker',
      SkeletonArea.calendar => odd ? 'Divulgação de resultados' : 'Data-com',
    };
    final largeText = scale > 1.3;
    final avatarSize = 40.0 * scale;
    final compact = !wide && metrics.length > 1;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: news ? CntSpace.x5 : CntSpace.x3),
      child: Column(
        children: [
          Row(
            children: [
              if (!news) ...[
                Container(
                  width: avatarSize,
                  height: avatarSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: fadedInk(c.primary, CntOpacity.iconFill),
                    borderRadius: calendar ? CntRadius.tags : CntRadius.pills,
                  ),
                  child: Text(
                    calendar ? '${12 + index}' : ticker.substring(0, 2),
                    style: t.bodyStrong,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: news ? 1 : 2,
                child: Column(
                  children: [
                    if (news) ...[
                      line(
                        odd ? 'Balanço trimestral' : 'Mercado nacional',
                        wide ? (odd ? 520 : 620) : 280,
                      ),
                      line(
                        odd ? 'Lucro cresce no período' : 'Bolsa fecha em alta',
                        wide ? 310 : 190,
                      ),
                    ] else
                      line(ticker, odd ? 72 : 58),
                    line(
                      details,
                      news
                          ? 180
                          : odd
                          ? 118
                          : 86,
                      secondary: true,
                    ),
                  ],
                ),
              ),
              if (!compact && !largeText)
                for (final value in metrics)
                  Expanded(child: line(value, odd ? 74 : 62, end: true)),
              if (compact && !largeText)
                Expanded(flex: 2, child: line(metrics.first, 82, end: true)),
            ],
          ),
          if (largeText && metrics.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final value in metrics) line(value, 86, end: true),
          ] else if (compact) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                for (final value in metrics.skip(1))
                  Expanded(
                    flex: explore && value == metrics.last ? 2 : 1,
                    child: line(
                      value,
                      explore ? 56 : 86,
                      secondary: true,
                      end: true,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
