# E07 · Explorar, FIRE e fiscal

Isolar catálogo, Radar de FIIs, perfis visíveis e comparação. Vincular as páginas ao filtro e ao cursor, limitar a seleção a quatro ativos, cancelar leituras substituídas e descartar respostas tardias. Preservar as fontes confiáveis de fundamentos, as praças homônimas e a distinção entre zero e ausência.

Conferir o simulador FIRE e a meta da carteira, confirmação de alertas e relatórios fiscais. Um conflito na conciliação fiscal deve limpar o relatório e repetir somente a leitura. Sem evolução de funcionalidade, alterações de contrato HTTP ou publicação.

## Entrega local em 27/12/2026

O [guia de arquitetura](../../../../docs/arquitetura-e-design.md#explorar-fire-e-fiscal) define os limites entre catálogo, perfis, comparação e transporte. O Comparador recebe a dependência de mercado pela DI e resolve a seleção mesmo quando a primeira página chega depois do atalho.

| Prova | Critério verificado |
|---|---|
| [Concorrência](../../../../test/features/explore_fire_tax/explore_concurrency_test.dart) | Quatro falhas reproduzidas no Cubit passaram nos BLoCs. Com o mesmo ticker, o ROE 9 atrasado não substitui o 22. O perfil de outro ativo é recusado. Retirar o ativo não altera o catálogo. Ao concluir A → B → A em ordem inversa vale a terceira seleção. |
| [Cancelamento no Dio](../../../../test/features/explore_fire_tax/explore_transport_test.dart) | Interromper perfil e CVM do Comparador mantém o catálogo ativo. O término remove o vínculo do transporte com a leitura. |
| [Página, fontes e alertas](../../../../test/features/explore_fire_tax/explore_loading_and_roe_filter_test.dart) | O Radar percorre 26 páginas com cursor e 12 no formato anterior. Há recuperação após erro. O atalho aguarda o catálogo. O formulário mantém PETR4 e 30,50 na falha e limpa após a confirmação. |
| [Premissas FIRE](../../../../test/features/explore_fire_tax/fire_assumptions_test.dart) e [progresso comum](../../../../test/features/explore_fire_tax/fire_progress_unification_test.dart) | O ajuste simulado não grava a meta confirmada. Visão Geral, Proventos e Simulador mostram 35,5% no mesmo cenário. |
| [Relatório fiscal](../../../../test/features/explore_fire_tax/tax_report_bloc_test.dart) | Ano, titular, geração, período e revisão delimitam a leitura. Erros 400, 409 e 413 na conciliação limpam o relatório. A sequência observada após nova tentativa é GET → POST → GET. |
| [Composição real](../../../../test/features/market_news/independent_market_loading_test.dart) | O injetor registra o catálogo e resolve o Comparador sem iniciar consulta de comparação na seleção vazia. |

## Reprodução local

```powershell
node tool/architecture/check.cjs
flutter analyze --no-pub
flutter test --no-pub test/features/explore_fire_tax test/features/explore_fire_tax_product_test.dart test/features/market_identity_test.dart test/features/tax_workspace_test.dart test/features/tax_copy_test.dart test/features/tax_supplement_test.dart test/features/assets/cvm_financials_race_test.dart test/widgetbook/explore_pilot_test.dart test/features/portfolio_assets_dividends_depth_test.dart test/features/market_news/independent_market_loading_test.dart test/features/auth/session_alerts_test.dart test/features/market_news/domain/services/technical_and_alerts_test.dart test/features/assets/asset_order_journey_test.dart test/features/assets/security_profile_bloc_test.dart
flutter test --no-pub --exclude-tags integration
flutter test --no-pub --tags integration test/features/e01_contract_test.dart test/features/stage23_acceptance_test.dart
flutter build web --no-pub --release
```
