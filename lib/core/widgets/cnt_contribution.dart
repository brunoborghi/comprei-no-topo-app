import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Uma classe ou um ativo em [CntContribution].
@immutable
class CntContributionPart {
  const CntContributionPart(this.label, this.resultBrl);

  final String label;

  /// Resultado em reais. Nulo é posição sem preço: fica fora do desenho.
  final double? resultBrl;
}

/// De onde veio o resultado: uma barra por classe ou ativo, do maior ganho à
/// maior perda. Com valores ocultos, só o dinheiro some.
class CntContribution extends StatefulWidget {
  const CntContribution({
    super.key,
    required this.parts,
    this.title = 'Atribuição de resultado',
    this.heading = 'Classe',
    this.loading = false,
    this.onOpen,
  });

  final List<CntContributionPart> parts;

  /// Para o leitor de tela.
  final String title;

  /// Nome da primeira coluna da tabela: "Classe" ou "Ativo".
  final String heading;
  final bool loading;

  /// Abre a classe ou o ativo. "Outros" abre a tabela.
  final ValueChanged<String>? onOpen;

  @override
  State<CntContribution> createState() => _CntContributionState();
}

class _CntContributionState extends State<CntContribution> {
  /// Larguras sem a escala do texto. Abaixo de [_wide], a barra desce para a
  /// linha de baixo.
  static const _wide = 480.0, _name = 132.0, _value = 124.0;
  static const _bar = 10.0;

  final _table = ValueNotifier(false);
  int? _active;

  @override
  void dispose() {
    _table.dispose();
    super.dispose();
  }

  void _activate(int? i) {
    if (i != _active) setState(() => _active = i);
  }

  bool _opens(CntContributionRow row) =>
      row.members > 1 || widget.onOpen != null;

  void _open(CntContributionRow row) {
    if (row.members > 1) {
      _active = null;
      _table.value = true;
    } else {
      widget.onOpen?.call(row.label);
    }
  }

  static String _share(double? share) =>
      share == null ? '' : CntFormat.percent(share, decimals: 0);

  @override
  Widget build(BuildContext context) => CntPending(
    loading: widget.loading,
    label: 'Carregando ${widget.title}',
    placeholder: const CntShapedSkeleton.table(columns: [2, 4, 2]),
    child: _content(context),
  );

