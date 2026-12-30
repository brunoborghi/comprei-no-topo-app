import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// A frase que abre a página, primeiro item de `lead` em `CntPageScaffold`.
/// Aparece sempre: não depende de "Mostrar leitura dos gráficos". As frases vêm
/// de `cnt_leads.dart`.
class CntLeadLine extends StatelessWidget {
  const CntLeadLine(this.readout, {super.key, this.label});

  /// A frase, ou nulo quando não há o que dizer. Na lista de seções, um item
  /// vazio ainda deixaria o intervalo dele: escreva
  /// `lead: [?CntLeadLine.optional(frase), ...]`.
  static CntLeadLine? optional(CntReadout readout, {String? label}) =>
      readout.isEmpty ? null : CntLeadLine(readout, label: label);

  final CntReadout readout;

  /// Acima da frase, como "Gerado por IA".
  final String? label;

  @override
  Widget build(BuildContext context) {
    if (readout.isEmpty) return const SizedBox.shrink();
    final t = context.cntText;
    return CntReadingWidth(
      child: MergeSemantics(
        child: Semantics(
          header: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x2,
            children: [
              if (label case final label?) Text(label, style: t.label),
              Text(
                readout.text,
                textScaler: CntTextStyles.displayScaler(context),
                semanticsLabel: readout.spoken,
                style: t.lead,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
