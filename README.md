# Comprei no Topo — Flutter Multiplatform App

Aplicativo multiplataforma **Comprei no Topo** (Android, iOS e Web Responsivo), conectado à API `.NET 10` no Google Cloud Run (`comprei-no-topo-api`) e ao Firebase Auth / Firestore (`manifest-camera-vlhpf`).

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

### 1. Flutter Web → Render Static Site (`.github/workflows/deploy-web-render.yml`)
- **Gatilhos**: `push` na branch `main` ou disparo manual (`workflow_dispatch`).
- **Pipeline**: `flutter analyze` → `flutter test` → `flutter build web --release --dart-define=API_BASE_URL=...` → publica `build/web` na branch órfã `deploy/web`.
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
