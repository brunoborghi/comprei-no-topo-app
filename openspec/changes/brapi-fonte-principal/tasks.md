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

## 2. Onda 2 · Índices, pendência e Tesouro (depois da Onda 2 da API)

- [ ] 2.1 Contrato: `IDIV` e `SMLL` em `/benchmarks`, `provenance = brapi` em `/treasury`, `divergences` e `source_divergence`.
- [ ] 2.2 Testes e código: `BenchmarkSeriesKey` em `lib/core/widgets/cnt_analytical_charts.dart` ganha IDIV e SMLL, com cor de `CntChartTheme` e rótulo de `CntTerm`.
- [ ] 2.3 `lib/core/copy/return_reasons.dart`: texto de `source_divergence`, seco e descontraído.
- [ ] 2.4 `lib/features/market_news/presentation/widgets/treasury_flow_tab.dart`: lista vazia com o motivo da API; sai o estado "Dados ilustrativos" do Tesouro.
- [ ] 2.5 Aceite comum.
