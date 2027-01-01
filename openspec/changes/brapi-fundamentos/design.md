# Design: Fundamentos pela BRAPI (app)

Ler antes `brapi-fundamentos/design.md` em `comprei-no-topo-api` (rotas e formas) e `docs/arquitetura-e-design.md`. Prefixos: `F/` = `lib/features/`, `MN/` = `lib/features/market_news/`.

## Regras gerais

- Antes de qualquer tela: `git fetch origin` e conferir a distância até `origin/main`.
- Tudo pelo design system: `context.cntText`, `CntSpace`, `CntRadius`, `CntSectionCard`, `CntSegmentedTabs`, `showCntRightDrawer`, gráficos de `lib/core/widgets/cnt_analytical_charts.dart`. Zero literal de cor, fonte, raio, espaço ou duração fora de `lib/core/theme`.
- Tabela na largura toda, alinhada à esquerda; número com algarismos tabulares.
- Ausente é "—", com o motivo na ajuda. Nunca zero.
- Cada bloco com competência mostra "Referência: mês/ano".
- Cada onda acrescenta a tela ao Widgetbook e teste de widget para vazio, carregando, com dado e falha.
- Nenhum cálculo financeiro em `build()`.
- As ondas 1 a 5 só mexem nos arquivos de que são donas. Modelos, fonte de dados, repositório, registro (`lib/core/di/register_module.dart`, `injection.config.dart`), `CntTerm` e contrato são da Onda 0.

## Onda 0 · Dados e encaixes (sozinha)

- Contrato: `openapi.yaml`, captura e SHA-256 das rotas `/market/financials` (campos novos), `/market/fii/{ticker}`, `/market/screener`, `/portfolio/exposure`, `/portfolio/fundamentals` e `/market/fundamentals/{ticker}`.
- Dados em `MN/data/datasources/market_remote_datasource.dart`, `MN/data/models/dados_de_mercado_models.dart`, `MN/domain/entities/market_intelligence_entities.dart` e o repositório: leitura de demonstrações com `period`, leitura de FII, buscador, indicadores por posição. Exposição em arquivos novos de `F/risk_cerrado/data/` e `domain/`.
- Casos de uso: `LoadFinancials(ticker, period)`, `LoadFiiInsight`, `SearchScreener`, `LoadPortfolioExposure`, `LoadPortfolioFundamentals`.
- `lib/core/copy/cnt_terms.dart`: LPA, VPA, Margem EBITDA, Crescimento da receita, Valor patrimonial por cota, Cotistas, Inadimplência, Peso na receita, Exposição, Cobertura. O nome leigo de cada um vai na ajuda e na busca.
- Encaixes, com o conteúdo antigo intacto:
  - `F/assets/presentation/widgets/security_raiox_pane_business.dart`: ponto para a seção de FII, logo depois dos indicadores, só quando a classe é FII.
  - `F/risk_cerrado/presentation/pages/risk_cerrado_page_layout.dart`: ponto para o bloco de exposição real, ao lado da concentração.

## Donos dos arquivos e como ficou a Onda 0

Esta seção vale sobre os "Dono:" das ondas abaixo, que são anteriores à leitura do código. Cada onda mexe só no que está na linha dela. Precisa de um arquivo de outra? Pare e avise; não edite.

### Pronto para todas

