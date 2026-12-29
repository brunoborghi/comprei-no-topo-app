# Arquitetura da informação e navegação

## Context

Facilitar a descoberta de destinos e o retorno à tarefa de origem em diferentes dispositivos. A change [improve-portfolio-ux](../2026-12-29-improve-portfolio-ux/tasks.md) preserva o diagnóstico original. Esta fase responde pelos itens 3.1, 4.5, 5.10, 5.11. Conferir a versão atual antes de reproduzir os achados.

## Goals / Non-Goals

Usar componentes da fase 2 e destinos da fase 3. Conservar URLs públicas e separar ajustes de conteúdo dos cálculos. Restringir a implementação aos cenários desta fase. Preservar contratos em openspec/contracts, baseline, overrides e mudanças locais de outras frentes.

## Decisions

Mapear app_destination.dart, shell, rotas, busca global e Mais. Testar agrupamentos com tarefas de descoberta antes de mudar o menu. Preservar links diretos, histórico e regras de autorização.

- Mapear destinos por perfil, avaliar busca e agrupamentos de Mais com usuários e registrar decisão antes de editar menus.
- Testar rotas diretas, voltar do sistema, teclado, restauração de posição e filtros após abrir detalhes e transição celular/desktop.

## Risks / Trade-offs

Fixtures isolam estados raros, mas não demonstram foco e rolagem na aplicação completa. Comparar com sessão autenticada. Usar ambiente isolado para gravações, arquivos e ações administrativas. Nunca incluir dados pessoais nas evidências.

## Migration Plan

Reproduzir antes de corrigir e registrar o teste que falhava. Entregar uma superfície por vez. Em regressão de gravação, máscara ou confirmação, interromper expansão e reverter somente a alteração responsável. Preservar o histórico da carteira.

## Validação

Usar Papel quente e Grafite sóbrio em 390 e 1200 dp. Conferir limites de 320, 360, 679/680, 1039/1040 e 1440 dp, texto a 200%, foco, toque e teclado nas superfícies afetadas. Registrar versão, plataforma, cenário, resultado esperado e observado, teste e evidência anonimizada. Distinguir testes automatizados, Widgetbook, navegador autenticado e aparelho físico.

Consultar [auditoria V01–V15](../2026-12-29-improve-portfolio-ux/auditoria-responsiva.md), [diagnóstico 01–09 e métricas](../2026-12-29-improve-portfolio-ux/design.md), [DS01–06](../2026-12-29-improve-portfolio-ux/design-system.md), [piloto](../2026-12-29-improve-portfolio-ux/pilot.md) e [comparativo](../2026-12-29-improve-portfolio-ux/comparativo.html).
