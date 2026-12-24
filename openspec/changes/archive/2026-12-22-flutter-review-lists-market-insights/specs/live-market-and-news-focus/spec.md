# Spec Delta: live-market-and-news-focus

## MODIFIED Requirements

### Requirement: Notícias e calendário paginados
O feed de notícias e o calendário MUST paginar com o contrato de plataforma. O total exibido MUST ser o total do recorte devolvido pela API, e não o tamanho de uma página intermediária. O teto de 28 notícias MUST deixar de valer.

#### Scenario: Feed de notícias além da primeira página
- **GIVEN** o backend possui mais de 10 notícias para o recorte atual
- **WHEN** o usuário avança a página no desktop ou rola no mobile
- **THEN** o próximo lote aparece e o total da aba coincide com o total do feed filtrado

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

## ADDED Requirements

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
