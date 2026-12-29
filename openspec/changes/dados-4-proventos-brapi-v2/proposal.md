# Proventos pela brapi v2

Onda 4. Ler antes o [plano das ondas](../dados-1-fechamentos-por-simbolo/plano.md).

## Why

A API lê os proventos da brapi pela rota antiga, que divide os valores antigos por desdobramentos e bonificações posteriores. Para recuperar o que foi pago, o código multiplica de volta por cada evento de quantidade. A conta depende de o evento existir e de o rótulo ser reconhecido; quando falha, o provento sai menor em silêncio (`pendencias-da-carteira`, P2).

A v2 entrega o valor original em `rawRate`, com ISIN, data de aprovação, data ex própria e o selo `verified`. Também separa FIIs e outros fundos em rotas próprias, que distinguem rendimento de amortização.

## What Changes

1. Leitor v2 para ações e BDRs, FIIs e fundos listados, com o v1 mantido durante a comparação.
2. Valor nominal por `rawRate`, sem multiplicar outra vez. Faltando `rawRate`, o evento vai para o caminho v1.
3. Datas com o sentido próprio de cada uma, sem copiar data-com para data ex.
4. Comparação v1 e v2 por evento, com transições contadas antes de qualquer troca.

## Impact

- **API:** `MarketProxyService.Dividends`, `MarketProxyService.Brapi`, `DividendSourceReconciliationService`.
- **Contrato:** `sources.brapiV2` no documento de eventos, opcional. Livro e resposta da carteira não ganham campo.
- **App:** nenhuma tela nova.
- **Renda e retorno:** podem mudar quando o modo passar a `pilot`.

## Fora de escopo

Afrouxar tolerância de conciliação, criar lançamento a partir de evento público, usar valor em dólar do emissor num BDR e assumir que resposta vazia é mês sem distribuição.
