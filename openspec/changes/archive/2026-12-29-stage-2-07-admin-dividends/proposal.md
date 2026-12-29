# Etapa 2 · 07 · P0 · Diagnóstico parcial e confirmação administrativa versionada

## Why

O diagnóstico expirou para PETR4 e VALE3 na Web. DividendSourceReconciliationService usa Task.WhenAll envolvendo cache, B3, Yahoo, Brapi e CVM, com limite de 250. A espera de 45 s no cliente não localiza a causa.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/conta-administracao.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Medir latência por origem, cache, cancelamento, limite total e respostas vazias. Definir orçamento menor que o do cliente, paralelismo limitado e retorno por fonte com timeout, indisponível, sem evento ou sucesso.
- Fazer preview produzir versão vinculada ao autor, código, janela, fonte, diferenças, revisão de base e validade. Confirmar apenas essa versão com pré-condição e chave de operação. Revalidar RBAC no servidor e bloquear substituição por conjunto incompleto.
- Testar cancelamento e resposta tardia, duas prévias concorrentes, expiração, troca de perfil e replay. Registrar auditoria mínima, preservar eventos fora da janela e validar 249/250/251. Repetir leitura e prévia com fontes autorizadas, escrita só em ambiente isolado.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- dados-de-mercado-public-and-dumps — [Critérios específicos](specs/dados-de-mercado-public-and-dumps/spec.md).

## Impact

Pré-requisitos de integração — [01](../2026-12-29-stage-2-01-contracts/tasks.md)

Entregáveis — diagnóstico por provedor, diff e recibo da prévia. Origem nas fases 3,4,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
