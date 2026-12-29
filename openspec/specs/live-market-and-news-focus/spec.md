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
`Mercado ao Vivo` MUST permitir filtrar os ativos listados da carteira por classe e MUST mostrar, para cada papel visível, só o ticker e a variação. A lista filtrada MUST aparecer inteira, sem paginação. Com o mercado aberto, a variação MUST ser a do dia. Com o mercado fechado, a variação MUST ser a do último fechamento. Selecionar um papel MUST abrir o gráfico desse símbolo.

#### Scenario: Filtro por classe na carteira
- **GIVEN** a carteira tem Ações BR, FIIs e Stocks EUA
- **WHEN** o usuário escolhe a classe FIIs
- **THEN** só os FIIs listados aparecem, cada um com ticker e variação
- **AND** o preço não aparece no chip e a lista não pagina

#### Scenario: Variação com mercado fechado
- **GIVEN** o pregão do papel está fechado
- **WHEN** o chip da carteira renderiza
- **THEN** a variação mostrada é a do último fechamento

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

### Requirement: Cotações, macroeconomia, Focus, Tesouro e fluxo
Cada série SHALL informar sua própria origem e referência temporal e distinguir estimativa, negociação, observação e coleta.

#### Scenario: Uma única série foi atualizada e as outras usam referência ou estão vencidas
- **WHEN** uma única série foi atualizada e as outras usam referência ou estão vencidas
- **THEN** o carimbo recente só vale para a série correspondente e nenhuma referência vira cotação operacional

#### Scenario: Faltam preços de comparação ou dois intervalos têm frequências incompatíveis
- **WHEN** faltam preços de comparação ou dois intervalos têm frequências incompatíveis
- **THEN** a variação fica indisponível sem inventar zero, enquanto uma variação medida de zero é mantida

#### Scenario: Mudança de ano no Focus
- **WHEN** a fonte publica um horizonte posterior a 2029 com apenas três observações semanais
- **THEN** o novo ano é consultável e o histórico mostra somente as semanas realmente disponíveis

### Requirement: Cobertura das notícias e agenda de eventos
O feed e o calendário SHALL identificar cobertura por fonte e manter publicação, data do evento e coleta independentes.

#### Scenario: Uma notícia se repete em dois lotes ou um evento aparece sem data
- **WHEN** uma notícia se repete em dois lotes ou um evento aparece sem data
- **THEN** há um item por identidade, ausência explícita e acesso ao detalhe sem perder o filtro

#### Scenario: Todas as fontes de uma janela falham
- **WHEN** todas as fontes de uma janela falham
- **THEN** a API informa indisponibilidade e a tela oferece recuperação em vez de afirmar que não há eventos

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
