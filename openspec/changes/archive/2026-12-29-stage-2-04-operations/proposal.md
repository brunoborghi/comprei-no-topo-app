# Etapa 2 · 04 · P0 · Tentativas de gravação e confirmação recuperável

## Why

AddTransactionUseCase cria identificador com hora e GUID. PortfolioRepositoryImpl distingue POST confirmado de GET falho, mas o rascunho não garante recuperação após reinício. A gravação da transação e a do resumo são separadas.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/primeiro-registro-e-busca.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Propor Idempotency-Key por usuário, ação e tentativa e GET de estado por operationId gerado antes do envio. Definir assinatura de carga, revisão esperada, expiração e resposta original mínima sem campos pessoais em telemetria.
- Vincular reserva, lançamento e recibo com transação Firestore ou protocolo recuperável com unicidade. Tratar nova solicitação legítima de conteúdo igual com outra chave. Incluir exclusão, concorrência de vendas e repetição de DELETE sem novo efeito.
- Persistir localmente só referência mínima por conta até confirmação. Separar falha anterior ao commit, confirmação com projeção pendente e resposta perdida. Consultar antes de repetir e limitar reenvio a tentativas ainda válidas. Cobrir cancelamento, reinício, troca de usuário e primeiro Raio-X.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- portfolio-api-and-persistence — [Critérios específicos](specs/portfolio-api-and-persistence/spec.md).

## Impact

Pré-requisitos de integração — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md)

Entregáveis — contrato de operação e diagrama de estados. Origem nas fases 1,3,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
