# Guia de linguagem

## Voz

Quem lê investe por conta própria e quer saber quanto tem, quanto ganhou e o que precisa fazer. Pode não conhecer finanças quantitativas.

1. **Comece pela resposta.** "Sua carteira é diversificada" vem antes de "HHI 845".
2. **Use a palavra comum e preserve a técnica.** O termo técnico fica na ajuda e na busca. Quem já conhece "Sharpe" continua encontrando.
3. **Dê o mesmo nome à mesma coisa** em todas as telas, nos botões, nos títulos e nos avisos.
4. **Diga o que falta e o que fazer.** Evite "N/D" quando couber o motivo.
5. **Não prometa.** Estimativa é estimativa. O app não recomenda compra nem substitui a declaração oficial.
6. **Fale do assunto, não do sistema.** Sem servidor, base, payload, lote, cache ou nome de fornecedor.

### Forma

- Maiúscula só na primeira palavra e em nomes próprios: "Evolução do patrimônio".
- Botão com verbo e objeto: "Registrar venda", "Tentar novamente".
- Sem abreviação quando couber a palavra. Exceções conhecidas: FII, ETF, BDR, CDI, IPCA, CDB e IR.
- Mês: "dez/2026". Data: "27/12/2026". Horário: "às 14h07". Hoje e ontem por extenso.
- Percentual com vírgula. "p.p." para diferença entre percentuais.
- Sinal e palavra acompanham a cor em ganhos e perdas.

## Vocabulário

"Técnico" aparece na ajuda e responde à busca. As definições de resultado, proventos e risco foram conferidas com o cálculo na onda 2 e ficam em `lib/core/copy/cnt_terms.dart`.

### Resultado

| Hoje | Passa a ser | Forma curta | Ajuda | Técnico |
|---|---|---|---|---|
| Resultado sobre custo, Var. | Resultado sobre o custo | Sobre o custo | Diferença entre o que seus ativos valem hoje e o que você pagou por eles. Não inclui proventos recebidos. | Variação sobre custo médio |
| Rent., Rentabilidade acumulada, TWR | Rentabilidade | Rentabilidade | Quanto a carteira rendeu no período, incluindo proventos pagos. Aportes e retiradas não contam como ganho ou perda. | TWR |
| Dietz | Rentabilidade (método mensal) | Método mensal | Estimativa que considera quando cada aporte entrou no mês. | Dietz modificado |
| Capital aplicado, Aplicado, Custo | Valor investido | Investido | Soma do que você pagou pelas posições que ainda tem. | Custo de aquisição |
| Estimado | Estimado | Estimado | Parte do valor foi calculada porque falta um preço ou uma taxa confirmada. | — |
| Contribuição p.p. | Quanto contribuiu | Contribuição | Quantos pontos percentuais do resultado vieram deste ativo. | Contribuição ao retorno |

### Proventos

| Hoje | Passa a ser | Forma curta | Ajuda | Técnico |
|---|---|---|---|---|
| DY 12M | Rendimento em 12 meses | Rend. 12m | Proventos dos últimos 12 meses divididos pelo preço atual. | Dividend yield (DY) |
| Yield on Cost, YoC | Rendimento sobre o custo | Rend. sobre custo | Proventos dos últimos 12 meses divididos pelo que você pagou nas posições atuais. | Yield on cost (YoC) |
| Proventos projetados / ano, com projeção | Proventos estimados em 12 meses | Estimados 12m | Projeção com base no que cada ativo pagou nos últimos 12 meses. Não é garantia. | Projeção |
| Proventos projetados / ano, só com anunciados | Proventos a receber | A receber | Pagamentos já anunciados e ainda não feitos. Não é uma previsão para o ano inteiro. | Provisionado |
| +x% YoY | +x% em relação ao mesmo período de 2025 | vs. 2025 | Compara os mesmos meses dos dois anos. | Variação anual (YoY) |
| Sem base | Sem comparação | Sem comparação | O motivo aparece junto: carteira mais nova que o período, dados parciais ou nenhum provento no ano anterior. | — |
| Anunciado | A receber | A receber | A empresa já anunciou, mas ainda não pagou. | Provisionado |
| Top Pagadores | Quem mais pagou | Quem mais pagou | — | — |
| Datas-com | Data limite para ter direito | Data-com | Quem tinha o ativo até este dia recebe o provento. | Data-com |

### Risco

