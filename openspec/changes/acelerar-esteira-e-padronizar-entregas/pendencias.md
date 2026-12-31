# Inventário de Flutter em 31/12/2026

Base `3edcc6e`. Há **88 caixas abertas** em 14 mudanças ativas anteriores a esta proposta. Inclui subtarefas. Uma caixa pode pedir confirmação de algo já implementado. Cada ID remete ao texto, aos cenários e às dependências originais. Não some as caixas como defeitos distintos.

P0 cobre risco de acesso, números e integridade. Tratar primeiro quando afetar a entrega. P1 cobre evolução e homologação. Os responsáveis são papéis propostos. Para fechar cada ID, vincular revisão, teste, ambiente, resultado e reversão. Se já foi entregue, confirmar com prova antes de marcar. Se perdeu o objeto, registrar a decisão. Se faltar permissão, fonte ou aparelho, manter impedido com a condição de retomada.

| Ordem | Origem | Abertas | IDs originais | Área | Critério de saída adicional |
|---|---|---:|---|---|---|
| P0 | [edicao-de-lancamentos](../edicao-de-lancamentos/tasks.md) | 1 | 3.3 | Carteira | Conferir contrato, revisão e autorização. Validar edição e exclusão com recibo sem repetir uma ordem. |
| P0 | [homologacao-carteira-real](../homologacao-carteira-real/tasks.md) | 4 | 1.1, 1.2, 1.3, 2.1 | QA e titular | Validar marcos, boletins e igualdade de tela, CSV, API e backup por conta. Guardar só resultados anônimos. |
| P0 | [patrimonio-diario](../patrimonio-diario/tasks.md) | 1 | 2.7 | Carteira | Conferir série e indicadores no mesmo recorte e revisão. Não apresentar lacunas como zero. |
| P0 | [pendencias-da-carteira](../pendencias-da-carteira/tasks.md) | 1 | 2.11 | Carteira | Validar contagem, evidências e filtros depois da reconciliação autorizada. |
| P0 | [previdencia-renda-fixa-e-sinais-twr](../previdencia-renda-fixa-e-sinais-twr/tasks.md) | 17 | 1.1, 1.2, 1.3, 2.1, 2.2, 2.4, 2.6, 2.7, 2.8, 2.9, 3.1, 3.2, 3.3, 3.4, 3.5, 4.7, 4.8 | Carteira e fiscal | Resolver dúvidas de contrato, curva e amortização. Testar sinais, liquidez, IR, limpeza, privacidade e teclado. |
| P0 | [previdencia-um-ativo](../previdencia-um-ativo/tasks.md) | 1 | 2.3 | Carteira e titular | Comprovar reversão e correspondência por perfil, sem migrar dados automaticamente. |
| P0 | [recalculo-sem-aviso-falso](../recalculo-sem-aviso-falso/tasks.md) | 1 | 5 | Carteira | Na próxima execução solicitada, confirmar a conclusão sem alerta falso. |
| P1 | [acessibilidade-em-aparelho](../acessibilidade-em-aparelho/tasks.md) | 11 | 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 2.1, 2.2, 3.1, 3.2 | UX e QA | Aparelhos, acessibilidade e compreensão com cinco pessoas. Registrar plataforma e resultado por cenário. |
| P1 | [brapi-acompanhamento](../brapi-acompanhamento/tasks.md) | 6 | 3.1, 3.2, 3.3, 3.4, 3.5, 3.6 | Mercado e alertas | Conferir contrato, autorização e entrega real de teste antes de ativar avisos. Medir atraso e repetição. |
| P1 | [brapi-fonte-principal](../brapi-fonte-principal/tasks.md) | 8 | 1.3, 1.4, 1.5, 2.1, 2.2, 2.3, 2.4, 2.5 | Mercado | Reconciliar fontes, cotas, proventos e históricos. Respeitar a janela de comparação antes de retirar alternativas. |
| P1 | [brapi-fundamentos](../brapi-fundamentos/tasks.md) | 0 | Sem caixa aberta. Revisar arquivamento | Dados e Ativos | Confirmar identidade, divergências por indicador, cobertura e decisão sobre fontes antes da retirada. |
| P1 | [entrada-paisagem](../entrada-paisagem/tasks.md) | 2 | 8, 9 | UX | Homologar em celular baixo, tablet em duas orientações e Web. Aplicar os deltas só após aceite. |
| P1 | [recargas-e-configuracao](../recargas-e-configuracao/tasks.md) | 26 | 1A.1, 1A.2, 1A.3, 1A.4, 1A.5, 1B.1, 1B.2, 1B.3, 1B.4, 1B.5, 1B.6, 1C.1, 1C.2, 1C.3, 1C.4, 1C.5, 1C.6, 1D.1, 1D.2, 1D.3, 1D.4, 1D.5, 2.1, 2.2, 2.3, 2.4 | Plataforma | Validar intervalos, orçamento, permissão, valores padrão e retomada. Conferir ausência de chamadas duplicadas. |
| P1 | [widget-android](../widget-android/tasks.md) | 9 | 0.3, 2.8, 2.9, 2.10, 2.11, 3.1, 3.2, 3.3, 3.4 | Mobile e API | Conciliar contrato e permissões, comparar horários e números com o app, testar atualização, privacidade e expiração. |

