# Guia técnico de execução

[Plano e dependências](plano.md) · [Decisões de dados](dados.md)

Os caminhos abaixo são pontos de partida do checkout. Localizar classes e arquivos pelo nome antes de aplicar mudanças, pois a implementação pode ter evoluído. O plano define proprietários de responsabilidade e cenários de regressão, sem exigir duplicação de serviços.

- API em comprei-no-topo-api. Rotas em src/CompreiNoTopo.Api/Endpoints, casos de uso de carteira em src/CompreiNoTopo.Application/UseCases/Portfolio, contratos em Application/DTOs e Abstractions, regras em Domain/Services e repositórios em Infrastructure/Persistence/Firestore. Provedores em Infrastructure/Market, Intelligence e Ai. Testes em tests.
- Aplicação em comprei-no-topo-app. Conferir lib/features/portfolio, assets, dividends, market_news, explore_fire_tax, risk_cerrado, auth, admin e ai_import_export. Os testes sintéticos ficam em test. O OpenSpec fica neste repositório.
- Conferir o consumidor comprei-no-topo-web e o processo de sincronização antes de alterar contratos. Não copiar arquivos gerados sobre mudanças locais.

| Tarefas | API e domínio | Cliente ou contrato | Teste inicial ou novo caso |
| --- | --- | --- | --- |
| [01](tasks.md) | PortfolioEndpoints.cs, AdminEndpoints.cs, MarketAndIntelligenceEndpoints.cs | portfolio_api_datasource.dart, portfolio_remote_datasource.dart, openapi.yaml e firestore-contract.json | Diferença entre aliases, contratos, métodos e autorização |
| [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md) | FirestorePortfolioRepository.cs, PortfolioUseCases.cs | portfolio_repository_impl.dart, portfolio_api_datasource.dart | PortfolioUseCasesTests e casos de limite com projeção antiga |
| [03](../2026-12-29-stage-2-03-private-insights/tasks.md) | GeminiAiService.cs, MarketAndAiDtos.cs | ai_import_export_repository_impl.dart | Nova suíte com gerador simulado, cache frio, cache quente e troca de identidade |
| [04](../2026-12-29-stage-2-04-operations/tasks.md) | AddTransactionUseCase e DeleteTransactionUseCase em PortfolioUseCases.cs | portfolio_repository_impl.dart e fluxo de primeiro registro | PortfolioUseCasesTests e portfolio_assets_dividends_depth_test |
| [05](../2026-12-29-stage-2-05-backup-restore/tasks.md) | ResetPortfolioUseCase, ResetPortfolioCollectionsAsync | smart_import_export_sheet.dart e painel de conta | Novo teste de ciclo completo de recuperação e rejeição por proprietário |
| [06](../2026-12-29-stage-2-06-import-batches/tasks.md) | ImportPortfolioUseCase, SaveImportedTransactionsAndAssetsAsync | smart_import_bloc.dart, smart_import_export_sheet.dart | PortfolioConsolidationEngineTests e ux_phase_1_surfaces_test |
| [07](../2026-12-29-stage-2-07-admin-dividends/tasks.md) | AdminEndpoints.cs, DividendSourceReconciliationService.cs | dividend_reconciliation_cubit.dart | AdminDividendReconciliationTests e DividendReconciliationFakes |
| [08](../2026-12-29-stage-2-08-tax-guardrails/tasks.md) | PortfolioEntities.cs, PortfolioDtos.cs como insumos, sem presumir endpoint fiscal | tax_calculator_service.dart, tax_report_cubit.dart, tax_csv.dart | Novo oráculo por exercício e regressões de máscara de exportação |
| [09](../2026-12-29-stage-2-09-market-identity/tasks.md) | PortfolioEntities.cs, MarketAndAiDtos.cs, FirestoreSharedMarketRepository.cs | market_quotes_repository_impl.dart e mapeadores de ativos | AssetDisplayProfileResolverTests e testes de JSON com campos opcionais |
| [10](../2026-12-29-stage-2-10-official-series/tasks.md) | B3OfficialMarketDataService.cs, OfficialDividendCacheSyncService.cs, AdminEndpoints.cs | market_intelligence_repository_impl.dart e workflow da API | B3OfficialMarketDataServiceTests e teste de fonte offline |
| [11](../2026-12-29-stage-2-11-income-events/tasks.md) | CorporateDividendCanonicalizer.cs, PortfolioProfitabilityEngine.cs | dividends_ledger_cubit.dart, dividends_analytics_service.dart | CorporateDividendCanonicalizerTests e PortfolioProfitabilityEngineTests |
| [12](../2026-12-29-stage-2-12-ledger-queries/tasks.md) | PortfolioEndpoints.cs, LedgerQuery.cs, PortfolioProfitabilityEngine.cs, FirestorePortfolioCoverage.cs | dividends_ledger_page.dart e ledger_panel.dart | LedgerQueryTests, ledger_panel_test e portfolio_assets_dividends_depth_test |
| [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md) | AssetPricing.cs, PortfolioConsolidationEngine.cs, PortfolioUseCases.cs, FixedIncomeYieldEngine.cs, TreasuryPriceService.cs | security_raiox_pane.dart, portfolio_overview_page.dart, custom_products_overlay.dart | PricingTests, FixedIncomeAndValuationEnginesTests, AssetDisplayProfileResolverTests e pricing_basis_test |
| [14](../2026-12-29-stage-2-14-portfolio-returns/tasks.md) | ObservedReturns.cs, PortfolioConsolidationEngine.cs, PortfolioProfitabilityEngine.cs, FirestorePortfolioCoverage.cs | Visão Geral, returns_audit.dart, Meus Ativos e Raio-X | ObservedReturnsTests, PortfolioOperationTests e returns_audit_test |
| [15](../2026-12-29-stage-2-15-tax-reconciliation/tasks.md) | PortfolioEntities.cs, PortfolioDtos.cs, histórico da 12 | tax_calculator_service.dart, tax_report_page.dart, tax_csv.dart | Cenários da 08 e comparação relatório por relatório |
| [16](../2026-12-29-stage-2-16-market-catalog/tasks.md) | MarketProxyService.cs, MarketAndIntelligenceEndpoints.cs | explore_catalog_service.dart, explore_cubit.dart | explore_loading_and_roe_filter_test e ensaio de cursor por revisão |
| [17](../2026-12-29-stage-2-17-fundamentals/tasks.md) | DadosDeMercadoService.cs e perfis do MarketProxyService | explore_page.dart, security_raiox_pane.dart | Leitura comparada de JSON por emissor e papel |
| [18](../2026-12-29-stage-2-18-market-freshness/tasks.md) | DadosDeMercadoService.cs, MarketProxyService.cs, TreasuryPriceService.cs | market_intelligence_repository_impl.dart, market_quotes_repository_impl.dart | FocusHorizonTests e séries públicas congeladas |
| [19](../2026-12-29-stage-2-19-news-calendar/tasks.md) | MarketCalendarService.cs, NewsAndLogoService.cs, MarketFeedPaging.cs | live_market_repository_impl.dart e news_focus_page.dart | MarketFeedPagingAndCalendarTests e market_news_focus_treasury_calendar_test |
| [20](../2026-12-29-stage-2-20-account-targets/tasks.md) | UpdateClassTargetsUseCase, FirestorePortfolioRepository.cs | cerrado_notes_repository_impl.dart, risk_cerrado_cubit.dart e conta | PortfolioUseCasesTests e account_a11y_menu_test |
| [21](../2026-12-29-stage-2-21-risk-series/tasks.md) | PortfolioProfitabilityEngine.cs e insumos da 14 | risk_cerrado_service.dart e risk_cerrado_page.dart | risk_journey_test e oráculo de pares com janelas incompatíveis |
| [22](../2026-12-29-stage-2-22-fire-assumptions/tasks.md) | Contratos de 11, 13, 14 e 20 | fire_projection_service.dart, magic_number_service.dart, fire_simulator_cubit.dart | Projeção determinística, sensibilidade e preservação da meta |
| [23](../2026-12-29-stage-2-23-acceptance/tasks.md) | CompreiNoTopo.sln, testes de integração e versões dos contratos | Aplicação autenticada Flutter, suite Widgetbook e consumidores web afetados | Matriz por domínio e versão com reversão documentada |

