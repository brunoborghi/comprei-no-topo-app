import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:material_ui/material_ui.dart';

/// Em quantos meses do ano algo aconteceu, em doze pontos. Só contagem, então
/// não muda com os valores ocultos. Para ler mês a mês, use `CntMonthStrip`.
class CntMonthDots extends StatelessWidget {
  const CntMonthDots({
    super.key,
    required this.months,
    required this.label,
    this.through = 12,
  });

  /// Meses cheios, de 1 a 12.
  final Set<int> months;

  /// A leitura inteira: "Aporte em janeiro, março e abril".
  final String label;

  /// Último mês que já passou. Os seguintes ficam sem contorno.
  final int through;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: CntEntrance(
          builder: (_, progress) => ClipRect(
            clipper: RevealClipper(progress),
            child: Row(
              children: [
                for (var month = 1; month <= 12; month++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CntSpace.x0_5,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: CntSpace.x2,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: CntSize.controlSm,
                            ),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: months.contains(month)
                                      ? c.primary
                                      : null,
                                  border: months.contains(month)
                                      ? null
                                      : Border.all(
                                          color: month > through
                                              ? c.borderFaint
                                              : c.borderControl,
                                          width: CntStroke.emphasis,
                                        ),
                                ),
                              ),
                            ),
                          ),
                          MonthInitial(month),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Inicial do mês sob uma coluna de doze. Encolhe para caber.
class MonthInitial extends StatelessWidget {
  const MonthInitial(this.month, {super.key, this.strong = false});

  final int month;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        monthNames[month - 1][0].toUpperCase(),
        style: context.cntText.caption.copyWith(
          color: strong ? c.textPrimary : c.textSecondary,
        ),
      ),
    );
  }
}
