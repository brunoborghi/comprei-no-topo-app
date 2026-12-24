# Spec Delta: assets-and-custom-curves

## MODIFIED Requirements

### Requirement: Mestre-Detalhe Responsivo de Ativos
On Desktop and tablet (`>= 768px`), `Meus Ativos` MUST display the filterable asset list at full available content width, with filters arranged above the list. Selecting an asset MUST open the `SecurityRaioXPane` in a right-side drawer (`460px`). On Mobile (`< 768px`), tapping an asset MUST drill into a full-screen detail view with a back navigation header.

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

#### Scenario: Raio-X em drawer no desktop
- **GIVEN** a lista full-width visível no desktop
- **WHEN** o usuário seleciona um ativo
- **THEN** o Raio-X abre no drawer direito e a lista permanece visível por baixo

## ADDED Requirements

### Requirement: Movimentações do Raio-X paginadas
A lista de movimentações do ativo no Raio-X MUST paginar pelo contrato de plataforma: pager em `>= 768px` e lazy load em `< 768px`. O cabeçalho MUST continuar mostrando o total de lançamentos.

#### Scenario: Ativo com muitas movimentações
- **GIVEN** um ativo com 35 lançamentos
- **WHEN** o usuário abre o Raio-X no desktop
- **THEN** a primeira página mostra 20 movimentações e o pager permite avançar
- **AND** o título informa o total 35

### Requirement: Hidratação de ativo recém-incluído
Ao registrar compra, aporte ou importar um ticker listado ainda ausente da carteira, o app MUST buscar cotação, logo, perfil de mercado e eventos corporativos desse ticker e MUST disparar a reconciliação da carteira. Enquanto a hidratação ocorre, a posição MUST aparecer com estado de sincronização explícito.

#### Scenario: Primeira compra de um ticker novo
- **GIVEN** uma carteira sem `TAEE11`
- **WHEN** o usuário registra a primeira compra desse ticker
- **THEN** a posição entra na lista e o app busca cotação, perfil e eventos de `TAEE11`
- **AND** Proventos, calendário e DY passam a poder usar os eventos hidratados após a reconciliação
