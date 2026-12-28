import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Uma classe da carteira em [CntAllocationBar].
@immutable
class CntAllocationPart {
  const CntAllocationPart({
    required this.label,
    required this.value,
    this.target,
    this.color,
  });

  final String label;

  /// Saldo em reais. O percentual sai da soma de todas as partes.
  final double value;

  /// Meta, de 0 a 100. Só em [CntAllocationBar.withTarget].
  final double? target;

  /// Padrão: a cor da classe [label].
  final Color? color;
}

/// A alocação em uma barra de 100%, com a legenda em lista. É a rosca em pouco
/// espaço. As partes seguem a ordem fixa das classes, e não a recebida.
class CntAllocationBar extends StatelessWidget {
  const CntAllocationBar({
    super.key,
    required this.parts,
    this.title = 'Alocação por classe',
    this.selected,
    this.onSelected,
    this.loading = false,
    this.compact = false,
  }) : _target = false;

  /// Com a meta numa segunda barra, fina, logo abaixo.
  const CntAllocationBar.withTarget({
    super.key,
    required this.parts,
    this.title = 'Alocação por classe',
    this.selected,
    this.onSelected,
    this.loading = false,
  }) : _target = true,
       compact = false;

  final List<CntAllocationPart> parts;

  /// Para o leitor de tela.
  final String title;

  /// Classe escolhida, pelo nome. Tocar nela de novo devolve nulo.
  final String? selected;
  final ValueChanged<String?>? onSelected;

  /// Primeira carga.
  final bool loading;

  /// A legenda corre em linha, só com o percentual. Para onde a tela já lista
  /// as classes com o valor de cada uma. Com os valores ocultos, o percentual
  /// sai, porque a lista ao lado também esconde o peso.
  final bool compact;
  final bool _target;

  @override
  Widget build(BuildContext context) => CntPending(
    loading: loading,
    label: 'Carregando $title',
    placeholder: const Column(
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x3,
      children: [
        CntBone(1, _Bar.height),
        CntShapedSkeleton.table(columns: [3, 2], rows: 4),
      ],
    ),
    child: _AllocationBar(this),
  );
}

typedef _Part = ({
  String label,
  double value,
  double percent,
  double? target,
  Color color,
});

class _AllocationBar extends StatefulWidget {
  const _AllocationBar(this.bar);
  final CntAllocationBar bar;

  @override
  State<_AllocationBar> createState() => _AllocationBarState();
}

class _AllocationBarState extends State<_AllocationBar> {
  /// Largura, sem a escala do texto, em que cabem nome, valor e percentual.
  static const _roomy = 240.0, _roomyTarget = 330.0;
  int? _active;

  void _activate(int? i) {
    if (i != _active) setState(() => _active = i);
  }

