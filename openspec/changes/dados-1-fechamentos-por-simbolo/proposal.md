# Fechamentos diários por ativo

Onda 1. Ler antes o [plano das ondas](plano.md).

## Why

O retorno diário completa os preços depois da **última data de toda a base**, não da última data de cada ativo. Se um papel brasileiro tem preço até terça e uma ação dos EUA só até sexta, a segunda-feira americana nunca é buscada. A [simulação da revisão 9](../stage-2-24-integrated-closure/cotacoes-e-pendencias.md) mediu o efeito: 46 preços brasileiros e 30 americanos mudaram o retorno acumulado em +2,329845 pontos percentuais, todos em dezembro de 2026.

Os preços buscados também não ficam guardados. Vivem na memória da instância, com quatro segundos para buscar tudo, e somem quando ela reinicia.

A etapa 24 marca as duas correções como feitas. Elas ficaram no PR 28 da API, fechado sem merge.

## What Changes

1. Corte por ativo na extensão diária, com teste que reproduz a falha antes.
2. Gravação de fechamentos que só acrescenta ou corrige dias, por transação. A escrita atual, que troca o documento inteiro, continua só para o Tesouro.
3. Fechamento diário brasileiro pelo COTAHIST que a rotina das 21h já baixa.
4. Fechamento diário americano pelo Yahoo, guardado em dólar, dentro da mesma rotina.
5. Conversão pela PTAX na leitura. Falta de PTAX não descarta o preço em dólar.
6. Visão geral e Pendências dizem a data do último fechamento e quais ativos estão sem preço.

## Impact

- **API:** `TwrMarketRefresh`, `B3OfficialMarketDataService`, `MarketRoutines`, `FirestoreSharedMarketRepository`, `ISharedMarketRepository`.
- **Contrato:** `dailyCloses` ganha `origins` e `revision`; o retorno diário ganha `priceCoverage`. Opcionais.
- **App:** leitura de `priceCoverage`, Visão geral e Pendências.
- **Retorno:** muda quando o modo passa a `pilot`. Antes disso, só comparação.
- **Custo:** nenhuma assinatura. Escrita extra de um documento por ativo por pregão; medir.

## Fora de escopo

brapi, Alpaca, novas classes de ativo, mudança de método do retorno e lacunas anteriores ao corte da base privada, que só são reprocessadas em simulação.
