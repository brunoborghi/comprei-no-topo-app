import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';

enum SettingUnit { none, seconds, minutes, money, percent, perMinute, perDay }

/// Nome, ajuda e unidade de uma chave que o app conhece.
typedef SettingLabel = ({String name, String help, SettingUnit unit});

/// Os grupos do catálogo, na ordem da tela.
const settingGroups = <String, String>{
  'tempos': 'Tempos',
  'pregao': 'Pregão',
  'recarga': 'Recarga',
  'brapi': 'BRAPI',
  'chaves': 'Chaves',
  'ia': 'IA',
  'listas': 'Listas',
  'limites': 'Limites',
  'financeiros': 'Financeiros',
};

SettingLabel _of(
  String name,
  String help, [
  SettingUnit unit = SettingUnit.none,
]) => (name: name, help: help, unit: unit);

SettingLabel _seconds(String name, String help) =>
    _of(name, help, SettingUnit.seconds);

final settingLabels = <String, SettingLabel>{
  // Tempos: quanto a API guarda cada resposta.
  'market.quote.openSeconds': _seconds(
    'Cotação com pregão aberto',
    'Por quanto tempo a API reaproveita uma cotação durante o pregão.',
  ),
  'market.quote.closedSeconds': _seconds(
    'Cotação com pregão fechado',
    'Por quanto tempo a API reaproveita uma cotação fora do pregão.',
  ),
  'market.candles.intradaySeconds': _seconds(
    'Gráfico do dia',
    'Por quanto tempo a API reaproveita as velas de minutos e horas.',
  ),
  'market.candles.dailyOpenSeconds': _seconds(
    'Gráfico diário com pregão aberto',
    'Por quanto tempo a API reaproveita as velas diárias durante o pregão.',
  ),
  'market.sparklineSeconds': _seconds(
    'Minigráficos',
    'Por quanto tempo a API reaproveita as linhas pequenas das listas.',
  ),
  'market.yahoo.quoteSeconds': _seconds(
    'Cotação do Yahoo',
    'Por quanto tempo a API reaproveita uma cotação vinda do Yahoo.',
  ),
  'market.yahoo.candlesSeconds': _seconds(
    'Gráfico do Yahoo',
    'Por quanto tempo a API reaproveita as velas vindas do Yahoo.',
  ),
  'market.profileSeconds': _seconds(
    'Perfil do ativo',
    'Por quanto tempo a API reaproveita os dados do Raio-X.',
  ),
  'market.newsSeconds': _seconds(
    'Notícias',
    'Por quanto tempo a API reaproveita a lista de notícias.',
  ),
  'market.macroSeconds': _seconds(
    'Indicadores econômicos',
    'Por quanto tempo a API reaproveita juros, inflação e câmbio.',
  ),
  'market.eventsSeconds': _seconds(
    'Proventos e eventos',
    'Por quanto tempo a API reaproveita proventos, desdobramentos e grupamentos.',
  ),
  'market.screenerSeconds': _seconds(
    'Lista do Explorar',
    'Por quanto tempo a API reaproveita a lista de ativos com filtros.',
  ),

  // Pregão.
  'session.b3.open': _of(
    'Abertura da B3',
    'Horário de Brasília, no formato 10:00.',
  ),
  'session.b3.close': _of(
    'Fechamento da B3',
    'Horário de Brasília, no formato 18:00.',
  ),
  'session.b3.graceMinutes': _of(
    'Folga após o fechamento da B3',
    'Por quanto tempo a cotação ainda se atualiza depois do fechamento.',
    SettingUnit.minutes,
  ),
  'session.b3.extraClosedDates': _of(
    'Dias extras sem pregão na B3',
    'Além dos feriados que a plataforma já conhece.',
  ),
  'session.us.open': _of(
    'Abertura em Nova York',
    'Horário de Nova York, no formato 09:30.',
  ),
  'session.us.close': _of(
    'Fechamento em Nova York',
    'Horário de Nova York, no formato 16:00.',
  ),
  'session.us.closedDates': _of(
    'Dias sem pregão em Nova York',
    'Datas em que o mercado americano não abre.',
  ),

  // Recarga: de quanto em quanto tempo o app pede de novo.
  'refresh.b3Seconds': _seconds(
    'Cotações da B3',
    'De quanto em quanto tempo o app pede as cotações da B3 com o pregão aberto.',
  ),
  'refresh.usSeconds': _seconds(
    'Cotações dos Estados Unidos',
    'De quanto em quanto tempo o app pede as cotações americanas com o pregão aberto.',
  ),
  'refresh.continuousSeconds': _seconds(
    'Cripto e câmbio',
    'De quanto em quanto tempo o app pede o que negocia o dia todo.',
  ),
  'refresh.cardsSeconds': _seconds(
    'Cartões de mercado',
    'De quanto em quanto tempo o app atualiza os cartões e destaques.',
  ),
  'refresh.closedSeconds': _seconds(
    'Fora do pregão',
    'De quanto em quanto tempo o app pede cotações com o mercado fechado. Zero desliga.',
  ),
  'refresh.chartMinSeconds': _seconds(
    'Intervalo mínimo do gráfico',
    'O gráfico não pede velas novas antes deste tempo.',
  ),
  'clientCache.newsSeconds': _seconds(
    'Notícias no aparelho',
    'Por quanto tempo o app mostra a lista já recebida sem pedir outra.',
  ),
  'clientCache.macroSeconds': _seconds(
    'Indicadores no aparelho',
    'Por quanto tempo o app mostra os indicadores já recebidos sem pedir outros.',
  ),
  'clientCache.profileSeconds': _seconds(
    'Perfil no aparelho',
    'Por quanto tempo o app mostra o perfil já recebido sem pedir outro.',
  ),
  'clientCache.historySeconds': _seconds(
    'Histórico de preços no aparelho',
    'Por quanto tempo o app usa o histórico já recebido sem pedir outro.',
  ),
  'clientCache.eventsSeconds': _seconds(
    'Proventos no aparelho',
    'Por quanto tempo o app usa os eventos já recebidos sem pedir outros.',
  ),
  'clientCache.financialsSeconds': _seconds(
    'Balanços no aparelho',
    'Por quanto tempo o app usa os balanços já recebidos sem pedir outros.',
  ),

  // BRAPI.
  'brapi.dailyBudget': _of(
    'Teto de requisições por dia',
    'Ao chegar nele, a API para de consultar a BRAPI até o dia seguinte.',
    SettingUnit.perDay,
  ),
  'brapi.quoteDailyBudget': _of(
    'Teto de cotações por dia',
    'A parte do teto do dia que as cotações podem usar.',
    SettingUnit.perDay,
  ),
  'brapi.reconcileBudget': _of(
    'Requisições por conferência',
    'O máximo que uma conferência de proventos pode consultar.',
  ),
  'brapi.monthlyQuota': _of(
    'Franquia do mês',
    'Quantas requisições o plano contratado permite por mês.',
  ),
  'brapi.batchSize': _of(
    'Ativos por requisição',
    'Quantos ativos vão juntos em um pedido de cotação.',
  ),
  'brapi.maxConcurrency': _of(
    'Requisições ao mesmo tempo',
    'Quantos pedidos à BRAPI podem estar em andamento.',
  ),
  'market.b3Primary': _of(
    'Primeira fonte da B3',
    'A fonte consultada primeiro. Sem valor da plataforma nem do deploy, a escolha depende do tipo de dado.',
  ),

  // Chaves.
  'flags.maintenance': _of(
    'Aviso de manutenção',
    'Mostra no app que a plataforma está em manutenção. Não bloqueia nada.',
  ),
  'flags.pauseImports': _of(
    'Pausar importações',
    'Ninguém importa arquivos enquanto estiver ligado.',
  ),
  'flags.pauseTransactions': _of(
    'Pausar lançamentos',
    'Ninguém registra movimentações enquanto estiver ligado.',
  ),
  'flags.aiEnabled': _of(
    'Análises por IA',
    'Libera o resumo do mercado, a análise de ativo e a leitura de arquivos.',
  ),
  'flags.newsEnabled': _of('Notícias', 'Libera a busca de notícias.'),
  'flags.riskEnabled': _of(
    'Risco da carteira',
    'Libera os cálculos de volatilidade, correlação e queda máxima.',
  ),
  'flags.fireEnabled': _of(
    'Independência financeira',
    'Libera a simulação de renda e patrimônio.',
  ),
  'flags.fundamentalsEnabled': _of(
    'Fundamentos',
    'Libera os indicadores calculados a partir dos balanços.',
  ),
  'flags.bdiEnabled': _of(
    'Boletim diário da B3',
    'A API consulta o boletim diário publicado pela B3.',
  ),
  'market.disabledAdapters': _of(
    'Fontes desligadas',
    'As fontes marcadas deixam de ser consultadas.',
  ),

  // IA.
  'ai.primaryModel': _of(
    'Modelo principal',
    'O nome técnico, que começa com gemini-.',
  ),
  'ai.fallbackModel': _of(
    'Modelo reserva',
    'Usado quando o principal não responde. Começa com gemini-.',
  ),
  'ai.pauseSeconds': _seconds(
    'Pausa após o limite',
    'Quanto a API espera depois que o provedor recusa por excesso de uso.',
  ),
  'ai.maxHeadlines': _of(
    'Manchetes por resumo',
    'Quantas manchetes entram em um resumo do mercado.',
  ),
  'ai.maxTickers': _of(
    'Ativos por resumo',
    'Quantos ativos entram em um resumo do mercado.',
  ),
  'ai.maxSheets': _of(
    'Planilhas por arquivo',
    'Quantas abas de um arquivo a IA lê.',
  ),
  'ai.maxColumns': _of(
    'Colunas por planilha',
    'Quantas colunas de cada aba a IA lê.',
  ),

  // Listas.
  'lists.defaultStrip': _of(
    'Faixa de cotações',
    'Os símbolos da faixa do alto, para quem não escolheu os próprios.',
  ),
  'lists.highlights': _of(
    'Destaques do mercado',
    'Os símbolos dos cartões de destaque.',
  ),
  'lists.discovery': _of(
    'Sugestões do Explorar',
    'Os símbolos mostrados antes de uma busca.',
  ),
  'lists.newsQueries': _of(
    'Buscas de notícias',
    'As pesquisas que formam a lista de notícias. Só letras, números, espaço e hífen.',
  ),

  // Limites.
  'limits.rate.globalPerMinute': _of(
    'Requisições no total',
    'O que a API aceita por minuto, somando todas as contas.',
    SettingUnit.perMinute,
  ),
  'limits.rate.apiPerMinute': _of(
    'Requisições por conta',
    'O que a API aceita por minuto de cada conta.',
    SettingUnit.perMinute,
  ),
  'limits.rate.aiPerMinute': _of(
    'Análises por IA por conta',
    'O que a API aceita por minuto de cada conta nas rotas de IA.',
    SettingUnit.perMinute,
  ),
  'limits.priceAlerts': _of(
    'Alertas de preço por conta',
    'Quantos alertas cada conta pode manter.',
  ),

  // Financeiros.
  'finance.cdiFallbackPct': _of(
    'CDI de reserva',
    'Taxa anual usada quando a fonte oficial não responde.',
    SettingUnit.percent,
  ),
  'finance.ipcaFallbackPct': _of(
    'IPCA de reserva',
    'Taxa anual usada quando a fonte oficial não responde.',
    SettingUnit.percent,
  ),
  'finance.fire.monthlyIncome': _of(
    'Renda mensal inicial',
    'O valor de partida da simulação de independência financeira.',
    SettingUnit.money,
  ),
  'finance.fire.withdrawalPct': _of(
    'Retirada anual inicial',
    'A retirada de partida da simulação de independência financeira.',
    SettingUnit.percent,
  ),
  'finance.fire.contribution': _of(
    'Aporte mensal inicial',
    'O aporte de partida da simulação de independência financeira.',
    SettingUnit.money,
  ),
  'finance.fire.realReturnPct': _of(
    'Retorno real inicial',
    'O retorno anual acima da inflação, de partida na simulação.',
    SettingUnit.percent,
  ),
  'finance.valuation.grahamFactor': _of(
    'Fator de Graham',
    'O multiplicador do preço justo de Graham.',
  ),
  'finance.valuation.desiredDyPct': _of(
    'DY desejado',
    'O rendimento usado no preço-teto de Bazin.',
    SettingUnit.percent,
  ),
};