  @override
  void didUpdateWidget(_AllocationBar old) {
    super.didUpdateWidget(old);
    if (widget.bar.parts.length != old.bar.parts.length) _active = null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final bar = widget.bar, withTarget = bar._target;
    final masked = context.select<PrivacyCubit?, bool>(
      (cubit) => cubit?.state ?? false,
    );
    final ordered = inKeyOrder(
      bar.parts,
      (part) => part.label,
      c.assetClass.keys,
    );
    final shares = sharesOf(ordered.map((part) => part.value));
    double? target(CntAllocationPart part) =>
        withTarget && part.target?.isFinite == true && part.target! > 0
        ? part.target
        : withTarget
        ? 0
        : null;
    final parts = <_Part>[
      for (final (i, part) in ordered.indexed)
        if (shares[i] > 0 || (target(part) ?? 0) > 0)
          (
            label: part.label,
            value: part.value,
            percent: shares[i] * 100,
            target: target(part),
            color: part.color ?? c.assetClassColor(part.label),
          ),
    ];
    if (parts.isEmpty || shares.every((share) => share == 0)) {
      return const CntEmptyState(
        kind: CntEmptyKind.unavailable,
        size: CntStateSize.inline,
        title: 'Sem dados de alocação',
      );
    }
    final chosen = parts.indexWhere((part) => part.label == bar.selected);
    final active = _active != null && _active! < parts.length ? _active : null;
    final shown = active ?? (chosen < 0 ? null : chosen);
    void choose(int i) =>
        bar.onSelected?.call(i == chosen ? null : parts[i].label);
    String money(_Part part) =>
        masked ? moneyMask(CntCurrency.brl.symbol) : CntFormat.brl(part.value);
    String percent(double value) => CntFormat.percent(value, decimals: 1);

    final hideShare = bar.compact && masked;
    final items = CntChartItems(
      summary: hideShare
          ? '${bar.title}. Percentuais ocultos.'
          : _summary(parts),
      count: parts.length,
      describe: (i) => [
        parts[i].label,
        if (!hideShare) percent(parts[i].percent),
        if (parts[i].target case final target?) 'meta ${shortPercent(target)}',
      ].join(', '),
      active: active,
      onActive: _activate,
      initial: chosen < 0 ? 0 : chosen,
      onChoose: bar.onSelected == null ? null : choose,
      borderRadius: CntRadius.pills,
      child: _Bar(
        parts: parts,
        withTarget: withTarget,
        active: shown,
        onHover: _activate,
        onTap: (i) => bar.onSelected != null
            ? choose(i)
            : _activate(i == active ? null : i),
        clickable: bar.onSelected != null,
      ),
    );
    if (bar.compact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x1,
        children: [
          items,
          CntLegend(
            isolated: shown,
            items: [
              for (final part in parts)
                CntLegendItem(
                  label: part.label,
                  color: part.color,
                  percent: hideShare ? null : percent(part.percent),
                ),
            ],
          ),
        ],
      );
    }
    return CntChartData(
      columns: ['Classe', 'Valor', 'Atual', if (withTarget) 'Meta'],
      rows: [
        for (final part in parts)
          (
            part.label,
            [
              money(part),
              percent(part.percent),
              if (part.target case final target?) shortPercent(target),
            ],
          ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          items,
          LayoutBuilder(
            builder: (context, box) {
              final roomy =
                  box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
                  (withTarget ? _roomyTarget : _roomy);
              return CntLegend(
                layout: CntLegendLayout.list,
                isolated: shown,
                onHover: _activate,
                // O item sob o cursor já está isolado: nulo é ele mesmo.
                onIsolate: bar.onSelected == null
                    ? null
                    : (i) => choose(i ?? shown!),
                items: [
                  for (final part in parts)
                    CntLegendItem(
                      // Sem largura, o que o nome leva junto quebra de linha.
                      label: [
                        part.label,
                        if (!roomy && !masked) money(part),
                        if (!roomy && part.target != null)
                          'meta ${shortPercent(part.target!)}',
                      ].join(' · '),
                      color: part.color,
                      value: roomy ? money(part) : null,
                      masked: roomy && masked,
                      percent: [
                        percent(part.percent),
                        if (roomy && part.target != null)
                          'meta ${shortPercent(part.target!)}',
                      ].join(' · '),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _summary(List<_Part> parts) {
    final top = parts.reduce((a, b) => b.percent > a.percent ? b : a);
    final lead =
        '${widget.bar.title}. A maior parte é ${top.label}, com '
        '${shortPercent(top.percent)}.';
    if (!widget.bar._target) return lead;
    double gap(_Part part) => part.percent - (part.target ?? 0);
    final far = parts.reduce((a, b) => gap(b).abs() > gap(a).abs() ? b : a);
    if (withinTolerance(gap(far), 0)) return '$lead Todas estão na meta.';
    return '$lead A mais distante da meta é ${far.label}, '
        '${CntFormat.decimal(gap(far).abs(), decimals: 1)} p.p. '
        '${gap(far) > 0 ? 'acima' : 'abaixo'}.';
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.parts,
    required this.withTarget,
    required this.active,
    required this.onHover,
    required this.onTap,
    required this.clickable,
  });

  static const height = 12.0, target = 4.0;

  /// A parte em foco cresce isto na altura.
  static const grow = 2.0;

  final List<_Part> parts;
  final bool withTarget, clickable;
  final int? active;
  final ValueChanged<int?> onHover;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      List<(double, double)?> spans(double Function(_Part part) share) =>
          partSpans(
            [for (final part in parts) share(part)],
            width: box.maxWidth,
            gap: CntChartTheme.stackGap,
            min: CntChartTheme.stackGap,
          );
      final current = spans((part) => part.percent / 100);
      int? hit(double x) {
        int? near;
        var best = double.infinity;
        for (final (i, span) in current.indexed) {
          if (span == null) continue;
          final (from, to) = span;
          final gap = x < from
              ? from - x
              : x > to
              ? x - to
              : 0.0;
          if (gap < best) (best, near) = (gap, i);
        }
        return near;
      }

      return MouseRegion(
        cursor: clickable ? SystemMouseCursors.click : MouseCursor.defer,
        onHover: (event) => onHover(hit(event.localPosition.dx)),
        onExit: (_) => onHover(null),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: (event) {
            if (hit(event.localPosition.dx) case final i?) onTap(i);
          },
          child: Padding(
            // O alvo passa da barra, que é baixa.
            padding: const EdgeInsets.symmetric(vertical: CntSpace.x2),
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size(
                  box.maxWidth,
                  height + grow + (withTarget ? CntSpace.x1 + target : 0),
                ),
                painter: _BarPainter(
                  parts: parts,
                  current: current,
                  target: withTarget
                      ? spans((part) => (part.target ?? 0) / 100)
                      : null,
                  active: active,
                  theme: context.cntChart,
                  patterns: context.cnt.highContrast,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.parts,
    required this.current,
    required this.target,
    required this.active,
    required this.theme,
    required this.patterns,
  });

  final List<_Part> parts;
  final List<(double, double)?> current;
  final List<(double, double)?>? target;
  final int? active;
  final CntChartTheme theme;
  final bool patterns;

  @override
  void paint(Canvas canvas, Size size) {
    const mid = (_Bar.height + _Bar.grow) / 2;
    _row(canvas, current, mid, _Bar.height, grow: true);
    if (target case final target?) {
      _row(canvas, target, size.height - _Bar.target / 2, _Bar.target);
    }
  }

  void _row(
    Canvas canvas,
    List<(double, double)?> spans,
    double mid,
    double height, {
    bool grow = false,
  }) {
    final first = spans.indexWhere((span) => span != null);
    final last = spans.lastIndexWhere((span) => span != null);
    for (final (i, span) in spans.indexed) {
      if (span == null) continue;
      final full = height + (grow && i == active ? _Bar.grow : 0);
      final round = Radius.elliptical(full / 2, full / 2);
      final shape = RRect.fromLTRBAndCorners(
        span.$1,
        mid - full / 2,
        span.$2,
        mid + full / 2,
        topLeft: i == first ? round : Radius.zero,
        bottomLeft: i == first ? round : Radius.zero,
        topRight: i == last ? round : Radius.zero,
        bottomRight: i == last ? round : Radius.zero,
      );
      final color = active == null || active == i
          ? parts[i].color
          : CntChartTheme.fade(parts[i].color, CntOpacity.dimmed);
      canvas.drawRRect(shape, Paint()..color = color);
      if (patterns && grow) {
        paintAreaPattern(
          canvas,
          shape,
          CntChartTheme.classPattern[parts[i].label] ?? CntAreaPattern.solid,
          theme.inkOn(parts[i].color),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.active != active ||
      old.theme != theme ||
      old.patterns != patterns ||
      !listEquals(old.parts, parts) ||
      !listEquals(old.current, current) ||
      !listEquals(old.target, target);
}
