import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:flutter/widgets.dart';

/// Os lugares em que o humor do nome aparece (`assinatura.md` 7 da mudança
/// `ds-cume`). Fora deles o tom é seco. A preferência "Tom descontraído", em
/// Conta, escolhe entre as duas versões e começa desligada.
final class CntVoiceCopy {
  const CntVoiceCopy({this.playful = false});

  final bool playful;

  String get emptyPortfolio => playful
      ? 'Sua carteira começa aqui. O topo vem depois.'
      : 'Sua carteira começa aqui.';

  String get newSummit =>
      playful ? 'Novo topo. Desta vez ele é seu.' : 'Novo topo.';

  /// Título da nota de versão das cores de classe.
  String get classColors => playful
      ? 'As classes trocaram de cor. O topo continua onde estava.'
      : 'As cores das classes mudaram.';

  /// Comentário sobre compras perto da máxima. Nulo, fica só a contagem.
  String? get nearHigh => playful ? 'Acontece nas melhores carteiras.' : null;

  /// Título da etiqueta do alfinete rosa. Nulo, a etiqueta traz só os dados.
  String? get purchasePin => playful ? 'Você comprou aqui' : null;

  /// O nome do momento no cursor do gráfico do topo. Nulo, o cursor não nomeia.
  String? moment(CntSummitPhase? phase) => playful ? phase?.label : null;

  // Marcos da Travessia. Nenhum cita valor em reais.
  String get journeyStart =>
      playful ? 'Onde tudo começou. Provavelmente no topo' : 'Primeira compra';

  String get firstIncome => playful
      ? 'O primeiro pingou. Guarde o comprovante'
      : 'Primeiro provento recebido';

  /// [months] seguidos que terminaram em novo topo.
  String wealthSummit(int months) => switch ((months, playful)) {
    (1, true) => 'Novo topo. Desta vez ele é seu',
    (1, false) => 'Novo topo do patrimônio',
    (_, true) => '$months meses seguidos no topo. Não se acostume',
    (_, false) => '$months meses seguidos de novo topo',
  };

  String get incomeRecord => playful
      ? 'Recorde de proventos. O boleto agradece'
      : 'Mês recorde de proventos';

  String investingYears(int years) {
    final span = years == 1 ? '1 ano' : '$years anos';
    return playful ? '$span. E ainda aqui' : '$span investindo';
  }

  /// Aporte em cada um dos doze meses do ano.
  String get everyMonth => playful
      ? 'Doze de doze. Nem a academia viu isso.'
      : 'Aportes em todos os meses.';

  String get quietYear =>
      playful ? 'Ano calmo. Acontece' : 'Nenhum marco neste ano';

  /// Quanto falta para a renda mensal cobrir o próximo degrau.
  String nextIncomeStep(int missingPct, String label) => playful
      ? '$missingPct% para se livrar de $label'
      : '${missingPct == 1 ? 'Falta' : 'Faltam'} $missingPct% para $label';

  /// Não depende da preferência.
  static const missingPage = 'Página não encontrada.';
}

/// Leva a preferência às telas. Sem ele, vale o padrão: só o fato.
class CntVoice extends InheritedWidget {
  const CntVoice({super.key, required this.playful, required super.child});

  final bool playful;

  static CntVoiceCopy of(BuildContext context) => CntVoiceCopy(
    playful:
        context.dependOnInheritedWidgetOfExactType<CntVoice>()?.playful ??
        false,
  );

  @override
  bool updateShouldNotify(CntVoice oldWidget) => playful != oldWidget.playful;
}
