import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class RiskRateExposure extends StatelessWidget {
  const RiskRateExposure({super.key, required this.rate});
  final Map rate;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final indexer = rate['indexer'];
    final curve = YieldCurveType.values
        .where((type) => type.contractValue == indexer)
        .firstOrNull;
    final duration = rate['duration'];
    final details = [
      curve?.label ?? indexer ?? 'Indexador não informado',
      if (rate['maturity'] != null)
        'Vencimento em ${CntFormat.dateBr(rate['maturity'])}'
      else
        'Vencimento não informado',
      if (duration is num)
        'Duração de ${CntFormat.decimal(duration.toDouble(), decimals: 2)} anos'
      else if (duration != null)
        '$duration anos'
      else
        'Sem duração observada',
      if (rate['vertex'] != null) rate['vertex'],
      if (rate['source'] != null) rate['source'],
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            children: [
              Text(rate['key'].toString(), style: t.bodySemiBold),
              if (duration is num && rate['impact200Bp'] != null)
                Text(
                  'Choque de +2 p.p. · ${CntFormat.percent(-2 * duration.toDouble(), decimals: 2)}',
                  style: t.labelSemiBold,
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(details.join(' · '), style: t.label),
        ],
      ),
    );
  }
}

class RiskDetailsCard extends StatelessWidget {
  const RiskDetailsCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.label,
    required this.open,
    required this.onToggle,
    required this.child,
  });
  final String title, subtitle, label;
  final bool open;
  final VoidCallback? onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final description = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: t.sectionTitle),
        const SizedBox(height: 5),
        Text(subtitle, style: t.label),
      ],
    );
    final toggle = TextButton.icon(
      onPressed: onToggle,
      icon: Icon(
        open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
        size: 16,
      ),
      label: Text('${open ? 'Ocultar' : 'Ver'} $label'),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            if (onToggle == null) return description;
            if (box.maxWidth < MediaQuery.textScalerOf(context).scale(620)) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [description, toggle],
              );
            }
            return Row(
              children: [
                Expanded(child: description),
                const SizedBox(width: 16),
                toggle,
              ],
            );
          },
        ),
        if (open) ...[const SizedBox(height: 16), child],
      ],
    );
  }
}

class CerradoDesktopRow extends StatelessWidget {
  const CerradoDesktopRow({
    super.key,
    required this.item,
    required this.note,
    required this.onNoteChanged,
  });

  final CerradoAssetAllocation item;
  final int note;
  final ValueChanged<int> onNoteChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final classColor =
        CntColors.assetClassColors[item.assetClass.label] ?? c.primary;
    final gap = item.gapPp.abs() < .05 ? 0.0 : item.gapPp;
    final gapColor = gap > .5
        ? c.warning
        : gap < -.5
        ? c.primary
        : c.textSecondary;

    return CntDataRow(
      inset: 12,
      divider: false,
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CntAssetMonogram(
                  ticker: item.ticker,
                  accentColor: classColor,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.ticker, style: t.bodySemiBold),
                      Text(
                        item.assetClass.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.micro,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Expanded(
                  child: CntSlider(
                    min: 1,
                    max: 10,
                    divisions: 9,
                    semanticFormatterCallback: (v) => 'Nota ${v.round()} de 10',
                    value: note.toDouble().clamp(1, 10),
                    onChanged: (v) => onNoteChanged(v.round()),
                  ),
                ),
                SizedBox(
                  width: 26,
                  child: Text(
                    '$note',
                    textAlign: TextAlign.right,
                    style: t.tableValue,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${CntFormat.decimal(item.currentWeightPct, decimals: 1)}%',
              textAlign: TextAlign.right,
              style: t.label.copyWith(fontFeatures: CntTheme.tabular),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${CntFormat.decimal(item.idealWeightPct, decimals: 1)}%',
              textAlign: TextAlign.right,
              style: t.tableValue,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${gap > 0 ? '+' : ''}${CntFormat.decimal(gap, decimals: 1)} p.p.',
              textAlign: TextAlign.right,
              style: t.labelSemiBold.copyWith(color: gapColor),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: item.suggestedContributionBrl > 0
                  ? CntMaskedValue(
                      AppFormatters.brl(item.suggestedContributionBrl),
                      placeholder: 'R\$ •••',
                      style: t.tableValue.copyWith(color: c.positive),
                    )
                  : Text('Sem aporte', style: t.micro),
            ),
          ),
          const SizedBox(width: 12),
          _ContributeButton(item: item),
        ],
      ),
    );
  }
}

class _ContributeButton extends StatelessWidget {
  const _ContributeButton({required this.item});
  final CerradoAssetAllocation item;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 44,
    child: IconButton(
      tooltip: 'Aportar em ${item.ticker}',
      icon: Icon(LucideIcons.plus, size: 18, color: context.cnt.primary),
      onPressed: () => QuickComposerSheet.show(
        context,
        initialTicker: item.ticker,
        initialAssetClass: item.assetClass,
      ),
    ),
  );
}

class CerradoMobileCard extends StatelessWidget {
  const CerradoMobileCard({
    super.key,
    required this.item,
    required this.note,
    required this.onNoteChanged,
  });

  final CerradoAssetAllocation item;
  final int note;
  final ValueChanged<int> onNoteChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final classColor =
        CntColors.assetClassColors[item.assetClass.label] ?? c.primary;
    final hasSuggestion = item.suggestedContributionBrl > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CntAssetMonogram(
              ticker: item.ticker,
              accentColor: classColor,
              size: 32,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.ticker, style: t.bodySemiBold),
                  Text(
                    '${CntFormat.percent(item.currentWeightPct, decimals: 1)} → ${CntFormat.percent(item.idealWeightPct, decimals: 1)}',
                    style: t.micro,
                  ),
                ],
              ),
            ),
            if (hasSuggestion)
              Flexible(
                child: CntMaskedValue(
                  AppFormatters.brl(item.suggestedContributionBrl),
                  placeholder: r'R$ •••',
                  style: t.tableValue.copyWith(color: c.positive),
                ),
              ),
            _ContributeButton(item: item),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text('Nota', style: t.micro),
            const SizedBox(width: 10),
            Expanded(
              child: CntSlider(
                padding: const EdgeInsets.symmetric(vertical: 8),
                min: 1,
                max: 10,
                divisions: 9,
                semanticFormatterCallback: (v) => 'Nota ${v.round()} de 10',
                value: note.toDouble().clamp(1, 10),
                onChanged: (v) => onNoteChanged(v.round()),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 56,
              child: Text(
                '$note/10',
                textAlign: TextAlign.right,
                style: t.tableValue,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
