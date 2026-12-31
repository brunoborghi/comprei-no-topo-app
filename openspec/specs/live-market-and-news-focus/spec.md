# Capability: Mercado ao Vivo, Notícias Reais e Boletim Focus BCB

## Purpose
Fornece acompanhamento em tempo real de índices globais e gráficos Candlestick interativos (`mercado`) e uma central dedicada de notícias reais do mercado/carteira, Boletim Focus BCB com gráficos de tendência, calendário de eventos e Resumo Diário Inteligente com IA (`noticias`).

## Requirements

### Requirement: Mercado ao Vivo e Gráficos Candlestick
The `Mercado ao Vivo` workspace MUST fetch live OHLCV candles from `GET /api/market/candles`, symbol suggestions from `GET /api/market/search`, and index quotes from `GET /api/market/quotes`.

#### Scenario: Ergonomia mobile com gráfico acima da dobra
- GIVEN the user opens `Mercado ao Vivo` on a mobile viewport (`< 768px`)
- WHEN the quote header and chart controls render
- THEN controls above the chart MUST be consolidated into a compact layout (primary actions + scrollable timeframe bar, with secondary controls such as auto-refresh interval and drawing tools accessible via an overflow menu) so the interactive candlestick chart is visible without excessive vertical scrolling
- AND the candle countdown label MUST use proper Portuguese (`Vela diária`).

#### Scenario: Integridade dos índices e transição limpa ao trocar de símbolo
- GIVEN the user views the index ticker strip and switches the active chart symbol (e.g., from `PETR4` to `ITUB4`)
- WHEN `IFIX` is rendered in the ticker strip
- THEN it MUST display the real formatted index value (e.g., `3.318 pts`, never an erroneous value like `12`)
- AND while the new symbol's quote and candles are loading, the header MUST display a loading/skeleton state instead of showing the previous symbol's price under the new ticker name.

#### Scenario: Troca de símbolo, período e indicadores técnicos
- GIVEN the user searches and selects a symbol (e.g., `PETR4`, `NVDA`, `^BVSP`) and toggles timeframe (`1d`, `5d`, `1mo`, `6mo`, `1y`) or indicators (`SMA 20`, `EMA 9`, `RSI`, `Volume`)
- WHEN the chart loads the bars
- THEN the chart MUST render cleanly across Android, iOS, and Web without blocking vertical page scroll gestures on mobile.

### Requirement: Feed Real de Notícias, Boletim Focus e Calendário
The `Notícias e Focus` workspace MUST fetch real headlines via `GET /api/market/news`, display complete BCB Focus expectations from `GET /api/market/macro`, and load the market calendar from the authenticated calendar endpoint. The news tab label MUST be `Notícias`.

#### Scenario: Formatação limpa no Focus, Calendário e estado de carregamento de notícias
- GIVEN the user opens `Notícias e Focus`
- WHEN headlines are still loading
- THEN the tab badge MUST NOT display a misleading `0` count prior to the first response completion
- AND raw market index symbols in news chips (`^GSPC`, `^IXIC`, `^BVSP`, `NG=F`) MUST be mapped to human-readable labels (`S&P 500`, `Nasdaq`, `Ibovespa`, `Gás Natural`)
- AND BCB Focus currency values MUST format in `pt_BR` (`R$ 5,70`, never `5.70R$`) and calendar dates MUST format as `dd/MM/yyyy`.

#### Scenario: Tipo do provento no calendário
- **GIVEN** a API devolve o título `RENDIMENTO` em um evento de fundo e `Dividendo` em um de ação
- **WHEN** o usuário abre o calendário ou os detalhes do evento
- **THEN** os títulos aparecem como `Rendimento` e `Dividendo`, na mesma grafia
- **AND** `JCP` continua em maiúsculas

#### Scenario: Filtragem de notícias somente da carteira
- GIVEN real news items are loaded
- WHEN the user toggles `Somente minha carteira`
- THEN only news whose `relatedTickers` intersect the user's owned tickers MUST remain visible.

