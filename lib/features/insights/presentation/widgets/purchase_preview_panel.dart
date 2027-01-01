import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart'
    show topPositionMinPct;
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/purchase_preview.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_number.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/purchase_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// O que a compra digitada muda na carteira. Informa e não bloqueia: não tem
/// botão nem pede confirmação. Uma linha sem dado não aparece.
class PurchasePreviewPanel extends StatelessWidget {
  const PurchasePreviewPanel(
    this.preview, {
    super.key,
    this.loadingHigh = false,
  });

  final PurchasePreview preview;

  /// A máxima de 52 semanas ainda está sendo lida.
  final bool loadingHigh;

  static String _change(PurchaseChange change) => change.before == null
      ? insightPct(change.after)
      : '${insightPct(change.before!)} → ${insightPct(change.after)}';

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final className = preview.classWeightPct;
    final target = preview.classTargetPct;
    final high = preview.belowHighPct;
    final rows = [
      _Row(
        label: PurchaseCopy.assetWeight,
        value: _Change(
          _change(preview.assetWeightPct),
          before: preview.assetWeightPct.before,
        ),
        markText: preview.crossesWeightLimit
            ? PurchaseCopy.crossing(preview.ticker, topPositionMinPct)
            : null,
      ),
      if (className != null)
        _Row(
          label: PurchaseCopy.classWeight(preview.className),
          value: _Change(_change(className), before: className.before),
          detail: target == null ? null : PurchaseCopy.target(target),
        ),
      if (preview.averagePriceBrl case final price?)
        _Row(
          label: PurchaseCopy.averagePrice,
          value: _Masked([
            if (price.before case final before?) CntFormat.brl(before),
            CntFormat.brl(price.after),
          ], mask: 'R\$ •••••'),
        ),
      if (preview.magicNumberPct case final magic?)
        _Row(
          label: CntTerm.cotasMaisUma.label,
          value: _Masked([
            if (magic.before case final before?) insightPct(before),
            insightPct(magic.after),
          ], mask: '•••••'),
        ),
      if (high != null)
        _Row(
          label: PurchaseCopy.belowHigh,
          value: Text(PurchaseCopy.distance(high)),
          markText: preview.nearHigh ? PurchaseCopy.nearHigh(preview) : null,
        )
      else if (loadingHigh)
        CntAreaSkeleton.custom(
          label: 'Carregando a máxima de 52 semanas',
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: CntSpace.x3),
            child: CntBone(.8, CntSpace.x4),
          ),
        ),
    ];
    return CntCardSurface(
      tone: CntCardTone.inset,
      child: insightStack(spacing: CntSpace.x2, [
        Semantics(
          header: true,
          child: Text(PurchaseCopy.title, style: t.sectionTitle),
        ),
        Text(
          PurchaseCopy.subtitle,
          style: t.caption.copyWith(color: context.cnt.textSecondary),
        ),
        insightStack(spacing: 0, [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) const CntDivider(),
            row,
          ],
        ]),
      ]),
    );
  }
}

/// Uma linha do painel, com a marca logo abaixo.
class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.detail,
    this.markText,
  });

  final String label;
  final Widget value;
  final String? detail, markText;

  @override
  Widget build(BuildContext context) => insightStack(spacing: 0, [
    CntKeyValue(label: label, value: value),
    if (detail case final detail?)
      Padding(
        padding: const EdgeInsets.only(bottom: CntSpace.x2),
        child: Text(
          detail,
          textAlign: TextAlign.end,
          style: context.cntText.caption.copyWith(
            color: context.cnt.textSecondary,
          ),
        ),
      ),
    if (markText case final text?)
      Padding(
        padding: const EdgeInsets.only(bottom: CntSpace.x3),
        child: CntNotice(
          type: CntNoticeType.warning,
          size: CntNoticeSize.sm,
          message: text,
        ),
      ),
  ]);
}

/// "8% → 11%", lido "de 8% para 11%".
class _Change extends StatelessWidget {
  const _Change(this.text, {required this.before});

  final String text;
  final double? before;

  @override
  Widget build(BuildContext context) => Text(
    text,
    semanticsLabel: before == null ? null : PurchaseCopy.spoken(text),
  );
}

/// Dinheiro, ou o que revela a quantidade: cada lado some com os valores ocultos,
/// e a seta fica.
class _Masked extends StatelessWidget {
  const _Masked(this.values, {required this.mask});

  final List<String> values;
  final String mask;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.end,
    spacing: CntSpace.x1,
    children: [
      for (final (i, value) in values.indexed) ...[
        if (i > 0) const Text('→', semanticsLabel: 'para'),
        CntMaskedValue(
          value,
          placeholder: mask,
          style: DefaultTextStyle.of(context).style,
        ),
      ],
    ],
  );
}
