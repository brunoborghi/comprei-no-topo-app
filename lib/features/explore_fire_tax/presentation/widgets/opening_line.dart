import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// A frase de abertura, com o intervalo até a seção seguinte. Ocupa sempre o
/// mesmo lugar na árvore: ela entra e sai sem refazer o que vem depois, como a
/// busca em que a pessoa digita. Sem frase e sem espera, não ocupa espaço.
class OpeningLine extends StatelessWidget {
  const OpeningLine(
    this.readout, {
    super.key,
    this.loading = false,
    this.tallest,
    this.spaced = true,
  });

  final CntReadout readout;

  /// Reserva uma linha até haver o que dizer.
  final bool loading;

  /// A forma mais longa da frase. Ela dá a altura, para a busca abaixo não mudar
  /// de lugar a cada resultado.
  final CntReadout? tallest;

  /// Falso onde quem recebe a frase já separa as seções.
  final bool spaced;

  @override
  Widget build(BuildContext context) {
    if (readout.isEmpty && !loading) return const SizedBox.shrink();
    final line = readout.isEmpty
        ? const Stack(
            alignment: Alignment.centerLeft,
            children: [
              BlankLead(),
              CntReadingWidth(child: CntBone(.6, CntSpace.x6)),
            ],
          )
        : SpokenLead(readout);
    return Padding(
      padding: EdgeInsets.only(
        bottom: spaced ? context.cntDensity.sectionGap : 0,
      ),
      child: tallest == null
          ? line
          : IndexedStack(children: [line, CntLeadLine(tallest!)]),
    );
  }
}

/// A frase que o leitor de tela repete quando muda: um nó só, com o cabeçalho.
class SpokenLead extends StatelessWidget {
  const SpokenLead(this.readout, {super.key});
  final CntReadout readout;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(liveRegion: true, child: CntLeadLine(readout)),
  );
}

/// O lugar de uma linha da frase, vazio. Sai do próprio texto, com o
/// arredondamento dele.
class BlankLead extends StatelessWidget {
  const BlankLead({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      ' ',
      style: context.cntText.lead,
      textScaler: CntTextStyles.displayScaler(context),
    ),
  );
}
