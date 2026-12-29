# Design: Pendências da carteira

Caminhos da API relativos a `comprei-no-topo-api/src/`. Abreviações: `Dom` = `CompreiNoTopo.Domain/Services/`, `App` = `CompreiNoTopo.Application/UseCases/Portfolio/`, `Mkt` = `CompreiNoTopo.Infrastructure/Market/`.

Os pontos do código citados vêm de `main` em 28/12/2026. Confirme antes de editar.

## Regras gerais

- Teste de aceite antes do código, no molde dos testes vizinhos.
- Nenhum ticker, saldo ou valor do titular em código, teste, log, commit ou PR. Os testes usam livros sintéticos. O diagnóstico descreve o ativo pelo tipo ("uma ação com bonificação em 2025").
- Diferenciar zero, ausente e estimado. Todo número que dependa de aproximação leva um código de estimativa; um número com fonte documental não leva.
- Não alterar expectativa de teste existente para fazer passar. Se um teste de replay mudar, parar e reportar.
- Não lançar no livro o valor do arquivo importado. Ele só confirma data.
- Cada onda é um PR na API. A Onda 2 tem também um PR no app, depois do da API.

## Onda 1 · Proventos e preços que faltam

### D1.0 Diagnóstico (somente leitura)

O resultado entra em `diagnostico.md` nesta pasta.

1. **Parcela gêmea (P1).** Montar um livro sintético com dois eventos do brapi de mesma data ex, mesmo valor e datas de pagamento diferentes. Seguir do `ParseBrapiCashDividends` (`Mkt/MarketProxyService.Dividends.cs`) até `incomeBook.rights` e anotar onde um dos dois some. Candidatos: `CanonicalizeServerEvents`, `MergeCollectedHistory`, a gravação por `Id` no repositório e `CorporateDividendCanonicalizer`.
2. **Bonificação (P2).** Para uma ação com bonificação recente, ler a resposta bruta do brapi (`dividendsData.stockDividends`): presença do evento, texto de `label`, `factor` e `lastDatePrior`. `BrapiQuantityFactors` só aceita `BONIFICACAO`, `DESDOBRAMENTO` e `GRUPAMENTO` em maiúsculas e sem acento. Verificar também se o evento persistido foi gravado antes de a bonificação existir e nunca foi reposto.
3. **Brapi ausente (P3).** Para duas das ações que só têm eventos do Yahoo, chamar o brapi com o token do servidor, fora do prazo de 3 s. Registrar: há `cashDividends`? Em quanto tempo responde? A chave de pausa (`brapi:paused:*`) estava ligada?
4. **Preço diário (P5).** Confirmar em `App/TwrMarketRefresh.cs` quais classes entram na extensão e, em `Mkt/TreasuryPriceService.cs`, que as linhas diárias do CSV são descartadas.

Critério de saída: cada "a confirmar" de `proposal.md` vira "confirmado" ou "descartado". Se um achado contrariar D1.1 a D1.3, ajustar o design antes de seguir.

### D1.1 Parcelas de mesmo valor

O identificador do evento em dinheiro passa a distinguir a parcela. Para o brapi: `{ticker}_{tipo}_{dataEx}_{valor}_{dataPagamento}` quando houver data de pagamento. Toda chave de deduplicação de evento em dinheiro, nos pontos achados em D1.0, passa a incluir a data de pagamento.

Cuidado com o histórico persistido: o evento antigo, com o identificador curto, precisa ser reconhecido como a primeira parcela e não virar uma terceira linha. A fusão trata o identificador curto como igual ao longo de mesma data de pagamento.

A regra de `WithoutSettled` (evento do feed sem data de pagamento abatido pelas parcelas pagas) não muda; com as duas parcelas presentes, o resto do feed zera.

Testes: duas parcelas iguais viram dois direitos pagos; histórico com identificador curto mais coleta nova não duplica; evento do feed de valor igual à soma das parcelas some por inteiro.

### D1.2 Valor da época