### Requirement: Resumo Diário Inteligente com IA
The user MUST be able to trigger `POST /api/ai/market-briefing` passing portfolio tickers, allocation summary, top headlines, and Focus expectations, displaying sentiment, macro highlights, portfolio impact and watch items under the title `Resumo do dia`. The exact model metadata (`model`, `usedFallback`, `cached`) and the data sent to the AI MUST be available in `Sobre este resumo`, in plain Portuguese.

#### Scenario: Resposta rápida e tolerante a falhas
- GIVEN the user requests the daily market briefing
- WHEN the Cloud Run Express backend responds (primary model with 7s circuit breaker or fast fallback `gemini-3.5-flash-lite`)
- THEN the UI MUST render the structured briefing within a 25s client abort guard, or show a clear error message with a `Tentar novamente` action without hanging.

#### Scenario: Origem do resumo
- **WHEN** a pessoa abre `Sobre este resumo`
- **THEN** vê o modelo, o horário e os dados enviados, sem os termos `fallback` e `cache`

### Requirement: Notícias e calendário paginados
O feed de notícias e o calendário MUST paginar com o contrato de plataforma. O total exibido MUST ser o total do recorte devolvido pela API, e não o tamanho de uma página intermediária. O teto de 28 notícias MUST deixar de valer.

#### Scenario: Feed de notícias além da primeira página
- **GIVEN** o backend possui mais de 10 notícias para o recorte atual
- **WHEN** o usuário avança a página no desktop ou rola no mobile
- **THEN** o próximo lote aparece e o total da aba coincide com o total do feed filtrado

### Requirement: Calendário filtrável pela carteira
O calendário MUST poder ser filtrado pelos tickers da carteira. Eventos macro sem ticker MUST permanecer visíveis nesse filtro.

#### Scenario: Calendário filtrado pela carteira
- **GIVEN** a carteira contém `WEGE3` e o calendário tem eventos de vários emissores e de macro
- **WHEN** o usuário ativa `Somente minha carteira`
- **THEN** permanecem os eventos dos tickers da carteira e os eventos macro sem ticker
- **AND** eventos de emissores fora da carteira somem

### Requirement: Carteira filtrável no Mercado ao Vivo
`Mercado ao Vivo` MUST permitir filtrar os ativos listados da carteira por classe e MUST mostrar, para cada papel visível, o ticker e a variação. A lista ao lado do gráfico MUST mostrar também o preço, que é público e continua visível com valores ocultos. A lista filtrada MUST aparecer inteira, sem paginação. Com o mercado aberto, a variação MUST ser a do dia. Com o mercado fechado, a variação MUST ser a do último fechamento. Selecionar um papel MUST abrir o gráfico desse símbolo.

#### Scenario: Filtro por classe na carteira
- **GIVEN** a carteira tem Ações BR, FIIs e Stocks EUA
- **WHEN** o usuário escolhe a classe FIIs
- **THEN** só os FIIs listados aparecem, cada um com ticker e variação
- **AND** a lista não pagina
- **AND** se o papel aberto no gráfico não é um FII, o gráfico passa ao primeiro FII da lista

#### Scenario: Lista ao lado do gráfico
- **GIVEN** uma janela a partir de `1200px` com texto até 130%
- **WHEN** o Mercado é exibido com a carteira carregada
- **THEN** a carteira é uma lista ao lado do gráfico, e cada linha mostra ticker, preço na moeda do papel e variação
- **AND** o nome aparece quando difere do ticker
- **AND** o papel sem preço mostra `Indisponível`

#### Scenario: Chips em tela estreita
- **GIVEN** uma janela abaixo de `1200px` ou texto acima de 130%
- **WHEN** o Mercado é exibido com a carteira carregada
- **THEN** a carteira vem em chips abaixo do gráfico, e cada chip mostra ticker e variação, sem o preço

#### Scenario: Variação com mercado fechado
- **GIVEN** o pregão do papel está fechado
- **WHEN** a linha ou o chip da carteira é exibido
- **THEN** a variação mostrada é a do último fechamento
- **AND** a tela diz que o mercado está fechado

