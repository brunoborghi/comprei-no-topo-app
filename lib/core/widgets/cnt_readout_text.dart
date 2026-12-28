import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:material_ui/material_ui.dart';

/// A frase que abre um gráfico ou um card analítico, com o dado principal em
/// destaque. O desenho vem depois, como evidência.
class CntReadoutText extends StatelessWidget {
  const CntReadoutText(this.readout, {super.key, this.maxLines});

  /// A frase da tela, ou nada quando a pessoa não a quer: quem usa não reserva o
  /// espaço dela e a leva ao leitor de tela. O aviso do que falta aparece sempre.
  static CntReadoutText? optional(BuildContext context, CntReadout readout) =>
      readout.notice || CntReadings.of(context)
      ? CntReadoutText(readout)
      : null;

  final CntReadout readout;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final text = readout.text, strong = readout.strong;
    final at = strong == null ? -1 : text.indexOf(strong);
    return Text.rich(
      at < 0
          ? TextSpan(text: text)
          : TextSpan(
              children: [
                TextSpan(text: text.substring(0, at)),
                TextSpan(
                  text: strong,
                  style: t.bodyStrong.copyWith(color: c.textPrimary),
                ),
                TextSpan(text: text.substring(at + strong!.length)),
              ],
            ),
      style: t.body.copyWith(color: c.textSecondary),
      semanticsLabel: readout.spoken,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
