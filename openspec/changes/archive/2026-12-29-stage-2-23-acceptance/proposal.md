# Etapa 2 · 23 · P2 · Reconciliação integrada, custo e liberação

## Why

As fases de UX misturam evidência sintética, Web autenticada e pendências físicas. Três changes de cálculo e fontes ainda aguardam homologação. A etapa precisa distinguir equivalência técnica de aceite financeiro.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/aceite-fase-3.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Montar conjunto sintético versionado com eventos, posições e informes independentes e resultados esperados por competência. Reproduzir carteira vazia, grande, com histórico parcial e duas contas. Incluir migração, replay, revisão concorrente, falha de fonte e recuperação.
- Executar matriz de reconciliação API, projeção, Flutter, CSV e backup. Comparar documentos lidos, chamadas, bytes, duração, taxa de cache e custo contra 01. Investigar diferenças além da tolerância por campo. Medir tempo para restaurar geração anterior.
- Repetir fluxos autenticados a 390 e 1200, 360 e 1440 nos dois temas, convidado, perfil comum e administrativo autorizado. Testar máscara, skeletons, falha, foco e retorno. Relacionar pendências das fases anteriores sem confundir testes de aparelho com Web.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- repo-governance-and-cicd — [Critérios específicos](specs/repo-governance-and-cicd/spec.md).

## Impact

Pré-requisitos de integração — [03](../2026-12-29-stage-2-03-private-insights/tasks.md), [05](../2026-12-29-stage-2-05-backup-restore/tasks.md), [06](../2026-12-29-stage-2-06-import-batches/tasks.md), [07](../2026-12-29-stage-2-07-admin-dividends/tasks.md), [12](../2026-12-29-stage-2-12-ledger-queries/tasks.md), [15](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md), [17](../2026-12-29-stage-2-17-fundamentals/tasks.md), [18](../2026-12-29-stage-2-18-market-freshness/tasks.md), [19](../2026-12-29-stage-2-19-news-calendar/tasks.md), [20](../2026-12-29-stage-2-20-account-targets/tasks.md), [21](../2026-12-29-stage-2-21-risk-series/tasks.md), [22](../2026-12-29-stage-2-22-fire-assumptions/tasks.md)

Entregáveis — relatório de aceite por versão e manual de reversão. Origem nas fases 1,2,3,4,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
