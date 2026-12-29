# Fase 1 — Integridade das operações

## Why

Impedir sucesso falso, gravação duplicada e decisões baseadas em dados indisponíveis.

## What Changes

- O fluxo deverá distinguir reenvio acidental de uma segunda operação intencional.
- O painel deverá diferenciar indisponibilidade, vazio confirmado e histórico sem posições.
- O IR deverá identificar efeitos persistentes antes de gravar.
- A aba deverá permanecer utilizável após remontagem e falha.
- O Buscador deverá distinguir espera, nulo, zero e negativo desde o contrato.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- `portfolio-api-and-persistence` — Reconciliação de tentativas de lançamento
- `portfolio-overview` — Recuperação da carteira por contexto
- `explore-fire-and-tax` — Revisão explícita da venda real, Consistência dos indicadores de mercado
- `ai-and-smart-import-export` — Recuperação do seletor de importação

## Impact

Áreas Flutter envolvidas — assets, portfolio, explore_fire_tax, ai_import_export e app. Sem mudança prevista em dependências, contratos de persistência, rotas HTTP ou fórmulas financeiras.

Primeira fase. Registrar lacunas de API separadamente. Preservar cálculos fiscais e formatos de arquivo.
