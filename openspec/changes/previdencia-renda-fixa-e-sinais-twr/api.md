# Delta do contrato

Especificação para a Onda 1. Fonte: código e captura da API em `origin/main` (`f4007ee`, com os PRs 78, 81, 82, 84 e 85). Onde a captura omite algo que o código faz, está escrito "não está na captura".

Regras comuns às três rotas de extrato:

- Política `AllowlistedInvestor`, com `Authorization: Bearer`. Escopo `portfolio:read` na prévia e `portfolio:write` na gravação e na reversão.
- `401` sem autenticação e `403` sem escopo ou fora da lista de acesso (não estão na captura).
- A gravação e a reversão reconsultam a conta a cada chamada; a prévia, não. Conta revogada ou desativada: `403 {code: ACCESS_REVOKED}`. Consulta da conta indisponível: `503 {code: IDENTITY_UNAVAILABLE}`, e nada é lido nem gravado. Ver a seção 8.
- Valores monetários em BRL. Cotas com 4 casas. Meses `aaaa-mm`, dias `aaaa-mm-dd`.
- A captura tipa número como `["number","string"]`; a resposta real é número.

## 1. Rotas

```yaml
paths:
  /api/v1/portfolio/statements/preview:
    post:
      operationId: previewPlanStatementV1
      x-policy: AllowlistedInvestor
      tags: [Carteira]
      summary: Lê o extrato do plano e compara com o livro. Não grava.
      parameters:
        - { $ref: '#/components/parameters/StatementSource' }
        - { $ref: '#/components/parameters/StatementMode' }
      requestBody: { $ref: '#/components/requestBodies/StatementPdf' }
      responses:
        '200':
          description: Prévia. PDF ilegível também devolve 200, com o aviso unrecognized_layout. Sem cache.
          content:
            application/json:
              schema: { $ref: '#/components/schemas/StatementPreview' }
        '400':
          description: unknown_source, unknown_mode ou invalid_statement (tipo ou tamanho)
          content:
            application/json:
              schema: { $ref: '#/components/schemas/StatementRefusal' }
        '401': { description: Autenticação necessária }
        '403': { $ref: '#/components/responses/AccessRefused' }
        '409':
          description: portfolio_conflict, com a cobertura do livro incompleta
          content:
            application/json:
              schema: { $ref: '#/components/schemas/StatementRefusal' }
        '503': { $ref: '#/components/responses/PortfolioUnavailable' }

  /api/v1/portfolio/statements/import:
    post:
      operationId: importPlanStatementV1
      x-policy: AllowlistedInvestor
      tags: [Carteira]
      summary: Grava, em uma revisão, só o que a prévia marca como novo
      parameters:
        - { $ref: '#/components/parameters/StatementSource' }
        - { $ref: '#/components/parameters/StatementMode' }
        - { $ref: '#/components/parameters/StatementKey' }
        - { $ref: '#/components/parameters/StatementRevision' }
      requestBody: { $ref: '#/components/requestBodies/StatementPdf' }
      responses:
        '200':
          description: Gravado, ou nada novo (sem recibo e sem subir a revisão). A repetição confirmada devolve só o recibo.
          content:
            application/json:
              schema:
                anyOf:
                  - { $ref: '#/components/schemas/StatementImportResult' }
                  - { $ref: '#/components/schemas/StatementReplay' }
        '400':
          description: Os códigos da prévia ou invalid_operation (chave ou revisão malformada)
          content:
            application/json:
              schema: { $ref: '#/components/schemas/StatementRefusal' }
        '401': { description: Autenticação necessária }
        '403': { $ref: '#/components/responses/AccessRefused' }
        '409':
          description: Prévia com avisos (resultado com ok falso) ou portfolio_conflict (revisão alterada ou chave usada com outro arquivo)
          content:
            application/json:
              schema:
                anyOf:
                  - { $ref: '#/components/schemas/StatementImportResult' }
                  - { $ref: '#/components/schemas/StatementRefusal' }
        '410': { description: operation_expired. Recibo expirado }
        '428': { description: operation_precondition_required. Faltam os cabeçalhos }
        '503': { $ref: '#/components/responses/PortfolioUnavailable' }

  /api/v1/portfolio/statements/migrations/{id}/revert:
    post:
      operationId: revertPlanMigrationV1
      x-policy: AllowlistedInvestor
      tags: [Carteira]
      summary: Desfaz uma migração e devolve ao livro os lançamentos retirados. As cotas ficam.
      parameters:
        - name: id
          in: path
          required: true
          description: Idempotency-Key usada na migração
          schema: { type: string, pattern: '^[A-Za-z0-9_-]{1,96}$' }
        - { $ref: '#/components/parameters/StatementKey' }
        - { $ref: '#/components/parameters/StatementRevision' }
      responses:
        '200':
          description: Migração desfeita, inclusive os meses gravados depois dela. A repetição confirmada devolve só o recibo.
          content:
            application/json:
              schema:
                anyOf:
                  - { $ref: '#/components/schemas/StatementRevertResult' }
                  - { $ref: '#/components/schemas/StatementReplay' }
        '400': { description: invalid_operation }
        '401': { description: Autenticação necessária }
        '403': { $ref: '#/components/responses/AccessRefused' }
        '404': { description: Identificador inválido, inexistente ou de outro titular }
        '409':
          description: portfolio_conflict. Migração já desfeita, livro mudou ou revisão alterada
          content:
            application/json:
              schema: { $ref: '#/components/schemas/StatementRefusal' }
        '410': { description: operation_expired. Recibo expirado }
        '428': { description: operation_precondition_required. Faltam os cabeçalhos }
        '503': { $ref: '#/components/responses/PortfolioUnavailable' }
```

