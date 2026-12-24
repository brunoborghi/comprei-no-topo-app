import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/management_returns.dart';
import 'package:material_ui/material_ui.dart';

enum ManagementExample { daily, gap, legacy }

/// Isolated Widgetbook data. No production fallback uses this series.
class ManagementPreview extends StatelessWidget {
  const ManagementPreview(this.example, {super.key});
  final ManagementExample example;

  List<Map<String, dynamic>> _months({required bool daily}) {
    const periods = [
      '2025-10',
      '2025-11',
      '2025-12',
      '2026-01',
      '2026-02',
      '2026-03',
    ];
    const rates = [2.5, -1.3, 0.8, -0.65, 1.2, 0.46];
    const dietz = [2.42, -1.28, 0.83, -0.69, 1.17, 0.42];
    const withoutRdb = [3.05, -1.68, 0.72, -0.9, 1.62, 0.28];
    double? quota = 1;
    return List.generate(periods.length, (i) {
      final gap = daily && example == ManagementExample.gap && i == 2;
      final rate = daily ? rates[i] : withoutRdb[i];
      quota = gap || quota == null ? null : quota! * (1 + rate / 100);
      return <String, dynamic>{
        'month': periods[i],
        'returnPct': gap ? null : rate,
        'linkedPct': quota == null ? null : (quota! - 1) * 100,
        if (daily) 'dietzPct': gap ? null : dietz[i],
        'quality': gap ? 'unavailable' : 'estimated',
        'provisional': i == periods.length - 1,
        'estimates': <String, int>{
          if (!gap) 'known_payments_only': 2,
          if (i == 1) 'ledger_cost': 1,
          if (daily && i == 3) 'carried_price': 3,
        },
        'blockers': <String, int>{if (gap) 'missing_price': 2},
        if (!daily) ...{
          'linkedQuality': 'estimated',
          'instruments': 8,
          'deferredRdb': 2,
        },
      };
    });
  }

  @override
  Widget build(BuildContext context) => Material(
    color: context.cnt.canvas,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Rentabilidade gerencial · Dados fictícios',
          style: context.cntText.label,
        ),
        const SizedBox(height: 12),
        ManagementReturns(
          masked: false,
          initiallyExpanded: true,
          report: {
            'revision': 'exemplo-${example.name}',
            'through': '2026-03-17',
            'managementScope': {
              'scope': 'portfolio_ex_rdb',
              'managementOnly': true,
              'months': _months(daily: false),
            },
            if (example != ManagementExample.legacy)
              'dailyTwr': {
                'method': 'daily_twr',
                'scope': 'portfolio_including_rdb',
                'managementOnly': true,
                'rdbSource': 'investidor10',
                'months': _months(daily: true),
              },
          },
        ),
      ],
    ),
  );
}
