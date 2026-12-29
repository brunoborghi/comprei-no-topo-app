# Design: exterior

## D3.1 Conferência pela Alpaca

Depende do SIM da sonda e do modo `MarketSources:ClosesUsCheck=compare`. Não existe `pilot`: o contrato de dados não permite exibir nem repassar (plano, A7). Se D1 confirmar uso exclusivamente pessoal, a promoção é outra mudança.

`GET https://data.alpaca.markets/v2/stocks/bars` com `timeframe=1Day`, `feed=sip`, `adjustment=raw`, `start` e `end` explícitos, `asof=-` e `limit=10000`.

- `feed` sempre explícito. Recusa do SIP encerra a conferência do dia com `check_unavailable`; **nunca** troca para `iex`.
- `end` com pelo menos 20 minutos de idade.
- `asof=-` desliga o vínculo automático entre ticker antigo e novo. O vínculo é nosso.
- A paginação corre por ativo: seguir `next_page_token` até o fim antes de dar um ativo por ausente. O `limit` conta pontos, não ativos.
- `t` é o início do dia em Nova York. Converter pelo fuso, não pela data UTC.
- Roda na rotina oficial, depois da coleta, uma vez por pregão. Cabe em uma ou duas chamadas das 200 por minuto.
- O cliente HTTP só conhece `data.alpaca.markets`. Nenhum código toca `api.alpaca.markets` ou `paper-api.alpaca.markets`.

Comparação em memória com `dailyCloses`. Grava em `market/shared/closeChecks/{data}`: contagem de iguais, diferentes acima de US$ 0,01, ausentes dos dois lados, e os símbolos divergentes, **sem o preço da Alpaca nem a diferença**. O preço é descartado ao fim da execução.

Divergência não corrige nada sozinha. O ativo fica com `closeCheck: "divergent"` no relatório da rotina, para investigação.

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

`ClosesUsCheck=legacy` e apagar os dois segredos. Encerrando a conta Alpaca, não há cópia de preço para apagar; os documentos de conferência têm só contagem e símbolo.