const _choices = {
  'brapi': 'BRAPI',
  'yahoo': 'Yahoo',
  'rates': 'Juros e inflação',
  'focus': 'Boletim Focus',
  'curve': 'Curva de juros',
  'treasury': 'Tesouro Direto',
  'flow': 'Fluxo na B3',
};

/// O nome técnico vale para a chave que esta versão do app não conhece.
String settingName(String key) => settingLabels[key]?.name ?? key;

String groupName(String group) => settingGroups[group] ?? group;

String choiceName(String choice) => _choices[choice] ?? choice;

SettingUnit settingUnit(String key) =>
    settingLabels[key]?.unit ?? SettingUnit.none;

String originName(SettingOrigin origin) => switch (origin) {
  SettingOrigin.platform => 'Plataforma',
  SettingOrigin.env => 'Deploy',
  SettingOrigin.standard => 'Padrão',
};

/// Zero desliga, mesmo abaixo do mínimo.
bool zeroTurnsOff(String key) => key == 'refresh.closedSeconds';

String numberText(num value) {
  final text = CntFormat.decimal(value.toDouble(), decimals: 4);
  // Sem zeros à toa: "12,15" e "6".
  return text.replaceFirst(RegExp(r',?0+$'), '');
}

String _duration(num value) {
  final text = '${numberText(value)} s';
  if (value < 60 || value != value.roundToDouble()) return text;
  final seconds = value.toInt();
  final hours = seconds ~/ 3600, minutes = seconds % 3600 ~/ 60;
  if (seconds % 60 != 0) return text;
  final parts = [if (hours > 0) '$hours h', if (minutes > 0) '$minutes min'];
  return '$text (${parts.join(' ')})';
}

