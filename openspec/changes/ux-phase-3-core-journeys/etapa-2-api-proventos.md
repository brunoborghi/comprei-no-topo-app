# Etapa 2 · API e dados de Proventos e Extrato

Executar depois da fase 5. Sem mudanças de backend nesta revisão. Os itens abaixo separam observações no código de hipóteses a validar com dados controlados.

## Prioridade alta · valores e reconciliação

- [ ] **Bruto, líquido e retenção.** O contrato do consolidado expõe unitAmountNative, quantity, currency, fxRate e netTotalBrl. O processamento manual e o de eventos de mercado seguem caminhos diferentes em PortfolioProfitabilityEngine. Especificar total bruto, impostos, total líquido, moeda, regra usada e indicador de estimativa por evento. Testar JCP, dividendos, FIIs, renda internacional e registros manuais. Só reativar o seletor de bruto com cobertura identificável.
- [ ] **Câmbio.** O caminho alternativo do app calcula quantidade × valor unitário quando o consolidado não vem preenchido. Verificar conversão e retenção antes de tratar totais internacionais desse caminho como BRL. A API usa cotação mensal ou taxa de referência. Publicar fonte e data do câmbio e diferenciar cotação ausente de taxa igual a 1. Validar a unidade de TotalBrl em lançamentos manuais em dólar.
- [ ] **Cobertura parcial.** Uma lista consolidada não vazia substitui os lançamentos de renda no cliente e evita nova consulta de eventos. Indicar se a lista cobre toda a carteira, período, ativos, atualização e omissões. Exercitar entradas incompletas, ativos vendidos, retificações e registros recentes ainda fora do consolidado.
- [ ] **Identidade dos eventos.** O cliente alternativo evita repetir ticker e data. O motor do servidor também verifica mês de eventos manuais e chave com tipo e valor. Testar JCP e dividendo no mesmo dia, pagamentos em parcelas, correções e duplicidade entre fontes. Fornecer identificador estável e vínculo com lançamento manual.

## Prioridade média · período, escala e explicabilidade

- [ ] **Datas e situação.** No motor, data de pagamento ausente pode assumir a data ex. Distinguir data estimada, pagamento confirmado e situação desconhecida. Testar virada do ano, ano bissexto, evento sem data e atualização após a data de corte.
- [ ] **Período de 12 meses.** O serviço Flutter usa intervalo de calendário inclusivo. O motor usa corte móvel de 365 dias. Definir período comum, fuso e tratamento do primeiro e último dia. Verificar DY, YoC e médias com períodos sem histórico.
- [ ] **Previsão.** projectedAnnualBrl não detalha uma estimativa por mês e ativo. Fornecer metodologia, calendário, data-base e distinção entre previsão e valor anunciado. Até lá, estimativa mensal indisponível.
- [ ] **Volume.** No caminho alternativo são até 60 tickers, em lotes de 12, com janela de cinco anos. Extrato é paginado no cliente. Avaliar cursor no servidor, agregações por filtros e cobertura para carteiras maiores. Medir latência e carga com 2 mil e 20 mil eventos.
- [ ] **Metas.** O indicador FIRE da tela usa o patrimônio e a meta padrão local. Conferir a existência de uma meta individual persistida antes de integrar com a área de metas.

## Pontos de investigação

- API em src/CompreiNoTopo.Domain/Services/PortfolioProfitabilityEngine.cs e src/CompreiNoTopo.Infrastructure/Persistence/Firestore/FirestorePortfolioRepository.cs.
- Flutter em portfolio_api_datasource.dart, dividends_ledger_cubit.dart, corporate_dividend_canonicalizer.dart e dividends_analytics_service.dart.
