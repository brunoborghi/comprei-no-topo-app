# Acelerar a validação e padronizar as entregas de Flutter

## Why

Nos últimos 100 eventos coletados em 31/12/2026, 47 execuções de PR passaram pela CI com mediana de 400 s e p90 de 459 s. Um arquivo pesado no fim de uma fila atrasa o resultado de todos os testes. O aceite precisa sobreviver à troca de ferramenta, assistente ou autor. O levantamento e os critérios estão no [plano](design.md).

## What Changes

- Manter o nome e a obrigatoriedade do resultado final. Distribuir por custo e iniciar cedo as suítes demoradas. Validar a execução dos arquivos de navegador e a integridade de cada relatório.
- Validar OpenSpec estrito e as regras de engenharia em todo PR. Preservar a CI de contingência no deploy.
- Registrar todas as mudanças em aberto no [inventário](pendencias.md), com responsáveis por área, critérios de saída e dependências. Cada mudança de produto conserva seus cenários e tarefas.

## Impact

Afeta `repo-governance-and-cicd`, workflows, verificadores e instruções. Não altera dados, contratos de negócio, identidade visual ou destino de publicação. Mais paralelismo pode aumentar minutos de runner. Acompanhar fila, duração e consumo separadamente. A mudança irmã em `comprei-no-topo-api` é independente para CI.
