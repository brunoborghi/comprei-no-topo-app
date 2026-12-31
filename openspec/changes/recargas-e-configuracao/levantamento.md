# Levantamento de 31/12/2026 (app)

Leitura de código. O inventário foi feito em `a2194cd5` e os fatos das seções 1 e 4 foram conferidos em `origin/main` (`89879bba`). As demais linhas podem ter andado: confirme antes de editar. Nada foi medido em execução. Os números são requisições do app à API, não à BRAPI.

Abreviações: `MN` = `lib/features/market_news`, `PF` = `lib/features/portfolio`, `EX` = `lib/features/explore_fire_tax`.

## 1. Temporizadores

Regra comum em `lib/core/widgets/visible_refresh.dart`: só recarrega com o app em primeiro plano, `TickerMode` ligado, sem cobertura do shell e com a rota atual. Na volta, os intervalos perdidos viram uma recarga só.

| Temporizador | Intervalo | Onde | Pedido | Para fora do pregão |
|---|---|---|---|---|
| `PortfolioQuotePulse` | 15 s | `lib/shared/portfolio/portfolio_quote_pulse.dart:14` | `GET /api/market/quotes` | não |
| Gráfico do Mercado | 15 s; opção 15 ou 30 s | `MN/presentation/pages/live_market_page.dart`, `live_market_page_panels.dart`, `live_market_page_toolbar.dart` | `GET /api/market/candles` | não |
| Cartões de `BrazilMarketStrip` | os mesmos 15 ou 30 s | `MN/presentation/widgets/brazil_market_strip.dart`, `live_market_page_layout.dart` | 1 `candles` (`5d`/`15m`) por cartão visível | não |

O pulso roda na Visão geral (`PF/presentation/pages/portfolio_overview_page.dart`) e no Mercado. `MN/domain/services/quote_session.dart` só rotula a tela: B3 10h–17h em UTC-3, EUA 9h30–16h em UTC-5 fixo, sem feriado. Símbolo que começa com `^` cai no horário dos EUA, inclusive `^BVSP`.

## 2. Cotações

- `PF/presentation/bloc/portfolio_quotes.dart:22-28`: tickers listados mais `^BVSP`, `USDBRL=X`, `^GSPC`, `IFIX.SA`, em lotes de 25, um depois do outro.
- `MN/data/datasources/market_remote_datasource.dart`: o datasource divide acima de 35.
- A faixa de índices (`MN/presentation/bloc/market_indices_bloc.dart`) pede os mesmos quatro índices mais `BTC-USD`, ao abrir o Mercado, no botão e ao mudar a seleção.
- `market_indices_bloc.dart:28-95`: `fallbackPrice` e `fallbackChangePct` fixos por índice (131420 e 0,84; 5982,40 e 0,42; 5,72 e -0,31; 3348,10 e 0,19; 96450 e 2,15).

## 3. Cargas ao abrir tela

| Tela | Pedidos | Onde |
|---|---|---|
| Visão geral | `macro` e `news`, uma vez por vida do bloc; `benchmarks`; `wealth-daily` | `market_indices_and_news_row.dart`, `market_overview_bloc.dart` |
| Mercado | `candles` do símbolo, índices, cartões, cotações | `live_market_page.dart` |
| Panorama | notícias, agenda e Focus; e `MarketSeriesRequested.all()` (macro, Tesouro, fluxo), seja qual for a aba | `MN/presentation/pages/news_focus_page.dart:56-76` |
| Proventos e Extrato | `events` de `5y`, lotes de 12, até 60 tickers, um bloc para cada tela | `dividends_ledger_bloc.dart`, `load_dividend_events.dart` |
| Explorar | `catalog` (60) e 1 `profile` por linha visível sem fundamentos, 4 em paralelo | `EX/domain/usecases/load_explore_profiles.dart` |
| Raio-X | `profile`, `candles` `5y`/`1d`, `financials`, a cada abertura | `security_profile_bloc.dart`, `purchase_reading_cubit.dart`, `cvm_financials_section.dart` |
| Travessia | 1 `candles` `5y`/`1d` por ticker comprado, até 40, 3 em paralelo | `load_journey_candles.dart` |

`news` e `calendar` paginam sozinhos, 50 e 100 por página, em laço de até 100 páginas (`MN/data/repositories/live_market_repository_impl.dart`).

Web estreita: `lib/core/widgets/cnt_web_refresh.dart` recarrega a página inteira, e toda a entrada se repete.

## 4. Guarda e pedidos em voo

- Nenhuma guarda com prazo para dado de mercado. Só logos (memória, sem prazo), `wealth-daily` e velas da Travessia ficam na sessão.
- `MN/data/datasources/market_reads.dart`: compartilha só pedidos em voo, por sessão e URL. Cobre `quotes`, busca, Tesouro, fluxo, `candles` e `macro`. Não cobre `catalog`, `profile`, `events`, `financials`, `news` e `calendar`.

## 5. Administração e configuração

- Sem configuração remota. Só `--dart-define` (`lib/core/config/env_config.dart`).
- `/admin`: `lib/features/admin/presentation/pages/admin_panel_page.dart` (134 linhas), com o cartão de estado da API. Acesso em `lib/app/admin_panel.dart`.

## 6. Valores fixos que viram configuração

| Valor | Onde |
|---|---|
| Faixa padrão `^BVSP`, `^GSPC`, `USDBRL=X`, `IFIX.SA`, `BTC-USD` | `MN/domain/repositories/macro_strip_preferences.dart`, repetida em `live_market_macro_strip.dart` e `market_indices_bloc.dart` |
| "Destaques" (4 símbolos) | `MN/presentation/bloc/brazil_reference.dart` |
| Alertas: 100 | `live_market_repository_impl.dart` |
| CDI 11,25 e IPCA 4,50 | `PF/domain/entities/yield_curve_config.dart:9-10`, `PF/data/models/portfolio_asset_model.dart:395`, `portfolio_transaction_model.dart:95` |
| Texto "CDI (13,15%) e IPCA (4,50%)" | `lib/features/assets/presentation/widgets/custom_products_overlay.dart:339` |
| Meta FIRE: R$ 8.000, retirada 4% | `PF/domain/entities/fire_goal.dart` |
| Simulador: aporte 3.000, retorno real 6,5% | `EX/.../fire_simulator_cubit.dart` |
| Graham 22,5 e DY desejado 6% | `security_valuation_service.dart`, `security_profile_bloc.dart` |
