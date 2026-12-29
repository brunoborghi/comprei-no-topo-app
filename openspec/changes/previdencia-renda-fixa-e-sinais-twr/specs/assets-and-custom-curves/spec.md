## ADDED Requirements

### Requirement: Amortização é devolução de principal
O app MUST ler `Amortização` como tipo próprio, do grupo `Evento corporativo`. Ela MUST reduzir custo e saldo pelo mesmo valor e MUST NOT contar como compra, venda, provento ou rentabilidade. Só títulos com `payments: amortizacao` MUST oferecer esse lançamento.

#### Scenario: Leitura do livro
- **GIVEN** um lançamento da API com `type` igual a `Amortização`
- **WHEN** o app lê a carteira
- **THEN** o tipo é `Amortização`, e não `Compra`

#### Scenario: Efeito na posição
- **GIVEN** um título com custo de R$ 1.000,00 e saldo de R$ 1.100,00
- **WHEN** há uma amortização de R$ 400,00
- **THEN** o custo passa a R$ 600,00 e o saldo a R$ 700,00
- **AND** o resultado continua em R$ 100,00

#### Scenario: Recusa da API
- **GIVEN** um título sem contrato de amortização
- **WHEN** o lançamento devolve `409` com `code: portfolio_conflict`
- **THEN** o app mostra o motivo recebido e mantém o formulário preenchido

### Requirement: Contrato de renda fixa no produto
O app MUST preservar `iof`, `maturity`, `liquidity` e `payments` na leitura, no cache e no backup, e MUST enviá-los só quando preenchidos. `liquidity: vencimento` MUST exigir `maturity`, e uma data de liquidez MUST NOT passar do vencimento.

#### Scenario: Produto com contrato
- **GIVEN** um produto com `maturity` `2028-01-10`, `liquidity` `vencimento` e `payments` `amortizacao`
- **WHEN** o app lê e exporta a carteira
- **THEN** os valores saem iguais no backup

#### Scenario: Produto sem contrato
- **GIVEN** um cadastro sem os quatro campos
- **WHEN** o app envia o produto
- **THEN** o pedido não contém nenhum deles

#### Scenario: Liquidez no vencimento sem data
- **GIVEN** um cadastro com `liquidity` `vencimento` e sem `maturity`
- **WHEN** a pessoa tenta salvar
- **THEN** o app pede o vencimento e nada é enviado

#### Scenario: Título vencido
- **GIVEN** uma posição com `pricing.reason` `matured` e `valueBrl` nulo
- **WHEN** ela é exibida
- **THEN** o app informa que o título venceu e não mostra saldo zero como valor

### Requirement: Posição avaliada por cota do plano
O app MUST mostrar `pricing.method: plan_quote` como cota do plano, com a data de `asOf`, e MUST NOT tratá-la como cotação de mercado. Sem cota, o valor MUST aparecer como indisponível.

#### Scenario: Cota disponível
- **GIVEN** uma posição com `plan_quote` e `asOf` `2026-11-30`
- **WHEN** ela é exibida
- **THEN** a origem do valor é "Cota do plano" com a data 30/11/2026
- **AND** nenhum preço de mercado é sugerido para lançamento

#### Scenario: Cota ausente
- **GIVEN** uma posição com `pricing.reason` `missing_quote`, `valueBrl` nulo e `balanceBrl` 0
- **WHEN** ela é exibida
- **THEN** o valor aparece como indisponível e o app pede o extrato do plano

#### Scenario: Cota antiga
- **GIVEN** uma posição com `plan_quote` e `estimatedAfter` preenchido
- **WHEN** ela é exibida
- **THEN** o app avisa que a cota está desatualizada e mostra a data dela
