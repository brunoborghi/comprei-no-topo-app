# Etapa 2 · 01 · P0 · Contratos e mapa das leituras

## Context

PortfolioEndpoints.cs expõe reconcile e valuation e AdminEndpoints.cs publica atualização de catálogo. As três operações não constam como caminhos no YAML do app. FirestoreSharedMarketRepository.cs usa market/shared para catálogo e snapshots. O contrato descreve caminhos lógicos diferentes.

[Plano de execução](../stage-2-01-contracts/plano.md) · [Estrutura de dados](../stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../stage-2-01-contracts/execucao.md) · [Especificação vigente](../../specs/repo-governance-and-cicd/spec.md)

## Goals / Non-Goals

O inventário e o verificador deve distinguir contrato publicado, caminho físico, alias e observação de runtime, com testes de compatibilidade reproduzíveis.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Mapear OpenAPI publicado, rotas .NET, aliases e clientes Dart, Firestore e web. Classificar cada diferença como lacuna, alias, projeção lógica ou código sem consumidor. Criar tabela de autoridade por campo e precedência.

Gerar comparação determinística de método, caminho, autenticação, campos obrigatórios, nulos, enums e unidades. Conferir banco nomeado, consolidated/summary, notas e metas. Corrigir primeiro documentação comprovada, sem mover documentos.

### Exemplo de aceitação

Preparar massa independente com reconcile documentado só no código, leitura de snapshots por dois caminhos e coleção sem consumidor. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| uma rota versionada existe e seu alias atende o cliente anterior | ambas são testadas e a divergência conhecida tem responsável e plano de saída |
| uma coleção lógica aponta para caminho físico diferente ou um campo muda de unidade | o verificador sinaliza a diferença sem criar coleção ou aceitar conversão implícita |

## Risks / Trade-offs

Medir chamadas, documentos lidos, bytes, p50/p95 e origem com massas sintéticas de 0, 250, 2 mil e 20 mil movimentos. Separar cache frio e quente. Colocar comparação de contratos na CI com exceções datadas.

Verificar custo e cobertura conforme a [matriz de consultas](../stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — Nenhuma. Começar aqui.

Restaurar a cópia contratual anterior se a comparação classificar erroneamente um alias. Não alterar runtime nesta entrega.

Desbloqueia — [02](../stage-2-02-portfolio-coverage/tasks.md), [03](../stage-2-03-private-insights/tasks.md), [07](../stage-2-07-admin-dividends/tasks.md), [08](../stage-2-08-tax-guardrails/tasks.md), [09](../stage-2-09-market-identity/tasks.md)
