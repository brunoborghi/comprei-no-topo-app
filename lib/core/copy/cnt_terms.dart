/// Names and explanations shared by every screen. Keep each definition in step
/// with the calculation behind it.
enum CntTerm {
  resultadoSobreCusto(
    label: 'Resultado sobre o custo',
    shortLabel: 'Sobre o custo',
    technical: 'Variação sobre o custo médio',
    help: 'Diferença entre o que seus ativos valem hoje e o que você pagou por eles. Não inclui proventos recebidos.',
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
  ),
  proventosEstimados(
    label: 'Proventos estimados em 12 meses',
    shortLabel: 'Estimados 12m',
    technical: 'Projeção de proventos',
    help: 'Projeção com base no que cada ativo pagou nos últimos 12 meses. Não é garantia.',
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
  ),
  pesoTresMaiores(
    label: 'Peso das 3 maiores',
    shortLabel: 'Peso das 3 maiores',
    technical: 'Concentração Top 3',
    help: 'Quanto da carteira está nas três maiores posições.',
  ),
  oscilacao(
    label: 'Oscilação anual',
    shortLabel: 'Oscilação anual',
    technical: 'Volatilidade anualizada',
    help: 'Quanto o valor da carteira costuma variar em um ano. Número maior indica mais sobe e desce. Usa de 12 a 36 meses de histórico.',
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
  ),
  prazoIndependencia(
    label: 'Quando você chega lá',
    shortLabel: 'Quando chega lá',
    technical: 'Prazo do cenário base',
    help: 'Mês em que o saldo alcança o valor necessário, com o aporte e o retorno informados. É uma simulação, não uma garantia.',
  ),
  cenarios(
    label: 'Cenários',
    shortLabel: 'Cenários',
    technical: 'Análise de sensibilidade',
    help: 'O cenário base usa o retorno que você escolheu. O conservador usa 2 pontos percentuais a menos por ano, e o otimista, 2 a mais. O aporte é o mesmo nos três.',
  ),
  rendaPossivel(
    label: 'Renda possível',
    shortLabel: 'Renda possível',
    technical: 'Retirada mensal',
    help: 'Quanto daria para retirar por mês do saldo no fim do prazo, em valores de hoje. Impostos e custos não entram na conta.',
  ),
  retornoReal(
    label: 'Retorno acima da inflação',
    shortLabel: 'Acima da inflação',
    technical: 'Retorno real anual',
    help: 'Quanto o dinheiro rende por ano depois de descontada a inflação. Com rendimento de 10% e inflação de 4%, fica perto de 5,8%.',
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
  );

  const CntTerm({
    required this.label,
    required this.shortLabel,
    required this.technical,
    required this.help,
    // Os textos entram com a origem dos números, na tarefa 10B do ds-cume.
    // ignore: unused_element_parameter
    this.calculation,
  });

  final String label;
  final String shortLabel;

  /// Shown in the help and accepted by the global search.
  final String technical;
  final String help;

  /// "Como calculamos". Sem texto, a ajuda não mostra a seção.
  final String? calculation;
}
