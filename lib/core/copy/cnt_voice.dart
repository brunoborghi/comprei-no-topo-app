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

  /// A caixa de avisos vazia.
  String get noNotices =>
      playful ? 'Nenhum aviso. Aproveite o silêncio.' : 'Nenhum aviso.';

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

  String get noIncomeYet => playful
      ? 'Nenhum provento ainda. Paciência'
      : 'A trilha começa no primeiro provento';

  /// Quanto falta para a renda mensal cobrir o próximo degrau. Um degrau
  /// derivado da meta não é uma conta de que se livrar: o texto é sempre o seco.
  String nextIncomeStep(
    int missingPct,
    String label, {
    bool fromGoal = false,
  }) => playful && !fromGoal
      ? '$missingPct% para se livrar de $label'
      : '${missingPct == 1 ? 'Falta' : 'Faltam'} $missingPct% para $label';

  /// O primeiro mês em que a renda média cobriu o degrau.
  String incomeStep(String label) =>
      playful ? '$label agora é por conta da casa' : 'Proventos cobrem $label';

  /// Não depende da preferência.
  static const incomeGoal = 'Proventos cobrem a meta de independência';

  /// Um degrau já coberto que a renda de hoje não alcança.
  String lapsedStep(int pct) => playful
      ? 'Já pagou. Deu uma escorregada · $pct%'
      : 'Já coberto, hoje em $pct%';

  /// Não depende da preferência.
  static const missingPage = 'Página não encontrada.';

  // Topos da Travessia. [span] é a duração pronta, "14 meses" ou "47 dias".
  String topOvercome(String span) =>
      playful ? '$span de fé. Valeu' : 'Topo superado em $span';

  String crossingFor(String span) =>
      playful ? '$span e contando. Segura' : 'Em travessia há $span';

  /// [drop] é o tamanho da queda, como "23%".
  String heldThroughDrop(String drop) => playful
      ? 'Mão de aço. Ou esqueceu a senha'
      : 'Posição mantida em queda de $drop';

  String boughtTheDrop(String drop) => playful
      ? 'Comprou na baixa. Para variar'
      : 'Compra durante queda de $drop';

  /// Só para compra que hoje está acima do preço pago, em [gain].
  String purchaseAnniversary(int years, String ticker, String gain) {
    final bought =
        'Há ${years == 1 ? '1 ano' : '$years anos'} você comprou $ticker.';
    return playful
        ? '$bought Era o topo? Não era.'
        : '$bought Hoje está $gain acima.';
  }

  String get noTops => playful
      ? 'Nenhum topo. Isso é suspeito.'
      : 'Nenhuma compra perto da máxima.';

  /// Abertura do museu. A parte que é zero não aparece.
  String topsLead({required int overcome, required int crossing}) {
    if (overcome + crossing == 0) return noTops;
    final done = playful ? 'vencido' : 'superado';
    return '${[if (overcome > 0) '$overcome $done${overcome == 1 ? '' : 's'}', if (crossing > 0) '$crossing em ${playful ? 'andamento' : 'travessia'}'].join(', ')}.';
  }

  // Hábitos da Travessia. O mês vem em minúsculas: "novembro".
  static String _capital(String text) =>
      '${text[0].toUpperCase()}${text.substring(1)}';

  /// [month] com o ano: "agosto de 2025".
  String graceUsed(String month) => playful
      ? '${_capital(month)} foi folga. Todo mundo merece.'
      : 'Folga usada em $month.';

  String monthOpen(String month) => playful
      ? '${_capital(month)} acabou. Dois minutos e fecha'
      : '${_capital(month)} está disponível';

  String monthClosed(String month) => '${_capital(month)} fechado';

  /// [since] é o começo da sequência: "dezembro de 2025". Nulo, não há uma.
  String closedStreakNote(String? since) => switch ((since, playful)) {
    (null, _) => 'Nenhum mês fechado em sequência',
    (final since, true) => 'Em dia desde $since. Quem diria',
    (final since, false) => 'Em sequência, desde $since',
  };

  String balancedStreakNote(int months) => playful && months > 0
      ? '${months == 1 ? '1 mês' : '$months meses'} no prumo'
      : 'Fechamentos seguidos com a alocação na meta';

  String get taxStreakNote => playful
      ? 'Nada devendo ao Leão, pelos seus registros'
      : 'Pelos seus registros';

  /// [months] seguidos, já com a folga.
  String contributionStreak(int months) => playful
      ? '$months meses seguidos. O boleto que lute'
      : '$months meses seguidos com aporte';

  /// Aparece uma vez, sem destaque.
  String streakEnded(int months) => playful
      ? '$months meses. Acontece nas melhores famílias'
      : 'Sequência encerrada em $months meses';

  String closingStreak(int months) => playful
      ? '$months meses em dia. Quem diria'
      : '$months meses fechados em sequência';

  String balancedStreak(int months) =>
      playful ? '$months meses no prumo' : '$months meses dentro da meta';

  String get taxClear => playful
      ? 'Doze meses sem dever nada ao Leão'
      : '12 meses com o imposto em dia';

  String magicNumber(String ticker) => playful
      ? '$ticker já se paga sozinho'
      : 'Magic Number atingido em $ticker';

  /// Na lembrança da Visão geral, fora do contexto da aba.
  String closingAvailable(String month) =>
      playful ? monthOpen(month) : 'Fechamento de $month disponível';

  // Próximos passos da Travessia.
  String nextClosing(String month) =>
      playful ? monthOpen(month) : 'Fechar $month';

  /// Só informa. Sem contagem de dias.
  String get nextContribution => playful
      ? 'O mês está acabando. Só avisando'
      : 'Este mês ainda sem aporte';

  /// [distance] é quanto falta, como "3,0%". Não é convite a comprar.
  String nextTop(String ticker, String distance) => playful
      ? '$ticker quase lá. Sem pressão'
      : '$ticker a $distance de superar o topo';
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
