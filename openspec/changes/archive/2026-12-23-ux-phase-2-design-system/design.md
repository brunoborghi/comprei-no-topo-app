# Consolidação do Design System

## Context

Reduzir divergências entre o catálogo Flutter e o uso real de busca, tabela e estados financeiros. A change [improve-portfolio-ux](../2026-12-29-improve-portfolio-ux/tasks.md) preserva o diagnóstico original. Esta fase responde pelos itens 6.5, 6.6, 6.7, 6.8, 7.2, 7.3, 7.5. Conferir a versão atual antes de reproduzir os achados.

## Goals / Non-Goals

Consumir a semântica de dados da fase 1. CntAreaSkeleton é o componente oficial das cinco superfícies. Evitar alterar regras de negócio. Restringir a implementação aos cenários desta fase. Preservar contratos em openspec/contracts, baseline, overrides e mudanças locais de outras frentes.

## Decisions

Partir de lib/core/widgets, lib/widgetbook e pilot.md. Reutilizar tokens Cnt e IBM Plex. Usar Carbon como referência de interação. Preservar paginação, ordenação estável e os testes de limpeza rápida.

- Inventariar lacunas por grupo no catálogo. Documentar tokens, botões, formulários, tabelas, KPIs, gráficos, navegação, mensagens e sobreposições com exemplos e estados desabilitado, foco e erro.
- Executar os testes em test/widgetbook, test/core/widgets e test/features/portfolio_assets_dividends_depth_test.dart. Registrar 5 telas × 2 larguras × 2 temas com sessão autenticada, incluindo teclado e lista rolada.
- Verificar as cinco variantes de Feedback com conteúdo real e redução de movimento.

## Risks / Trade-offs

Fixtures isolam estados raros, mas não demonstram foco e rolagem na aplicação completa. Comparar com sessão autenticada. Usar ambiente isolado para gravações, arquivos e ações administrativas. Nunca incluir dados pessoais nas evidências.

## Migration Plan

Reproduzir antes de corrigir e registrar o teste que falhava. Entregar uma superfície por vez. Em regressão de gravação, máscara ou confirmação, interromper expansão e reverter somente a alteração responsável. Preservar o histórico da carteira.

## Validação

Usar Papel quente e Grafite sóbrio em 390 e 1200 dp. Conferir limites de 320, 360, 679/680, 1039/1040 e 1440 dp, texto a 200%, foco, toque e teclado nas superfícies afetadas. Registrar versão, plataforma, cenário, resultado esperado e observado, teste e evidência anonimizada. Distinguir testes automatizados, Widgetbook, navegador autenticado e aparelho físico.

Consultar [auditoria V01–V15](../2026-12-29-improve-portfolio-ux/auditoria-responsiva.md), [diagnóstico 01–09 e métricas](../2026-12-29-improve-portfolio-ux/design.md), [DS01–06](../2026-12-29-improve-portfolio-ux/design-system.md), [piloto](../2026-12-29-improve-portfolio-ux/pilot.md) e [comparativo](../2026-12-29-improve-portfolio-ux/comparativo.html).
