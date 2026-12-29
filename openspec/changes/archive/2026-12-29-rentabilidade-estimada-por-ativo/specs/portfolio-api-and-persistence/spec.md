# Spec Delta: portfolio-api-and-persistence

## ADDED Requirements

### Requirement: Resumo gerencial de rentabilidade por ativo
A API `.NET 10` MUST publicar em `consolidatedSummary.returns.managementScope.instruments` um registro por ativo em carteira com `key`, `linkedPct`, `linkedQuality`, `from`, `months`, `estimates`, `blocker` e `blockerMonth`. O acumulado MUST ser calculado com os mesmos resolvedores de saldo e de proventos usados nos meses de `managementScope`. O bloco MUST NOT alterar a série estrita (`instruments`, `classes`, `portfolio`), `dailyTwr` nem `managementScope.months`.

#### Scenario: Proventos sem cobertura confirmada
- **GIVEN** um ativo listado cujos meses na série estrita têm `gap = income_coverage`
- **AND** pagamentos registrados no livro
- **WHEN** o relatório é construído
- **THEN** o registro do ativo tem `linkedPct` calculado com os pagamentos conhecidos, `linkedQuality = estimated` e `estimates.known_payments_only` maior que zero
- **AND** o último ponto da série estrita do mesmo ativo continua com `linkedPct` nulo

#### Scenario: Série inteiramente comprovada
- **GIVEN** um ativo sem nenhuma estimativa de saldo ou de proventos
- **WHEN** o relatório é construído
- **THEN** `linkedPct` é igual ao acumulado da série estrita e `linkedQuality = verified`

#### Scenario: Ativo com desdobramento
- **GIVEN** um ativo com ao menos um mês `split_basis`
- **WHEN** o relatório é construído
- **THEN** todos os meses com fechamento de mercado usam o custo do livro (`split_cost`), inclusive os anteriores ao evento
- **AND** o mês da data de corte usa o saldo atual da posição (`position_mark`)

#### Scenario: Posição encerrada e reaberta
- **GIVEN** um ativo vendido por inteiro e comprado de novo meses depois
- **WHEN** o relatório é construído
- **THEN** os meses sem exposição não entram em `months` e a corrente continua na recompra, com `linkedPct` não nulo

#### Scenario: Mês que não permite cálculo
- **GIVEN** um mês com saldo ausente, fluxo sem conversão, base não positiva ou taxa menor ou igual a -100%
- **WHEN** o relatório é construído
- **THEN** `linkedPct` é nulo, `linkedQuality = unavailable`, `blocker` traz o motivo e `blockerMonth` traz o mês

#### Scenario: Persistência e revisão
- **WHEN** o relatório é gravado e lido do Firestore
- **THEN** `managementScope.instruments` é preservado
- **AND** duas construções com os mesmos insumos produzem a mesma `revision`
