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
  - `F/assets/presentation/widgets/security_raiox_pane_body.dart`: ponto para a seção de FII, logo depois dos indicadores, só quando a classe é FII.
  - `F/risk_cerrado/presentation/pages/risk_cerrado_page_layout.dart`: ponto para o bloco de exposição real, ao lado da concentração.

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

## Onda 3 · Buscador

Dono: `F/explore_fire_tax/presentation/pages/explore_page_screener.dart`, `explore_page_funds.dart`, `explore_page_catalog_field.dart`; `presentation/widgets/explore_screener.dart`, `explore_filters.dart`, `explore_asset_list.dart`; `presentation/bloc/explore_catalog_bloc.dart`; `domain/services/explore_listings.dart` (depois da Onda 1 de `brapi-fonte-principal`), `explore_catalog_service.dart`; `domain/usecases/load_explore_profiles.dart`; `F/assets/domain/entities/reference_securities.dart`; `F/assets/presentation/widgets/open_portfolio_position.dart`.

- Cada mudança de filtro, ordenação ou página vira um pedido a `/market/screener`, com espera de 400 ms depois da última tecla. Pedido anterior em andamento é cancelado.
- Filtros de ações: P/L máximo, P/VP máximo, DY mínimo, ROE mínimo, Margem líquida mínima, Dívida líquida / EBITDA máxima, EV/EBITDA máximo, Crescimento da receita mínimo, Valor de mercado mínimo. De FIIs: P/VP máximo, DY mínimo, Patrimônio mínimo, Cotistas mínimo, liquidez diária mínima.
- Ordenação por qualquer coluna, no servidor. Paginação conforme `list-pagination`.
- Colunas de FII: preço, P/VP, DY, último rendimento, liquidez. Vacância e cap rate saem da lista; a vacância fica no Raio-X.
- `load_explore_profiles.dart` sai. O comparador continua pedindo o perfil dos ativos escolhidos, um por um.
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