Não estão na captura: o corpo PDF, `source`, `mode`, os dois cabeçalhos, `401`, `403`, `410`, `503`, o `409` da prévia, e o `400` e o `409` da reversão.

## 2. Componentes do extrato

```yaml
components:
  parameters:
    StatementSource:
      name: source
      in: query
      required: false
      description: Leitor do emissor. Ausente, a API detecta pelo arquivo.
      schema: { type: string, enum: [ifm] }
    StatementMode:
      name: mode
      in: query
      required: false
      description: append acrescenta meses. migrate também retira os aportes em reais que o extrato substitui e guarda cópia.
      schema: { type: string, enum: [append, migrate], default: append }
    StatementKey:
      name: Idempotency-Key
      in: header
      required: true
      description: Vale para o mesmo arquivo, a mesma fonte e o mesmo modo.
      schema: { type: string, pattern: '^[A-Za-z0-9_-]{1,96}$' }
    StatementRevision:
      name: X-Expected-Revision
      in: header
      required: true
      schema: { type: integer, minimum: 0, format: int64 }
  requestBodies:
    StatementPdf:
      required: true
      description: O PDF original, de 5 bytes a 5 MB. Não é multipart.
      content:
        application/pdf:
          schema: { type: string, format: binary }
  schemas:
    StatementPreview:
      type: object
      required: [source, planId, planCnpj, through, ticker, units, balanceBrl, writable, months, rows, quotes, issues]
      properties:
        source: { type: string }
        planId: { type: [string, 'null'] }
        planCnpj: { type: [string, 'null'] }
        through: { type: [string, 'null'], pattern: '^[0-9]{4}-[0-9]{2}$', description: Último mês do extrato }
        ticker: { type: [string, 'null'], description: Perfil atual do plano }
        units: { type: number, x-unit: quota, description: 'Zero quando nada foi conciliado. Não é saldo zero.' }
        balanceBrl: { type: number, x-unit: BRL, description: 'Zero quando nada foi conciliado. Não é saldo zero.' }
        writable: { type: boolean, description: Verdadeiro só sem nenhum aviso em issues }
        months: { type: array, items: { $ref: '#/components/schemas/StatementMonth' } }
        rows: { type: array, items: { $ref: '#/components/schemas/StatementRow' } }
        quotes: { type: array, items: { $ref: '#/components/schemas/StatementQuote' } }
        issues: { type: array, items: { $ref: '#/components/schemas/StatementIssue' } }
        swap:
          description: Presente só em migrate, quando há lançamentos a substituir
          anyOf:
            - { $ref: '#/components/schemas/StatementSwap' }
            - { type: 'null' }
    StatementMonth:
      type: object
      required: [month, profile, ticker, quote, balanceBrl, units, status]
      properties:
        month: { type: string, pattern: '^[0-9]{4}-[0-9]{2}$' }
        profile: { type: string }
        ticker: { type: [string, 'null'] }
        quote: { type: number, x-unit: BRL_per_quota }
        balanceBrl: { type: number, x-unit: BRL }
        units: { type: number, x-unit: quota }
        status: { type: string, enum: [ok, blocked] }
    StatementRow:
      type: object
      required: [transaction, status]
      properties:
        transaction: { $ref: '#/components/schemas/AddTransactionRequest' }
        status: { type: string, enum: [new, existing, conflict] }
    StatementQuote:
      type: object
      required: [ticker, day, quote]
      properties:
        ticker: { type: string }
        day: { type: string, format: date }
        quote: { type: number, x-unit: BRL_per_quota }
    StatementIssue:
      type: object
      required: [month, code, detail]
      properties:
        month: { type: string, description: 'aaaa-mm; aaaa em migration_mismatch; vazio quando vale para o arquivo' }
        code:
          type: string
          description: >-
            Conhecidos: unrecognized_layout, unparsed_lines, missing_plan, missing_month, unsupported_movement,
            unknown_profile, total_mismatch, quote_mismatch, yield_mismatch, balance_mismatch, units_mismatch,
            legacy_rows, legacy_unsupported, migration_mismatch, recorded_conflict, quote_conflict, other_assets_changed.
            O cliente tolera códigos novos.
        detail: { type: string }
    StatementSwap:
      type: object
      required: [removed, pending, removedBrl, contributedBrl]
      properties:
        removed: { type: array, items: { type: string }, description: Identificadores dos lançamentos que saem }
        pending: { type: array, items: { $ref: '#/components/schemas/AddTransactionRequest' }, description: 'Aportes depois do último mês do extrato, sem quantidade nem preço' }
        removedBrl: { type: number, x-unit: BRL }
        contributedBrl: { type: number, x-unit: BRL }
    StatementImportResult:
      type: object
      required: [ok, preview, imported, quotes]
      properties:
        ok: { type: boolean }
        preview: { $ref: '#/components/schemas/StatementPreview' }
        imported: { type: integer, minimum: 0 }
        quotes: { type: integer, minimum: 0 }
        removed: { type: integer, minimum: 0 }
        receipt:
          anyOf:
            - { $ref: '#/components/schemas/OperationReceipt' }
            - { type: 'null' }
    StatementRevertResult:
      type: object
      required: [ok, restored, removed]
      properties:
        ok: { type: boolean }
        restored: { type: integer, minimum: 0 }
        removed: { type: integer, minimum: 0 }
        receipt:
          anyOf:
            - { $ref: '#/components/schemas/OperationReceipt' }
            - { type: 'null' }
    StatementReplay:
      type: object
      required: [receipt]
      properties:
        receipt: { $ref: '#/components/schemas/OperationReceipt' }
    StatementRefusal:
      type: object
      required: [code]
      properties:
        code: { type: string, enum: [unknown_source, unknown_mode, invalid_statement, invalid_operation, portfolio_conflict] }
        error: { type: string, description: Só em portfolio_conflict }
```

