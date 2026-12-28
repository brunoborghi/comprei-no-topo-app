/// Names and explanations shared by every screen. Keep each definition in step
/// with the calculation behind it.
enum CntTerm {
  resultadoSobreCusto(
    label: 'Resultado sobre o custo',
    shortLabel: 'Sobre o custo',
    technical: 'Variação sobre o custo médio',
    help: 'Diferença entre o que seus ativos valem hoje e o que você pagou por eles. Não inclui proventos recebidos.',
    calculation: 'Valor atual menos valor pago, somado nas posições com preço e custo disponíveis. O percentual divide esse resultado pelo valor pago.',
  ),
  rentabilidade(
    label: 'Rentabilidade',
    shortLabel: 'Rentabilidade',
    technical: 'TWR, retorno ponderado pelo tempo',
    help: 'Quanto a carteira rendeu no período, incluindo proventos pagos. Aportes e retiradas não contam como ganho ou perda.',
  ),
  metodoMensal(
    label: 'Rentabilidade (método mensal)',
    shortLabel: 'Método mensal',
    technical: 'Dietz modificado',
    help: 'Estimativa que considera quando cada aporte entrou no mês. Pode ser um pouco diferente da rentabilidade calculada dia a dia.',
  ),
  valorInvestido(
    label: 'Valor investido',
    shortLabel: 'Investido',
    technical: 'Custo de aquisição',
    help: 'Soma do que você pagou pelas posições que ainda tem.',
    calculation: 'Cada compra soma o que foi pago. Cada venda reduz o valor na proporção do que saiu da posição.',
  ),
  rendimento12m(
    label: 'Rendimento em 12 meses',
    shortLabel: 'Rend. 12m',
    technical: 'Dividend yield (DY)',
    help: 'Proventos dos últimos 12 meses divididos pelo preço atual.',
  ),
  rendimentoSobreCusto(
    label: 'Rendimento sobre o custo',
    shortLabel: 'Rend. sobre custo',
    technical: 'Yield on cost (YoC)',
    help: 'Proventos dos últimos 12 meses divididos pelo que você pagou nas posições atuais.',
    calculation: 'Proventos recebidos em 12 meses ÷ valor investido × 100. Sem recebimentos no período, usa a projeção de 12 meses.',
  ),
  proventosEstimados(
    label: 'Proventos estimados em 12 meses',
    shortLabel: 'Estimados 12m',
    technical: 'Projeção de proventos',
    help: 'Projeção com base no que cada ativo pagou nos últimos 12 meses. Não é garantia.',
    calculation: 'Valor atual de cada posição × o rendimento em 12 meses do ativo, somado em toda a carteira.',
  ),
  proventosAnunciados(
    label: 'Proventos a receber',
    shortLabel: 'A receber',
    technical: 'Proventos provisionados',
    help: 'Pagamentos que as empresas já anunciaram e ainda não fizeram. Não é uma previsão para o ano inteiro.',
  ),
  diversificacao(
    label: 'Diversificação',
    shortLabel: 'Diversificação',
    technical: 'Índice HHI',
    help: 'Mostra se o dinheiro está espalhado ou em poucas posições. O índice vai até 10.000. Abaixo de 1.500, a carteira é diversificada. A partir de 2.500, é concentrada.',
    calculation: 'Soma dos quadrados do peso de cada posição, em porcento. Uma posição só dá 10.000. Dez posições iguais dão 1.000.',
  ),
  pesoTresMaiores(
    label: 'Peso das 3 maiores',
    shortLabel: 'Peso das 3 maiores',
    technical: 'Concentração Top 3',
    help: 'Quanto da carteira está nas três maiores posições.',
    calculation: 'Soma do valor das três maiores posições ÷ valor total da carteira × 100.',
  ),
  oscilacao(
    label: 'Oscilação anual',
    shortLabel: 'Oscilação anual',
    technical: 'Volatilidade anualizada',
    help: 'Quanto o valor da carteira costuma variar em um ano. Número maior indica mais sobe e desce. Usa de 12 a 36 meses de histórico.',
    calculation: 'Desvio padrão dos retornos mensais × raiz quadrada de 12. São precisos ao menos 12 meses fechados.',
  ),
  reacaoBolsa(
    label: 'Reação à bolsa',
    shortLabel: 'Reação à bolsa',
    technical: 'Beta em relação ao Ibovespa',
    help: 'Em 1,00, a carteira tende a acompanhar o Ibovespa. Abaixo disso, tende a reagir menos. Acima, reage mais.',
  ),
  retornoPeloRisco(
    label: 'Retorno pelo risco',
    shortLabel: 'Retorno pelo risco',
    technical: 'Índice de Sharpe',
    help: 'Quanto a carteira rendeu acima do CDI para cada unidade de risco. Zero equivale ao CDI. Quanto maior, mais retorno para o mesmo risco.',
  ),
  perdaMesRuim(
    label: 'Perda em mês ruim',
    shortLabel: 'Perda em mês ruim',
    technical: 'VaR mensal de 95%',
    help: 'Em 95 de cada 100 meses, a perda estimada não passa deste valor. Pode passar nos demais.',
    calculation: 'Valor da carteira × oscilação anual ÷ raiz quadrada de 12 × 1,645. A conta supõe que os meses variam de forma simétrica em torno da média.',
  ),
  precoLucro(
    label: 'Preço / lucro',
    shortLabel: 'P/L',
    technical: 'P/L',
    help: 'Preço da ação dividido pelo lucro por ação em 12 meses. Em 10, o preço equivale a 10 anos do lucro atual. Negativo indica prejuízo.',
  ),
  precoPatrimonio(
    label: 'Preço / patrimônio',
    shortLabel: 'P/VP',
    technical: 'P/VP',
    help: 'Preço dividido pelo patrimônio por ação ou cota. Em 1,00, o mercado paga o mesmo valor registrado no patrimônio. Acima disso, paga mais.',
  ),
  valorSobreEbitda(
    label: 'Valor da empresa / EBITDA',
    shortLabel: 'EV/EBITDA',
    technical: 'EV/EBITDA',
    help: 'Valor da empresa, com as dívidas e sem o caixa, dividido pelo resultado da operação em 12 meses, antes de juros, impostos, depreciação e amortização.',
  ),
  valorMercado(
    label: 'Valor de mercado',
    shortLabel: 'Valor de mercado',
    technical: 'Market cap',
    help: 'Preço da ação multiplicado por todas as ações da empresa. É quanto custaria comprar a empresa inteira ao preço de hoje.',
  ),
  rendimentoFfo(
    label: 'Rendimento do FFO',
    shortLabel: 'Rendimento do FFO',
    technical: 'FFO yield',
    help: 'O que a operação do fundo gerou de caixa em 12 meses, dividido pelo valor de mercado dele. Não é o que ele distribuiu.',
  ),
  retornoPatrimonio(
    label: 'Retorno sobre patrimônio',
    shortLabel: 'ROE',
    technical: 'ROE',
    help: 'Lucro da empresa dividido pelo patrimônio dos sócios. Mostra quanto ela lucra com o dinheiro que tem.',
  ),
  vacancia(
    label: 'Vacância',
    shortLabel: 'Vacância',
    technical: 'Taxa de vacância',
    help: 'Parte dos imóveis do fundo que está sem inquilino.',
  ),
  rendaImoveis(
    label: 'Renda dos imóveis',
    shortLabel: 'Cap rate',
    technical: 'Cap rate',
    help: 'Renda anual dos imóveis do fundo dividida pelo valor deles.',
  ),
  valorNecessario(
    label: 'Quanto você precisa juntar',
    shortLabel: 'Precisa juntar',
    technical: 'Patrimônio FIRE',
    help: 'Valor que sustentaria a renda mensal escolhida. É a renda de um ano dividida pela parte do patrimônio retirada por ano.',
    calculation: 'Renda mensal desejada × 12 ÷ retirada por ano. Com R\$ 8.000,00 por mês e 4% ao ano, são R\$ 2.400.000,00.',
  ),
  prazoIndependencia(
    label: 'Quando você chega lá',
    shortLabel: 'Quando chega lá',
    technical: 'Prazo do cenário base',
    help: 'Mês em que o saldo alcança o valor necessário, com o aporte e o retorno informados. É uma simulação, não uma garantia.',
    calculation: 'A cada mês, o saldo rende o retorno real do mês e recebe o aporte. O prazo é o primeiro mês em que ele alcança o valor necessário.',
  ),
  cenarios(
    label: 'Cenários',
    shortLabel: 'Cenários',
    technical: 'Análise de sensibilidade',
    help: 'O cenário base usa o retorno que você escolheu. O conservador usa 2 pontos percentuais a menos por ano, e o otimista, 2 a mais. O aporte é o mesmo nos três.',
    calculation: 'A mesma conta mês a mês, repetida com o retorno escolhido, com 2 pontos percentuais a menos e com 2 a mais por ano.',
  ),
  rendaPossivel(
    label: 'Renda possível',
    shortLabel: 'Renda possível',
    technical: 'Retirada mensal',
    help: 'Quanto daria para retirar por mês do saldo no fim do prazo, em valores de hoje. Impostos e custos não entram na conta.',
    calculation:
        'Saldo do cenário base no fim do prazo × retirada por ano ÷ 12.',
  ),
  retornoReal(
    label: 'Retorno acima da inflação',
    shortLabel: 'Acima da inflação',
    technical: 'Retorno real anual',
    help: 'Quanto o dinheiro rende por ano depois de descontada a inflação. Com rendimento de 10% e inflação de 4%, fica perto de 5,8%.',
    calculation: '(1 + rendimento) ÷ (1 + inflação) − 1. Com 10% e 4%, 1,10 ÷ 1,04 − 1 = 5,8%.',
  ),
  retiradaAnual(
    label: 'Retirada por ano',
    shortLabel: 'Retirada por ano',
    technical: 'Taxa de retirada (SWR)',
    help: 'Parte do patrimônio usada por ano para pagar as despesas. A referência comum é 4%. Quanto menor, maior o valor que você precisa juntar.',
  ),
  cotasMaisUma(
    label: 'Cotas para comprar mais uma por mês',
    shortLabel: 'Cotas para mais uma',
    technical: 'Número mágico',
    help: 'Quantas cotas geram proventos suficientes para comprar outra todo mês, ao preço e ao rendimento atuais. Nada é reinvestido automaticamente.',
    calculation: '1.200 ÷ rendimento em 12 meses, em porcento, arredondado para cima. Com 12% ao ano, são 100 cotas.',
  );

  const CntTerm({
    required this.label,
    required this.shortLabel,
    required this.technical,
    required this.help,
    this.calculation,
  });

  final String label;
  final String shortLabel;

  /// Shown in the help and accepted by the global search.
  final String technical;
  final String help;

  /// "Como calculamos", só para a conta que o próprio app faz. Sem texto, a ajuda
  /// não mostra a seção.
  final String? calculation;
}
