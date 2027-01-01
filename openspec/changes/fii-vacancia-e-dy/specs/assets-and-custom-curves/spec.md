# Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Vacância física e financeira em Valuation
Valuation de um FII MUST mostrar `vacancyPct` como "Vacância física" e `financialVacancy` como "Vacância financeira", com a origem e o mês de referência. O app MUST NOT deduzir o tipo da vacância pela origem do número.

#### Scenario: Fundo com as duas
- **GIVEN** um fundo com `vacancyPct` 10,1 e `financialVacancy` 1,1 de novembro, do relatório do gestor
- **WHEN** o usuário abre Fundamentos no Raio-X
- **THEN** Valuation mostra "Vacância física" 10,1% e "Vacância financeira" 1,1%
- **AND** a financeira traz "Relatório do gestor · nov/2026", e a ajuda dela abre o relatório

#### Scenario: Declaração vencida
- **WHEN** passa o dia de `validUntil`, no horário de São Paulo
- **THEN** "Vacância financeira" não aparece

#### Scenario: Leitura sem a física
- **GIVEN** `vacancyPct` nula e a leitura do fundo com a taxa
- **WHEN** Valuation é mostrado
- **THEN** "Vacância física" traz o número da leitura do fundo, com a data de referência dele
- **AND** a financeira não ocupa o lugar dela

#### Scenario: Valores ocultos
- **GIVEN** valores ocultos
- **WHEN** Valuation é mostrado
- **THEN** as duas vacâncias e o DY continuam visíveis

### Requirement: Origem do DY do fundo
Quando a API informa `dividendYieldOrigin`, Valuation MUST mostrar o mês de referência na legenda do DY e a fonte, a data de referência e a da coleta na ajuda.

#### Scenario: DY completado pela API
- **GIVEN** um FII com `dividendYieldOrigin` da BRAPI, com referência em 30/12/2026
- **WHEN** o usuário abre a ajuda do DY
- **THEN** ela mostra "BRAPI", 30/12/2026 e a data da coleta

#### Scenario: DY vencido da BRAPI
- **GIVEN** um FII com `dividendYieldOrigin.stale` verdadeiro
- **WHEN** o usuário abre a ajuda do DY
- **THEN** ela mostra "Dado defasado", o motivo e a data da coleta

#### Scenario: DY dos demais indicadores
- **WHEN** a resposta não traz `dividendYieldOrigin`
- **THEN** o DY aparece sem origem própria

### Requirement: Motivo da falta no FII
A ajuda de P/VP, Vacância física e DY ausentes em um FII MUST dizer o motivo de `unavailable`, sem mostrar o código.

#### Scenario: Coleta vencida
- **GIVEN** um FII sem DY em nenhuma leitura e `brapi_stale` em `unavailable`
- **WHEN** o usuário abre a ajuda do DY
- **THEN** ela diz que a última coleta da BRAPI tem mais de um dia

#### Scenario: Fundo sem imóveis
- **GIVEN** um fundo sem imóveis e sem vacância
- **WHEN** Valuation é mostrado
- **THEN** a falta da vacância não é atribuída à BRAPI
