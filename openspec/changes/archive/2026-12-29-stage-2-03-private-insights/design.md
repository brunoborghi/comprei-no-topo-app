# Etapa 2 · 03 · P0 · Isolamento das consultas de IA e dados privados

## Context

GeminiAiService.cs usa os primeiros seis símbolos e a primeira notícia na chave do briefing, mas a entrada inclui alocação, índices e Focus. A análise de ativo usa código e preço arredondado. Há risco de colisão lógica, sem evidência de incidente.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/ai-and-smart-import-export/spec.md)

## Goals / Non-Goals

Uma resposta personalizada deve estar restrita à conta e ao contexto integral que a produziu, inclusive durante atualização e troca de sessão.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Mapear ciclo de vida do cache, identidade autenticada, entradas efetivas e políticas de retenção. Separar contexto público, prompts personalizados e arquivos. Testar com provedor falso sem remeter dados reais.

Desabilitar reúso compartilhado de saída personalizada. Se houver benefício medido, isolar por proprietário, versão de modelo, versão de prompt, conjunto de dados e entradas normalizadas completas. Tornar indisponibilidade explícita e expirar entradas antigas.

### Exemplo de aceitação

Preparar massa independente com duas alocações diferentes com mesmo prefixo de símbolos, mesma notícia inicial e marcador sintético por conta. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| duas contas têm seis códigos e manchete iguais mas alocações sintéticas distintas | a segunda resposta não contém marcadores privados da primeira |
| preço arredondado é igual e a DRE ou a referência da análise mudou | não ocorre reutilização de parecer anterior e dados insuficientes permanecem sinalizados |

## Risks / Trade-offs

Preservar importação sem cache de conteúdo. Documentar recortes de planilha e cobertura da análise. Usar derivação local de campos mínimos, logs sem texto livre e descarte ao trocar de conta. Proibir efeitos de escrita a partir de respostas de IA.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [01](../2026-12-29-stage-2-01-contracts/tasks.md)

Desligar o cache personalizado, invalidar a geração anterior e manter telas de dados operantes sem IA.

Desbloqueia — [23](../2026-12-29-stage-2-23-acceptance/tasks.md)
