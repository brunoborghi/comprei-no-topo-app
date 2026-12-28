# Lentes: do analítico ao fundamentalista

Dois investidores abrem o mesmo ativo e fazem perguntas diferentes. O analítico pergunta "como o preço se comporta e quanto risco eu carrego?". O fundamentalista pergunta "o que é este negócio, quanto vale e quanto me paga?". O produto responde aos dois com o mesmo dado, mudando a ordem e a densidade, nunca escondendo.

Toda peça deste documento usa dado que a API já entrega. A coluna "Origem" cita a rota de `openspec/contracts/openapi.yaml`. Onde o esquema da rota é aberto, o executor lê o modelo Dart existente; se o campo não existir, a peça não entra e vira item em "Desvios". Nenhuma rota e nenhum campo novo.

## 1. A preferência

| Item | Decisão |
|---|---|
| Nome | `CntLens`: `price` (Preço) e `business` (Negócio) |
| Onde mora | `lib/core/preferences/app_lens_preference.dart`, ao lado de `app_density_preference.dart`, gravada em `shared_preferences` |
| Padrão | `business`. O produto nasceu para quem acompanha carteira de longo prazo |
| Onde troca | `CntSegmentedTabs` de dois itens no cabeçalho do Raio-X e da Visão geral; em Conta; na barra de comandos ("Lente Preço", "Lente Negócio") |
| O que muda | A ordem dos blocos, a aba que abre primeiro, as colunas padrão das tabelas e os indicadores da faixa |
| O que não muda | Nenhum dado some. Tudo da outra lente está a uma aba ou a um rolar de distância |
| Primeira abertura | Sem pergunta. O padrão vale, e a troca fica visível no cabeçalho |

Estado: `Cubit` simples (`LensCubit`) fornecido no topo do app, lido com `BlocSelector` nas páginas que reordenam. A troca reordena com `CntLensFade`: o conteúdo esmaece em 220 ms e a ordem muda de uma vez. Com movimento reduzido, troca seca.

## 2. Raio-X em duas lentes

Cabeçalho comum às duas: `CntAssetCell` `lg`, preço em `kpi`, `CntDelta`, `CntFreshness`, seletor de lente à direita, Registrar (`primary`), Ver no Mercado (`secondary`).

Faixa "Minha posição" comum às duas: quantidade, preço médio, saldo, resultado, peso na carteira, distância do topo.

### 2.1 Lente Preço

| # | Bloco | Conteúdo | Origem |
|---|---|---|---|
| 1 | Preço e minhas compras | Velas com os alfinetes de compra, as marcas de venda e provento e a linha do preço médio ([assinatura.md](assinatura.md) 1.3). Períodos em `CntSegmentedTabs` | `/api/market/candles`, movimentações |
| 2 | Leitura de compras | `CntStatStrip`: preço médio na faixa de 52 semanas (`CntRangeBar`), compras perto da máxima, melhor e pior compra | velas, movimentações, `fiftyTwoWeekHigh/Low` |
| 3 | Retorno por período | `CntPeriodReturns`: 1 mês, 3, 6, 12, desde a primeira compra. Por linha: ativo, CDI, Ibovespa e a diferença em p.p. | `ReturnReport.instruments`, `/portfolio/benchmarks` |
| 4 | Risco | `CntStatStrip`: oscilação, reação à bolsa (beta), retorno pelo risco (Sharpe), pior queda e tempo de recuperação. Cada métrica com `n` de meses usados e o motivo quando falta dado | `RiskReport.rows` (`volatility`, `beta`, `sharpe`, `n`, `reason`), `cnt_high_water` |
| 5 | Rentabilidade mês a mês | `CntReturnsTable` do ativo | `ReturnSeries.points.returnPct` |
| 6 | Valor da posição e topo | `CntSummitChart` | `ReturnSeries.points.balance` |

Abas seguintes: Negócio, Proventos, Movimentações.

### 2.2 Lente Negócio

