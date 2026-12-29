# E07 · Mercado e notícias

Separar a seleção do gráfico das cotações de índices, preservar a integração TradingView e manter a seleção da faixa no dispositivo. Isolar as consultas de macro, Tesouro e fluxo com falhas por série e período. Preservar a independência do feed, do Focus, do calendário e dos alertas por titular.

Validar preço vencido na tela, busca substituída ou encerrada, descarte após saída e ausência de novas chamadas automáticas. Manter o contrato HTTP e os intervalos da E05. Sem alteração de produção.

## Entrega local em 27/12/2026

O [guia de arquitetura](../../../../docs/arquitetura-e-design.md#mercado-e-notícias) descreve o ciclo de vida de cada leitura. A seleção do gráfico, os índices, as referências, as séries e as notícias têm responsáveis distintos. A propriedade da assinatura dos alertas continua vinculada à sessão.

| Testes | Aceite |
|---|---|
| [Séries](../../../../test/features/market_news/independent_market_loading_test.dart) | O Tesouro responde antes da macro. Trocar para 12 meses recusa o retorno de 30 dias. Repetir o Tesouro uma vez deixa a falha de macro identificada e não duplica o pedido. |
| [Transporte](../../../../test/features/market_news/market_concurrency_test.dart) | Verificar os tokens de cancelamento no Dio ao limpar, ocultar, substituir e fechar. Manter uma leitura compartilhada somente enquanto houver consumidor da mesma geração. Liberar cada leitor, inclusive em rede lenta. |
| [Gráfico](../../../../test/features/market_news/presentation/bloc/live_market_bloc_test.dart) | Recusar PETR4 no pedido de VALE3, ignorar um intervalo atrasado e manter desenho, eventos e payload do TradingView. Gravar escolhas de índices em ordem. |
| [Validade](../../../../test/features/market_news/quote_validity_test.dart) e [tela](../../../../test/features/market_news/live_market_start_and_mobile_chart_test.dart) | Distinguir fechamento, vencimento e ausência de confirmação. Sinalizar o vencimento mesmo com a tela aberta. Uma cotação antiga da carteira não esconde a série confirmada. Fechar a página com a busca pendente. |
| [Notícias](../../../../test/features/market_news_focus_treasury_calendar_test.dart), [painel](../../../../test/features/market_news/market_overview_test.dart) e [alertas](../../../../test/features/auth/session_alerts_test.dart) | Preservar os filtros, impedir retorno da carteira descartada e encerrar a inscrição do titular anterior. |
| [Atividade](../../../../test/features/market_news/refresh_activity_test.dart) | Manter os limites anteriores de consultas. A opção de HTTP local exercita a mesma sequência em mercado aberto e fechado. |

## Contrato

O inventário de clientes passou a localizar `GET /api/market/macro` em `market_reads.dart`. Conferir [rotas](../2026-12-29-stage-2-01-contracts/contratos.csv) e [referência](../../../../tool/contracts/reference.json). O comparador preserva as rotas, políticas e schemas. A geração ampliada do inventário de campos inclui também `portfolioRevision.ledgerDaysV1`, já descrito na [E06](../../../../tool/contracts/README.md). A revisão deste recorte abrange apenas o chamador de macro.

## Reprodução local

```powershell
node tool/architecture/check.cjs
node tool/contracts/check.cjs
flutter analyze --no-pub
flutter test --no-pub test/features/market_news test/app/market_bloc_scope_test.dart test/core/network/auth_and_market_reconciliation_test.dart test/features/auth/session_alerts_test.dart test/features/market_quote_strip_test.dart test/features/market_news_focus_treasury_calendar_test.dart test/features/market_freshness_test.dart test/features/market_identity_test.dart test/features/layout/news_selic_raiox_drawer_test.dart test/features/layout/kpi_list_alignment_test.dart test/features/review_lists_market_insights_test.dart test/features/format/pt_br_portfolio_format_test.dart test/features/ux_phase_1_surfaces_test.dart test/features/ux_phase_1_command_transfer_test.dart test/features/feed_window_test.dart test/features/portfolio/data_consistency_test.dart test/features/portfolio/presentation/bloc/portfolio_bloc_test.dart test/features/portfolio/presentation/widgets/portfolio_quote_pulse_test.dart test/features/assets/asset_order_journey_test.dart test/features/explore_fire_tax/explore_transport_test.dart test/features/explore_fire_tax/explore_concurrency_test.dart
flutter test --no-pub --dart-define=E06_LOOPBACK=true test/features/market_news/refresh_activity_test.dart
flutter test --no-pub --exclude-tags integration
flutter test --no-pub --tags integration test/features/e01_contract_test.dart test/features/stage23_acceptance_test.dart
flutter build web --release --no-pub
```
