# Tarefas: BRAPI como fonte principal da B3 (app)

Ler `proposal.md` desta pasta e `estudo.md` da mudança de mesmo nome em `comprei-no-topo-api`. As tarefas da API estão lá. Cada onda é um PR.

Aceite comum: `flutter analyze` sem avisos, `flutter test` 100% verde, `node tool/contracts/check.cjs`, `node tool/architecture/check.cjs`, `node tool/design/literals_check.cjs` e `openspec validate brapi-fonte-principal --strict`.

Antes de qualquer tela: `git fetch origin` e conferir a distância até `origin/main`.

## 0. Onda 0 · Contrato da fundação (com a Onda 0 da API)

- [x] 0.1 `openspec/contracts/openapi.yaml`: campos de consumo da BRAPI em `GET /api/v1/admin/system/status`; captura e SHA-256 em `tool/contracts`.

## 1. Onda 1 · Classe do catálogo (depois de 1A e 1C da API)

- [x] 1.1 Teste: item do catálogo com `assetClass` de ETF, BDR e cripto vira a classe certa.
- [x] 1.2 `lib/features/explore_fire_tax/domain/services/explore_listings.dart`: `_parseAssetClass` lê `assetClass` do item; a moeda só decide quando a classe vier vazia.
- [ ] 1.3 `openapi.yaml`: descrição de `/quotes`, `/candles`, `/search`, `/catalog` e `/events` com a ordem nova das fontes. Feito em `/quotes`, `/candles`, `/search`, `/catalog` e `/profile`. Falta `/events`: a onda 1B da API já entrou, e a descrição pode mudar.
- [ ] 1.4 Conferir no app publicado, com um ativo de teste: Mercado em 1D, 5D e 1M com velas; Raio-X com 5 anos; cotação com hora.
- [x] 1.5 Aceite comum.

## 1F. Onda 1F · Classe Fundos Listados (um PR, depois do PR 96 da API publicado)

Decisão do titular em 30/12/2026: FI-Infra, Fiagro, FIP e FIDC negociados em bolsa têm classe própria, `Fundos Listados`. Eles não são `Previdência / Outros`, que no app significa produto sem cotação, de curva própria. FII continua `FIIs` e ETF continua `ETFs`.

Esta onda mexe em `portfolio_enums.dart`, usado em todo o app. Ela roda sozinha: nenhuma outra sessão do app em paralelo.

- [x] 1F.1 Contrato: `openspec/contracts/firestore-contract.json`, `enums.AssetClass` ganha `"Fundos Listados"` depois de `"ETFs"`; versão `1.6.0`. `openapi.yaml`: descrição de `assetClass` no catálogo, na busca e no perfil cita o valor novo. Captura e SHA-256 em `tool/contracts`. A classe é texto livre na captura da API, que não muda: só os três SHA-256 de `reference.json` foram refeitos.
- [x] 1F.2 Teste e código de `AssetClass.fundosListados('Fundos Listados')` em `lib/features/portfolio/domain/entities/portfolio_enums.dart`. `fromContract` aceita também `fundo listado`, `fi-infra`, `fi-agro`, `fiagro`, `fip` e `fidc`. Valor desconhecido continua caindo em `acoesBr`.
- [x] 1F.3 Todo `switch` sobre `AssetClass` e toda lista de classes ganha o caso novo. Regra: o que vale para `fiis` na precificação e na exibição vale para `fundosListados` (ativo listado, cotado em bolsa, com proventos), e nada do que é exclusivo de `previdenciaOutros` vale. Pontos conhecidos: `asset_display_profile_entity.dart` (perfil igual ao de FII sem vacância, imóveis e FFO), `portfolio_snapshot.dart` (peso-alvo padrão `0`), `position_insights.dart`, `explore_listings.dart` (filtro próprio e `_parseAssetClass`), `risk_cerrado_page_exposure.dart` (rótulo curto `F. List.`), `quick_composer_sheet_standard.dart` (opção no registro) e as histórias do Widgetbook. `flutter analyze` aponta os `switch` que faltarem.
- [x] 1F.4 Cor e traço da classe no tema (`lib/core/theme`), junto das demais classes, com contraste AA nos dois temas e distinta de `FIIs` e `ETFs`. Regenerar `design-tokens.json` com `flutter test tool/design/publish_tokens.dart`; nunca editar à mão.
- [x] 1F.5 Imposto: nenhuma regra no app. A apuração vem da API (onda 1T de `comprei-no-topo-api`). Conferir que as telas de imposto exibem uma linha de `Fundos Listados` com ganho isento e uma marcada a conferir sem quebrar, com teste de widget sobre resposta de exemplo.
- [x] 1F.6 Posições já gravadas não são migradas. Um ativo da carteira gravado como `FIIs` continua `FIIs` até o titular editar a classe no Raio-X. Teste: a leitura de um documento antigo não muda de classe.
- [x] 1F.7 Aceite comum. Conferir no app publicado, com um FI-Infra de teste: aparece em Explorar no filtro Fundos Listados, com preço, e o registro aceita a classe. Conferido em 30/12/2026 com um FI-Infra: filtro com preço, registro com a classe já escolhida e compra de teste que manteve a classe após recarregar (apagada em seguida). A gravação descartou proventos recentes até "Recalcular carteira"; a correção é da API.

