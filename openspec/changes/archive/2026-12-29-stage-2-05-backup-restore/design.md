# Etapa 2 · 05 · P0 · Backup verificável, reset e restauração

## Context

A change 02 já tornou a exclusão atômica. A 05 preserva esse commit e segmenta a preparação recuperável da cópia. Ver [manifesto](manifesto.md) e [relatório de restauração](restauracao.md).

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/auth-and-sync/spec.md)

## Goals / Non-Goals

Um reset deve exigir cópia íntegra, recuperável e vinculada à revisão e ao proprietário antes de excluir o primeiro documento.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Definir matriz de preservar, restaurar, recalcular e excluir por coleção e campo. Separar reset de carteira, exclusão de conta e backup portátil. Manter frase de confirmação, revalidação do proprietário e prévia da revisão.

Antes da primeira exclusão persistir backup privado recuperável em partes com manifesto, versão, contagens e checksum. Bloquear sem verificação integral, retenção aprovada e teste de restauração. Planejar alternativa de backup local verificado se armazenamento implicar custo novo.

### Exemplo de aceitação

Preparar massa independente com 401 registros, uma meta, um produto, um alerta e perda da resposta depois da primeira parte. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| há falha após o lote 400 de 850 documentos ou perda de resposta após conclusão | uma consulta recupera o estado e o backup validado permite concluir ou restaurar sem apagar outra carteira |
| o manifesto está incompleto, vencido, pertence a outra conta ou diverge da revisão | nenhuma exclusão é iniciada e a interface explica o impedimento |

## Risks / Trade-offs

Implementar retomada com progresso por coleção, impedimento de escrita conflitante, expiração controlada e restauração em área isolada. Validar patrimônio, transações, produtos, overrides, metas, notas, preferências e alertas conforme matriz, sem importar permissões.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [04](../2026-12-29-stage-2-04-operations/tasks.md)

Desabilitar reset se backup ou recuperação estiver indisponível. Preservar a cópia até verificar restauração e aplicar a política de retenção.

Desbloqueia — [23](../2026-12-29-stage-2-23-acceptance/tasks.md)
