# Delta: portfolio-api-and-persistence

## ADDED Requirements

### Requirement: Fechamento diário por ativo
A API SHALL completar os fechamentos diários a partir da última data de cada ativo, e MUST preservar todo preço já presente na base privada.

#### Scenario: Bolsas com datas diferentes
- **GIVEN** um ativo da B3 com preço até terça e um ativo dos EUA com preço até sexta
- **WHEN** a carteira é reconciliada na quarta
- **THEN** o fechamento americano de segunda entra na série
- **AND** nenhum preço anterior muda

#### Scenario: Ativo ausente da base
- **GIVEN** uma ação que a base privada nunca cobriu
- **WHEN** a série é completada
- **THEN** só entram datas posteriores ao corte geral da base

#### Scenario: Pregão em andamento
- **GIVEN** uma fonte que devolve a barra do dia corrente
- **WHEN** a coleta grava os fechamentos
- **THEN** a barra do dia corrente não é gravada

### Requirement: Gravação de fechamentos sem perda
A API SHALL acrescentar ou corrigir fechamentos por dia em transação, SHALL guardar o valor substituído em revisão e MUST NOT apagar dias que o lote não traz.

#### Scenario: Lote parcial
- **GIVEN** um ativo com trinta dias guardados
- **WHEN** chega um lote com dois dias novos
- **THEN** o documento fica com trinta e dois dias

#### Scenario: Duas instâncias
- **GIVEN** duas instâncias que gravam dias diferentes do mesmo ativo ao mesmo tempo
- **WHEN** as duas terminam
- **THEN** os dois dias estão guardados

#### Scenario: Preço oficial depois do provisório
- **GIVEN** um dia guardado com origem provisória
- **WHEN** chega o fechamento oficial da B3 com outro valor
- **THEN** o oficial passa a valer e o anterior fica na revisão

#### Scenario: Histórico do Tesouro
- **GIVEN** um título do Tesouro com série completa guardada
- **WHEN** a coleta de ações grava os seus fechamentos
- **THEN** a série do título não muda

### Requirement: Preço em dólar sem câmbio
A API SHALL guardar o fechamento em dólar mesmo sem PTAX aplicável e SHALL declarar a falta na avaliação em reais.

#### Scenario: PTAX ausente
- **GIVEN** um fechamento em dólar guardado e nenhuma PTAX aplicável à data
- **WHEN** a carteira é avaliada
- **THEN** o dia não recebe valor em reais e o ativo aparece com o motivo `missing_fx`

#### Scenario: PTAX publicada depois
- **GIVEN** o mesmo fechamento e a PTAX já publicada
- **WHEN** a carteira é reconciliada
- **THEN** o preço é convertido uma única vez, sem nova consulta ao provedor

### Requirement: Cobertura de preços publicada
A API SHALL publicar, por mercado, o último pregão, quantos ativos eram esperados e quantos têm fechamento, com o motivo de cada falta.

#### Scenario: Ativo sem fechamento
- **GIVEN** quarenta ativos da B3 em carteira e um deles sem fechamento no último pregão
- **WHEN** o titular lê a carteira
- **THEN** a cobertura traz 39 de 40, o código do ativo, a última data e o motivo

### Requirement: Leitura nova sem efeito no cálculo oficial
Enquanto o modo do recurso for `compare`, a API SHALL coletar e comparar sem alterar retornos, saldos ou projeções publicadas.

#### Scenario: Comparação ligada
- **GIVEN** o modo `compare`
- **WHEN** a carteira é reconciliada
- **THEN** os retornos são idênticos aos do modo `legacy`