`OperationReceipt.action` ganha `plan_statement` e `plan_revert`.

## 3. Produto

Em `CreateCustomProduct` (que segue com `additionalProperties: false`) e no produto devolvido por `GET /api/v1/portfolio`, todos fora de `required`:

```yaml
iof: { type: [boolean, 'null'], description: 'Nulo: isento não paga; nos demais a API infere pelo nome RDB ou CDB.' }
maturity: { type: [string, 'null'], format: date }
liquidity: { type: [string, 'null'], description: 'diaria, vencimento (exige maturity) ou uma data até maturity. Gera o aviso da seção 5; não bloqueia nada.' }
payments: { type: [string, 'null'], enum: [bullet, juros_periodicos, amortizacao, null], description: 'Nulo equivale a bullet.' }
```

- `taxRegime` passa a ter efeito: `isento` ou `isenta`, `regressivo` ou `regressiva`, sem distinguir maiúsculas. Outro texto não muda o cálculo.
- `409` do cadastro: "Revisão alterada, chave divergente, código já utilizado ou contrato inválido", com `{code: portfolio_conflict, error}`. O `400` fica para cabeçalhos malformados.
- Vencido: `pricing.reason = matured` e valor nulo, a menos que exista saldo informado pelo titular, que prevalece.

## 4. Lançamento

`POST /api/v1/portfolio/transactions` ganha `requestBody` com `AddTransactionRequest`, hoje só citado em texto:

```yaml
AddTransactionRequest:
  type: object
  required: [date, type, assetClass, totalBrl]
  properties:
    date: { type: string, format: date }
    group: { type: [string, 'null'] }
    type: { type: string, enum: [Compra, Venda, Aporte, Retirada, Dividendo, Rendimento, JCP, Taxa/Corretagem, Desdobramento, Grupamento, Bonificação, Amortização] }
    ticker: { type: [string, 'null'] }
    assetClass: { type: string }
    quantity: { type: [number, 'null'] }
    unitPrice: { type: [number, 'null'] }
    totalBrl: { type: number, x-unit: BRL }
    feesBrl: { type: [number, 'null'], x-unit: BRL }
    status: { type: [string, 'null'] }
    notes: { type: [string, 'null'] }
    customProductId: { type: [string, 'null'] }
    currency: { type: [string, 'null'], enum: [BRL, USD, null] }
    externalId: { type: [string, 'null'] }
    eventFactor: { type: [number, 'null'] }
```

