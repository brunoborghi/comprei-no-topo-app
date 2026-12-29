# Etapa 2 · 02 · P0 · Completude do livro e consistência das posições

## Why

FirestorePortfolioRepository.GetSnapshotAsync limita ativos a 500 e transações a 5000. O caminho direto Flutter tem 150 e 250. As operações usam esse snapshot. DeleteTransactionAndReconcileAsync grava exclusão e ativos sem atualizar summary no mesmo batch.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/conta-administracao.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Separar leitura de página, consulta resumida e leitura integral interna. Impedir reset, exportação integral, substituição de posições e recálculo com cobertura desconhecida. Identificar também documentos descartados no mapeamento.
- Criar contador de revisão por proprietário, leitura ordenada por chave estável e retomada por cursor. Revalidar a revisão entre páginas. Para dados legados iniciar contagem controlada sem interpretar ausência de revisão como carteira vazia.
- Fazer inclusão, exclusão, importação, ajuste de avaliação e reconcile invalidarem projeções antigas. Publicar summary e posições da mesma revisão ou sinalizar atualização pendente. Medir custo e testar limites 149/150/151, 249/250/251, 499/500/501 e 4999/5000/5001.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- portfolio-api-and-persistence — [Critérios específicos](specs/portfolio-api-and-persistence/spec.md).

## Impact

Pré-requisitos de integração — [01](../2026-12-29-stage-2-01-contracts/tasks.md)

Entregáveis — coverage.json e comparativo de revisões. Origem nas fases 1,3,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
