# Etapa 2 · 03 · P0 · Isolamento das consultas de IA e dados privados

## Why

GeminiAiService.cs usa os primeiros seis símbolos e a primeira notícia na chave do briefing, mas a entrada inclui alocação, índices e Focus. A análise de ativo usa código e preço arredondado. Há risco de colisão lógica, sem evidência de incidente.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/etapa-2-api-consolidada.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Mapear ciclo de vida do cache, identidade autenticada, entradas efetivas e políticas de retenção. Separar contexto público, prompts personalizados e arquivos. Testar com provedor falso sem remeter dados reais.
- Desabilitar reúso compartilhado de saída personalizada. Se houver benefício medido, isolar por proprietário, versão de modelo, versão de prompt, conjunto de dados e entradas normalizadas completas. Tornar indisponibilidade explícita e expirar entradas antigas.
- Preservar importação sem cache de conteúdo. Documentar recortes de planilha e cobertura da análise. Usar derivação local de campos mínimos, logs sem texto livre e descarte ao trocar de conta. Proibir efeitos de escrita a partir de respostas de IA.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- ai-and-smart-import-export — Substituir o TTL de respostas pessoais e a amostragem de linhas pela geração isolada e análise estrutural. [Critérios específicos](specs/ai-and-smart-import-export/spec.md).

## Impact

Pré-requisitos de integração — [01](../2026-12-29-stage-2-01-contracts/tasks.md)

Entregáveis — matriz de isolamento e relatório de colisões. Origem nas fases 1,4,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
