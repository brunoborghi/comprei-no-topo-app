# Etapa 2 · 14 · P1 · Patrimônio, desempenho e comparação temporal

## Context

A change portfolio-profitability-twr-engine deixou 5.2 aberto. A UI já distingue variação sobre custo e rentabilidade. Ainda faltam origem por ponto e comparação estável entre histórico, saldo atual e CDI.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/portfolio-overview/spec.md)

## Goals / Non-Goals

O desempenho deve separar fluxos externos, variação patrimonial e retorno, identificando a janela comparável e o método por ponto.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Inventariar caminhos de GetPortfolioUseCase, exclusão, reconcile, avaliação e resumo. Fixar fluxos externos, eventos internos, preços ajustados e retorno total por método, escala e frequência. Documentar casos de base negativa ou nula.

Entregar saldo, capital aplicado, variação, retorno e método efetivo por carteira, classe e ativo, com datas, cobertura e revisão. Alinhar CDI e carteira na interseção temporal e permitir reprocessamento desde o primeiro ponto afetado.

### Exemplo de aceitação

Preparar massa independente com saldo sintético 100, aporte 50 sem ganho, saldo 150, depois mercado fechado e CDI sem observação. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| um aporte eleva o saldo sem valorização | o fluxo é identificado e o retorno do trecho não incorpora o aporte como ganho |
| falta o início de uma série ou há interrupção no benchmark | a comparação informa janela comum e lacunas sem preencher retorno ausente com zero |

## Risks / Trade-offs

Usar oráculo independente com aporte, venda parcial, provento, taxa, ativo encerrado, câmbio, desdobramento, mês ausente e CDI zero. Verificar dupla contagem de eventos, diferença entre custo e resultado e equivalência entre recálculo incremental e integral.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [11](../2026-12-29-stage-2-11-income-events/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md)

Publicar histórico versionado só após conferência dos pontos críticos. Manter método antigo identificado e possibilidade de voltar à revisão anterior.

Desbloqueia — [21](../2026-12-29-stage-2-21-risk-series/tasks.md), [22](../2026-12-29-stage-2-22-fire-assumptions/tasks.md)
