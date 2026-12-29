# Etapa 24 · Rentabilidade gerencial no Flutter

## Escopo da evidência

A validação usa exemplos fictícios de `consolidatedSummary.returns` de `GET /api/v1/portfolio`, segundo o [contrato](../../../contracts/openapi.yaml) e a [especificação da etapa](specs/portfolio-api-and-persistence/spec.md). O [ensaio financeiro da API](twr-diario-24.md) tem critérios próprios. A conferência com o Nubank e a validação do contrato diário publicado seguem pendentes. Nenhuma captura contém dados da carteira real.

## Caminho na interface

Na Visão Geral, o resumo gerencial abre o histórico desde a origem. Em Evolução Patrimonial, selecione **Retorno %** para consultar o gráfico, o mês em andamento e o período. **Histórico mensal e anual** mostra os valores e os motivos por competência. Na **Memória da rentabilidade**, o bloco gerencial fica separado da série de referência. As métricas de patrimônio, risco, FIRE e fiscal continuam independentes.

No Widgetbook, abra **04 Dados financeiros → Rentabilidade gerencial**. Os exemplos ficam em [management_preview.dart](../../../../lib/widgetbook/management_preview.dart), isolados do aplicativo autenticado.

| Cenário | Evidência visual | Conferência |
|---|---|---|
| TWR com RDB | [Desktop claro](interface-twr/14-1200-light.png) e [celular escuro](interface-twr/14-390-dark.png) | Primeiro mês em +2,50%. Em março parcial, TWR de +0,46% e Dietz com RDB de +0,42%. Corte em 17/03/2026. |
| Lacuna em dezembro | [Celular escuro](interface-twr/15-390-dark.png) | A curva termina em novembro. O acumulado fica indisponível, com o retorno mensal de março ainda visível. |
| Campo diário ausente | [Celular claro](interface-twr/16-390-light.png) | Dietz mensal sem RDB identificado como legado, com o acumulado próprio da série. |

## Critérios e testes

- [Modelo e integração](../../../../test/features/portfolio/daily_twr_test.dart) conferem a revisão, o corte, valores nulos, seleção de método, atualização da resposta, compatibilidade e privacidade. A série parcial `managementComparison` não alimenta o acumulado.
- Desde a origem, a cota inicial é 1 e o valor mostrado vem de `linkedPct`. Em janelas menores, os fatores mensais são multiplicados sem arredondar cada etapa. Uma competência ausente interrompe a cadeia. Uma janela contínua posterior pode ser selecionada. O gráfico gerencial não cria uma curva de CDI.
- [Tabela](../../../../test/features/portfolio/management_returns_table_test.dart) confere +10%, −10% e +2% com resultado de +0,98% no período anual parcial. Na mesma janela, +5%, −5% e +1% do controle Dietz com RDB resultam em +0,75% após arredondamento. Lacunas não contam como retornos zero.
- A origem Investidor 10 se refere aos fluxos de RDB. O saldo estimado pelo CDI permanece pendente de conferência com o Nubank. A legenda explica preços repetidos, custo remanescente e pagamentos conhecidos.
- [Histórico legado](../../../../test/features/portfolio/overview_history_test.dart) preserva o retorno inicial e usa o fechamento imediatamente anterior ao recorte. [Resumo integrado](../../../../test/features/admin/admin_dividend_reconciliation_test.dart) verifica a abertura do cartão com fixtures em 390 e 1200 px.
- A matriz executou 54 cenários do Widgetbook. Três casos, temas claro e escuro e larguras de 320, 360, 390, 679, 680, 1039, 1040, 1200 e 1440 px. Em 320 px o texto usa escala de 200%.

## Reprodução no repositório Flutter

```powershell
flutter analyze --no-pub
flutter test --no-pub --dart-define=PHASE2_LIMITS=true
flutter test --no-pub --dart-define=PHASE2_LIMITS=true --dart-define=CAPTURE_CATALOG=true test/widgetbook/carbon_matrix_test.dart --name "Rentabilidade gerencial"
```

Execução integrada local com 1.795 testes Flutter aprovados, dois ignorados e nenhuma falha. A análise estática terminou sem apontamentos. As capturas foram geradas com a opção CAPTURE_CATALOG usando apenas fixtures do Widgetbook.
