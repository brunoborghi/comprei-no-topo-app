# Proposta: BRAPI como fonte principal da B3 (app)

## Por quê

A API passa a usar a BRAPI Pro como primeira fonte de cotação, velas, proventos, catálogo e perfil dos ativos da B3. O estudo, a ordem das fontes e as decisões do titular estão na mudança de mesmo nome em `comprei-no-topo-api`, em `estudo.md`.

A troca é feita atrás do contrato: rotas e campos de `/api/market/*` e `/api/v1/portfolio/*` não mudam nas primeiras ondas, e o enum `source` já tem `brapi`. O app tem pouco a fazer, e o que tem a fazer é parar de adivinhar o que a API passa a informar.

## O que muda

- O contrato (`openapi.yaml` e a captura) acompanha cada onda da API.
- A classe do ativo em Explorar vem do catálogo. Hoje ETF e BDR viram "Ações BR" e cripto vira "Previdência / Outros" (`ExploreListings._parseAssetClass`).
- A comparação de retorno ganha IDIV e SMLL.
- A pendência nova `source_divergence` ganha texto.
- A aba Tesouro mostra vazio com motivo quando não há fonte, em vez de valores ilustrativos.

## O que não muda

- Nenhuma tela muda de desenho.
- A regra de reprecificação por cotação (`PortfolioQuotes.apply`) e o selo de atualização.
- A chave da BRAPI continua só no backend.
- Fontes de EUA, cripto e índices de fora.

## Dependências

- Onda 1 do app depende das ondas 1A e 1C da API publicadas. Onda 2 do app depende da Onda 2 da API.

## Riscos

- **Vela do dia em passos.** A BRAPI atualiza a cada 5 minutos; a vela do dia anda menos vezes que com o Yahoo. Decisão do titular em 30/12/2026: uma fonte só para gráfico e saldo.
- **Barras de 1 minuto só dos últimos 7 dias.** Os intervalos do Mercado já cabem nisso (1D em 5 min, 5D em 15 min, 1M em 1 h).
