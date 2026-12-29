# Etapa 2 · 16 · P1 · Catálogo de FIIs, busca e paginação estável

## Why

MarketProxyService.GetCatalogAsync filtra FIIs após receber fund de FetchBrapiCatalogAsync. A fase 3 encontrou 410 e 431 itens em cargas distintas. O cliente tem teto de 25 páginas. A diferença sozinha não prova perda de fundos.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/etapa-2-api-mercado.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Definir elegibilidade de FII, ETF e demais classes sem depender somente de sufixo ou preço. Separar total bruto, elegível e desconhecido. Usar catálogo compartilhado por revisão com ordenação secundária pelo ID do instrumento e cursor vinculado aos filtros.
- Comparar leitura direta paginada e índice materializado, com custo por atualização, busca, setor e ordenação. Evitar varrer todo o universo na abertura da tela. Invalidar cursor quando a revisão expirar. Manter alias de página numérica durante transição.
- Reproduzir 703 registros brutos em 12 páginas e universo acima de 25 páginas. Intercalar páginas vazias, repetidas, fora de ordem, preço ausente e origem indisponível. Validar contagem de únicos, recuperação, troca de aba e distinção posição versus mercado.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- list-pagination — [Critérios específicos](specs/list-pagination/spec.md).

## Impact

Pré-requisitos de integração — [09](../2026-12-29-stage-2-09-market-identity/tasks.md)

Entregáveis — instantâneo de catálogo e sequência de páginas esperadas. Origem nas fases 2,3,4. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
