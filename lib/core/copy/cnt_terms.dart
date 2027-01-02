/// Names and explanations shared by every screen. The label is the market term;
/// the plain-language description lives in the help. Keep each definition in
/// step with the calculation behind it.
enum CntTerm {
  resultadoSobreCusto(
    label: 'Resultado',
    shortLabel: 'Resultado',
    technical: 'Resultado sobre o custo',
    help: 'Diferença entre o que seus ativos valem hoje e o que você pagou por eles. Não inclui proventos recebidos.',
    calculation: 'Valor atual menos valor pago, somado nas posições com preço e custo disponíveis. O percentual divide esse resultado pelo valor pago.',
  ),
  rentabilidade(
    label: 'Rentabilidade',
    shortLabel: 'Rentab.',
    technical: 'TWR, retorno ponderado pelo tempo',
    help: 'Quanto a carteira rendeu no período, incluindo proventos pagos. Aportes e retiradas não contam como ganho ou perda.',
  ),
  metodoMensal(
    label: 'Rentabilidade (Dietz)',
    shortLabel: 'Dietz',
    technical: 'Rentabilidade (método mensal), Dietz modificado',
    help: 'Estimativa que considera quando cada aporte entrou no mês. Pode ser um pouco diferente da rentabilidade calculada dia a dia.',
  ),
  patrimonio(
    label: 'Patrimônio',
    shortLabel: 'Patrimônio',
    technical: 'Saldo em ativos',
    help: 'Quanto suas posições valem hoje, pelas últimas cotações. Um ativo sem preço fica de fora até a cotação chegar.',
    calculation: 'Quantidade × preço atual de cada posição, somado em toda a carteira. O que está em dólar entra convertido em reais.',
  ),
  maiorPatrimonio(
    label: 'Maior patrimônio',
    shortLabel: 'Maior patr.',
    technical: 'Topo da carteira, máxima histórica',
    help: 'O maior saldo que a carteira já teve no fechamento de um dia. Aportes e retiradas contam.',
  ),
  distanciaDoPico(
    label: 'Distância do topo',
    shortLabel: 'Do topo',
    technical: 'Distância do maior patrimônio',
    help: 'Quanto o saldo de hoje está abaixo do maior que a carteira já teve. É medido pelo saldo, e não pela rentabilidade: um aporte aproxima do topo e uma retirada afasta.',
  ),
  valorInvestido(
    label: 'Valor investido',
    shortLabel: 'Investido',
    technical: 'Custo de aquisição',
    help: 'Soma do que você pagou pelas posições que ainda tem.',
    calculation: 'Cada compra soma o que foi pago. Cada venda reduz o valor na proporção do que saiu da posição.',
  ),
  rendimento12m(
    label: 'Dividend Yield (12m)',
    shortLabel: 'DY',
    technical: 'Rendimento em 12 meses',
    help: 'Proventos dos últimos 12 meses divididos pelo preço atual.',
  ),
  rendimentoSobreCusto(
    label: 'Yield on Cost',
    shortLabel: 'YoC',
    technical: 'Rendimento sobre o custo',
    help: 'Proventos dos últimos 12 meses divididos pelo que você pagou nas posições atuais.',
    calculation: 'Proventos recebidos em 12 meses ÷ valor investido × 100. Sem recebimentos no período, usa a projeção de 12 meses.',
  ),
  proventosEstimados(
    label: 'Proventos projetados (12m)',
    shortLabel: 'Proj. 12m',
    technical: 'Proventos estimados em 12 meses',
    help: 'Projeção com base no que cada ativo pagou nos últimos 12 meses. Não é garantia.',
    calculation: 'Valor atual de cada posição × o dividend yield do ativo, somado em toda a carteira.',
  ),
  proventosAnunciados(
    label: 'Proventos a receber',
    shortLabel: 'A receber',
    technical: 'Proventos provisionados',
    help: 'Pagamentos que as empresas já anunciaram e ainda não fizeram. Não é uma previsão para o ano inteiro.',
  ),
  diversificacao(
    label: 'Diversificação',
    shortLabel: 'Diversif.',
    technical: 'Índice HHI',
    help: 'Mostra se o dinheiro está espalhado ou em poucas posições. O índice vai até 10.000. Abaixo de 1.500, a carteira é diversificada. A partir de 2.500, é concentrada.',
    calculation: 'Soma dos quadrados do peso de cada posição, em porcento. Uma posição só dá 10.000. Dez posições iguais dão 1.000.',
  ),
  pesoTresMaiores(
    label: 'Concentração (top 3)',
    shortLabel: 'Top 3',
    technical: 'Peso das 3 maiores',
    help: 'Quanto da carteira está nas três maiores posições.',
    calculation: 'Soma do valor das três maiores posições ÷ valor total da carteira × 100.',
  ),
  oscilacao(
    label: 'Volatilidade anual',
    shortLabel: 'Volat.',
    technical: 'Oscilação anual',
    help: 'Quanto o valor da carteira costuma variar em um ano. Número maior indica mais sobe e desce. Usa de 12 a 36 meses de histórico.',
    calculation: 'Desvio padrão dos retornos mensais × raiz quadrada de 12. São precisos ao menos 12 meses fechados.',
  ),
  quedaMaxima(
    label: 'Queda máxima',
    shortLabel: 'Queda máxima',
    technical: 'Drawdown máximo',
    help: 'A maior perda desde um topo até o ponto mais baixo que veio depois, pela rentabilidade de cada dia. Aportes e retiradas não contam como alta nem como queda.',
  ),
  quedaMaximaMensal(
    label: 'Queda máxima',
    shortLabel: 'Queda máxima',
    technical: 'Drawdown máximo por mês',
    help: 'A maior perda entre um ponto alto e o ponto mais baixo que veio depois, contada pelo fechamento de cada mês. Uma queda que começa e se recupera dentro do mesmo mês não aparece.',
  ),
  desvioDaMeta(
    label: 'Desvio da meta',
    shortLabel: 'Desvio',
    technical: 'Diferença da meta',
    help: 'Quanto o peso de hoje está acima ou abaixo do peso que você definiu, em pontos percentuais.',
    calculation: 'Peso atual menos o peso da meta. Com 28% hoje e meta de 25%, o desvio é de 3 pontos percentuais.',
  ),
  ocultarValores(
    label: 'Ocultar valores',
    shortLabel: 'Ocultar',
    technical: 'Modo de privacidade',
    help: 'Cobre dinheiro e quantidades na tela. Percentuais, nomes e datas continuam à vista.',
  ),
  redeSegura(
    label: 'Rede segura',
    shortLabel: 'Rede segura',
    technical: 'Wi-Fi cadastrado no modo rua',
    help: 'Com o modo rua ligado, o app abre sem biometria só nos Wi-Fi que você cadastrou. Cada um tem seus pontos de acesso, como o roteador e os repetidores. Um ponto novo só vale depois de incluído.',
  ),
  reacaoBolsa(
    label: 'Beta',
    shortLabel: 'Beta',
    technical: 'Reação à bolsa',
    help: 'Em 1,00, a carteira tende a acompanhar o Ibovespa. Abaixo disso, tende a reagir menos. Acima, reage mais.',
  ),
  retornoPeloRisco(
    label: 'Índice de Sharpe',
    shortLabel: 'Sharpe',
    technical: 'Retorno pelo risco',
    help: 'Quanto a carteira rendeu acima do CDI para cada unidade de risco. Zero equivale ao CDI. Quanto maior, mais retorno para o mesmo risco.',
  ),
  perdaMesRuim(
    label: 'VaR mensal',
    shortLabel: 'VaR',
    technical: 'Perda em mês ruim',
    help: 'Em 95 de cada 100 meses, a perda estimada não passa deste valor. Pode passar nos demais.',
    calculation: 'Valor da carteira × volatilidade anual ÷ raiz quadrada de 12 × 1,645. A conta supõe que os meses variam de forma simétrica em torno da média.',
  ),
  precoLucro(
    label: 'P/L',
    shortLabel: 'P/L',
    technical: 'Preço / lucro',
    help: 'Preço da ação dividido pelo lucro por ação em 12 meses. Em 10, o preço equivale a 10 anos do lucro atual. Negativo indica prejuízo.',
  ),
  precoPatrimonio(
    label: 'P/VP',
    shortLabel: 'P/VP',
    technical: 'Preço / patrimônio',
    help: 'Preço dividido pelo patrimônio por ação ou cota. Em 1,00, o mercado paga o mesmo valor registrado no patrimônio. Acima disso, paga mais.',
  ),
  valorSobreEbitda(
    label: 'EV/EBITDA',
    shortLabel: 'EV/EBITDA',
    technical: 'Valor da empresa / EBITDA',
    help: 'Valor da empresa, com as dívidas e sem o caixa, dividido pelo resultado da operação em 12 meses, antes de juros, impostos, depreciação e amortização.',
  ),
  valorMercado(
    label: 'Valor de mercado',
    shortLabel: 'Val. mercado',
    technical: 'Market cap',
    help: 'Preço da ação multiplicado por todas as ações da empresa. É quanto custaria comprar a empresa inteira ao preço de hoje.',
  ),
  rendimentoFfo(
    label: 'FFO Yield',
    shortLabel: 'FFO Yield',
    technical: 'Rendimento do FFO',
    help: 'O que a operação do fundo gerou de caixa em 12 meses, dividido pelo valor de mercado dele. Não é o que ele distribuiu.',
  ),
  retornoPatrimonio(
    label: 'ROE',
    shortLabel: 'ROE',
    technical: 'Retorno sobre patrimônio',
    help: 'Lucro da empresa dividido pelo patrimônio dos sócios. Mostra quanto ela lucra com o dinheiro que tem.',
  ),
  retornoCapital(
    label: 'ROIC',
    shortLabel: 'ROIC',
    technical: 'Retorno sobre o capital investido',
    help: 'Lucro da operação, depois dos impostos, dividido pelo dinheiro que financia a empresa, dos sócios e dos credores. Mostra quanto ela ganha com tudo o que usa.',
  ),
  margemLiquida(
    label: 'Margem líquida',
    shortLabel: 'Marg. líq.',
    technical: 'Lucro sobre a receita',
    help: 'Parte da receita que sobra como lucro depois de todos os custos, juros e impostos. Com margem de 10%, cada R\$ 100,00 vendidos deixam R\$ 10,00.',
  ),
  dividaSobreEbitda(
    label: 'Dívida líquida / EBITDA',
    shortLabel: 'Dív. líq./EBITDA',
    technical: 'Alavancagem',
    help: 'Dívidas menos o caixa, divididas pelo resultado da operação em 12 meses. Em 2, seriam precisos dois anos desse resultado para pagar tudo. Negativo indica mais caixa do que dívida.',
  ),
  liquidezCorrente(
    label: 'Liquidez corrente',
    shortLabel: 'Liq. corrente',
    technical: 'Ativo circulante / passivo circulante',
    help: 'O que a empresa tem para receber em um ano dividido pelo que tem para pagar no mesmo prazo. Abaixo de 1, falta dinheiro para as contas do período.',
  ),
  vacancia(
    label: 'Vacância',
    shortLabel: 'Vacância',
    technical: 'Taxa de vacância',
    help: 'Parte dos imóveis do fundo que está sem inquilino.',
  ),
  vacanciaFisica(
    label: 'Vacância física',
    shortLabel: 'Vac. física',
    technical: 'Área vaga sobre a área total',
    help: 'Parte da área dos imóveis do fundo que está sem inquilino. Um imóvel grande pesa mais do que um pequeno.',
  ),
  vacanciaFinanceira(
    label: 'Vacância financeira',
    shortLabel: 'Vac. financ.',
    technical: 'Aluguel potencial não recebido',
    help: 'Parte do aluguel que o fundo deixa de receber por ter espaços vazios. Difere da vacância física porque cada espaço pesa pelo aluguel, e não pela área.',
  ),
  rendaImoveis(
    label: 'Cap rate',
    shortLabel: 'Cap rate',
    technical: 'Renda dos imóveis',
    help: 'Renda anual dos imóveis do fundo dividida pelo valor deles.',
  ),
  // Leituras de fundamentos. A API faz a conta: nenhum tem "Como calculamos".
  lucroPorAcao(
    label: 'LPA',
    shortLabel: 'LPA',
    technical: 'Lucro por ação',
    help: 'Lucro da empresa dividido pelo número de ações. É a parte do lucro que cabe a cada ação. Negativo indica prejuízo.',
  ),
  patrimonioPorAcao(
    label: 'VPA',
    shortLabel: 'VPA',
    technical: 'Valor patrimonial por ação',
    help: 'Patrimônio dos sócios dividido pelo número de ações. É quanto cada ação vale nos registros da empresa, e não na bolsa.',
  ),
  margemEbitda(
    label: 'Margem EBITDA',
    shortLabel: 'Marg. EBITDA',
    technical: 'Resultado da operação sobre a receita',
    help: 'Parte da receita que sobra da operação, antes de juros, impostos, depreciação e amortização. Com margem de 30%, cada R\$ 100,00 vendidos deixam R\$ 30,00.',
  ),
  crescimentoReceita(
    label: 'Crescimento da receita',
    shortLabel: 'Cresc. receita',
    technical: 'Variação anual das vendas',
    help: 'Quanto a receita da empresa aumentou ou diminuiu em relação ao ano anterior. Negativo indica que ela vendeu menos.',
  ),
  patrimonioPorCota(
    label: 'Valor patrimonial por cota',
    shortLabel: 'VP/cota',
    technical: 'VPC, patrimônio por cota',
    help: 'Patrimônio do fundo dividido pelo número de cotas. É quanto cada cota vale nos registros do fundo, e não na bolsa.',
  ),
  cotistas(
    label: 'Cotistas',
    shortLabel: 'Cotistas',
    technical: 'Número de investidores do fundo',
    help: 'Quantas pessoas e empresas têm cotas do fundo.',
  ),
  patrimonioFundo(
    label: 'Patrimônio do fundo',
    shortLabel: 'Patr. fundo',
    technical: 'Patrimônio líquido do fundo',
    help: 'Quanto valem os bens do fundo, descontadas as dívidas dele. É do fundo inteiro, e não a sua parte.',
  ),
  ultimoRendimento(
    label: 'Último rendimento',
    shortLabel: 'Últ. rend.',
    technical: 'Último provento por cota',
    help: 'Valor que o fundo pagou por cota na distribuição mais recente.',
  ),
  liquidezDiaria(
    label: 'Liquidez diária',
    shortLabel: 'Liquidez',
    technical: 'Volume financeiro médio por dia',
    help: 'Quanto dinheiro costuma trocar de mãos por dia com o ativo na bolsa. Quanto maior, mais fácil comprar e vender.',
  ),
  inadimplencia(
    label: 'Inadimplência',
    shortLabel: 'Inadimpl.',
    technical: 'Aluguel em atraso',
    help: 'Parte do aluguel do imóvel que os inquilinos deixaram de pagar no prazo.',
  ),
  pesoNaReceita(
    label: 'Peso na receita',
    shortLabel: 'Peso receita',
    technical: 'Participação na receita do fundo',
    help: 'Quanto da receita do fundo vem deste imóvel. Um peso alto deixa o fundo mais dependente dele.',
  ),
  exposicao(
    label: 'Exposição',
    shortLabel: 'Exposição',
    technical: 'Peso direto e por fundos',
    help: 'Quanto da carteira depende de uma empresa, um setor ou um país. Soma o que você tem direto e o que está dentro dos seus fundos.',
  ),
  cobertura(
    label: 'Cobertura',
    shortLabel: 'Cobertura',
    technical: 'Parte da carteira analisada',
    help: 'Quanto da carteira entrou nesta conta. O restante está em fundos sem composição publicada ou em posições sem preço.',
  ),
  valorNecessario(
    label: 'Patrimônio alvo',
    shortLabel: 'Alvo',
    technical: 'Quanto você precisa juntar',
    help: 'Valor que sustentaria a renda mensal escolhida. É a renda de um ano dividida pela parte do patrimônio retirada por ano.',
    calculation: 'Renda mensal desejada × 12 ÷ taxa de retirada. Com R\$ 8.000,00 por mês e 4% ao ano, são R\$ 2.400.000,00.',
  ),
  prazoIndependencia(
    label: 'Prazo estimado',
    shortLabel: 'Prazo',
    technical: 'Quando você chega lá',
    help: 'Mês em que o saldo alcança o patrimônio alvo, com o aporte e o retorno informados. É uma simulação, não uma garantia.',
    calculation: 'A cada mês, o saldo rende o retorno real do mês e recebe o aporte. O prazo é o primeiro mês em que ele alcança o patrimônio alvo.',
  ),
  cenarios(
    label: 'Cenários',
    shortLabel: 'Cenários',
    technical: 'Análise de sensibilidade',
    help: 'O cenário base usa o retorno que você escolheu. O conservador usa 2 pontos percentuais a menos por ano, e o otimista, 2 a mais. O aporte é o mesmo nos três.',
    calculation: 'A mesma conta mês a mês, repetida com o retorno escolhido, com 2 pontos percentuais a menos e com 2 a mais por ano.',
  ),
  rendaPossivel(
    label: 'Renda passiva estimada',
    shortLabel: 'Renda est.',
    technical: 'Renda possível',
    help: 'Quanto daria para retirar por mês do saldo no fim do prazo, em valores de hoje. Impostos e custos não entram na conta.',
    calculation:
        'Saldo do cenário base no fim do prazo × taxa de retirada ÷ 12.',
  ),
  retornoReal(
    label: 'Retorno real',
    shortLabel: 'Retorno real',
    technical: 'Retorno acima da inflação',
    help: 'Quanto o dinheiro rende por ano depois de descontada a inflação. Com rendimento de 10% e inflação de 4%, fica perto de 5,8%.',
    calculation: '(1 + rendimento) ÷ (1 + inflação) − 1. Com 10% e 4%, 1,10 ÷ 1,04 − 1 = 5,8%.',
  ),
  retiradaAnual(
    label: 'Taxa de retirada',
    shortLabel: 'Retirada',
    technical: 'Retirada por ano',
    help: 'Parte do patrimônio usada por ano para pagar as despesas. A referência comum é 4%. Quanto menor, maior o valor que você precisa juntar.',
  ),
  cotasMaisUma(
    label: 'Magic Number',
    shortLabel: 'Magic Number',
    technical: 'Cotas para comprar mais uma por mês, número mágico',
    help: 'Quantas cotas geram proventos suficientes para comprar outra todo mês, ao preço e ao rendimento atuais. Nada é reinvestido automaticamente.',
    calculation: '1.200 ÷ dividend yield, em porcento, arredondado para cima. Com 12% ao ano, são 100 cotas.',
  ),
  mediaMensal(
    label: 'Média mensal',
    shortLabel: 'Média mensal',
    technical: 'Renda mensal média',
    help: 'Quanto você recebeu de proventos por mês, em média. O período da conta aparece junto do valor.',
  ),
  freeFloat(
    label: 'Free float',
    shortLabel: 'Free float',
    technical: 'Ações em circulação',
    help: 'Parte das ações da empresa disponível para negociação na bolsa, fora das mãos do controlador e dos administradores.',
  ),
  volatilidadeImplicita(
    label: 'Volatilidade implícita',
    shortLabel: 'Vol. implícita',
    technical: 'IV, oscilação esperada',
    help: 'Quanto o mercado espera que o preço do ativo varie em um ano, segundo o preço das opções. Não diz se ele vai subir ou cair.',
  ),
  ivRank(
    label: 'IV Rank',
    shortLabel: 'IV Rank',
    technical: 'Posição da volatilidade implícita',
    help: 'Onde a volatilidade implícita está entre a menor e a maior do período. Zero é a menor, e 100, a maior.',
  ),
  strike(
    label: 'Strike',
    shortLabel: 'Strike',
    technical: 'Preço de exercício',
    help: 'Preço combinado para comprar ou vender o ativo quando a opção é exercida.',
  ),
  delta(
    label: 'Delta',
    shortLabel: 'Delta',
    technical: 'Sensibilidade ao preço do ativo',
    help: 'Quanto o preço da opção tende a mudar quando o ativo sobe R\$ 1,00. Nas puts, é negativo.',
  ),
  contratosEmAberto(
    label: 'Contratos em aberto',
    shortLabel: 'Em aberto',
    technical: 'Open interest, OI',
    help: 'Opções que ainda não foram encerradas, exercidas nem venceram. Uma série pode ter contratos em aberto sem nenhum negócio no dia.',
  ),
  independenciaFinanceira(
    label: 'Independência financeira',
    shortLabel: 'Independência',
    technical: 'FIRE',
    help: 'Quando a carteira paga a renda mensal que você definiu como meta. O progresso compara o patrimônio de hoje com o necessário para isso.',
  ),
  idiv(
    label: 'IDIV',
    shortLabel: 'IDIV',
    technical: 'Índice Dividendos',
    help: 'Índice da B3 com as ações que mais pagaram dividendos e juros sobre capital próprio.',
  ),
  smll(
    label: 'SMLL',
    shortLabel: 'SMLL',
    technical: 'Índice Small Cap',
    help: 'Índice da B3 com as ações das empresas de menor valor de mercado.',
  );

  const CntTerm({
    required this.label,
    required this.shortLabel,
    required this.technical,
    required this.help,
    this.calculation,
  });

  final String label;

  /// A sigla ou a forma curta: faixa de indicadores, coluna e eixo.
  final String shortLabel;

  /// O nome leigo ou técnico que não está no rótulo. Aparece na ajuda, como
  /// "Também chamado de", e vale na busca global.
  final String technical;
  final String help;

  /// "Como calculamos", só para a conta que o próprio app faz. Sem texto, a ajuda
  /// não mostra a seção.
  final String? calculation;
}
