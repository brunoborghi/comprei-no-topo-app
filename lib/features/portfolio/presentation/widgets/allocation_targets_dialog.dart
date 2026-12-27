import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/target_precision.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive editor for target allocation percentages across the 6 asset classes.
class AllocationTargetsDialog extends StatefulWidget {
  const AllocationTargetsDialog({
    super.key,
    required this.initialTargets,
    required this.onSave,
  });

  final Map<AssetClass, double> initialTargets;
  final ValueChanged<Map<AssetClass, double>> onSave;

  @override
  State<AllocationTargetsDialog> createState() =>
      _AllocationTargetsDialogState();
}

class _AllocationTargetsDialogState extends State<AllocationTargetsDialog> {
  late final Map<AssetClass, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final assetClass in AssetClass.values)
        assetClass: TextEditingController(
          text: (widget.initialTargets[assetClass] ?? 0.0).toStringAsFixed(2),
        ),
    };
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final values = {
      for (final entry in _controllers.entries)
        entry.key:
            double.tryParse(entry.value.text.replaceAll(',', '.')) ??
            double.nan,
    };
    final total = values.values
        .where((v) => v.isFinite)
        .fold(0.0, (sum, value) => sum + value);
    final isValid = normalizeTargets(values) != null;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: c.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.borderStrong, width: 1),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Metas por classe', style: t.sectionTitle),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, box) {
                    final width = box.maxWidth;
                    final two =
                        width >= MediaQuery.textScalerOf(context).scale(360);
                    return Wrap(
                      spacing: 14,
                      runSpacing: 12,
                      children: [
                        for (final assetClass in AssetClass.values)
                          SizedBox(
                            width: two ? (width - 14) / 2 : width,
                            child: CntFieldWell(
                              label: assetClass.label,
                              suffixText: '%',
                              errorText:
                                  targetUnits(values[assetClass]!) == null
                                  ? 'Use um valor de 0 a 100.'
                                  : null,
                              child: TextField(
                                controller: _controllers[assetClass],
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                textInputAction:
                                    assetClass == AssetClass.values.last
                                    ? TextInputAction.done
                                    : TextInputAction.next,
                                textAlign: TextAlign.right,
                                style: t.tableValue,
                                decoration: CntFieldWell.innerDecoration(
                                  context,
                                  hintText: '0,00',
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    Text('Total das metas', style: t.bodySemiBold),
                    Text(
                      CntFormat.percent(total),
                      style: t.tableValue.copyWith(
                        fontSize: 15,
                        color: isValid ? c.positive : c.negative,
                      ),
                    ),
                  ],
                ),
                if (!isValid) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Ajuste os valores para somar exatamente 100%.',
                      style: t.label.copyWith(color: c.negative),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                CntActionBar(
                  secondary: CntCancelButton(
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  primary: FilledButton(
                    onPressed: isValid
                        ? () {
                            widget.onSave(values);
                            Navigator.of(context).pop();
                          }
                        : null,
                    child: const Text('Salvar metas'),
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
