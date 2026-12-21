# Spec Delta

## ADDED Requirements

### Requirement: Atualização automática de cotações ao vivo e exibição de rentabilidade acumulada
O aplicativo Flutter MUST disparar automaticamente a busca de cotações ao vivo (`PortfolioLiveQuotesRequested`) ao carregar uma carteira com ativos listados, calcular `personalReturnPct` na desserialização do snapshot da API e exibir a rentabilidade acumulada real em cada linha de ativo (não `0,00%` congelado). A API `.NET 10` MUST aplicar cotações ao vivo de mercado aos ativos listados durante `POST /api/v1/portfolio/reconcile`.

#### Scenario: Carregamento inicial da carteira com ações, FIIs, BDRs, Stocks e Cripto
- **GIVEN** uma carteira carregada via `GET /api/v1/portfolio` contendo ativos listados (ex.: `B3SA3`, `VGIP11`, `ROXO34`, `BTC`)
- **WHEN** `PortfolioBloc` recebe o snapshot inicial
- **THEN** o `PortfolioBloc` dispara automaticamente a atualização de cotações ao vivo filtrando ativos não-listados, atualiza `currentPrice`, `balanceBrl` e `personalReturnPct` e exibe a rentabilidade real em cada linha de ativo

### Requirement: Classes de ativo dedicadas para `BDRs` e `Cripto` com conversão cambial
O aplicativo Flutter MUST separar `BDRs` (`AssetClass.bdrs`) de `Ações BR` e `Cripto` (`AssetClass.cripto`) de `Previdência / Outros`, exibindo grupos distintos na carteira e calculando a rentabilidade de `Cripto` em `BRL` (convertendo cotações em `USD` pela taxa `USDBRL=X` quando o ativo estiver cadastrado em `BRL`).

#### Scenario: Classificação e cotação de `ROXO34` (BDR) e `BTC` (Cripto em BRL)
- **GIVEN** uma carteira contendo `ROXO34` (`classe_ativo = BDRs`) e `BTC` (`classe_ativo = Cripto`, `moeda = BRL`, `investedBrl = 101.11`)
- **WHEN** a carteira é carregada e atualizada com cotação ao vivo de `BTC` (`USD`) e `USDBRL=X`
- **THEN** `ROXO34` aparece no grupo `BDRs`, `BTC` aparece no grupo `Cripto` e o `balanceBrl` de `BTC` é calculado em reais refletindo sua rentabilidade real (não `0,00%`)

### Requirement: Edição de curva de juros e saldo atual para Previdência e Renda Fixa
O aplicativo Flutter MUST disponibilizar no Raio-X de ativos de `Previdência / Outros`, `Renda Fixa` e `Tesouro` uma ação para configurar a curva de juros anual (`% CDI`, `IPCA +`, `Prefixado`, `CDI +`) ou o saldo manual atual, persistindo via `PUT /api/v1/portfolio/assets/{ticker}/valuation` e recalculando a consolidação imediatamente.

#### Scenario: Configuração de curva anual ou saldo atual em `PREV-IFM-B3`
- **GIVEN** o ativo `PREV-IFM-B3` (`Previdência / Outros`) selecionado no Raio-X
- **WHEN** o usuário configura uma curva anual (ex.: `Prefixado 12% a.a.` ou `100% CDI`) ou informa o saldo atual (`R$ 82.058,66`) e salva
- **THEN** o aplicativo envia `PUT /api/v1/portfolio/assets/PREV-IFM-B3/valuation`, a API persiste e reconsolida o ativo com a curva/saldo configurado e atualiza a carteira na tela

### Requirement: Exibição de logos oficiais dos ativos no Mercado ao Vivo
A tela `Mercado ao Vivo` MUST exibir o componente `CntAssetLogo` ao lado do ticker no cabeçalho do ativo selecionado e nos cartões/lista de ativos monitorados.

#### Scenario: Visualização de ativo no Mercado ao Vivo
- **GIVEN** o usuário na tela `Mercado ao Vivo` com um ativo selecionado (ex.: `PETR4` ou `AAPL`)
- **WHEN** a interface renderiza o cabeçalho e a lista de ativos
- **THEN** o `CntAssetLogo` correspondente ao ticker é exibido com fallback elegante quando o logo não estiver disponível