| O quê | Onde | Como usar |
|---|---|---|
| Resposta que pode não ter dado | `lib/core/contracts/reading.dart` | `Result<Reading<T>>`: `Err` é falha; `ReadingMissing` é o `404` previsto, com `notAvailable` ou `notApplicable`; `ReadingReady` traz o dado |
| Unidade de cada indicador | `ReadingUnit`, no mesmo arquivo | `isMoney` e `isAmount` marcam dinheiro e quantidade. Percentual e múltiplo ficam sempre visíveis |
| Texto dos motivos | `lib/core/copy/reading_reasons.dart` | `readingReasonLabel(código)`. Nunca mostrar o código |
| Casos de uso | `MN/domain/usecases/load_fundamentals.dart` e `F/risk_cerrado/domain/usecases/load_portfolio_exposure.dart` | `ScreenFactory.loadFinancials()`, `loadFiiInsight()`, `searchScreener()`, `loadTickerFundamentals()`, `loadPortfolioFundamentals()`, `loadPortfolioExposure()`. Nulos sem o contêiner. Aceitam `read:` para cancelar |
| Entidades | `MN/domain/entities/fundamentals_readings.dart`, `market_intelligence_entities.dart` (demonstrações), `F/risk_cerrado/domain/entities/portfolio_exposure.dart` | Ausente é nulo; zero é valor |
| Termos | `lib/core/copy/cnt_terms.dart` e a busca em `app_destination.dart` | Os dez do plano e mais três do buscador: `patrimonioFundo`, `ultimoRendimento`, `liquidezDiaria` |
| Transporte de teste | `test/support/json_adapter.dart` | Resposta fictícia e pedidos guardados |

As leituras da carteira pedem o `ownerId` de `PortfolioFeed`. Nenhuma onda, salvo a 3, mexe em `register_module.dart` ou `injection.config.dart`: bloco novo não leva `@injectable`, e a tela o cria com o caso de uso de `ScreenFactory`.

O que nesta seção é dinheiro ou quantidade é da empresa ou do fundo, e portanto público. A máscara cobre só o da pessoa, e nenhuma das leituras traz valor dela: os saldos que `/portfolio/fundamentals` manda em `metrics` não são lidos.

### Quem mexe em quê

| Onda | Arquivos do app | Catálogo | Testes que já existem |
|---|---|---|---|
| 1 | `F/assets/presentation/widgets/cvm_financials_section.dart`, `F/assets/presentation/bloc/cvm_financials_bloc.dart`, `F/assets/domain/services/business_years.dart`, `lib/core/utils/cnt_business_years.dart`, `F/explore_fire_tax/domain/usecases/compare_securities.dart` | `raio_x_resultados.dart` | `cvm_financials_race_test.dart`, `raiox_years_test.dart`, `raiox_lead_test.dart`, `security_raiox_lens_test.dart`, `test/support/cvm_stub.dart` |
| 2 | `F/assets/presentation/widgets/fii_insight_section.dart` e o novo `F/assets/presentation/bloc/fii_insight_bloc.dart` | `raio_x_fii.dart` | nenhum |
| 3 | `F/explore_fire_tax/presentation/` inteira, `F/explore_fire_tax/domain/services/explore_catalog_service.dart` e `explore_listings.dart`, `domain/usecases/query_explore_catalog.dart` e `load_explore_profiles.dart`, `F/assets/domain/entities/reference_securities.dart`, `F/assets/presentation/widgets/open_portfolio_position.dart`, `lib/core/di/register_module.dart`, `injection.config.dart` | `explorar.dart`, `lib/widgetbook/explore_pilot.dart` | `test/features/explore_fire_tax/`, `explore_fire_tax_product_test.dart`, `listed_funds_test.dart`, `market_identity_test.dart`, `explore_pilot_test.dart` |
| 4 | `F/risk_cerrado/presentation/` inteira, com `widgets/portfolio_exposure_section.dart` | `risco.dart`, `lib/widgetbook/catalog_fixtures.dart` | `test/features/risk_cerrado/`, `ux_income_risk_wave_test.dart` |
| 5 | `F/assets/presentation/widgets/security_raiox_pane*.dart` (todos), `assets_bench.dart`, `F/assets/domain/services/bench_positions.dart`, `F/assets/presentation/pages/assets_page.dart`, `docs/design-system/pendencias.md` | `raio_x.dart`, `ativos.dart` | `assets_bench_test.dart`, `bench_positions_test.dart`, `cume_ativos_test.dart`, `cume_raio_x_test.dart`, `security_raiox_bff_profiles_test.dart` |

