# Proposal

## Why

O backend `.NET 10` (`backend-dotnet/`) atualmente vive dentro do repositório do protótipo conceitual (`comprei-no-topo-web`), misturando o protótipo do AI Studio com o backend de produção e impedindo ciclos independentes de deploy. Ao mesmo tempo, o aplicativo Flutter (`comprei-no-topo-app`) e a API `.NET 10` ainda não possuem esteiras automatizadas de CI/CD para entrega contínua no Google Cloud Run, Render e distribuição de APK Android.

## What Changes

- **Segregação de responsabilidades entre os 3 repositórios**:
  - `comprei-no-topo-api`: passa a hospedar exclusivamente o projeto `.NET 10` migrado de `comprei-no-topo-web/backend-dotnet/` na raiz do repositório, com `.gitignore` adequado e esteira própria de deploy.
  - `comprei-no-topo-web`: remove `backend-dotnet/` e concentra apenas o protótipo conceitual do Google AI Studio e seus artefatos de origem.
  - `comprei-no-topo-app`: mantém a arquitetura Flutter multiplataforma atual e ganha duas esteiras de CI/CD independentes.
- **CI/CD da API `.NET 10` (Google Cloud Run)**:
  - Workflow GitHub Actions em `comprei-no-topo-api` com autenticação sem chave estática via **Workload Identity Federation (WIF)** no projeto GCP `comprei-no-topo-api` (`us-west2`), build/validação `.NET 10` e deploy automático via `gcloud run deploy --source .` preservando secrets no Secret Manager e `CORS_ALLOWED_ORIGINS` apontando para o Render.
- **CI/CD do APP Web (Render Static Site)**:
  - Workflow GitHub Actions dedicado em `comprei-no-topo-app` que executa `flutter analyze`, `flutter test`, compila `flutter build web --release --dart-define=API_BASE_URL=...` e publica `build/web` na branch `deploy/web`, servida por um **Render Static Site** com rewrite SPA (`/* -> /index.html`).
- **CI/CD do APP Android (APK para download)**:
  - Workflow GitHub Actions separado em `comprei-no-topo-app`, disparado por tags `v*` e disparo manual (`workflow_dispatch`), com suporte a keystore de release via Secrets/env (fallback seguro para debug local) e publicação do `.apk` em GitHub Releases e Actions Artifacts.

## Capabilities

### New Capabilities
- `repo-governance-and-cicd`: Segregação operacional dos repositórios (`api`, `app`, `web`) e esteiras automatizadas de CI/CD para Cloud Run (WIF), Flutter Web no Render Static Site e geração/assinatura de APK Android.

### Modified Capabilities
<!-- Nenhuma capability funcional existente em openspec/specs/ tem seus requisitos alterados por esta mudança. -->

## Impact

- **Repositório `comprei-no-topo-api`**: recebe código-fonte `.NET 10`, `Dockerfile`, `.gitignore`, `.github/workflows/deploy-cloudrun.yml` e documentação de bootstrap WIF/Cloud Run.
- **Repositório `comprei-no-topo-web`**: remoção da pasta `backend-dotnet/`.
- **Repositório `comprei-no-topo-app`**: adição de `.github/workflows/deploy-web-render.yml`, `.github/workflows/build-android-apk.yml`, atualização de `android/app/build.gradle.kts` e `.gitignore` para assinatura release segura, e documentação de integração Render/Firebase/GitHub Secrets.
- **Infraestrutura externa (configuração operacional)**: Google Cloud (projeto `comprei-no-topo-api` com WIF + Cloud Run + Secret Manager), Render (Static Site na branch `deploy/web` + rewrite SPA) e Firebase Console (`manifest-camera-vlhpf` com domínio autorizado do Render e SHA-1 da keystore Android).
