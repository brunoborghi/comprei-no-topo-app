import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

/// A página que fala do assunto de um achado.
enum CntInsightArea { income, risk }

/// Um achado da Bússola já escrito, para outra tela citar sem conhecer a
/// funcionalidade.
final class CntInsightSignal extends Equatable {
  const CntInsightSignal({
    required this.id,
    required this.path,
    required this.text,
    required this.playfulText,
    this.attention = false,
    this.area,
    this.tickers = const {},
  });

  final String id;

  /// O texto curto do caminho: "VALE3 paga 32% menos".
  final String path;

  /// A frase, nas duas vozes.
  final String text, playfulText;

  /// Pede atenção. Falso, é só informação.
  final bool attention;
  final CntInsightArea? area;

  /// Os ativos de que ele fala.
  final Set<String> tickers;

  String textIn(CntVoiceCopy voice) => voice.playful ? playfulText : text;

  @override
  List<Object?> get props => [
    id,
    path,
    text,
    playfulText,
    attention,
    area,
    tickers,
  ];
}

/// Os pesos por setor de uma revisão da carteira, já lidos por outra tela.
typedef CntSectorWeights = ({
  String ownerId,
  int? revision,
  List<({String name, double weightPct})> sectors,
});

/// Os achados da carteira aberta, na ordem de prioridade. `lib/app` fornece,
/// acima do navegador: o Raio-X abre fora da moldura. Sem ele, não há achado e
/// nada ocupa espaço.
class CntInsightSignals extends InheritedWidget {
  const CntInsightSignals({
    super.key,
    required this.findings,
    this.onSectors,
    required super.child,
  });

  final List<CntInsightSignal> findings;

  /// Recebe o que a tela de Risco leu: os achados não pedem essa leitura.
  final ValueChanged<CntSectorWeights>? onSectors;

  /// Entrega [weights] aos achados, sem passar a depender deles.
  static void reportSectors(BuildContext context, CntSectorWeights weights) =>
      context
          .getInheritedWidgetOfExactType<CntInsightSignals>()
          ?.onSectors
          ?.call(weights);

  static List<CntInsightSignal> of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CntInsightSignals>()
          ?.findings ??
      const [];

  /// Os que falam de [ticker].
  static List<CntInsightSignal> ofAsset(BuildContext context, String ticker) {
    final code = ticker.trim().toUpperCase();
    return [
      for (final finding in of(context))
        if (finding.tickers.contains(code)) finding,
    ];
  }

  @override
  bool updateShouldNotify(CntInsightSignals oldWidget) =>
      !identical(findings, oldWidget.findings);
}
