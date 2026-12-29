# Readequação das jornadas principais

## Context

Permitir concluir as jornadas prioritárias com contexto financeiro e ações reversíveis. A change [improve-portfolio-ux](../2026-12-29-improve-portfolio-ux/tasks.md) preserva o diagnóstico original. Esta fase responde pelos itens 2.1, 2.2, 2.3, 2.4, 4.2, 4.3, 5.7, 5.8, 5.9. Conferir a versão atual antes de reproduzir os achados.

## Goals / Non-Goals

Reutilizar fases 1 e 2. A navegação global pertence à fase 4. Conduzir a primeira rodada de uso com o roteiro da fase 5. Restringir a implementação aos cenários desta fase. Preservar contratos em openspec/contracts, baseline, overrides e mudanças locais de outras frentes.

## Decisions

Começar pela Visão Geral. Entregar uma jornada de cada vez, comparando estado atual, proposta e Flutter autenticado. Usar as referências V01–V08 e V11–V12.

- Prototipar e homologar por ordem Visão Geral, primeiro acesso, Meus Ativos, abas de Explorar e detalhes. Testar retorno, lançamento contextual e privacidade.
- Conferir Proventos, Extrato, lançamentos e importação/exportação com arquivos sintéticos e cancelamento.
- Revisar Notícias, Calendário, Risco, Metas, FIRE, IR e estados de conta. Validar horizonte e linguagem com usuários e encaminhar destinos globais à fase 4.

## Risks / Trade-offs

Fixtures isolam estados raros, mas não demonstram foco e rolagem na aplicação completa. Comparar com sessão autenticada. Usar ambiente isolado para gravações, arquivos e ações administrativas. Nunca incluir dados pessoais nas evidências.

## Migration Plan

Reproduzir antes de corrigir e registrar o teste que falhava. Entregar uma superfície por vez. Em regressão de gravação, máscara ou confirmação, interromper expansão e reverter somente a alteração responsável. Preservar o histórico da carteira.

## Validação

Usar Papel quente e Grafite sóbrio em 390 e 1200 dp. Conferir limites de 320, 360, 679/680, 1039/1040 e 1440 dp, texto a 200%, foco, toque e teclado nas superfícies afetadas. Registrar versão, plataforma, cenário, resultado esperado e observado, teste e evidência anonimizada. Distinguir testes automatizados, Widgetbook, navegador autenticado e aparelho físico.

Consultar [auditoria V01–V15](../2026-12-29-improve-portfolio-ux/auditoria-responsiva.md), [diagnóstico 01–09 e métricas](../2026-12-29-improve-portfolio-ux/design.md), [DS01–06](../2026-12-29-improve-portfolio-ux/design-system.md), [piloto](../2026-12-29-improve-portfolio-ux/pilot.md) e [comparativo](../2026-12-29-improve-portfolio-ux/comparativo.html).

## Carregamento em todas as entregas

Cada tela revisada deve usar CntAreaSkeleton na primeira carga. Aproximar os blocos da hierarquia do conteúdo real e reservar a variante compacta para seções auxiliares. Validar resposta atrasada, erro, repetição, ausência de dados e atualização com conteúdo nos dois temas e tamanhos. O indicador de atualização deve preservar a leitura e as ações disponíveis. Expor novas variantes no grupo 07 Feedback do Widgetbook.
