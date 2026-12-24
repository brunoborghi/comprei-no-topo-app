# Spec Delta: assets-and-custom-curves

## MODIFIED Requirements

### Requirement: Mestre-Detalhe Responsivo de Ativos
On Desktop and tablet (`>= 768px`), `Meus Ativos` MUST display the filterable asset list at full available content width, with filters arranged above the list. Selecting an asset MUST open the `SecurityRaioXPane` in a right-side drawer (`460px`). On Mobile (`< 768px`), tapping an asset MUST drill into a full-screen detail view with a back navigation header. A lista MUST mostrar todas as posições do filtro atual, sem paginação. Ticker, saldo e metadados da linha MUST usar a escala tipográfica da identidade, sem tamanhos hardcoded abaixo desse piso. A tela MUST NOT exibir as faixas `Outros Ativos` e `Importar / Exportar`; esses atalhos permanecem no `⌘K` e no menu da conta.

#### Scenario: Valuation Graham e Bazin em Dart puro (Domain)
- GIVEN a security has `lpa > 0` and `vpa > 0`
- WHEN the Domain `ComputeValuationUseCase` executes
- THEN `grahamPrice` MUST equal `sqrt(22.5 * lpa * vpa)` and `grahamMarginPct = ((grahamPrice - price) / price) * 100`
- AND GIVEN average 5-year DPS (`avgDps5y > 0`) and desired DY (`desiredDyPct`, default `6%`)
- THEN `bazinPrice` MUST equal `avgDps5y / (desiredDyPct / 100)`.

#### Scenario: Lista em largura total no desktop
- **GIVEN** o usuário abre `Meus Ativos` em um viewport `>= 768px`
- **WHEN** a tela renderiza
- **THEN** a lista de ativos ocupa a largura útil do conteúdo, sem coluna fixa de 370px ao lado do Raio-X
- **AND** os filtros ficam acima da lista, em uma faixa horizontal
- **AND** a lista não pagina e não mostra as faixas `Outros Ativos` nem `Importar / Exportar`

#### Scenario: Raio-X em drawer no desktop
- **GIVEN** a lista full-width visível no desktop
- **WHEN** o usuário seleciona um ativo
- **THEN** o Raio-X abre no drawer direito e a lista permanece visível por baixo

### Requirement: Movimentações do Raio-X paginadas
A lista de movimentações do ativo no Raio-X MUST paginar pelo contrato de plataforma: pager em `>= 768px` e lazy load em `< 768px`. O cabeçalho MUST continuar mostrando o total de lançamentos.

#### Scenario: Ativo com muitas movimentações
- **GIVEN** um ativo com 35 lançamentos
- **WHEN** o usuário abre o Raio-X no desktop
- **THEN** a primeira página mostra 10 movimentações e o pager permite avançar
- **AND** o título informa o total 35
