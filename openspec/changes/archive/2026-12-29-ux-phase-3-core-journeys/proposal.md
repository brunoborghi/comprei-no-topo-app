# Fase 3 — Readequação das jornadas principais

## Why

Permitir concluir as jornadas prioritárias com contexto financeiro e ações reversíveis.

## What Changes

- A Visão Geral deverá conservar unidade, período, cobertura e atualização durante a comparação.
- A consulta deverá preservar a origem e identificar cobertura parcial.
- O detalhamento deverá respeitar a base e o mês selecionados.
- A superfície deverá distinguir espera e atualização em notícias, agenda e cotações.
- A interface deverá identificar horizonte, limites e efeitos das ações de FIRE e IR.
- A interface deverá diferenciar consulta e alteração global.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- `portfolio-overview` — Leitura contextual da carteira
- `assets-and-custom-curves` — Continuidade entre lista e ativo
- `dividends-and-ledger` — Conferência do resumo ao lançamento
- `live-market-and-news-focus` — Contexto temporal de mercado
- `explore-fire-and-tax` — Escopo dos cenários financeiros
- `shell-and-design-system` — Revisão de escopo administrativo

## Impact

Áreas Flutter envolvidas — portfolio, assets, dividends, market_news, risk_cerrado, explore_fire_tax e ai_import_export. Sem mudança prevista em dependências, contratos de persistência, rotas HTTP ou fórmulas financeiras.

Reutilizar fases 1 e 2. A navegação global pertence à fase 4. Conduzir a primeira rodada de uso com o roteiro da fase 5.
