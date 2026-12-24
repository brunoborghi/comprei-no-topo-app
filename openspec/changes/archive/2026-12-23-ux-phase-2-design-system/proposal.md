# Fase 2 — Consolidação do Design System

## Why

Reduzir divergências entre o catálogo Flutter e o uso real de busca, tabela e estados financeiros.

## What Changes

- Os controles deverá preservar alinhamento e alvos de interação nos dois temas.
- Cada variante aprovada deverá refletir a geometria do conteúdo e respeitar redução de movimento.
- O Widgetbook deverá permitir inspeção de controles, entradas, seleção, gráficos, cartões, navegação, feedback e painéis com dados sintéticos.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- `shell-and-design-system` — Contrato visual dos controles de consulta, Carregamento contextual por superfície, Cobertura do catálogo financeiro

## Impact

Áreas Flutter envolvidas — core/theme, core/widgets, widgetbook e cinco superfícies de busca. Sem mudança prevista em dependências, contratos de persistência, rotas HTTP ou fórmulas financeiras.

Consumir a semântica de dados da fase 1. A proposta de skeleton ainda requer decisão por superfície. Evitar alterar regras de negócio.
