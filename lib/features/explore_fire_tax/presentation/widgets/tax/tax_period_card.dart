import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_format_helpers.dart';
import 'package:material_ui/material_ui.dart';

class TaxPeriodCard extends StatelessWidget {
  const TaxPeriodCard({super.key, this.data, this.onChanged});

  final TaxReportEntity? data;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final report = data;
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (context.findAncestorWidgetOfExactType<AppShell>() == null)
                  Text('Imposto de Renda', style: t.sectionTitle),
                Semantics(
                  header: true,
                  child: Text(
                    report == null
                        ? 'Consultando exercício…'
                        : 'Exercício ${report.exercise}',
                    style: t.headerTitle,
                  ),
                ),
                if (report != null && report.version != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (report.asOf case final String day)
                        'Até ${TaxFormatHelpers.formatDateBr(day)}',
                      if (report.calendar == null) report.version!,
                    ].join('  ·  '),
                    style: t.label,
                  ),
                ],
              ],
            ),
            SizedBox(
              width:
                  MediaQuery.sizeOf(context).width < 560 &&
                      report?.calendar != null
                  ? 128
                  : 188,
              child: report == null
                  ? const CntFieldWell(
                      label: 'Ano-calendário',
                      child: CntAreaSkeleton.custom(
                        label: 'Carregando exercício',
                        child: SizedBox(
                          height: 48,
                          child: Center(child: CntBone(.5, 14)),
                        ),
                      ),
                    )
                  : CntSelectField<int>(
                      label: 'Ano-calendário',
                      value: report.year,
                      options: {for (final y in report.years) y: '$y'},
                      onChanged: onChanged,
                    ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (report == null)
          const CntBone(1, 76)
        else if (report.calendar == null && report.notice != null)
          Text(report.notice!, style: t.label),
      ],
    );
  }
}
