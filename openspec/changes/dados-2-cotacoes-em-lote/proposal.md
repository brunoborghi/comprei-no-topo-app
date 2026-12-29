# Cotações em lote com atraso declarado

Onda 2. Ler antes o [plano das ondas](../dados-1-fechamentos-por-simbolo/plano.md).

## Why

A API trata a brapi como recurso escasso: 30 chamadas por dia, cinco para cotação, uma tentativa por papel por dia e um papel por chamada. É o certo para o plano gratuito, e anula o que o Pro oferece: 500 mil chamadas por ciclo, 20 papéis por chamada e preço renovado a cada cinco minutos. Assinar sem mudar o código não muda nada.

O app rotula qualquer cotação como "Ao vivo", inclusive a da brapi, que tem pelo menos 15 minutos de atraso em todos os planos.

## What Changes

1. Cliente da brapi v2 para cotação, com até 20 papéis por chamada e recusa de papel trocado pelo provedor.
2. Resposta guardada por papel e janela de cinco minutos, comum a todas as instâncias, com uma só atualização por vez.
3. Cota por ciclo de cobrança, com alerta em 70%, pausa de histórico em 85% e reserva dos 5% finais.
4. `MarketClock` ganha campos opcionais que dizem o tipo do preço, até quando vale e para que serve.
5. Diretório de instrumentos com vigência e conferência dos fechamentos da B3 pela brapi.
6. O app decide pela elegibilidade recebida, não pelo nome da fonte, e troca "Ao vivo" por hora e origem.
7. A brapi passa a ser a primeira fonte das cotações da B3 e pode marcar o saldo estimado no pregão. O Yahoo completa as faltas e é a volta rápida.

## Impact

- **API:** `MarketProxyService.Quotes`, `MarketProxyService.Brapi`, `MarketTime`, `FirestoreSharedMarketRepository`, `BrapiSpend`.
- **Contrato:** `MarketClock` com quatro campos opcionais; `market/shared/quotes/{symbol}` e `market/shared/usage/brapi-cycle` novos. Rotas, aliases, limite de 105 e chaves de resposta não mudam.
- **App:** entidade de cotação, `portfolio_quotes`, `portfolio_valuation_service`, `quote_validity` e alertas.
- **Custo:** brapi Pro, R$ 139,99 por mês. Decidido (D2).

## Fora de escopo

Proventos (onda 4), gravação de histórico pela brapi, índices e câmbio, que continuam no caminho de hoje.