| # | Bloco | Conteúdo | Origem |
|---|---|---|---|
| 1 | Quanto custa | `CntValuationStrip`: P/L, P/VP, EV/EBITDA, rendimento em 12 meses, valor de mercado. Cada um com `CntProvenance` | `FundamentusRow`, `DynamicAssetProfile.fundamentals` |
| 2 | Preço-teto | Bazin e Graham, cada um com `CntRangeBar` (preço de hoje contra o teto), margem em `CntDelta` e os parâmetros em `CntChoiceChips` | cálculo que já existe em `security_raiox_pane_valuation.dart`; `lpa`, `vpa`, `annualDps5y` |
| 3 | Quanto paga | `CntDividendLadder`: proventos por ação nos últimos 5 anos, em barras, com o rendimento sobre o preço de hoje e o **rendimento sobre o meu custo** ao lado. `CntPayoutBar`: parte do lucro distribuída | `annualDps5y`, `dy12m`, `lpa`, `avgPrice` |
| 4 | O negócio em 10 anos | `CntSmallMultiples`: seis quadros pequenos com a mesma escala de tempo: receita, lucro líquido, margem EBITDA, patrimônio líquido, dívida líquida, caixa livre. Cada quadro com o último valor e o crescimento anual composto | `/api/market/financials/{ticker}`: `revenueBn`, `netIncomeBn`, `ebitdaBn`, `equityBn`, `netDebtBn`, `freeCashFlowBn`, `ratios.cagr*` |
| 5 | Qualidade | Grade de `CntMetric.withProvenance`: ROE, ROIC, margem líquida, dívida líquida sobre EBITDA, liquidez corrente. Sem semáforo: o produto não inventa limite de "bom" ou "ruim" | `ratios` |
| 6 | Checklist fundamentalista | Nota em `CntMeter` linear e a lista de critérios com resposta e porquê | o que já existe em `security_raiox_pane_checklist.dart` |
| 7 | Documentos | Lista dos últimos documentos da CVM com data e tipo, abrindo fora do app | `documents` |

Abas seguintes: Preço, Proventos, Movimentações.

### 2.3 Fundos imobiliários

Na lente Negócio, os blocos 4 e 5 trocam por:

| Bloco | Conteúdo | Origem |
|---|---|---|
| Indicadores do fundo | P/VP, vacância, rendimento do FFO, rendimento em 12 meses, com `CntProvenance` | `FundamentusRow.pvp`, `vacancyPct`, `ffoYieldPct`, `dividendYieldPct` |
| Número mágico | `CntMagicNumber`: quantas cotas fazem o rendimento mensal comprar uma cota nova. Barra de progresso com as cotas que o investidor já tem e a frase "Faltam 38 cotas para o rendimento comprar uma cota por mês." | `price`, proventos dos últimos 12 meses por cota, `quantity` |

Cálculo do número mágico: 1.200 dividido pelo rendimento em 12 meses, em porcento, arredondado para cima. É o preço da cota dividido pelo provento mensal médio quando o rendimento é exato. Função pura em `lib/core/utils/magic_number.dart`, usada também pela Independência financeira. Sem 12 meses de proventos, o bloco mostra "Faltam N meses de proventos para calcular."

### 2.4 Renda fixa, Tesouro e cripto

Sem lente: não há negócio a analisar nem velas com sentido de compra. O seletor fica oculto e a tela segue [telas.md](telas.md) 4.

## 3. Visão geral em duas lentes

Primeira dobra comum: patrimônio em `hero`, variação do dia, `CntSummitChart`.

| Ordem | Lente Preço | Lente Negócio |
|---|---|---|
| 1 | Rentabilidade contra índices | Proventos por mês, com previsto |
| 2 | Rentabilidade mês a mês (`CntReturnsTable`) | Renda: recebido em 12 meses, média mensal, rendimento sobre o custo da carteira |
| 3 | Risco e retorno por classe (`CntRiskReturnScatter`) | Alocação e desvio da meta |
| 4 | De onde veio o resultado (`CntContribution`) | Maiores posições com P/L, P/VP e rendimento (`/portfolio/fundamentals`) |
| 5 | Alocação e desvio da meta | Rentabilidade contra índices |
| 6 | Proventos por mês | Risco e retorno por classe |

Depois dos seis blocos da lente vêm os demais: nada some. Maiores posições mostra a lista atual, sem P/L, P/VP e rendimento, que não têm modelo no app.

Faixa de indicadores: na lente Preço, rentabilidade, oscilação e distância do topo; na lente Negócio, investido, resultado, proventos em 12 meses e rendimento sobre o custo.