A captura marca `group`, `ticker`, `quantity` e `unitPrice` como obrigatórios e nuláveis. O app já os envia; confirmar a forma na Onda 1. `yieldCurve` segue o esquema já usado nas transações.

`Amortização`:

- Grupo `Evento corporativo`, `totalBrl` maior que zero, classe `Renda Fixa`, em ticker com posição e contrato `payments: amortizacao`. Fora disso, `409` `portfolio_conflict`.
- Devolve primeiro o principal, que não é tributado: reduz saldo e custo pelo mesmo valor e não é retorno, resgate nem provento. O que passa do principal ainda devido é rendimento pago junto, com IR e IOF estimados (seção 5).
- `POST /transactions`, `POST /imports/{id}` e `POST /import` usam a mesma regra. A compra pode vir no mesmo arquivo, em qualquer ordem.
- Uma linha recusada recusa o arquivo inteiro, sem gravação. `POST /imports/{id}`: `409` `portfolio_conflict`, com "Linha N rejeitada. Amortização exige uma posição de renda fixa com contrato que amortiza. Lote sem gravação." `POST /import`, que o app não usa: `400 {error}`, sem `code`.
- A importação por IA não oferece o tipo.
- Com `juros_periodicos` ou `amortizacao`, `Rendimento` sai do saldo rendido.

Ticker mantido em cotas recusa lançamento comum e importação com `409`: "Use o extrato do plano".

`firestore-contract.json`: `TransactionType` ganha `Desdobramento`, `Grupamento`, `Bonificação` e `Amortização`; `TransactionGroup` ganha `Conversão` e `Evento corporativo`; `customProducts.fields` ganha os quatro campos da seção 3, com `required: false`. As coleções `planQuotes` e `planMigrations` entram com `sdkAccess: denied` e `authority: financialAuthority`, como `customProducts`.

## 5. Avaliação

`PricingBasis.method` e `reason` continuam texto livre, com os valores novos descritos:

| Campo | Valor | Significado | Indisponibilidade |
|---|---|---|---|
| `method` | `plan_quote` | Cotas vezes a última cota do extrato. `asOf` é a data da cota. | `estimatedAfter` traz a data da cota quando ela é anterior a dois meses antes do mês corrente |
| `method` | `bank_statement` | Saldo do extrato do banco | IR estimado nulo |
| `reason` | `missing_quote` | Posição em cotas sem cota gravada | `valueBrl` nulo; `balanceBrl` vem 0 e não é saldo zero |

`profitabilityMethod` passa a aceitar `plan_quote` e, sem cota, `unavailable`.

### Juros e amortização pagos

`assets[].fixedIncome.payments`, em `GET /api/v1/portfolio`. Ausente quando o contrato não pagou nada. Valores em BRL.

```yaml
FixedIncomePayment:
  type: object
  required: [id, day, type, paidBrl, principalBrl, incomeBrl, estimatedIrRatePct, estimatedIrBrl, estimatedIofBrl, estimatedNetBrl]
  properties:
    id: { type: string, description: Identificador do lançamento }
    day: { type: string, format: date }
    type: { type: string, description: Rendimento ou Amortização }
    paidBrl: { type: number, x-unit: BRL }
    principalBrl: { type: number, x-unit: BRL, description: Parte sem imposto }
    incomeBrl: { type: number, x-unit: BRL }
    estimatedIrRatePct: { type: number, x-unit: percent, description: Média dos lotes no dia do pagamento }
    estimatedIrBrl: { type: number, x-unit: BRL }
    estimatedIofBrl: { type: number, x-unit: BRL }
    estimatedNetBrl: { type: number, x-unit: BRL }
```

É estimativa sobre o valor lançado, tratado como bruto. Não se soma ao IR do saldo.

No relatório fiscal, as linhas de `Rendimento` e `Amortização` desses contratos podem trazer `payment` (`paidBrl`, `principalBrl`, `incomeBrl`, `estimatedIrRatePct`, `estimatedIrBrl`, `estimatedIofBrl`), ausente nas demais. Não está na captura, que não descreve o relatório.

### Aviso de liquidez

