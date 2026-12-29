# Etapa 2 · 07 · P0 · Diagnóstico parcial e confirmação administrativa versionada

## Context

O diagnóstico expirou para PETR4 e VALE3 na Web. Antes da 07, DividendSourceReconciliationService usava Task.WhenAll envolvendo cache, B3, Yahoo, Brapi e CVM, com limite de 250. A espera de 45 s no cliente não localiza a causa.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/dados-de-mercado-public-and-dumps/spec.md)

## Goals / Non-Goals

A manutenção compartilhada deve limitar o tempo de diagnóstico e só aplicar a versão revisada por administrador autorizado, com janela e revisão válidas.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Medir latência por origem, cache, cancelamento, limite total e respostas vazias. Definir orçamento menor que o do cliente, paralelismo limitado e retorno por fonte com timeout, indisponível, sem evento ou sucesso.

Fazer preview produzir versão vinculada ao autor, código, janela, fonte, diferenças, revisão de base e validade. Confirmar apenas essa versão com pré-condição e chave de operação. Revalidar RBAC no servidor e bloquear substituição por conjunto incompleto.

### Exemplo de aceitação

Preparar massa independente com A responde vazio, B expira, C fornece retificação e outro administrador publica antes da confirmação. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| uma fonte demora e as demais respondem | o diagnóstico devolve resultados úteis dentro do orçamento e identifica a fonte que não concluiu sem afirmar ausência |
| o cache muda depois da prévia ou a mesma confirmação é repetida | uma versão obsoleta não escreve e uma repetição válida não duplica efeitos |

## Risks / Trade-offs

Testar cancelamento e resposta tardia, duas prévias concorrentes, expiração, troca de perfil e replay. Registrar auditoria mínima, preservar eventos fora da janela e validar 249/250/251. Repetir leitura e prévia com fontes autorizadas, escrita só em ambiente isolado.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [01](../2026-12-29-stage-2-01-contracts/tasks.md)

Permitir desligar confirmação mantendo leitura. Conservar a versão anterior dos eventos e restaurar somente a janela afetada.

Desbloqueia — [23](../2026-12-29-stage-2-23-acceptance/tasks.md)

## Decisão implementada

Orçamento de oito segundos por origem e quinze no conjunto. A revisão de cinco minutos é persistida pelo servidor e a publicação usa precondição e recibo transacional. [Comportamento, custos e limites](evidencias.md).
