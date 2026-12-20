# Tasks

## 1. Identidade RBAC (`CntAuthMe` & `AuthState`)

- [x] 1.1 Atualizar `lib/core/network/cnt_auth_client.dart` (`CntAuthMe`) e `lib/features/auth/presentation/bloc/auth_bloc.dart` (`AuthState`) para parsear e expor `roles` e `isAdmin` retornados por `GET /api/v1/auth/me` (com defaults seguros `['investor']` e `false`); adicionar testes unitários em `test/` cobrindo investidor comum e admin

## 2. Persistência da Carteira via API `.NET 10` (`/api/v1/portfolio/*`)

- [x] 2.1 Criar `lib/features/portfolio/data/datasources/portfolio_api_datasource.dart` implementando chamadas autenticadas (`GET /api/v1/portfolio`, `POST /api/v1/portfolio/transactions`, `DELETE /api/v1/portfolio/transactions/{id}`, `PUT /api/v1/portfolio/targets`, `POST /api/v1/portfolio/import`, `GET /api/v1/portfolio/export`, `POST /api/v1/portfolio/reset`) e registrar no DI (`lib/core/di/`); adicionar testes unitários com `Dio` mockado
- [x] 2.2 Integrar `PortfolioApiDataSource` em `PortfolioRepositoryImpl` e `PortfolioBloc` (incluindo evento/caso de uso `ResetPortfolioRequested`, persistência de importação via `POST /api/v1/portfolio/import` e garantia de nunca re-injetar carteira demo quando a carteira real retornar vazia); validar com testes de `PortfolioBloc`

## 3. UI "Zerar Carteira / Modo Dados Reais" e Área Admin Condicional

- [x] 3.1 Adicionar fluxo seguro "Zerar Carteira" no `SmartImportExportSheet` (confirmação obrigatória digitando `"ZERAR"`, chamada a `POST /api/v1/portfolio/reset`, disponibilização do backup JSON retornado e feedback visual nos 3 breakpoints em Dark/Light); adicionar teste de widget validando bloqueio com frase incorreta e liberação com `"ZERAR"`
- [x] 3.2 Condicionar a área de ingestão de dumps e adicionar botão **"Atualizar Snapshots Globais"** (`POST /api/v1/admin/market/snapshots/refresh` + `POST /api/v1/admin/market/dumps/ingest`) exclusivamente para `isAdmin == true` via `BlocSelector<AuthBloc, AuthState, bool>`; adicionar teste de widget garantindo visibilidade apenas para admin

## 4. Verificação Integrada & Pull Request

- [x] 4.1 Executar `flutter analyze --no-pub` (0 erros/warnings) e `flutter test --no-pub` (100% verde) na branch `feat/onda2-portfolio-api-reset-admin` em `comprei-no-topo-app` e conferir `git status` limpo e coerente

## Workflow follow-up

- Abrir Pull Request da branch `feat/onda2-portfolio-api-reset-admin` contra `main` em `comprei-no-topo-app`, aguardar `CI (Flutter Analyze & Test)` ficar verde e realizar o merge.
- Arquivar a change (`openspec-archive-change flutter-portfolio-api-reset-and-admin-ui`) após o merge.