`liquidityNotices`, em `GET /api/v1/portfolio`. Ausente quando não há aviso. É calculado na leitura, não é gravado e não bloqueia nada. Não existe em `GET /portfolio/positions`.

```yaml
LiquidityNotice:
  type: object
  required: [ticker, contractId, reason, redeemableFrom]
  properties:
    ticker: { type: string }
    contractId: { type: string }
    reason: { type: string, description: 'maturity (só no vencimento) ou grace_period (a partir de uma data). O cliente tolera outros.' }
    redeemableFrom: { type: string, format: date }
```

## 6. Reset

O `200` de `POST /api/v1/portfolio/reset` ganha `deletedCounts`, mapa de inteiros. Chaves conhecidas: `transactions`, `assets`, `customProducts`, `corporateEventOverrides`, `consolidated`, `planQuotes`, `planMigrations`. As mesmas valem em `ResetStatus.counts` e `progress`. Cópias anteriores podem não ter as duas últimas. O cliente tolera chaves novas.

## 7. Sinais do retorno diário

`returnReport.dailyTwr.months[]`. O esquema não muda (mapas de código para inteiro); entra a descrição:

| Código | Onde | Unidade da contagem | Significado |
|---|---|---|---|
| `contract_curve` | `estimates` | posição × dia | Rendimento pela curva do contrato |
| `curve_excess_redemption` | `estimates` | posição × dia | Resgate acima do saldo da curva |
| `estimated_ipca` | `estimates`, também em `managementScope` | posição × dia | IPCA ainda não publicado, estimado |
| `bank_statement` | `estimates` | posição × dia | Saldo do extrato do banco |
| `monthly_quote` | `estimates` | sempre 1 no mês | Cota mensal do plano; não é contagem |
| `curve_conflict` | `blockers` | posição × dia | Contratos divergentes na mesma posição. `returnPct` nulo, `quality: unavailable`, e os meses seguintes trazem `invalid_opening` |

### Nomes neutros

Repetem o valor do nome antigo, que continua publicado. São opcionais e nuláveis, e não mudam `returns.revision`.

| Nome antigo | Nome neutro |
|---|---|
| `dailyTwr.rdbSource` | `dailyTwr.fixedIncomeSource` |
| `scope` em `dailyTwr`, `managementScope` e `primaryManagement` | `neutralScope` |
| `managementScope.months[].deferredRdb` | `deferredFixedIncome` |
| `estimate` das métricas de risco | `neutralEstimate` |
| valor `portfolio_ex_rdb` | `portfolio_ex_deferred_fixed_income` |
| valor `portfolio_including_rdb` | `portfolio_including_fixed_income` |
| valor `daily_twr_with_rdb` | `daily_twr` |

As chaves dos mapas `estimates` e `blockers` não ganham segunda chave. A tradução vem em `returns.neutralSignals`, mapa de texto para texto: `rdb_deferred` → `fixed_income_deferred`, `rdb_curve` → `unsupported_curve`, `rdb_gross_cdi` → `contract_curve`, `rdb_excess_redemption` → `curve_excess_redemption`.

## 8. Recusas de acesso e indisponibilidade

```yaml
components:
  responses:
    AccessRefused:
      description: ACCESS_REVOKED (conta sem acesso) ou INSUFFICIENT_PERMISSION (falta de escopo)
      content:
        application/json:
          schema: { type: object, required: [code], properties: { code: { type: string } } }
    PortfolioUnavailable:
      description: Nada foi confirmado nesta resposta. Ver a tabela.
      content:
        application/json:
          schema: { type: object, properties: { code: { type: string }, error: { type: string } } }
```

| Resposta | Corpo | Onde | Tratamento no app |
|---|---|---|---|
| `403` | `{code: ACCESS_REVOKED}` | Toda rota, quando a conta sai da lista. Também por revogação em `export`, `reset`, `reset/{id}`, `reset/{id}/restore`, `statements/import` e `statements/migrations/{id}/revert` | Encerra a sessão |
| `503` | `{code: IDENTITY_UNAVAILABLE}` | As mesmas seis rotas | Mantém a sessão e permite repetir com a mesma chave |
| `503` | `{error}` | Transação disputada depois de 3 tentativas (antes, `500`), pausa de gravação ou banco indisponível, nas rotas da carteira | Mantém a sessão e permite repetir com a mesma chave |
| `503` | `application/problem+json`, com `traceId` | Banco disputado ou indisponível nas demais rotas (antes, `500`) | Igual |

Reset e restauração podem ter etapas anteriores confirmadas; repetir o mesmo pedido retoma de onde parou. Na captura, o `503` só consta nas rotas que já o declaravam.