## 4. Meus ativos e a bancada

### 4.1 Colunas por lente

| Lente | Colunas padrão depois de Ativo |
|---|---|
| Preço | Cotação, hoje, "Recente" (`CntSparkline`, até cinco fechamentos), rentabilidade, do topo, oscilação, saldo |
| Negócio | Cotação, preço médio, rendimento, rendimento sobre o custo, proventos recebidos, saldo |

P/L e P/VP ficam fora até o app ler `/api/v1/portfolio/fundamentals`. Seletor de colunas em `CntPopover` com caixas de seleção, e "Restaurar padrão da lente". A escolha fica gravada por lente.

### 4.2 Bancada

Terceiro nível de densidade, acima de "Compacto", só a partir de 1200 px. Ativado em Conta, na barra de comandos ou pelo botão de densidade da tabela.

| Item | Medida |
|---|---|
| Altura da linha | 32 px (confortável 52, compacto 44) |
| Corpo | `label` 13 px, algarismos tabulares |
| Logo | 20 px |
| Largura | Rola só na vertical, sem coluna presa. As colunas que não cabem saem pela direita, menos o saldo, e "Mais N colunas" abre o seletor |
| Cabeçalho | Preso, com grupos de colunas ("Preço", "Posição", "Negócio") em `overline` |
| Rodapé | Preso, com totais e médias ponderadas |
| Micro-barra na célula | Em colunas de peso e rendimento, barra de 2 px sob o número, relativa ao maior da coluna |
| Linha em foco | Fundo `hover` e régua vertical de 1 px na coluna sob o cursor |
| Painel lateral | Em 1440 px ou mais, o Raio-X abre ao lado (largura 480) sem cobrir a tabela |

Teclado, com `Shortcuts` e `Actions`:

| Tecla | Ação |
|---|---|
| ↑ ↓ ou J K | Mudar de linha |
| Enter | Abrir o Raio-X |
| R | Registrar movimentação do ativo |
| G | Ver no Mercado |
| / | Filtrar |
| C | Colunas |
| L | Trocar de lente |
| Esc | Fechar painel ou limpar filtro |

As teclas aparecem em `CntKbd` no rodapé da tabela e num `CntPopover` aberto por "?". Nenhuma tecla de uma letra vale com um campo em foco.

**Flutter.** Um `ListView.builder` de altura fixa, com o cabeçalho e o rodapé fora dele. O pacote `two_dimensional_scrollables` foi medido na tarefa 10.1 e recusado: não mantinha 60 quadros por segundo na rolagem rápida ([medidas.md](evidencias/medidas.md)). Nenhuma dependência nova.

## 5. Componentes e gráficos novos

| Nome | Tipo | Responde a | Técnica |
|---|---|---|---|
| `CntSummitChart` | gráfico | Quão longe estou do topo? | `CustomPainter`. Provado |
| `CntReturnsTable` | tabela térmica | Em que meses ganhei e perdi? | `Table` com escala divergente; tinta por luminância. Provado |
| `CntPeriodReturns` | tabela | Fui melhor que o CDI e a bolsa em cada janela? | linhas com `CntDelta` e barra de diferença |
| `CntRiskReturnScatter` | gráfico | O risco que corro está sendo pago? | `ScatterChart` do `fl_chart`. Provado |
| `CntContribution` | gráfico | De onde veio o resultado? | barras horizontais ordenadas, a partir de `resultBrl` por classe ou ativo |
| `CntDistribution` | gráfico | Como se distribuem meus meses? | histograma de 9 faixas em `CustomPainter` |
| `CntValuationStrip` | faixa | Quanto custa? | `CntStatStrip` com `CntProvenance` |
| `CntDividendLadder` | gráfico | Quanto paga e está crescendo? | barras em `CustomPainter`, com o ano corrente hachurado |
| `CntPayoutBar` | barra | Quanto do lucro vira provento? | `CntSplitBar` com rótulo |
| `CntSmallMultiples` | gráfico | Como o negócio andou em 10 anos? | seis quadros de barras em `CustomPainter`, com a mesma escala de tempo |
| `CntMagicNumber` | bloco | Quanto falta para a renda se reinvestir sozinha? | `CntProgress` e frase |
| `CntProvenance` | marca | De onde vem este número? | ponto e `CntPopover` |
| Bancada de Meus ativos | tabela | Como comparo todas as posições? | `ListView.builder` de altura fixa |

