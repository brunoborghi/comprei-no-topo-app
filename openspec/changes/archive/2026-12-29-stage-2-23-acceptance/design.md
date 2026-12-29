# Etapa 2 · 23 · P2 · Reconciliação integrada, custo e liberação

## Context

As fases de UX misturam evidência sintética, Web autenticada e pendências físicas. Três changes de cálculo e fontes ainda aguardam homologação. A etapa precisa distinguir equivalência técnica de aceite financeiro.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/repo-governance-and-cicd/spec.md)

## Goals / Non-Goals

A liberação deve exigir evidência de reconciliação, isolamento, custo e reversão por domínio e manter explícitos os impedimentos externos.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Montar conjunto sintético versionado com eventos, posições e informes independentes e resultados esperados por competência. Reproduzir carteira vazia, grande, com histórico parcial e duas contas. Incluir migração, replay, revisão concorrente, falha de fonte e recuperação.

Executar matriz de reconciliação API, projeção, Flutter, CSV e backup. Comparar documentos lidos, chamadas, bytes, duração, taxa de cache e custo contra 01. Investigar diferenças além da tolerância por campo. Medir tempo para restaurar geração anterior.

### Exemplo de aceitação

Preparar massa independente com migração interrompida, retificação de fonte, carteira com 20 mil movimentos e duas sessões concorrentes. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| a versão candidata diverge do oráculo, vaza dado privado ou requer despesa nova | o domínio afetado não é liberado e há versão anterior ou modo seguro para recuperação |
| uma dependência externa ou validação fiscal não está disponível | o relatório distingue impedido, executado e aprovado por plataforma e produto, sem fechar o item por suposição |

## Risks / Trade-offs

Repetir fluxos autenticados a 390 e 1200, 360 e 1440 nos dois temas, convidado, perfil comum e administrativo autorizado. Testar máscara, skeletons, falha, foco e retorno. Relacionar pendências das fases anteriores sem confundir testes de aparelho com Web.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [03](../2026-12-29-stage-2-03-private-insights/tasks.md), [05](../2026-12-29-stage-2-05-backup-restore/tasks.md), [06](../2026-12-29-stage-2-06-import-batches/tasks.md), [07](../2026-12-29-stage-2-07-admin-dividends/tasks.md), [12](../2026-12-29-stage-2-12-ledger-queries/tasks.md), [15](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md), [17](../2026-12-29-stage-2-17-fundamentals/tasks.md), [18](../2026-12-29-stage-2-18-market-freshness/tasks.md), [19](../2026-12-29-stage-2-19-news-calendar/tasks.md), [20](../2026-12-29-stage-2-20-account-targets/tasks.md), [21](../2026-12-29-stage-2-21-risk-series/tasks.md), [22](../2026-12-29-stage-2-22-fire-assumptions/tasks.md)

Exercitar rollback por domínio e preservar recibos, versões e auditoria. Arquivar apenas changes com evidência específica e registrar pendências externas.

Desbloqueia — Conferir o aceite integrado.
