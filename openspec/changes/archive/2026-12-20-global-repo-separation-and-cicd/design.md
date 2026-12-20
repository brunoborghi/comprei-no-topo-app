# Design

## Context

Veja `proposal.md` para a motivação da segregação dos repositórios e criação das esteiras. Atualmente:
- `comprei-no-topo-web` (GitHub: `brunoborghi/comprei-no-topo-web`) contém o protótipo React/Vite/Express do AI Studio e a subpasta `backend-dotnet/` (`.NET 10` + `Dockerfile` chiseled + `Program.cs` com `StrictInvestorCors` e autenticação dual Firebase OIDC + OAuth 2.0 PKCE).
- `comprei-no-topo-api` (GitHub: `brunoborghi/comprei-no-topo-api`) está inicializado e vazio.
- `comprei-no-topo-app` (GitHub: `brunoborghi/comprei-no-topo-app`) está com `main` atualizada com a integração `.NET 10`, utiliza `EnvConfig` (`--dart-define=API_BASE_URL`), tem `lib/firebase_options.dart` e `android/app/google-services.json` versionados, e `android/app/build.gradle.kts` atualmente assina `release` com a chave `debug`.
- O projeto GCP para Cloud Run é `comprei-no-topo-api` (região `us-west2`), enquanto o projeto Firebase (Auth + Firestore nomeado) permanece `manifest-camera-vlhpf`.

## Goals / Non-Goals

**Goals:**
- Estabelecer topologia limpa de 3 repositórios com fronteiras independentes de versionamento e deploy.
- Automatizar deploy da API `.NET 10` no Google Cloud Run via GitHub Actions + Workload Identity Federation (WIF), sem chaves JSON estáticas.
- Automatizar deploy do Flutter Web no Render Static Site (plano gratuito sem hibernação) com validação prévia no GitHub Actions.
- Automatizar geração de APK Android assinado com keystore estável (SHA-1 fixo para Google Sign-In) em esteira separada da Web.
- Preservar integralmente a experiência multiplataforma (Mobile `<768px`, Tablet `768px–1199px`, Desktop `>=1200px`, temas Obsidian Dark e Editorial Light) e os contratos de `openspec/contracts/`.

**Non-Goals:**
- Publicação na Google Play Store (AAB / Fastlane) ou App Store (iOS/macOS runner) nesta etapa.
- Migração ou provisionamento de infraestrutura via Terraform/Pulumi (o bootstrap WIF/Cloud Run será documentado com comandos `gcloud` reproduzíveis).
- Alteração de regras de negócio, endpoints HTTP ou schema Firestore.

## Decisions

### 1. Segregação dos 3 repositórios
- **Decisão**: Copiar o conteúdo de `comprei-no-topo-web/backend-dotnet/` para a raiz de `comprei-no-topo-api` (com `.gitignore` padrão `.NET` e `README.md` atualizado) e remover `backend-dotnet/` de `comprei-no-topo-web`.
- **Alternativas consideradas**: Manter monorepo em `comprei-no-topo-web` com path filters no CI. Rejeitada porque o usuário quer isolar o protótipo conceitual do AI Studio do backend de produção.

### 2. Deploy da API `.NET 10` no Cloud Run via WIF + `source: .`
- **Decisão**: Workflow `.github/workflows/deploy-cloudrun.yml` em `comprei-no-topo-api` disparado em `push` para `main` e `workflow_dispatch`. Executa `dotnet restore` e `dotnet build -c Release` como gate, autentica via `google-github-actions/auth@v2` (WIF com `GCP_WIF_PROVIDER` e `GCP_SERVICE_ACCOUNT` no projeto `comprei-no-topo-api`) e executa `google-github-actions/deploy-cloudrun@v2` usando `source: .` na região `us-west2` (aproveitando o `Dockerfile` multi-stage `.NET 10` chiseled já existente).
- **Alternativas consideradas**:
  - Service Account JSON key (`GCP_SA_KEY`): descartada por menor segurança e rotação manual.
  - Docker build no GitHub Actions + push manual para Artifact Registry: descartada por exigir provisionamento extra de repositório Artifact Registry, enquanto `source: .` usa Cloud Build diretamente com configuração mínima.
- **Variáveis e Secrets no Cloud Run**:
  - Env vars (`--set-env-vars` / `env_vars`): `FIREBASE_PROJECT_ID=manifest-camera-vlhpf`, `ALLOWED_EMAILS`, `FIREBASE_WEB_API_KEY`, `FIREBASE_APP_ID`, `CORS_ALLOWED_ORIGINS` (incluindo a URL HTTPS do Render).
  - Secrets (`--set-secrets` / `secrets` no Secret Manager do projeto `comprei-no-topo-api`): `OAUTH_JWT_SECRET`, `BRAPI_TOKEN`, `GEMINI_API_KEY` (e `DADOSDEMERCADO_TOKEN`, se habilitado).

### 3. Flutter Web no Render via GitHub Actions -> branch `deploy/web` -> Render Static Site (Opção A)
- **Decisão**: Workflow `.github/workflows/deploy-web-render.yml` em `comprei-no-topo-app` disparado em `push` para `main` e `workflow_dispatch`. Roda `flutter pub get`, `flutter analyze`, `flutter test` e `flutter build web --release --dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}`, publicando o conteúdo de `build/web` na branch órfã `deploy/web` (via `peaceiris/actions-gh-pages` com `publish_branch: deploy/web`). No Render, cria-se um **Static Site** conectado a `brunoborghi/comprei-no-topo-app` na branch `deploy/web`, Publish Directory `.`, Build Command vazio e Rewrite Rule `/* -> /index.html`.
- **Alternativas consideradas**:
  - Render Static Site instalando Flutter SDK em tempo de build: mais lento, sem cache nativo de Flutter e sem gate de testes/analyze estruturado.
  - Render Web Service com Docker/Nginx: hiberna por inatividade no plano gratuito.