### Requirement: Faixa macro personalizável e animada
A faixa superior de `Mercado ao Vivo` MUST permitir escolher índices, moedas, commodities e outros ativos de referência. A seleção MUST persistir e MUST aplicar ao confirmar, inclusive com o gráfico aberto. A faixa MUST buscar a cotação de cada símbolo escolhido e MUST acomodar a seleção sem esconder itens. Quando o preço de um item da faixa mudar, a UI MUST sinalizar a direção da variação. O conjunto padrão MUST incluir IBOV, S&P 500, Dólar, IFIX e BTC.

#### Scenario: Incluir um índice na faixa
- **GIVEN** a faixa padrão visível
- **WHEN** o usuário adiciona Nasdaq e remove BTC
- **THEN** a faixa passa a mostrar Nasdaq no lugar de BTC
- **AND** a escolha permanece ao reabrir `Mercado ao Vivo`

#### Scenario: Aplicar a faixa com o gráfico aberto
- **GIVEN** o gráfico de `Mercado ao Vivo` está visível
- **WHEN** o usuário confirma uma nova seleção na faixa de referência
- **THEN** a faixa troca para os itens confirmados
- **AND** cada item novo mostra a cotação correspondente ou um estado de carregamento até ela chegar

### Requirement: Focus com horizontes até 2029
A aba Focus MUST mostrar, para cada indicador, os anos 2026, 2027, 2028 e 2029 presentes no snapshot. Os cards MUST caber na largura útil sem comprimir os valores.

#### Scenario: Snapshot com quatro anos
- **GIVEN** `GET /api/market/macro` devolve Selic para 2026, 2027, 2028 e 2029
- **WHEN** o usuário abre o Boletim Focus
- **THEN** o card de Selic mostra os quatro anos
- **AND** os valores permanecem legíveis no desktop e no mobile

### Requirement: Calendário com origens além do Copom
O calendário MUST carregar Copom, Fed, balanços e datas-com. A consulta MUST enviar os tickers da carteira. Um calendário que contenha só reuniões do Copom, quando as outras origens tiverem eventos no intervalo, MUST ser tratado como falha de cobertura.

#### Scenario: Calendário da carteira com várias origens
- **GIVEN** a carteira tem tickers com data-com ou balanço no intervalo e há reunião de Copom ou Fed no mesmo período
- **WHEN** o usuário abre o calendário
- **THEN** a lista inclui os eventos macro e os eventos dos tickers da carteira
- **AND** o filtro de categoria consegue isolar Copom, Fed, balanços e datas-com

### Requirement: Feed de notícias alinhado à esquerda
Cada item do feed de `Notícias` MUST ocupar a largura útil do card. Título, veículo, tickers e a ação de abrir a matéria MUST compartilhar a mesma borda esquerda da busca e do título da seção. Manchetes de tamanhos diferentes MUST NOT centralizar cada uma no próprio eixo.

#### Scenario: Manchetes longas e curtas na mesma borda
- **GIVEN** o feed de `Notícias` com pelo menos duas manchetes de comprimentos diferentes em um viewport `>= 768px`
- **WHEN** a lista renderiza
- **THEN** os títulos começam na mesma borda esquerda
- **AND** veículo, tickers e `Ler matéria` alinham-se a essa mesma borda
- **AND** nenhum item fica centralizado no meio do card

#### Scenario: Estado vazio continua centralizado
- **GIVEN** um filtro de notícias sem resultado
- **WHEN** o feed renderiza o estado vazio
- **THEN** a mensagem de vazio pode permanecer centralizada
- **AND** a busca e o título da seção continuam alinhados à esquerda

### Requirement: Manchetes antes do briefing
A aba `Notícias` MUST mostrar o feed antes do resumo de IA. O briefing permanece disponível como apoio, sem empurrar as manchetes para baixo da primeira dobra.

