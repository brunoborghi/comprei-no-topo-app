# Etapa 2 · 14 · P1 · Patrimônio, desempenho e comparação temporal

## Why

A change portfolio-profitability-twr-engine deixou 5.2 aberto. A UI já distingue variação sobre custo e rentabilidade. Ainda faltam origem por ponto e comparação estável entre histórico, saldo atual e CDI.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/visao-geral.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Inventariar caminhos de GetPortfolioUseCase, exclusão, reconcile, avaliação e resumo. Fixar fluxos externos, eventos internos, preços ajustados e retorno total por método, escala e frequência. Documentar casos de base negativa ou nula.
- Entregar saldo, capital aplicado, variação, retorno e método efetivo por carteira, classe e ativo, com datas, cobertura e revisão. Alinhar CDI e carteira na interseção temporal e permitir reprocessamento desde o primeiro ponto afetado.
- Usar oráculo independente com aporte, venda parcial, provento, taxa, ativo encerrado, câmbio, desdobramento, mês ausente e CDI zero. Verificar dupla contagem de eventos, diferença entre custo e resultado e equivalência entre recálculo incremental e integral.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- portfolio-overview — [Critérios específicos](specs/portfolio-overview/spec.md).

## Impact

Pré-requisitos de integração — [11](../2026-12-29-stage-2-11-income-events/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md)

Entregáveis — série de referência e relatório de diferenças por ponto. Origem nas fases 3,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
