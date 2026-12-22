# Spec Delta: live-market-and-news-focus

## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Notícias e calendário paginados
O feed de notícias e o calendário MUST paginar com o contrato de plataforma. O teto de 28 notícias MUST deixar de valer.

#### Scenario: Feed de notícias além da primeira página
- **GIVEN** o backend possui mais de 20 notícias para o recorte atual
- **WHEN** o usuário avança a página no desktop ou rola no mobile
- **THEN** o próximo lote aparece e o total deixa de ficar preso em 28

### Requirement: Calendário filtrável pela carteira
O calendário MUST poder ser filtrado pelos tickers da carteira. Eventos macro sem ticker MUST permanecer visíveis nesse filtro.

#### Scenario: Calendário filtrado pela carteira
- **GIVEN** a carteira contém `WEGE3` e o calendário tem eventos de vários emissores e de macro
- **WHEN** o usuário ativa `Somente minha carteira`
- **THEN** permanecem os eventos dos tickers da carteira e os eventos macro sem ticker
- **AND** eventos de emissores fora da carteira somem

### Requirement: Carteira filtrável no Mercado ao Vivo
`Mercado ao Vivo` MUST permitir filtrar os ativos listados da carteira por classe e MUST mostrar, para cada papel visível, ticker, cotação e variação diária. Selecionar um papel MUST abrir o gráfico desse símbolo.

#### Scenario: Filtro por classe na carteira
- **GIVEN** a carteira tem Ações BR, FIIs e Stocks EUA
- **WHEN** o usuário escolhe a classe FIIs
- **THEN** só os FIIs listados aparecem, cada um com preço e variação do dia

### Requirement: Faixa macro personalizável e animada
A faixa superior de `Mercado ao Vivo` MUST permitir escolher índices, moedas, commodities e outros ativos de referência. A seleção MUST persistir. Quando o preço de um item da faixa mudar, a UI MUST sinalizar a direção da variação. O conjunto padrão MUST incluir IBOV, S&P 500, Dólar, IFIX e BTC.

#### Scenario: Incluir um índice na faixa
- **GIVEN** a faixa padrão visível
- **WHEN** o usuário adiciona Nasdaq e remove BTC
- **THEN** a faixa passa a mostrar Nasdaq no lugar de BTC
- **AND** a escolha permanece ao reabrir `Mercado ao Vivo`
