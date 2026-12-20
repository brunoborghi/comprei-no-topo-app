# Proposal

## Why

A API `.NET 10` v3.0 (Onda 1) agora fornece persistência server-side da carteira no Firestore de produção (`comprei-no-topo-api`) sob `/api/v1/portfolio/*`, retorno de roles (`roles`, `isAdmin`) em `/api/v1/auth/me` e área administrativa `/api/v1/admin/*`. Porém, o app Flutter (`comprei-no-topo-app`) ainda lê/escreve a carteira diretamente no Firestore antigo, não lê `isAdmin` e não oferece um fluxo seguro de **"Zerar Carteira"** para começar a importar dados reais sem re-injetar dados demo.

## What Changes

- **Identidade RBAC no cliente Flutter**:
  - Estender `CntAuthMe` e `AuthState` para parsear e expor `roles` (`List<String>`) e `isAdmin` (`bool`) retornados por `GET /api/v1/auth/me`.
- **Integração da Carteira com `/api/v1/portfolio/*`**:
  - Criar `PortfolioApiDataSource` (via `Dio` autenticado) para `GET /api/v1/portfolio`, `POST /api/v1/portfolio/transactions`, `DELETE /api/v1/portfolio/transactions/{id}`, `PUT /api/v1/portfolio/targets`, `POST /api/v1/portfolio/import`, `GET /api/v1/portfolio/export` e `POST /api/v1/portfolio/reset`.
  - Conectar `PortfolioRepositoryImpl` para priorizar a API `.NET 10` como fonte primária de leitura/escrita da carteira (mantendo cache local sem re-injetar dados demo quando a carteira estiver vazia ou zerada).
- **Fluxo "Zerar Carteira / Modo Dados Reais" na UI**:
  - Adicionar na folha de **Importar / Exportar** (e ações da carteira) o fluxo seguro de limpeza da carteira: diálogo/sheet exigindo digitar `ZERAR`, chamada a `POST /api/v1/portfolio/reset`, disponibilização imediata do backup JSON retornado pela API e atualização do `PortfolioBloc` para empty state limpo com CTA para importar extrato real.
- **Área Administrativa de Dados de Mercado (somente `isAdmin == true`)**:
  - Ocultar a UI de ingestão de dumps para usuários não-admin (`isAdmin == false`).
  - Para `isAdmin == true`, conectar a ingestão a `POST /api/v1/admin/market/dumps/ingest`, adicionar ação **"Atualizar Snapshots Globais"** (`POST /api/v1/admin/market/snapshots/refresh`) e exibir status administrativo (`GET /api/v1/admin/system/status`).

## Capabilities

### New Capabilities
<!-- Nenhuma nova capability; esta onda implementa o lado cliente Flutter da capability `portfolio-api-and-persistence`. -->

### Modified Capabilities
- `portfolio-api-and-persistence`: Adiciona requisitos normativos do cliente Flutter para consumo de `/api/v1/portfolio/*`, fluxo seguro de limpeza da carteira ("Zerar Carteira") com backup e visibilidade condicional da área administrativa baseada em `isAdmin`.

## Impact

- **Repositório `comprei-no-topo-app`**:
  - `lib/core/network/cnt_auth_client.dart` e `lib/features/auth/` (`roles` e `isAdmin`).
  - `lib/features/portfolio/` (`PortfolioApiDataSource`, `PortfolioRepositoryImpl`, `PortfolioBloc` com evento `ResetPortfolioRequested` e empty state real sem seed demo).
  - `lib/features/ai_import_export/` (fluxo de importação via `POST /api/v1/portfolio/import`, exportação e seção "Zerar Carteira").
  - `lib/features/market_news/` (visibilidade condicional da área Admin de dumps/snapshots para `isAdmin == true`).
  - Testes unitários e de widget cobrindo `CntAuthMe.isAdmin`, `PortfolioApiDataSource`, fluxo "Zerar Carteira" e visibilidade condicional da área Admin.