## Contratos de consulta a avaliar

São opções para o desenho detalhado de cada change. Não publicar uma rota nova quando a extensão compatível de uma existente for suficiente.

| Operação | Ponto atual ou candidato | Informação indispensável |
| --- | --- | --- |
| Resumo privado | GET /api/v1/portfolio com expansão seletiva ou consulta de resumo adicional | Revisão do livro e do cálculo, cobertura, atualização, método, janela. Preservar o corpo legado até migrar consumidores |
| Movimentos | GET /api/v1/portfolio/transactions proposto, separado do POST existente | Filtros, ordem por data e ID, cursor opaco, revisão e agregado filtrado. Não inferir abrangência da quantidade recebida |
| Operação | GET /api/v1/portfolio/operations/{operationId} proposto | Proprietário resolvido na autenticação, resultado, contagens, ID confirmado e próxima ação permitida. Distinguir inexistente, expirado e pendente sem revelar outro usuário |
| Backup e restauração | Fluxo de preparação e confirmação anterior ao POST /api/v1/portfolio/reset | Revisão prévia, manifesto, verificabilidade, validade e plano de recuperação. Proteger cliente antigo que só entende cópia na resposta |
| Importação | POST /api/v1/portfolio/import e consulta de operação | Versão de mapeamento, lote, linha, decisão de conflito e recebimento do servidor |
| Proventos | Consulta de direitos paginada ou expansão controlada | Datas de direito e caixa, estado, vínculos, conversão, retenções, total por moeda e resumo integral |
| Governança de fontes | /api/v1/admin/market/dividends/{ticker}/sources, preview e confirm | Tempo por fonte, revisão protegida e rejeição de prévia obsoleta. Separar leitura administrativa de escrita global |
| Público e personalizado | Rotas atuais de market, macro, financials, news e calendar e aliases | IDs de instrumento e emissor, intervalo, unidade, origem, sessão e cobertura. Projetar personalização após consultar os dados públicos |
| Meta e avaliação | PUT /api/v1/portfolio/targets e PUT /api/v1/portfolio/assets/{ticker}/valuation | Conflito de versão, mapa efetivamente aceito, produto e moeda. Resolver ambiguidade do ticker antes de escrever |
| Dados fiscais | Memória por produto e exercício antes de definir transporte | A 08 não exige endpoint novo. A 15 define autoridade e comparação independente antes de promover cálculo compartilhado |

## Modelo de evidência

| Campo | Preenchimento |
| --- | --- |
| Change, revisão, plataforma e configuração | Identificadores técnicos sem dados de usuário |
| Caso e fixture | Código sintético, versão da fonte ou fórmula, relógio e parâmetros |
| Esperado e observado | Resultado independente, tolerância e diferença com motivo |
| Compatibilidade | Contrato antigo e novo, autenticação, alias e migração |
| Custo | Ambiente e amostra, latência, documentos, chamadas e volume antes e depois |
| Falhas e reversão | Interrupção testada, resultado da recuperação e evidência de isolamento |
| Decisão | Aprovado, falhou, bloqueado ou não aplicável com justificativa |

Não registrar URLs com credenciais, dados privados da conta, notas, planilhas reais ou payloads de IA. Diferenciar teste simulado, leitura pública e operação autenticada em ambiente isolado.
