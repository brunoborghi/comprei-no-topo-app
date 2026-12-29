## ADDED Requirements

### Requirement: Amortização fora da importação por arquivo
A importação por planilha ou backup MUST marcar uma linha `Amortização` como ignorada, com o motivo, e MUST NOT enviá-la como inclusão, porque a API recusa o lote inteiro que a contém. As demais linhas MUST seguir normalmente.

#### Scenario: Arquivo com amortização
- **GIVEN** um arquivo com uma compra nova e uma amortização
- **WHEN** a prévia é exibida
- **THEN** a compra fica pronta para importar
- **AND** a amortização aparece como conflito, ignorada, com o motivo

#### Scenario: Linha marcada à mão
- **GIVEN** uma amortização na prévia marcada para importar
- **WHEN** o lote é enviado
- **THEN** a decisão da linha continua `ignore`

#### Scenario: Backup já importado
- **GIVEN** um backup com uma amortização que já está no livro
- **WHEN** a prévia é exibida
- **THEN** a linha aparece como duplicada