Testes novos vão em arquivo novo da onda. `test/support/raiox_fixture.dart` já responde a `getFinancials` e não é de ninguém. Cada onda marca só a própria seção de `tasks.md`; `design.md` não muda.

### O que cada onda precisa saber

- **Onda 1.** O bloco pode continuar recebendo `MarketIntelligenceRepository` e montar `LoadFinancials` com ele: assim a injeção não muda. A seção já recebe `dividends`, o provento por ação de cada ano fechado, para a `CntPayoutBar`. No trimestral, o ano se repete até quatro vezes: a chave da linha é `endDate`, e `businessYears` continua só para o anual. O comparador segue com `getCvmFinancials`.
- **Onda 2.** `fiiInsightSlot(ticker)` entra logo depois de "Valuation", só em FII, em `security_raiox_pane_business.dart`: é lá que os indicadores são desenhados, e não em `_body.dart`. `fiiInsightScope` envolve as abas em `_body.dart`; um bloco criado ali sobrevive à troca de aba. A onda não toca na vacância do cabeçalho.
- **Onda 3.** Apagar `load_explore_profiles.dart` obrigaria a mexer em `compare_securities.dart`, da Onda 1, que o usa. `LoadExploreProfiles` fica para o comparador, e só a lista deixa de chamá-lo. Apagá-lo é tarefa para depois das duas ondas. `marketReferenceAsset` mantém o nome, o retorno síncrono e os parâmetros atuais, e pode ganhar opcionais: `assets_page.dart` (Onda 5), `market_actions.dart` e `path_opener.dart` a chamam. O nome e a classe chegam do perfil que o Raio-X já carrega. `ScreenerSecurityEntity` e `ScreenerMetric` também ficam, pelo comparador.
- **Onda 4.** `portfolioExposureSlot(ownerId, waiting:)` é um bloco da grade, depois do desvio e antes da correlação. Conferido em 375, 1024, 1440 e 1920 px. A função é chamada em `build`: o bloco da leitura precisa viver no widget, e não nela.
- **Onda 5.** É a única em `security_raiox_pane*.dart`. A vacância do cabeçalho vem de `LoadTickerFundamentals`, e não da seção de FII, para não depender da Onda 2.
- `watchCvmFinancials` pode sair depois da Onda 1. `getCvmFinancials` ainda serve ao comparador.

### Podem correr juntas?

Sim, as cinco, a partir da `main` com a Onda 0. Nenhum arquivo do app está em duas linhas. Três cuidados:

- `security_raiox_lens_test.dart` é o único teste que duas ondas precisam mudar, em linhas diferentes. A 1 muda o título "Resultados (10 anos)". A 5 muda as duas asserções que hoje exigem a falta de EV/EBITDA e de Vacância. Cada uma ajusta só a sua e diz no PR.
- `tool/contracts/reference.json` só muda se surgir endereço novo ou se um consumidor mudar de arquivo. Só a Onda 3 pode precisar.
- As ondas 2 e 5 mostram a vacância do mesmo fundo por rotas diferentes. Quem entrar por último confere as duas na mesma tela.

### Diferenças entre o plano e a API

| Plano | API | Como ficou |
|---|---|---|
| Raio-X e colunas leem `/portfolio/fundamentals` | Essa rota ainda responde com o cálculo próprio e não traz `checks`. O valor da BRAPI, com divergente e retido, está em `/market/fundamentals/{ticker}` | As duas leituras existem. O Raio-X usa a do ativo. As colunas usam a da carteira, em um pedido só, e ficam sem a marca de divergente até a API a mandar |
| "Restrito" é um estado do indicador | O valor vem nulo, com `checks[chave].selected` igual a `withheld` | `TickerFundamentals.withheld(chave)` |
| Fundo de papel não tem imóveis | A API decide pela lista de imóveis: `no_properties` em `reasons`, qualquer que seja o tipo | `FiiInsight.hasNoProperties`. Não decidir por `segmentType` |
| Alocação com percentual por classe | `real_estate` vem sem valor e sem percentual, e as demais somam 100% sem ela | Os dois ficam nulos: a classe aparece como "—" |
| Vacância sempre com valor | Pode haver imóveis e nenhuma taxa | `vacancy` existe, com a taxa nula |
| Filtros de ações e FIIs | Há também `fundos-listados`, e cada mercado tem a própria lista de chaves | `ScreenerMarket.keys`. `SearchScreener` recusa chave de outro mercado antes do pedido |
| `404` com `reason` em toda leitura | O de `/market/fundamentals/{ticker}` vem sem corpo | Conta como `notAvailable` |