| Hoje | Passa a ser | Leitura em palavras | Ajuda | Técnico |
|---|---|---|---|---|
| Índice HHI | Diversificação | Diversificada, Moderada ou Concentrada, abaixo de 1.500, abaixo de 2.500 e a partir de 2.500 | Mostra se o dinheiro está espalhado ou em poucas posições. | HHI |
| Concentração Top 3 | Peso das 3 maiores | — | Quanto da carteira está nas três maiores posições. | — |
| Volatilidade anual | Oscilação anual | Valor do Ibovespa ao lado, quando houver | Quanto o valor costuma variar em um ano. Número maior indica mais sobe e desce. Usa de 12 a 36 meses. | Volatilidade anualizada |
| Beta vs IBOV | Reação à bolsa | "Oscila menos que", "como" ou "mais que o Ibovespa" | 1,00 acompanha o Ibovespa. Abaixo disso tende a oscilar menos. | Beta |
| Índice de Sharpe | Retorno pelo risco | "Rendeu acima", "igual" ou "abaixo do CDI" | Quanto a carteira rendeu acima do CDI para cada unidade de risco. Zero equivale ao CDI. | Sharpe |
| VaR mensal (95%) | Perda em mês ruim | — | Em 95 de cada 100 meses, a perda estimada não passa deste valor. Pode passar. | VaR 95% |
| n=22 | 22 meses analisados | — | — | Amostra |
| Correlação entre classes | O que costuma subir e cair junto | — | Perto de 1, as classes andam juntas. Perto de 0, andam separadas. | Correlação |
| Desvio | Diferença da meta | "4,5 p.p. acima" ou "abaixo" | — | — |

### Análise e mercado

| Hoje | Passa a ser | Técnico na ajuda |
|---|---|---|
| Valuation, Checklist & IA | Análise | Valuation |
| Múltiplos & DRE 5 Anos | Resultados, quando há demonstrativos da empresa. Indicadores, nos demais ativos | Múltiplos e DRE |
| Proventos & Extrato | Movimentações | — |
| P/L | Preço / lucro | P/L |
| P/VP | Preço / patrimônio | P/VP |
| ROE | Retorno sobre patrimônio | ROE |
| LPA, VPA, DPA | Lucro, patrimônio e provento por ação | LPA, VPA, DPA |
| Candles | Velas | Candlestick |
| EMA, SMA | Média móvel exponencial, simples | EMA, SMA |
| BB, RSI | Bandas de Bollinger, Força relativa | BB, RSI |
| A, F, Vol | Abertura, Fechamento, Volume | — |
| Suporte / Resist. | Linha horizontal | Suporte e resistência |
| Pulso de Mercado & Focus BCB | Mercado hoje e Boletim Focus | Boletim Focus |
| Boletim Focus BCB | Boletim Focus | Projeções do mercado, Banco Central |

Em tabelas de Explorar, as siglas P/L, P/VP e ROE podem ficar no cabeçalho, desde que a ajuda abra ali.

### Independência financeira e imposto

| Hoje | Passa a ser | Ajuda |
|---|---|---|
| Simulador FIRE | Independência financeira | Também conhecido como FIRE. |
| Patrimônio FIRE | Quanto você precisa juntar | Valor que sustentaria a renda mensal escolhida. |
| Prazo Base | Quando você chega lá | Com o aporte e o retorno informados. |
| 21a 10m · 10/2048 | 21 anos e 10 meses · out/2048 | — |
| Retirada mensal | Renda possível em 30 anos | Quanto daria para retirar por mês, em valores de hoje. |
| Taxa de retirada (SWR) | Retirada por ano | Parte do patrimônio usada por ano. A referência comum é 4%. |
| Retorno real anual | Retorno acima da inflação | — |
| Referência padrão | Meta inicial sugerida | — |
| Número Mágico — Efeito Bola de Neve | Cotas para comprar mais uma por mês | Quantas cotas geram proventos suficientes para comprar outra. Também chamado de número mágico. |
| Exercício 2027 | Imposto de 2026 · declaração em 2027 | O que aconteceu em 2026 entra na declaração de 2027. |
| Apuração | Cálculo do mês | — |
| Prejuízos a compensar | Prejuízos que reduzem o próximo imposto | — |
| IRRF | Imposto já retido | IRRF, o "dedo-duro". Vem na nota de corretagem. |
| DARF 6015 | Guia de pagamento (DARF 6015) | Emitida no site da Receita. |

### Ações e navegação

