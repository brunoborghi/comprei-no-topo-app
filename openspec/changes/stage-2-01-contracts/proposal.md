# Etapa 2 · 01 · P0 · Contratos e mapa das leituras

## Why

PortfolioEndpoints.cs expõe reconcile e valuation e AdminEndpoints.cs publica atualização de catálogo. As três operações não constam como caminhos no YAML do app. FirestoreSharedMarketRepository.cs usa market/shared para catálogo e snapshots. O contrato descreve caminhos lógicos diferentes.

[Evidência da jornada](../ux-phase-3-core-journeys/etapa-2-api-consolidada.md) · [Plano de execução](../stage-2-01-contracts/plano.md) · [Estrutura de dados](../stage-2-01-contracts/dados.md)

## What Changes

- Mapear OpenAPI publicado, rotas .NET, aliases e clientes Dart, Firestore e web. Classificar cada diferença como lacuna, alias, projeção lógica ou código sem consumidor. Criar tabela de autoridade por campo e precedência.
- Gerar comparação determinística de método, caminho, autenticação, campos obrigatórios, nulos, enums e unidades. Conferir banco nomeado, consolidated/summary, notas e metas. Corrigir primeiro documentação comprovada, sem mover documentos.
- Medir chamadas, documentos lidos, bytes, p50/p95 e origem com massas sintéticas de 0, 250, 2 mil e 20 mil movimentos. Separar cache frio e quente. Colocar comparação de contratos na CI com exceções datadas.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- repo-governance-and-cicd — [Critérios específicos](specs/repo-governance-and-cicd/spec.md).

## Impact

Pré-requisitos de integração — Nenhuma. Começar aqui.

Entregáveis — contratos.csv e medição-base.md. Origem nas fases 1,2,3,4,5. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
