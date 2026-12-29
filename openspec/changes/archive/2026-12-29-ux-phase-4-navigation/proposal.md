# Fase 4 — Arquitetura da informação e navegação

## Why

Facilitar a descoberta de destinos e o retorno à tarefa de origem em diferentes dispositivos.

## What Changes

- A busca deverá diferenciar posição pessoal, ativo de mercado e ação contextual.
- O shell deverá preservar a tarefa de origem e oferecer acesso a tema, conta e preferências.
- Os destinos deverão explicar termos técnicos no contexto de uso.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- `shell-and-design-system` — Busca global com destinos distintos, Descoberta de preferências e retorno
- `risk-and-cerrado` — Linguagem de risco na navegação

## Impact

Áreas Flutter envolvidas — core/navigation, app, shell, conta, notícias e busca global. Sem mudança prevista em dependências, contratos de persistência, rotas HTTP ou fórmulas financeiras.

Usar componentes da fase 2 e destinos da fase 3. Conservar URLs públicas e separar ajustes de conteúdo dos cálculos.
