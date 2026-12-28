import 'package:flutter/widgets.dart';

/// Os lugares em que o humor do nome aparece (`assinatura.md` 7 da mudança
/// `ds-cume`). Fora deles o tom é seco. A preferência "Tom descontraído", em
/// Conta, escolhe entre as duas versões.
final class CntVoiceCopy {
  const CntVoiceCopy({this.playful = true});

  final bool playful;

  String get emptyPortfolio => playful
      ? 'Sua carteira começa aqui. O topo vem depois.'
      : 'Sua carteira começa aqui.';

  String get newSummit =>
      playful ? 'Novo topo. Desta vez ele é seu.' : 'Novo topo.';

  /// Leitura de uma compra feita perto da máxima.
  String get nearHigh => playful
      ? 'Perto da máxima de 52 semanas. Acontece nas melhores carteiras.'
      : 'Perto da máxima de 52 semanas.';

  /// Título da etiqueta do alfinete rosa. Nulo, a etiqueta traz só os dados.
  String? get purchasePin => playful ? 'Você comprou aqui' : null;

  /// O nome do momento no cursor do gráfico do topo. Nulo, o cursor não nomeia.
  String? moment(CntSummitMoment moment) => playful ? moment.label : null;

  /// Não depende da preferência.
  static const missingPage = 'Nada por aqui. Nem topo, nem fundo.';
}

/// Os cinco momentos do gráfico do topo.
enum CntSummitMoment {
  euphoria('Euforia'),
  summit('Topo'),
  regret('Arrependimento'),
  patience('Paciência'),
  newSummit('Novo topo');

  const CntSummitMoment(this.label);
  final String label;
}

/// Leva a preferência às telas. Sem ele, vale o padrão: tom descontraído.
class CntVoice extends InheritedWidget {
  const CntVoice({super.key, required this.playful, required super.child});

  final bool playful;

  static CntVoiceCopy of(BuildContext context) => CntVoiceCopy(
    playful:
        context.dependOnInheritedWidgetOfExactType<CntVoice>()?.playful ?? true,
  );

  @override
  bool updateShouldNotify(CntVoice oldWidget) => playful != oldWidget.playful;
}
