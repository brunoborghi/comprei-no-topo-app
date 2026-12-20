# Tasks

## 1. Fronteira Clean Architecture (`MarketIntelligenceRepository`)

- [x] 1.1 Criar `lib/features/market_news/domain/repositories/market_intelligence_repository.dart` e `lib/features/market_news/data/repositories/market_intelligence_repository_impl.dart`, registrando no DI (`lib/core/di/injection.config.dart`)
- [x] 1.2 Refatorar `CvmFinancialsCubit` e `MarketIntelligenceCubit` para dependerem exclusivamente de `MarketIntelligenceRepository` (removendo os imports de `data/datasources/` em `presentation/`) e validar com `flutter analyze --no-pub`

## 2. Architectural Guard Test no CI

- [x] 2.1 Criar `test/core/architecture/clean_architecture_guard_test.dart` validando automaticamente zero violações de import em `lib/features/**/domain/**` e `lib/features/**/presentation/**` e confirmar que o teste passa

## 3. Modularização Cirúrgica de `dados_de_mercado_widgets.dart`

- [x] 3.1 Extrair `bcb_macro_section.dart`, `treasury_flow_tab.dart` e `dumps_hub_tab.dart` em `lib/features/market_news/presentation/widgets/` mantendo `dados_de_mercado_widgets.dart` como barrel export retrocompatível

## 4. Verificação Integrada & Pull Request

- [x] 4.1 Executar `flutter analyze --no-pub` (0 erros/warnings) e `flutter test --no-pub` (100% verde) na branch `refactor/onda3-flutter-clean-arch` e conferir `git status` limpo e coerente

## Workflow follow-up

- Abrir Pull Request da branch `refactor/onda3-flutter-clean-arch` contra `main` em `comprei-no-topo-app`, aguardar `CI (Flutter Analyze & Test)` ficar verde e realizar o merge.
- Arquivar a change (`openspec-archive-change flutter-clean-architecture-and-bloc-polish`) após o merge.
