# Proposal

## Why

A auditoria arquitetural do app Flutter (`comprei-no-topo-app`) identificou os dois últimos vazamentos de fronteira Clean Architecture (`CvmFinancialsCubit` e `MarketIntelligenceCubit` importando diretamente `data/datasources/`), ausência de um teste automatizado que impeça novas violações de camada no CI e arquivos de apresentação monolíticos (`dados_de_mercado_widgets.dart` com 970 linhas e `explore_page.dart` com 1.971 linhas).

## What Changes

- **Zero vazamento de Clean Architecture (`presentation/` → `domain/` apenas)**:
  - Criar interface `MarketIntelligenceRepository` em `lib/features/market_news/domain/repositories/` e implementação `MarketIntelligenceRepositoryImpl` em `lib/features/market_news/data/repositories/`.
  - Refatorar `CvmFinancialsCubit` e `MarketIntelligenceCubit` para dependerem exclusivamente de `MarketIntelligenceRepository`, registrando o repositório no DI (`lib/core/di/injection.config.dart`).
- **Architectural Guard Test no CI**:
  - Adicionar `test/core/architecture/clean_architecture_guard_test.dart` validando automaticamente em todo `flutter test` / PR que `domain/` não importa Flutter/Firebase/Dio/`data/`/`presentation/` e que `presentation/` não importa `/data/`, `cloud_firestore` ou `firebase_auth`.
- **Modularização cirúrgica de God-Widgets (zero alteração visual)**:
  - Extrair `dados_de_mercado_widgets.dart` em 3 arquivos coesos (`bcb_macro_section.dart`, `treasury_flow_tab.dart`, `dumps_hub_tab.dart`) mantendo `dados_de_mercado_widgets.dart` como barrel export retrocompatível.
  - Preservar integralmente todos os overrides Categoria A e 100% da suíte `flutter test`.

## Capabilities

### New Capabilities
<!-- Nenhuma nova capability funcional; refatoração arquitetural pura (`skip_specs: true`). -->

### Modified Capabilities
<!-- Nenhuma capability existente tem requisitos funcionais alterados (`skip_specs: true`). -->

## Impact

- `lib/features/market_news/domain/repositories/market_intelligence_repository.dart` (novo)
- `lib/features/market_news/data/repositories/market_intelligence_repository_impl.dart` (novo)
- `lib/features/assets/presentation/bloc/cvm_financials_cubit.dart`
- `lib/features/market_news/presentation/bloc/market_intelligence_cubit.dart`
- `lib/features/market_news/presentation/widgets/` (modularização de `dados_de_mercado_widgets.dart`)
- `lib/core/di/injection.config.dart`
- `test/core/architecture/clean_architecture_guard_test.dart` (novo)