Para atualizar a lista, na raiz execute `git grep -n -E "^[[:space:]]*- \[ \]" -- "openspec/changes/*/tasks.md" ":!openspec/changes/archive/**" ":!openspec/changes/acelerar-esteira-e-padronizar-entregas/**"`. Reconciliar IDs e vínculos no [plano](tasks.md) antes de arquivar uma origem. A referência de 31/12 permanece no histórico do Git.

## Pendências históricas

O [registro de arquivamento](../../../docs/arquivamento-openspec-2026-12-29.md) transfere os aceites financeiros e fiscais para a API e os de aparelho e carteira real para o app. A lista abaixo conserva a origem de 158 marcações em 47 arquivos, inclusive anteriores à separação dos repositórios. A coluna de linhas usa a revisão de referência. Não somar essas marcações ao trabalho ativo. Vincular cada uma ao aceite atual ou registrar o motivo de descarte.

| Arquivo original | Marcações | Linhas |
|---|---:|---|
| [2026-12-19-dados-de-mercado-public-and-dumps](../archive/2026-12-19-dados-de-mercado-public-and-dumps/tasks.md) | 1 | 42 |
| [2026-12-22-dividends-dedup-and-listed-twr-parity](../archive/2026-12-22-dividends-dedup-and-listed-twr-parity/tasks.md) | 2 | 19, 20 |
| [2026-12-28-ds-cume](../archive/2026-12-28-ds-cume/tasks.md) | 5 | 47, 281, 282, 284, 285 |
| [2026-12-29-bff-asset-class-contracts-and-valuation-engines](../archive/2026-12-29-bff-asset-class-contracts-and-valuation-engines/tasks.md) | 1 | 39 |
| [2026-12-29-e05-autoridade](../archive/2026-12-29-e05-autoridade/tasks.md) | 2 | 11, 12 |
| [2026-12-29-improve-portfolio-ux](../archive/2026-12-29-improve-portfolio-ux/tasks.md) | 12 | 48, 55, 56, 57, 58, 66, 67, 75, 77, 80, 82, 90 |
| [2026-12-29-marca-travessia-android](../archive/2026-12-29-marca-travessia-android/tasks.md) | 3 | 15, 16, 17 |
| [2026-12-29-marca-travessia](../archive/2026-12-29-marca-travessia/tasks.md) | 3 | 16, 21, 22 |
| [2026-12-29-official-market-data-b3-bcb-pipeline](../archive/2026-12-29-official-market-data-b3-bcb-pipeline/tasks.md) | 1 | 22 |
| [2026-12-29-portfolio-profitability-twr-engine](../archive/2026-12-29-portfolio-profitability-twr-engine/tasks.md) | 1 | 27 |
| [2026-12-29-rentabilidade-estimada-por-ativo](../archive/2026-12-29-rentabilidade-estimada-por-ativo/tasks.md) | 4 | 54, 55, 56, 57 |
| [2026-12-29-retornos-cripto-e-desdobramentos](../archive/2026-12-29-retornos-cripto-e-desdobramentos/tasks.md) | 6 | 44, 45, 46, 47, 48, 49 |
| [2026-12-29-stage-2-05-backup-restore](../archive/2026-12-29-stage-2-05-backup-restore/tasks.md) | 1 | 26 |
| [2026-12-29-stage-2-06-import-batches](../archive/2026-12-29-stage-2-06-import-batches/tasks.md) | 1 | 26 |
| [2026-12-29-stage-2-07-admin-dividends](../archive/2026-12-29-stage-2-07-admin-dividends/tasks.md) | 2 | 14, 22 |
| [2026-12-29-stage-2-08-tax-guardrails](../archive/2026-12-29-stage-2-08-tax-guardrails/tasks.md) | 5 | 8, 12, 13, 22, 23 |
| [2026-12-29-stage-2-09-market-identity](../archive/2026-12-29-stage-2-09-market-identity/tasks.md) | 2 | 22, 23 |
| [2026-12-29-stage-2-10-official-series](../archive/2026-12-29-stage-2-10-official-series/tasks.md) | 3 | 13, 22, 23 |
| [2026-12-29-stage-2-11-income-events](../archive/2026-12-29-stage-2-11-income-events/tasks.md) | 4 | 13, 14, 22, 23 |
| [2026-12-29-stage-2-12-ledger-queries](../archive/2026-12-29-stage-2-12-ledger-queries/tasks.md) | 2 | 16, 24 |
| [2026-12-29-stage-2-13-asset-pricing](../archive/2026-12-29-stage-2-13-asset-pricing/tasks.md) | 2 | 16, 24 |
| [2026-12-29-stage-2-14-portfolio-returns](../archive/2026-12-29-stage-2-14-portfolio-returns/tasks.md) | 3 | 32, 34, 35 |
| [2026-12-29-stage-2-14a-market-data-pipeline](../archive/2026-12-29-stage-2-14a-market-data-pipeline/tasks.md) | 1 | 5 |
| [2026-12-29-stage-2-14b-dividend-coverage](../archive/2026-12-29-stage-2-14b-dividend-coverage/tasks.md) | 1 | 5 |
| [2026-12-29-stage-2-14d-international-income](../archive/2026-12-29-stage-2-14d-international-income/tasks.md) | 1 | 5 |
| [2026-12-29-stage-2-14e-financial-acceptance](../archive/2026-12-29-stage-2-14e-financial-acceptance/tasks.md) | 2 | 4, 5 |
| [2026-12-29-stage-2-15-tax-reconciliation](../archive/2026-12-29-stage-2-15-tax-reconciliation/tasks.md) | 2 | 16, 24 |
| [2026-12-29-stage-2-16-market-catalog](../archive/2026-12-29-stage-2-16-market-catalog/tasks.md) | 1 | 24 |
| [2026-12-29-stage-2-17-fundamentals](../archive/2026-12-29-stage-2-17-fundamentals/tasks.md) | 1 | 24 |
| [2026-12-29-stage-2-18-market-freshness](../archive/2026-12-29-stage-2-18-market-freshness/tasks.md) | 1 | 26 |
| [2026-12-29-stage-2-19-news-calendar](../archive/2026-12-29-stage-2-19-news-calendar/tasks.md) | 1 | 26 |
| [2026-12-29-stage-2-20-account-targets](../archive/2026-12-29-stage-2-20-account-targets/tasks.md) | 1 | 26 |
| [2026-12-29-stage-2-21-risk-series](../archive/2026-12-29-stage-2-21-risk-series/tasks.md) | 1 | 24 |
| [2026-12-29-stage-2-22-fire-assumptions](../archive/2026-12-29-stage-2-22-fire-assumptions/tasks.md) | 1 | 24 |
| [2026-12-29-stage-2-23-acceptance](../archive/2026-12-29-stage-2-23-acceptance/tasks.md) | 4 | 13, 14, 22, 23 |
| [2026-12-29-stage-2-24-integrated-closure](../archive/2026-12-29-stage-2-24-integrated-closure/tasks.md) | 19 | 26, 27, 35, 36, 37, 38, 46, 52, 53, 54, 83, 84, 88, 97, 98, 99, 100, 102, 105 |
| [2026-12-29-travessia-1-motor-e-retrospectiva](../archive/2026-12-29-travessia-1-motor-e-retrospectiva/tasks.md) | 2 | 35, 37 |
| [2026-12-29-travessia-2-topos](../archive/2026-12-29-travessia-2-topos/tasks.md) | 4 | 38, 39, 40, 41 |
| [2026-12-29-travessia-3-trilha-da-renda](../archive/2026-12-29-travessia-3-trilha-da-renda/tasks.md) | 4 | 11, 13, 35, 36 |
| [2026-12-29-travessia-4-habitos](../archive/2026-12-29-travessia-4-habitos/tasks.md) | 3 | 17, 32, 33 |
| [2026-12-29-travessia-5-narracao](../archive/2026-12-29-travessia-5-narracao/tasks.md) | 2 | 33, 34 |
| [2026-12-29-ux-experiencia-clara](../archive/2026-12-29-ux-experiencia-clara/tasks.md) | 5 | 13, 66, 67, 68, 69 |
| [2026-12-29-ux-phase-1-transaction-integrity](../archive/2026-12-29-ux-phase-1-transaction-integrity/tasks.md) | 5 | 8, 16, 17, 19, 23 |
| [2026-12-29-ux-phase-3-core-journeys](../archive/2026-12-29-ux-phase-3-core-journeys/tasks.md) | 9 | 9, 32, 38, 46, 54, 56, 57, 58, 59 |
| [2026-12-29-ux-phase-4-navigation](../archive/2026-12-29-ux-phase-4-navigation/tasks.md) | 4 | 7, 12, 13, 14 |
| [2026-12-29-ux-phase-5-accessibility-quality](../archive/2026-12-29-ux-phase-5-accessibility-quality/tasks.md) | 15 | 7, 8, 9, 15, 16, 17, 18, 30, 31, 32, 33, 39, 40, 41, 42 |
| [2026-12-30-telas-que-conversam](../archive/2026-12-30-telas-que-conversam/tasks.md) | 2 | 63, 64 |