#### Scenario: Abrir Notícias com feed carregado
- **GIVEN** o feed de notícias já respondeu
- **WHEN** o usuário abre a aba `Notícias`
- **THEN** as manchetes aparecem antes do bloco de briefing
- **AND** o briefing continua acionável

### Requirement: Símbolo inicial e OHLCV do Mercado
`Mercado ao Vivo` MUST abrir no ativo listado de maior peso da carteira. Sem carteira listada, MUST abrir um índice de referência. OHLCV MUST usar `pt_BR`. No mobile, o candlestick MUST ficar visível sem empilhar faixa, busca, chips, toolbar e OHLCV inteiros acima dele.

#### Scenario: Carteira com posição dominante
- **GIVEN** a carteira tem um ativo listado de maior peso diferente de `PETR4`
- **WHEN** o usuário abre `Mercado ao Vivo` sem símbolo na rota
- **THEN** o gráfico abre nesse ativo de maior peso

#### Scenario: Gráfico mobile acima da dobra
- **GIVEN** `Mercado ao Vivo` em viewport `< 768px`
- **WHEN** a tela renderiza
- **THEN** o candlestick aparece sem rolagem longa pela faixa, busca e chips
- **AND** os preços OHLCV usam vírgula decimal

### Requirement: Gráfico do Mercado no tema do app
O gráfico do Mercado MUST receber do Flutter as cores de fundo, texto, grade, cursor, alta, baixa, série e indicadores, além do tamanho de fonte. A página do gráfico MUST NOT definir cores próprias quando o tema é enviado. O campo de tema MUST ser opcional no contrato da ponte.

#### Scenario: Alta e baixa
- **WHEN** o gráfico mostra velas
- **THEN** alta e baixa usam as cores de ganho e perda do tema ativo

#### Scenario: Troca de tema com o gráfico aberto
- **WHEN** a pessoa troca de tema
- **THEN** o gráfico muda de cor sem ser recriado e sem perder ampliação, período e indicadores

#### Scenario: Mensagem sem tema
- **GIVEN** uma mensagem de desenho sem o campo de tema
- **WHEN** a página do gráfico a recebe
- **THEN** o gráfico usa os valores padrão e desenha normalmente

### Requirement: Indicadores sem recriar o gráfico

O gráfico do Mercado SHALL ligar e desligar indicadores e trocar de tema sem recriar o gráfico, preservando o intervalo visível.

#### Scenario: Ligar um indicador com zoom aplicado

- **GIVEN** o gráfico com zoom em um trecho do período
- **WHEN** o usuário liga a média móvel de 50 períodos
- **THEN** a linha aparece e o trecho visível continua o mesmo

#### Scenario: Atualização automática com zoom aplicado

- **GIVEN** o gráfico com zoom em um trecho do período
- **WHEN** chegam velas novas do mesmo ativo, período e intervalo
- **THEN** as velas são atualizadas sem recriar o gráfico
- **AND** o trecho visível continua o mesmo

### Requirement: Contador e escala fora da página do gráfico

O tempo restante da vela e a ação "Restaurar escala" SHALL ser componentes do Flutter. A página do gráfico MUST NOT ter controles próprios.

#### Scenario: Tempo restante da vela

- **GIVEN** o gráfico em velas
- **WHEN** a leitura da vela é exibida
- **THEN** ela mostra o intervalo e o tempo restante, como "Vela diária · 05:56:40"
- **AND** em linha e em área o tempo restante não aparece

#### Scenario: Restaurar escala

- **GIVEN** o gráfico com zoom em um trecho do período
- **WHEN** a pessoa aciona "Restaurar escala"
- **THEN** o período inteiro volta a aparecer, sem recriar o gráfico

### Requirement: Legenda igual ao desenho

A legenda de indicadores SHALL usar a mesma cor da linha desenhada para cada indicador.

#### Scenario: Médias móveis

- **GIVEN** as médias de 9 e de 21 períodos ligadas
- **WHEN** o painel de indicadores é aberto
- **THEN** o ponto de cada média tem a cor da respectiva linha no gráfico

