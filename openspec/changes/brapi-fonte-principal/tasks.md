# Tarefas: BRAPI como fonte principal da B3 (app)

Ler `proposal.md` desta pasta e `estudo.md` da mudança de mesmo nome em `comprei-no-topo-api`. As tarefas da API estão lá. Cada onda é um PR.

Aceite comum: `flutter analyze` sem avisos, `flutter test` 100% verde, `node tool/contracts/check.cjs`, `node tool/architecture/check.cjs`, `node tool/design/literals_check.cjs` e `openspec validate brapi-fonte-principal --strict`.

Antes de qualquer tela: `git fetch origin` e conferir a distância até `origin/main`.

## 0. Onda 0 · Contrato da fundação (com a Onda 0 da API)

- [ ] 0.1 `openspec/contracts/openapi.yaml`: campos de consumo da BRAPI em `GET /api/v1/admin/system/status`; captura e SHA-256 em `tool/contracts`.

## 1. Onda 1 · Classe do catálogo (depois de 1A e 1C da API)

- [ ] 1.1 Teste: item do catálogo com `assetClass` de ETF, BDR e cripto vira a classe certa.
- [ ] 1.2 `lib/features/explore_fire_tax/domain/services/explore_listings.dart`: `_parseAssetClass` lê `assetClass` do item; a moeda só decide quando a classe vier vazia.
- [ ] 1.3 `openapi.yaml`: descrição de `/quotes`, `/candles`, `/search`, `/catalog` e `/events` com a ordem nova das fontes.
- [ ] 1.4 Conferir no app publicado, com um ativo de teste: Mercado em 1D, 5D e 1M com velas; Raio-X com 5 anos; cotação com hora.
- [ ] 1.5 Aceite comum.

## 1F. Onda 1F · Classe Fundos Listados (um PR, depois do PR 96 da API publicado)

Decisão do titular em 30/12/2026: FI-Infra, Fiagro, FIP e FIDC negociados em bolsa têm classe própria, `Fundos Listados`. Eles não são `Previdência / Outros`, que no app significa produto sem cotação, de curva própria. FII continua `FIIs` e ETF continua `ETFs`.

Esta onda mexe em `portfolio_enums.dart`, usado em todo o app. Ela roda sozinha: nenhuma outra sessão do app em paralelo.

- [x] 1F.1 Contrato: `openspec/contracts/firestore-contract.json`, `enums.AssetClass` ganha `"Fundos Listados"` depois de `"ETFs"`; versão `1.6.0`. `openapi.yaml`: descrição de `assetClass` no catálogo, na busca e no perfil cita o valor novo. Captura e SHA-256 em `tool/contracts`. A classe é texto livre na captura da API, que não muda: só os três SHA-256 de `reference.json` foram refeitos.
- [x] 1F.2 Teste e código de `AssetClass.fundosListados('Fundos Listados')` em `lib/features/portfolio/domain/entities/portfolio_enums.dart`. `fromContract` aceita também `fundo listado`, `fi-infra`, `fi-agro`, `fiagro`, `fip` e `fidc`. Valor desconhecido continua caindo em `acoesBr`.
- [x] 1F.3 Todo `switch` sobre `AssetClass` e toda lista de classes ganha o caso novo. Regra: o que vale para `fiis` na precificação e na exibição vale para `fundosListados` (ativo listado, cotado em bolsa, com proventos), e nada do que é exclusivo de `previdenciaOutros` vale. Pontos conhecidos: `asset_display_profile_entity.dart` (perfil igual ao de FII sem vacância, imóveis e FFO), `portfolio_snapshot.dart` (peso-alvo padrão `0`), `position_insights.dart`, `explore_listings.dart` (filtro próprio e `_parseAssetClass`), `risk_cerrado_page_exposure.dart` (rótulo curto `F. List.`), `quick_composer_sheet_standard.dart` (opção no registro) e as histórias do Widgetbook. `flutter analyze` aponta os `switch` que faltarem.
- [x] 1F.4 Cor e traço da classe no tema (`lib/core/theme`), junto das demais classes, com contraste AA nos dois temas e distinta de `FIIs` e `ETFs`. Regenerar `design-tokens.json` com `flutter test tool/design/publish_tokens.dart`; nunca editar à mão.
- [x] 1F.5 Imposto: a classe nova segue a regra de `fiis` em `explore_fire_tax` até o titular decidir a regra por tipo (FI-Infra é isento para pessoa física; Fiagro, FIP e FIDC têm regras próprias). Teste que fixa esse comportamento e um `// TODO` com o nome desta tarefa. Não inventar alíquota.
- [x] 1F.6 Posições já gravadas não são migradas. Um ativo da carteira gravado como `FIIs` continua `FIIs` até o titular editar a classe no Raio-X. Teste: a leitura de um documento antigo não muda de classe.
- [ ] 1F.7 Aceite comum. Conferir no app publicado, com um FI-Infra de teste: aparece em Explorar no filtro Fundos Listados, com preço, e o registro aceita a classe.

## 2. Onda 2 · Índices, pendência e Tesouro (depois da Onda 2 da API)

- [ ] 2.1 Contrato: `IDIV` e `SMLL` em `/benchmarks`, `provenance = brapi` em `/treasury`, `divergences` e `source_divergence`.
- [ ] 2.2 Testes e código: `BenchmarkSeriesKey` em `lib/core/widgets/cnt_analytical_charts.dart` ganha IDIV e SMLL, com cor de `CntChartTheme` e rótulo de `CntTerm`.
- [ ] 2.3 `lib/core/copy/return_reasons.dart`: texto de `source_divergence`, seco e descontraído.
- [ ] 2.4 `lib/features/market_news/presentation/widgets/treasury_flow_tab.dart`: lista vazia com o motivo da API; sai o estado "Dados ilustrativos" do Tesouro.
- [ ] 2.5 Aceite comum.
