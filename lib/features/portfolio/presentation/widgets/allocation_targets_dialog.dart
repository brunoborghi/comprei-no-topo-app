import 'package:comprei_no_topo_app/features/portfolio/domain/entities/target_precision.dart';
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

  double get _totalSum {
    var sum = 0.0;
    for (final c in _controllers.values) {
      sum += double.tryParse(c.text.replaceAll(',', '.')) ?? 0.0;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final total = _totalSum;
    final isValid =
        normalizeTargets({
          for (final e in _controllers.entries)
            e.key:
                double.tryParse(e.value.text.replaceAll(',', '.')) ??
                double.nan,
        }) !=
        null;

    return Dialog(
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
                Text('Metas de Alocação por Classe', style: t.sectionTitle),
                const SizedBox(height: 16),
                for (final assetClass in AssetClass.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(child: Text(assetClass.label, style: t.body)),
                        SizedBox(
                          width: 96,
                          child: TextField(
                            controller: _controllers[assetClass],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textAlign: TextAlign.right,
                            style: t.tableValue,
                            decoration: const InputDecoration(
                              suffixText: '%',
                              isDense: true,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total das metas', style: t.bodySemiBold),
                    Text(
                      '${total.toStringAsFixed(2)}%',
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: isValid
                          ? () {
                              final targets = <AssetClass, double>{
                                for (final assetClass in AssetClass.values)
                                  assetClass:
                                      double.tryParse(
                                        _controllers[assetClass]!.text
                                            .replaceAll(',', '.'),
                                      ) ??
                                      0.0,
                              };
                              widget.onSave(targets);
                              Navigator.of(context).pop();
                            }
                          : null,
                      child: const Text('Salvar Metas'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