  Widget _content(BuildContext context) {
    final masked = context.select<PrivacyCubit?, bool>(
      (cubit) => cubit?.state ?? false,
    );
    final known = [
      for (final p in widget.parts)
        if (p.resultBrl?.isFinite ?? false)
          (label: p.label, value: p.resultBrl!),
    ];
    final unpriced = widget.parts.length - known.length;
    final rows = contributionRows(known);
    final readout = contributionReadout([
      for (final p in known) (name: p.label, value: p.value),
    ]);
    final note = context.cntText.caption.copyWith(
      color: context.cnt.textSecondary,
    );
    final notes = [
      if (mixedSigns(known.map((p) => p.value)))
        'As partes são sobre a soma dos ganhos',
      if (unpriced > 0)
        '${CntFormat.plural(unpriced, 'posição sem preço ficou', 'posições sem preço ficaram')} '
            'de fora',
    ];
    final footer = notes.isEmpty
        ? null
        : Text('${notes.join('. ')}.', style: note);
    if (rows.isEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [CntReadoutText(readout), ?footer],
      );
    }
    final shares = {
      for (final r in contributionRows(known, limit: known.length))
        r.label: r.share,
    };
    final all = [...known]..sort((a, b) => b.value.compareTo(a.value));
    final loss = rows.fold(0.0, (low, r) => math.min(low, r.value));
    final gain = rows.fold(0.0, (top, r) => math.max(top, r.value));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        ?CntReadoutText.optional(context, readout),
        CntChartData(
          table: _table,
          columns: [widget.heading, 'Resultado', 'Parte'],
          rows: [
            for (final p in all)
              (
                p.label,
                [
                  masked
                      ? moneyMask(CntCurrency.brl.symbol)
                      : CntFormat.brl(p.value),
                  shares[p.label] == null
                      ? CntFormat.missing
                      : _share(shares[p.label]),
                ],
              ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x2,
            children: [
              CntChartItems(
                summary: '${widget.title}. ${readout.spoken}',
                count: rows.length,
                describe: (i) => _describe(rows[i], masked),
                active: _active,
                onActive: _activate,
                onChoose: rows.any(_opens)
                    ? (i) {
                        if (_opens(rows[i])) _open(rows[i]);
                      }
                    : null,
                borderRadius: CntRadius.controls,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final scale = MediaQuery.textScalerOf(context).scale(1);
                    final wide = box.maxWidth / scale >= _wide;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, row) in rows.indexed)
                          _target(
                            context,
                            i,
                            row,
                            _line(context, row, loss, gain, wide, scale),
                          ),
                      ],
                    );
                  },
                ),
              ),
              ?footer,
            ],
          ),
        ),
      ],
    );
  }

  String _describe(CntContributionRow row, bool masked) => [
    row.members > 1 ? '${row.label}, ${row.members} somados' : row.label,
    row.value < 0 ? 'perda' : 'ganho',
    if (!masked) CntFormat.moneySpoken(row.value.abs()),
    if (row.share case final share?)
      _share(share).replaceAll(CntFormat.minus, 'menos '),
    if (row.members > 1) 'abre a tabela',
  ].join(', ');

  Widget _target(
    BuildContext context,
    int i,
    CntContributionRow row,
    Widget child,
  ) => MouseRegion(
    cursor: _opens(row) ? SystemMouseCursors.click : MouseCursor.defer,
    onEnter: (_) => _activate(i),
    onExit: (_) => _activate(null),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _opens(row)
          ? () {
              CntHaptics.selection();
              _open(row);
            }
          : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _active == i ? context.cnt.hover : null,
          borderRadius: CntRadius.tags,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: CntSize.touch),
          child: child,
        ),
      ),
    ),
  );

  Widget _line(
    BuildContext context,
    CntContributionRow row,
    double loss,
    double gain,
    bool wide,
    double scale,
  ) {
    final c = context.cnt, t = context.cntText;
    final name = Text(
      row.members > 1 ? '${row.label} (${row.members})' : row.label,
      style: t.labelStrong,
    );
    final share = Text(
      _share(row.share),
      style: t.caption.copyWith(color: c.textSecondary),
      textAlign: TextAlign.end,
    );
    final value = CntDelta.money(row.value);
    final bar = SizedBox(
      height: _bar,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _BarPainter(
            value: row.value,
            loss: loss,
            gain: gain,
            color: row.value < 0 ? c.negative : c.positive,
            axis: context.cntChart.zeroLine,
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: CntSpace.x1),
      child: wide
          ? Row(
              spacing: CntSpace.x3,
              children: [
                SizedBox(width: _name * scale, child: name),
                Expanded(child: bar),
                SizedBox(
                  width: _value * scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [value, share],
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x1,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: CntSpace.x2,
                  children: [
                    name,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: CntSpace.x2,
                      children: [
                        Flexible(child: value),
                        share,
                      ],
                    ),
                  ],
                ),
                bar,
              ],
            ),
    );
  }
}

/// A partir do zero: ganho para a direita, perda para a esquerda. O zero é o
/// mesmo em todas as linhas.
class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.value,
    required this.loss,
    required this.gain,
    required this.color,
    required this.axis,
  });
  final double value, loss, gain;
  final Color color, axis;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / (gain - loss);
    final zero = -loss * unit;
    final end = zero + value * unit;
    // Um valor pequeno ainda aparece, do lado certo.
    final shown = (end - zero).abs() < CntStroke.focus
        ? zero + CntStroke.focus * value.sign
        : end;
    final tip = CntRadius.tags.topLeft;
    canvas
      ..drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromPoints(Offset(zero, 0), Offset(shown, size.height)),
          topLeft: value < 0 ? tip : Radius.zero,
          bottomLeft: value < 0 ? tip : Radius.zero,
          topRight: value < 0 ? Radius.zero : tip,
          bottomRight: value < 0 ? Radius.zero : tip,
        ),
        Paint()..color = color,
      )
      ..drawLine(
        Offset(zero, 0),
        Offset(zero, size.height),
        Paint()
          ..color = axis
          ..strokeWidth = CntStroke.hairline,
      );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.value != value ||
      old.loss != loss ||
      old.gain != gain ||
      old.color != color ||
      old.axis != axis;
}
