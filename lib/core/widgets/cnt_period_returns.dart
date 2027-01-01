import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:material_ui/material_ui.dart';

/// Uma janela de [CntPeriodReturns]. Retornos em porcento.
@immutable
class CntPeriodReturn {
  const CntPeriodReturn(
    int this.months, {
    this.pct,
    this.cdiPct,
    this.ibovPct,
    this.note,
  });

  /// Desde a primeira compra.
  const CntPeriodReturn.sinceFirst({
    this.pct,
    this.cdiPct,
    this.ibovPct,
    this.note,
  }) : months = null;

  final int? months;
  final double? pct, cdiPct, ibovPct;

  /// Por que falta dado: "Faltam 2 meses fechados", "Sem dado em dez/2026".
  final String? note;

  String get label => months == null
      ? 'Desde a primeira compra'
      : CntFormat.plural(months!, 'mês', 'meses');

  /// Distância do CDI, em pontos percentuais.
  double? get gap => chartChange(cdiPct, pct)?.amount;
}

/// Fui melhor que o CDI e a bolsa em cada janela? Já é uma tabela, sem controle
/// dentro: não tem parada de teclado nem botão de dados. Só percentuais: nada
/// some com os valores ocultos.
class CntPeriodReturns extends StatelessWidget {
  const CntPeriodReturns({
    super.key,
    required this.name,
    required this.rows,
    this.title = 'Retorno por período',
    this.loading = false,
  });

  /// Nome da coluna do ativo.
  final String name;

  /// Da janela mais curta à mais longa. Na carga valem as cinco janelas padrão.
  final List<CntPeriodReturn> rows;

  /// Para o leitor de tela.
  final String title;
  final bool loading;

  static const _windows = [
    CntPeriodReturn(1),
    CntPeriodReturn(3),
    CntPeriodReturn(6),
    CntPeriodReturn(12),
    CntPeriodReturn.sinceFirst(),
  ];

  /// Abaixo desta largura, sem a escala do texto, cada janela vira um registro.
  static const _wide = 560.0;

  /// A barra da diferença e a menor largura dela, na lista.
  static const _bar = CntSpace.x1, _record = CntSpace.x16 * 1.5;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final rows = loading && this.rows.isEmpty ? _windows : this.rows;
    double? known(double? value) => value?.isFinite == true ? value : null;
    final cdi = loading || rows.any((r) => known(r.cdiPct) != null);
    final ibov = loading || rows.any((r) => known(r.ibovPct) != null);
    final reach = rows.fold(
      0.0,
      (top, r) => math.max(top, known(r.gap)?.abs() ?? 0),
    );
    // Sem o retorno do ativo, a janela não tem com o que comparar: o que falta
    // não é o índice, e o motivo está na nota da linha.
    final compared = rows.any((r) => known(r.pct) != null);
    final missing = [
      if (compared && !cdi) 'CDI',
      if (compared && !ibov) 'Ibovespa',
    ];
    final note = t.caption.copyWith(color: c.textSecondary);

