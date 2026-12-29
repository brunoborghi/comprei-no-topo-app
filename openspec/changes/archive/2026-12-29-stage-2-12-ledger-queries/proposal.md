# Etapa 2 · 12 · P1 · Extrato paginado e totais auditáveis

## Why

PortfolioProfitabilityEngine ordena e limita as entradas do resumo a 500, após calcular totais. A lista não vazia pode substituir o caminho manual. O cliente alternativo limita a 60 tickers, blocos de 12 e cinco anos.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/etapa-2-api-proventos.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Definir consulta privada de lançamentos e direitos com filtros de período, status, classe, origem e instrumento, ordenação estável por data e ID, revisão e cursor. Diferenciar movimentos manuais de visão de renda sem duplicar contabilização.
- Calcular totais sobre o conjunto integral filtrado da mesma revisão. Informar quantidade total quando conhecida, omitidos, moeda, início da cobertura e indicador de continuidade. Usar agregados mensais apenas se comprovadamente equivalentes à consulta.
- Comparar 499/500/501, 60/61 ativos, 2 mil e 20 mil linhas, datas empatadas, atualização entre páginas, busca rápida e mudança de ano. Conferir Análise, Extrato, Mapa anual, exportação e explicação de lacuna versus mês sem pagamentos.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- dividends-and-ledger — [Critérios específicos](specs/dividends-and-ledger/spec.md).

## Impact

Pré-requisitos de integração — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [11](../2026-12-29-stage-2-11-income-events/tasks.md)

Entregáveis — exemplos de cursor e reconciliação de totais. Origem nas fases 2,3,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
