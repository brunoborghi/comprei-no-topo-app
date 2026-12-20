# Design

## Context

Veja `proposal.md` para a motivação. Esta é uma refatoração arquitetural pura (Onda 3) que consolida as fronteiras Clean Architecture & BLoC no Flutter sem alterar comportamento funcional nem 1px de UI nos 3 breakpoints (`<768px`, `768px–1199px`, `>=1200px`) ou nos temas Obsidian Dark e Editorial Light.

## Goals / Non-Goals

**Goals:**
- Eliminar 100% dos imports de `data/datasources/` na camada `presentation/` (`CvmFinancialsCubit` e `MarketIntelligenceCubit`).
- Garantir proteção permanente contra regressões arquiteturais via teste automatizado `clean_architecture_guard_test.dart` rodando no `CI (Flutter Analyze & Test)`.
- Quebrar `dados_de_mercado_widgets.dart` em módulos coesos mantendo barrel export para zero quebra de imports externos.

**Non-Goals:**
- Alterar layout, paleta, tipografia ou regras de negócio existentes.
- Reescrever todas as páginas >1.000 linhas de uma só vez (a modularização contínua das demais páginas pode ser feita organicamente por feature).

## Decisions

### 1. `MarketIntelligenceRepository` como fronteira única de Inteligência/CVM
- **Decisão**: Criar `MarketIntelligenceRepository` em `features/market_news/domain/repositories/` expondo `fetchMacro`, `fetchTreasury`, `fetchInvestorFlow`, `fetchCvmFinancials`, `fetchDumpStatus`, `uploadDumpBytes`, `refreshAdminSnapshots` e `syncSnapshotsToCloud`. `MarketIntelligenceRepositoryImpl` orquestra `MarketRemoteDataSource` e `MarketSnapshotsFirestoreDataSource`.
- **Alternativa considerada**: Criar um repositório separado para CVM dentro de `features/assets/`. Rejeitada porque CVM, Macro, Tesouro, Fluxo B3 e Dumps compartilham a mesma origem (`DadosDeMercado` na API `.NET 10`) e um único repositório coeso evita fragmentação.

### 2. Guard Test estático em Dart puro (`clean_architecture_guard_test.dart`)
- **Decisão**: Teste rápido (<50ms) usando `dart:io` que lê todos os `.dart` em `lib/features/**/domain/**` e `lib/features/**/presentation/**` e falha com o caminho exato do arquivo/linha caso apareça qualquer import proibido (`package:flutter/`, `package:material_ui/`, `package:cloud_firestore/`, `package:firebase_`, `package:dio/`, `/data/`).
- **Benefício**: roda nativamente dentro de `flutter test` em todo PR sem precisar de ferramenta externa.

### 3. Barrel export para `dados_de_mercado_widgets.dart`
- **Decisão**: Extrair `bcb_macro_section.dart`, `treasury_flow_tab.dart` e `dumps_hub_tab.dart` e transformar `dados_de_mercado_widgets.dart` em um arquivo barrel (`export ...`) — mantendo 100% dos imports existentes em páginas e testes intactos.

## Risks / Trade-offs

- **[Quebra de DI ou mocks em testes existentes]** → Atualizar `injection.config.dart` e verificar todos os testes de `CvmFinancialsCubit` e `MarketIntelligenceCubit` com `flutter analyze --no-pub` e `flutter test --no-pub`.