## Onda 1 · Resultados

Dono: `F/assets/presentation/widgets/cvm_financials_section.dart`, `F/assets/presentation/bloc/cvm_financials_bloc.dart`, `F/assets/domain/services/business_years.dart`, `F/explore_fire_tax/domain/usecases/compare_securities.dart`.

- Título da seção: "Resultados". `CntSegmentedTabs` com Anual e Trimestral; a escolha fica no estado do bloco, não na URL.
- Gráfico de barras de receita e lucro líquido por período, sem animação, em `RepaintBoundary`. Leitura no `Semantics`.
- As três tabelas atuais (DRE, balanço, caixa), 10 exercícios ou 12 trimestres. Cabeçalho da coluna com o período; a data de entrega aparece na ajuda da coluna.
- Indicadores: ROE, ROIC, Margem líquida, Margem EBITDA, Dívida líquida / EBITDA, Liquidez corrente, com a data de `ratios.asOf`.
- `CntPayoutBar` passa a aparecer: lucro por ação do exercício contra o provento por ação do mesmo ano.
- Banco e seguradora: ROIC e dívida líquida / EBITDA em "—", com o motivo vindo de `reasons`.
- `compare_securities.dart` aceita demonstrações com origem `brapi`, além de `dump` e `dadosdemercado_api`.
- A lista de documentos some quando vem vazia.

## Onda 2 · Raio-X de FII

Dono: arquivos novos `F/assets/presentation/widgets/fii_insight_section.dart` e `F/assets/presentation/bloc/fii_insight_bloc.dart`.

Blocos, nesta ordem:

| Bloco | Conteúdo |
|---|---|
| Indicadores | P/VP, DY (12m), Valor patrimonial por cota, Patrimônio, Cotistas |
| P/VP e DY | linha mensal de até 60 meses, com períodos 1 ano, 3 anos, 5 anos |
| Vacância | valor atual, média e a linha trimestral |
| Imóveis | tabela: nome, classe, área, vacância, inadimplência, peso na receita; 10 linhas e "Ver todos" em `showCntRightDrawer` |
| Alocação | barras horizontais por classe de ativo, com o percentual |

- Fundo de papel: o bloco Vacância e o bloco Imóveis não aparecem; a seção mostra só Indicadores, P/VP e DY e Alocação.
- Abaixo de 768 px, Imóveis e Alocação abrem recolhidos.
- A vacância do cabeçalho do Raio-X passa a vir daqui.
- **Conferência das duas leituras (31/12/2026).** `fundamentals/{ticker}` pode trazer a vacância **financeira** do relatório do gestor (`checks.vacancyPct.selected` diferente de `brapi`), e `fii/{ticker}` traz sempre a **física**, ponderada pela área. `FundValuation` decide: a financeira fica com o próprio nome; nos demais casos vale o número da seção. O DY que faltar na primeira vem da segunda, com a data de referência. A API ainda não publica o tipo da vacância: quando publicar, a dedução pela origem sai.

## Onda 3 · Buscador