## 1G. Onda 1G · Imposto dos Fundos Listados na tela (um PR, depois da onda 1T da API)

A API apura e o app exibe: nenhum valor é calculado, somado ou deduzido aqui. Formato e significado dos campos: `design.md` da mudança de mesmo nome em `comprei-no-topo-api`, seção "Onda 1T".

- [x] 1G.1 Contrato: `openapi.yaml` descreve `assessment.periods[].listedFunds` e `assessment.classNotices`. SHA-256 em `tool/contracts/reference.json`. A captura da API não mostra o relatório de imposto e não muda.
- [x] 1G.2 Teste e código do modelo: campo ausente vale lista vazia, `mode` desconhecido vira "a conferir" e campo de outro tipo recusa o relatório, como os demais.
- [x] 1G.3 Teste e código das linhas em `tax_balance.dart`: rótulo "Fundos Listados", `fi_infra` com ganho isento e sem imposto, `review` marcada "A conferir", sem imposto e sem zero no lugar. Dinheiro coberto com valores ocultos.
- [x] 1G.4 Teste: mês com total nulo mostra "A conferir" no total, no selo do mês e na guia.
- [x] 1G.5 Teste e código dos avisos de classe, com o texto da API e o caminho para o Raio-X do ativo.
- [x] 1G.6 Aceite comum. No Windows, 90 imagens de referência diferem por poucos pixels também na `main`; vale o resultado do CI.
- [x] 1G.7 Teste e código do PDF em `tax_document.dart` (PR próprio): ficha "Fundos Listados por mês" com vendas, custo, despesas, resultado, ganho isento e imposto; venda sem regra com "A conferir", nunca zero; ganho isento de FI-Infra também na ficha de rendimentos isentos, em tabela separada da de ações e sem soma. O teste lê o texto do PDF gerado.

## 2. Onda 2 · Índices, pendência e Tesouro (depois da Onda 2 da API)

- [x] 2.1 Contrato: `IDIV` e `SMLL` em `/benchmarks`, `provenance = brapi` em `/treasury`, `divergences` e `source_divergence`. Na mesma passada, `closes/compare` e o que faltava da onda 5B (`identity`, `checks`, valores novos de `issues` e `source`).
- [x] 2.2 Testes e código: `BenchmarkSeriesKey` em `lib/core/widgets/cnt_analytical_charts.dart` ganha IDIV e SMLL, com cor de `CntChartTheme` e rótulo de `CntTerm`.
- [x] 2.3 `lib/core/copy/return_reasons.dart`: texto de `source_divergence`, seco e descontraído. O aviso chega em `sourceNotices` de `GET /portfolio` e aparece em Pendências, entre as atualizações automáticas.
- [x] 2.4 `lib/features/market_news/presentation/widgets/treasury_flow_tab.dart`: lista vazia com o motivo da API; sai o estado "Dados ilustrativos" do Tesouro.
- [x] 2.5 Aceite comum. Falta ver com a API publicada: retornos de IDIV e SMLL, um aviso de divergência e o Tesouro pela reserva.
