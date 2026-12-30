# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Comparação com IDIV e SMLL
A comparação de retorno da Visão geral SHALL oferecer o IDIV e o SMLL entre as séries, quando a API os devolver.

#### Scenario: Série disponível
- **WHEN** a API devolve os retornos mensais do IDIV
- **THEN** o IDIV pode ser ligado na comparação, com cor e rótulo próprios

#### Scenario: Série ausente
- **WHEN** a API não devolve o SMLL
- **THEN** o SMLL não é oferecido, e nenhuma linha zerada é desenhada

### Requirement: Divergência de fonte como pendência
Quando a API informa `source_divergence` para um ativo, o app SHALL mostrar a pendência com texto próprio, sem alterar o valor exibido.

#### Scenario: Provento divergente
- **WHEN** a carteira traz `source_divergence` em um ativo
- **THEN** a pendência diz que o histórico conferido difere do publicado pela fonte e que o valor mostrado é o conferido