### Requirement: Compras do titular sobre as velas
O gráfico de velas MUST aceitar marcadores de compra, venda e provento e a linha do preço médio, enviados pelo Flutter, sem recriar o gráfico.

#### Scenario: Ativo que o titular possui
- **GIVEN** um ativo com compras registradas
- **WHEN** o gráfico de velas é exibido
- **THEN** cada compra aparece como marcador na vela da data
- **AND** o preço médio aparece como linha tracejada com etiqueta no eixo

#### Scenario: Ativo que o titular não possui
- **WHEN** o gráfico é de um ativo sem movimentações
- **THEN** nenhum marcador e nenhuma linha de preço médio aparecem

### Requirement: Contexto temporal de mercado
A superfície SHALL distinguir espera e atualização em notícias, agenda e cotações.

#### Scenario: Consulta incompleta
- **WHEN** uma cotação está pendente ou um evento não tem data
- **THEN** a interface sinaliza a lacuna sem fabricar valor, data ou horário de atualização

#### Scenario: Mercado sem variação confirmada
- **WHEN** o índice não tem preço utilizável ou a origem não trouxe variação
- **THEN** a faixa mostra um traço neutro e reserva zero para valor informado

#### Scenario: Leitura temporal e restauração
- **WHEN** a pessoa consulta uma vela e amplia a série
- **THEN** distinguir a atualização da cotação da consulta da série e da vela lida
- **AND** restaurar a janela completa com escala automática sem mudar ativo ou intervalo

### Requirement: Consulta independente de notícias, indicadores e eventos
O app SHALL identificar o contexto temporal, a cobertura e as limitações dos dados nas abas de Panorama de mercado.

#### Scenario: Fontes em velocidades diferentes
- **WHEN** uma das consultas demora ou falha
- **THEN** exibir as respostas disponíveis, usar skeleton oficial na primeira carga pendente e permitir nova tentativa na fonte com falha
- **AND** preservar o dado anterior somente quando pertencer à mesma consulta

#### Scenario: Manchete ou evento incompleto
- **WHEN** a pessoa abrir uma manchete ou um evento sem data válida
- **THEN** apresentar o detalhe local com indicação da lacuna e somente ações compatíveis com os dados disponíveis

#### Scenario: Série de referência
- **WHEN** Tesouro ou Fluxo B3 retornar uma série ilustrativa
- **THEN** identificá-la antes dos valores e ocultar a ação de aporte do título de referência

#### Scenario: Comparação por período
- **WHEN** a pessoa selecionar um indicador Focus ou mudar o intervalo do fluxo
- **THEN** usar horizontes disponíveis do mesmo boletim e impedir que respostas antigas substituam o intervalo solicitado
- **AND** evitar projeções semanais artificiais e comparações entre frequências incompatíveis

### Requirement: Cobertura e horários das notícias e da agenda
O feed e o calendário SHALL mostrar a cobertura recebida e distinguir publicação, data do evento e coleta.

#### Scenario: Detalhe sem perder o filtro
- **WHEN** a pessoa abre o detalhe de uma notícia ou de um evento sem data
- **THEN** a ausência da data é explícita e o filtro continua aplicado na volta

#### Scenario: Todas as fontes de uma janela falham
- **WHEN** a API informa que todas as fontes de uma janela falharam
- **THEN** a tela oferece recuperação em vez de afirmar que não há eventos

#### Scenario: Separação de horários
- **WHEN** a manchete foi coletada hoje sem data editorial nem URL de origem
- **THEN** o horário de coleta não é exibido como publicação e não é oferecido link vazio

### Requirement: Selo de atualização fiel ao dado
O selo do Mercado MUST refletir a última resposta válida, a situação do pregão e a pausa. Ele MUST NOT indicar atualização ao vivo durante uma falha.

#### Scenario: Falha com preço anterior
- **GIVEN** um preço recebido às 14h07
- **WHEN** a atualização seguinte falha
- **THEN** o preço permanece e o selo mostra `Sem atualização desde 14h07`, com nova tentativa