| Hoje | Passa a ser |
|---|---|
| Lançar, Lançar operação, Novo lançamento (+ Lançar), Lançamento Rápido, Registrar Lançamento | Registrar (botão global), Registrar compra, Registrar venda, conforme o tipo |
| Aportar, + Aportar | Registrar compra |
| Lançamento | Movimentação |
| Bolsa / Padrão · Outros / Previdência | Bolsa e cripto · Previdência e outros. A primeira também aceita Tesouro e renda fixa |
| Taxas / Emolumentos | Taxas |
| Consultar histórico (no Extrato) | Escolher período |
| Alternar modo de privacidade | Ocultar valores / Mostrar valores |
| CSV PT-BR ou Backup JSON | Planilha ou cópia de segurança |
| Cotações (15) | Atualizar cotações |
| Meus Ativos | Meus ativos |
| Risco e Metas | Risco e metas |
| Mercado ao Vivo | Mercado |
| Panorama de Mercado | Notícias e economia (celular: Notícias), depois do teste 0.3. Até lá, Panorama de mercado |
| Explorar Ativos | Explorar ativos |

Antes de renomear "Bolsa / Padrão", conferir quais classes cada aba aceita.

### Subtítulos dos destinos

| Destino | Proposto |
|---|---|
| Visão geral | Quanto você tem e como está indo |
| Meus ativos | O que você tem, quanto vale e quanto rendeu |
| Proventos | O que você recebeu e o que ainda vai cair |
| Extrato | Compras, vendas, aportes e proventos |
| Risco e metas | Concentração da carteira e distância das metas |
| Pendências | O que conferir e o que está em atualização |
| Mercado | Cotações e gráficos |
| Notícias e economia | Manchetes, juros, inflação e agenda |
| Explorar ativos | Pesquise, compare e crie alertas de preço |
| Independência financeira | Quanto juntar e em quanto tempo |
| Imposto de Renda | Confira vendas, bens e rendimentos antes de declarar |

## Estados

| Situação | Título | Texto | Ação |
|---|---|---|---|
| Carteira vazia em Proventos | Seus proventos aparecem aqui | Registre suas compras ou importe seu histórico para acompanhar o que recebeu e o que vai receber. | Registrar compra · Importar |
| Carteira vazia em Risco | Ainda não há o que analisar | Com a primeira posição, você vê onde o dinheiro está concentrado. | Registrar compra |
| Menos de 12 meses | Faltam meses para calcular | Este indicador precisa de 12 meses. Você tem 7. | — |
| Ativo sem preço | Sem preço | O saldo entra no total assim que houver cotação. | Informar saldo |
| Total parcial | Total parcial | 2 de 13 ativos estão sem preço e ficaram fora deste valor. | Ver quais |
| Falha sem dado anterior | Não conseguimos carregar sua carteira | Seus dados continuam salvos. Verifique a conexão e tente de novo. | Tentar novamente |
| Falha com dado anterior | Mostrando os dados das 14h07 | Não foi possível atualizar agora. | Tentar novamente |
| Mercado pausado | Pausado | — | Retomar |
| Mercado sem resposta | Sem atualização desde 14h07 | — | Tentar novamente |
| Filtro sem resultado | Nada com esses filtros | — | Limpar filtros |

"Seus dados continuam salvos" só pode aparecer em falha de leitura. Em falha de envio, vale a regra de `improve-portfolio-ux`: orientar a conferir o extrato.

## Erros

| Falha | Texto |
|---|---|
| Sem conexão | Você está sem internet. Conecte-se e tente de novo. |
| Demora | A resposta demorou mais que o normal. Tente de novo. |
| Serviço fora do ar | O serviço está indisponível agora. Tente em alguns minutos. |
| Sessão expirada | Sua sessão terminou. Entre de novo para continuar. |
| Conta sem acesso | Esta conta Google não tem acesso ao Comprei no Topo. |
| Sem permissão | Sua conta não pode fazer esta alteração. |
| Limite da IA | O resumo por IA atingiu o limite por enquanto. Tente mais tarde. |
| Dados mudaram | Sua carteira mudou desde que você abriu esta tela. Revise antes de salvar. |
| Envio sem confirmação | Não recebemos a confirmação. Confira o extrato antes de registrar de novo. |
| Desconhecida | Algo não saiu como esperado. Tente de novo. |

O código técnico vai para o registro de diagnóstico, não para a mensagem.
