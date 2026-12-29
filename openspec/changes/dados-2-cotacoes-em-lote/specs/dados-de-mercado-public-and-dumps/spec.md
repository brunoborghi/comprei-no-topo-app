# Delta: dados-de-mercado-public-and-dumps

## ADDED Requirements

### Requirement: Cotação brasileira em lote
A API SHALL consultar a brapi em lotes de até 20 papéis da B3, sem duplicata, e SHALL devolver cada cotação na chave pedida pelo cliente.

#### Scenario: Vinte e cinco papéis
- **GIVEN** 25 papéis elegíveis sem cotação guardada
- **WHEN** o cliente pede as cotações
- **THEN** saem duas chamadas à brapi

#### Scenario: Mercado misto
- **GIVEN** um pedido com `AAPL34`, `AAPL`, `VTI`, `PETR4`, um índice e o dólar
- **WHEN** a API monta o lote da brapi
- **THEN** só `AAPL34` e `PETR4` entram

#### Scenario: Papel trocado pelo provedor
- **GIVEN** uma resposta com `changed` verdadeiro e sem vínculo cadastrado
- **WHEN** a API lê o lote
- **THEN** o papel fica sem cotação e os demais seguem válidos

### Requirement: Uma coleta por janela
A API SHALL reaproveitar entre instâncias a cotação coletada na mesma janela de cinco minutos.

#### Scenario: Duas instâncias
- **GIVEN** duas instâncias que recebem os mesmos papéis dentro da mesma janela
- **WHEN** as duas respondem
- **THEN** cada papel foi consultado uma única vez

### Requirement: Cota paga por ciclo
A API SHALL contar as chamadas pagas pelo ciclo de cobrança e MUST NOT chamar a brapi quando a contagem não puder ser gravada.

#### Scenario: Oitenta e cinco por cento
- **GIVEN** 85% da cota do ciclo consumida
- **WHEN** a rotina de histórico pede dados à brapi
- **THEN** o pedido não sai e as cotações continuam

#### Scenario: Contador indisponível
- **GIVEN** o contador fora do ar
- **WHEN** um cliente pede cotações
- **THEN** nenhuma chamada paga sai e o último preço vem com a sua data

### Requirement: Preço com tipo, validade e finalidade
A API SHALL declarar se o preço é ao vivo, atrasado, de fechamento ou o último conhecido, até quando vale e se serve para estimar saldo ou disparar alerta.

#### Scenario: Horário do provedor sem horário do negócio
- **GIVEN** uma cotação da brapi durante o pregão
- **WHEN** a API responde
- **THEN** `tradedAt` é nulo, `priceKind` é `delayed`, `operational`, `valuationEligible` e `alertEligible` são falsos

#### Scenario: Preço vencido
- **GIVEN** uma falha de coleta e um preço guardado há dois dias
- **WHEN** a API responde
- **THEN** o preço vem como `last_known`, com a data original e sem elegibilidade
