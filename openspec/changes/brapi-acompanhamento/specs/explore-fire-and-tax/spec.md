# Spec Delta: explore-fire-and-tax

## ADDED Requirements

### Requirement: Alerta avaliado no servidor
O app SHALL criar e mostrar alertas e SHALL NOT avaliá-los no aparelho. O estado de cada alerta SHALL vir do que o servidor gravou.

#### Scenario: Alerta em ativo fora da carteira
- **WHEN** o titular cria um alerta para um ativo do catálogo que não está na carteira
- **THEN** o alerta é aceito e fica ativo

#### Scenario: Alerta disparado
- **WHEN** o servidor grava o disparo de um alerta
- **THEN** o alerta aparece como disparado, com a hora e o preço
- **AND** oferece "Reativar"

#### Scenario: Disparo de variação do dia ou provento
- **WHEN** o servidor grava o disparo e mantém o alerta ativo
- **THEN** o alerta continua como "Monitorando" e mostra o último disparo, com a hora e o valor

#### Scenario: Regras novas
- **WHEN** o titular abre o formulário de alerta
- **THEN** pode escolher alta no dia, queda no dia e provento anunciado, além das regras anteriores

#### Scenario: Limite
- **WHEN** o titular tem 50 alertas ativos e tenta criar outro
- **THEN** o formulário explica o limite e não cria
