import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';

/// Barra de progresso ou de peso.
class CntProgress extends StatefulWidget {
  /// Andamento de 0 a 1. Nulo quando não se sabe quanto falta.
  const CntProgress(
    this.value, {
    super.key,
    required this.label,
    this.detail,
    this.target,
    this.tone = CntTone.brand,
    this.color,
    this.mini = false,
  }) : _weight = null;

  /// Tamanho relativo ao maior item da lista. [text] é o valor lido, como em
  /// "12,4% da carteira". Some com valores ocultos.
  const CntProgress.weight(
    double value, {
    super.key,
    required double max,
    required String text,
    this.tone = CntTone.brand,
    this.color,
    this.mini = false,
  }) : value = max > 0 ? value / max : 0,
       label = text,
       detail = null,
       target = null,
       _weight = text;

  final double? value;

  /// Nome no leitor de tela, e acima da barra quando há [detail].
  final String label;

  /// À direita do nome: "R$ 184 mil de R$ 1,2 mi · 15%". Dinheiro da carteira
  /// vai em `CntMaskedValue`. Acima de 100%, mostre o número real aqui.
  final Widget? detail;

  /// Marca de meta, de 0 a 1.
  final double? target;
  final CntTone tone;

  /// Cor de uma classe, no lugar de [tone].
  final Color? color;

  /// Para dentro de uma tabela.
  final bool mini;
  final String? _weight;

  @override
  State<CntProgress> createState() => _CntProgressState();
}

class _CntProgressState extends State<CntProgress> {
  static const _segment = .32;

  /// A primeira subida é lenta. As atualizações, não.
  bool _updated = false;

  @override
  void didUpdateWidget(CntProgress old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) _updated = true;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, motion = CntMotion.of(context);
    final CntProgress(:target, :mini, :detail, :label) = widget;
    final weight = widget._weight != null;
    final hidden =
        weight &&
        context.select<PrivacyCubit?, bool>((cubit) => cubit?.state ?? false);
    final value = widget.value?.isFinite == true
        ? widget.value!.clamp(0.0, 1.0)
        : null;
    final height = mini ? CntSpace.x1 : CntSize.progress;
    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.color ?? widget.tone.ink(c),
        borderRadius: CntRadius.pills,
      ),
      child: const SizedBox.expand(),
    );
    Widget fill(double width, {AlignmentGeometry? at, required Widget child}) =>
        Align(
          alignment: at ?? AlignmentDirectional.centerStart,
          child: FractionallySizedBox(widthFactor: width, child: child),
        );
    final still =
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled;
    Widget track = ClipRRect(
      borderRadius: CntRadius.pills,
      child: DecoratedBox(
        position: DecorationPosition.background,
        decoration: BoxDecoration(
          color: c.highContrast ? c.card : c.elevated,
          borderRadius: CntRadius.pills,
          border: c.highContrast ? Border.all(color: c.borderStrong) : null,
        ),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: value != null
              ? TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: value),
                  duration: _updated ? motion.base : motion.deliberate,
                  curve: CntMotion.standard,
                  builder: (_, width, child) => fill(width, child: child!),
                  child: bar,
                )
              : still
              ? fill(_segment, at: Alignment.center, child: bar)
              : CntLoadingLoop(
                  period: CntMotion.regular.skeleton,
                  child: fill(_segment, child: bar),
                  builder: (_, phase, child) => FractionalTranslation(
                    translation: Offset(phase * (1 + _segment) - _segment, 0),
                    child: child,
                  ),
                ),
        ),
      ),
    );
    if (hidden) track = SizedBox(height: height, width: double.infinity);
    if (target != null) {
      track = Stack(
        alignment: Alignment.center,
        children: [
          track,
          SizedBox(
            height: CntSpace.x3,
            width: double.infinity,
            child: Align(
              alignment: AlignmentDirectional(
                target.clamp(0.0, 1.0) * 2 - 1,
                0,
              ),
              child: ColoredBox(
                color: c.textPrimary,
                child: const SizedBox(
                  width: CntStroke.focus,
                  height: CntSpace.x3,
                ),
              ),
            ),
          ),
        ],
      );
    }
    final reading = weight
        ? Semantics(label: hidden ? maskedValueLabel : label, child: track)
        : value == null
        ? Semantics(label: label, child: track)
        : Semantics(
            container: true,
            role: SemanticsRole.progressBar,
            label: label,
            value: '${(value * 100).round()}%',
            minValue: '0',
            maxValue: '100',
            child: track,
          );
    final painted = RepaintBoundary(child: reading);
    if (detail == null) return painted;
    final t = context.cntText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x1_5,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CntSpace.x3,
          children: [
            // A barra já diz o nome.
            ExcludeSemantics(child: Text(label, style: t.label)),
            DefaultTextStyle(
              style: t.labelStrong.copyWith(fontFeatures: CntTheme.tabular),
              child: detail,
            ),
          ],
        ),
        painted,
      ],
    );
  }
}

/// Uma parte de [CntSplitBar].
class CntSplitPart {
  const CntSplitPart({
    required this.label,
    required this.value,
    required this.color,
    this.text,
  });

  final String label;
  final double value;
  final Color color;

  /// Na legenda. Padrão: o percentual da parte.
  final String? text;
}

/// Um todo dividido em duas a quatro partes, com legenda. Para mais partes, use
/// a barra de alocação.
class CntSplitBar extends StatelessWidget {
  const CntSplitBar({super.key, required this.parts, this.private = true})
    : assert(parts.length >= 2 && parts.length <= 4);

  final List<CntSplitPart> parts;

  /// Some com valores ocultos. Dado de mercado é público: passe `false`.
  final bool private;

  /// Parte menor que isso continua visível, e o número real fica na legenda.
  static const minShare = .02;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final hidden =
        private &&
        context.select<PrivacyCubit?, bool>((cubit) => cubit?.state ?? false);
    final total = parts.fold(0.0, (sum, part) => sum + math.max(0, part.value));
    double share(CntSplitPart part) =>
        total > 0 ? math.max(0, part.value) / total : 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: CntRadius.pills,
            child: SizedBox(
              height: CntSpace.x2,
              child: hidden || total == 0
                  ? ColoredBox(
                      color: c.elevated,
                      child: const SizedBox.expand(),
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CntSpace.x0_5,
                      children: [
                        for (final part in parts)
                          if (share(part) > 0)
                            Expanded(
                              flex: (math.max(share(part), minShare) * 10000)
                                  .round(),
                              child: ColoredBox(color: part.color),
                            ),
                      ],
                    ),
            ),
          ),
        ),
        CntLegend(
          items: [
            for (final part in parts)
              CntLegendItem(
                label: part.label,
                color: part.color,
                value: hidden
                    ? '•••'
                    : part.text ??
                          CntFormat.percent(share(part) * 100, decimals: 1),
                masked: hidden,
              ),
          ],
        ),
      ],
    );
  }
}
