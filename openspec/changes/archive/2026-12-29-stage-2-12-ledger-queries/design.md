# Etapa 2 · 12 · P1 · Extrato paginado e totais auditáveis

## Context

PortfolioProfitabilityEngine ordena e limita as entradas do resumo a 500, após calcular totais. A lista não vazia pode substituir o caminho manual. O cliente alternativo limita a 60 tickers, blocos de 12 e cinco anos.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/dividends-and-ledger/spec.md)

## Goals / Non-Goals

A consulta deve separar página, agregado e cobertura real e conservar a mesma revisão e filtros em toda a navegação.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Definir consulta privada de lançamentos e direitos com filtros de período, status, classe, origem e instrumento, ordenação estável por data e ID, revisão e cursor. Diferenciar movimentos manuais de visão de renda sem duplicar contabilização.

Calcular totais sobre o conjunto integral filtrado da mesma revisão. Informar quantidade total quando conhecida, omitidos, moeda, início da cobertura e indicador de continuidade. Usar agregados mensais apenas se comprovadamente equivalentes à consulta.

### Exemplo de aceitação

Preparar massa independente com 501 eventos com datas empatadas, mês sem pagamentos e mês com fonte ausente. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| a consulta corresponde a 501 entradas e a primeira página mostra apenas parte | a soma de todas as páginas bate com o agregado e a exportação da mesma revisão sem arredondamento por página |
| o cursor é aplicado a filtro, proprietário ou revisão diferente | o cliente recebe motivo de reinício, descarta respostas antigas e não mistura páginas |

## Risks / Trade-offs

Comparar 499/500/501, 60/61 ativos, 2 mil e 20 mil linhas, datas empatadas, atualização entre páginas, busca rápida e mudança de ano. Conferir Análise, Extrato, Mapa anual, exportação e explicação de lacuna versus mês sem pagamentos.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [11](../2026-12-29-stage-2-11-income-events/tasks.md)

Permitir alternância por consumidor. Se voltar ao resumo limitado, indicar recorte e impedir exportação apresentada como integral.

Desbloqueia — [15](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md), [23](../2026-12-29-stage-2-23-acceptance/tasks.md)