#### Scenario: Falha sem preço
- **WHEN** a primeira consulta falha
- **THEN** a tela mostra a falha e nenhum selo de atualização

#### Scenario: Pregão fechado
- **WHEN** o pregão está fechado
- **THEN** o selo informa que está fechado e a data do último preço

### Requirement: Cabeçalho da cotação com uma referência
O cabeçalho MUST mostrar ativo, preço, variação e um único horário de referência. Fonte e intervalo de atualização MUST ficar nas opções. Uma origem ausente MUST NOT ser substituída pelo nome de uma biblioteca.

#### Scenario: Origem ausente
- **WHEN** a cotação não informa a bolsa
- **THEN** o cabeçalho omite a origem

### Requirement: Indicadores técnicos com nome completo
Os indicadores do gráfico MUST ser apresentados em um seletor com nome completo e sigla.

#### Scenario: Escolher um indicador
- **WHEN** a pessoa abre `Indicadores`
- **THEN** encontra `Força relativa (RSI)` e os demais com nome e sigla
- **AND** a escolha não recarrega a cotação

### Requirement: Atualização automática em tela cheia
No Mercado, entrar em tela cheia MUST NOT interromper a atualização automática das cotações. Se a atualização parar por qualquer motivo, a tela MUST dizer isso junto do horário da cotação.

#### Scenario: Tela cheia no celular
- **WHEN** a pessoa entra em tela cheia no Mercado numa largura de 390 px e o intervalo de atualização passa
- **THEN** a cotação é atualizada como fora da tela cheia

#### Scenario: Velas em tela cheia no celular
- **WHEN** a tela cheia é exibida numa largura de 390 px
- **THEN** as velas têm ao menos a altura que têm fora da tela cheia

### Requirement: Nome do índice no título do Mercado
O título do Mercado MUST mostrar o nome de exibição do ativo ou índice. O símbolo técnico da fonte MUST NOT aparecer.

#### Scenario: Ibovespa selecionado
- **WHEN** o índice Ibovespa está selecionado
- **THEN** o título mostra o nome de exibição do índice
- **AND** "^BVSP" não aparece na tela

### Requirement: Leitura das velas para leitor de tela
O gráfico de velas MUST ter um resumo acessível com o ativo, o período, o último preço e a variação do período.

#### Scenario: Leitor de tela no gráfico
- **WHEN** o leitor de tela foca o gráfico de velas
- **THEN** ele anuncia o ativo, o período, o último preço e a variação

### Requirement: Fluxo de investidores sem cor de ganho e perda
Os totais de entrada e saída do fluxo de investidores MUST usar as cores de série do gráfico, com sinal e rótulo. As cores de ganho e perda MUST NOT ser usadas para entrada e saída de fluxo.

#### Scenario: Totais do fluxo
- **WHEN** o card de fluxo é exibido
- **THEN** entrada e saída se distinguem por sinal, rótulo e cor de série
- **AND** nenhum total usa o verde de ganho nem o vermelho de perda

### Requirement: Mercado e Panorama na largura toda
Mercado e Panorama de mercado MUST usar as margens do andaime de página e refluir pela largura da área. No Panorama, em áreas largas, o conteúdo MUST se organizar em mais de uma coluna, em vez de esticar uma coluna só. Cartões de cotação e de referência MUST respeitar a largura máxima por item, com uma exceção: quando há cinco ou mais cartões de índice e eles cabem sem rolar, eles MUST dividir a linha toda.

#### Scenario: Panorama em 2560
- **WHEN** o Panorama é exibido numa janela de 2560 px
- **THEN** as notícias e os blocos de apoio ficam lado a lado
- **AND** a linha de texto de uma notícia não passa de 680 px

#### Scenario: Mercado em 2560
- **WHEN** o Mercado é exibido numa janela de 2560 px
- **THEN** a margem lateral é de 32 px
- **AND** os cinco cartões de índice têm a mesma largura e vão da margem esquerda à direita

