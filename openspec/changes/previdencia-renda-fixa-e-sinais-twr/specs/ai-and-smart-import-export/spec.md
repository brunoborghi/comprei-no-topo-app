## ADDED Requirements

### Requirement: Amortização na importação por arquivo
A importação por planilha ou backup MUST pedir a decisão da pessoa em cada linha nova de `Amortização` de renda fixa com valor, com o aviso de que, sem amortização no contrato, aquela parte do arquivo é recusada. Nas demais classes, ou sem valor, a linha MUST ficar ignorada, com o motivo, e MUST NOT ser enviada como inclusão. As outras linhas MUST seguir normalmente.

#### Scenario: Arquivo com amortização de renda fixa
- **GIVEN** um arquivo com uma compra nova e uma amortização de renda fixa de R$ 400,00
- **WHEN** a prévia é exibida
- **THEN** a compra fica pronta para importar
- **AND** a amortização aguarda a escolha entre importar e ignorar, e o envio só é liberado depois dela

#### Scenario: Amortização confirmada
- **GIVEN** uma amortização de renda fixa que a pessoa escolheu importar
- **WHEN** o lote é enviado
- **THEN** a decisão da linha é `include`

#### Scenario: Amortização fora da renda fixa
- **GIVEN** uma amortização de FII na prévia, marcada para importar
- **WHEN** o lote é enviado
- **THEN** a decisão da linha continua `ignore`

#### Scenario: Contrato que não amortiza
- **GIVEN** um lote com a amortização de um título sem contrato de amortização
- **WHEN** a API devolve `409` com o motivo da recusa
- **THEN** o app informa que a amortização exige contrato que amortiza, e não que os dados mudaram
- **AND** nenhuma linha do lote é dada como gravada

#### Scenario: Backup já importado
- **GIVEN** um backup com uma amortização que já está no livro
- **WHEN** a prévia é exibida
- **THEN** a linha aparece como duplicada
