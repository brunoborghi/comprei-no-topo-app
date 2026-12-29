# Exposição por dentro dos ETFs

Onda 7. Ler antes o [plano das ondas](../dados-1-fechamentos-por-simbolo/plano.md).

## Why

Risco e Metas mostra o peso de cada ativo comprado. Quem tem VTI e NVIDIA tem mais NVIDIA do que a tela diz: com 30% em VTI e 10% em NVDA, são 12,14%, pelo relatório de 30/09/2026.

## What Changes

1. Composição dos ETFs da B3 pela brapi e dos ETFs dos EUA pelos relatórios NPORT-P da SEC.
2. Soma por empresa, calculada na API, com o caminho de cada parcela.
3. Visão "Por dentro dos ETFs" em Risco e Metas, ao lado da visão direta, com cobertura e data mais antiga.

## Impact

- **API:** leitores de `/funds/holdings` e NPORT-P, vínculo de emissor, caso de uso de exposição; coleção `market/shared/fundHoldings`.
- **App:** segunda visão no cartão "Maiores exposições".
- **Não muda:** patrimônio, metas, rebalanceamento, Score e ordens.
- **Custo:** uma chamada por ETF por mês. SEC gratuita.

## Fora de escopo

Fundos de previdência, FIDCs, FIIs dentro de FIIs e a rota `/funds/exposure` da brapi, que exigiria enviar a ela os pesos da carteira.