#### Scenario: Menos de cinco índices em 2560
- **WHEN** a pessoa deixa menos de cinco índices na faixa, numa janela de 2560 px
- **THEN** cada cartão para na largura máxima do item, e a sobra fica à direita

#### Scenario: Títulos do Boletim Focus em 2560
- **WHEN** a tabela do Boletim Focus divide a linha com os dois gráficos
- **THEN** os três títulos começam na mesma altura
- **AND** a instrução de selecionar um indicador é o subtítulo da tabela

#### Scenario: Preço na lista da carteira
- **WHEN** a lista da carteira mostra um ativo de preço largo
- **THEN** o preço tem o mesmo tamanho de letra dos outros

### Requirement: Frase de abertura do Mercado
O Mercado MUST abrir com uma frase que informa o peso do ativo selecionado na carteira. Um ativo fora da carteira ou um índice MUST NOT ter frase. A frase MUST usar só o que o estado da tela já tem. A distância da máxima de 52 semanas entra na frase com a mudança da Brapi, quando a cotação trouxer a máxima. A busca de ativo MUST ficar depois da frase.

#### Scenario: Ativo da carteira
- **GIVEN** VALE3 selecionado, com 12,8% da carteira
- **WHEN** o Mercado é exibido
- **THEN** a frase informa VALE3 e 12,8%

#### Scenario: Ativo fora da carteira
- **WHEN** o ativo selecionado não está na carteira
- **THEN** não há frase de abertura e ela não ocupa espaço

#### Scenario: Troca de ativo
- **WHEN** a pessoa seleciona outro ativo
- **THEN** a frase passa a ser a do novo ativo, sem animação

### Requirement: Caminho do ativo no Mercado
Quando o ativo selecionado está na carteira, o Mercado MUST oferecer um caminho para o Raio-X dele. Em janela a partir de 1200 px, o caminho MUST ficar ao lado da busca, na mesma linha, e MUST NOT tirar altura do gráfico. Abaixo disso, ou quando o texto ampliado não couber na linha, MUST ficar no bloco de caminhos, depois da faixa de índices.

#### Scenario: Tela larga
- **GIVEN** VALE3 selecionado e na carteira, numa janela de 1440 px
- **WHEN** o Mercado é exibido
- **THEN** "VALE3 está na sua carteira" aparece ao lado da busca, na altura dela
- **AND** o toque abre o Raio-X de VALE3

#### Scenario: Celular
- **GIVEN** o mesmo ativo numa janela de 390 px
- **WHEN** o Mercado é exibido
- **THEN** o caminho aparece no bloco de caminhos, depois da faixa de índices

#### Scenario: Ativo fora da carteira
- **WHEN** o ativo selecionado não está na carteira
- **THEN** não há caminho, e a busca ocupa o lugar dele

### Requirement: Frase de abertura do Panorama
A aba Notícias MUST abrir com a manchete do resumo do dia, com a marca de que foi gerada por IA, e o painel do resumo MUST NOT repeti-la. Sem resumo, MUST abrir com a contagem de notícias e de quantas citam ativos da carteira. A aba Boletim Focus MUST abrir com a Selic e o IPCA projetados para o ano. As demais abas MUST NOT mostrar frase de abertura.

#### Scenario: Notícias com resumo
- **WHEN** a aba Notícias é exibida com o resumo do dia disponível
- **THEN** a manchete do resumo abre a página, marcada como gerada por IA e com ponto final
- **AND** não aparece de novo no painel do resumo

#### Scenario: Notícias sem resumo
- **GIVEN** 4 notícias, 2 delas sobre ativos da carteira, e nenhum resumo
- **WHEN** a aba Notícias é exibida
- **THEN** a frase informa 4 notícias e 2 sobre a carteira

#### Scenario: Boletim Focus
- **GIVEN** Selic de 14,00% e IPCA de 4,30% projetados para 2026
- **WHEN** a aba Boletim Focus é exibida
- **THEN** a frase informa os dois números e o ano
