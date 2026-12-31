import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart'
    show monthNames;
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// A frase que abre a página, primeiro item de `lead` em `CntPageScaffold`.
/// Aparece sempre: não depende de "Mostrar leitura dos gráficos". As frases vêm
/// de `cnt_leads.dart`.
///
/// A quebra não separa um número da unidade ou do que ele conta, não corta uma
/// oração depois da primeira palavra curta nem deixa uma palavra sozinha na última
/// linha.
class CntLeadLine extends StatelessWidget {
  const CntLeadLine(this.readout, {super.key, this.label});

  /// A frase, ou nulo quando não há o que dizer. Na lista de seções, um item
  /// vazio ainda deixaria o intervalo dele: escreva
  /// `lead: [?CntLeadLine.optional(frase), ...]`.
  static CntLeadLine? optional(CntReadout readout, {String? label}) =>
      readout.isEmpty ? null : CntLeadLine(readout, label: label);

  /// O lugar de uma linha da frase enquanto a tela carrega. Tem a altura do
  /// texto, para o conteúdo não descer quando ela chega.
  static Widget waiting({String label = 'Carregando a leitura'}) =>
      _WaitingLead(label);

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
                _bound(readout.text),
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

const _nbsp = '\u00A0';

/// A moeda, e o que vem depois do número: a unidade ou o que ele conta. Uma
/// palavra curta leva a seguinte: "R$ 440,6 mil", "8 compras", "2 a receber",
/// "9 de 12 meses".
final _currency = RegExp(r'(R\$|US\$) (?=\d)');
final _counted = RegExp(
  '(?<![^ $_nbsp])\\d(?:[\\d.,]*\\d)? (?:[a-zà-ü]{1,2} (?:[\\d.]+ )?)?(?=[a-zà-ü])',
);

/// O começo de uma oração, até a primeira palavra de três letras ou mais: "Em
/// travessia", "há 61 dias".
final _opening = RegExp('(?<=[.!?:;,] )(?:[A-Za-zÀ-ü]{1,2} )+');
final _day = RegExp('(\\d) de (?=(?:${monthNames.join('|')}))');

/// Junta à penúltima palavra a que ficaria sozinha na última linha. Um par mais
/// longo que isto não caberia inteiro no celular com o texto ampliado.
const _longestPair = 20;

String _joined(Match match) => match[0]!.replaceAll(' ', _nbsp);

String _bound(String text) {
  final bound = text
      .replaceAllMapped(_currency, (m) => '${m[1]}$_nbsp')
      .replaceAllMapped(_day, (m) => '${m[1]}${_nbsp}de$_nbsp')
      .replaceAllMapped(_counted, _joined)
      .replaceAllMapped(_opening, _joined);
  final last = bound.lastIndexOf(' ');
  if (last < 0 || bound.indexOf(_nbsp, last) >= 0) return bound;
  final pair = bound.lastIndexOf(' ', last - 1) + 1;
  return pair == 0 || bound.length - pair > _longestPair
      ? bound
      : bound.replaceRange(last, last + 1, _nbsp);
}

class _WaitingLead extends StatelessWidget {
  const _WaitingLead(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => CntReadingWidth(
    child: CntAreaSkeleton.custom(
      label: label,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          ExcludeSemantics(
            child: Text(
              ' ',
              style: context.cntText.lead,
              textScaler: CntTextStyles.displayScaler(context),
            ),
          ),
          CntBone(.6, CntTextStyles.displayScaler(context).scale(CntSpace.x5)),
        ],
      ),
    ),
  );
}
