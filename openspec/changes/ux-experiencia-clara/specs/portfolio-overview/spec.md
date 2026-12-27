## ADDED Requirements

### Requirement: Visão geral em ordem de prioridade
A Visão geral MUST apresentar primeiro o patrimônio, depois o resultado, os avisos que exigem ação e a evolução. O patrimônio MUST NOT se repetir em destaque na mesma tela. Risco e metas MUST aparecer como resumo com acesso à tela completa.

#### Scenario: Primeira tela no celular
- **GIVEN** uma largura de `390px` e texto a 100%
- **WHEN** a carteira termina de carregar
- **THEN** patrimônio, resultado e aviso pendente aparecem antes do gráfico
- **AND** o gráfico só destaca um valor quando a pessoa escolhe um ponto

#### Scenario: Resumo de risco e metas
- **WHEN** a pessoa chega ao resumo de risco e metas
- **THEN** vê até três sinais de risco e os três maiores desvios da meta
- **AND** a edição das metas abre em Risco e metas

### Requirement: Patrimônio parcial explicado
Quando houver ativo sem preço, a Visão geral MUST informar junto do valor quantos ativos ficaram de fora e MUST comparar patrimônio e valor investido na mesma base.

#### Scenario: Dois ativos sem preço
- **GIVEN** 2 de 13 ativos sem preço
- **WHEN** a Visão geral mostra o patrimônio
- **THEN** o texto informa que 2 de 13 ativos ficaram fora do valor e permite ver quais
- **AND** o gráfico não sugere perda causada pela falta de preço

## MODIFIED Requirements

### Requirement: Faixa de 4 KPIs Executivos
The Overview screen MUST display a 4-KPI summary band using the shared vocabulary:
1. **Patrimônio** (BRL, masked when privacy is active) + valor investido.
2. **Resultado sobre o custo** (BRL e percentual).
3. **Proventos estimados em 12 meses** + rendimento em 12 meses.
4. **Rentabilidade** acumulada, com o período de referência.

#### Scenario: Grade 2x2 no mobile para reduzir rolagem
- GIVEN the user opens the Overview screen on a mobile viewport (`< 768px`)
- WHEN the 4-KPI summary band renders
- THEN patrimônio e resultado MUST lead the band and the other KPIs MUST share a two-column row with legible typography and zero text truncation or overflow
- AND the wealth evolution chart MUST become reachable with minimal vertical scrolling.

#### Scenario: Recálculo dinâmico com cotações ao vivo
- GIVEN live quotes are fetched from `GET /api/market/quotes`
- WHEN a listed asset price changes
- THEN the Overview screen MUST recalculate balance, percentage change and weight while preserving custom-curve assets (`Previdência / Outros`) untouched by exchange quotes.

#### Scenario: Resultado e rentabilidade com sinais opostos
- **WHEN** o resultado sobre o custo é negativo e a rentabilidade é positiva
- **THEN** cada valor mantém o próprio sinal e oferece a explicação da diferença

### Requirement: Full-Width Focus BCB Banner on Mobile Overview
The market expectations summary (Boletim Focus) inside the `Mercado hoje` section SHALL stretch to the full available width on mobile viewports, aligned with the market index grid above it.

#### Scenario: Viewing Market Pulse on mobile Overview
- **WHEN** the user scrolls to `Mercado hoje` on mobile
- **THEN** the market expectations summary spans the full card width rather than shrinking and centering inside the container

## REMOVED Requirements

### Requirement: Score Fundamentalista honesto na faixa de KPI
**Reason**: O quarto indicador da Visão geral é a rentabilidade. O app não exibe score nessa faixa.
**Migration**: Nenhuma ação para o usuário. As notas por ativo continuam em Risco e metas.