- **Impacto cross-platform (Web/Mobile/Tablet)**: O bundle estático gerado preserva o comportamento responsivo nos 3 breakpoints (`<768px`, `768px–1199px`, `>=1200px`) e os temas Obsidian Dark e Editorial Light; o rewrite SPA garante deep links do `GoRouter` em todos os dispositivos.

### 4. Esteira separada de APK Android com assinatura Release segura
- **Decisão**: Workflow `.github/workflows/build-android-apk.yml` em `comprei-no-topo-app`, disparado em tags `v*` e `workflow_dispatch` (com input booleano `publish_release` padrão `false` para disparo manual).
  - Em `android/app/build.gradle.kts`, carregar `android/key.properties` (quando existir) ou variáveis de ambiente (`ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) para configurar `signingConfigs.create("release")`; caso ausentes em ambiente local, manter fallback seguro para `debug`.
  - No `.gitignore`, adicionar `android/key.properties`, `*.jks` e `*.keystore`.
  - No GitHub Actions, decodificar `ANDROID_KEYSTORE_BASE64` para arquivo temporário, executar `flutter analyze`, `flutter test` e `flutter build apk --release --dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}`, renomear o artefato com a versão/tag, fazer upload em Actions Artifacts e anexar o `.apk` à GitHub Release quando disparado por tag `v*` (ou quando `publish_release=true` no disparo manual).
- **Alternativas consideradas**:
  - Assinar com debug key no runner efêmero do GitHub: gera SHA-1 diferente a cada execução, quebrando o Google Sign-In no Android.
  - Gerar APK em todo `push` para `main`: consome ~5 min de build Gradle por commit sem necessidade imediata.

## Risks / Trade-offs

- **[CORS bloqueado no Flutter Web após deploy no Render]** → Garantir que a URL exata do Render Static Site (`https://<site>.onrender.com`) seja configurada em `CORS_ALLOWED_ORIGINS` no Cloud Run e que `Program.cs` continue rejeitando wildcard `*`.
- **[Google Sign-In falhando no Render (`auth/unauthorized-domain`) ou no Android (SHA-1 divergente)]** → Incluir no checklist de migration o cadastro do domínio Render em *Firebase Console → Authentication → Settings → Authorized domains* e o cadastro do SHA-1/SHA-256 da keystore de release no app Android do Firebase (`manifest-camera-vlhpf`).
- **[Permissões insuficientes na Service Account do WIF]** → Documentar os papéis IAM mínimos no projeto `comprei-no-topo-api`: `roles/run.admin`, `roles/iam.serviceAccountUser`, `roles/cloudbuild.builds.editor`, `roles/artifactregistry.writer`, `roles/storage.admin` (para `gcloud run deploy --source .`).
- **[Vazamento acidental de keystore Android]** → Ignorar `*.jks`, `*.keystore` e `android/key.properties` no `.gitignore` antes de gerar qualquer chave local e armazenar apenas em GitHub Secrets.

## Migration Plan

1. **Segregação de código**:
   - Migrar `comprei-no-topo-web/backend-dotnet/*` para a raiz de `comprei-no-topo-api` e adicionar `.gitignore` `.NET`.
   - Validar `dotnet build` em `comprei-no-topo-api`.
   - Remover `backend-dotnet/` de `comprei-no-topo-web`.
2. **Bootstrap GCP / WIF (`comprei-no-topo-api`)**:
   - Criar Workload Identity Pool + OIDC Provider para `https://token.actions.githubusercontent.com` restrito ao repositório `brunoborghi/comprei-no-topo-api`.
   - Vincular Service Account de deploy com papéis mínimos e cadastrar `GCP_WIF_PROVIDER`, `GCP_SERVICE_ACCOUNT` e variáveis de runtime nos Secrets/Variables do repositório `comprei-no-topo-api`.
   - Configurar segredos no Secret Manager do projeto `comprei-no-topo-api`.
3. **Configuração das esteiras do APP (`comprei-no-topo-app`)**:
   - Atualizar `.gitignore` e `android/app/build.gradle.kts` para assinatura release segura.
   - Gerar keystore release local, extrair SHA-1/SHA-256 para o Firebase Console e salvar `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD` nos Secrets do GitHub, além de `API_BASE_URL` em Repository Variables.
   - Adicionar `.github/workflows/deploy-web-render.yml` e `.github/workflows/build-android-apk.yml`.
4. **Integração Render + Firebase + CORS**:
   - Após o primeiro run de `deploy-web-render.yml` criar a branch `deploy/web`, conectar o Render Static Site a essa branch com rewrite `/* -> /index.html`.
   - Registrar a URL final do Render em `CORS_ALLOWED_ORIGINS` (Cloud Run) e em *Authorized domains* (Firebase Console).
5. **Rollback**:
   - API: reverter revisão anterior diretamente no Cloud Run (`gcloud run services update-traffic`).
   - Web: reverter commit na `main` (re-publica `deploy/web`) ou fazer rollback no histórico de deploys do Render.
   - Android: manter releases anteriores íntegras no GitHub Releases.
