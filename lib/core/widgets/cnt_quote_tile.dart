import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_sparkline.dart';
import 'package:material_ui/material_ui.dart';

enum _QuoteLayout { tile, row, chip }

/// Cotação de um índice ou de um ativo. É dado público: não se esconde.
class CntQuoteTile extends StatelessWidget {
  /// Cartão, com largura mínima de [minWidth].
  const CntQuoteTile({
    super.key,
    required this.label,
    this.name,
    required this.price,
    this.format = CntFormat.brl,
    this.change,
    this.sparkline,
    this.freshness,
    this.loading = false,
    this.previous = false,
    this.selected = false,
    this.onTap,
  }) : _layout = _QuoteLayout.tile;

  /// Linha de lista. O preço fica no tamanho do papel de texto, e o nome cede o
  /// espaço que faltar.
  const CntQuoteTile.row({
    super.key,
    required this.label,
    this.name,
    required this.price,
    this.format = CntFormat.brl,
    this.change,
    this.sparkline,
    this.freshness,
    this.loading = false,
    this.previous = false,
    this.selected = false,
    this.onTap,
  }) : _layout = _QuoteLayout.row;

  /// Só código e variação.
  const CntQuoteTile.chip({
    super.key,
    required this.label,
    required this.change,
    this.loading = false,
    this.previous = false,
    this.selected = false,
    this.onTap,
  }) : _layout = _QuoteLayout.chip,
       name = null,
       price = null,
       format = CntFormat.brl,
       sparkline = null,
       freshness = null;

  static const minWidth = 168.0;

  /// O que a linha guarda para o código antes de um preço extremo encolher.
  static const _labelMin = CntSpace.x16;

  final String label;
  final String? name;

  /// Nulo mostra "Indisponível".
  final double? price;

  /// Índice usa pontos no lugar de reais.
  final String Function(double value) format;

  /// Variação em percentual.
  final double? change;

  /// Ocupa [CntSparklineSize.table].
  final Widget? sparkline;

  /// Quando o dado não é do momento.
  final Widget? freshness;
  final bool loading;

  /// Preço de um pregão anterior: o selo toma o lugar da variação.
  final bool previous;
  final bool selected;
  final VoidCallback? onTap;
  final _QuoteLayout _layout;

  @override
  Widget build(BuildContext context) => switch (_layout) {
    _QuoteLayout.tile => _tile(context),
    _QuoteLayout.row => _row(context),
    _QuoteLayout.chip => _chip(context),
  };

