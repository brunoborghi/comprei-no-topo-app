import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_format_helpers.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class TaxDashboard extends StatelessWidget {
  const TaxDashboard({
    super.key,
    required this.periods,
    required this.annualSales,
    required this.month,
    required this.choose,
    required this.sections,
    required this.pending,
    required this.switchTab,
    required this.reviewed,
    required this.total,
    required this.actions,
    this.balance,
    required this.hasDocuments,
  });

  final num? annualSales;
  final List<TaxCalendarMonthEntity> periods;
  final List<TaxSectionEntity> sections;
  final int month, pending, reviewed, total;
  final ValueChanged<int> choose, switchTab;
  final Widget actions;
  final Widget? balance;
  final bool hasDocuments;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final selected = periods.where((m) => m.month == month).firstOrNull;
    final sales = periods.fold<int>(0, (n, p) => n + p.sales);
    final maxSales = periods.fold<int>(1, (n, p) => p.sales > n ? p.sales : n);
    final selectedSales = selected?.sales ?? 0;
    final reviewCount = pending < 0 ? 0 : sections[pending].rows.length;
    final matches = pending < 0
        ? 0
        : sections.first.rows.where((r) => r.status == 'matched').length;

    return LayoutBuilder(
      builder: (context, box) {
        final contentWidth =
            (box.maxWidth >= 900 ? (box.maxWidth - 16) * .6 : box.maxWidth) -
            40;
        final cols = contentWidth >= 490
            ? 12
            : contentWidth >= 222
            ? 6
            : 4;
        final width = (contentWidth - 5 * (cols - 1)) / cols;
        final calendar = CntCardSurface(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.calendarDays,
                        color: c.primary,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text('Vendas em bolsa', style: t.sectionTitle),
                      ),
                    ],
                  ),
                  if (month != 0)
                    TextButton(
                      onPressed: () => choose(0),
                      child: const Text('Ver ano inteiro'),
                    )
                  else
                    Text(
                      'Brasil  /  ${periods.length} ${periods.length == 1 ? "mês" : "meses"}',
                      style: t.label,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    selected == null
                        ? (sales == 0
                              ? 'Sem vendas'
                              : TaxFormatHelpers.formatMoney(annualSales))
                        : selectedSales == 0
                        ? 'Sem vendas'
                        : TaxFormatHelpers.formatMoney(selected.recordedBrl),
                    style: t.kpiValue,
                  ),
                  Text(
                    selected == null
                        ? '$sales ${sales == 1 ? "venda" : "vendas"} no ano'
                        : '${TaxFormatHelpers.shortMonths[month - 1]}  ·  $selectedSales ${selectedSales == 1 ? "registro" : "registros"}',
                    style: t.labelSemiBold,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 5,
                runSpacing: 6,
                children: [
                  for (var m = 1; m <= 12; m++)
                    SizedBox(
                      width: width,
                      child: _MonthTile(
                        number: m,
                        chosen: month == m,
                        period: m <= periods.length ? periods[m - 1] : null,
                        peak: maxSales,
                        onTap: () => choose(m),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Selecione um mês para conferir as vendas e a apuração. Os eventos societários identificados ficam separados.',
                style: t.label,
              ),
            ],
          ),
        );
        final workflow = CntCardSurface(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text('Revisão anual', style: t.sectionTitle),
                  Text(
                    '$reviewed de $total',
                    style: t.bodySemiBold.copyWith(color: c.primary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Meter(
                ratio: total == 0 ? 0 : reviewed / total,
                color: c.primary,
              ),
              const SizedBox(height: 12),
              if (pending >= 0) ...[
                Text(
                  '$matches saldos sem diferença documental',
                  style: t.bodySemiBold,
                ),
                if (reviewCount > 0)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => switchTab(pending),
                      icon: Icon(
                        LucideIcons.circleAlert,
                        color: c.warning,
                        size: 16,
                      ),
                      label: Text('Resolver pendências ($reviewCount)'),
                    ),
                  ),
              ] else
                Text(
                  hasDocuments
                      ? 'Confira os saldos com os informes oficiais. As marcações de revisão valem para esta consulta.'
                      : 'Conferência de informes indisponível neste ano. Revise os registros com os documentos das instituições.',
                  style: t.body,
                ),
              const SizedBox(height: 12),
              actions,
              const SizedBox(height: 8),
              Text(
                'Conferência auxiliar  ·  Sem emissão de DARF',
                style: t.label,
              ),
            ],
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (box.maxWidth >= 900)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 3, child: calendar),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: workflow),
                  ],
                ),
              )
            else
              calendar,
            if (balance != null) ...[const SizedBox(height: 14), balance!],
            if (box.maxWidth < 900) ...[const SizedBox(height: 14), workflow],
          ],
        );
      },
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter({required this.ratio, required this.color});

  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: Container(
      height: 5,
      color: context.cnt.borderSubtle,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: ratio,
        child: ColoredBox(color: color, child: const SizedBox.expand()),
      ),
    ),
  );
}

class _MonthTile extends StatelessWidget {
  const _MonthTile({
    required this.number,
    required this.chosen,
    required this.period,
    required this.peak,
    required this.onTap,
  });

  final int number, peak;
  final bool chosen;
  final TaxCalendarMonthEntity? period;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final count = period?.sales;
    final month = TaxFormatHelpers.shortMonths[number - 1];
    final active = count != null;
    final info = !active
        ? 'Fora do período'
        : count == 0
        ? 'Sem vendas registradas'
        : '$count ${count == 1 ? "venda" : "vendas"} · ${TaxFormatHelpers.formatMoney(period?.recordedBrl)}';
    return Semantics(
      button: true,
      selected: chosen,
      enabled: active,
      label: '$month · $info',
      child: Tooltip(
        message: info,
        excludeFromSemantics: true,
        child: CntPressable(
          onTap: active ? onTap : null,
          enabled: active,
          selected: chosen,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            decoration: BoxDecoration(
              color: chosen ? c.primarySoft : c.fieldWell,
              border: Border.all(color: chosen ? c.primary : c.borderSubtle),
              borderRadius: BorderRadius.circular(9),
            ),
            child: ExcludeSemantics(
              child: Column(
                children: [
                  Text(
                    month,
                    style: t.labelSemiBold.copyWith(
                      color: chosen ? c.primary : c.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    child: Text(
                      active ? '$count' : '—',
                      style: t.bodySemiBold.copyWith(
                        color: chosen
                            ? c.primary
                            : count == 0 || !active
                            ? c.textSecondary
                            : c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _Meter(ratio: (count ?? 0) / peak, color: c.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TaxResourcesFooter extends StatelessWidget {
  const TaxResourcesFooter({super.key, required this.notice});

  final String? notice;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (notice != null) Text(notice!, style: context.cntText.label),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        children: [
          for (final link in TaxFormatHelpers.rfbLinks.entries)
            TextButton.icon(
              onPressed: () => openExternalArticle(context, link.value),
              icon: const Icon(LucideIcons.externalLink, size: 14),
              label: Text(link.key),
            ),
        ],
      ),
    ],
  );
}
