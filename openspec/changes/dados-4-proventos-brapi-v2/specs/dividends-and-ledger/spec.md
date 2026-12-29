# Delta: dividends-and-ledger

## ADDED Requirements

### Requirement: Valor pago na época pela fonte
A API SHALL usar o valor original informado pela fonte quando ele existir, e MUST NOT aplicar sobre ele fator de desdobramento, grupamento ou bonificação.

#### Scenario: Bonificação posterior
- **GIVEN** um provento com valor original e uma bonificação posterior a ele
- **WHEN** a API calcula o direito
- **THEN** o valor por ação é o original, sem reajuste

#### Scenario: Valor original ausente
- **GIVEN** um provento sem valor original
- **WHEN** a API o lê
- **THEN** vale a reconstrução anterior, marcada como reconstruída, e nunca zero

### Requirement: Datas do provento com sentido próprio
A API SHALL manter separadas a data-com, a data ex, a aprovação e o pagamento, e MUST NOT preencher uma com a outra.

#### Scenario: Data ex ausente
- **GIVEN** um rendimento de FII sem data ex
- **WHEN** a API o publica
- **THEN** a data ex fica nula e a data-com é preservada

#### Scenario: Data de referência do informe
- **GIVEN** um rendimento cuja observação indica origem no informe mensal
- **WHEN** a API o concilia
- **THEN** ele não confirma data de pagamento

### Requirement: Troca de leitor sem duplicar
A API SHALL comparar os dois leitores antes da troca e SHALL preservar identificadores, ajustes manuais e cancelamentos.

#### Scenario: Mesmo evento nos dois leitores
- **GIVEN** um evento já guardado pelo leitor anterior e com ajuste manual
- **WHEN** o leitor novo traz o mesmo evento
- **THEN** existe um só direito, com o mesmo identificador e o ajuste mantido

#### Scenario: Amortização
- **GIVEN** um rendimento e uma amortização do mesmo FII no mesmo mês
- **WHEN** a renda é somada
- **THEN** a amortização não entra no rendimento nem no DY
