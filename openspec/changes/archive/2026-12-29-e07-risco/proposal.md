# E07 · Risco e Cerrado

Substituir o Cubit por BLoC. Isolar a edição das notas em memória e representar leitura, confirmação e falha com tipos explícitos. Preservar o cálculo, o aporte, as métricas, as metas por classe, a privacidade e o layout responsivo.

Reproduzir respostas fora de ordem. Conferir que o rascunho sobrevive à leitura e à confirmação, que a base da transação pertence à edição e que a troca de titular descarta a operação anterior. Usar dados sintéticos. Sem mudança do contrato HTTP, das regras ou do formato do documento.

## Entrega local · 27/12/2026

O [guia de arquitetura](../../../../docs/arquitetura-e-design.md#risco-e-cerrado) descreve os eventos e responsabilidades. Preservar a [especificação de Risco](../../../specs/risk-and-cerrado/spec.md). O titular, os campos e as permissões permanecem os mesmos.

| Prova | Resultado esperado |
|---|---|
| [Rascunho](../../../../test/features/risk_cerrado/domain/cerrado_draft_test.dart) | Isolar alterações, inclusive o retorno à nota anterior enquanto outra está em envio. A transação conserva os demais ativos e recusa conflito ou mais de 500 notas. |
| [Repositório](../../../../test/features/risk_cerrado/cerrado_repository_test.dart) | O retorno antigo não muda o cache. Uma conta vazia não ressuscita notas confirmadas. Testar perda de autorização inclusive durante a transação. |
| [BLoC](../../../../test/features/risk_cerrado/risk_cerrado_bloc_test.dart) | Controlar leituras invertidas, edição e duplo envio, conflito, fechamento, troca de conta, carteira incompleta e ticker ambíguo. |
| [Jornada](../../../../test/features/risk_cerrado/risk_journey_test.dart) | Editar antes da leitura, cancelar para a nota recebida, editar durante a gravação e trocar de titular antes do retorno. Conferir também temas e larguras de 390 e 1.440 px. |
| [Métricas](../../../../test/features/portfolio/revision_and_risk_controls_test.dart) e [aporte](../../../../test/features/risk_cerrado/domain/services/risk_cerrado_service_test.dart) | Manter zero distinto de amostra insuficiente, indicação de estimativa e distribuição do aporte em centavos. |

## Reprodução no app

```powershell
node tool/architecture/check.cjs
node tool/contracts/check.cjs
flutter analyze --no-pub
flutter test --no-pub test/features/risk_cerrado test/features/layout/news_selic_raiox_drawer_test.dart test/features/explore_fire_tax/risk_fire_ir_back_and_type_test.dart test/features/market_news/loading_layouts_test.dart test/features/portfolio/revision_and_risk_controls_test.dart test/features/target_precision_test.dart test/core/widgets/mobile_foundation_test.dart test/features/review_lists_market_insights_test.dart test/features/privacy/personal_figures_mask_test.dart test/features/portfolio/data_consistency_test.dart test/features/portfolio/domain/services/portfolio_health_shared_service_test.dart test/features/portfolio/presentation/widgets/overview_score_kpi_test.dart test/widgetbook/catalog_section_states_test.dart
flutter test --no-pub --exclude-tags integration
flutter test --no-pub --tags integration test/features/e01_contract_test.dart test/features/stage23_acceptance_test.dart
flutter build web --release --no-pub
```

Para repetir a segunda execução das integrações com os dados sintéticos produzidos pelo emulador, seguir o [procedimento de contratos](../../../../tool/contracts/README.md).
