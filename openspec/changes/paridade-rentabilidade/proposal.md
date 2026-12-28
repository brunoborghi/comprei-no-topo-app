# Proposal: Paridade da rentabilidade por ativo e por classe

## Why

Depois das mudanças `rentabilidade-estimada-por-ativo` e `retornos-cripto-e-desdobramentos`, a carteira de produção foi comparada, ativo a ativo, com uma referência externa (a carteira do mesmo titular no Investidor10). A carteira inteira e os fundos imobiliários ficam a poucos pontos da referência. O restante diverge, e a rentabilidade por classe não aparece no app.

A investigação (código da API em `main` e dados de produção, em 28/12/2026) encontrou as causas abaixo. "Confirmado" significa lido no código e observado em produção; "a confirmar" depende da Onda 0.

| # | Sintoma | Causa | Estado |
|---|---|---|---|
| C1 | Classe sem rentabilidade no app | O app lê a série mensal estrita por classe (`report.classes`), que fica nula enquanto houver qualquer lacuna de proventos. Não existe resumo gerencial por classe. | Confirmado |
| C2 | Número de classe da API (`classSummaries.profitabilityPct`) incoerente | É um quarto motor (`PortfolioProfitabilityEngine.AssetClasses.cs`): ignora o fator de desdobramento, limita o mês a -55%/+85%, pesa todo fluxo em 0,5 e devolve -100% quando falta preço. | Confirmado |
| C3 | Proventos zerados ou parciais em ações e em todos os ativos dos EUA | Evento sem data de pagamento nunca vira renda (`Income.cs`), e o Yahoo nunca traz data de pagamento. Além disso, a busca de eventos com faixa `10y`, usada pela reconciliação, devolve lista vazia para tickers em que a faixa `5y` devolve eventos do Yahoo. | Confirmado. A falha vem do token do brapi, inválido em produção (ver `diagnostico.md`) |
| C4 | Desdobramentos nunca conciliam em produção | A reconciliação recebe a mesma lista `10y` sem os eventos do Yahoo (única fonte de desdobramento e bonificação). Um lançamento do livro sem par bloqueia todos os meses do ativo. | Confirmado |
| C5 | Cache de eventos perde histórico | O documento do Firestore é por ticker, sem a faixa coberta; uma coleta parcial ou de faixa menor sobrescreve a completa; a fusão do sincronismo oficial duplica desdobramentos de tickers fora da B3. | Confirmado em produção (regravação parcial); duplicação só no código |
| C6 | Custo em reais zerado nos ativos em dólar | `ConsolidatePositions` trata `TotalBrl` das linhas importadas em dólar como ambíguo e não usa a PTAX diária que já está no contexto. | Confirmado |
| C7 | Título do Tesouro com saldo zero | O PU é rejeitado por uma igualdade exata com o histórico mensal do mês de corte, ou falta no mapa quando a planilha oficial falha. | Confirmado: igualdade exata com o histórico do mês |
| C8 | Previdência com acumulado muito abaixo da referência | A série mensal lê a curva de rendimento só dos lançamentos; quando a curva está só no cadastro do ativo, o saldo mensal vira custo e todo o ganho cai no último mês. | Confirmado |
| C9 | Renda fixa com resgates e reaplicações acima da referência | Dietz mensal trata mês parcialmente exposto como mês cheio. A cota por evento do próprio ativo (`profitabilityPct`) já bate com a referência. | Confirmado |
| C10 | A base dos fechamentos mensais difere por ticker | Tickers da B3 têm fechamento bruto; tickers dos EUA, ajustado. A API declara todos como ajustados. | Confirmado |
| C12 | Nenhum dado do brapi chega à API | O segredo `BRAPI_TOKEN` tem caractere fora do ASCII; toda requisição falha no cabeçalho e é repetida, estourando o orçamento de tempo da reconciliação. | Confirmado |
| C11 | Diferença residual de método | Para parte dos ativos a referência publica retorno simples (saldo + proventos sobre o custo), não taxa ponderada no tempo. | Inferência pelos números |

O item C4 inclui uma regressão introduzida por `retornos-cripto-e-desdobramentos`: antes, só os meses posteriores ao evento eram bloqueados; agora, um lançamento sem par bloqueia todos.

## What Changes

A mudança tem uma onda de diagnóstico e seis de correção. Todas as correções são na API, exceto a Onda 6, que também muda o app.

- **Onda 0, diagnóstico:** fecha os itens "a confirmar" com leitura de produção e registra o resultado neste diretório, sem dados do titular.
- **Onda 1, eventos de mercado:** a busca de eventos passa a distinguir falha de ausência, nunca regrava um histórico com menos eventos, guarda a faixa coberta e não duplica desdobramentos.
- **Onda 2, desdobramentos:** a base (bruta ou ajustada) passa a ser decidida por ticker; em base bruta nenhum fator é aplicado e o lançamento do livro basta.
- **Onda 3, proventos na visão gerencial:** evento sem data de pagamento passa a contar como renda estimada só no resumo gerencial. O livro oficial de proventos não muda.
- **Onda 4, custo e preço:** custo em reais por PTAX da data nas compras em dólar; PU do Tesouro sem a igualdade exata; classe sem preço devolve nulo, não -100%.
- **Onda 5, ativos de curva:** previdência usa a curva do cadastro; ativos de curva usam fator diário no resumo gerencial.
- **Onda 6, classe:** novo `managementScope.classes` na API e uso no cabeçalho da classe no app.
- **Onda 7, validação:** comparação repetível com a referência, com tolerâncias.

## Impact

- **API:** `MarketProxyService.CorporateEvents.cs`, `MarketProxyService.Dividends.cs`, `FirestoreSharedMarketRepository.cs`, `ReconcilePortfolioUseCase.cs`, `SplitReconciliation.cs`, `ObservedReturns.cs`, `ManagementIncome.cs`, `ManagementInstruments.cs`, `ManagementScope.cs`, `PortfolioConsolidationEngine.cs`, `AssetPricing.cs`, `TreasuryPriceService.cs`, `PortfolioProfitabilityEngine.AssetClasses.cs`.
- **Contrato:** `ReturnReport.managementScope.classes` (novo) e novos códigos de estimativa. `classSummaries[].profitabilityPct` passa a aceitar nulo.
- **App:** `portfolio_reports*.dart`, `assets_page.dart` (`_classHeader`), `lib/core/copy/return_reasons.dart`.
- **Fora de escopo:** TWR diário por ativo e por classe; nova fonte paga de proventos; importação de proventos da referência para o livro oficial; mudança na série mensal estrita (`modified_dietz_monthly`) além do que as Ondas 2 e 5 exigem.

## Decisões que dependem do titular

1. **Renda estimada (Onda 3).** A proposta conta, só na rentabilidade gerencial, o provento de evento sem data de pagamento, na data-ex, com retenção de 30% em dólar. Alternativa: usar os pagamentos do manifesto privado da referência. A proposta recomenda a primeira, por não depender de arquivo externo.
2. **Método (C11).** A proposta mantém a taxa ponderada no tempo como número principal e não tenta reproduzir o retorno simples da referência. O retorno simples já existe no app como "Sobre o custo".
