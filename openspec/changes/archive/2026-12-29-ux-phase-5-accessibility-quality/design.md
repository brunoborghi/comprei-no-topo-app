# Acessibilidade, usabilidade e qualidade

## Context

Detectar barreiras e regressões antes da expansão, com evidência por plataforma e proteção dos dados. A change [improve-portfolio-ux](../2026-12-29-improve-portfolio-ux/tasks.md) preserva o diagnóstico original. Esta fase responde pelos itens 3.2, 3.3, 3.4, 5.12. Conferir a versão atual antes de reproduzir os achados.

## Goals / Non-Goals

Transversal às fases 1–4. Separar simulação de dispositivo físico. Sem autorização, preparar roteiro e deixar medições reais pendentes. Restringir a implementação aos cenários desta fase. Preservar contratos em openspec/contracts, baseline, overrides e mudanças locais de outras frentes.

## Decisions

Iniciar a linha de base antes das mudanças quando autorizada. Aplicar a matriz desde a fase 1. Consolidar na fase 5 a segunda rodada e a comparação com a primeira.

- Preparar roteiro de registro, recuperação, conferência, busca e retorno. Definir sucesso, ajuda, tempo e falhas. Agendar primeira rodada com a fase 3 e retestar problemas na segunda.
- Medir contraste de textos e controles nos estados reais, navegação por Tab, Shift+Tab e Escape, semântica mascarada, redução de movimento e foco com teclado virtual.
- Executar testes Flutter e inspeções reais com TalkBack no Android e VoiceOver no iOS. Registrar dispositivo, sistema e impedimentos. Verificar a galeria V01–V15.

## Risks / Trade-offs

Fixtures isolam estados raros, mas não demonstram foco e rolagem na aplicação completa. Comparar com sessão autenticada. Usar ambiente isolado para gravações, arquivos e ações administrativas. Nunca incluir dados pessoais nas evidências.

## Migration Plan

Reproduzir antes de corrigir e registrar o teste que falhava. Entregar uma superfície por vez. Em regressão de gravação, máscara ou confirmação, interromper expansão e reverter somente a alteração responsável. Preservar o histórico da carteira.

## Validação

Usar Papel quente e Grafite sóbrio em 390 e 1200 dp. Conferir limites de 320, 360, 679/680, 1039/1040 e 1440 dp, texto a 200%, foco, toque e teclado nas superfícies afetadas. Registrar versão, plataforma, cenário, resultado esperado e observado, teste e evidência anonimizada. Distinguir testes automatizados, Widgetbook, navegador autenticado e aparelho físico.

Consultar [auditoria V01–V15](../2026-12-29-improve-portfolio-ux/auditoria-responsiva.md), [diagnóstico 01–09 e métricas](../2026-12-29-improve-portfolio-ux/design.md), [DS01–06](../2026-12-29-improve-portfolio-ux/design-system.md), [piloto](../2026-12-29-improve-portfolio-ux/pilot.md) e [comparativo](../2026-12-29-improve-portfolio-ux/comparativo.html).