String _amount(String key, num value) => switch (settingUnit(key)) {
  SettingUnit.none => numberText(value),
  SettingUnit.seconds =>
    value == 0 && zeroTurnsOff(key) ? 'Desligado' : _duration(value),
  SettingUnit.minutes => '${numberText(value)} min',
  SettingUnit.money => CntFormat.brl(value.toDouble()),
  SettingUnit.percent => '${numberText(value)}%',
  SettingUnit.perMinute => '${numberText(value)} por minuto',
  SettingUnit.perDay => '${numberText(value)} por dia',
};

/// O valor como a pessoa lê, com a unidade.
String settingText(String key, Object value) => switch (value) {
  final bool on => on ? 'Ligado' : 'Desligado',
  final num number => _amount(key, number),
  final List<Object?> items =>
    items.isEmpty
        ? 'Nenhum item'
        : [for (final item in items) itemText(key, '$item')].join(', '),
  _ => choiceName('$value'),
};

/// Um item de uma lista. As datas ficam na ordem de quem lê.
String itemText(String key, String item) =>
    isDateList(key) ? CntFormat.dateBr(item) : choiceName(item);

bool isDateList(String key) => key.endsWith('losedDates');

String settingValueText(AdminSetting setting, Object value) =>
    settingText(setting.key, value);