Um provento vale a quantidade da época vezes o valor pago na época. A reposição usa uma só lista de fatores por ticker, na ordem:

1. `stockDividends` do brapi, com o rótulo normalizado (maiúsculas, sem acento, sem espaço nas pontas).
2. Na falta do evento no brapi, os eventos de quantidade já conciliados do ticker (feed do Yahoo ou B3 oficial), com a mesma regra de data de `BrapiQuantityFactors`.

Nunca as duas ao mesmo tempo para o mesmo evento de quantidade: a chave é data mais fator, com tolerância de 7 dias e 2% (a mesma de `SplitReconciliation`).

Evento do brapi já persistido com o valor dividido é reposto na leitura: a reposição roda sobre o histórico fundido, não só sobre a coleta nova. Para não repor duas vezes, o evento guarda o fator já aplicado (`restated`), e a reposição aplica só a diferença.

Testes: bonificação presente só no feed repõe o valor; bonificação presente nas duas fontes repõe uma vez; evento persistido antes da bonificação é reposto depois dela; evento na data da bonificação não é reposto.

### D1.3 Brapi por inteiro

- `lastDatePrior` passa a preencher `RecordDate` do evento do brapi. `ExDate` continua como está, para não mudar identificador nem deslocar o evento.
- Se D1.0 mostrar prazo: o brapi sai do prazo comum de 3 s da coleta de um ticker e ganha prazo próprio. Uma coleta em que o brapi falhou não conta como "sem proventos": ela é repetida na próxima reconciliação e não substitui o que estava salvo.
- Se D1.0 mostrar ausência do dado: o evento do Yahoo sem par segue D1.4, e o ticker é anotado em `diagnostico.md`.

Testes: evento do brapi sai com data de registro; falha do brapi mantém os eventos do brapi já salvos.

### D1.4 Data de pagamento por evidência

Um direito sem data de pagamento procura a data nesta ordem:

1. **Catálogo de evidências** (o que hoje alimenta `income-evidence`): mesmo ticker, data de elegibilidade a até 5 dias da data ex, valor por unidade a até 2%. O direito recebe a data de pagamento e o código `payment_date_evidence`.
2. **Arquivo importado**, quando aceito para o ticker: um pagamento do mesmo ticker entre a data ex e 90 dias depois, com valor líquido entre 69% e 102% do bruto esperado (a mesma faixa de `ManagementIncome`). O direito recebe só a data, com o código `reference_payment_date`. Cada pagamento do arquivo serve a um direito.

O valor do direito continua sendo quantidade vezes valor por unidade, com o imposto estimado de hoje. Com a data, o direito passa a `paid` ou `upcoming` pelas regras atuais e entra na renda do mês do pagamento. `ex_date_income` deixa de ser usado para esse direito.

O que continuar sem data segue `missing_payment`.

Testes: evento em dólar com evidência vira `paid` na data da evidência; sem evidência e com pagamento no arquivo, recebe a data do arquivo e mantém o valor calculado; pagamento do arquivo não serve a dois direitos; sem nenhuma das duas fontes, continua `missing_payment`.

### D1.5 Direitos não resolvidos sem corte

`incomeBook` ganha:

- `rightsTotal`: quantidade de direitos antes do corte.
- `unresolved`: todos os direitos em `missing_payment`, `missing_fx` ou `review`, do histórico inteiro, com os mesmos campos de `rights`, limitados a 500.

`rights` continua cortado em 500, para a tela de proventos. `fire.income.unresolved` passa a contar o histórico inteiro.

### D1.6 Preço diário de Tesouro e cripto

- **Tesouro:** `TreasuryPriceService` passa a guardar as linhas diárias do CSV do Tesouro Transparente dos títulos em carteira, e o retorno diário as usa depois do corte do arquivo de preços. O preço de venda (resgate) é o usado, como no saldo.
- **Cripto:** a extensão diária passa a incluir a classe, pela mesma fonte de candles já usada para a cotação.

O prazo de 4 s da extensão não muda. Um ticker que não coube continua carregado, com o rótulo de hoje.

