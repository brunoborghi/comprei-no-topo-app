# Design

## Context

Veja `proposal.md` para a motivação. Com a Onda 1 implantada, a API `.NET 10` v3.0 persiste a carteira no Firestore limpo do projeto `comprei-no-topo-api` sob `/api/v1/portfolio/*` e expõe `roles` / `isAdmin` em `GET /api/v1/auth/me` além de `/api/v1/admin/*`. No Flutter, precisamos conectar o cliente a esses contratos mantendo a identidade visual Obsidian Dark / Editorial Light, a ergonomia responsiva nos 3 breakpoints e 100% dos testes passando.

## Goals / Non-Goals

**Goals:**
- Estender `CntAuthMe` e `AuthState` com `roles` e `isAdmin` (sem quebrar testes existentes).
- Introduzir `PortfolioApiDataSource` consumindo `/api/v1/portfolio/*` via `Dio` autenticado e integrá-lo ao `PortfolioRepositoryImpl` como fonte primária para usuários autenticados (preservando cache local sem re-injetar carteira demo quando vazia/zerada).
- Entregar o fluxo **"Zerar Carteira"** com confirmação explícita `"ZERAR"`, download/export do backup JSON retornado pela API e atualização imediata do estado da carteira.
- Exibir controles administrativos de Dados de Mercado (`/api/v1/admin/*`) exclusivamente quando `isAdmin == true`.

**Non-Goals:**
- Refatorar os God-Widgets (>1.000 linhas) ou os 2 Cubits com vazamento de `data/datasources/` (isso pertence à Onda 3 — Clean Arch & BLoC Polish no Flutter).
- Alterar o design system, paleta ou tipografia (`IBM Plex Sans` tabular).

## Decisions

### 1. Identidade RBAC em `CntAuthMe` + `AuthState`
- **Decisão**: Adicionar `final List<String> roles` (default `const ['investor']`) e `final bool isAdmin` (default `false`) em `CntAuthMe.fromJson`, mantendo compatibilidade retroativa com payloads antigos que não tenham esses campos. Expor `bool get isAdmin => backendProfile?.isAdmin ?? false;` no `AuthState`.
- **Alternativa considerada**: Decodificar claims JWT manualmente no cliente Flutter. Rejeitada porque `ADMIN_EMAILS` é avaliado server-side na API `.NET 10`; ler `isAdmin` diretamente de `/api/v1/auth/me` mantém a fonte de verdade 100% no servidor.

### 2. `PortfolioApiDataSource` como fonte primária no `PortfolioRepositoryImpl`
- **Decisão**: Criar `lib/features/portfolio/data/datasources/portfolio_api_datasource.dart` usando `Dio` (já configurado com `AuthBearerInterceptor` e retry 1x em 401).
  - `fetchPortfolio()` → `GET /api/v1/portfolio`
  - `addTransaction(tx)` → `POST /api/v1/portfolio/transactions`
  - `deleteTransaction(id)` → `DELETE /api/v1/portfolio/transactions/{id}`
  - `updateTargets(targets)` → `PUT /api/v1/portfolio/targets`
  - `importTransactions(txs)` → `POST /api/v1/portfolio/import`
  - `exportPortfolio(format)` → `GET /api/v1/portfolio/export?format=...`
  - `resetPortfolio(confirmPhrase)` → `POST /api/v1/portfolio/reset`
  - Em `PortfolioRepositoryImpl`, quando `uid` está autenticado, priorizar `PortfolioApiDataSource` (salvando o snapshot retornado no `PortfolioLocalDataSource` para cache rápido) e **nunca** semear carteira demo quando o snapshot retornado pela API vier vazio (`assets: []`, `transactions: []`).

### 3. UX do fluxo "Zerar Carteira" e Área Admin nos 3 Breakpoints
- **Breakpoints & Temas (Obsidian Dark & Editorial Light)**:
  - **Mobile (`<768px`)**: botão destrutivo discreto ("Zerar Carteira") na aba **Exportar / Gestão** do `SmartImportExportSheet` (apresentado em BottomSheet com `CntFieldWell` para digitar `ZERAR`, botão `CntPressable` desabilitado até o texto bater exatamente com `ZERAR` e superfície flat `1px` sem `AlertDialog` genérico).
  - **Tablet (`768px–1199px`) e Desktop (`>=1200px`)**: mesmo componente editorial dentro do drawer lateral direito `460px` (`showCntRightDrawer`), preservando hierarquia tipográfica `IBM Plex Sans` + cores semânticas `#FB7185` (destrutivo) e `#7C3AED` (ação primária).
- **Área Admin de Dados de Mercado**:
  - Na tela de Inteligência / Dados de Mercado, envolver o painel de ingestão de dumps e o novo botão **"Atualizar Snapshots Globais"** (`POST /api/v1/admin/market/snapshots/refresh`) com `BlocSelector<AuthBloc, AuthState, bool>(selector: (s) => s.isAdmin, ...)`.
  - Para `isAdmin == false`: `SizedBox.shrink()` (zero ruído visual).
  - Para `isAdmin == true`: painel administrativo compacto com badge `ADMIN`, upload de dump via `POST /api/v1/admin/market/dumps/ingest` e botão de refresh de snapshots globais.

## Risks / Trade-offs

- **[Latência de rede ao substituir stream Firestore direto por REST]** → Mitigado gravando o snapshot retornado em `PortfolioLocalDataSource` e fazendo atualização otimista + reload silencioso após cada mutação (`POST`/`DELETE`/`PUT`).
- **[Perda acidental de dados ao zerar carteira]** → Mitigado em 3 camadas: (1) botão exige digitar `"ZERAR"`, (2) a API exige `confirmPhrase == "ZERAR"`, e (3) a resposta de `POST /api/v1/portfolio/reset` devolve o snapshot completo de backup JSON para download imediato antes de fechar o modal.
- **[Regressão nos 107 testes existentes]** → Manter parâmetros novos opcionais/com defaults seguros em `CntAuthMe`, `PortfolioRepositoryImpl` e `AuthState`, além de adicionar testes dedicados para os novos fluxos.

## Migration Plan

1. Trabalhar na branch `feat/onda2-portfolio-api-reset-admin` em `comprei-no-topo-app` (criada a partir da `main` atualizada).
2. Implementar RBAC em `CntAuthMe` / `AuthState` + testes.
3. Implementar `PortfolioApiDataSource` + integração no `PortfolioRepositoryImpl` + evento `ResetPortfolioRequested` no `PortfolioBloc` + testes.
4. Implementar UI "Zerar Carteira" no `SmartImportExportSheet` e condicionar Área Admin por `isAdmin` + testes de widget.
5. Validar `flutter analyze --no-pub` (0 erros) e `flutter test --no-pub` (100% verde), abrir PR contra `main` e validar `CI (Flutter Analyze & Test)`.