    Widget value(double? pct) => loading
        ? const CntSkeleton(width: CntSpace.x12, height: CntSpace.x4)
        : CntDelta(pct);
    Widget gap(CntPeriodReturn row, {double? width}) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: CntSpace.x1,
      children: [
        loading
            ? const CntSkeleton(width: CntSpace.x12, height: CntSpace.x4)
            : CntDelta.points(row.gap),
        SizedBox(
          width: width ?? double.infinity,
          height: _bar,
          child: loading || known(row.gap) == null
              ? null
              : RepaintBoundary(
                  child: CustomPaint(
                    painter: _GapPainter(
                      reach == 0 ? 0 : row.gap! / reach,
                      color: row.gap! < 0 ? c.negative : c.positive,
                      axis: c.borderStrong,
                    ),
                  ),
                ),
        ),
      ],
    );
    Widget label(CntPeriodReturn row) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(row.label, style: t.labelStrong),
        if (row.note case final text? when !loading) Text(text, style: note),
      ],
    );
    String spoken(CntPeriodReturn row) {
      if (loading) return '${row.label}, carregando';
      String say(double? v) => known(v) == null
          ? 'sem dado'
          : CntFormat.percent(v!).replaceAll(CntFormat.minus, 'menos ');
      return [
        row.label,
        '$name ${say(row.pct)}',
        if (cdi) 'CDI ${say(row.cdiPct)}',
        if (ibov) 'Ibovespa ${say(row.ibovPct)}',
        ?pointsApart(
          known(row.pct),
          known(row.cdiPct),
          'do CDI',
          decimals: 1,
        )?.replaceAll('p.p.', 'pontos percentuais'),
        ?row.note,
      ].join(', ');
    }

    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
        final wide = box.maxWidth / scale >= _wide;
        Widget line(Widget first, List<Widget> others) => Row(
          spacing: CntSpace.x3,
          children: [
            Expanded(flex: 3, child: first),
            for (final cell in others)
              Expanded(
                flex: 2,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  heightFactor: 1,
                  child: cell,
                ),
              ),
          ],
        );
        final readout = periodReturnsReadout([
          for (final r in rows)
            (months: r.months, pct: r.pct, cdiPct: r.cdiPct),
        ]);
        final sentence = CntReadoutText.optional(context, readout);
        Text head(String text) => Text(text, textAlign: TextAlign.end);
        return Semantics(
          container: true,
          explicitChildNodes: true,
          label: loading
              ? 'Carregando $title'
              : sentence == null
              ? '$title. ${readout.spoken}'
              : title,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!loading && sentence != null) ...[
                sentence,
                const SizedBox(height: CntSpace.x3),
              ],
              if (wide)
                CntTableHeader(
                  child: line(const Text('Período'), [
                    head(name),
                    if (cdi) head('CDI'),
                    if (ibov) head('Ibovespa'),
                    if (cdi) head('Diferença para o CDI'),
                  ]),
                ),
              for (final row in rows)
                Semantics(
                  container: true,
                  label: spoken(row),
                  excludeSemantics: true,
                  child: CntDataRow(
                    dense: true,
                    child: wide
                        ? line(label(row), [
                            value(row.pct),
                            if (cdi) value(row.cdiPct),
                            if (ibov) value(row.ibovPct),
                            if (cdi) gap(row),
                          ])
                        : CntRecord(
                            title: Text(row.label),
                            trailing: cdi ? gap(row, width: _record) : null,
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: CntSpace.x3,
                                  children: [
                                    for (final (who, pct) in [
                                      (name, row.pct),
                                      if (cdi) ('CDI', row.cdiPct),
                                      if (ibov) ('Ibovespa', row.ibovPct),
                                    ])
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        spacing: CntSpace.x1,
                                        children: [Text(who), value(pct)],
                                      ),
                                  ],
                                ),
                                if (row.note case final text? when !loading)
                                  Text(text),
                              ],
                            ),
                          ),
                  ),
                ),
              if (missing.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: CntSpace.x2),
                  child: Text(
                    '${missing.join(' e ')} '
                    '${missing.length == 1 ? 'indisponível' : 'indisponíveis'} '
                    'agora.',
                    style: note,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Do centro para o lado do sinal. [part] vai de −1 a 1.
class _GapPainter extends CustomPainter {
  const _GapPainter(this.part, {required this.color, required this.axis});
  final double part;
  final Color color, axis;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.width / 2;
    final bar = Rect.fromPoints(
      Offset(middle, 0),
      Offset(middle + part * middle, size.height),
    );
    canvas
      ..drawRRect(CntRadius.pills.toRRect(bar), Paint()..color = color)
      ..drawRect(
        Rect.fromCenter(
          center: size.center(Offset.zero),
          width: CntStroke.hairline,
          height: size.height,
        ),
        Paint()..color = axis,
      );
  }

  @override
  bool shouldRepaint(_GapPainter old) =>
      old.part != part || old.color != color || old.axis != axis;
}
