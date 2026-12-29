# Etapa 2 · 04 · P0 · Tentativas de gravação e confirmação recuperável

## Context

AddTransactionUseCase cria identificador com hora e GUID. PortfolioRepositoryImpl distingue POST confirmado de GET falho, mas o rascunho não garante recuperação após reinício. A 02 já tornou a gravação do lançamento e do resumo atômica. A 04 inclui o recibo nessa transação e preserva o controle de revisão.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · `openspec/specs/portfolio-api-and-persistence/spec.md` (hoje em `comprei-no-topo-api`)

## Goals / Non-Goals

O servidor deve distinguir tentativa, lançamento confirmado e atualização de projeção, garantindo um único efeito financeiro por chave válida e conta.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Propor Idempotency-Key por usuário, ação e tentativa e GET de estado por operationId gerado antes do envio. Definir assinatura de carga, revisão esperada, expiração e resposta original mínima sem campos pessoais em telemetria.

Vincular reserva, lançamento e recibo com transação Firestore ou protocolo recuperável com unicidade. Tratar nova solicitação legítima de conteúdo igual com outra chave. Incluir exclusão, concorrência de vendas e repetição de DELETE sem novo efeito.

### Exemplo de aceitação

Preparar massa independente com tentativa op-A enviada duas vezes, op-B legítima com mesma carga e GET de confirmação interrompido. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| duas solicitações concorrentes têm a mesma chave e carga e a primeira resposta se perde | há exatamente um lançamento identificável e a consulta retorna o mesmo recibo mesmo após reinício |
| a chave é reutilizada com conteúdo distinto ou em outra conta | conteúdo divergente gera conflito e outra conta não acessa o estado da primeira |

## Risks / Trade-offs

Persistir localmente só referência mínima por conta até confirmação. Separar falha anterior ao commit, confirmação com projeção pendente e resposta perdida. Consultar antes de repetir e limitar reenvio a tentativas ainda válidas. Cobrir cancelamento, reinício, troca de usuário e primeiro Raio-X.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md)

Liberar leitura do estado antes dos novos clientes. Manter recibos ativos no rollback e bloquear repetição automática quando o estado for indeterminado.

Desbloqueia — [05](../2026-12-29-stage-2-05-backup-restore/tasks.md), [06](../2026-12-29-stage-2-06-import-batches/tasks.md), [20](../2026-12-29-stage-2-20-account-targets/tasks.md)