Dono: `F/explore_fire_tax/presentation/pages/explore_page_screener.dart`, `explore_page_funds.dart`, `explore_page_catalog_field.dart`; `presentation/widgets/explore_screener.dart`, `explore_filters.dart`, `explore_asset_list.dart`; `presentation/bloc/explore_catalog_bloc.dart`; `domain/services/explore_listings.dart` (depois da Onda 1 de `brapi-fonte-principal`), `explore_catalog_service.dart`; `domain/usecases/load_explore_profiles.dart`; `F/assets/domain/entities/reference_securities.dart`; `F/assets/presentation/widgets/open_portfolio_position.dart`.

- Cada mudança de filtro, ordenação ou página vira um pedido a `/market/screener`, com espera de 400 ms depois da última tecla. Pedido anterior em andamento é cancelado.
- Filtros de ações: P/L máximo, P/VP máximo, DY mínimo, ROE mínimo, Margem líquida mínima, Dívida líquida / EBITDA máxima, EV/EBITDA máximo, Crescimento da receita mínimo, Valor de mercado mínimo. De FIIs: P/VP máximo, DY mínimo, Patrimônio mínimo, Cotistas mínimo, liquidez diária mínima.
- Ordenação por qualquer coluna, no servidor. Paginação conforme `list-pagination`.
- Colunas de FII: preço, P/VP, DY, último rendimento, liquidez. Vacância e cap rate saem da lista; a vacância fica no Raio-X.
- As listas deixam de pedir perfil. `load_explore_profiles.dart` fica: o comparador pede o perfil dos ativos escolhidos (52 semanas, LPA e VPA) e os alertas, a faixa de 52 semanas. Os indicadores do comparador vêm do buscador, como nas listas.
- `reference_securities.dart` sai, com `ExploreCatalogService.filter`. `marketReferenceAsset()` passa a montar o ativo fora da carteira a partir de `/market/profile/{ticker}`; sem resposta, o Raio-X abre com nome e classe do catálogo e os demais campos em "—".
- A distinção entre carregando e filtro sem resultado, que a spec já pede, continua.

## Onda 4 · Exposição real

Dono: `F/risk_cerrado/presentation/pages/risk_cerrado_page_exposure.dart` e os arquivos novos de bloco em `F/risk_cerrado/presentation/bloc/`.

- Título: "Exposição". Subtítulo com a cobertura: "Cobre 82% da carteira".
- Empresas: as 10 maiores, barra em dois tons (direto e por fundos), percentual à direita. Toque abre a lista de fundos de origem.
- Setores e países: barras horizontais.
- Rodapé: fundos sem composição e a data de referência de cada fundo.
- Só percentuais; nada a mascarar com os valores ocultos.
- Sem ETF nem fundo na carteira, o bloco mostra só as posições diretas e não fala em cobertura.

## Onda 5 · Indicadores

Dono: `F/assets/presentation/widgets/security_raiox_pane_business.dart`, `security_raiox_pane_checklist.dart`, `F/assets/presentation/widgets/assets_bench.dart` e as colunas de Meus ativos na visão Fundamentos.

- Uma chamada a `/api/v1/portfolio/fundamentals` por carga da carteira, guardada no bloco de Meus ativos.
- Raio-X: EV/EBITDA, ROIC e, para FII, Vacância deixam de receber `null` fixo.
- Meus ativos, visão Fundamentos: P/L, P/VP, DY (12m), ROE.
- Indicador marcado como divergente pela API: o valor aparece igual, e a ajuda diz que a conferência interna difere.
- Indicador restrito ou ausente: "—".

## Validação

`flutter analyze` sem avisos, `flutter test` 100% verde, `node tool/contracts/check.cjs`, `node tool/architecture/check.cjs`, `node tool/design/literals_check.cjs` (o inventário não cresce) e `openspec validate <mudança> --strict`. Em 30/12/2026 `openspec validate --all --strict` já falha em `origin/main` por specs alheias a esta mudança (`assets-and-custom-curves`, `auth-and-security`, `explore-fire-and-tax`, `entrada-paisagem`); não corrigir aqui. Cada onda conferida em 375, 1024 e 1440 px, nos dois temas.
