## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Resumo Diário Inteligente com IA
The user MUST be able to trigger `POST /api/ai/market-briefing` passing portfolio tickers, allocation summary, top headlines, and Focus expectations, displaying sentiment, macro highlights, portfolio impact and watch items under the title `Resumo do dia`. The exact model metadata (`model`, `usedFallback`, `cached`) and the data sent to the AI MUST be available in `Sobre este resumo`, in plain Portuguese.

#### Scenario: Resposta rápida e tolerante a falhas
- GIVEN the user requests the daily market briefing
- WHEN the Cloud Run Express backend responds (primary model with 7s circuit breaker or fast fallback `gemini-3.5-flash-lite`)
- THEN the UI MUST render the structured briefing within a 25s client abort guard, or show a clear error message with a `Tentar novamente` action without hanging.

#### Scenario: Origem do resumo
- **WHEN** a pessoa abre `Sobre este resumo`
- **THEN** vê o modelo, o horário e os dados enviados, sem os termos `fallback` e `cache`