Especificação de anatomia, estados e acessibilidade de cada um: mesma forma de [componentes.md](componentes.md) e [graficos.md](graficos.md), escrita pelo executor na primeira tarefa de cada PR e revisada antes do código (tarefa 10.2).

### 5.1 CntReturnsTable

- Linhas: anos, do mais recente para o mais antigo. Colunas: 12 meses, depois "Ano" e "CDI".
- Célula: 30 px de altura, raio 4, vão 2. Cor pela escala divergente de ganho e perda de [tokens.md](tokens.md), em 7 passos, com o meio em `surfaceElevated`. Faixa padrão de −3% a +3%; valores além saturam.
- Texto da célula: valor com sinal e uma casa, `caption` em peso 600. Tinta clara ou escura escolhida pela luminância do fundo (limiar 0,3).
- Mês em andamento: borda tracejada. Mês sem dado: vazio com "—".
- Abaixo de 600 px de largura: os meses viram `CntHeatGrid` sem número, e o toque abre o valor.
- Segundo sinal para quem não distingue as cores: o sinal está sempre escrito.

### 5.2 CntRiskReturnScatter

- Eixo X: oscilação anual, medida pelo servidor em 12 a 36 meses. Eixo Y: rentabilidade no mesmo período. Um círculo por classe (ou por ativo, em `CntSegmentedTabs`).
- Raio pelo peso, de 5 a 16 px. Preenchimento na cor da classe a 35% e contorno cheio de 1,5 px.
- Referências: carteira com o ponto de chegada; CDI e Ibovespa como losangos com rótulo, quando a tela tiver a oscilação deles. Hoje o domínio não a entrega, e só a carteira aparece.
- Linha tracejada da origem até o ponto da carteira, para ler "acima da linha, o risco foi mais bem pago que o da carteira".
- Classe com menos de 12 meses fica fora, e a legenda diz quantas ficaram.

### 5.3 CntSmallMultiples

- Grade de 3 por 2 no computador, 2 por 3 no tablet, lista no celular. Cada quadro: 120 px de altura.
- Cabeçalho do quadro: nome em `label`, último valor em `kpiSm`, crescimento anual composto de 5 anos em `CntDelta`.
- Desenho: barras de 10 anos, a última em `brand` e as demais em `borderStrong`; valor negativo abaixo da linha de zero, em `negative`. Margem em linha, não em barra.
- Cursor compartilhado: passar num quadro marca o mesmo ano nos seis. Um só `ValueNotifier<int?>` para todos.
- Ano sem dado: vão, sem interpolar.

## 6. Frases por gráfico

| Gráfico | Normal | Dados insuficientes |
|---|---|---|
| `CntSummitChart` | "2,7% abaixo do topo de R$ 189,4 mil, há 61 dias." | "Ainda sem histórico para medir o topo." |
| Rentabilidade contra índices | "24,1% em 16 meses, 5,8 p.p. acima do CDI." | "A comparação começa com o primeiro mês fechado." |
| `CntReturnsTable` | "19 de 24 meses positivos. Pior mês: −3,1%, em março de 2026." | "Ainda sem mês fechado." |
| `CntRiskReturnScatter` | "Ações BR renderam mais que a carteira com oscilação maior." | "Faltam N meses para medir a oscilação." |
| `CntContribution` | "Ações BR responderam por 46% dos ganhos." | "Sem resultado no período." |
| `CntDividendLadder` | "Proventos por ação cresceram 8% ao ano em 5 anos." | "Menos de dois anos de proventos." |
| `CntSmallMultiples` | "Receita cresceu 9% ao ano e o lucro, 12%, em 5 anos." | "Demonstrativos indisponíveis para este ativo." |
| `CntMagicNumber` | "Faltam 38 cotas para o rendimento comprar uma cota por mês." | "Faltam N meses de proventos para calcular." |
| Correlação | "FIIs e Ações BR andam juntos na maior parte do tempo (0,72)." | "Faltam N meses em comum." |
| Projeção | "Você chega lá em 2040, aos 51 anos." | "Informe o aporte mensal para projetar." |

Todas saem de `cnt_readouts.dart`, com teste por frase e por forma.
