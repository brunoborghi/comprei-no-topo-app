# Comprei no Topo — Flutter Multiplatform App

Aplicativo multiplataforma **Comprei no Topo** (Android, iOS e Web Responsivo), conectado à API `.NET 10` no Google Cloud Run (`comprei-no-topo-api`) e ao Firebase Auth / Firestore (`manifest-camera-vlhpf`).

[Instruções de arquitetura e design](docs/arquitetura-e-design.md) · [Autoridade financeira da E05](docs/e05-autoridade.md) · [Entrega e validação](tool/contracts/README.md)

## Execução Local

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=https://comprei-no-topo-api-dotnet10-xxxx.run.app
```

Validação de qualidade obrigatória:

```bash
flutter analyze
flutter test
```

---

## CI/CD — Duas Esteiras Independentes

Como a CI decide o que roda, como redesenhar as imagens de referência, como medir e o que fazer quando a `main` quebra: [docs/esteira.md](docs/esteira.md).

### 1. Flutter Web → Render Static Site (`.github/workflows/deploy-web-render.yml`)
- **Gatilhos**: `push` na branch `main` ou disparo manual (`workflow_dispatch`).
- **Pipeline**: confere se a CI do PR já aprovou exatamente este código; se não, roda a CI inteira → `flutter build web --release --dart-define=API_BASE_URL=...` → publica `build/web` na branch órfã `deploy/web`. Se a verificação falha, nada é publicado e uma issue `main-quebrada` é aberta.
- **Configuração no Render (uma única vez após o primeiro run criar `deploy/web`)**:
  1. Crie um **Static Site** conectado ao repositório `brunoborghi/comprei-no-topo-app`.
  2. **Branch**: `deploy/web`
  3. **Build Command**: *(deixar vazio)*
  4. **Publish Directory**: `.`
  5. Em **Redirects/Rewrites**, adicione a regra SPA:
     - **Source**: `/*`
     - **Destination**: `/index.html`
     - **Action**: `Rewrite`
- **Pós-configuração obrigatória (CORS & Login Google)**:
  - Adicione a URL final do Render (ex.: `https://comprei-no-topo.onrender.com`) na Variable `CORS_ALLOWED_ORIGINS` do repositório `comprei-no-topo-api`.
  - Adicione o domínio do Render em **Firebase Console (`manifest-camera-vlhpf`) → Authentication → Settings → Authorized domains**.

#### Domínio do login na Web
A janela do Google mostra o `authDomain` da configuração `web` em `lib/firebase_options.dart`: `auth.compreinotopo.borghi.dev.br`, domínio personalizado do Firebase Hosting de `manifest-camera-vlhpf`.

O `flutterfire configure` regrava esse arquivo com `manifest-camera-vlhpf.firebaseapp.com`. Depois de gerar, refaça a troca. O teste `test/core/config/firebase_auth_domain_test.dart` falha enquanto ela não for feita.

O login depende de quatro itens fora do código:
- domínio conectado no Firebase Hosting, com `https://auth.compreinotopo.borghi.dev.br/__/auth/handler` respondendo;
- domínio na lista **Authorized domains** do Firebase Auth;
- `https://auth.compreinotopo.borghi.dev.br/__/auth/handler` nos URIs de redirecionamento do cliente OAuth da Web;
- `https://auth.compreinotopo.borghi.dev.br` nas origens JavaScript do mesmo cliente.

### 2. Android APK Release (`.github/workflows/build-android-apk.yml`)
- **Gatilhos**: `push` de tags `v*` (ex.: `git tag v1.0.0 && git push origin v1.0.0`) ou disparo manual (`workflow_dispatch`, com opção `publish_release`).
- **Entrega**: disponibiliza `comprei-no-topo-<versão>.apk` como **Actions Artifact** e anexado à **GitHub Release** para download direto no celular.
- **Assinatura Release segura (`android/app/build.gradle.kts`)**:
  - Em CI, lê a keystore decodificada via `ANDROID_KEYSTORE_PATH` e variáveis `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`.
  - Localmente, suporta `android/key.properties` (ignorado pelo `.gitignore`) com fallback seguro para `debug` quando ausente.

#### Gerar Keystore Release e extrair SHA-1 (uma única vez)

```bash
keytool -genkey -v -keystore release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias comprei-no-topo

# Extrair SHA-1 e SHA-256 para cadastrar no Firebase Console (App Android):
keytool -list -v -keystore release.jks -alias comprei-no-topo

# Converter para Base64 (PowerShell) para cadastrar no Secret ANDROID_KEYSTORE_BASE64:
[Convert]::ToBase64String([IO.File]::ReadAllBytes("release.jks")) | Set-Clipboard
```

> Nunca versione arquivos `*.jks`, `*.keystore` ou `android/key.properties` no Git.

---

### Variáveis e Secrets no GitHub (`brunoborghi/comprei-no-topo-app`)

Em **Settings → Secrets and variables → Actions**:

| Tipo | Nome | Descrição |
| :--- | :--- | :--- |
| **Variable** | `API_BASE_URL` | URL HTTPS da API `.NET 10` no Cloud Run (ex.: `https://comprei-no-topo-api-dotnet10-xxxx.run.app`) |
| **Secret** | `ANDROID_KEYSTORE_BASE64` | Conteúdo da keystore `release.jks` codificado em Base64 |
| **Secret** | `ANDROID_KEYSTORE_PASSWORD` | Senha da keystore (`storePassword`) |
| **Secret** | `ANDROID_KEY_ALIAS` | Alias da chave (ex.: `comprei-no-topo`) |
| **Secret** | `ANDROID_KEY_PASSWORD` | Senha da chave (`keyPassword`) |

---

## Governança de Branches, Pull Requests & GitHub Rulesets

A branch `main` dos 3 repositórios (`comprei-no-topo-api`, `comprei-no-topo-app` e `comprei-no-topo-web`) segue **GitHub Flow** protegido:

- **Convenção de branches**: `feat/<slug>`, `fix/<slug>`, `refactor/<slug>`, `chore/<slug>`.
- **Validação obrigatória em PR (`ci-pr.yml`)**:
  - `comprei-no-topo-api`: `CI (.NET 10 Build & Test)`
  - `comprei-no-topo-app`: `CI (Flutter Analyze & Test)`
  - `comprei-no-topo-web`: `CI (Web TypeCheck)`
- **CD de produção**: continua disparando apenas em `push` para `main` (após merge do PR aprovado pelo CI).
- **CI seletiva no app**: PR só de documentação roda os verificadores e termina; o job Android só roda quando o módulo muda. Com código, rodam em paralelo a análise, quatro grupos de testes, as imagens de referência e os contratos com o build Web. O check obrigatório exige todos os que deviam rodar e confere se cada arquivo de teste foi executado.
- **Ramo atualizado não é exigido**: um PR pode entrar atrás da `main`. Nesse caso o deploy roda a verificação inteira antes de publicar.
- **Reaproveitamento**: os deploys dispensam a repetição da CI somente quando a CI do PR aprovou exatamente o mesmo código (`tool/ci/reuse-verification.cjs`). Em caso de dúvida, executam a verificação completa.

### Ativar o Ruleset `protect-main` (perfil dev solo)

Via **GitHub UI** (em cada repositório: **Settings → Rules → Rulesets → New branch ruleset**):
- **Ruleset Name**: `protect-main` | **Enforcement status**: `Active`
- **Target branches**: `Include default branch` (`main`)
- **Rules**:
  - Marcar **Restrict deletions** e **Block force pushes**
  - Marcar **Require a pull request before merging** (`Required approvals = 0`)
  - Marcar **Require status checks to pass** (`Require branches to be up to date before merging` = OFF) e adicionar o check do repositório (`CI (.NET 10 Build & Test)`, `CI (Flutter Analyze & Test)` ou `CI (Web TypeCheck)`).

Via **PowerShell (`gh api`)** (requer GitHub CLI `gh` autenticado):

```powershell
$REPOS = @(
  @{ Name = "brunoborghi/comprei-no-topo-api"; Check = "CI (.NET 10 Build & Test)" },
  @{ Name = "brunoborghi/comprei-no-topo-app"; Check = "CI (Flutter Analyze & Test)" },
  @{ Name = "brunoborghi/comprei-no-topo-web"; Check = "CI (Web TypeCheck)" }
)

foreach ($R in $REPOS) {
  $body = @{
    name = "protect-main"
    target = "branch"
    enforcement = "active"
    conditions = @{ ref_name = @{ include = @("~DEFAULT_BRANCH"); exclude = @() } }
    rules = @(
      @{ type = "deletion" },
      @{ type = "non_fast_forward" },
      @{
        type = "pull_request"
        parameters = @{
          required_approving_review_count = 0
          dismiss_stale_reviews_on_push = $false
          require_code_owner_review = $false
          require_last_push_approval = $false
          required_review_thread_resolution = $false
        }
      },
      @{
        type = "required_status_checks"
        parameters = @{
          strict_required_status_checks_policy = $false
          required_status_checks = @(
            @{ context = $R.Check }
          )
        }
      }
    )
  } | ConvertTo-Json -Depth 10

  Write-Output "Aplicando Ruleset em $($R.Name)..."
  $body | gh api "repos/$($R.Name)/rulesets" --method POST --input -
}
```
