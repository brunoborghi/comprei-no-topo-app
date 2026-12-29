# Etapa 2 · 02 · P0 · Completude do livro e consistência das posições

## Context

FirestorePortfolioRepository.GetSnapshotAsync limita ativos a 500 e transações a 5000. O caminho direto Flutter tem 150 e 250. As operações usam esse snapshot. DeleteTransactionAndReconcileAsync grava exclusão e ativos sem atualizar summary no mesmo batch.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · `openspec/specs/portfolio-api-and-persistence/spec.md` (hoje em `comprei-no-topo-api`)

## Goals / Non-Goals

Uma operação integral deve recusar insumos truncados ou revisões incompatíveis antes de produzir qualquer efeito definitivo.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Separar leitura de página, consulta resumida e leitura integral interna. Impedir reset, exportação integral, substituição de posições e recálculo com cobertura desconhecida. Identificar também documentos descartados no mapeamento.

Criar contador de revisão por proprietário, leitura ordenada por chave estável e retomada por cursor. Revalidar a revisão entre páginas. Para dados legados iniciar contagem controlada sem interpretar ausência de revisão como carteira vazia.

### Exemplo de aceitação

Preparar massa independente com revisão 17 com página de 250, 5001 documentos no livro e um documento rejeitado pelo mapeador. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| há 5001 movimentos e o mais antigo determina o custo de uma posição | o cálculo completo inclui todos uma vez ou é bloqueado com motivo e sem sobrescrever a projeção |
| ocorre venda ou exclusão enquanto uma leitura paginada está em andamento | a leitura reinicia ou acusa conflito e nenhum resumo de outra revisão é exibido como atual |

## Risks / Trade-offs

Fazer inclusão, exclusão, importação, ajuste de avaliação e reconcile invalidarem projeções antigas. Publicar summary e posições da mesma revisão ou sinalizar atualização pendente. Medir custo e testar limites 149/150/151, 249/250/251, 499/500/501 e 4999/5000/5001.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [01](../2026-12-29-stage-2-01-contracts/tasks.md)

Comparar contagens, somas e posições em leitura sombra. Manter bloqueio de operação incompleta mesmo se a nova projeção for desligada.

Desbloqueia — [04](../2026-12-29-stage-2-04-operations/tasks.md), [05](../2026-12-29-stage-2-05-backup-restore/tasks.md), [06](../2026-12-29-stage-2-06-import-batches/tasks.md), [11](../2026-12-29-stage-2-11-income-events/tasks.md), [12](../2026-12-29-stage-2-12-ledger-queries/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md), [20](../2026-12-29-stage-2-20-account-targets/tasks.md)
