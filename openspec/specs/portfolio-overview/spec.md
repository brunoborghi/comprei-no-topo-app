# Capability: Visão Geral Executiva da Carteira

## Purpose
Fornece o painel executivo completo (`visao-geral`) consolidando patrimônio, rentabilidade, dividend yield, score fundamentalista, saúde de risco, maiores altas e baixas do dia, resumo de mercado, progresso FIRE, próximos proventos e alertas disparados.

## Requirements

### Requirement: Faixa de 4 KPIs Executivos
The Overview screen MUST display a 4-KPI summary band:
1. **Patrimônio Total (BRL)** (masked when privacy is active) + valor investido.
2. **Lucro / Variação Acumulada** (BRL e percentual).
3. **Dividend Yield Médio 12m (DY / Renda Projetada)**.
4. **Score Fundamentalista Ponderado (0–100)**.

#### Scenario: Grade 2x2 no mobile para reduzir rolagem
- GIVEN the user opens the Overview screen on a mobile viewport (`< 768px`)
- WHEN the 4-KPI summary band renders
- THEN the 4 KPI cards MUST be arranged in a responsive `2x2` grid with legible typography and zero text truncation or overflow
- AND the wealth evolution chart MUST become reachable with minimal vertical scrolling.

#### Scenario: Recálculo dinâmico com cotações ao vivo
- GIVEN live quotes are fetched from `GET /api/market/quotes`
- WHEN a listed asset price changes
- THEN the Overview screen MUST recalculate balance, percentage change, weight, and all 4 KPIs while preserving custom-curve assets (`Previdência / Outros`) untouched by exchange quotes.

### Requirement: Blocos Analíticos de Profundidade
The Overview screen MUST display wealth evolution (with non-overlapping mobile X-axis labels), allocation vs class targets (distinguishing `Na meta` vs `Acima da meta`), daily movers & top positions, portfolio health (Volatility, Sharpe, Beta unified with `Risco e Metas`), market pulse & news (`pt_BR`), and FIRE progress unified with `Simulador FIRE` and `Proventos`.

#### Scenario: Consistência de Beta e Meta FIRE com demais telas
- GIVEN the user views `Saúde e Risco da Carteira` and `Progresso FIRE` on the Overview screen
- WHEN the user navigates to `Risco e Metas` or `Simulador FIRE` without changing portfolio data or preferences
- THEN the portfolio Beta vs IBOV and the FIRE target income/patrimony/progress MUST match identically across all screens.

#### Scenario: Edição de metas de alocação com persistência
- GIVEN the user adjusts target percentages across the 6 asset classes
- WHEN the sum of targets differs from `100%`
- THEN `Salvar metas` MUST remain disabled with an explicit inline explanation (and quick `Normalizar para 100%` action)
- AND WHEN the user saves valid targets summing `100%`, the targets MUST persist locally and sync to `/users/{uid}` in Firestore if signed in.

### Requirement: Responsive Mobile KPI Cards Without Truncated Currency Values
KPI cards displayed in 2x2 grids on mobile viewports SHALL scale or adapt primary monetary values and concise titles so financial totals are never truncated with ellipses.

#### Scenario: Viewing 2x2 KPI grids on a narrow mobile screen
- **WHEN** the user opens Overview or FIRE Simulator on a mobile viewport (`< 420px` width)
- **THEN** primary currency and metric values remain completely readable without ellipsis truncation and card headers fit cleanly

### Requirement: Full-Width Focus BCB Banner on Mobile Overview
The Boletim Focus BCB summary banner inside the Market Pulse section SHALL stretch to the full available width on mobile viewports, aligned with the market index grid above it.

#### Scenario: Viewing Market Pulse on mobile Overview
- **WHEN** the user scrolls to "Pulso de Mercado & Focus BCB" on mobile
- **THEN** the Boletim Focus BCB banner spans the full card width rather than shrinking and centering inside the container

### Requirement: Pulse de cotações enquanto a Visão Geral estiver visível
Enquanto a Visão Geral estiver visível, o app MUST atualizar as cotações dos ativos listados e dos índices de referência em intervalo de 15 segundos. O pulse MUST pausar quando o app ou a aba estiver em background e MUST retomar ao voltar ao primeiro plano. Ativos de curva customizada (`Previdência / Outros`, Tesouro e Renda Fixa) MUST permanecer intocados pelas cotações de bolsa.

#### Scenario: Oscilação diária acompanha o pregão
- **GIVEN** a Visão Geral aberta com ativos listados e pregão em andamento
- **WHEN** passam 15 segundos com a tela visível
- **THEN** preços, saldos, pesos e a variação diária são recalculados com as cotações mais recentes de `GET /api/market/quotes`

#### Scenario: Pulse pausa em background
- **GIVEN** o pulse de cotações ativo na Visão Geral
- **WHEN** o app ou a aba vai para background
- **THEN** novas buscas de cotação param
- **AND** ao retornar ao primeiro plano o pulse retoma e busca cotações imediatamente

### Requirement: Maiores altas e baixas com pelo menos cinco ativos
O card `Maiores Altas e Baixas da Carteira` MUST listar até 5 ativos em alta e até 5 em queda, ordenados pela variação diária. A variação exibida MUST ser a oscilação do pregão, nunca o lucro acumulado desde o preço médio. Com o pulse de cotações ativo, a ordem e os percentuais MUST atualizar sem ação manual.

#### Scenario: Carteira com mais de cinco altas e cinco quedas
- **GIVEN** uma carteira com pelo menos 6 ativos listados em alta e 6 em queda no dia
- **WHEN** a Visão Geral renderiza o card de maiores altas e baixas
- **THEN** cada coluna mostra 5 ativos, do maior percentual para o menor em valor absoluto dentro do lado correspondente

