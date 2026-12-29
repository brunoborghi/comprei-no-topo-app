# Etapa 2 · 04 · P0 · Tentativas de gravação e confirmação recuperável

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências](evidencias.md) · [Contrato da operação](contrato-operacao.md) · [Diagrama de estados](diagrama-estados.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/portfolio-api-and-persistence/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md)
- [x] 1.2 Reproduzir com tentativa op-A enviada duas vezes, op-B legítima com mesma carga e GET de confirmação interrompido. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Propor Idempotency-Key por usuário, ação e tentativa e GET de estado por operationId gerado antes do envio. Definir assinatura de carga, revisão esperada, expiração e resposta original mínima sem campos pessoais em telemetria.
- [x] 2.2 Vincular reserva, lançamento e recibo com transação Firestore ou protocolo recuperável com unicidade. Tratar nova solicitação legítima de conteúdo igual com outra chave. Incluir exclusão, concorrência de vendas e repetição de DELETE sem novo efeito.
- [x] 2.3 Persistir localmente só referência mínima por conta até confirmação. Separar falha anterior ao commit, confirmação com projeção pendente e resposta perdida. Consultar antes de repetir e limitar reenvio a tentativas ainda válidas. Cobrir cancelamento, reinício, troca de usuário e primeiro Raio-X.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que duas solicitações concorrentes têm a mesma chave e carga e a primeira resposta se perde. Conferir que há exatamente um lançamento identificável e a consulta retorna o mesmo recibo mesmo após reinício.
- [x] 3.2 Automatizar o cenário em que a chave é reutilizada com conteúdo distinto ou em outra conta. Conferir que conteúdo divergente gera conflito e outra conta não acessa o estado da primeira.
- [x] 3.3 Verificar também o caso de operação confirmada com projeção atrasada. Quando o POST já foi aceito e o GET posterior falha, confirmar que o cliente mantém o recibo e aguarda atualização sem reenviar nem abrir posição de outra conta.
- [x] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar contrato de operação e diagrama de estados.
- [x] 3.5 Ensaiar a reversão. Liberar leitura do estado antes dos novos clientes. Manter recibos ativos no rollback e bloquear repetição automática quando o estado for indeterminado.
- [x] 3.6 Rodar `openspec validate stage-2-04-operations --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
