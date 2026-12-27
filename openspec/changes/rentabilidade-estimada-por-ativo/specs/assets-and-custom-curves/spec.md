# Spec Delta: assets-and-custom-curves

## MODIFIED Requirements

### Requirement: Origem da rentabilidade por ativo
`Meus ativos` e o Raio-X MUST exibir a rentabilidade do ativo a partir de `managementScope.instruments` quando o relatório trouxer o bloco, e a partir do acumulado da série estrita quando não trouxer. O app MUST NOT recalcular a rentabilidade nem substituí-la pela variação sobre o custo.

#### Scenario: Relatório com resumo por ativo
- **GIVEN** um relatório com `managementScope.instruments`
- **WHEN** a carteira é lida
- **THEN** cada ativo recebe `linkedPct`, a qualidade e o motivo de bloqueio do seu registro, casado pelo ticker sem espaços e em maiúsculas
- **AND** o valor da série estrita é ignorado para esse ativo

#### Scenario: Relatório anterior à mudança
- **GIVEN** um relatório sem `managementScope.instruments`
- **WHEN** a carteira é lida
- **THEN** a rentabilidade por ativo é a mesma de antes desta mudança

## ADDED Requirements

### Requirement: Qualidade e motivo da rentabilidade no Raio-X
O Raio-X MUST indicar quando a rentabilidade do ativo é estimada e, quando ela está indisponível, MUST informar o motivo recebido da API.

#### Scenario: Rentabilidade estimada
- **GIVEN** um ativo com qualidade `estimated`
- **WHEN** o usuário abre o Raio-X
- **THEN** o texto da rentabilidade termina em "· Estimada"

#### Scenario: Rentabilidade indisponível com motivo
- **GIVEN** um ativo sem rentabilidade e com motivo de bloqueio
- **WHEN** o usuário abre o Raio-X ou o detalhe da linha em `Meus ativos`
- **THEN** o motivo aparece em português, com o mesmo texto usado na tabela de rentabilidade da carteira

#### Scenario: Modo privacidade
- **GIVEN** o modo privacidade ativo
- **WHEN** o usuário abre o Raio-X
- **THEN** a rentabilidade continua mascarada como hoje
