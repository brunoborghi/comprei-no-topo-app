import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:material_ui/material_ui.dart';

/// Proventos por ação nos últimos cinco anos e o que eles rendem sobre o preço de
/// hoje e sobre o custo. Provento por ação é público e os rendimentos são
/// percentuais: nada some com os valores ocultos.
class CntDividendLadder extends StatelessWidget {
  const CntDividendLadder({
    super.key,
    required this.years,
    required this.yieldPct,
    this.costYieldPct,
    this.unit = 'ação',
    this.currency = CntCurrency.brl,
    this.freshness,
    this.loading = false,
  });

  /// O desenho usa os cinco mais recentes. A frase conta até cinco intervalos
  /// entre anos fechados, então o sexto ajuda.
  final List<CntDividendYear> years;

  /// Proventos de 12 meses sobre o preço de hoje, em porcento.
  final double? yieldPct;

  /// Sobre o preço médio. Nulo sem posição, e a métrica não aparece.
  final double? costYieldPct;

  /// "cota" num fundo.
  final String unit;
  final CntCurrency currency;

  /// Um `CntFreshness`, no rodapé.
  final Widget? freshness;

  /// Primeira carga.
  final bool loading;

  static const _wide = 520.0, _side = 200.0, _maxBar = 40.0;

  @override
  Widget build(BuildContext context) => CntPending(
    loading: loading,
    label: 'Carregando proventos por $unit',
    placeholder: const CntShapedSkeleton.columns(
      height: CntChartTheme.heightCompact,
    ),
    child: LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
        final wide = box.maxWidth >= _wide * scale;
        final metrics = [
          _metric(CntTerm.rendimento12m, yieldPct),
          if (costYieldPct?.isFinite == true)
            _metric(CntTerm.rendimentoSobreCusto, costYieldPct),
          if (_growth() case (:final pct?, :final years))
            CntMetric(
              label: 'Crescimento ao ano',
              value: Text(
                CntFormat.percent(pct, decimals: 1, showPlusSign: true),
              ),
              caption: Text('Em ${CntFormat.plural(years, 'ano', 'anos')}'),
            ),
        ];
        final shown = dividendYears(years);
        Widget plot(double width) => shown.isEmpty
            ? CntReadoutText(dividendYearsReadout(years, unit: unit))
            : _board(context, shown, width, scale);
        if (!wide) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x4,
            children: [
              plot(box.maxWidth),
              CntStatStrip(children: metrics),
            ],
          );
        }
        final side = _side * scale;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x6,
          children: [
            Expanded(child: plot(box.maxWidth - side - CntSpace.x6)),
            SizedBox(
              width: side,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x5,
                children: metrics,
              ),
            ),
          ],
        );
      },
    ),
  );

  /// O número da frase, que pode estar escondida. Só com anos fechados.
  ({double? pct, int years}) _growth() => dividendGrowth(years);

  Widget _metric(CntTerm term, double? value) => CntMetric(
    term: term,
    value: value?.isFinite == true
        ? Text(CntFormat.percent(value!, decimals: 1))
        : const Text(CntFormat.missing, semanticsLabel: 'sem dado'),
  );

  String _money(double value) =>
      currency == CntCurrency.usd ? CntFormat.usd(value) : CntFormat.brl(value);

  Widget _board(
    BuildContext context,
    List<CntDividendYear> shown,
    double width,
    double scale,
  ) {
    final c = context.cnt, t = context.cntText;
    final theme = context.cntChart, ink = ChartInk(context);
    final value = t.labelStrong;
    final name = t.caption.copyWith(color: c.textSecondary);
    final figure = scale * value.fontSize! * value.height!;
    final foot = scale * name.fontSize! * name.height!;
    final height = CntChartTheme.heightFor(0, scale);
    final area = Rect.fromLTRB(
      0,
      figure + CntSpace.x1,
      width,
      height - foot - CntSpace.x2,
    );
    final slot = width / shown.length;
    final thickness = math.min(_maxBar, slot * (1 - CntChartTheme.barGapRatio));
    final high = shown.fold(0.0, (m, year) => math.max(m, year.total));
    double tall(double amount) => amount <= 0 || high <= 0
        ? 0
        : math.max(CntStroke.focus, amount / high * area.height);
    // Ano sem provento é um traço na base.
    Rect bar(int i) {
      final up = math.max(CntStroke.focus, tall(shown[i].total));
      return Rect.fromLTWH(
        (i + .5) * slot - thickness / 2,
        area.bottom - up,
        thickness,
        up,
      );
    }

    final readout = dividendYearsReadout(years, unit: unit);
    final expected = shown.any((year) => year.pending > 0);
    return ChartCellBoard(
      summary:
          'Proventos por $unit de ${shown.first.year} a ${shown.last.year}. '
          '${readout.spoken}',
      cells: [
        for (var i = 0; i < shown.length; i++)
          Rect.fromLTWH(i * slot, 0, slot, height),
      ],
      outlines: [for (var i = 0; i < shown.length; i++) bar(i)],
      idOf: (i) => shown[i].year,
      first: shown.length - 1,
      canvas: Size(width, height),
      describe: (i) => _describe(shown[i]),
      // Os valores já estão sobre as barras.
      reading: (context, _) => CntReadoutText.optional(context, readout),
      table: () => (
        columns: [
          'Ano',
          if (expected) ...['Recebido', 'A receber'],
          'Total',
        ],
        rows: [
          for (final year in shown)
            [
              '${year.year}',
              for (final amount in [
                if (expected) ...[year.received, year.pending],
                year.total,
              ])
                year.known ? _money(amount) : CntFormat.missing,
            ],
        ],
      ),
      legend: expected
          ? CntLegend(
              items: [
                CntLegendItem(label: 'Recebido', color: c.primary),
                CntLegendItem(
                  label: 'A receber',
                  color: c.primary,
                  mark: CntLegendMark.square,
                  hatched: true,
                ),
              ],
            )
          : null,
      freshness: freshness,
      painter: ChartCellPainter((canvas) {
        final fill = Paint()..color = c.primary;
        canvas.drawLine(
          area.bottomLeft,
          area.bottomRight,
          Paint()
            ..color = theme.zeroLine
            ..strokeWidth = CntStroke.hairline,
        );
        for (final (i, year) in shown.indexed) {
          final box = bar(i);
          final left = i * slot + CntSpace.x0_5, wide = slot - CntSpace.x1;
          void part(Rect box, {required bool top, required bool hatched}) {
            final shape = RRect.fromRectAndCorners(
              box,
              topLeft: top ? CntRadius.tags.topLeft : Radius.zero,
              topRight: top ? CntRadius.tags.topRight : Radius.zero,
            );
            if (!hatched) return canvas.drawRRect(shape, fill);
            paintHatch(canvas, shape, c.primary);
            canvas.drawRRect(
              shape.deflate(CntStroke.hairline / 2),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = CntStroke.hairline
                ..color = c.primary,
            );
          }

          if (year.known && year.total > 0) {
            final cut = year.pending <= 0
                ? box.top
                : year.received <= 0
                ? box.bottom
                : box.bottom - year.received / year.total * box.height;
            if (cut > box.top) {
              part(
                Rect.fromLTRB(box.left, box.top, box.right, cut),
                top: true,
                hatched: true,
              );
            }
            if (cut < box.bottom) {
              part(
                Rect.fromLTRB(box.left, cut, box.right, box.bottom),
                top: cut == box.top,
                hatched: false,
              );
            }
          } else if (year.known) {
            canvas.drawRect(box, Paint()..color = c.textSecondary);
          }
          ink
            ..number(
              canvas,
              year.known
                  ? TextSpan(text: CntFormat.decimal(year.total), style: value)
                  : TextSpan(text: CntFormat.missing, style: name),
              Rect.fromLTWH(
                left,
                (year.known ? box.top : area.bottom) - figure - CntSpace.x1,
                wide,
                figure,
              ),
            )
            ..number(
              canvas,
              TextSpan(text: '${year.year}', style: name),
              Rect.fromLTWH(left, area.bottom + CntSpace.x2, wide, foot),
            );
        }
      }, [...shown, width, height, ink, c]),
    );
  }

  String _describe(CntDividendYear year) => !year.known
      ? '${year.year}, sem dado'
      : year.pending <= 0
      ? '${year.year}, ${_money(year.total)} por $unit'
      : '${year.year}, ${_money(year.received)} recebido e '
            '${_money(year.pending)} a receber por $unit';
}