  Widget _names(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: t.labelStrong.copyWith(color: c.textPrimary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (name != null)
          Text(
            name!,
            style: t.caption.copyWith(color: c.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }

  Widget _price(BuildContext context) {
    final t = context.cntText;
    final height = MediaQuery.textScalerOf(context)
        .scale(t.kpiSm.fontSize! * t.kpiSm.height!);
    return CntPending(
      loading: loading,
      label: 'Carregando $label',
      placeholder: SizedBox(width: minWidth / 2, child: CntBone(1, height)),
      child: _received(context),
    );
  }

  Widget _received(BuildContext context) {
    final t = context.cntText;
    final price = this.price;
    return price == null || !price.isFinite
        ? Text(
            'Indisponível',
            style: t.body.copyWith(color: context.cnt.textTertiary),
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: _layout == _QuoteLayout.row
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: CntRollingNumber(
              price,
              format: format,
              flash: _layout == _QuoteLayout.tile,
            ),
          );
  }

  Widget? _move() => loading || (price == null && _layout != _QuoteLayout.chip)
      ? null
      : previous
      ? const CntBadge('Anterior', variant: CntBadgeVariant.outline)
      : change == null
      ? null
      : CntDelta(
          change,
          variant: _layout == _QuoteLayout.chip
              ? CntDeltaVariant.inline
              : CntDeltaVariant.text,
        );

  Widget? get _spark => sparkline == null || loading || price == null
      ? null
      : ExcludeSemantics(
          child: SizedBox(
            width: CntSparklineSize.table.width,
            height: CntSparklineSize.table.height,
            child: sparkline,
          ),
        );

  Widget _tappable(Widget child, BorderRadius radius) => MergeSemantics(
    child: onTap == null
        ? child
        : Semantics(
            button: true,
            child: CntPressable(
              onTap: onTap,
              selected: selected,
              haptic: CntHapticLevel.selection,
              borderRadius: radius,
              child: child,
            ),
          ),
  );

  Widget _tile(BuildContext context) {
    final c = context.cnt;
    final move = _move();
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: minWidth),
      child: _tappable(
        Container(
          padding: const EdgeInsets.all(CntSpace.x3),
          decoration: CntShape.box(
            color: selected ? c.primarySoft : c.elevated,
            radius: CntRadius.panels,
            side: c.highContrast
                ? BorderSide(color: selected ? c.primary : c.borderStrong)
                : BorderSide.none,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: CntSpace.x2,
                children: [
                  Expanded(child: _names(context)),
                  ?_spark,
                ],
              ),
              SizedBox(height: context.cntDensity.labelGap),
              _price(context),
              if (move != null || freshness != null) ...[
                const SizedBox(height: CntSpace.x1),
                Wrap(
                  spacing: CntSpace.x2,
                  runSpacing: CntSpace.x1,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [?move, ?freshness],
                ),
              ],
            ],
          ),
        ),
        CntRadius.panels,
      ),
    );
  }

  Widget _row(BuildContext context) {
    final move = _move();
    return _tappable(
      Container(
        constraints: BoxConstraints(minHeight: context.cntDensity.rowMinHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: CntSpace.x3,
          vertical: CntSpace.x2,
        ),
        decoration: CntShape.box(
          color: selected ? context.cnt.primarySoft : null,
          radius: CntRadius.controls,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final spark = _spark;
            final reserved =
                MediaQuery.textScalerOf(context).scale(_labelMin) +
                CntSpace.x3 +
                (spark == null
                    ? 0
                    : CntSparklineSize.table.width + CntSpace.x3);
            return Row(
              spacing: CntSpace.x3,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [_names(context), ?freshness],
                  ),
                ),
                ?spark,
                // Sem fração fixa: o preço mede o que precisa.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: math.max(0, box.maxWidth - reserved),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [_price(context), ?move],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      CntRadius.controls,
    );
  }

  Widget _chip(BuildContext context) {
    final c = context.cnt;
    Widget body(Set<WidgetState> states) => Container(
      constraints: const BoxConstraints(minHeight: CntSize.controlSm),
      padding: const EdgeInsets.symmetric(
        horizontal: CntSpace.x3,
        vertical: CntSpace.x1,
      ),
      foregroundDecoration: CntShape.box(
        color: states.contains(WidgetState.pressed)
            ? c.pressed
            : states.contains(WidgetState.hovered)
            ? c.hover
            : null,
        radius: CntRadius.controls,
      ),
      decoration: CntShape.box(
        color: selected ? c.primarySoft : null,
        radius: CntRadius.controls,
        side: BorderSide(
          color: selected
              ? c.primaryBorder
              : c.highContrast
              ? c.borderStrong
              : c.borderSubtle,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CntSpace.x2,
        children: [
          Flexible(
            child: Text(
              label,
              style: context.cntText.labelStrong.copyWith(color: c.textPrimary),
            ),
          ),
          if (loading)
            const SizedBox(width: CntSpace.x10, child: CntBone(1, CntSpace.x3))
          else
            _move() ??
                Text(
                  '—',
                  semanticsLabel: 'Indisponível',
                  style: context.cntText.label.copyWith(color: c.textTertiary),
                ),
        ],
      ),
    );
    return MergeSemantics(
      child: onTap == null
          ? body(const {})
          : Semantics(
              button: true,
              selected: selected,
              child: CntTapTarget(
                onTap: onTap,
                builder: (_, states) => CntFocusRing(
                  focused: states.contains(WidgetState.focused),
                  child: body(states),
                ),
              ),
            ),
    );
  }
}