Testes: título do Tesouro com linha diária não gera `ledger_cost` nem `carried_price` em dia útil; cripto com candle diário idem.

## Onda 2 · Pendências honestas

### D2.1 Dia sem pregão e dia corrente

- `carried_price`, `ledger_cost` e `price_older_than_week` só contam dia de pregão do mercado do ativo: dia útil brasileiro para ativos em reais (`FixedIncomeYieldEngine.IsBusinessDay`), segunda a sexta para ativos em dólar, todo dia para cripto. A idade de "mais de uma semana" passa a ser medida em pregões (mais de 5).
- O dia corrente não conta para nenhum dos três, nem para `missing_cdi`, antes de existir fechamento ou CDI do dia.
- No app, `quoteDate`, `cdi` e `price` (por `estimatedAfter`) só viram item quando o atraso passa de um dia útil.

### D2.2 Comparação de proventos

`TwrPayments` passa a casar por ticker dentro de uma janela de 5 dias corridos, o mais próximo primeiro, cada pagamento uma vez. O valor casa com tolerância do maior entre R$ 0,05 e 2% para reais, e 5% para dólar, por causa do câmbio do dia do crédito. O que casa por data e não por valor é `differentAmount`; o resto, `referenceOnly` ou `bookOnly`.

### D2.3 Estimativa é estimativa

- `known_payments_only` só entra no mês que tem, para algum ativo em carteira, direito não resolvido ou coleta de proventos em falha.
- `tax` só entra quando a alíquota estimada é maior que zero.
- `income_proof`, `bank_statement` e `closed_position` saem de `estimates`. `income_proof` e `bank_statement` passam para um mapa novo, `evidence`, ao lado de `estimates`, com a mesma contagem.
- `ptax` só rotula o mês da compra convertida, no retorno diário e no resumo gerencial.
- `rdb_gross_cdi` conta um por RDB por mês, não por dia.
- Mês do retorno diário sem nenhuma estimativa e sem bloqueio é `verified`. Instrumento e classe já seguem essa regra.
- `lastPtaxDate` passa a ser a última data da série da PTAX carregada.

### D2.4 `income_coverage`

- A data de registro só é exigida de evento com data ex dentro de um período com posição no ativo.
- `IncomeUnavailable` deixa de ser da carteira: vira o conjunto dos tickers afetados.
- Direito com data de pagamento por D1.4 não bloqueia.

Com D1.3 e D1.4, uma ação da B3 com brapi e uma ação dos EUA com evidência passam a poder limpar o bloqueio.

### D2.5 App

- `PortfolioIssues` lê `incomeBook.unresolved` quando presente; sem o campo, mantém a leitura de `rights`.
- `missing_payment` com data ex há até 90 dias fica em `incomeDate`, automático, com o texto atual. Com mais de 90 dias vai para `paymentReview`, a conferir: "Confira o pagamento de proventos".
- Os códigos `payment_date_evidence` e `reference_payment_date` ganham texto em `return_reasons.dart`: "Data de pagamento do comunicado da empresa" e "Data de pagamento do seu arquivo importado".
- `evidence` não gera item em Pendências.
- A contagem do atalho da Visão geral segue a mesma lista.

## Validação

Depois de cada onda publicada, uma reconciliação e a contagem abaixo, registrada em `validacao.md` só com quantidades.

| Medida | Antes | Alvo da Onda 1 | Alvo da Onda 2 |
|---|---|---|---|
| Direitos em `missing_payment` | 61 | no máximo os de data ex nos últimos 90 dias | igual |
| Ações da B3 sem evento do brapi | 6 | 0, ou explicadas em `diagnostico.md` | igual |
| Pagamentos do arquivo sem par no livro, desde 07/2024 | 65 | menos de 10 | menos de 5 |
| Meses com "preços históricos incompletos" | 76 | menor | só meses com pregão sem preço |
| Meses com "diferenças nos proventos" | 75 | menor | menos de 10 |
| Itens automáticos que são só o dia corrente | 3 grupos | 3 grupos | 0 |
