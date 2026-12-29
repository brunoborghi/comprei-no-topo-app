# Design: exterior

## D3.0 Trava de uso pessoal

O contrato da Alpaca permite à pessoa física só o uso pessoal, sem repasse (plano, A7). O titular é hoje o único usuário (D1).

- `MarketSources:AlpacaPersonalUse`, falso por padrão, ligado pelo titular.
- Com mais de um endereço em `ALLOWED_EMAILS`, a API trata o recurso como `legacy` e avisa no log, sem o endereço. Não há exceção por usuário: a leitura do mercado é comum a todos.
- Dado da Alpaca fica em coleção própria, `market/shared/alpacaCloses/{symbol}`, nunca em `dailyCloses`. Desligar volta ao Yahoo sem limpeza; apagar a coleção cumpre os cinco dias úteis do contrato.
- Preço, variação e fechamento da Alpaca não entram no texto enviado ao Gemini. Para ativo em dólar, o contexto usa o valor de `dailyCloses`.
- Nenhuma rota devolve a série bruta.
- O cliente HTTP só conhece `data.alpaca.markets`. Nenhum código toca `api.alpaca.markets` ou `paper-api.alpaca.markets`.

## D3.1a Fechamento consolidado

Depende do SIM da sonda.

`GET https://data.alpaca.markets/v2/stocks/bars` com `timeframe=1Day`, `feed=sip`, `adjustment=raw`, `start` e `end` explícitos, `asof=-` e `limit=10000`.

- `feed` sempre explícito. Recusa do SIP deixa o dia sem dado da Alpaca; **nunca** troca para `iex`.
- `end` com pelo menos 20 minutos de idade.
- `asof=-` desliga o vínculo automático entre ticker antigo e novo. O vínculo é nosso.
- A paginação corre por ativo: seguir `next_page_token` até o fim antes de dar um ativo por ausente. O `limit` conta pontos, não ativos.
- `t` é o início do dia em Nova York. Converter pelo fuso, não pela data UTC.
- Roda na rotina oficial, uma vez por pregão, em uma ou duas chamadas das 200 por minuto. A gravação usa a mesma operação de acréscimo da onda 1.

`ClosesUsAlpaca`:

- `compare`: compara com `dailyCloses` e grava em `market/shared/closeChecks/{data}` as contagens de iguais, diferentes acima de US$ 0,01 e ausentes, com os símbolos divergentes.
- `pilot`: a leitura prefere `alpacaCloses` e usa `dailyCloses` onde faltar. A base privada continua vencendo as duas.

`adjustment=raw` é o preço do dia, sem desdobramento posterior. Isso elimina a lacuna `price_basis` que o Yahoo deixa (dados-1, D1.4).

## D3.1b Cotação da sessão pela IEX

`QuotesUs`. O Yahoo continua primeiro; os papéis em dólar que faltarem vão num lote a `GET /v2/stocks/snapshots?feed=iex`.

- Preço e hora de `latestTrade`. `source: "alpaca"`, `venue: "IEX"`, `priceKind: "live"` em sessão aberta.
- `valuationEligible` verdadeiro com negócio de até 15 min. `alertEligible` e `operational` falsos: a IEX é uma bolsa só, e um negócio nela pode divergir do consolidado.
- Nunca vira fechamento.
- Consulta HTTP com a janela de cinco minutos da onda 2. Sem conexão contínua.
- App antigo ignora a origem `alpaca`, porque seleciona por nome de fonte.

## D3.2 SEC por campo

`EdgarDisclosures` já resolve CIK, serializa as consultas e recua em `429`. Mantém o intervalo de 200 ms por processo; o limite global de duas por segundo sai da reserva da rotina, que é uma só.

Cada fato passa a levar `form`, `fiscalYear`, `fiscalPeriod`, `start`, `end`, `unit`, `filedAt` e `accession`.

- Duração decide: cerca de 3 meses é trimestre; 6 ou 9 é acumulado. O quarto trimestre só por diferença entre o ano e os nove meses, marcado `derived`.
- Fato repetido em relatórios posteriores: vale o de maior `filedAt` até a data da análise.
- Exercício diferente do ano civil usa `start` e `end`, nunca o rótulo `fy`.
- REIT: FFO e AFFO não são fatos padronizados. Sem método documentado, `missing`.
- 10-K e 20-F continuam a base do Score. Trimestre é informação à parte.
- `Fundamentals:SecContact` vazio em produção desliga a coleta, com aviso. O contato é o do titular e não entra no repositório.

## D3.3 Créditos em dólar

Os comprovantes são privados. Entram por arquivo na área privada do titular, como as liberações `TWR_PRIVATE_*`, nunca pelo Git nem pela coleção compartilhada.

Caso de uso de leitura: para cada crédito do titular, `ForeignDividendEvidence.Check` e a situação devolvida sem tradução (`consistent`, `missing_custody`, `ambiguous`, `missing_fx`, `review_*`).

`GET /api/v1/portfolio/income-evidence` ganha, por item e opcional: `check`, `grossUsd`, `taxUsd`, `feesUsd`, `netUsd`, `brlPerUnit`, `fxDate`, `fxSource`, `netBrl`. Valor desconhecido é nulo, nunca zero. PTAX não preenche `brlPerUnit`.

Nenhuma situação cria ou muda lançamento, retenção ou custo fiscal.

## D3.4 App

Detalhe do provento em dólar em linhas separadas: anunciado, imposto, tarifas, líquido, câmbio e crédito. Campo nulo mostra "sem comprovante". `consistent` é a única situação que diz "confirmado". Valores seguem "Valores ocultos".

## Reversão

`ClosesUsAlpaca` e `QuotesUs` em `legacy`, e reconciliar. Encerrando a conta Alpaca, apagar `alpacaCloses` e os dois segredos em até cinco dias úteis.
