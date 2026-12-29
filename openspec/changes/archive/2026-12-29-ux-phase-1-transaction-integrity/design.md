# Integridade das operações

## Context

Impedir sucesso falso, gravação duplicada e decisões baseadas em dados indisponíveis. A change [improve-portfolio-ux](../2026-12-29-improve-portfolio-ux/tasks.md) preserva o diagnóstico original. Esta fase responde pelos itens 1.1, 1.2, 1.3, 1.4, 4.4, 5.5, 5.6, 6.4. Conferir a versão atual antes de reproduzir os achados.

## Goals / Non-Goals

Primeira fase. Registrar lacunas de API separadamente. Preservar cálculos fiscais e formatos de arquivo. Restringir a implementação aos cenários desta fase. Preservar contratos em openspec/contracts, baseline, overrides e mudanças locais de outras frentes.

## Decisions

Começar pela relação entre quick_composer_sheet.dart, portfolio_bloc.dart e app.dart. Isolar respostas do Bloc por tentativa e consultar o contrato antes de definir recuperação. Não presumir idempotência do servidor.

- Reproduzir dupla ativação, resposta após troca de conta, gravação seguida de falha de atualização e tentativa idêntica legítima em bloc_test. Conferir quantidade de lançamentos e associação do Desfazer.
- Cobrir contratos V10 em dados congelados e reproduzir V15 via busca e abertura direta antes de editar o seletor.

## Risks / Trade-offs

Fixtures isolam estados raros, mas não demonstram foco e rolagem na aplicação completa. Comparar com sessão autenticada. Usar ambiente isolado para gravações, arquivos e ações administrativas. Nunca incluir dados pessoais nas evidências.

## Migration Plan

Reproduzir antes de corrigir e registrar o teste que falhava. Entregar uma superfície por vez. Em regressão de gravação, máscara ou confirmação, interromper expansão e reverter somente a alteração responsável. Preservar o histórico da carteira.

## Validação

Usar Papel quente e Grafite sóbrio em 390 e 1200 dp. Conferir limites de 320, 360, 679/680, 1039/1040 e 1440 dp, texto a 200%, foco, toque e teclado nas superfícies afetadas. Registrar versão, plataforma, cenário, resultado esperado e observado, teste e evidência anonimizada. Distinguir testes automatizados, Widgetbook, navegador autenticado e aparelho físico.

Consultar [auditoria V01–V15](../2026-12-29-improve-portfolio-ux/auditoria-responsiva.md), [diagnóstico 01–09 e métricas](../2026-12-29-improve-portfolio-ux/design.md), [DS01–06](../2026-12-29-improve-portfolio-ux/design-system.md), [piloto](../2026-12-29-improve-portfolio-ux/pilot.md) e [comparativo](../2026-12-29-improve-portfolio-ux/comparativo.html).