#### Scenario: Pulse reordena o ranking
- **GIVEN** o card visível com o pulse de cotações ativo
- **WHEN** a variação diária de um ativo listado muda o bastante para alterar o top 5
- **THEN** o ranking e os percentuais refletem a nova cotação sem o usuário puxar para atualizar

### Requirement: Evolução Patrimonial sem o botão Recalcular
O card `Evolução Patrimonial` da Visão Geral MUST exibir a série consolidada e os controles de `Patrimônio` / `Retorno %` e, quando houver desvio, `Rebalancear`. O botão `Recalcular` MUST NOT aparecer nesse card, inclusive no mobile quando `Rebalancear` estiver visível.

#### Scenario: Desktop mostra o gráfico sem Recalcular
- **GIVEN** a Visão Geral em viewport `>= 768px` com histórico consolidado
- **WHEN** o card `Evolução Patrimonial` renderiza
- **THEN** o cabeçalho mostra `Rebalancear` se houver desvio e as abas `Patrimônio` / `Retorno %`, sem o botão `Recalcular`

#### Scenario: Mobile com desvio não esconde o recálculo atrás do gráfico
- **GIVEN** a Visão Geral em viewport `< 768px` com desvio de alocação
- **WHEN** o card `Evolução Patrimonial` renderiza
- **THEN** o card pode mostrar `Rebalancear` e as abas do gráfico, e o recálculo da carteira permanece disponível no menu do usuário

### Requirement: Score Fundamentalista honesto na faixa de KPI
O 4º KPI da Visão Geral MUST se chamar `Score Fundamentalista`. O valor MUST sair só de fundamentos disponíveis. Sem dado suficiente, o KPI MUST mostrar `—`. A UI MUST NOT rotular esse KPI como `Score Cerrado` nem completar o score com nota inicial fixa ou renda fixa constante.

#### Scenario: Home sem score inventado
- **GIVEN** a Visão Geral aberta
- **WHEN** a faixa de 4 KPIs renderiza
- **THEN** o quarto card mostra o rótulo `Score Fundamentalista`
- **AND** o rótulo `Score Cerrado` não aparece nesse card

### Requirement: Saúde da carteira com o mesmo cálculo de Risco
Volatilidade, Sharpe e beta da Visão Geral MUST ser os mesmos valores de `Risco e Metas`. A home MUST NOT estimar essas métricas por constante de classe.

#### Scenario: Saúde igual nas duas telas
- **GIVEN** a mesma carteira sem mudança de posição
- **WHEN** o usuário compara a saúde da Visão Geral com `Risco e Metas`
- **THEN** volatilidade, Sharpe e beta coincidem

### Requirement: Empty state da carteira com ação
Se a Visão Geral não tiver posição, a tela MUST oferecer importar, lançar ou explorar. Depois do skeleton, a UI MUST NOT permanecer em `Carregando carteira...` como estado final.

#### Scenario: Primeiro acesso sem posição
- **GIVEN** uma conta autenticada sem ativos
- **WHEN** a Visão Geral termina a carga
- **THEN** o empty state oferece o próximo passo
- **AND** não fica preso na mensagem de carregamento

### Requirement: Pulso e alocação em pt_BR
Percentuais da alocação e do progresso FIRE na Visão Geral MUST usar vírgula decimal. A classe de produtos customizados MUST aparecer como `Outros Ativos`. Manchete do pulso MUST usar título em português quando a fonte ou o payload trouxer esse título. A UI MUST NOT inventar tradução.

#### Scenario: Alocação com vírgula e nome vigente
- **GIVEN** a Visão Geral com alocação e progresso FIRE
- **WHEN** os percentuais e o nome da classe customizada renderizam
- **THEN** o percentual usa vírgula, como `35,5%`
- **AND** a classe aparece como `Outros Ativos`

### Requirement: Distância do topo
O gráfico de evolução do patrimônio MUST mostrar o nível do maior valor da série e a distância entre esse nível e o valor atual, e MUST ter uma frase que descreve essa distância no rótulo de acessibilidade. A frase MUST aparecer na tela só com a preferência "Mostrar leitura dos gráficos". O cálculo MUST usar a mesma série do gráfico, sem rota nova.

#### Scenario: Carteira abaixo do topo
- **GIVEN** uma série em que o último valor é menor que o maior valor
- **WHEN** o gráfico é exibido
- **THEN** o nível do topo aparece tracejado do maior valor até a borda direita
- **AND** o vão entre o nível e a série aparece hachurado
- **AND** a frase informa a distância em percentual, o valor do topo e há quantos dias

#### Scenario: Carteira no topo
- **GIVEN** uma série em que o último valor é o maior
- **WHEN** o gráfico é exibido
- **THEN** não há hachura
- **AND** a frase informa desde quando a carteira está no topo

#### Scenario: Valores ocultos
- **WHEN** o modo de privacidade está ativo
- **THEN** o nível e a hachura permanecem
- **AND** a frase não mostra valores em reais

### Requirement: Visão geral ordenada pela lente
A Visão geral MUST ordenar seus blocos pela visão escolhida, Técnica ou Fundamentos, sem remover nenhum bloco. Evolução do patrimônio e rentabilidade MUST ser blocos separados, cada um com o próprio período.

#### Scenario: Troca de lente
- **GIVEN** a Visão geral com a visão Fundamentos
- **WHEN** a pessoa escolhe a visão Técnica
- **THEN** rentabilidade, rentabilidade mensal e risco passam a vir antes de proventos e alocação
- **AND** todos os blocos da visão anterior continuam na página