/// O motivo de uma recusa, do app ou do servidor, com o limite aceito.
String settingProblemText(AdminSetting setting, RefusedField problem) {
  final list = setting.type == SettingType.list;
  String limit(double value) => list
      ? CntFormat.plural(value.toInt(), 'item', 'itens')
      : _amount(setting.key, value);
  final RefusedField(:min, :max) = problem;
  return switch (problem.code) {
    'below_min' when min != null =>
      zeroTurnsOff(setting.key)
          ? 'Use zero para desligar ou no mínimo ${limit(min)}'
          : 'Use no mínimo ${limit(min)}',
    'above_max' || 'too_many' when max != null => 'Use no máximo ${limit(max)}',
    'wrong_type' => switch (setting.type) {
      SettingType.int => 'Informe um número inteiro',
      SettingType.decimal => 'Informe um número',
      _ => 'Informe um valor',
    },
    'bad_format' => _formatText(setting),
    'cross_check' => _crossText(setting.key),
    'unknown_key' => 'O servidor não reconhece esta chave',
    _ => 'O servidor não aceitou este valor',
  };
}

String _formatText(AdminSetting setting) => switch (setting.key) {
  _ when setting.type == SettingType.time =>
    'Informe o horário no formato 10:00',
  _ when isDateList(setting.key) => 'Informe cada data no formato 31/12/2027',
  'ai.primaryModel' || 'ai.fallbackModel' =>
    'Comece com gemini- e use letras minúsculas, números, ponto e hífen',
  'lists.newsQueries' =>
    'Use só letras, números, espaço e hífen, até 80 caracteres por busca',
  final key when key.startsWith('lists.') => 'Use letras maiúsculas, números e os sinais ^ = . -, até 16 caracteres por símbolo',
  _
      when setting.type == SettingType.decimal ||
          setting.type == SettingType.int =>
    'Use até quatro casas decimais',
  _ => 'O formato não é aceito',
};

String _crossText(String key) => switch (key) {
  'brapi.dailyBudget' => 'O teto do dia não pode ser menor que o de cotações',
  'brapi.quoteDailyBudget' =>
    'O teto de cotações não pode ser maior que o do dia',
  final key when key.startsWith('session.') =>
    'O fechamento precisa ser depois da abertura',
  _ => 'O valor não combina com o de outra chave',
};
