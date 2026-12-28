# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Rentabilidade da classe pelo resumo gerencial
A lista de ativos MUST mostrar, no cabeçalho de cada classe, a rentabilidade de `managementScope.classes` quando o relatório a traz, com a nota de qualidade correspondente. Sem esse campo, o comportamento anterior MUST ser preservado.

#### Scenario: Classe estimada
- **GIVEN** um relatório com a classe em qualidade `estimated`
- **WHEN** a lista de ativos é exibida
- **THEN** o cabeçalho mostra a rentabilidade e a nota de estimativa

#### Scenario: Classe parcial
- **GIVEN** um relatório com a classe em qualidade `partial` e dois meses bloqueados
- **WHEN** a lista de ativos é exibida
- **THEN** o cabeçalho mostra a rentabilidade e a nota "2 meses sem dado"

#### Scenario: Classe indisponível
- **GIVEN** um relatório com a classe em qualidade `unavailable`
- **WHEN** a lista de ativos é exibida
- **THEN** o cabeçalho mostra o motivo do bloqueio no lugar do número

#### Scenario: Resumo sem o campo
- **GIVEN** um relatório sem `managementScope.classes`
- **WHEN** a lista de ativos é exibida
- **THEN** o cabeçalho usa a fonte anterior
