# Tasks

## 1. Segregação dos Repositórios (API e Web)

- [x] 1.1 Migrar todo o conteúdo de `comprei-no-topo-web/backend-dotnet/` para a raiz de `comprei-no-topo-api`, criar `.gitignore` padrão `.NET` e validar compilação com `dotnet build CompreiNoTopo.Api.csproj -c Release` (ou inspeção do `Dockerfile` caso o SDK .NET 10 não esteja instalado localmente)
- [x] 1.2 Remover o diretório `backend-dotnet/` de `comprei-no-topo-web` e confirmar que `comprei-no-topo-web` não possui referências quebradas no `package.json` ou scripts de build

## 2. CI/CD da API `.NET 10` (Google Cloud Run via WIF)

- [x] 2.1 Criar `.github/workflows/deploy-cloudrun.yml` em `comprei-no-topo-api` com gatilhos `push` (`main`) e `workflow_dispatch`, gate `dotnet build -c Release`, autenticação via `google-github-actions/auth@v2` (WIF) e deploy `google-github-actions/deploy-cloudrun@v2` (`source: .`, projeto `comprei-no-topo-api`, região `us-west2`, env vars e secrets do Secret Manager); validar sintaxe YAML
- [x] 2.2 Atualizar o `README.md` de `comprei-no-topo-api` com o guia passo a passo de bootstrap WIF no projeto `comprei-no-topo-api` (Workload Identity Pool, Provider OIDC GitHub, Service Account, papéis IAM mínimos, Secret Manager e GitHub Secrets/Variables) e revisar comandos `gcloud`

## 3. Assinatura Release Android Segura no APP

- [x] 3.1 Atualizar `.gitignore` em `comprei-no-topo-app` para ignorar `android/key.properties`, `*.jks` e `*.keystore`, verificando com `git check-ignore` que arquivos de keystore não serão rastreados
- [x] 3.2 Atualizar `android/app/build.gradle.kts` para suportar `signingConfigs.create("release")` via `android/key.properties` ou variáveis de ambiente (`ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) com fallback seguro para `debug` quando ausentes localmente; validar com `flutter analyze` e `flutter test`

## 4. Esteiras Separadas de CI/CD no APP (Render Web + APK Android)

- [x] 4.1 Criar `.github/workflows/deploy-web-render.yml` em `comprei-no-topo-app` (gatilhos `push` em `main` e `workflow_dispatch`) executando `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build web --release --dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}` e publicação de `build/web` na branch `deploy/web`; validar sintaxe YAML
- [x] 4.2 Criar `.github/workflows/build-android-apk.yml` em `comprei-no-topo-app` (gatilhos `push` de tags `v*` e `workflow_dispatch` com input `publish_release`) decodificando `ANDROID_KEYSTORE_BASE64`, executando `flutter analyze`, `flutter test`, `flutter build apk --release --dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}`, salvando o `.apk` como Actions Artifact e publicando na GitHub Release quando aplicável; validar sintaxe YAML
- [x] 4.3 Documentar em `comprei-no-topo-app/README.md` (ou seção CI/CD) a configuração do Render Static Site (`deploy/web`, rewrite `/* -> /index.html`), dos Secrets/Variables no GitHub, da keystore Android (com comando `keytool` + extração de SHA-1) e do domínio autorizado no Firebase Console (`manifest-camera-vlhpf`)

## 5. Verificação Integrada

- [x] 5.1 Executar `flutter analyze` (0 erros/warnings) e `flutter test` (100% verde) em `comprei-no-topo-app` e conferir `git status` limpo e coerente nos três repositórios (`comprei-no-topo-api`, `comprei-no-topo-app` e `comprei-no-topo-web`)

## Workflow follow-up

- Executar os comandos de bootstrap WIF no projeto GCP `comprei-no-topo-api`, cadastrar Secrets/Variables no GitHub e conectar o Render Static Site após o primeiro push da branch `deploy/web`.
- Arquivar a change (`openspec archive global-repo-separation-and-cicd`) após conclusão e validação das esteiras em execução real.
